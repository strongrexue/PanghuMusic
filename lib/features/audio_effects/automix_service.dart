import 'dart:math' as math;

/// Result of analysing an energy/PCM frame sequence.
class AutoMixAnalysis {
  const AutoMixAnalysis({
    required this.bpm,
    required this.beatPhase,
    required this.onsetStrength,
    required this.confidence,
  });

  /// Estimated tempo, octave-normalised into 70..180. Zero when no onsets
  /// were detected (the caller should then skip AutoMix for this track).
  final double bpm;
  /// Phase of the last analysed frame within the current beat, 0..1.
  final double beatPhase;
  /// Mean strength of the accepted onsets, 0..1.
  final double onsetStrength;
  /// Relative histogram support of the chosen tempo, 0..1.
  final double confidence;

  Map<String, Object?> toJson() => <String, Object?>{
    'bpm': bpm,
    'beatPhase': beatPhase,
    'onsetStrength': onsetStrength,
    'confidence': confidence,
  };
}

/// Suggested crossfade / tempo curve. The player decides whether to apply it.
class TransitionGainCurve {
  const TransitionGainCurve({
    required this.outgoingGains,
    required this.incomingGains,
    required this.speedRates,
    required this.durationMs,
  });

  /// Equal-power fade-out for the current track (linear multipliers).
  final List<double> outgoingGains;
  /// Equal-power fade-in plus loudness compensation for the next track.
  final List<double> incomingGains;
  /// Playback-rate multipliers, ramping from 1.0 towards the next track's BPM.
  final List<double> speedRates;
  final int durationMs;
}

/// Pure-Dart onset detection + BPM estimation. No Flutter bindings, no audio
/// engine: feed it either energy frames (~43 fps) or raw mono PCM.
class AutoMixService {
  const AutoMixService({
    this.frameRate = 43.0,
    this.subHarmonicRatio = 0.90,
    this.minBpm = 60,
    this.maxBpm = 180,
    this.normalizedMinBpm = 70,
    this.normalizedMaxBpm = 180,
  });

  /// Typical analysis frame rate (1000/23.26 ms).
  final double frameRate;
  /// Accept an octave-up tempo when its histogram support reaches this
  /// fraction of the lower candidate (sub-harmonic / half-time correction).
  final double subHarmonicRatio;
  final int minBpm;
  final int maxBpm;
  final int normalizedMinBpm;
  final int normalizedMaxBpm;

  /// Analyse energy frames. Values may be linear energies or dB values; dB
  /// input is detected by the presence of negative samples and converted.
  AutoMixAnalysis analyze(List<double> energyFrames) {
    if (energyFrames.length < 4) {
      return const AutoMixAnalysis(
        bpm: 0,
        beatPhase: 0,
        onsetStrength: 0,
        confidence: 0,
      );
    }
    final energies = _normalizeEnergies(energyFrames);
    final logEnergies = [
      for (final value in energies) math.log(value + 1e-9),
    ];
    final diffs = <double>[
      0,
      for (var i = 1; i < logEnergies.length; i++)
        math.max(0.0, logEnergies[i] - logEnergies[i - 1]),
    ];
    final mean = diffs.reduce((a, b) => a + b) / diffs.length;
    final variance = diffs.fold<double>(
      0,
      (sum, value) => sum + (value - mean) * (value - mean),
    ) / diffs.length;
    final threshold = math.max(0.05, mean + 1.2 * math.sqrt(variance));

    final onsets = <int>[];
    for (var i = 1; i < diffs.length - 1; i++) {
      if (diffs[i] <= threshold ||
          diffs[i] < diffs[i - 1] ||
          diffs[i] <= diffs[i + 1]) {
        continue;
      }
      // ~110 ms refractory period: a kick's attack must not fire twice.
      if (onsets.isNotEmpty && i - onsets.last < frameRate * 0.11) continue;
      onsets.add(i);
    }
    if (onsets.isEmpty) {
      return const AutoMixAnalysis(
        bpm: 0,
        beatPhase: 0,
        onsetStrength: 0,
        confidence: 0,
      );
    }

    final histogram = _bpmHistogram(onsets, diffs);
    var bestBpm = minBpm;
    var bestScore = 0.0;
    for (var bpm = minBpm; bpm <= maxBpm; bpm++) {
      final score = histogram[bpm] ?? 0;
      if (score > bestScore) {
        bestScore = score;
        bestBpm = bpm;
      }
    }

    // Half-time correction: if an octave-up interpretation has almost the
    // same support, the onsets were probably spaced every two beats.
    final doubled = bestBpm * 2;
    if (doubled <= maxBpm && (histogram[doubled] ?? 0) >= subHarmonicRatio * bestScore) {
      bestBpm = doubled;
      bestScore = histogram[doubled] ?? bestScore;
    }
    bestBpm = _octaveNormalize(bestBpm);

    final beatFrames = frameRate * 60.0 / bestBpm;
    final lastOnset = onsets.last;
    final phase = (((energies.length - 1) - lastOnset) % beatFrames) / beatFrames;
    final strengths = onsets.map((index) => diffs[index]).toList()..sort();
    final topCount = math.max(1, (strengths.length * 0.5).round());
    final onsetStrength = strengths
        .skip(strengths.length - topCount)
        .fold<double>(0, (sum, value) => sum + value) /
        topCount;
    final peak = diffs.reduce(math.max);
    final normalizedStrength = peak <= 0
        ? 0.0
        : math.min(1.0, onsetStrength / peak);
    final total = histogram.values.fold<double>(0, (sum, value) => sum + value);

    return AutoMixAnalysis(
      bpm: bestBpm.toDouble(),
      beatPhase: math.min(1.0, math.max(0.0, phase)),
      onsetStrength: math.min(1.0, math.max(0.0, normalizedStrength)),
      confidence: total <= 0 ? 0 : math.min(1.0, bestScore / total),
    );
  }

  /// Analyse raw mono PCM by reducing it to RMS frames first.
  AutoMixAnalysis analyzePcm(
    List<double> pcm, {
    int sampleRate = 44100,
    int hopSize = 1024,
  }) {
    if (sampleRate <= 0 || hopSize <= 0 || pcm.isEmpty) {
      return const AutoMixAnalysis(
        bpm: 0,
        beatPhase: 0,
        onsetStrength: 0,
        confidence: 0,
      );
    }
    final frameSize = math.max(1, (sampleRate / frameRate).round());
    final energies = <double>[];
    for (var start = 0; start < pcm.length; start += frameSize) {
      final end = math.min(start + frameSize, pcm.length);
      var sum = 0.0;
      for (var i = start; i < end; i++) {
        final sample = pcm[i];
        sum += sample * sample;
      }
      energies.add(math.sqrt(sum / (end - start)));
    }
    return analyze(energies);
  }

  /// Build a transition suggestion. `loudnessDb` values use the same scale as
  /// the loudness-normalisation effect (negative = quieter).
  TransitionGainCurve transitionGain({
    required double fromBpm,
    required double toBpm,
    double fromLoudnessDb = 0,
    double toLoudnessDb = 0,
    double crossfadeSeconds = 4,
    double speedChangeLimit = 0.10,
  }) {
    final count = math.max(2, (crossfadeSeconds * frameRate).round());
    final safeFromBpm = fromBpm > 0 ? fromBpm : toBpm;
    final rawRate = safeFromBpm > 0 && toBpm > 0 ? toBpm / safeFromBpm : 1.0;
    final targetRate = math.min(
      1 + speedChangeLimit,
      math.max(1 - speedChangeLimit, rawRate.isFinite ? rawRate : 1),
    );
    final loudnessDelta = (fromLoudnessDb - toLoudnessDb).clamp(-12.0, 12.0);
    final loudnessGain = math.pow(10, loudnessDelta / 20).toDouble();

    final outgoing = <double>[];
    final incoming = <double>[];
    final speeds = <double>[];
    for (var i = 0; i < count; i++) {
      final t = i / (count - 1);
      outgoing.add(math.cos(t * math.pi / 2));
      incoming.add(math.sin(t * math.pi / 2) * loudnessGain);
      final eased = t * t * (3 - 2 * t); // smoothstep
      speeds.add(1 + (targetRate - 1) * eased);
    }
    return TransitionGainCurve(
      outgoingGains: List<double>.unmodifiable(outgoing),
      incomingGains: List<double>.unmodifiable(incoming),
      speedRates: List<double>.unmodifiable(speeds),
      durationMs: (crossfadeSeconds * 1000).round(),
    );
  }

  List<double> _normalizeEnergies(List<double> frames) {
    final hasDb = frames.any((value) => value < 0);
    return [
      for (final raw in frames)
        if (raw.isFinite)
          math.max(
            1e-9,
            hasDb ? math.pow(10, raw / 10).toDouble() : raw,
          )
        else
          1e-9,
    ];
  }

  Map<int, double> _bpmHistogram(List<int> onsets, List<double> diffs) {
    final histogram = <int, double>{};
    for (var i = 1; i < onsets.length; i++) {
      final intervalFrames = (onsets[i] - onsets[i - 1]).toDouble();
      if (intervalFrames <= 0) continue;
      final candidate = frameRate * 60.0 / intervalFrames;
      if (candidate < minBpm - 4 || candidate > maxBpm + 4) continue;
      final weight = 0.5 * (diffs[onsets[i]] + diffs[onsets[i - 1]]);
      for (var bpm = math.max(minBpm, candidate.round() - 4);
          bpm <= math.min(maxBpm, candidate.round() + 4);
          bpm++) {
        final distance = (bpm - candidate) / 1.8;
        histogram[bpm] =
            (histogram[bpm] ?? 0) + weight * math.exp(-0.5 * distance * distance);
      }
    }
    return histogram;
  }

  int _octaveNormalize(int bpm) {
    var value = bpm;
    while (value < normalizedMinBpm && value * 2 <= normalizedMaxBpm) {
      value *= 2;
    }
    while (value > normalizedMaxBpm && value / 2 >= normalizedMinBpm) {
      value ~/= 2;
    }
    return value.clamp(normalizedMinBpm, normalizedMaxBpm);
  }
}

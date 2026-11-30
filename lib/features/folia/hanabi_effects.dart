import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:panghu_music/features/player/lyric_parser.dart';

// Folia hanabi effects (module E): beat shell / chorus bloom / quality profiles.
// Blueprint evidence:
//   hanabi/hanabiBeatFx.ts:17-105        beat shell + pulse
//   hanabi/hanabiScreenBloom.ts:16-65    chorus spans / ramp / strength
//   hanabi/hanabiTuning.ts:12-16,68-84   dpr clamp + quality profiles
//   pixi/bloomFilter.ts:19-105           three-stage bloom parameters
//   hanabi/color.ts:199-266              color modes (palette owner: module C)
// Pure Dart only; no other new Folia module is imported.

/// Beat-shell lifetime used by the blueprint scene window (`hanabiBeatFx.ts:30`).
const double hanabiBeatShellLifeSec = 1.8;

/// Downbeat shell launch tail (`scene.ts:21,503-524`).
const double hanabiBeatLaunchDurationSec = 0.45;

/// Native bloom level count before quality level-drop (`bloomFilter.ts:126-160`).
const int hanabiBloomLevels = 5;

double _positiveOrZero(double value) =>
    value.isFinite && value > 0 ? value : 0.0;

double _clamp01(double value) {
  if (!value.isFinite) return 0.0;
  if (value <= 0) return 0.0;
  if (value >= 1) return 1.0;
  return value;
}

double _smooth01(double value) {
  final t = _clamp01(value);
  return t * t * (3 - 2 * t);
}

// JS Math.imul, needed by the FNV-1a + mulberry32 stream in visualizerSeedHash.ts.
int _imul32(int a, int b) =>
    (((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF);

int _fnv1a(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = _imul32(hash, 0x01000193);
  }
  return hash & 0xFFFFFFFF;
}

double Function() _mulberry32(int seed) {
  var state = seed & 0xFFFFFFFF;
  return () {
    state = (state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _imul32(state ^ (state >> 15), 1 | state);
    t = (t + _imul32(t ^ (t >> 7), 61 | t)) ^ t;
    return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0;
  };
}

/// `min(2, max(1, dpr || 1))` (`hanabiTuning.ts:13-16`).
double hanabiBaseResolution(double dpr) {
  if (!dpr.isFinite || dpr == 0) return 1.0;
  return math.min(2.0, math.max(1.0, dpr));
}

/// The 14 Japanese firework kinds in `hanabi/types.ts:178-192`.
///
/// Declared locally so this module stays standalone; the integration layer may
/// alias this import when `hanabi_particles.dart` exports the same enum name.
enum HanabiBurstPreset {
  kiku,
  botan,
  yanagi,
  kamuro,
  senrin,
  ring,
  heart,
  star,
  palm,
  crossette,
  strobe,
  hachi,
  willowRing,
  mine,
}

extension HanabiBurstPresetId on HanabiBurstPreset {
  String get blueprintId => switch (this) {
        HanabiBurstPreset.kiku => 'kiku',
        HanabiBurstPreset.botan => 'botan',
        HanabiBurstPreset.yanagi => 'yanagi',
        HanabiBurstPreset.kamuro => 'kamuro',
        HanabiBurstPreset.senrin => 'senrin',
        HanabiBurstPreset.ring => 'ring',
        HanabiBurstPreset.heart => 'heart',
        HanabiBurstPreset.star => 'star',
        HanabiBurstPreset.palm => 'palm',
        HanabiBurstPreset.crossette => 'crossette',
        HanabiBurstPreset.strobe => 'strobe',
        HanabiBurstPreset.hachi => 'hachi',
        HanabiBurstPreset.willowRing => 'willow-ring',
        HanabiBurstPreset.mine => 'mine',
      };
}

// Base `trail` / `twinkle` from `hanabi/catalog.ts:52-66`.
double _baseTrail(HanabiBurstPreset preset) => switch (preset) {
      HanabiBurstPreset.kiku => 0.65,
      HanabiBurstPreset.botan => 0.10,
      HanabiBurstPreset.yanagi => 0.90,
      HanabiBurstPreset.kamuro => 0.95,
      HanabiBurstPreset.senrin => 0.30,
      HanabiBurstPreset.ring => 0.30,
      HanabiBurstPreset.heart => 0.20,
      HanabiBurstPreset.star => 0.20,
      HanabiBurstPreset.palm => 0.80,
      HanabiBurstPreset.crossette => 0.40,
      HanabiBurstPreset.strobe => 0.15,
      HanabiBurstPreset.hachi => 0.60,
      HanabiBurstPreset.willowRing => 0.70,
      HanabiBurstPreset.mine => 0.70,
    };

double _baseTwinkle(HanabiBurstPreset preset) => switch (preset) {
      HanabiBurstPreset.kiku => 0.20,
      HanabiBurstPreset.botan => 0.10,
      HanabiBurstPreset.yanagi => 0.30,
      HanabiBurstPreset.kamuro => 0.55,
      HanabiBurstPreset.senrin => 0.45,
      HanabiBurstPreset.ring => 0.10,
      HanabiBurstPreset.heart => 0.20,
      HanabiBurstPreset.star => 0.30,
      HanabiBurstPreset.palm => 0.10,
      HanabiBurstPreset.crossette => 0.20,
      HanabiBurstPreset.strobe => 1.00,
      HanabiBurstPreset.hachi => 0.50,
      HanabiBurstPreset.willowRing => 0.30,
      HanabiBurstPreset.mine => 0.30,
    };

/// One beat-triggered firework shell (`hanabiBeatFx.ts:17-28,40-68`).
///
/// Required fields follow the §2.E signature; the trailing fields carry the
/// blueprint's per-shell overrides so the integration layer does not have to
/// recompute them.
@immutable
class HanabiBeatShell {
  const HanabiBeatShell({
    required this.t,
    required this.downbeat,
    required this.sx,
    required this.sy,
    required this.spec,
    required this.launch,
    required this.seed,
    this.seedKey = '',
    this.size = 1.0,
    this.sparkCount = 0,
    this.radius = 0.0,
    this.durationSec = 0.0,
    this.trail = 0.0,
    this.twinkle = 0.0,
    this.colorIndices = const <int>[],
  });

  final double t;
  final bool downbeat;
  final double sx;
  final double sy;
  final HanabiBurstPreset spec;
  final Offset launch;
  final int seed;

  /// Blueprint uses the string key as the shell seed; kept for cache/debug.
  final String seedKey;
  final double size;
  final int sparkCount;
  final double radius;
  final double durationSec;
  final double trail;
  final double twinkle;
  final List<int> colorIndices;
}

/// Resolves one beat shell. `gain` stands in for `resolveBeatFxAccentGain`
/// because Flutter has no beat table; `strength` is the effect strength.
HanabiBeatShell? resolveHanabiBeatShell({
  required double tSec,
  required bool downbeat,
  required double gain,
  required double strength,
  required int seed,
}) {
  if (!tSec.isFinite || !gain.isFinite || !strength.isFinite) return null;
  if (gain <= 0 || strength <= 0) return null;

  final key = '$seed:beat:${(tSec * 1000).round()}';
  final random = _mulberry32(_fnv1a(key));
  const normalKinds = <HanabiBurstPreset>[
    HanabiBurstPreset.botan,
    HanabiBurstPreset.senrin,
    HanabiBurstPreset.strobe,
    HanabiBurstPreset.star,
    HanabiBurstPreset.heart,
    HanabiBurstPreset.ring,
  ];
  const downbeatKinds = <HanabiBurstPreset>[
    HanabiBurstPreset.kiku,
    HanabiBurstPreset.ring,
    HanabiBurstPreset.willowRing,
    HanabiBurstPreset.crossette,
    HanabiBurstPreset.palm,
  ];
  final kinds = downbeat ? downbeatKinds : normalKinds;
  final spec = kinds[(random() * kinds.length).floor()];
  final colorIndices = List<int>.generate(
    3,
    (k) => (k + (random() * 5).floor()) % 5,
    growable: false,
  );

  final size = (0.55 + 0.45 * gain) * (0.7 + 0.3 * strength);
  final sparkCount =
      ((downbeat ? 80 : 28) * (0.5 + 0.5 * strength)).round();
  final radius = (downbeat ? 0.2 : 0.09) * size;
  final sx = downbeat ? 0.2 + random() * 0.6 : 0.06 + random() * 0.88;
  final sy = downbeat ? 0.12 + random() * 0.2 : 0.07 + random() * 0.36;

  return HanabiBeatShell(
    t: tSec,
    downbeat: downbeat,
    sx: sx,
    sy: sy,
    spec: spec,
    // Blueprint stores `launch: bool`; the §2.E Dart signature uses a point.
    // Downbeat shells rise from the bottom edge; ordinary shells use their
    // burst position so the field is never null.
    launch: Offset(sx, downbeat ? 1.0 : sy),
    seed: seed,
    seedKey: key,
    size: size,
    sparkCount: sparkCount,
    radius: radius,
    durationSec: downbeat ? 1.7 : 1.1,
    trail: downbeat ? _baseTrail(spec) : 0.25,
    twinkle: _baseTwinkle(spec),
    colorIndices: colorIndices,
  );
}

/// Independent kick spec for the new module: 1.6°, not the legacy 6°.
const ({double zoom, double downbeatZoom, double kickDeg}) hanabiBeatPulseSpec =
    (zoom: 0.035, downbeatZoom: 0.045, kickDeg: 1.6);

@immutable
class HanabiBeatPulseSample {
  const HanabiBeatPulseSample({required this.scale, required this.rotation});

  final double scale;
  final double rotation;
}

/// `scale = 1 + .035·k + .045·d`; `rotation = 1.6°·k·sign` (`hanabiBeatFx.ts:95`).
HanabiBeatPulseSample sampleHanabiBeatPulse(
  double beatImpact,
  double downbeatImpact, {
  double rotationSign = 1.0,
}) {
  final k = _positiveOrZero(beatImpact);
  final d = _positiveOrZero(downbeatImpact);
  final sign = rotationSign < 0 ? -1.0 : (rotationSign > 0 ? 1.0 : 0.0);
  return HanabiBeatPulseSample(
    scale: 1 +
        hanabiBeatPulseSpec.zoom * k +
        hanabiBeatPulseSpec.downbeatZoom * d,
    rotation:
        (hanabiBeatPulseSpec.kickDeg * math.pi / 180.0) * k * sign,
  );
}

/// `KaraokeLyricLine` has no `isChorus`; §2.E uses this record shape.
typedef HanabiChorusSpan = ({double start, double end});

const double _chorusMergeGapSec = 1.5;
const double _rampInBefore = 0.5;
const double _rampInAfter = 0.3;
const double _rampOutBefore = 0.2;
const double _rampOutAfter = 0.9;

String _normalizedLyricText(String text) =>
    text.replaceAll(RegExp(r'\s+'), '').toLowerCase();

/// Approximates `Line.isChorus` with the existing repeated-line heuristic from
/// `folia_storyboard.dart:248-262`, then merges spans closer than [mergeGapSec].
List<HanabiChorusSpan> resolveHanabiChorusSpans(
  List<KaraokeLyricLine> lines, {
  double mergeGapSec = _chorusMergeGapSec,
}) {
  if (lines.isEmpty) return const <HanabiChorusSpan>[];

  final gap = mergeGapSec.isFinite ? mergeGapSec : _chorusMergeGapSec;
  final counts = <String, int>{};
  for (final line in lines) {
    final key = _normalizedLyricText(line.text);
    if (key.isEmpty) continue;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final repeated = counts.entries
      .where((entry) => entry.value >= 2)
      .map((entry) => entry.key)
      .toSet();
  if (repeated.isEmpty) return const <HanabiChorusSpan>[];

  final ordered = List<KaraokeLyricLine>.from(lines)
    ..sort((a, b) => a.startMs.compareTo(b.startMs));
  final spans = <HanabiChorusSpan>[];

  for (var i = 0; i < ordered.length; i++) {
    final line = ordered[i];
    if (!repeated.contains(_normalizedLyricText(line.text))) continue;

    final startSec = line.startMs / 1000.0;
    final next = i + 1 < ordered.length ? ordered[i + 1] : null;
    final rawEndMs = next != null
        ? math.max(line.startMs, next.startMs)
        : line.endMs;
    final endSec =
        (rawEndMs > line.startMs ? rawEndMs : line.startMs) / 1000.0;

    if (spans.isNotEmpty && startSec - spans.last.end < gap) {
      final last = spans.removeLast();
      spans.add(
        (start: last.start, end: math.max(last.end, endSec).toDouble()),
      );
    } else {
      spans.add((start: startSec, end: endSec));
    }
  }
  return spans;
}

/// Smooth 0..1 chorus envelope (`hanabiScreenBloom.ts:38-54`).
double hanabiChorusWeightAt(double tSec, List<HanabiChorusSpan> spans) {
  if (!tSec.isFinite || spans.isEmpty) return 0.0;

  final ordered = spans
      .where((span) => span.start.isFinite && span.end.isFinite)
      .toList()
    ..sort((a, b) => a.start.compareTo(b.start));

  var weight = 0.0;
  for (final span in ordered) {
    if (tSec < span.start - _rampInBefore) break;
    if (tSec > span.end + _rampOutAfter) continue;
    final rampIn = _smooth01(
      (tSec - (span.start - _rampInBefore)) /
          (_rampInBefore + _rampInAfter),
    );
    final rampOut = 1.0 -
        _smooth01(
          (tSec - (span.end - _rampOutBefore)) /
              (_rampOutBefore + _rampOutAfter),
        );
    weight = math.max(weight, math.min(rampIn, rampOut));
  }
  return _clamp01(weight);
}

/// `max(0,bloom)*.45 + max(0,chorusBloom)*.9*weight` (`hanabiScreenBloom.ts:63`).
///
/// Defaults `.8 / 1.3 / 1` give `.36 + 1.17 = 1.53`; the old Dart code missed
/// the `.45` constant and the chorus ramp entirely.
double hanabiBloomStrength({
  required double bloom,
  required double chorusBloom,
  required double weight,
}) {
  return _positiveOrZero(bloom) * 0.45 +
      _positiveOrZero(chorusBloom) * 0.9 * _clamp01(weight);
}

/// Three quality profiles from §2.E / `hanabiTuning.ts:80-84`.
///
/// `dpr` is clamped through [hanabiBaseResolution] for resolution-aware callers;
/// the particle budgets stay profile-fixed because the record has no resolution
/// field.
({double glowScale, double ambientScale, int levelDrop, int maxParticles})
    resolveHanabiQuality(String renderQuality, double dpr) {
  final baseResolution = hanabiBaseResolution(dpr);
  assert(baseResolution >= 1 && baseResolution <= 2);

  return switch (renderQuality.toLowerCase().trim()) {
    'balanced' => (
        glowScale: 0.7,
        ambientScale: 1.0,
        levelDrop: 1,
        maxParticles: 400,
      ),
    'low' => (
        glowScale: 0.5,
        ambientScale: 0.6,
        levelDrop: 2,
        maxParticles: 350,
      ),
    _ => (
        glowScale: 1.0,
        ambientScale: 1.0,
        levelDrop: 0,
        maxParticles: 450,
      ),
  };
}

/// The blueprint has three `colorMode` values (`color.ts:251-253`). Full palette
/// resolution belongs to module C; this module only normalizes the mode and
/// exposes the bloom tints used by the two bloom layers.
enum HanabiColorMode { mixed, vivid, theme }

HanabiColorMode resolveHanabiColorMode(String value) =>
    switch (value.toLowerCase().trim()) {
      'vivid' => HanabiColorMode.vivid,
      'theme' => HanabiColorMode.theme,
      _ => HanabiColorMode.mixed,
    };

enum HanabiBloomLayer { firework, screen }

/// Bloom data for the multi-sigma `MaskFilter.blur` approximation (§6).
@immutable
class HanabiBloomLayerSpec {
  const HanabiBloomLayerSpec({
    required this.baseStrength,
    required this.threshold,
    required this.knee,
    required this.levels,
    required this.spread,
    required this.tint,
    required this.padding,
    required this.sigmas,
    required this.weights,
  });

  final double baseStrength;
  final double threshold;
  final double knee;
  final int levels;
  final double spread;
  final Color tint;
  final double padding;
  final List<double> sigmas;
  final List<double> weights;
}

// `mg/glow.ts:10-42`: warm firework tint, 5 levels, padding 48.
const hanabiFireworkBloomSpec = HanabiBloomLayerSpec(
  baseStrength: 1.1,
  threshold: 0.2,
  knee: 0.25,
  levels: 5,
  spread: 0.85,
  tint: Color(0xFFFFF5E6), // rgb 255/245/230 = [1, .96, .9]
  padding: 48,
  sigmas: <double>[4, 10, 24],
  weights: <double>[0.5, 0.3, 0.2],
);

// `createHanabiPixiRuntime.ts:409-433`: screen tint, no padding.
const hanabiScreenBloomSpec = HanabiBloomLayerSpec(
  baseStrength: 1.0,
  threshold: 0.5,
  knee: 0.3,
  levels: 5,
  spread: 0.85,
  tint: Color(0xFFFFF2FA), // rgb 255/242/250 = [1, .95, .98]
  padding: 0,
  sigmas: <double>[4, 10, 24],
  weights: <double>[0.5, 0.3, 0.2],
);

HanabiBloomLayerSpec hanabiBloomLayerSpec(HanabiBloomLayer layer) =>
    switch (layer) {
      HanabiBloomLayer.firework => hanabiFireworkBloomSpec,
      HanabiBloomLayer.screen => hanabiScreenBloomSpec,
    };

/// Map `levelDrop` (0/1/2) onto the 3/2/1 approximate blur layers.
int hanabiBloomBlurLayerCount(int levelDrop) {
  final safeDrop = levelDrop < 0 ? 0 : (levelDrop > 2 ? 2 : levelDrop);
  return math.max(1, 3 - safeDrop);
}

/// Sigma list scaled by `glowScale`, shortened by `levelDrop`.
List<double> hanabiBloomBlurSigmas(
  HanabiBloomLayer layer, {
  double glowScale = 1.0,
  int levelDrop = 0,
}) {
  final scale = glowScale.isFinite && glowScale > 0 ? glowScale : 1.0;
  final count = hanabiBloomBlurLayerCount(levelDrop);
  return List<double>.unmodifiable(
    hanabiBloomLayerSpec(layer).sigmas.take(count).map((s) => s * scale).toList(),
  );
}

/// Weights renormalized after `levelDrop` removes blur layers.
List<double> hanabiBloomBlurWeights(
  HanabiBloomLayer layer, {
  int levelDrop = 0,
}) {
  final count = hanabiBloomBlurLayerCount(levelDrop);
  final raw = hanabiBloomLayerSpec(layer).weights.take(count).toList();
  final sum = raw.fold<double>(0.0, (a, b) => a + b);
  return List<double>.unmodifiable(
    sum > 0 ? raw.map((w) => w / sum).toList() : raw,
  );
}

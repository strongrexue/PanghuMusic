import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import 'models.dart';

/// EventChannel for native spectrum frames. If the platform proxies do not
/// register this channel the stream simply stays empty — visualisation only.
const String kSpectrumChannel = 'panghu_music/spectrum';

/// Native frames are produced ahead of playback; offset the visual by this
/// amount when painting so peaks line up with what the listener hears.
const int spectrumVisualAlignDelayMs = 580;

/// Default band count for the decorative fallback data.
const int kSpectrumBandCount = 64;

/// Dart-side interface for spectrum visualisation.
///
/// IMPORTANT: the spectrum is strictly for visualisation. It is never fed
/// back into playback, EQ, or any other sound-processing path.
class SpectrumService {
  SpectrumService({EventChannel? channel, int bandCount = kSpectrumBandCount})
    : _channel = channel ?? const EventChannel(kSpectrumChannel),
      bandCount = bandCount < 2 ? kSpectrumBandCount : bandCount;

  final EventChannel _channel;
  final int bandCount;

  /// Raw frames from the native analyser. Errors (including a missing native
  /// implementation) end the stream silently.
  Stream<SpectrumData> get stream {
    return _channel
        .receiveBroadcastStream()
        .map<SpectrumData>((event) => _decode(event))
        .handleError((Object _) {});
  }

  /// Decorative spectrum used when no native analyser is available. Pure
  /// function: same seed and count always produce the same frame.
  List<double> fallbackSpectrum(int seed, [int? count]) =>
      fallbackSpectrumOf(seed, count ?? bandCount);

  SpectrumData fallbackFrame(int seed, [int? count]) => SpectrumData(
    bands: fallbackSpectrum(seed, count),
    timestampMs: DateTime.now().millisecondsSinceEpoch,
  );

  SpectrumData _decode(Object? event) {
    if (event is SpectrumData) return event;
    final bands = <double>[];
    if (event is List) {
      for (final value in event) {
        bands.add(_clampUnit(_readDouble(value)));
      }
    } else if (event is Map) {
      final raw = event['bands'] ?? event['values'] ?? event['spectrum'];
      if (raw is List) {
        for (final value in raw) {
          bands.add(_clampUnit(_readDouble(value)));
        }
      }
      final stamp = _readDouble(event['timestampMs'] ?? event['timestamp']);
      return SpectrumData(
        bands: bands.isEmpty
            ? fallbackSpectrumOf(0, bandCount)
            : bands,
        timestampMs: stamp.toInt(),
      );
    }
    return SpectrumData(
      bands: bands.isEmpty ? fallbackSpectrumOf(0, bandCount) : bands,
      timestampMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static List<double> fallbackSpectrumOf(int seed, [int count = kSpectrumBandCount]) {
    final safeCount = count < 2 ? kSpectrumBandCount : count;
    final random = math.Random(seed);
    final phase = (seed % 1000) / 1000 * math.pi * 2;
    return List<double>.generate(safeCount, (index) {
      final x = index / (safeCount - 1);
      final envelope = math.pow(1 - x, 0.7).toDouble();
      final wave = 0.5 + 0.5 * math.sin(phase + index * 0.35);
      return _clampUnit((0.15 + 0.65 * wave * envelope) + random.nextDouble() * 0.15);
    });
  }

  static double _readDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static double _clampUnit(double value) => value.isFinite
      ? math.min(1.0, math.max(0.0, value))
      : 0;
}

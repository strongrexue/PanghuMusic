import 'dart:developer' as developer;

import 'package:flutter/services.dart';

import 'models.dart';

/// Thin, singleton wrapper around the native audio-effect MethodChannel.
///
/// All failures are swallowed and logged: toggling a visual/effect setting
/// must never crash the UI, even when the native proxy is not installed yet.
typedef AudioEffectTransport = Future<void> Function(
  String method,
  Map<String, Object?> arguments,
);

class AudioEffectsService {
  AudioEffectsService._({MethodChannel? channel, AudioEffectTransport? transport})
    : _channel = channel ?? const MethodChannel(kAudioEffectsChannel),
      _transport = transport;

  static final AudioEffectsService instance = AudioEffectsService._();

  /// Visible for tests: inject a fake MethodChannel with `targetPlatform`.
  factory AudioEffectsService.forTesting(MethodChannel channel) =>
      AudioEffectsService._(channel: channel);

  /// Routes commands through the player transport so every platform reaches its
  /// own DSP implementation (Windows desktop backend / Android / iOS plugin).
  factory AudioEffectsService.withTransport(AudioEffectTransport transport) =>
      AudioEffectsService._(transport: transport);

  final MethodChannel _channel;
  final AudioEffectTransport? _transport;

  /// Master toggle maps to headroom: enabled keeps the configured headroom,
  /// disabled bypasses it (0 dB).
  Future<void> setGlobalEffect(String effect, EffectParams params) async {
    if (!kSupportedGlobalEffects.contains(effect)) {
      developer.log(
        'ignoring unsupported global effect: $effect',
        name: 'panghu.audio_effects',
      );
      return;
    }
    if (effect == kEffectMaster || effect == kEffectHeadroom) {
      final db = params['enabled'] == false ? 0.0 : params['headroomDb'];
      return setHeadroom(<String, Object?>{
        'db': db ?? params['db'] ?? params['headroomDb'] ?? -3.0,
      });
    }
    switch (effect) {
      case kEffectLimiter:
        return setMasterLimiter(params);
      case kEffectLoudness:
        return setLoudnessNormalization(params);
      default:
        return;
    }
  }

  Future<void> setMasterLimiter(EffectParams params) =>
      _invoke('setMasterLimiter', _canonicalParams(kEffectLimiter, params));

  Future<void> setLoudnessNormalization(EffectParams params) =>
      _invoke('setLoudnessNormalization', _canonicalParams(kEffectLoudness, params));

  Future<void> setHeadroom(EffectParams params) =>
      _invoke('setHeadroom', _canonicalParams(kEffectHeadroom, params));

  /// Normalise Dart-side keys onto the union of keys read by the three native
  /// DSPs. Both `releaseMs` (Windows) and `releaseSeconds` (Android / iOS) are
  /// kept so every platform finds the unit it understands.
  static EffectParams _canonicalParams(String effect, EffectParams params) {
    final normalized = <String, Object?>{...params};
    final db = normalized.remove('db');
    if (normalized['headroomDb'] == null && db != null) {
      normalized['headroomDb'] = db;
    }
    final releaseMs = params['releaseMs'];
    if (releaseMs is num) {
      normalized.putIfAbsent(
        'releaseSeconds',
        () => (releaseMs / 1000.0).clamp(0.00001, 5.0).toDouble(),
      );
    }
    if (effect == kEffectLimiter) {
      normalized.putIfAbsent('enabled', () => false);
      normalized.putIfAbsent('thresholdDb', () => -6.0);
      normalized.putIfAbsent('softKnee', () => 0.95);
      normalized.putIfAbsent('lookaheadFrames', () => 256);
    }
    if (effect == kEffectLoudness) {
      normalized.putIfAbsent('enabled', () => false);
    }
    if (effect == kEffectHeadroom) {
      normalized.putIfAbsent('enabled', () => true);
    }
    return normalized;
  }

  Future<void> _invoke(String method, Object? arguments) async {
    try {
      if (_transport != null) {
        await _transport(method, Map<String, Object?>.from(arguments as Map));
        return;
      }
      await _channel.invokeMethod<void>(method, arguments);
    } catch (error, stack) {
      developer.log(
        '$method failed: $error',
        name: 'panghu.audio_effects',
        error: error,
        stackTrace: stack,
      );
    }
  }
}

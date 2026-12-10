import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/settings_store.dart';
import '../player/player_audio_handler.dart';
import 'audio_effects_service.dart';
import 'models.dart';

const String _keyMaster = '${kAudioEffectsPrefPrefix}masterEnabled';
const String _keyLimiter = '${kAudioEffectsPrefPrefix}limiterEnabled';
const String _keyLoudness = '${kAudioEffectsPrefPrefix}loudnessEnabled';
const String _keyHeadroom = '${kAudioEffectsPrefPrefix}headroomDb';
const String _keySystemDisabled =
    '${kAudioEffectsPrefPrefix}systemEffectsDisabled';
const String _keyAutomix = '${kAudioEffectsPrefPrefix}automixEnabled';
const String _keySpectrum = '${kAudioEffectsPrefPrefix}spectrumEnabled';
const String _keyLimiterParams = '${kAudioEffectsPrefPrefix}limiterParams';
const String _keyLoudnessParams = '${kAudioEffectsPrefPrefix}loudnessParams';

class AudioEffectsNotifier extends Notifier<AudioEffectsState> {
  AudioEffectsNotifier({AudioEffectsService? service})
    : _injectedService = service;

  final AudioEffectsService? _injectedService;
  late SharedPreferences _preferences;
  late AudioEffectsService _service;

  @override
  AudioEffectsState build() {
    _preferences = ref.read(sharedPreferencesProvider);
    _service = _injectedService ??
        AudioEffectsService.withTransport((method, args) {
          return ref.read(playerAudioHandlerProvider).setAudioEffect(method, args);
        });
    final state = AudioEffectsState(
      masterEnabled: _preferences.getBool(_keyMaster) ?? false,
      limiterEnabled: _preferences.getBool(_keyLimiter) ?? false,
      loudnessEnabled: _preferences.getBool(_keyLoudness) ?? false,
      headroomDb: _preferences.getDouble(_keyHeadroom) ?? 0,
      systemEffectsDisabled:
          _preferences.getBool(_keySystemDisabled) ?? false,
      automixEnabled: _preferences.getBool(_keyAutomix) ?? false,
      spectrumEnabled: _preferences.getBool(_keySpectrum) ?? false,
      limiterParams: _readParams(_keyLimiterParams),
      loudnessParams: _readParams(_keyLoudnessParams),
    );
    ref.onDispose(() {});
    return state;
  }

  void setMaster(bool value) =>
      _update(state.copyWith(masterEnabled: value), _dispatchMaster);
  void toggleMaster() => setMaster(!state.masterEnabled);

  void setLimiter(bool value) =>
      _update(state.copyWith(limiterEnabled: value), _dispatchLimiter);
  void toggleLimiter() => setLimiter(!state.limiterEnabled);

  void setLoudness(bool value) =>
      _update(state.copyWith(loudnessEnabled: value), _dispatchLoudness);
  void toggleLoudness() => setLoudness(!state.loudnessEnabled);

  void setAutomix(bool value) => _update(
    state.copyWith(automixEnabled: value),
    (_) => Future<void>.value(),
  );
  void toggleAutomix() => setAutomix(!state.automixEnabled);

  void setSpectrum(bool value) => _update(
    state.copyWith(spectrumEnabled: value),
    (_) => Future<void>.value(),
  );
  void toggleSpectrum() => setSpectrum(!state.spectrumEnabled);

  void setSystemEffectsDisabled(bool value) => _update(
    state.copyWith(systemEffectsDisabled: value),
    (effectState) => _service.setGlobalEffect(
      kEffectMaster,
      <String, Object?>{
        'enabled': !effectState.systemEffectsDisabled,
      },
    ),
  );
  void toggleSystemEffectsDisabled() =>
      setSystemEffectsDisabled(!state.systemEffectsDisabled);

  void setHeadroom(double value) => _update(
    state.copyWith(headroomDb: value.isFinite ? value : 0),
    (effectState) => _service.setHeadroom(<String, Object?>{
      'headroomDb': effectState.headroomDb,
    }),
  );

  /// Replace the full limiter parameter pack. Agreed keys:
  /// `thresholdDb`, `releaseMs`, `makeupDb`.
  void setLimiterParams(EffectParams params) =>
      _update(state.copyWith(limiterParams: _sanitizeParams(params)), _dispatchLimiter);

  /// Replace the full loudness parameter pack. Agreed keys:
  /// `targetDb`, `releaseMs`.
  void setLoudnessParams(EffectParams params) => _update(
    state.copyWith(loudnessParams: _sanitizeParams(params)),
    _dispatchLoudness,
  );

  /// Replay every enabled effect. Call after native proxies become ready or
  /// after a track change (but do not call on every frame).
  Future<void> applyAll() async {
    await Future.wait<void>([
      _dispatchMaster(state),
      _dispatchLimiter(state),
      _dispatchLoudness(state),
    ]);
  }

  Future<void> _dispatchMaster(AudioEffectsState effectState) {
    return _service.setGlobalEffect(
      kEffectMaster,
      <String, Object?>{
        'enabled': effectState.masterEnabled && !effectState.systemEffectsDisabled,
        'headroomDb': effectState.headroomDb,
      },
    );
  }

  Future<void> _dispatchLimiter(AudioEffectsState effectState) {
    return _service.setMasterLimiter(<String, Object?>{
      'enabled': effectState.limiterEnabled,
      ...effectState.limiterParams,
    });
  }

  Future<void> _dispatchLoudness(AudioEffectsState effectState) {
    return _service.setLoudnessNormalization(<String, Object?>{
      'enabled': effectState.loudnessEnabled,
      ...effectState.loudnessParams,
    });
  }

  void _update(
    AudioEffectsState next,
    Future<void> Function(AudioEffectsState state) dispatch,
  ) {
    state = next;
    unawaited(_persist());
    unawaited(dispatch(next));
  }

  Future<void> _persist() {
    final effectState = state;
    return Future.wait<void>([
      _preferences.setBool(_keyMaster, effectState.masterEnabled),
      _preferences.setBool(_keyLimiter, effectState.limiterEnabled),
      _preferences.setBool(_keyLoudness, effectState.loudnessEnabled),
      _preferences.setDouble(_keyHeadroom, effectState.headroomDb),
      _preferences.setBool(
        _keySystemDisabled,
        effectState.systemEffectsDisabled,
      ),
      _preferences.setBool(_keyAutomix, effectState.automixEnabled),
      _preferences.setBool(_keySpectrum, effectState.spectrumEnabled),
      _preferences.setString(
        _keyLimiterParams,
        _encodeParams(effectState.limiterParams),
      ),
      _preferences.setString(
        _keyLoudnessParams,
        _encodeParams(effectState.loudnessParams),
      ),
    ]);
  }

  EffectParams _readParams(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return const <String, Object?>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const <String, Object?>{};
      return _sanitizeParams(decoded);
    } catch (_) {
      return const <String, Object?>{};
    }
  }

  static String _encodeParams(EffectParams params) => jsonEncode(params);

  static EffectParams _sanitizeParams(Object? raw) {
    if (raw is! Map) return const <String, Object?>{};
    final result = <String, Object?>{};
    raw.forEach((key, value) {
      final name = key.toString();
      if (name.isEmpty) return;
      if (value == null ||
          value is String ||
          value is bool ||
          value is num ||
          value is Map ||
          value is List) {
        result[name] = value;
      }
    });
    return Map<String, Object?>.unmodifiable(result);
  }
}

final audioEffectsStoreProvider =
    NotifierProvider<AudioEffectsNotifier, AudioEffectsState>(
      AudioEffectsNotifier.new,
    );

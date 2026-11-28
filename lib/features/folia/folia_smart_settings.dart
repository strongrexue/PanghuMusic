import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/settings_store.dart';

/// Folia "global" tab settings that belong to no single style:
/// 智能动感模式 (smart beat) and 陀螺仪适配 (gyro tilt).
///
/// Blueprint:
/// - `src/types/visualizerModes.ts` — `SmartBeatMode = 'off' |
///   'cached' | 'on'`, `SmartBeatSettings` (mode + per-effect
///   settings), `DEFAULT_SMART_BEAT_SETTINGS` (mode off).
/// - `src/components/visualizer/SmartBeatSettingsCard.tsx` — the
///   mode segmented control on the 全局 tab.
/// - `src/components/visualizer/BeatEffectsGroup.tsx` — each mode's
///   beat effects on the 歌词动画 tab: sonnet's only effect is
///   推镜裂光 (`sonnet.lensTear`, entry.tsx), switch + strength
///   0–2x, 1x the tuned look.
/// - `src/components/visualizer/backgrounds/GyroTiltSettingsCard.tsx`
///   + `src/stores/useGyroSettingsStore.ts` — gyro switch (default
///   on) + gain slider (default 0.4x, 0.2–2.5, step 0.1) + four
///   per-background toggles (scenes / particles / sonic / machi).
///
/// Stored in SharedPreferences like SonnetTuning
/// (`sonnet_tuning.dart`): one JSON string per family, decoded
/// with unknown-key tolerance so a future field never breaks an
/// old stored value.

/// 智能动感模式: whether beats drive the picture (blueprint copy:
/// 商籁、镜台按节拍，时计按鼓点驱动画面).
enum SmartBeatMode {
  /// All pictures exactly as they were; nothing read, nothing run.
  off,

  /// Only already-analysed results; never starts analysis for a
  /// new song. We have no offline analysis pipeline and no stored
  /// beat data at all, so in this app `cached` behaves exactly
  /// like [off] — the drawer says so next to the control.
  cached,

  /// Beat effects play, driven by our live FFT beat detection
  /// (audio_analysis.dart) instead of the blueprint's offline
  /// beat_this analysis.
  on,
}

/// 智能动感模式 + sonnet's beat effect 推镜裂光.
class SmartBeatSettings {
  const SmartBeatSettings({
    this.mode = SmartBeatMode.off,
    this.lensTearEnabled = true,
    this.lensTearStrength = 1,
  });

  static const SmartBeatSettings defaults = SmartBeatSettings();

  /// 0–2x, 1x the look the blueprint tuned it to
  /// (BeatEffectsGroup.tsx: 0..2x, 1x in the middle).
  static double clampStrength(double value) =>
      value.isFinite ? value.clamp(0, 2).toDouble() : 1;

  factory SmartBeatSettings.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return defaults;
    final modeRaw = json['mode'];
    final mode = switch (modeRaw) {
      'cached' => SmartBeatMode.cached,
      'on' => SmartBeatMode.on,
      _ => SmartBeatMode.off,
    };
    return SmartBeatSettings(
      mode: mode,
      lensTearEnabled: json['lensTearEnabled'] is bool
          ? json['lensTearEnabled'] as bool
          : true,
      lensTearStrength: json['lensTearStrength'] is num
          ? clampStrength((json['lensTearStrength'] as num).toDouble())
          : 1,
    );
  }

  static SmartBeatSettings decode(String? raw) {
    if (raw == null) return defaults;
    try {
      return SmartBeatSettings.fromJson(jsonDecode(raw));
    } catch (_) {
      return defaults;
    }
  }

  final SmartBeatMode mode;

  /// 推镜裂光 (`sonnet.lensTear`) on/off. Blueprint default: an
  /// effect with nothing stored plays at strength 1, i.e. on.
  final bool lensTearEnabled;

  /// 推镜裂光 strength, 0–2x.
  final double lensTearStrength;

  /// Beat effects are live only when the mode is [SmartBeatMode.on].
  /// `cached` needs stored beat data we do not have, so it is
  /// inactive here — never compare `mode` in place elsewhere,
  /// read this (blueprint types.ts: read through
  /// `smartBeatActive` / `smartBeatMayAnalyse`).
  bool get active => mode == SmartBeatMode.on;

  SmartBeatSettings copyWith({
    SmartBeatMode? mode,
    bool? lensTearEnabled,
    double? lensTearStrength,
  }) => SmartBeatSettings(
    mode: mode ?? this.mode,
    lensTearEnabled: lensTearEnabled ?? this.lensTearEnabled,
    lensTearStrength: lensTearStrength ?? this.lensTearStrength,
  );

  Map<String, Object?> toJson() => {
    'mode': switch (mode) {
      SmartBeatMode.off => 'off',
      SmartBeatMode.cached => 'cached',
      SmartBeatMode.on => 'on',
    },
    'lensTearEnabled': lensTearEnabled,
    'lensTearStrength': lensTearStrength,
  };

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is SmartBeatSettings &&
      mode == other.mode &&
      lensTearEnabled == other.lensTearEnabled &&
      lensTearStrength == other.lensTearStrength;

  @override
  int get hashCode => Object.hash(mode, lensTearEnabled, lensTearStrength);
}

class SmartBeatSettingsNotifier extends Notifier<SmartBeatSettings> {
  static const _key = 'folia_smart_beat';

  late SharedPreferences _prefs;

  @override
  SmartBeatSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return SmartBeatSettings.decode(_prefs.getString(_key));
  }

  Future<void> update(
    SmartBeatSettings Function(SmartBeatSettings current) patch,
  ) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_key, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = SmartBeatSettings.defaults;
    await _prefs.remove(_key);
  }
}

final smartBeatSettingsProvider =
    NotifierProvider<SmartBeatSettingsNotifier, SmartBeatSettings>(
      SmartBeatSettingsNotifier.new,
    );

/// 陀螺仪适配: the camera follows the phone's tilt.
///
/// Blueprint `gyroTilt.ts`: tilt reads as a small camera offset
/// (azimuth ±9°, elevation ±8°, 1° dead zone, low-pass filtered).
/// Our stage camera is 2D, so the tilt becomes an extra
/// translation (see sonnet_stage.dart); the four per-background
/// toggles from GyroTiltSettingsCard (scenes / particles / sonic /
/// machi) have no counterpart here — scenes and machi are
/// unported styles/backgrounds, the sonic background is unported,
/// and cover particles are not implemented — so they are not
/// stored at all. The gyro drives the sonnet camera only.
class GyroTiltSettings {
  const GyroTiltSettings({this.enabled = true, this.gain = 0.4});

  static const GyroTiltSettings defaults = GyroTiltSettings();

  /// Blueprint gain range 0.2–2.5, step 0.1, default 0.4x
  /// (useGyroSettingsStore.ts).
  static double clampGain(double value) =>
      value.isFinite ? value.clamp(0.2, 2.5).toDouble() : 0.4;

  factory GyroTiltSettings.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return defaults;
    return GyroTiltSettings(
      enabled: json['enabled'] is bool ? json['enabled'] as bool : true,
      gain: json['gain'] is num
          ? clampGain((json['gain'] as num).toDouble())
          : 0.4,
    );
  }

  static GyroTiltSettings decode(String? raw) {
    if (raw == null) return defaults;
    try {
      return GyroTiltSettings.fromJson(jsonDecode(raw));
    } catch (_) {
      return defaults;
    }
  }

  /// Switch default on (useGyroSettingsStore.ts).
  final bool enabled;

  /// 倾斜灵敏度, 0.2–2.5x, default 0.40x.
  final double gain;

  GyroTiltSettings copyWith({bool? enabled, double? gain}) =>
      GyroTiltSettings(
        enabled: enabled ?? this.enabled,
        gain: gain ?? this.gain,
      );

  Map<String, Object?> toJson() => {'enabled': enabled, 'gain': gain};

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is GyroTiltSettings &&
      enabled == other.enabled &&
      gain == other.gain;

  @override
  int get hashCode => Object.hash(enabled, gain);
}

class GyroTiltSettingsNotifier extends Notifier<GyroTiltSettings> {
  static const _key = 'folia_gyro_tilt';

  late SharedPreferences _prefs;

  @override
  GyroTiltSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return GyroTiltSettings.decode(_prefs.getString(_key));
  }

  Future<void> update(
    GyroTiltSettings Function(GyroTiltSettings current) patch,
  ) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_key, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = GyroTiltSettings.defaults;
    await _prefs.remove(_key);
  }
}

final gyroTiltSettingsProvider =
    NotifierProvider<GyroTiltSettingsNotifier, GyroTiltSettings>(
      GyroTiltSettingsNotifier.new,
    );

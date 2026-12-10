/// MethodChannel used by every audio-effect command in this feature.
const String kAudioEffectsChannel = 'panghu_music/audio_effects';

/// Effect names accepted by `setGlobalEffect(effect, params)`.
const String kEffectHeadroom = 'headroom';
const String kEffectLimiter = 'limiter';
const String kEffectLoudness = 'loudness';
const String kEffectMaster = 'master';

const Set<String> kSupportedGlobalEffects = {
  kEffectHeadroom,
  kEffectLimiter,
  kEffectLoudness,
  kEffectMaster,
};

/// SharedPreferences key prefix. Individual keys are appended to this.
const String kAudioEffectsPrefPrefix = 'panghu.audio_effects.';

/// Serializable native parameter pack. Keys are the agreed contract with the
/// three platform proxies and must stay stable:
/// `thresholdDb`, `releaseMs`, `targetDb`, `makeupDb`, `db`.
typedef EffectParams = Map<String, Object?>;

/// Immutable snapshot of every persisted toggle/parameter in this feature.
class AudioEffectsState {
  const AudioEffectsState({
    this.masterEnabled = false,
    this.limiterEnabled = false,
    this.loudnessEnabled = false,
    this.headroomDb = 0,
    this.systemEffectsDisabled = false,
    this.automixEnabled = false,
    this.spectrumEnabled = false,
    this.limiterParams = const <String, Object?>{},
    this.loudnessParams = const <String, Object?>{},
  });

  final bool masterEnabled;
  final bool limiterEnabled;
  final bool loudnessEnabled;
  final double headroomDb;
  final bool systemEffectsDisabled;
  final bool automixEnabled;
  final bool spectrumEnabled;
  final EffectParams limiterParams;
  final EffectParams loudnessParams;

  AudioEffectsState copyWith({
    bool? masterEnabled,
    bool? limiterEnabled,
    bool? loudnessEnabled,
    double? headroomDb,
    bool? systemEffectsDisabled,
    bool? automixEnabled,
    bool? spectrumEnabled,
    EffectParams? limiterParams,
    EffectParams? loudnessParams,
  }) {
    return AudioEffectsState(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      limiterEnabled: limiterEnabled ?? this.limiterEnabled,
      loudnessEnabled: loudnessEnabled ?? this.loudnessEnabled,
      headroomDb: headroomDb ?? this.headroomDb,
      systemEffectsDisabled:
          systemEffectsDisabled ?? this.systemEffectsDisabled,
      automixEnabled: automixEnabled ?? this.automixEnabled,
      spectrumEnabled: spectrumEnabled ?? this.spectrumEnabled,
      limiterParams: limiterParams ?? this.limiterParams,
      loudnessParams: loudnessParams ?? this.loudnessParams,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'masterEnabled': masterEnabled,
    'limiterEnabled': limiterEnabled,
    'loudnessEnabled': loudnessEnabled,
    'headroomDb': headroomDb,
    'systemEffectsDisabled': systemEffectsDisabled,
    'automixEnabled': automixEnabled,
    'spectrumEnabled': spectrumEnabled,
    'limiterParams': limiterParams,
    'loudnessParams': loudnessParams,
  };

  factory AudioEffectsState.fromJson(Map<String, dynamic> json) {
    return AudioEffectsState(
      masterEnabled: json['masterEnabled'] as bool? ?? false,
      limiterEnabled: json['limiterEnabled'] as bool? ?? false,
      loudnessEnabled: json['loudnessEnabled'] as bool? ?? false,
      headroomDb: _readDouble(json['headroomDb']) ?? 0,
      systemEffectsDisabled: json['systemEffectsDisabled'] as bool? ?? false,
      automixEnabled: json['automixEnabled'] as bool? ?? false,
      spectrumEnabled: json['spectrumEnabled'] as bool? ?? false,
      limiterParams: _readParams(json['limiterParams']),
      loudnessParams: _readParams(json['loudnessParams']),
    );
  }
}

EffectParams _readParams(Object? raw) {
  if (raw is! Map) return const <String, Object?>{};
  return Map<String, Object?>.unmodifiable(
    raw.map((key, value) => MapEntry(key.toString(), value)),
  );
}

double? _readDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

/// A Kugou sound-effect catalogue entry.
class SoundEffectItem {
  const SoundEffectItem({
    required this.id,
    required this.name,
    required this.classify,
    required this.presetName,
    this.tagName = '',
    this.author = '',
    this.intro = '',
    this.iconUrl,
    this.soundUrl,
    this.userCount = 0,
    this.isFree = false,
  });

  final String id;
  final String name;
  /// 2 = official Viper effects, 3 = community effects.
  final int classify;
  /// Id of the matching 10-band master preset (see `mapToMasterPreset`).
  final String presetName;
  final String tagName;
  final String author;
  final String intro;
  final String? iconUrl;
  /// Upstream impulse-response asset URL; kept as metadata only, never downloaded.
  final String? soundUrl;
  final int userCount;
  final bool isFree;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'classify': classify,
    'presetName': presetName,
    'tagName': tagName,
    'author': author,
    'intro': intro,
    'iconUrl': iconUrl,
    'soundUrl': soundUrl,
    'userCount': userCount,
    'isFree': isFree,
  };
}

/// A spectrum frame for visualisation only.
class SpectrumData {
  const SpectrumData({required this.bands, required this.timestampMs});

  /// Normalised magnitudes in the range 0..1.
  final List<double> bands;
  final int timestampMs;
}

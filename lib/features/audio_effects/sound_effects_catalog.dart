import '../../core/sdk/internal/sdk_http.dart';
import 'models.dart';

/// Semantic master-preset identifiers. These IDs match the `builtin.*` ids
/// in `lib/features/equalizer/equalizer_store.dart`; the UI can feed them to
/// `equalizerProvider.notifier.applyPreset(...)` by lookup.
const String kPresetNormal = 'builtin.original';
const String kPresetPop = 'builtin.pop';
const String kPresetRock = 'builtin.rock';
const String kPresetJazz = 'builtin.jazz';
const String kPresetClassical = 'builtin.classical';
const String kPresetBass = 'builtin.sub_bass_extension';
const String kPresetTreble = 'builtin.bright';
const String kPresetVocal = 'builtin.clear_vocals';
const String kPresetElectronic = 'builtin.electronic';

/// The nine semantic curve names supported by the master layer.
const List<String> kMasterPresetNames = <String>[
  '正常',
  '流行',
  '摇滚',
  '爵士',
  '古典',
  '重低音',
  '高音增强',
  '人声',
  '电子',
];

const Map<String, String> _presetByLabel = <String, String>{
  '正常': kPresetNormal,
  '原始': kPresetNormal,
  '原声': kPresetNormal,
  '流行': kPresetPop,
  '摇滚': kPresetRock,
  '爵士': kPresetJazz,
  '古典': kPresetClassical,
  '重低音': kPresetBass,
  '低音增强': kPresetBass,
  '超重低音': kPresetBass,
  '高音增强': kPresetTreble,
  '高音': kPresetTreble,
  '人声': kPresetVocal,
  '电子': kPresetElectronic,
};

final RegExp _premiumAssetPattern = RegExp(r'\.(irs|vpf)\b', caseSensitive: false);

/// Kugou effect-library catalogue. Only semantic metadata is requested and
/// stored: no .irs / VPF asset is downloaded or referenced.
class SoundEffectCatalog {
  SoundEffectCatalog._();

  /// Override this with a loader that already knows a verified catalogue URL.
  /// We intentionally do not guess the endpoint: an unknown URL must never
  /// turn into a live (possibly signed) request from this feature.
  static Future<List<SoundEffectItem>> fetch({
    SdkJsonLoader? loader,
    String? url,
    Map<String, String>? headers,
  }) async {
    final endpoint = url?.trim();
    if (endpoint == null || endpoint.isEmpty || loader == null) {
      return const <SoundEffectItem>[];
    }
    if (_premiumAssetPattern.hasMatch(endpoint)) {
      return const <SoundEffectItem>[];
    }
    final dynamic raw;
    try {
      raw = await loader(endpoint, headers: headers);
    } catch (_) {
      return const <SoundEffectItem>[];
    }
    return parse(raw);
  }

  /// Parse catalogue JSON with a stable shape regardless of the response
  /// wrapper (`data.list`, `data.effects`, `effects`, or a bare list).
  static List<SoundEffectItem> parse(Object? raw) {
    final records = _unwrap(raw);
    final result = <SoundEffectItem>[];
    final seen = <String>{};
    for (final record in records) {
      if (record is! Map) continue;
      final id = record['id']?.toString().trim() ?? '';
      final name = record['name']?.toString().trim() ?? '';
      if (id.isEmpty || name.isEmpty) continue;
      // Member-only impulse-response / Viper preset packs are filtered out
      // at the semantic level — we never issue a request for their assets.
      if (_premiumAssetPattern.hasMatch(id) ||
          _premiumAssetPattern.hasMatch(name)) {
        continue;
      }
      final classify = int.tryParse(record['classify']?.toString() ?? '') ?? 2;
      if (classify != 2 && classify != 3) continue;
      final preset = mapToMasterPreset(name) ?? kPresetNormal;
      if (!seen.add(id)) continue;
      result.add(
        SoundEffectItem(
          id: id,
          name: name,
          classify: classify,
          presetName: preset,
        ),
      );
    }
    return List<SoundEffectItem>.unmodifiable(result);
  }

  /// Map a Kugou effect name to one of the nine master curves.
  /// Returns a `builtin.*` preset id, or null when the name is unknown.
  static String? mapToMasterPreset(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty || _premiumAssetPattern.hasMatch(normalized)) {
      return null;
    }
    for (final entry in _presetByLabel.entries) {
      if (normalized.contains(entry.key) || entry.key.contains(normalized)) {
        return entry.value;
      }
    }
    final latin = <RegExp, String>{
      RegExp(r'\bpop\b|流行'): kPresetPop,
      RegExp(r'\brock\b|摇滚'): kPresetRock,
      RegExp(r'\bjazz\b|爵士'): kPresetJazz,
      RegExp(r'classical|古典'): kPresetClassical,
      RegExp(r'bass|低音'): kPresetBass,
      RegExp(r'treble|high|高音'): kPresetTreble,
      RegExp(r'vocal|voice|人声|女声|男声'): kPresetVocal,
      RegExp(r'electronic|电音|电子'): kPresetElectronic,
    };
    for (final entry in latin.entries) {
      if (entry.key.hasMatch(normalized)) return entry.value;
    }
    return null;
  }

  static List<dynamic> _unwrap(Object? raw) {
    if (raw is List) return raw;
    if (raw is! Map) return const <dynamic>[];
    for (final key in ['data', 'result', 'list', 'effects']) {
      final child = raw[key];
      if (child is List) return child;
      if (child is Map) return _unwrap(child);
    }
    return const <dynamic>[];
  }
}

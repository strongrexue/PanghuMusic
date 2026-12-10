import '../../core/sdk/internal/sdk_http.dart';
import '../../core/sdk/kg_sound_sdk.dart';
import 'models.dart';

/// Semantic master-preset identifiers. These IDs match the `builtin.*` ids
/// in `lib/features/equalizer/equalizer_store.dart`; the UI can feed them to
/// `equalizerProvider.notifier.applyPreset(...)` by lookup.
const String kPresetNormal = 'builtin.viper_normal';
const String kPresetPop = 'builtin.viper_pop';
const String kPresetRock = 'builtin.viper_rock';
const String kPresetJazz = 'builtin.viper_jazz';
const String kPresetClassical = 'builtin.viper_classical';
const String kPresetBass = 'builtin.viper_bass';
const String kPresetTreble = 'builtin.viper_treble';
const String kPresetVocal = 'builtin.viper_vocal';
const String kPresetElectronic = 'builtin.viper_electronic';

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

/// 酷狗官方音效库目录（蝰蛇官方 + 社区）。
/// 只读取列表元数据并映射为母带 EQ 预设：不下载、不加载 `.irs` / `.vpf`。
class SoundEffectCatalog {
  SoundEffectCatalog._();

  /// [loader]/[url] 仅用于测试注入；默认走内置的酷狗官方数据源。
  static Future<List<SoundEffectItem>> fetch({
    SdkJsonLoader? loader,
    String? url,
    Map<String, String>? headers,
  }) async {
    final endpoint = url?.trim();
    if (endpoint != null && endpoint.isNotEmpty) {
      if (loader == null || _premiumAssetPattern.hasMatch(endpoint)) {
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
    final records = await KgSoundSdk.fetchSoundList(loader: loader);
    return parse(records);
  }

  /// Parse catalogue JSON with a stable shape regardless of the response
  /// wrapper (`status/data` list, `data.list`, `data.effects`, bare list, or a
  /// pre-unwrapped list of maps from [KgSoundSdk]).
  static List<SoundEffectItem> parse(Object? raw) {
    final records = _unwrap(raw);
    final result = <SoundEffectItem>[];
    final seen = <String>{};
    for (final record in records) {
      if (record is! Map) continue;
      String str(String key) {
        final v = record[key];
        if (v == null) return '';
        if (v is Map || v is List) return '';
        return v.toString().trim();
      }

      final nested = record['sound'];
      final soundMap = nested is Map ? nested : null;
      String value(String key) {
        final top = str(key);
        if (top.isNotEmpty) return top;
        final inner = soundMap?[key];
        if (inner == null) return '';
        return inner.toString().trim();
      }

      var id = value('id');
      if (id.isEmpty) id = str('model_id');
      if (id.isEmpty) id = str('brand_id');
      var name = value('name');
      if (name.isEmpty) name = str('model');
      if (id.isEmpty || name.isEmpty) continue;
      if (_premiumAssetPattern.hasMatch(id) ||
          _premiumAssetPattern.hasMatch(name)) {
        continue;
      }
      final classify = int.tryParse(str('classify')) ?? 3;
      if (classify != 2 && classify != 3) continue;
      final preset = mapToMasterPreset(name) ?? kPresetNormal;
      if (!seen.add(id)) continue;

      final soundUrl = value('sound');
      final privilege = int.tryParse(value('privilege'));
      final unlocked = int.tryParse(str('is_unlocked'));
      final isFree = (privilege == null || privilege == 0) &&
          (unlocked == null || unlocked != 0) &&
          soundUrl.isNotEmpty;
      final iconUrl = value('icon_url').isNotEmpty
          ? value('icon_url')
          : (str('model_icon').isNotEmpty ? str('model_icon') : str('logo'));
      final labels = <String>[];
      final rawLabels = record['label'];
      if (rawLabels is List) {
        for (final l in rawLabels) {
          if (l != null && l.toString().isNotEmpty) labels.add(l.toString());
        }
      }
      final tagName = str('tag_name').isNotEmpty
          ? str('tag_name')
          : (labels.isNotEmpty ? labels.join(' / ') : '');

      result.add(
        SoundEffectItem(
          id: id,
          name: name,
          classify: classify,
          presetName: preset,
          tagName: tagName,
          author: str('author').isNotEmpty ? str('author') : str('brand_name'),
          intro: str('intro').isNotEmpty ? str('intro') : str('model'),
          iconUrl: iconUrl.isEmpty ? null : iconUrl,
          soundUrl: soundUrl.isEmpty ? null : soundUrl,
          userCount: int.tryParse(str('user_count')) ?? 0,
          isFree: isFree,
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
    final data = raw['data'];
    if (data is List) return data;
    for (final key in ['data', 'result', 'list', 'effects']) {
      final child = raw[key];
      if (child is List) return child;
      if (child is Map) return _unwrap(child);
    }
    return const <dynamic>[];
  }
}

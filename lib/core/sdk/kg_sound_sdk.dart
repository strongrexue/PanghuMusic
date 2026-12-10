import 'internal/crypto_util.dart';
import 'internal/sdk_http.dart';

/// 酷狗官方音效库数据源（蝰蛇官方 + 社区音效）。
///
/// 对应 md3Music 的 `/get/model` 模块：上游为
/// `GET https://gateway.kugou.com/ocean/v6/sound/list`，按 Android 概念版
/// 签名。客户端只读取列表元数据；音效应用仍由母带均衡器预设承担，不下载
/// 也不加载 `.irs` / `.vpf` 文件。
class KgSoundSdk {
  KgSoundSdk._();

  static const String _routeSeed =
      'LnT6xpN3khm36zse0QzvmgTZ3waWdRSA';
  static const String _userAgent =
      'Android15-1070-11083-46-0-DiscoveryDRADProtocol-wifi';
  static const String _path = '/ocean/v6/sound/list';

  /// 拉取音效列表。注入 [loader] 可脱离网络测试。
  static Future<List<Map<String, dynamic>>> fetchSoundList({
    int sort = 2,
    int page = 1,
    int pagesize = 30,
    SdkJsonLoader? loader,
    int? clienttime,
  }) async {
    final params = <String, String>{
      'dfid': '-',
      'mid': '-',
      'uuid': '-',
      'appid': '3116',
      'clientver': '11440',
      'clienttime': (clienttime ?? DateTime.now().millisecondsSinceEpoch ~/ 1000)
          .toString(),
      'super_vip': '1',
      'sound_ver': '2',
      'page': '$page',
      'pagesize': '$pagesize',
      'apiver': '3',
      'classify': '2,3',
      'plat': '2',
      'privilege': '1',
      'sort': '$sort',
    };
    final signature = signParams(params);
    final query = <String, String>{...params, 'signature': signature};
    final uri = Uri.https('gateway.kugou.com', _path, query);
    final read = loader ?? SdkHttp.getJson;
    final raw = await read(
      uri.toString(),
      headers: <String, String>{
        'User-Agent': _userAgent,
        'dfid': '-',
        'mid': '-',
        'clienttime': params['clienttime']!,
        'kg-rc': '1',
        'kg-thash': '5d816a0',
        'kg-rec': '1',
        'kg-rf': 'B9EDA08A64250DEFFBCADDEE00F8F25F',
      },
    );
    return _unwrap(raw);
  }

  /// Android 概念版签名：`md5(seed + sorted(key=value) + seed)`，空 body。
  static String signParams(Map<String, String> params) {
    final keys = params.keys.toList()..sort();
    final joined = keys.map((k) => '$k=${params[k] ?? ''}').join();
    return CryptoUtil.md5Hex('$_routeSeed$joined$_routeSeed');
  }

  static List<Map<String, dynamic>> _unwrap(Object? raw) {
    if (raw is! Map) return const <Map<String, dynamic>>[];
    if (raw['status'] != null && raw['status'].toString() != '1') {
      return const <Map<String, dynamic>>[];
    }
    final data = raw['data'];
    if (data is! List) return const <Map<String, dynamic>>[];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }
}

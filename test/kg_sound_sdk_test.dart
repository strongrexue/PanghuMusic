import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/core/sdk/kg_sound_sdk.dart';
import 'package:panghu_music/features/audio_effects/sound_effects_catalog.dart';

void main() {
  group('KgSoundSdk', () {
    test('signature matches the md3 Android concept formula', () {
      const params = <String, String>{
        'dfid': '-',
        'mid': '-',
        'uuid': '-',
        'appid': '3116',
        'clientver': '11440',
        'clienttime': '1700000000',
        'super_vip': '1',
        'sound_ver': '2',
        'page': '1',
        'pagesize': '30',
        'apiver': '3',
        'classify': '2,3',
        'plat': '2',
        'privilege': '1',
        'sort': '2',
      };
      expect(
        KgSoundSdk.signParams(params),
        'f8d32f12efdcafcb148f67f2c589ca5a',
      );
    });

    test('fetch builds signed upstream URL and unpacks data', () async {
      String? capturedUrl;
      Map<String, String>? capturedHeaders;
      final items = await KgSoundSdk.fetchSoundList(
        clienttime: 1700000000,
        loader: (url, {headers}) async {
          capturedUrl = url;
          capturedHeaders = headers;
          return {
            'status': 1,
            'data': [
              {'id': 1, 'name': '流行蝰蛇', 'classify': 2},
            ],
          };
        },
      );
      final uri = Uri.parse(capturedUrl!);
      expect(uri.host, 'gateway.kugou.com');
      expect(uri.path, '/ocean/v6/sound/list');
      expect(uri.queryParameters['clienttime'], '1700000000');
      expect(uri.queryParameters['classify'], '2,3');
      expect(uri.queryParameters['signature'], isNotEmpty);
      expect(capturedHeaders!['User-Agent'], contains('Android15'));
      expect(items.length, 1);
      expect(items.first['name'], '流行蝰蛇');
    });
  });

  group('SoundEffectCatalog', () {
    test('parses real upstream fields into effect items', () {
      final raw = {
        'status': 1,
        'data': [
          {
            'id': 101,
            'name': '超重低音',
            'classify': 2,
            'tag_name': '蝰蛇官方',
            'author': '酷狗',
            'intro': '增强低频',
            'sound': 'https://example.com/free.irs',
            'privilege': 0,
            'user_count': '12345',
            'label': ['低音', '动感'],
          },
          {
            'id': 102,
            'name': '会员专属',
            'classify': 3,
            'sound': 'https://example.com/vip.vpf',
            'privilege': 1,
          },
        ],
      };
      final items = SoundEffectCatalog.parse(raw);
      expect(items.length, 2);
      final first = items.first;
      expect(first.presetName, 'builtin.viper_bass');
      expect(first.tagName, '蝰蛇官方');
      expect(first.author, '酷狗');
      expect(first.isFree, isTrue);
      expect(first.soundUrl, isNotNull);
      final second = items[1];
      expect(second.isFree, isFalse);
    });

    test('keeps backwards-compatible bare-list parsing', () {
      final raw = [
        {
          'id': 'x',
          'name': '人声',
          'classify': '3',
        },
      ];
      final items = SoundEffectCatalog.parse(raw);
      expect(items.single.presetName, 'builtin.viper_vocal');
    });

    test('fetch uses the real SDK when no loader url is provided', () async {
      final items = await SoundEffectCatalog.fetch(
        loader: (url, {headers}) async {
          expect(url, contains('/ocean/v6/sound/list'));
          return {
            'status': 1,
            'data': [
              {'id': 7, 'name': '摇滚现场', 'classify': 3},
            ],
          };
        },
      );
      expect(items.single.presetName, 'builtin.viper_rock');
    });
  });
}

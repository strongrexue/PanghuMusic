import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_b_group_params.dart';

void main() {
  group('kBGroupParamSpecs', () {
    test('B 组 13 样式全部有专属 schema，kinetic 为空表', () {
      final expected = <String>{
        'cadenza', 'claddagh', 'cappella', 'monet', 'hanabi', 'tempera',
        'lumiere', 'metaphor', 'pendolo', 'diorama', 'nebbia', 'machi',
        'kinetic',
      };
      expect(kBGroupParamSpecs.keys.toSet(), expected);
      expect(kBGroupParamSpecs['kinetic'], isEmpty);
      for (final entry in kBGroupParamSpecs.entries) {
        if (entry.key == 'kinetic') continue;
        expect(entry.value, isNotEmpty, reason: '${entry.key} 不应为空表');
      }
    });

    test('每个参数 key 在样式内唯一', () {
      for (final entry in kBGroupParamSpecs.entries) {
        final keys = entry.value.map((p) => p.key).toList();
        expect(keys.length, keys.toSet().length,
            reason: '${entry.key} 有重复 key');
      }
    });

    test('slider 默认值在范围内；options 默认值在选项内', () {
      for (final entry in kBGroupParamSpecs.entries) {
        for (final p in entry.value) {
          if (p.kind == FoliaParamKind.slider) {
            final v = (p.defaultValue as num).toDouble();
            expect(v, greaterThanOrEqualTo(p.min), reason: '${entry.key}.${p.key}');
            expect(v, lessThanOrEqualTo(p.max), reason: '${entry.key}.${p.key}');
          } else if (p.kind == FoliaParamKind.options) {
            expect(p.options, contains(p.defaultValue),
                reason: '${entry.key}.${p.key}');
          }
        }
      }
    });
  });

  group('FoliaBGroupTunings', () {
    test('未设置的值回落到 fallback', () {
      const t = FoliaBGroupTunings();
      expect(t.d('monet', 'fontScale', 1.2), 1.2);
      expect(t.b('cappella', 'showEmoMessages', true), isTrue);
      expect(t.s('hanabi', 'colorMode', 'mixed'), 'mixed');
    });

    test('withValue 只存非默认值，等于默认值时移除该项', () {
      const t = FoliaBGroupTunings();
      final a = t.withValue('monet', 'fontScale', 1.5);
      expect(a.d('monet', 'fontScale', 1.2), 1.5);
      expect(a.b('monet', 'mirrorLayout', false), isFalse);
      final b = a.withValue('monet', 'fontScale', 1.2);
      expect(b, t);
      expect(b.toJson(), isEmpty);
    });

    test('resetStyle 只清指定样式', () {
      final t = FoliaBGroupTunings()
          .withValue('monet', 'fontScale', 1.5)
          .withValue('hanabi', 'colorMode', 'red');
      final reset = t.resetStyle('monet');
      expect(reset.d('monet', 'fontScale', 1.2), 1.2);
      expect(reset.s('hanabi', 'colorMode', 'mixed'), 'red');
    });

    test('encode/decode 往返保留非默认值', () {
      final t = FoliaBGroupTunings()
          .withValue('monet', 'fontScale', 1.35)
          .withValue('cappella', 'showEmoMessages', false);
      final decoded = FoliaBGroupTunings.decode(t.encode());
      expect(decoded.d('monet', 'fontScale', 1.2), 1.35);
      expect(decoded.b('cappella', 'showEmoMessages', true), isFalse);
    });

    test('decode 丢弃未知样式/key 与越界/错类型值', () {
      final decoded = FoliaBGroupTunings.decode(
        '{"unknown":{"x":1},"monet":{"fontScale":999,"bogus":1},'
        '"hanabi":{"colorMode":"???"}}',
      );
      expect(decoded.toJson(), isEmpty);
    });

    test('decode 对损坏 JSON 回落默认', () {
      expect(FoliaBGroupTunings.decode('not json'), FoliaBGroupTunings.defaults);
      expect(FoliaBGroupTunings.decode(null), FoliaBGroupTunings.defaults);
    });

    test('JSON 数字 int/double 兼容', () {
      final decoded = FoliaBGroupTunings.decode('{"monet":{"fontScale":1.25}}');
      expect(decoded.d('monet', 'fontScale', 1.2), 1.25);
    });
  });
}

import 'package:test/test.dart';

import 'package:panghu_music/features/folia/folia_syllable_timing.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

void main() {
  group('FoliaSyllable', () {
    test('== / hashCode / toString', () {
      const a = FoliaSyllable(text: '你', startMs: 0, endMs: 100);
      const b = FoliaSyllable(text: '你', startMs: 0, endMs: 100);
      const c = FoliaSyllable(text: '好', startMs: 0, endMs: 100);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(
        a.toString(),
        'FoliaSyllable(text: 你, startMs: 0, endMs: 100)',
      );
    });
  });

  group('syllablesForWord', () {
    test('CJK 每字一音节且时间均分（无损映射）', () {
      final result = syllablesForWord('你好世界', 0, 1000);
      expect(
        result,
        equals([
          FoliaSyllable(text: '你', startMs: 0, endMs: 250),
          FoliaSyllable(text: '好', startMs: 250, endMs: 500),
          FoliaSyllable(text: '世', startMs: 500, endMs: 750),
          FoliaSyllable(text: '界', startMs: 750, endMs: 1000),
        ]),
      );
    });

    test('日文假名与韩文同样按字符切分', () {
      expect(
        syllablesForWord('こんにちは', 0, 500).map((s) => s.text).toList(),
        equals(['こ', 'ん', 'に', 'ち', 'は']),
      );
      expect(
        syllablesForWord('한국', 0, 200).map((s) => s.text).toList(),
        equals(['한', '국']),
      );
    });

    test('英文按字素近似切分并均分时间（非真实音节库）', () {
      final result = syllablesForWord('hello', 100, 600);
      expect(
        result,
        equals([
          FoliaSyllable(text: 'h', startMs: 100, endMs: 200),
          FoliaSyllable(text: 'e', startMs: 200, endMs: 300),
          FoliaSyllable(text: 'l', startMs: 300, endMs: 400),
          FoliaSyllable(text: 'l', startMs: 400, endMs: 500),
          FoliaSyllable(text: 'o', startMs: 500, endMs: 600),
        ]),
      );
    });

    test('组合字符与 ZWJ 序列合并为单字素', () {
      expect(
        syllablesForWord('e\u0301', 0, 100),
        equals([FoliaSyllable(text: 'e\u0301', startMs: 0, endMs: 100)]),
      );
      expect(
        syllablesForWord('\u{1F468}\u200D\u{1F469}\u200D\u{1F467}', 0, 90),
        equals([
          FoliaSyllable(
            text: '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}',
            startMs: 0,
            endMs: 90,
          ),
        ]),
      );
    });

    test('混合文本逐 rune 判定，CJK 不与拉丁字素合并', () {
      final result = syllablesForWord('你a好', 0, 900);
      expect(
        result,
        equals([
          FoliaSyllable(text: '你', startMs: 0, endMs: 300),
          FoliaSyllable(text: 'a', startMs: 300, endMs: 600),
          FoliaSyllable(text: '好', startMs: 600, endMs: 900),
        ]),
      );
    });

    test('空文本返回空表', () {
      expect(syllablesForWord('', 0, 100), isEmpty);
    });

    test('无效时间（end <= start）返回单个原样零时长音节', () {
      expect(
        syllablesForWord('hi', 500, 500),
        equals([FoliaSyllable(text: 'hi', startMs: 500, endMs: 500)]),
      );
      expect(
        syllablesForWord('hi', 600, 500),
        equals([FoliaSyllable(text: 'hi', startMs: 600, endMs: 600)]),
      );
    });

    test('时间边界连续：首 start=startMs，末 end=endMs，相邻无缝', () {
      for (final text in ['你好世界', 'hello', '你a好', 'abc']) {
        const startMs = 137;
        const endMs = 1001;
        final result = syllablesForWord(text, startMs, endMs);
        expect(result.first.startMs, startMs, reason: text);
        expect(result.last.endMs, endMs, reason: text);
        for (var i = 1; i < result.length; i++) {
          expect(result[i - 1].endMs, result[i].startMs, reason: text);
        }
      }
    });
  });

  group('syllablesForWords', () {
    test('按 KaraokeWordTiming 批量生成并按顺序拼接', () {
      final result = syllablesForWords([
        const KaraokeWordTiming(text: '你', startMs: 0, endMs: 100),
        const KaraokeWordTiming(text: 'ab', startMs: 100, endMs: 300),
        const KaraokeWordTiming(text: '', startMs: 300, endMs: 400),
      ]);
      expect(
        result,
        equals([
          FoliaSyllable(text: '你', startMs: 0, endMs: 100),
          FoliaSyllable(text: 'a', startMs: 100, endMs: 200),
          FoliaSyllable(text: 'b', startMs: 200, endMs: 300),
        ]),
      );
    });
  });
}

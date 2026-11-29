import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/folia_word_colors.dart';

void main() {
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);
  const green = Color(0xFF00FF00);
  const fallback = Color(0xFFAAAAAA);

  FoliaWordColor wc(String word, Color color) =>
      FoliaWordColor(word: word, color: color);

  group('resolveFoliaWordColor', () {
    test('returns fallback for an empty table', () {
      expect(
        resolveFoliaWordColor('你好', <FoliaWordColor>[], fallback),
        fallback,
      );
    });

    test('returns fallback for a blank token', () {
      expect(
        resolveFoliaWordColor(
          '   ',
          <FoliaWordColor>[wc('你好', red)],
          fallback,
        ),
        fallback,
      );
    });

    test('CJK targetContainsToken: phrase contains token', () {
      final colors = <FoliaWordColor>[wc('怎么忍心', red)];
      // token is a substring of the configured phrase.
      expect(
        resolveFoliaWordColor('忍心', colors, fallback),
        red,
      );
      // configured phrase is NOT contained in a longer token -> fallback.
      expect(
        resolveFoliaWordColor('你怎么忍心啊', colors, fallback),
        fallback,
      );
    });

    test('CJK bidirectionalContains: either direction matches', () {
      final colors = <FoliaWordColor>[wc('忍心', red)];
      expect(
        resolveFoliaWordColor(
          '怎么忍心',
          colors,
          fallback,
          mode: FoliaCjkMatchMode.bidirectionalContains,
        ),
        red,
      );
      expect(
        resolveFoliaWordColor(
          '忍',
          colors,
          fallback,
          mode: FoliaCjkMatchMode.bidirectionalContains,
        ),
        red,
      );
    });

    test('CJK exact: only full equality matches', () {
      final colors = <FoliaWordColor>[wc('忍心', red)];
      expect(
        resolveFoliaWordColor(
          '忍心',
          colors,
          fallback,
          mode: FoliaCjkMatchMode.exact,
        ),
        red,
      );
      expect(
        resolveFoliaWordColor(
          '怎么忍心',
          colors,
          fallback,
          mode: FoliaCjkMatchMode.exact,
        ),
        fallback,
      );
    });

    test('English normalizes lowercase and strips punctuation', () {
      final colors = <FoliaWordColor>[wc('Hello, World!', blue)];
      expect(resolveFoliaWordColor('hello', colors, fallback), blue);
      expect(resolveFoliaWordColor('WORLD', colors, fallback), blue);
      expect(resolveFoliaWordColor('hell', colors, fallback), fallback);
    });

    test('first matching entry wins', () {
      final colors = <FoliaWordColor>[wc('忍心', red), wc('忍心', blue)];
      expect(resolveFoliaWordColor('忍心', colors, fallback), red);
    });
  });

  group('buildFoliaWordColorRanges', () {
    test('empty table / empty line yields no ranges', () {
      expect(buildFoliaWordColorRanges('你好世界', <FoliaWordColor>[]), isEmpty);
      expect(buildFoliaWordColorRanges('', <FoliaWordColor>[wc('你好', red)]),
          isEmpty);
    });

    test('finds CJK phrase offsets (all occurrences)', () {
      final ranges = buildFoliaWordColorRanges(
        '甲乙丙丁，甲乙',
        <FoliaWordColor>[wc('甲乙', red)],
      );
      expect(ranges.length, 2);
      expect(ranges[0].startOffset, 0);
      expect(ranges[0].endOffset, 2);
      expect(ranges[0].color, red);
      expect(ranges[1].startOffset, 5);
      expect(ranges[1].endOffset, 7);
    });

    test('finds English words with normalized matching', () {
      final ranges = buildFoliaWordColorRanges(
        'Hello, world! HELLO',
        <FoliaWordColor>[wc('Hello', blue)],
      );
      // Two "Hello" tokens; "world" not colored.
      expect(ranges.length, 2);
      expect(ranges.every((r) => r.color == blue), isTrue);
      expect(ranges[0].startOffset, 0);
    });

    test('higher priority wins on overlap', () {
      // CJK phrases: longer phrase has higher priority (length).
      final ranges = buildFoliaWordColorRanges(
        '怎么忍心',
        <FoliaWordColor>[
          wc('忍心', red), // priority 2
          wc('怎么忍心', blue), // priority 4 -> wins
        ],
      );
      expect(ranges.length, 1);
      expect(ranges[0].color, blue);
      expect(ranges[0].priority, 4);
    });

    test('ranges are sorted by offset', () {
      final ranges = buildFoliaWordColorRanges(
        '甲乙 你好 丙丁',
        <FoliaWordColor>[wc('丙丁', green), wc('甲乙', red)],
      );
      expect(ranges.length, 2);
      expect(ranges[0].startOffset, lessThan(ranges[1].startOffset));
      expect(ranges[0].color, red);
      expect(ranges[1].color, green);
    });
  });

  group('FoliaTheme.wordColors', () {
    test('defaults to empty', () {
      const theme = FoliaTheme(
        background: Colors.black,
        primary: Colors.white,
        accent: Colors.amber,
      );
      expect(theme.wordColors, isEmpty);
    });

    test('resolveForBrightness preserves wordColors', () {
      final wordColors = <FoliaWordColor>[wc('忍心', red), wc('你好', blue)];
      final theme = FoliaTheme(
        background: Colors.black,
        primary: Colors.white,
        accent: Colors.amber,
        wordColors: wordColors,
      );
      final light = theme.resolveForBrightness(Brightness.light);
      expect(light.wordColors, wordColors);
      expect(light.accent, theme.accent);
      expect(light.name, 'Daylight Default');
      // Dark returns the same instance.
      expect(theme.resolveForBrightness(Brightness.dark), same(theme));
    });

    test('equality and hashCode include wordColors', () {
      const base = (
        background: Colors.black,
        primary: Colors.white,
        accent: Colors.amber,
      );
      final a = FoliaTheme(
        background: base.background,
        primary: base.primary,
        accent: base.accent,
        wordColors: <FoliaWordColor>[wc('忍心', red)],
      );
      final b = FoliaTheme(
        background: base.background,
        primary: base.primary,
        accent: base.accent,
        wordColors: <FoliaWordColor>[wc('忍心', red)],
      );
      final c = FoliaTheme(
        background: base.background,
        primary: base.primary,
        accent: base.accent,
        wordColors: <FoliaWordColor>[wc('忍心', blue)],
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });
  });
}

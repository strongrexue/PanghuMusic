import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/tempera_text_layout.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

const Size _size = Size(900, 1600);
const Color _fallback = Color(0xFF17202A);

List<KaraokeWordTiming> _words([List<String>? texts]) =>
    (texts ?? const <String>['凝彩', 'hello', '世', '界'])
        .asMap()
        .map((index, text) => MapEntry(
              index,
              KaraokeWordTiming(
                text: text,
                startMs: 1000 + index * 500,
                endMs: 1300 + index * 500,
              ),
            ))
        .values
        .toList();

List<TemperaGlyphPlacement> _layout({
  List<KaraokeWordTiming>? words,
  int nowMs = 1200,
  int seed = 20261130,
  Color Function(Offset, int)? pick,
  double glyphMotion = 1,
  double glyphSettleStretch = 0.5,
  bool wholeLineLyrics = false,
  double fontScale = 1,
  List<Rect> avoidRects = const [],
}) =>
    layoutTemperaGlyphs(
      words: words ?? _words(),
      nowMs: nowMs,
      size: _size,
      seed: seed,
      fallbackColor: _fallback,
      pickContrastColor: pick ?? ((_, _) => _fallback),
      glyphMotion: glyphMotion,
      glyphSettleStretch: glyphSettleStretch,
      wholeLineLyrics: wholeLineLyrics,
      fontScale: fontScale,
      avoidRects: avoidRects,
    );

void main() {
  group('tempera text layout', () {
    test('runes split: CJK and emoji are one code point per placement', () {
      final placements = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '凝彩', startMs: 1000, endMs: 2000),
          const KaraokeWordTiming(text: '🎨🎵', startMs: 2000, endMs: 3000),
        ],
        nowMs: 1500,
      );
      expect(placements.map((p) => p.grapheme), containsAll(<String>['凝', '彩', '🎨', '🎵']));
      // '🎨' and '🎵' are each a single rune (emoji); neither is split into surrogate pieces.
      for (final p in placements) {
        expect(p.grapheme.runes.length, 1);
      }
    });

    test('hero word is 1.34..1.6x, others 0.7..0.86x base', () {
      // Unique hero candidate: '凝彩世' has 3 runes, 'a' has 1
      // (maxLength - 1 = 2, so only the first word qualifies).
      const words = <KaraokeWordTiming>[
        KaraokeWordTiming(text: '凝彩世', startMs: 1000, endMs: 2000),
        KaraokeWordTiming(text: 'a', startMs: 2000, endMs: 3000),
      ];
      final base = math.max(
        34.0,
        math.min(150.0, (_size.width / math.max(5.0, 3 * 1.05)) * 1.5),
      );
      // At a late settled frame the motion scale is 1, so fontSize == layout fontSize * wordScale.
      final placements = _layout(words: words, nowMs: 20000);
      final heroSize = placements
          .where((p) => p.grapheme == '凝' || p.grapheme == '彩' || p.grapheme == '世')
          .map((p) => p.fontSize)
          .toList();
      final otherSize = placements
          .where((p) => p.grapheme == 'a')
          .map((p) => p.fontSize)
          .toList();
      expect(heroSize, isNotEmpty);
      expect(otherSize, isNotEmpty);
      // Short words fit without shrinking, so base stays the blueprint value.
      for (final size in heroSize) {
        expect(size / base, inInclusiveRange(1.34, 1.6));
      }
      for (final size in otherSize) {
        expect(size / base, inInclusiveRange(0.7, 0.86));
      }
    });

    test('all seven entrance styles appear across seeds', () {
      final seen = <TemperaEnterStyle>{};
      for (var seed = 1; seed < 400 && seen.length < 7; seed += 1) {
        for (final p in _layout(seed: seed, nowMs: 2500)) {
          seen.add(p.enterStyle);
        }
      }
      expect(seen.length, 7);
      expect(seen, TemperaEnterStyle.values.toSet());
    });

    test('alpha: zero when waiting, increases when active, stable after sung', () {
      final placements = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '唱', startMs: 1000, endMs: 2000),
        ],
        nowMs: 500,
      );
      expect(placements.single.alpha, 0);

      final active = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '唱', startMs: 1000, endMs: 2000),
        ],
        nowMs: 1100,
      ).single.alpha;
      final laterActive = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '唱', startMs: 1000, endMs: 2000),
        ],
        nowMs: 1400,
      ).single.alpha;
      expect(active, greaterThan(0));
      expect(laterActive, greaterThan(active));

      final after = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '唱', startMs: 1000, endMs: 2000),
        ],
        nowMs: 5000,
      ).single.alpha;
      final muchAfter = _layout(
        words: <KaraokeWordTiming>[
          const KaraokeWordTiming(text: '唱', startMs: 1000, endMs: 2000),
        ],
        nowMs: 9000,
      ).single.alpha;
      expect(after, 1);
      expect(muchAfter, 1);
    });

    test('avoidRects contain no glyph positions (boundary allowed)', () {
      final rects = <Rect>[
        const Rect.fromLTWH(300, 500, 300, 200),
        const Rect.fromLTWH(100, 900, 200, 150),
      ];
      final placements = _layout(nowMs: 4000, avoidRects: rects);
      expect(placements, isNotEmpty);
      for (final p in placements) {
        for (final rect in rects) {
          final strictlyInside = p.position.dx > rect.left &&
              p.position.dx < rect.right &&
              p.position.dy > rect.top &&
              p.position.dy < rect.bottom;
          expect(strictlyInside, isFalse, reason: '${p.grapheme} at ${p.position}');
        }
      }
    });

    test('deterministic: same seed yields identical placements', () {
      final a = _layout(seed: 777, nowMs: 2200);
      final b = _layout(seed: 777, nowMs: 2200);
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i += 1) {
        expect(a[i].grapheme, b[i].grapheme);
        expect(a[i].position, b[i].position);
        expect(a[i].fontSize, closeTo(b[i].fontSize, 1e-12));
        expect(a[i].rotation, closeTo(b[i].rotation, 1e-12));
        expect(a[i].alpha, closeTo(b[i].alpha, 1e-12));
        expect(a[i].enterStyle, b[i].enterStyle);
      }
    });

    test('wholeLineLyrics removes per-glyph stagger and keeps positions', () {
      final words = _words();
      final perGlyph = _layout(words: words, nowMs: 1750);
      final wholeLine = _layout(words: words, nowMs: 1750, wholeLineLyrics: true);
      // Both keep the same count and resting positions.
      expect(wholeLine.length, perGlyph.length);
      final wholeAtRest = _layout(words: words, nowMs: 20000, wholeLineLyrics: true);
      final perAtRest = _layout(words: words, nowMs: 20000);
      for (var i = 0; i < wholeAtRest.length; i += 1) {
        expect(wholeAtRest[i].grapheme, perAtRest[i].grapheme);
        expect(wholeAtRest[i].position, perAtRest[i].position);
      }
      // With whole-line pacing all glyphs share the line's reveal clock, so at a mid-line
      // moment every glyph has the same alpha (where staggered glyphs do not).
      final alphas = wholeLine.map((p) => p.alpha).toList();
      expect(alphas.every((a) => (a - alphas.first).abs() < 1e-9), isTrue);
    });

    test('pickContrastColor is called and its color is adopted', () {
      final calls = <Offset>[];
      final indexes = <int>[];
      final placements = _layout(
        nowMs: 3000,
        pick: (position, wordIndex) {
          calls.add(position);
          indexes.add(wordIndex);
          return const Color(0xFFC2543C);
        },
      );
      expect(calls.length, placements.length);
      expect(indexes, isNotEmpty);
      for (final p in placements) {
        expect(p.color, const Color(0xFFC2543C));
      }
    });

    test('empty words returns empty placements and never calls pickContrastColor', () {
      var called = false;
      final result = _layout(
        words: const [],
        pick: (_, _) {
          called = true;
          return const Color(0xFFFFFFFF);
        },
      );
      expect(result, isEmpty);
      expect(called, isFalse);
    });

    test('glyphMotion=0 pins every glyph to its layout position', () {
      final pinned = _layout(nowMs: 1000, glyphMotion: 0);
      final pinnedLater = _layout(nowMs: 6000, glyphMotion: 0);
      expect(pinned.length, pinnedLater.length);
      // glyphMotion=0 zeroes entrance travel and release drift, so the final position
      // is the pure layout position at every time.
      for (var i = 0; i < pinned.length; i += 1) {
        expect(pinned[i].position, closeToOffset(pinnedLater[i].position));
      }
    });
  });
}

Matcher closeToOffset(Offset expected) => _CloseToOffset(expected);

class _CloseToOffset extends Matcher {
  const _CloseToOffset(this._expected);

  final Offset _expected;

  @override
  bool matches(Object? item, Map<dynamic, dynamic> matchState) =>
      item is Offset &&
      (item.dx - _expected.dx).abs() < 1e-9 &&
      (item.dy - _expected.dy).abs() < 1e-9;

  @override
  Description describe(Description description) =>
      description.add('a closeTo Offset of $_expected');
}

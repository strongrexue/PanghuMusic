import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/still_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics() => KaraokeLyrics([
  KaraokeLyricLine(
    startMs: 0,
    endMs: 2000,
    text: '上一行',
    translation: 'Prev line',
  ),
  KaraokeLyricLine(
    startMs: 2000,
    endMs: 4000,
    text: '当前行',
    translation: 'Current line',
  ),
  KaraokeLyricLine(
    startMs: 4000,
    endMs: 6000,
    text: '下一行',
    translation: 'Next line',
  ),
]);

FoliaStageContext _stage(Duration position) => FoliaStageContext(
  lyrics: _lyrics(),
  theme: FoliaTheme.fallback,
  analysis: const Stream.empty(),
  songId: 'still-test',
  positionNow: () => position,
  playingNow: () => false,
);

Future<void> _pump(WidgetTester tester, FoliaStageContext stage) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SizedBox.expand(child: StillStageWidget(stage: stage))),
    ),
  );
}

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

int _alphaOf(Color c) => (c.a * 255).round().clamp(0, 255);

void main() {
  group('StillStageWidget（静止）', () {
    testWidgets('renders prev/current/next with distinct size and opacity',
        (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 3000)));

      expect(find.text('上一行'), findsOneWidget);
      expect(find.text('当前行'), findsOneWidget);
      expect(find.text('下一行'), findsOneWidget);

      final current = _styleOf(tester, '当前行');
      final prev = _styleOf(tester, '上一行');
      final next = _styleOf(tester, '下一行');

      expect(current.fontSize, greaterThan(prev.fontSize!));
      expect(current.fontSize, greaterThan(next.fontSize!));
      expect(_alphaOf(current.color!), greaterThan(_alphaOf(prev.color!)));
      expect(_alphaOf(current.color!), greaterThan(_alphaOf(next.color!)));
      expect(current.fontSize, 40);
      expect(prev.fontSize, 30);
      expect(next.fontSize, 30);
    });

    testWidgets('renders current translation at its own size', (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 3000)));

      expect(find.text('Current line'), findsOneWidget);
      final t = _styleOf(tester, 'Current line');
      expect(t.fontSize, 24);
      expect(_alphaOf(t.color!), lessThan(255));
    });

    testWidgets('moving position switches which line is current',
        (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 3000)));
      expect(_styleOf(tester, '当前行').fontSize, 40);
      expect(_styleOf(tester, '下一行').fontSize, 30);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(
              child: StillStageWidget(
                stage: _stage(const Duration(milliseconds: 5000)),
              ),
            ),
          ),
        ),
      );
      expect(_styleOf(tester, '下一行').fontSize, 40);
      expect(_styleOf(tester, '当前行').fontSize, 30);
    });

    // Regression: the stage page never rebuilds on position ticks, so
    // the widget must drive its own refresh — advancing time alone
    // (no parent rebuild) has to move the current line.
    testWidgets('advancing time alone switches the current line',
        (tester) async {
      var now = const Duration(milliseconds: 3000);
      await _pump(
        tester,
        FoliaStageContext(
          lyrics: _lyrics(),
          theme: FoliaTheme.fallback,
          analysis: const Stream.empty(),
          songId: 'still-test',
          positionNow: () => now,
          playingNow: () => true,
        ),
      );
      expect(_styleOf(tester, '当前行').fontSize, 40);

      now = const Duration(milliseconds: 5000);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_styleOf(tester, '下一行').fontSize, 40);
      expect(_styleOf(tester, '当前行').fontSize, 30);
    });

    testWidgets('lyricsFont settings apply scale and weight', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(
              child: StillStageWidget(
                stage: FoliaStageContext(
                  lyrics: _lyrics(),
                  theme: FoliaTheme.fallback,
                  analysis: const Stream.empty(),
                  songId: 'still-test',
                  positionNow: () => const Duration(milliseconds: 3000),
                  playingNow: () => false,
                  lyricsFont: const FoliaLyricsFontSettings(
                    fontScale: 1.2,
                    fontWeight: 400,
                    customFontFamily: 'CustomFont',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final current = _styleOf(tester, '当前行');
      expect(current.fontSize, 40 * 1.2);
      expect(current.fontWeight, FontWeight.w400);
      expect(current.fontFamily, 'CustomFont');
    });

    test('stillStageStyle exposes id and label', () {
      final style = stillStageStyle();
      expect(style.id, 'still');
      expect(style.label, '静止');
      expect(style.builder, isNotNull);
    });
  });
}

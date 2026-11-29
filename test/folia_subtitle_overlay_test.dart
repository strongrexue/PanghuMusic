import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_subtitle_overlay.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics() => KaraokeLyrics([
  KaraokeLyricLine(
    startMs: 0,
    endMs: 2000,
    text: '第一行',
    translation: 'Line one',
    roman: 'Di Yi Hang',
    words: const [
      KaraokeWordTiming(text: '第一行', startMs: 0, endMs: 2000),
    ],
  ),
  KaraokeLyricLine(
    startMs: 2000,
    endMs: 4000,
    text: '第二行',
    translation: 'Line two',
    roman: 'Di Er Hang',
    words: const [
      KaraokeWordTiming(text: '第二行', startMs: 2000, endMs: 4000),
    ],
  ),
]);

Widget _buildOverlay({
  required KaraokeLyrics lyrics,
  FoliaSubtitleSettings settings = const FoliaSubtitleSettings(),
  FoliaLyricsFontSettings lyricsFont = const FoliaLyricsFontSettings(),
  Duration Function()? positionNow,
  List<Widget> extra = const [],
}) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 800,
        height: 400,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ...extra,
            FoliaSubtitleOverlay(
              lyrics: lyrics,
              theme: FoliaTheme.fallback,
              settings: settings,
              lyricsFont: lyricsFont,
              positionNow: positionNow ?? () => const Duration(milliseconds: 1000),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required KaraokeLyrics lyrics,
  FoliaSubtitleSettings settings = const FoliaSubtitleSettings(),
  Duration Function()? positionNow,
}) async {
  await tester.pumpWidget(
    _buildOverlay(
      lyrics: lyrics,
      settings: settings,
      positionNow: positionNow,
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FoliaSubtitleOverlay', () {
    testWidgets('hidePlayerTranslationSubtitle=true 时不渲染任何字幕',
        (tester) async {
      await _pump(
        tester,
        lyrics: _lyrics(),
        settings: const FoliaSubtitleSettings(
          hidePlayerTranslationSubtitle: true,
          subtitleContentMode: 'translation',
        ),
      );
      expect(find.text('Line one'), findsNothing);
      expect(find.text('Line two'), findsNothing);
      expect(find.text('第一行'), findsNothing);
    });

    testWidgets('有歌词时渲染当前行（translation 模式）', (tester) async {
      await _pump(
        tester,
        lyrics: _lyrics(),
        settings: const FoliaSubtitleSettings(
          subtitleOverlayRows: 2,
          subtitleContentMode: 'translation',
        ),
      );
      expect(find.text('Line one'), findsOneWidget);
      // 下句预览行（upcoming）
      expect(find.text('Line two'), findsOneWidget);
    });

    testWidgets('mode=none 显示当前行原文 + 下句预览，不显示译文', (tester) async {
      await _pump(
        tester,
        lyrics: _lyrics(),
        settings: const FoliaSubtitleSettings(
          subtitleOverlayRows: 2,
          subtitleContentMode: 'none',
        ),
      );
      expect(find.text('第一行'), findsOneWidget);
      expect(find.text('第二行'), findsOneWidget);
      expect(find.text('Line one'), findsNothing);
      expect(find.text('Line two'), findsNothing);
    });

    testWidgets('romanization 模式取罗马音行', (tester) async {
      await _pump(
        tester,
        lyrics: _lyrics(),
        settings: const FoliaSubtitleSettings(
          subtitleContentMode: 'romanization',
        ),
      );
      expect(find.text('Di Yi Hang'), findsOneWidget);
    });

    testWidgets('upcoming 行降级：opacity×0.82、size×0.88', (tester) async {
      await _pump(
        tester,
        lyrics: _lyrics(),
        settings: const FoliaSubtitleSettings(
          subtitleOverlayRows: 2,
          subtitleContentMode: 'none',
          subtitleOverlayOpacity: 1.0,
        ),
      );
      final current = tester.widget<Text>(find.text('第一行'));
      final upcoming = tester.widget<Text>(find.text('第二行'));
      final currentSize = current.style?.fontSize ?? 0;
      final upcomingSize = upcoming.style?.fontSize ?? 0;
      // 当前行不透明度 1.0，upcoming 行 0.82（Color.a 为 0–1 的 double）。
      expect(current.style?.color?.a, closeTo(1.0, 0.01));
      expect(upcoming.style?.color?.a, lessThan(1.0));
      // upcoming 行字号为当前行的 0.88 倍。
      expect(upcomingSize / currentSize, closeTo(0.88, 0.02));
    });

    testWidgets('seek 跟随：positionNow 前移到第二行后当前行切换', (tester) async {
      var position = const Duration(milliseconds: 1000);
      await tester.pumpWidget(
        _buildOverlay(
          lyrics: _lyrics(),
          settings: const FoliaSubtitleSettings(
            subtitleOverlayRows: 1,
            subtitleContentMode: 'none',
          ),
          positionNow: () => position,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('第一行'), findsOneWidget);

      position = const Duration(milliseconds: 2500);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('第二行'), findsOneWidget);
      expect(find.text('第一行'), findsNothing);
    });
  });
}

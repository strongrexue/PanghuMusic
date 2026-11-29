import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics() => KaraokeLyrics([
  KaraokeLyricLine(
    startMs: 0,
    endMs: 2000,
    text: '第一行',
    translation: 'Line one',
    words: const [
      KaraokeWordTiming(text: '第', startMs: 0, endMs: 1000),
      KaraokeWordTiming(text: '一行', startMs: 1000, endMs: 2000),
    ],
  ),
  KaraokeLyricLine(
    startMs: 2000,
    endMs: 4000,
    text: '第二行',
    translation: 'Line two',
    words: const [
      KaraokeWordTiming(text: '第', startMs: 2000, endMs: 3000),
      KaraokeWordTiming(text: '二行', startMs: 3000, endMs: 4000),
    ],
  ),
]);

FoliaStageContext _stage({
  required KaraokeLyrics lyrics,
  FoliaLyricsFontSettings lyricsFont = const FoliaLyricsFontSettings(),
  FoliaSubtitleSettings subtitleSettings = const FoliaSubtitleSettings(),
}) => FoliaStageContext(
  lyrics: lyrics,
  theme: FoliaTheme.fallback,
  analysis: const Stream.empty(),
  songId: 'typography-render-test',
  positionNow: () => const Duration(milliseconds: 1000),
  playingNow: () => false,
  lyricsFont: lyricsFont,
  subtitleSettings: subtitleSettings,
);

Future<void> _pump(WidgetTester tester, FoliaStageContext stage) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 400,
          child: SonnetStageWidget(stage: stage),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('Folia 字幕层渲染', () {
    testWidgets('translation 模式渲染当前行+后续行译文', (tester) async {
      await _pump(
        tester,
        _stage(
          lyrics: _lyrics(),
          subtitleSettings: const FoliaSubtitleSettings(
            subtitleOverlayRows: 2,
            subtitleContentMode: 'translation',
          ),
        ),
      );
      expect(find.text('Line one'), findsOneWidget);
      expect(find.text('Line two'), findsOneWidget);
    });

    testWidgets('隐藏底部字幕层后译文消失', (tester) async {
      await _pump(
        tester,
        _stage(
          lyrics: _lyrics(),
          subtitleSettings: const FoliaSubtitleSettings(
            hidePlayerTranslationSubtitle: true,
            subtitleOverlayRows: 2,
            subtitleContentMode: 'translation',
          ),
        ),
      );
      expect(find.text('Line one'), findsNothing);
      expect(find.text('Line two'), findsNothing);
    });

    testWidgets('none 模式显示当前行原文但不显示译文', (tester) async {
      await _pump(
        tester,
        _stage(
          lyrics: _lyrics(),
          subtitleSettings: const FoliaSubtitleSettings(
            subtitleOverlayRows: 2,
            subtitleContentMode: 'none',
          ),
        ),
      );
      // 蓝本 none → current+next：显示当前行原文 + 下句预览，不显示翻译轨。
      expect(find.text('第一行'), findsOneWidget);
      expect(find.text('第二行'), findsOneWidget);
      expect(find.text('Line one'), findsNothing);
      expect(find.text('Line two'), findsNothing);
    });

    testWidgets('roman 模式取罗马音行', (tester) async {
      final lyrics = KaraokeLyrics([
        KaraokeLyricLine(
          startMs: 0,
          endMs: 2000,
          text: '第一行',
          roman: 'Di Yi Hang',
          words: const [
            KaraokeWordTiming(text: '第一行', startMs: 0, endMs: 2000),
          ],
        ),
      ]);
      await _pump(
        tester,
        _stage(
          lyrics: lyrics,
          subtitleSettings: const FoliaSubtitleSettings(
            subtitleContentMode: 'romanization',
          ),
        ),
      );
      expect(find.text('Di Yi Hang'), findsOneWidget);
    });
  });

  group('Folia 歌词字体注入', () {
    testWidgets('自定义字体族与不透明度应用到歌词', (tester) async {
      await _pump(
        tester,
        _stage(
          lyrics: _lyrics(),
          lyricsFont: const FoliaLyricsFontSettings(
            customFontFamily: 'TestFont',

            lyricsOpacity: 0.5,
          ),
        ),
      );
      // 大字逐字渲染，'第' 是 core 文本；core/CA 副本经 _applyLyricsFont。
      final texts = tester.widgetList<Text>(find.text('第')).toList();
      expect(texts, isNotEmpty);
      // core/CA 副本应用自定义字库；装饰空心字保持蓝本默认字体栈。
      expect(
        texts.any((t) => t.style?.fontFamily == 'TestFont'),
        isTrue,
      );
      // 至少一个 core 副本的 color alpha 被 lyricsOpacity 压低。
      final withColor = texts.where((t) => t.style?.color != null).toList();
      expect(withColor, isNotEmpty);
      expect(
        withColor.any((t) => t.style!.color!.a < 255),
        isTrue,
      );
    });
  });
}

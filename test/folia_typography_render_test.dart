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
    words: const [
      KaraokeWordTiming(text: '第', startMs: 0, endMs: 1000),
      KaraokeWordTiming(text: '一行', startMs: 1000, endMs: 2000),
    ],
  ),
  KaraokeLyricLine(
    startMs: 2000,
    endMs: 4000,
    text: '第二行',
    words: const [
      KaraokeWordTiming(text: '第', startMs: 2000, endMs: 3000),
      KaraokeWordTiming(text: '二行', startMs: 3000, endMs: 4000),
    ],
  ),
]);

FoliaStageContext _stage({
  required KaraokeLyrics lyrics,
  FoliaLyricsFontSettings lyricsFont = const FoliaLyricsFontSettings(),
}) => FoliaStageContext(
  lyrics: lyrics,
  theme: FoliaTheme.fallback,
  analysis: const Stream.empty(),
  songId: 'typography-render-test',
  positionNow: () => const Duration(milliseconds: 1000),
  playingNow: () => false,
  lyricsFont: lyricsFont,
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
  // 底部字幕层的渲染行为已迁移到 FoliaSubtitleOverlay（见
  // test/folia_subtitle_overlay_test.dart），sonnet 不再持有本地字幕层。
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
        withColor.any((t) => t.style!.color!.a < 1.0),
        isTrue,
      );
    });
  });
}

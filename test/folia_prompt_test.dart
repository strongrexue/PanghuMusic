import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/folia_word_colors.dart';
import 'package:panghu_music/features/folia/prompt_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

// 中文按蓝本 promptSegments 词典最长匹配；测试词不在 673 条词典里时按单字切
// （与蓝本 Android WebView 丢 Intl.Segmenter 的回退一致），英文按空格连成词。
KaraokeLyrics _lyrics() => KaraokeLyrics([
  KaraokeLyricLine(
    startMs: 0,
    endMs: 2000,
    text: '第一句歌词',
    words: const [
      KaraokeWordTiming(text: '第一句', startMs: 0, endMs: 900),
      KaraokeWordTiming(text: '歌词', startMs: 900, endMs: 2000),
    ],
  ),
  KaraokeLyricLine(
    startMs: 2000,
    endMs: 4000,
    text: 'second line words',
    words: const [
      KaraokeWordTiming(text: 'second', startMs: 2000, endMs: 2800),
      KaraokeWordTiming(text: 'line', startMs: 2800, endMs: 3300),
      KaraokeWordTiming(text: 'words', startMs: 3300, endMs: 4000),
    ],
  ),
]);

KaraokeLyrics _lyricsNoTimings() => KaraokeLyrics([
  KaraokeLyricLine(startMs: 1000, endMs: 3000, text: '无逐词时间的一句'),
]);

FoliaStageContext _stage(
  Duration position, {
  KaraokeLyrics? lyrics,
  bool playing = false,
  FoliaLyricsFontSettings? lyricsFont,
}) =>
    FoliaStageContext(
      lyrics: lyrics ?? _lyrics(),
      theme: FoliaTheme.fallback,
      analysis: const Stream.empty(),
      songId: 'prompt-test',
      positionNow: () => position,
      playingNow: () => playing,
      lyricsFont: lyricsFont ?? const FoliaLyricsFontSettings(),
    );

Future<void> _pump(WidgetTester tester, FoliaStageContext stage) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox.expand(child: PromptStageWidget(stage: stage)),
      ),
    ),
  );
}

int _alphaOf(Color c) => (c.a * 255).round().clamp(0, 255);

void main() {
  group('promptStageStyle（提示词）', () {
    test('registers id and label from the blueprint', () {
      final style = promptStageStyle();
      expect(style.id, 'prompt');
      expect(style.label, '提示词');
    });
  });

  group('PromptStageWidget（提示词）', () {
    testWidgets('renders the active CJK line as per-char boxes', (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 1500)));

      for (final ch in ['第', '一', '句', '歌', '词']) {
        expect(find.text(ch), findsWidgets, reason: 'missing $ch');
      }
    });

    testWidgets('renders one box per word with timing split', (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 3500)));

      expect(find.text('second'), findsWidgets);
      expect(find.text('line'), findsWidgets);
      expect(find.text('words'), findsWidgets);
    });

    testWidgets('splits a line evenly when there are no word timings',
        (tester) async {
      await _pump(
        tester,
        _stage(
          const Duration(milliseconds: 2900),
          lyrics: _lyricsNoTimings(),
        ),
      );

      // 无逐词时间：按字数均摊这一句的时间窗，所有单字仍要出现。
      for (final ch in ['无', '逐', '词', '时', '间', '的', '一', '句']) {
        expect(find.text(ch), findsWidgets, reason: 'missing $ch');
      }
    });

    testWidgets('words reveal progressively as the line plays', (tester) async {
      // 只唱到开头：首字已落下，后面的字尚未开始（reveal=0）。
      await _pump(tester, _stage(const Duration(milliseconds: 300)));
      expect(find.text('第'), findsWidgets);
      expect(find.text('歌'), findsNothing);
    });

    testWidgets('a completed word turns to its keyword color', (tester) async {
      final theme = FoliaTheme(
        background: FoliaTheme.fallback.background,
        primary: FoliaTheme.fallback.primary,
        accent: FoliaTheme.fallback.accent,
        wordColors: <FoliaWordColor>[
          FoliaWordColor(word: '第一句', color: const Color(0xFFFF0000)),
        ],
      );
      final stage = FoliaStageContext(
        lyrics: _lyrics(),
        theme: theme,
        analysis: const Stream.empty(),
        songId: 'prompt-color-test',
        positionNow: () => const Duration(milliseconds: 1500),
        playingNow: () => false,
      );
      await _pump(tester, stage);

      final styled = tester.widget<Text>(find.text('第'));
      expect(styled.style!.color, const Color(0xFFFF0000));
    });

    testWidgets('honors lyrics font scale and opacity', (tester) async {
      await _pump(
        tester,
        _stage(
          const Duration(milliseconds: 1500),
          lyricsFont: const FoliaLyricsFontSettings(
            fontScale: 1.4,
            lyricsOpacity: 0.35,
          ),
        ),
      );

      final styled = tester.widget<Text>(find.text('第'));
      expect(styled.style!.fontSize, greaterThan(16));
      expect(_alphaOf(styled.style!.color!), lessThan(255));
    });

    testWidgets('empty lyrics render nothing', (tester) async {
      await _pump(
        tester,
        _stage(
          const Duration(milliseconds: 1000),
          lyrics: KaraokeLyrics([]),
        ),
      );
      expect(find.byType(PromptStageWidget), findsOneWidget);
    });

    testWidgets('same program is stable across rebuilds', (tester) async {
      final stage = _stage(const Duration(milliseconds: 1500));
      await _pump(tester, stage);
      expect(find.text('第'), findsOneWidget);
      await tester.pump();
      expect(find.text('第'), findsOneWidget);
    });

    testWidgets('camera tracks the sung word: first word stays on screen',
        (tester) async {
      // 回归：镜头焦点错把毫秒时间戳当像素用，框恒被推到最左、唱到的词
      // 被推出屏外（歌词不出现）。390 宽竖屏、长句、刚开唱 400ms 时，
      // 首字中心必须在屏内。
      final lyrics = KaraokeLyrics([
        KaraokeLyricLine(
          startMs: 0,
          endMs: 12000,
          text: '龘龘龘龘龘龘龘龘龘龘龘龘龘龘龘龘',
          words: const [
            KaraokeWordTiming(
              text: '龘龘龘龘龘龘龘龘龘龘龘龘龘龘龘龘',
              startMs: 0,
              endMs: 12000,
            ),
          ],
        ),
      ]);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 844,
              child: PromptStageWidget(
                stage: _stage(
                  const Duration(milliseconds: 400),
                  lyrics: lyrics,
                ),
              ),
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.text('龘').first);
      expect(center.dx, greaterThanOrEqualTo(0));
      expect(center.dx, lessThanOrEqualTo(390));
    });

    testWidgets('box text is clipped to the window but ghosts fly free',
        (tester) async {
      // 回归：超长行缩到 0.4 仍装不下时，正文/下划线溢出墨底框外。蓝本
      // promptBox.ts：正文 + 装饰层被 mask 裁在窗里，残影层单独挂、
      // 不进裁剪。词刚唱完 200ms 时，主词与残影各有一个同字 Text：
      // 主词在 ClipRRect 里，残影在 ClipRRect 外。
      final lyrics = KaraokeLyrics([
        KaraokeLyricLine(
          startMs: 0,
          endMs: 2000,
          text: 'first second',
          words: const [
            KaraokeWordTiming(text: 'first', startMs: 0, endMs: 1000),
            KaraokeWordTiming(text: 'second', startMs: 1000, endMs: 2000),
          ],
        ),
      ]);
      await _pump(
        tester,
        _stage(const Duration(milliseconds: 1200), lyrics: lyrics),
      );

      expect(find.text('first'), findsNWidgets(2));
      expect(
        find.ancestor(
          of: find.text('first').first,
          matching: find.byType(ClipRRect),
        ),
        findsWidgets,
        reason: 'main word must be inside the window clip',
      );
      expect(
        find.ancestor(
          of: find.text('first').last,
          matching: find.byType(ClipRRect),
        ),
        findsNothing,
        reason: 'ghost must stay outside the window clip',
      );
    });

    testWidgets('ticker keeps running when mounted while paused',
        (tester) async {
      // 回归：切歌时歌词比音频先到，舞台在 playing=false 时 remount，
      // 旧代码只在 playing 时启动 ticker，之后 playing 变 true 也没人
      // 再启动（playing 不在舞台页的 vm 里），舞台冻在空白上。首首
      // 正常、切歌丢歌词、重启恢复、再切又丢；切样式重建 widget 后
      // 歌词又出现，都是这个原因。ticker 应始终运行（与 sonnet/
      // classic/tilt/still 一致），暂停时 _nowMs() 用锚点冻结画面。
      var now = const Duration(milliseconds: 1500);
      var playing = false;
      await _pump(
        tester,
        FoliaStageContext(
          lyrics: _lyrics(),
          theme: FoliaTheme.fallback,
          analysis: const Stream.empty(),
          songId: 'prompt-test',
          positionNow: () => now,
          playingNow: () => playing,
        ),
      );
      expect(find.text('第'), findsWidgets);

      // 音频开始播放、位置走到第二句，父级不重建。
      now = const Duration(milliseconds: 3500);
      playing = true;
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('second'), findsWidgets);
    });
  });

  test('groupPromptWordsByRhythm joins continuous beats, splits on gaps', () {
    // 前三个词首尾相接（差 0ms）→ 同组一条划线；后两词同样连续 → 另一条。
    // 两组之间 1500→2600 差 1100ms → 断开。
    final groups = groupPromptWordsByRhythm(
      [0, 500, 1000, 2600, 3200],
      [500, 1000, 1500, 3200, 4000],
    );
    expect(groups, [
      [0, 1, 2],
      [3, 4],
    ]);
  });

  test('groupPromptWordsByRhythm tolerates a small breath gap', () {
    // 40ms 换气余量仍视为同节奏；61ms 视为断点。
    expect(
      groupPromptWordsByRhythm([0, 540, 1101], [500, 1040, 1601]),
      [
        [0, 1],
        [2]
      ],
    );
  });

  test('groupPromptWordsByRhythm handles empty input', () {
    expect(groupPromptWordsByRhythm([], []), isEmpty);
  });
}

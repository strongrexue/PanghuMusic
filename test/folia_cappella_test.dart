import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/cappella_stage.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics() => KaraokeLyrics([
      KaraokeLyricLine(
        startMs: 0,
        endMs: 2000,
        text: '今晚的月色很美',
        words: const [
          KaraokeWordTiming(text: '今晚的', startMs: 0, endMs: 900),
          KaraokeWordTiming(text: '月色', startMs: 900, endMs: 1500),
          KaraokeWordTiming(text: '很美', startMs: 1500, endMs: 2000),
        ],
      ),
      KaraokeLyricLine(
        startMs: 2000,
        endMs: 4000,
        text: '想和你一起走过',
        words: const [
          KaraokeWordTiming(text: '想和你', startMs: 2000, endMs: 3000),
          KaraokeWordTiming(text: '一起', startMs: 3000, endMs: 3500),
          KaraokeWordTiming(text: '走过', startMs: 3500, endMs: 4000),
        ],
      ),
      KaraokeLyricLine(
        startMs: 4000,
        endMs: 6000,
        text: '那条熟悉的小路',
        words: const [
          KaraokeWordTiming(text: '那条', startMs: 4000, endMs: 4800),
          KaraokeWordTiming(text: '熟悉的', startMs: 4800, endMs: 5500),
          KaraokeWordTiming(text: '小路', startMs: 5500, endMs: 6000),
        ],
      ),
    ]);

FoliaStageContext _stage(Duration position) => FoliaStageContext(
      lyrics: _lyrics(),
      theme: FoliaTheme.fallback,
      analysis: const Stream.empty(),
      songId: '群唱测试',
      positionNow: () => position,
      playingNow: () => false,
    );

Future<void> _pump(WidgetTester tester, FoliaStageContext stage) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox.expand(child: CappellaStageWidget(stage: stage)),
      ),
    ),
  );
}

void main() {
  group('群唱 cappella stage', () {
    test('stageStyle id/label 与蓝本一致', () {
      final style = cappellaStageStyle();
      expect(style.id, 'cappella');
      expect(style.label, '群唱');
      expect(style.builder, isNotNull);
    });

    test('FNV-1a + seededUnit 确定性：同输入同输出、不同输入不同输出', () {
      // 蓝本 cappellaMessages.ts:12-21
      expect(cappellaHashString('hello'), cappellaHashString('hello'));
      expect(cappellaHashString('hello'), isNot(cappellaHashString('world')));
      // FNV-1a offset basis 2166136261；'a' 的标准值 0xe40c292c
      expect(cappellaHashString('a'), 0xe40c292c);
      final unit = cappellaSeededUnit(<Object>['flip', 1234, 2]);
      expect(unit, greaterThanOrEqualTo(0.0));
      expect(unit, lessThanOrEqualTo(1.0));
      expect(unit, cappellaSeededUnit(<Object>['flip', 1234, 2]));
    });

    test('确定性消息编排：同歌词同 config 产生相同消息流', () {
      final config = getCappellaIntensityConfig('normal');
      final a = buildCappellaMessages(
        lines: _lyrics().lines,
        titleText: '群唱测试',
        config: config,
      );
      final b = buildCappellaMessages(
        lines: _lyrics().lines,
        titleText: '群唱测试',
        config: config,
      );
      expect(a.map((m) => m.id).toList(), b.map((m) => m.id).toList());
      expect(a.first.kind, CappellaMessageKind.title);
      expect(a.first.side, 'right'); // 标题气泡固定右侧（:44-50）
      expect(a.length, greaterThan(1));
    });

    test('二分 reveal 单调：getCharacterCountAtTime 单调不减', () {
      // 蓝本 cappellaReveal.ts:91-105
      final msg = CappellaMessage(
        id: 'line',
        kind: CappellaMessageKind.lyric,
        text: '今晚的月色很美',
        side: 'left',
        avatarIndex: 0,
        lineIndex: 0,
        startMs: 0,
        endMs: 2000,
        words: const [
          KaraokeWordTiming(text: '今晚的', startMs: 0, endMs: 900),
          KaraokeWordTiming(text: '月色', startMs: 900, endMs: 1500),
          KaraokeWordTiming(text: '很美', startMs: 1500, endMs: 2000),
        ],
      );
      final reveal = buildCappellaRevealTimes(msg);
      expect(reveal.length, cappellaSplitGraphemes(msg.text).length);
      for (var i = 1; i < reveal.length; i++) {
        expect(reveal[i], greaterThanOrEqualTo(reveal[i - 1]));
      }
      var prev = -1;
      for (var ms = 0; ms <= 2200; ms += 100) {
        final count = cappellaCharacterCountAtTime(reveal, ms);
        expect(count, greaterThanOrEqualTo(prev));
        expect(count, greaterThanOrEqualTo(0));
        expect(count, lessThanOrEqualTo(reveal.length));
        prev = count;
      }
      expect(cappellaCharacterCountAtTime(reveal, 0), 1); // 首字 t=0 可见
      expect(cappellaCharacterCountAtTime(reveal, 2000), reveal.length);
    });

    test('淡入时长 max(Δt,40ms)：短字至少 40ms、正常取 Δt', () {
      // 蓝本 cappellaReveal.ts:115-150 / cappellaConstants.ts:23-24
      final msg = CappellaMessage(
        id: 'line',
        kind: CappellaMessageKind.lyric,
        text: 'AB',
        side: 'left',
        avatarIndex: 0,
        lineIndex: 0,
        startMs: 0,
        endMs: 1000,
        words: const [
          KaraokeWordTiming(text: 'A', startMs: 0, endMs: 200),
          KaraokeWordTiming(text: 'B', startMs: 200, endMs: 210), // Δt=10ms
        ],
      );
      final chars = cappellaSplitGraphemes(msg.text);
      final fade = buildCappellaFadeDurationsMs(msg, chars);
      expect(fade[0], 200); // Δt=200ms
      expect(fade[1], kCappellaMinFadeMs); // 10ms → 钳到 40ms
      // 无 word timing 时取默认 220ms
      final plain = CappellaMessage(
        id: 'p',
        kind: CappellaMessageKind.lyric,
        text: '无时间',
        side: 'left',
        avatarIndex: 0,
        lineIndex: 0,
        startMs: 0,
        endMs: 100,
      );
      final plainFade =
          buildCappellaFadeDurationsMs(plain, cappellaSplitGraphemes(plain.text));
      expect(plainFade.every((d) => d == kCappellaDefaultFadeMs), isTrue);
    });

    test('气泡提前扩展 0.2s：bubbleTargetTimes = reveal - 200ms', () {
      // 蓝本 cappellaConstants.ts:17-19
      const reveal = <int>[1000, 1500, 2000];
      final targets = cappellaBubbleTargetTimes(reveal);
      expect(targets, <int>[800, 1300, 1800]);
      // 一半字符"气泡已扩展"但"尚未逐字出现"的窗口
      expect(cappellaCharacterCountAtTime(targets, 900), 1);
      expect(cappellaCharacterCountAtTime(reveal, 900), 0);
    });

    test('三档强度参数逐值对齐蓝本', () {
      // 蓝本 cappellaIntensity.ts:7-134
      final calm = getCappellaIntensityConfig('calm');
      final normal = getCappellaIntensityConfig('normal');
      final chaotic = getCappellaIntensityConfig('chaotic');
      expect(calm.sequencing.forceRightEveryLines, 7);
      expect(normal.sequencing.forceRightEveryLines, 5);
      expect(chaotic.sequencing.forceRightEveryLines, 3);
      expect(calm.sequencing.randomEmoChance, 0);
      expect(normal.sequencing.randomEmoChance, closeTo(0.1, 1e-9));
      expect(chaotic.sequencing.randomEmoChance, closeTo(0.22, 1e-9));
      expect(chaotic.motion.activeFontMultiplier, 1.4);
    });

    testWidgets('无 agent 路径不崩：歌词可渲染（无 TTML/agentId）', (tester) async {
      await _pump(tester, _stage(const Duration(milliseconds: 3000)));
      expect(tester.takeException(), isNull);
      expect(find.byType(CappellaStageWidget), findsOneWidget);
      // 应有标题气泡 + 当前行文本（逐字富文本由 Semantics label 承载）
      expect(find.byKey(const ValueKey<String>('cappella-title-text')),
          findsOneWidget);
    });

    testWidgets('音频近似缺失（envelopeSource=null）也不崩', (tester) async {
      // 无真分轨 → envelopeSource 可空，走 voicePop/sway=0 路径
      await _pump(tester, _stage(const Duration(milliseconds: 1000)));
      expect(tester.takeException(), isNull);
    });
  });
}

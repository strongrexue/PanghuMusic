import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/claddagh_stage.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';
import 'package:panghu_music/features/player/widgets/player_palette.dart';

KaraokeLyricLine _line(
  int start,
  int end,
  String text, {
  List<KaraokeWordTiming>? words,
}) {
  return KaraokeLyricLine(
    startMs: start,
    endMs: end,
    text: text,
    words: words ?? const [],
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SizedBox(width: 900, height: 600, child: child)),
  );
}

FoliaStageContext _stage({
  List<KaraokeLyricLine>? lines,
  FoliaLyricsFontSettings? font,
}) {
  return FoliaStageContext(
    lyrics: KaraokeLyrics(lines ?? [_line(0, 1000, '测试歌词')]),
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'claddagh-test',
    positionNow: () => Duration.zero,
    playingNow: () => false,
    lyricsFont: font ?? const FoliaLyricsFontSettings(),
  );
}

void main() {
  // 1. stageStyle id / label / builder contract.
  test('claddaghStageStyle 契约：id=claddagh, label=回环', () {
    final style = claddaghStageStyle();
    expect(style.id, 'claddagh');
    expect(style.label, '回环');
    expect(style.builder, isNotNull);
  });

  // 2. adjustCladdaghTimeline — zero-duration gap gets 60ms per glyph when
  //    neighbours have room (no borrowing needed).
  test('adjustCladdaghTimeline：零时长按 60ms/字补时', () {
    // A[0,200] B[200,200] C[200,200] D[320,1000] — the gap already spans
    // 120ms of slack, so no borrowing is needed: each zero glyph gets 60ms.
    final timeline = [
      CladdaghGlyph(char: 'A', startMs: 0, endMs: 200),
      CladdaghGlyph(char: 'B', startMs: 200, endMs: 200),
      CladdaghGlyph(char: 'C', startMs: 200, endMs: 200),
      CladdaghGlyph(char: 'D', startMs: 320, endMs: 1000),
    ];
    final adjusted = adjustCladdaghTimeline(
      timeline,
      lineStartMs: 0,
      lineEndMs: 1000,
    );
    expect(adjusted.length, 4);
    for (final g in adjusted) {
      expect(g.endMs, greaterThanOrEqualTo(g.startMs));
    }
    // All gaps receive a positive window of exactly 60ms.
    expect(adjusted[1].endMs - adjusted[1].startMs, 60);
    expect(adjusted[2].endMs - adjusted[2].startMs, 60);
    expect(adjusted[1].startMs, 200);
    expect(adjusted[2].startMs, 260);
    // Neighbours unchanged when there is enough slack.
    expect(adjusted[0].endMs, 200);
    expect(adjusted[3].startMs, 320);
  });

  // 3. adjustCladdaghTimeline — borrowing + 40ms lower bound.
  test('adjustCladdaghTimeline：相邻借时且保 40ms 下限', () {
    // Neighbours only have 50ms each: borrow can take at most 50-40=10ms.
    final timeline = [
      CladdaghGlyph(char: 'A', startMs: 0, endMs: 50),
      CladdaghGlyph(char: 'B', startMs: 50, endMs: 50),
      CladdaghGlyph(char: 'C', startMs: 50, endMs: 50),
      CladdaghGlyph(char: 'D', startMs: 50, endMs: 1000),
    ];
    final adjusted = adjustCladdaghTimeline(
      timeline,
      lineStartMs: 0,
      lineEndMs: 1000,
    );
    // A and D never go below 40ms.
    expect(adjusted[0].endMs - adjusted[0].startMs, greaterThanOrEqualTo(40));
    expect(adjusted[3].endMs - adjusted[3].startMs, greaterThanOrEqualTo(40));
    // Gap duration is at least 2*60=120ms after borrowing.
    expect(adjusted[2].endMs - adjusted[1].startMs, greaterThanOrEqualTo(120));
  });

  // 4. adjustCladdaghTimeline — gap at line boundary borrows from one side.
  test('adjustCladdaghTimeline：行首/行尾单向借时', () {
    final atStart = adjustCladdaghTimeline(
      [
        CladdaghGlyph(char: 'B', startMs: 0, endMs: 0),
        CladdaghGlyph(char: 'C', startMs: 0, endMs: 1000),
      ],
      lineStartMs: 0,
      lineEndMs: 1000,
    );
    expect(atStart[0].endMs - atStart[0].startMs, 60);
    expect(atStart[1].startMs >= 0, isTrue);

    final atEnd = adjustCladdaghTimeline(
      [
        CladdaghGlyph(char: 'A', startMs: 0, endMs: 200),
        CladdaghGlyph(char: 'B', startMs: 200, endMs: 200),
      ],
      lineStartMs: 0,
      lineEndMs: 200,
    );
    expect(atEnd[1].endMs - atEnd[1].startMs, greaterThanOrEqualTo(60));
  });

  // 5. Ellipse projection is deterministic and matches rawX/rawY formula.
  test('椭圆投影确定性：rawX=sin(θ)Rx·spacingFactor, rawY=cos(θ)·0.09Rx', () {
    const rx = 100.0;
    const theta = math.pi / 3; // 60°
    final a = CladdaghGlyphFrame.project(thetaCurve: theta, rx: rx);
    final b = CladdaghGlyphFrame.project(thetaCurve: theta, rx: rx);
    expect(a.$1, closeTo(b.$1, 1e-9));
    expect(a.$2, closeTo(b.$2, 1e-9));
    expect(a.$3, closeTo(b.$3, 1e-9));

    final localCos = math.cos(theta);
    final expectedDepth = (localCos + 1) / 2;
    final expectedSpacing = 0.35 + 0.65 * math.pow(expectedDepth, 1.2);
    final expectedRawX = math.sin(theta) * rx * expectedSpacing;
    final expectedRawY = localCos * (rx * 0.09);
    expect(a.$1, closeTo(expectedRawX, 1e-9));
    expect(a.$2, closeTo(expectedRawY, 1e-9));
    expect(a.$3, closeTo(expectedDepth, 1e-9));
  });

  // 6. Depth sorting: back glyphs (lower D) sort before front glyphs.
  test('深度排序：D 小者在前', () {
    final frames = [
      CladdaghGlyphFrame(
        char: 'front',
        dx: 0,
        dy: 0,
        scale: 1,
        blur: 0,
        tiltDeg: 0,
        opacity: 1,
        color: Colors.white,
        depth: 0.9,
        focus: 0,
        charProgress: 1,
      ),
      CladdaghGlyphFrame(
        char: 'back',
        dx: 0,
        dy: 0,
        scale: 1,
        blur: 8,
        tiltDeg: 0,
        opacity: 1,
        color: Colors.white,
        depth: 0.1,
        focus: 0,
        charProgress: 1,
      ),
    ];
    final sorted = List.of(frames)..sort((a, b) => a.depth.compareTo(b.depth));
    expect(sorted.first.char, 'back');
    expect(sorted.last.char, 'front');
  });

  // 7. Focus weight decays with distRatio and follows (1-r)^1.8.
  test('焦点权重随 distRatio 衰减，F=(1-r)^1.8', () {
    const rx = 100.0;
    final maxVisibleDist = rx * 0.48;
    final f0 = CladdaghGlyphFrame.focusWeight(deltaDist: 0, rx: rx);
    final fHalf = CladdaghGlyphFrame.focusWeight(
        deltaDist: maxVisibleDist * 0.5, rx: rx);
    final fEdge = CladdaghGlyphFrame.focusWeight(
        deltaDist: maxVisibleDist, rx: rx);
    expect(f0, closeTo(1.0, 1e-9));
    expect(fHalf, closeTo(math.pow(0.5, 1.8).toDouble(), 1e-9));
    expect(fEdge, closeTo(0.0, 1e-9));
    expect(fHalf, lessThan(f0));
    expect(fEdge, lessThan(fHalf));
    // Beyond the visible radius F stays clamped at zero.
    expect(
      CladdaghGlyphFrame.focusWeight(deltaDist: rx * 10, rx: rx),
      0.0,
    );
  });

  // 8. Font injection: custom → style → fallback families, de-duplicated.
  test('字体注入：claddaghFontFamilies 顺序与去重', () {
    final families = claddaghFontFamilies(
      'serif',
      'CustomFont',
      const ['ExtraFallback'],
    );
    expect(families.first, 'CustomFont');
    expect(families, contains('Noto Serif CJK SC'));
    expect(families, contains('ExtraFallback'));
    // No duplicates.
    expect(families.length, families.toSet().length);
    // Monospace style.
    final mono = claddaghFontFamilies('mono', null, const []);
    expect(mono.first, 'monospace');
    // Unknown style falls back to the player fallback.
    final plain = claddaghFontFamilies('sans', null, const []);
    expect(plain.first, kPlayerFontFallback.first);
  });

  // 9. renderEnd lead: a line drifts until the next line's 340ms entry lead,
  //    and 10s past its own end when it is the last line (RingLine.tsx:288-301).
  test('renderEnd lead：下一行前 340ms，末行 +10s', () {
    expect(
      claddaghLineRenderEndMs(lineEndMs: 5000, nextLineStartMs: 6000),
      5660,
    );
    expect(claddaghLineRenderEndMs(lineEndMs: 5000), 15000);
    // Next line starts before the lead would extend it: keep the line's end.
    expect(
      claddaghLineRenderEndMs(lineEndMs: 5000, nextLineStartMs: 5200),
      5000,
    );
  });

  // 10. Upcoming entry: the next line fades in across the 340ms lead
  //     (RingLine.tsx:259-261).
  test('upcoming entry：340ms lead 内线性 0→1', () {
    expect(claddaghUpcomingEntryProgress(nowMs: 5000, lineStartMs: 6000), 0);
    expect(claddaghUpcomingEntryProgress(nowMs: 5660, lineStartMs: 6000), 0);
    expect(
      claddaghUpcomingEntryProgress(nowMs: 5830, lineStartMs: 6000),
      closeTo(0.5, 1e-9),
    );
    expect(claddaghUpcomingEntryProgress(nowMs: 6000, lineStartMs: 6000), 1);
    expect(claddaghUpcomingEntryProgress(nowMs: 9000, lineStartMs: 6000), 1);
  });

  // 11. Overlap mitigation only applies to the upcoming line while the active
  //     line is long, and ramps in on the continuous lineDiff
  //     (RingLine.tsx:264-285).
  test('重叠缓解：长行才淡出，lineDiff 0.4→0.9 连续过渡', () {
    final shortCenter = claddaghOverlapFactors(
      isUpcomingLine: true,
      centerVisualLength: 10,
      targetVisualLength: 10,
      lineDiffFromCenter: 0.9,
    );
    expect(shortCenter.fade, 1.0);
    expect(shortCenter.scale, 1.0);

    final pastLine = claddaghOverlapFactors(
      isUpcomingLine: false,
      centerVisualLength: 18,
      targetVisualLength: 10,
      lineDiffFromCenter: 0.9,
    );
    expect(pastLine.fade, 1.0);
    expect(pastLine.scale, 1.0);

    // At lineDiff 0.4 the transition has not started: fully opaque, full size.
    final atStart = claddaghOverlapFactors(
      isUpcomingLine: true,
      centerVisualLength: 18,
      targetVisualLength: 10,
      lineDiffFromCenter: 0.4,
    );
    expect(atStart.fade, closeTo(1.0, 1e-9));
    expect(atStart.scale, closeTo(1.0, 1e-9));

    // Halfway through the 0.4→0.9 ramp: combined=1 → opacity .5, scale .875.
    final mid = claddaghOverlapFactors(
      isUpcomingLine: true,
      centerVisualLength: 18,
      targetVisualLength: 10,
      lineDiffFromCenter: 0.65,
    );
    expect(mid.fade, closeTo(0.5, 1e-9));
    expect(mid.scale, closeTo(0.875, 1e-9));

    // Fully arrived: opacity floor 0, scale floor 0.75.
    final atEnd = claddaghOverlapFactors(
      isUpcomingLine: true,
      centerVisualLength: 18,
      targetVisualLength: 10,
      lineDiffFromCenter: 0.9,
    );
    expect(atEnd.fade, closeTo(0.0, 1e-9));
    expect(atEnd.scale, closeTo(0.75, 1e-9));

    // Target length floors at 0.4, so a 1-char line still fades partly.
    final tinyTarget = claddaghOverlapFactors(
      isUpcomingLine: true,
      centerVisualLength: 18,
      targetVisualLength: 0,
      lineDiffFromCenter: 0.9,
    );
    expect(tinyTarget.fade, closeTo(1.0 - 0.4, 1e-9));
    expect(tinyTarget.scale, closeTo(1.0 - 0.4 * 0.25, 1e-9));
  });

  // 12. Word offset follow: past lines keep their own offset (no snap back),
  //     the active line blends with the continuous lineDiff, lines ahead of it
  //     follow fully (RingLine.tsx:309-324).
  test('词偏移跟随：过去行不跟活动行，活动行按 lineDiff 连续混合', () {
    const own = 1.0;
    const active = 2.0;
    const orbit = 0.3;

    // Past line: untouched.
    expect(
      claddaghLineWordOffset(
        lineIndex: 1,
        centerIndex: 2,
        lineDiffFromCenter: 0.0,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      own,
    );

    // Active line, fully arrived (lineDiff 0): the blend factor is 0 because
    // ownWordOffset already equals the active line's offset.
    expect(
      claddaghLineWordOffset(
        lineIndex: 2,
        centerIndex: 2,
        lineDiffFromCenter: 0.0,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      own,
    );

    // Active line mid-rotation (lineDiff .5): half the contribution, continuous.
    expect(
      claddaghLineWordOffset(
        lineIndex: 2,
        centerIndex: 2,
        lineDiffFromCenter: 0.5,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      closeTo(own + (active * 0.28 + orbit) * 0.5, 1e-9),
    );

    // Upcoming line: follows fully.
    expect(
      claddaghLineWordOffset(
        lineIndex: 3,
        centerIndex: 2,
        lineDiffFromCenter: 1.0,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      closeTo(own + active * 0.28 + orbit, 1e-9),
    );
  });

  // 13. Visual smoke test: the widget builds without throwing and the builder
  //    closure actually returns a CladdaghStageWidget given a real context.
  testWidgets('CladdaghStageWidget 可正常构建', (tester) async {
    await tester.pumpWidget(_wrap(CladdaghStageWidget(stage: _stage())));
    await tester.pump();
    expect(find.byType(CladdaghStageWidget), findsOneWidget);

    final style = claddaghStageStyle();
    BuildContext? context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) {
            context = ctx;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(style.builder(context!, _stage()), isA<CladdaghStageWidget>());
  });

  // 14-17. Prefix measurement, arc scaling and glyph scale all come from the
  // blueprint; without them long Chinese lines collapse into one row.
  test('claddaghGraphemeOffsets：整段前缀测量 + 0.18em tracking', () {
    const fontPx = 100.0;
    const extra = 2.0;
    final offsets = claddaghGraphemeOffsets(
      glyphs: ['你', '好', '世', '界'],
      fontPx: fontPx,
      letterSpacingOffsetPx: extra,
      measurePrefix: (prefix) => prefix.length * fontPx * 0.5,
    );
    expect(offsets, hasLength(5));
    expect(offsets[0], 0);
    expect(offsets[1], closeTo(50, 1e-9));
    expect(offsets[2], closeTo(120, 1e-9));
    expect(offsets[3], closeTo(190, 1e-9));
    expect(offsets[4], closeTo(260, 1e-9));
    for (var i = 1; i < offsets.length; i++) {
      expect(offsets[i], greaterThanOrEqualTo(offsets[i - 1]));
    }
  });

  test('claddaghArcScaling：safeRadius 下限与 4.25 弧度上限', () {
    final shortLine = claddaghArcScaling(
      totalWidth: 300,
      radiusPx: 200,
      fontPx: 72,
    );
    expect(shortLine.totalSpan, closeTo(1.5, 1e-9));
    expect(shortLine.scaleFactor, 1.0);

    final longLine = claddaghArcScaling(
      totalWidth: 2000,
      radiusPx: 200,
      fontPx: 72,
    );
    // safeRadius = max(200, 72*2) = 200, totalSpan = 10.
    expect(longLine.totalSpan, closeTo(10, 1e-9));
    expect(longLine.scaleFactor, closeTo(0.425, 1e-9));

    final tinyRadius = claddaghArcScaling(
      totalWidth: 720,
      radiusPx: 10,
      fontPx: 72,
    );
    // safeRadius = max(10, 144) = 144, totalSpan = 5.
    expect(tinyRadius.totalSpan, closeTo(5, 1e-9));
    expect(tinyRadius.scaleFactor, closeTo(0.85, 1e-9));
  });

  test('claddaghGlyphScale：布局压缩系数参与字号缩放', () {
    final full = claddaghGlyphScale(
      depth: 1,
      focus: 1,
      focusScaleRatio: 0.2,
      lengthScaleFactor: 1,
      layoutScaleFactor: 1,
    );
    final compressed = claddaghGlyphScale(
      depth: 1,
      focus: 1,
      focusScaleRatio: 0.2,
      lengthScaleFactor: 1,
      layoutScaleFactor: 0.4,
    );
    expect(full, closeTo(1.44, 1e-9));
    expect(compressed, closeTo(full * 0.4, 1e-9));
  });

  test('claddaghCenterWordOffset：只有弹簧目标行叠加活动跟随', () {
    const own = 1.0;
    const active = 2.0;
    const orbit = 0.3;
    expect(
      claddaghCenterWordOffset(
        lineIndex: 2,
        centerIndex: 1,
        lineDiffFromCenter: 0.9,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      own,
    );
    expect(
      claddaghCenterWordOffset(
        lineIndex: 2,
        centerIndex: 2,
        lineDiffFromCenter: 0.5,
        ownWordOffset: own,
        activeWordOffset: active,
        activeBackOrbitFollow: orbit,
      ),
      closeTo(own + (active * 0.28 + orbit) * 0.5, 1e-9),
    );
  });

  test('claddaghRingLineOpacityFloor：转场行保留最低可见度', () {
    expect(
      claddaghRingLineOpacityFloor(
        lineIndex: 1,
        centerIndex: 2,
        lineDiffFromCenter: 0,
      ),
      0,
    );
    expect(
      claddaghRingLineOpacityFloor(
        lineIndex: 2,
        centerIndex: 2,
        lineDiffFromCenter: 0,
      ),
      closeTo(0.12, 1e-9),
    );
    expect(
      claddaghRingLineOpacityFloor(
        lineIndex: 3,
        centerIndex: 2,
        lineDiffFromCenter: 0.8,
      ),
      closeTo(0.1, 1e-9),
    );
    expect(
      claddaghRingLineOpacityFloor(
        lineIndex: 3,
        centerIndex: 2,
        lineDiffFromCenter: 1.6,
      ),
      0,
    );
  });
}

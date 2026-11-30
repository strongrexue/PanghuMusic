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

  // 9. Visual smoke test: the widget builds without throwing and the builder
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
}

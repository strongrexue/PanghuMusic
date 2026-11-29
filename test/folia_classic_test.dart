import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/classic_stage.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(int start, int end, String text,
    [List<KaraokeWordTiming> words = const []]) {
  return KaraokeLyricLine(
    startMs: start,
    endMs: end,
    text: text,
    words: words,
  );
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 800, height: 400, child: ClassicStageWidget(stage: stage)),
    ),
  );
}

FoliaStageContext _stage(KaraokeLyrics lyrics, int Function() position) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'classic-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
  );
}

void main() {
  test('classicStageStyle exposes id classic and label 流光', () {
    final style = classicStageStyle();
    expect(style.id, 'classic');
    expect(style.label, '流光');
    expect(style.builder, isNotNull);
  });

  testWidgets('lights words up with three states and follows the clock',
      (tester) async {
    // Four single-character words, one second each, starting at 1000ms.
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
      const KaraokeWordTiming(text: '云', startMs: 3000, endMs: 4000),
      const KaraokeWordTiming(text: '涌', startMs: 4000, endMs: 5000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 5000, '风起云涌', words)]);
    var positionMs = 500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 100));

    // Before the first word's lookahead (1000 - 150 = 850ms) nothing shows.
    expect(find.text('风'), findsNothing);
    expect(find.text('云'), findsNothing);

    // First word is active.
    positionMs = 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('云'), findsNothing);

    // The passed first word stays (opacity 0.82), later words arrive.
    positionMs = 3500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('起'), findsOneWidget);
    expect(find.text('云'), findsOneWidget);
    expect(find.text('涌'), findsNothing);

    // Seek forward: all words active/passed.
    positionMs = 4800;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('涌'), findsOneWidget);
  });

  test('classicGlowReachAt follows the rotated scaled box', () {
    // rotate 0: half-width is scale*width/2, half-height scale*glyphHeight/2.
    final flat = classicGlowReachAt(100, 40, 2, 0);
    expect(flat.halfWidth, closeTo(100, 1e-6));
    expect(flat.halfHeight, closeTo(40, 1e-6));

    // rotate 90 swaps the two extents.
    final upright = classicGlowReachAt(100, 40, 1, 90);
    expect(upright.halfWidth, closeTo(20, 1e-6));
    expect(upright.halfHeight, closeTo(50, 1e-6));

    // Never negative, even past 180deg.
    final past = classicGlowReachAt(100, 40, 1, 270);
    expect(past.halfWidth, greaterThanOrEqualTo(0));
    expect(past.halfHeight, greaterThanOrEqualTo(0));
  });

  test('classicGlowWordReach reserves the active 1.4x peak', () {
    const p = ClassicGlowWordPlacement(
      width: 100,
      scale: 1,
      rotate: 0,
      passedRotate: 0,
      dx: 0,
    );
    final reach = classicGlowWordReach(p, 40);
    // Active halfWidth = 1.4*100/2 = 70; glyphHeight = 40 so halfHeight=28.
    expect(reach.halfWidth, closeTo(70, 1e-6));
    expect(reach.halfHeight, closeTo(28, 1e-6));
  });

  test('classicGlowWordReach samples the passed slow turn', () {
    const p = ClassicGlowWordPlacement(
      width: 100,
      scale: 1,
      rotate: 0,
      passedRotate: 90,
      dx: 0,
    );
    final reach = classicGlowWordReach(p, 40);
    // Active halfHeight is 1.4*40/2 = 28, and the passed word's end angle
    // gives 100/2 = 50. The worst point is inside the turn (~67.5deg,
    // sqrt(40^2+100^2)/2 ~= 53.85); sampling must catch it, so it exceeds
    // both endpoints.
    expect(reach.halfHeight, greaterThan(50));
    expect(reach.halfHeight, closeTo(53.85, 0.1));
    expect(reach.halfWidth, closeTo(70, 1e-6));
  });

  test('classicGlowWordPairGap sums both reaches and the x offset', () {
    const first = ClassicGlowWordPlacement(
      width: 100,
      scale: 1,
      rotate: 0,
      passedRotate: 0,
      dx: 10,
    );
    const second = ClassicGlowWordPlacement(
      width: 100,
      scale: 1,
      rotate: 0,
      passedRotate: 0,
      dx: -10,
    );
    // (70-50) + (70-50) + (10 - (-10)) = 60.
    expect(
      classicGlowWordPairGap(first, second, 40),
      closeTo(60, 1e-6),
    );
  });

  testWidgets('measureClassicWordWidth uses the real advance', (tester) async {
    const style = TextStyle(fontSize: 40, fontWeight: FontWeight.w700);
    final short = measureClassicWordWidth('风', style);
    final long = measureClassicWordWidth('风起云涌', style);
    expect(measureClassicWordWidth('', style), 0);
    expect(short, greaterThan(0));
    expect(long, greaterThan(short));
    // At 40px a CJK glyph advance is close to one em (40px).
    expect(short, closeTo(40, 5));
  });

  testWidgets('empty lyrics render nothing', (tester) async {
    await tester.pumpWidget(_wrap(_stage(const KaraokeLyrics([]), () => 1000)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ClassicStageWidget), findsOneWidget);
    expect(find.text('风'), findsNothing);
  });
}

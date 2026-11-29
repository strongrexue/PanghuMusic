import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/classic_stage.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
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

  // ---- Flowing-glow (流光) layer tests ------------------------------------

  AudioAnalysisFrame frameForGlow({
    double lowMid = 0,
    double mid = 0,
    double vocal = 0,
    double treble = 0,
  }) {
    return AudioAnalysisFrame(
      bands: AudioBands(
        bass: 0,
        lowMid: lowMid,
        mid: mid,
        vocal: vocal,
        treble: treble,
      ),
      power: 1,
      beat: false,
      beatImpact: 0,
      positionMs: 0,
    );
  }

  test('classicGlowDrive follows the blueprint formula and 0.28 floor', () {
    // Quiet frame: body/vocal ≈ 0 → glowScale ≈ 1, glowOpacity = 0.28 floor.
    final quiet = classicGlowDrive(analysis: frameForGlow(), nowMs: 0);
    expect(quiet.glowScale, closeTo(1.0, 1e-6));
    expect(quiet.glowOpacity, closeTo(0.28, 1e-6));

    // Loud frame: body and vocal are non-zero, so both terms lift the scale
    // above 1 and opacity above the 0.28 floor. wave strengths depend on
    // nowMs, so pick a phase where both are positive.
    final loud = classicGlowDrive(
      analysis: frameForGlow(lowMid: 0.8, mid: 0.8, vocal: 0.9, treble: 0.8),
      nowMs: 1750, // phase = π/2 → pulse=1, shine=1
    );
    expect(loud.glowScale, greaterThan(1.0));
    expect(loud.glowOpacity, greaterThan(0.28));
    expect(loud.glowOpacity, lessThanOrEqualTo(1.0));

    // Louder bands → larger breath; this is the whole point of the feature.
    final soft = classicGlowDrive(
      analysis: frameForGlow(lowMid: 0.2, mid: 0.2, vocal: 0.2, treble: 0.2),
      nowMs: 1750,
    );
    expect(loud.glowScale, greaterThan(soft.glowScale));
    expect(loud.glowOpacity, greaterThan(soft.glowOpacity));
  });

  test('classicGlowDrive uses envelopeSource vocalBody/vocalAir when present',
      () {
    const envelope = FoliaEnvelopeSnapshot(
      drums: 0,
      bass: 0,
      vocals: 0,
      other: 0,
      energy: 0,
      kick: 0,
      snare: 0,
      hat: 0,
      vocalAir: 0.9,
      brightness: 0,
      vocalBody: 0.8,
      pad: 0,
    );
    final withEnvelope = classicGlowDrive(
      analysis: frameForGlow(),
      envelope: envelope,
      nowMs: 1750,
    );
    final without = classicGlowDrive(analysis: frameForGlow(), nowMs: 1750);
    // The envelope supplies body/air where the bands are all zero, so the
    // breath must be strictly stronger.
    expect(withEnvelope.body, greaterThan(without.body));
    expect(withEnvelope.vocal, greaterThan(without.vocal));
    expect(withEnvelope.glowScale, greaterThan(without.glowScale));
  });

  test('blurRadius is fixed per tier and never scaled by audio energy', () {
    for (var tier = 0; tier < classicGlowRadii.length; tier++) {
      const fontSize = 72.0;
      final shadows = classicGlowShadows(
        color: const Color(0xFFFFFFFF),
        fontSize: fontSize,
        tier: tier,
      );
      expect(shadows.length, 2);
      final expected = classicGlowRadii[tier];
      // blur = max(floor, radius * fontSize/72).roundToDouble(); here scale=1
      // so the radii are exactly the blueprint values, quantized.
      expect(shadows[0].blurRadius, expected[0]);
      expect(shadows[1].blurRadius, expected[1]);
      // Every radius is an integer (quantized), never a fractional value
      // that would change with a continuous audioEnergy multiplier.
      expect(shadows[0].blurRadius, shadows[0].blurRadius.roundToDouble());
      expect(shadows[1].blurRadius, shadows[1].blurRadius.roundToDouble());
    }
    // Small-font floor retained: never blur below 12px.
    final small = classicGlowShadows(
      color: const Color(0xFFFFFFFF),
      fontSize: 20,
      tier: 0,
    );
    expect(small[0].blurRadius, 12);
    expect(small[1].blurRadius, greaterThanOrEqualTo(12));
  });

  test('classicGlowTier maps glowScale to the three double-ring profiles', () {
    expect(classicGlowTier(1.0), 0); // instant [14,24]
    expect(classicGlowTier(1.10), 1); // fast [18,32]
    expect(classicGlowTier(1.20), 2); // normal [20,40]
    // Font-size tiers agree with the radius ordering.
    expect(classicGlowTierForFont(40), 0);
    expect(classicGlowTierForFont(50), 1);
    expect(classicGlowTierForFont(72), 2);
  });

  test('classicGraphemeSweep staggers glyphs by charStart-wordStart', () {
    // With explicit timings, delay is charStart - wordStart and duration is
    // charDuration * 6 (wordGlow.ts:133-153).
    final first = classicGraphemeSweep(
      index: 0,
      total: 3,
      wordStartMs: 1000,
      wordEndMs: 1400,
      charStartMs: 1000,
      charEndMs: 1050,
    );
    final third = classicGraphemeSweep(
      index: 2,
      total: 3,
      wordStartMs: 1000,
      wordEndMs: 1400,
      charStartMs: 1200,
      charEndMs: 1250,
    );
    expect(first.delayMs, 0);
    expect(third.delayMs, 200); // 1200 - 1000
    expect(first.durationMs, 300); // 50 * 6
    expect(third.durationMs, 300);
    expect(third.delayMs, greaterThan(first.delayMs)); // staggered

    // No grapheme timings → even split by glyph index.
    final fallback0 = classicGraphemeSweep(
      index: 0,
      total: 4,
      wordStartMs: 0,
      wordEndMs: 400,
    );
    final fallback3 = classicGraphemeSweep(
      index: 3,
      total: 4,
      wordStartMs: 0,
      wordEndMs: 400,
    );
    expect(fallback0.delayMs, 0);
    expect(fallback3.delayMs, 300); // 100 * index
  });

  testWidgets('renders an independent glow layer with fixed shadows and sweep',
      (tester) async {
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 3000, '风起', words)]);
    var positionMs = 1750; // phase π/2 → both wave strengths at peak.
    // A live analysis frame so the whole-line breath actually lifts.
    final loudStage = FoliaStageContext(
      lyrics: lyrics,
      theme: FoliaTheme.fallback,
      analysis: Stream<AudioAnalysisFrame>.value(
        frameForGlow(lowMid: 0.8, mid: 0.8, vocal: 0.9, treble: 0.8),
      ),
      songId: 'classic-glow-test',
      positionNow: () => Duration(milliseconds: positionMs),
      playingNow: () => false,
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(width: 800, height: 400, child: ClassicStageWidget(stage: loudStage)),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));

    // The glow is its own widget, layered beneath the body text (not a
    // shadow baked into the body TextStyle).
    expect(find.byType(ClassicGlowLayer), findsOneWidget);
    final glowLayer = tester.widget<ClassicGlowLayer>(
      find.byType(ClassicGlowLayer),
    );
    expect(glowLayer.glowScale, greaterThan(1.0));
    expect(glowLayer.glowOpacity, greaterThanOrEqualTo(0.28));
    // Fixed tier derived from static font size, not the live audio frame.
    expect(glowLayer.tier, classicGlowTierForFont(glowLayer.style.fontSize!));

    // Body text carries no shadow — the halo lives only in ClassicGlowLayer.
    final bodyTexts = find.text('风');
    expect(bodyTexts, findsOneWidget);
    final bodyText = tester.widget<Text>(bodyTexts);
    expect(bodyText.style?.shadows, isNull);

    // Every glow glyph shadow has a stable, quantized blur radius (the
    // anti-re-rasterization performance red line).
    final shadowRadii = <double>{};
    for (final elite in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(ClassicGlowLayer),
          matching: find.byType(RichText),
        ),
    )) {
      final shadows = elite.text.style?.shadows;
      if (shadows != null) {
        for (final s in shadows) {
          shadowRadii.add(s.blurRadius);
        }
      }
    }
    expect(shadowRadii, isNotEmpty);
    for (final radius in shadowRadii) {
      expect(radius, radius.roundToDouble());
    }
  });
}

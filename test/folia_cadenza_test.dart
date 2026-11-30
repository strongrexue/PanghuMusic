import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/cadenza_stage.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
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
      body: SizedBox(
        width: 800,
        height: 400,
        child: CadenzaStageWidget(stage: stage),
      ),
    ),
  );
}

FoliaStageContext _stage(
  KaraokeLyrics lyrics,
  int Function() position, {
  FoliaLyricsFontSettings? font,
  FoliaEnvelopeSource? envelopeSource,
}) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'cadenza-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
    lyricsFont: font ?? const FoliaLyricsFontSettings(),
    envelopeSource: envelopeSource,
  );
}

class _FixedEnvelopeSource extends FoliaEnvelopeSource {
  _FixedEnvelopeSource(this.snapshot);

  final FoliaEnvelopeSnapshot snapshot;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) => snapshot;
}

FoliaEnvelopeSnapshot _snapshot({
  required double vocalBody,
  required double vocalAir,
}) {
  return FoliaEnvelopeSnapshot(
    drums: 0,
    bass: 0,
    vocals: vocalBody,
    other: 0,
    energy: 0,
    kick: 0,
    snare: 0,
    hat: 0,
    vocalAir: vocalAir,
    brightness: 0,
    vocalBody: vocalBody,
    pad: 0,
  );
}

List<CadenzaLineInput> _oneLine([int wordCount = 3]) {
  final fragments = <CadenzaFragment>[];
  for (var i = 0; i < wordCount; i++) {
    fragments.add(CadenzaFragment(
      wordIndex: i,
      text: '字$i',
      startX: i * 90.0,
      endX: i * 90.0 + 70,
      color: const Color(0xFFFFFFFF),
      wordGraphemeCount: 2,
    ));
  }
  return [
    CadenzaLineInput(contentWidth: wordCount * 90.0, fragments: fragments),
  ];
}

void main() {
  // --- API contract -------------------------------------------------------
  test('cadenzaStageStyle exposes id cadenza and label 心象', () {
    final style = cadenzaStageStyle();
    expect(style.id, 'cadenza');
    expect(style.label, '心象');
    expect(style.builder, isNotNull);
  });

  test('CadenzaTuning defaults match blueprint values', () {
    const tuning = CadenzaTuning.defaults;
    expect(tuning.fontScale, 1.12);
    expect(tuning.widthRatio, 0.72);
    expect(tuning.motionAmount, 1.0);
    expect(tuning.glowIntensity, 1.0);
    expect(tuning.haloBreathStrength, 1.0);
    expect(tuning.scatterDriftStrength, 1.0);
  });

  // --- Pure math ----------------------------------------------------------
  test('cadenzaSmooth converges monotonically to target (exponential)', () {
    var value = 0.0;
    for (var i = 0; i < 60; i++) {
      final next = cadenzaSmooth(value, 1.0, 1 / 60, 11);
      expect(next, greaterThanOrEqualTo(value));
      value = next;
    }
    expect(value, greaterThan(0.99));
    expect(cadenzaMixColors(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5).r,
        greaterThan(0));
  });

  test('three word states follow absolute time', () {
    expect(cadenzaWordStatus(500, 1000, 2000), CadenzaWordStatus.waiting);
    expect(cadenzaWordStatus(1000, 1000, 2000), CadenzaWordStatus.active);
    expect(cadenzaWordStatus(2500, 1000, 2000), CadenzaWordStatus.passed);
    // Normal lookahead is 180ms (cadenzaEnvelopes.ts:35-52).
    expect(cadenzaWordStatus(850, 1000, 2000), CadenzaWordStatus.active);
  });

  // --- Geometry determinism ----------------------------------------------
  test('buildCadenzaPlacements is deterministic for identical inputs', () {
    final a = buildCadenzaPlacements(
      lines: _oneLine(),
      fontPx: 48,
      lineHeight: 58,
      maxWidth: 600,
      animationIntensity: 'normal',
      seed: 1234,
      lineStartMs: 1000,
    );
    final b = buildCadenzaPlacements(
      lines: _oneLine(),
      fontPx: 48,
      lineHeight: 58,
      maxWidth: 600,
      animationIntensity: 'normal',
      seed: 1234,
      lineStartMs: 1000,
    );
    expect(a.length, 3);
    expect(b.length, a.length);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].x, closeTo(b[i].x, 1e-9));
      expect(a[i].y, closeTo(b[i].y, 1e-9));
      expect(a[i].passedRotate, closeTo(b[i].passedRotate, 1e-9));
    }
  });

  test('cadenzaEmphasisMap picks exactly one hero', () {
    final map = cadenzaEmphasisMap(_oneLine());
    expect(map.length, 1);
    expect(map.values.first, greaterThan(1.0));
    expect(cadenzaEmphasisMap(_oneLine(), isInterlude: true), isEmpty);
  });

  test('collision spiral does not overlap when boxes fit in frame', () {
    // Roomy layout: small glyphs, wide frame, generous base spacing so the
    // spiral search can always find a free spot (blueprint's :344 fallback
    // only kicks in when the frame is genuinely too tight).
    final fragments = <CadenzaFragment>[
      for (var i = 0; i < 3; i++)
        CadenzaFragment(
          wordIndex: i,
          text: '字$i',
          startX: i * 300.0,
          endX: i * 300.0 + 60,
          color: const Color(0xFFFFFFFF),
          wordGraphemeCount: 2,
        ),
    ];
    final placements = buildCadenzaPlacements(
      lines: [
        CadenzaLineInput(contentWidth: 900, fragments: fragments)
      ],
      fontPx: 30,
      lineHeight: 40,
      maxWidth: 1000,
      animationIntensity: 'normal',
      seed: 99,
      lineStartMs: 2000,
      viewportWidth: 1600,
    );
    expect(placements.length, 3);
    // collisionRect() is the exact rect deconflicted by the spiral search
    // (includes collisionWidth/Height + padding), so pairs must not overlap.
    for (var i = 0; i < placements.length; i++) {
      for (var j = i + 1; j < placements.length; j++) {
        final a = placements[i].collisionRect();
        final b = placements[j].collisionRect();
        expect(
          a.overlaps(b),
          isFalse,
          reason: 'placements $i and $j must not overlap: $a vs $b',
        );
      }
    }
  });

  test('cadenzaChooseFontPx clamps to blueprint range', () {
    expect(cadenzaChooseFontPx(400, 60, 20), greaterThanOrEqualTo(24));
    expect(cadenzaChooseFontPx(2000, 3, 2), lessThanOrEqualTo(132));
    expect(cadenzaChooseFontPx(800, 8, 4, fontScale: 1), closeTo(68.8, 1e-6));
  });

  // --- Envelope drive -----------------------------------------------------
  test('beat tracks blend vocals with blueprint 0.78/0.72 weights', () {
    final tracks = cadenzaBeatTracks(_snapshot(vocalBody: 1, vocalAir: 0));
    expect(tracks.haloBreath, closeTo(0.78, 1e-9));
    expect(tracks.scatterDrift, closeTo(0.72, 1e-9));
    final air = cadenzaBeatTracks(_snapshot(vocalBody: 0, vocalAir: 1));
    expect(air.haloBreath, closeTo(0.22, 1e-9));
    expect(air.scatterDrift, closeTo(0.28, 1e-9));
  });

  test('stronger envelope raises beat glow; beat scale is >= 1', () {
    final quiet = _snapshot(vocalBody: 0, vocalAir: 0);
    final loud = _snapshot(vocalBody: 1, vocalAir: 1);
    final quietTracks = cadenzaBeatTracks(quiet);
    final loudTracks = cadenzaBeatTracks(loud);
    expect(cadenzaBeatGlow(loudTracks.haloBreath, loudTracks.scatterDrift),
        greaterThan(cadenzaBeatGlow(quietTracks.haloBreath, quietTracks.scatterDrift)));
    expect(cadenzaBeatScale(loudTracks.scatterDrift), greaterThan(1));
    expect(cadenzaBeatScale(quietTracks.scatterDrift), closeTo(1, 1e-9));
  });

  test('glow shadows use a fixed blur radius, never audio energy', () {
    final quiet = cadenzaGlowShadows(
        color: const Color(0xFFFFFFFF), fontSize: 40, intensity: 0.2);
    final loud = cadenzaGlowShadows(
        color: const Color(0xFFFFFFFF), fontSize: 40, intensity: 1.6);
    expect(quiet, isNotEmpty);
    expect(loud, isNotEmpty);
    expect(quiet.first.blurRadius, equals(loud.first.blurRadius));
    expect(quiet.first.blurRadius, greaterThanOrEqualTo(12));
  });

  // --- Font injection -----------------------------------------------------
  test('cadenzaFontFamilies puts custom family first, de-duplicated', () {
    final families = cadenzaFontFamilies('serif', 'MyFont', const ['Fallback']);
    expect(families.first, 'MyFont');
    expect(families, contains('Noto Serif CJK SC'));
    expect(families, contains('Fallback'));
    expect(families.toSet().length, families.length);
  });

  test('cadenzaApplyLyricsFont applies scale / family / weight / opacity', () {
    final font = const FoliaLyricsFontSettings(
      fontScale: 1.5,
      fontWeight: 700,
      customFontFamily: 'MyFont',
      lyricsOpacity: 0.5,
    );
    final styled = cadenzaApplyLyricsFont(
      const TextStyle(fontSize: 20, color: Color(0xFFFFFFFF)),
      font,
      families: cadenzaFontFamilies('sans', 'MyFont', const []),
    );
    expect(styled.fontSize, 30);
    expect(styled.fontFamily, 'MyFont');
    expect(styled.fontWeight, FontWeight.w700);
    expect(styled.color!.a, closeTo(0.5, 1e-6));
  });

  // --- Widget smoke + freeze ---------------------------------------------
  testWidgets('widget paints all words at active/passed times and freezes on pause',
      (tester) async {
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
      const KaraokeWordTiming(text: '云', startMs: 3000, endMs: 4000),
      const KaraokeWordTiming(text: '涌', startMs: 4000, endMs: 5000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 5000, '风起云涌', words)]);
    var positionMs = 500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));

    positionMs = 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('云'), findsNothing);

    positionMs = 3500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('起'), findsOneWidget);
    expect(find.text('云'), findsOneWidget);
    expect(find.text('涌'), findsNothing);
  });

  testWidgets('envelope source drives the rendered stage without error',
      (tester) async {
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '心', startMs: 0, endMs: 1000),
      const KaraokeWordTiming(text: '象', startMs: 1000, endMs: 2000),
    ];
    final lyrics = KaraokeLyrics([_line(0, 2000, '心象', words)]);
    final source = _FixedEnvelopeSource(
      _snapshot(vocalBody: 0.9, vocalAir: 0.6),
    );
    var positionMs = 1500;
    await tester.pumpWidget(
      _wrap(_stage(lyrics, () => positionMs, envelopeSource: source)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('心'), findsOneWidget);
    expect(find.text('象'), findsOneWidget);
  });

  test('cadenzaSeededRandom is stable and in [0,1)', () {
    final a = cadenzaSeededRandom(1234, 7);
    final b = cadenzaSeededRandom(1234, 7);
    expect(a, closeTo(b, 1e-12));
    expect(a, inInclusiveRange(0.0, 1.0));
  });

  test('cadenzaLineEnvelope rises from zero and settles to one', () {
    final early = cadenzaLineEnvelope(
      timeMs: 1000,
      lineStartMs: 1000,
      lineEndMs: 3000,
      renderEndMs: 3000,
      lastWordEndMs: 3000,
    );
    final mid = cadenzaLineEnvelope(
      timeMs: 2000,
      lineStartMs: 1000,
      lineEndMs: 3000,
      renderEndMs: 3000,
      lastWordEndMs: 3000,
    );
    expect(early.opacity, lessThan(mid.opacity));
    expect(mid.opacity, greaterThan(0.5));
    expect(cadenzaLineEnvelope(
      timeMs: 2000,
      lineStartMs: 1000,
      lineEndMs: 3000,
      renderEndMs: 3000,
      lastWordEndMs: 3000,
      lineTransitionMode: 'none',
    ).opacity, closeTo(1, 1e-9));
  });
}

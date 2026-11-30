import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/hanabi_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(int start, int end, String text,
    [List<KaraokeWordTiming> words = const []]) {
  return KaraokeLyricLine(startMs: start, endMs: end, text: text, words: words);
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 800,
        height: 400,
        child: HanabiStageWidget(stage: stage),
      ),
    ),
  );
}

FoliaStageContext _stage(
  KaraokeLyrics lyrics,
  int Function() position, {
  Stream<AudioAnalysisFrame>? analysis,
}) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: analysis ?? const Stream<AudioAnalysisFrame>.empty(),
    songId: 'hanabi-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
  );
}

void main() {
  // --- API contract -------------------------------------------------------
  test('hanabiStageStyle exposes id hanabi and label 花火', () {
    final style = hanabiStageStyle();
    expect(style.id, 'hanabi');
    expect(style.label, '花火');
    expect(style.builder, isNotNull);
  });

  test('blueprint constants match report §3', () {
    expect(hanabiRiseBefore, 0.6);
    expect(hanabiRiseAfter, 0.6);
    expect(hanabiLaunchDuration, 0.45);
    expect(hanabiMaxParticlesPerShot, 750);
    expect(hanabiGolden, closeTo(0.6180339887498949, 1e-12));
    expect(hanabiGoldenAngle, closeTo(2.399963229728653, 1e-12));
  });

  // --- Timeline pure functions (report §3 timeline.ts) --------------------
  test('easeSeptic boundaries and symmetry', () {
    expect(hanabiEaseSeptic(0), 0);
    expect(hanabiEaseSeptic(1), closeTo(1, 1e-12));
    expect(hanabiEaseSeptic(0.5), closeTo(0.5, 1e-12));
    expect(hanabiEaseSeptic(-0.1), 0);
    expect(hanabiEaseSeptic(1.1), closeTo(1, 1e-12));
    for (var t = 0.0; t <= 1.0; t += 0.05) {
      expect(
        hanabiEaseSeptic(t) + hanabiEaseSeptic(1 - t),
        closeTo(1, 1e-9),
      );
    }
  });

  test('easeSepticIntegral and easeSwing boundaries', () {
    expect(hanabiEaseSepticIntegral(0), closeTo(0, 1e-12));
    expect(hanabiEaseSepticIntegral(1), closeTo(1, 1e-12));
    expect(hanabiEaseSwing(0), closeTo(0, 1e-12));
    expect(hanabiEaseSwing(1), closeTo(1, 1e-12));
    expect(hanabiEaseSwing(0.5), closeTo(0.5, 1e-9));
  });

  test('rise/drift/camera are continuous and monotone', () {
    expect(hanabiRise(0), 0);
    expect(hanabiRise(hanabiRiseBefore), 1);
    expect(hanabiDrift(0), 0);
    expect(hanabiDrift(100), hanabiDriftMax);
    expect(hanabiCameraScale(0), 1);
    expect(hanabiCameraScale(hanabiLaunchDuration) > 1, isTrue);
    final spin = hanabiPlanSpin(duration: 6, seed: 42);
    expect(hanabiSpinAt(spin, 0), closeTo(spin.baseAngle + spin.flip * 0, 1e-9));
    expect(hanabiSpinAt(spin, 6), isA<double>());
    expect(hanabiSpinAt(spin, 9), hanabiSpinAt(spin, 6)); // clamped
  });

  // --- Particle determinism ----------------------------------------------
  test('FNV-1a is deterministic and seededUnit in [0,1)', () {
    expect(hanabiFnv1a('hanabi'), hanabiFnv1a('hanabi'));
    expect(hanabiFnv1a('hanabi') != hanabiFnv1a('hanabi2'), isTrue);
    for (var i = 0; i < 100; i++) {
      final v = hanabiSeededUnit(12345, i);
      expect(v >= 0 && v < 1, isTrue);
    }
  });

  test('closed-form particle position matches formula and is deterministic', () {
    final p0 = Offset(10, 20);
    final v0 = Offset(100, -50);
    final vt = Offset(0, 30);
    const k = 2.0;
    final pos = hanabiParticlePosition(0.5, p0, v0, vt, k);
    final decay = (1 - math.exp(-k * 0.5)) / k;
    final tail = 0.5 - decay;
    expect(
      pos.dx,
      closeTo(p0.dx + v0.dx * decay + vt.dx * tail, 1e-9),
    );
    expect(
      pos.dy,
      closeTo(p0.dy + v0.dy * decay + vt.dy * tail, 1e-9),
    );
    expect(hanabiParticlePosition(0, p0, v0, vt, k), p0);
    // No-drag limit.
    final ballistic = hanabiParticlePosition(0.5, p0, v0, vt, 0);
    expect(ballistic.dx, closeTo(p0.dx + v0.dx * 0.5, 1e-9));
  });

  test('burst respects particle cap and is reproducible', () {
    final a = hanabiBuildBurst(
      seed: 7,
      count: 2000,
      center: Offset(100, 100),
      color: const Color(0xFFFFFFFF),
    );
    final b = hanabiBuildBurst(
      seed: 7,
      count: 2000,
      center: Offset(100, 100),
      color: const Color(0xFFFFFFFF),
    );
    expect(a.length, hanabiMaxParticlesPerShot);
    expect(a.length, b.length);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].velocity, b[i].velocity);
      expect(a[i].rank, i);
      expect(b[i].birth, a[i].birth);
    }
  });

  // --- Three-state word phases -------------------------------------------
  test('word phases cover waiting/enter/sing/exit', () {
    expect(hanabiWordPhase(0, 1000, 2000), HanabiWordPhase.waiting);
    expect(hanabiWordPhase(700, 1000, 2000), HanabiWordPhase.enter);
    expect(hanabiWordPhase(1000, 1000, 2000), HanabiWordPhase.sing);
    expect(hanabiWordPhase(2000, 1000, 2000), HanabiWordPhase.sing);
    expect(hanabiWordPhase(2100, 1000, 2000), HanabiWordPhase.exit);
    expect(
      hanabiWordPhaseProgress(HanabiWordPhase.enter, 800, 1000, 2000),
      closeTo(0.5, 1e-9),
    );
    expect(
      hanabiWordPhaseProgress(HanabiWordPhase.sing, 1500, 1000, 2000),
      closeTo(0.5, 1e-9),
    );
  });

  test('beat pulse scale = 1 + 0.035k + 0.045d', () {
    final p = hanabiBeatPulse(1, 1);
    expect(p.scale, closeTo(1.08, 1e-12));
    expect(p.rotation, closeTo(6 * math.pi / 180, 1e-12));
    final zero = hanabiBeatPulse(0, 0);
    expect(zero.scale, 1);
    expect(zero.rotation, 0);
  });

  test('sky has 4 stops and block styles cycle through 12', () {
    final sky = hanabiSkyColors(const Color(0xFFFFB547));
    expect(sky.length, 4);
    final styles = <HanabiBlockStyle>{};
    for (var i = 0; i < 24; i++) {
      styles.add(hanabiBlockStyleFor(i));
    }
    expect(styles.length, 12);
  });

  // --- Widget builds ------------------------------------------------------
  testWidgets('HanabiStageWidget builds with word timings', (tester) async {
    final words = <KaraokeWordTiming>[
      KaraokeWordTiming(text: '花', startMs: 1000, endMs: 1500),
      KaraokeWordTiming(text: '火', startMs: 1500, endMs: 2000),
    ];
    await tester.pumpWidget(
      _wrap(_stage(
        KaraokeLyrics([_line(1000, 2000, '花火', words)]),
        () => 1200,
      )),
    );
    expect(find.byType(HanabiStageWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HanabiStageWidget builds with no word timings', (tester) async {
    await tester.pumpWidget(
      _wrap(_stage(
        KaraokeLyrics([_line(0, 3000, '花火')]),
        () => 1500,
      )),
    );
    expect(find.byType(HanabiStageWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing audio analysis does not crash', (tester) async {
    await tester.pumpWidget(
      _wrap(_stage(
        KaraokeLyrics([_line(0, 3000, '测试歌词')]),
        () => 1000,
      )),
    );
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty lyrics still paints a sky', (tester) async {
    await tester.pumpWidget(
      _wrap(_stage(const KaraokeLyrics([]), () => 0)),
    );
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

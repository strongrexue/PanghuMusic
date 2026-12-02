import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/diorama_stage.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/folia_word_colors.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

FoliaStageContext _stage({
  required KaraokeLyrics lyrics,
  FoliaEnvelopeSource? envelope,
  int positionMs = 0,
  bool playing = false,
}) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'diorama-test',
    positionNow: () => Duration(milliseconds: positionMs),
    playingNow: () => playing,
    envelopeSource: envelope,
  );
}

KaraokeLyricLine _line(int start, int end, String text,
        [List<KaraokeWordTiming> words = const []]) =>
    KaraokeLyricLine(
      startMs: start,
      endMs: end,
      text: text,
      words: words,
    );

Widget _wrap(FoliaStageContext stage) => MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 400,
          child: DioramaStageWidget(stage: stage),
        ),
      ),
    );

void main() {
  test('dioramaStageStyle identity and builder', () {
    final style = dioramaStageStyle();
    expect(style.id, 'diorama');
    expect(style.label, '镜台');
    expect(style.builder, isNotNull);
  });

  test('particle field is deterministic and family sizes match report', () {
    final a = dioramaBuildParticleField(
      count: 96,
      seed: 17,
      family: DioramaFamily.pointCloud,
    );
    final b = dioramaBuildParticleField(
      count: 96,
      seed: 17,
      family: DioramaFamily.pointCloud,
    );
    expect(a.length, 96);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].base.x, b[i].base.x);
      expect(a[i].phase, b[i].phase);
    }
    expect(dioramaFamilySize(DioramaFamily.corridor), 7.4);
    expect(dioramaFamilySize(DioramaFamily.box), 0.55);
    expect(dioramaFamilySize(DioramaFamily.cylinder), 0.58);
    expect(dioramaFamilySize(DioramaFamily.torus), 0.68);
    expect(kDioramaFamilies.length, 10);
  });

  test('camera path: 13 shots, smoothDamp and truck saturation', () {
    expect(kDioramaShots.length, 13);
    expect(dioramaShotForLine(0).index, 0);
    expect(dioramaShotForLine(1).index, 1);
    final angles = dioramaPathAngles(0, 0);
    expect(angles.yaw, closeTo(0, 1e-9));
    expect(angles.pitch.abs(), lessThanOrEqualTo(0.32 + 1e-9));
    expect(dioramaResolveReadHeadTruck(100), closeTo(1.4, 1e-6));
    expect(dioramaResolveReadHeadTruck(-100), closeTo(-1.4, 1e-6));
    expect(
      dioramaSmoothDamp(0, 1, 0, 0.2, 1 / 60),
      greaterThan(0),
    );
    final poseA = dioramaCameraPose(
      lineIndex: 1,
      progress: 0.4,
      wordOffset: 0.3,
      seed: 7,
      shot: DioramaShot.hold,
    );
    final poseB = dioramaCameraPose(
      lineIndex: 1,
      progress: 0.4,
      wordOffset: 0.3,
      seed: 7,
      shot: DioramaShot.hold,
    );
    expect(poseA, poseB);
  });

  test('projection: point in front visible, behind clipped', () {
    const camera = DioramaCameraPose(
      position: DioramaVec3(0, 0, 0),
      yaw: 0,
      pitch: 0,
      roll: 0,
    );
    final front = dioramaProject(
      const DioramaVec3(0, 0, 10),
      camera,
      viewport: const Size(800, 400),
    );
    expect(front.visible, isTrue);
    expect(front.x, closeTo(400, 1e-6));
    expect(front.y, closeTo(200, 1e-6));
    final behind = dioramaProject(
      const DioramaVec3(0, 0, -5),
      camera,
      viewport: const Size(800, 400),
    );
    expect(behind.visible, isFalse);
    // 蓝本 resolveTextLife + three.js Fog：2.0–12 全显，12–30 线性雾化，
    // 0.9–2.0 近端溶解，30 之外不可见。
    expect(dioramaFogAlpha(0.5, 12, 30), 0);
    expect(dioramaFogAlpha(1.45, 12, 30), closeTo(0.5, 0.01));
    expect(dioramaFogAlpha(5, 12, 30), 1);
    expect(dioramaFogAlpha(10, 12, 30), 1);
    expect(dioramaFogAlpha(21, 12, 30), closeTo(0.5, 1e-9));
    expect(dioramaFogAlpha(35, 12, 30), 0);
  });

  test('corridor field: shape clusters + dust, fit scale + glyph scale', () {
    final field = dioramaBuildCorridorField(count: 576, seed: 42);
    expect(field.length, 576);
    // 簇 + 尘：不全是 pointCloud，且 z 沿走廊展开。
    final families = field.map((p) => p.family).toSet();
    expect(families.length, greaterThan(1));
    expect(families.contains(DioramaFamily.pointCloud), isTrue);
    final zs = field.map((p) => p.base.z).toList();
    expect(zs.reduce((a, b) => a < b ? a : b), lessThan(0));
    expect(zs.reduce((a, b) => a > b ? a : b), greaterThan(15));
    // 逐行适配：短行不缩，长行缩到不重叠，下限 0.28。
    expect(dioramaGlyphFitScale(1), 1.0);
    expect(dioramaGlyphFitScale(10), closeTo(0.885, 0.01));
    expect(dioramaGlyphFitScale(24), closeTo(0.347, 0.01));
    // hero 距离 5.2、592px 短边：字约 0.62 世界单位高 ≈ 73px。
    const camera = DioramaCameraPose(
      position: DioramaVec3(0, 0, 0),
      yaw: 0,
      pitch: 0,
      roll: 0,
    );
    final hero = dioramaProject(
      const DioramaVec3(0, 0, 5.2),
      camera,
      viewport: const Size(1280, 592),
    );
    expect(hero.visible, isTrue);
    expect(29.76 * dioramaGlyphScale(hero.scale, 29.76, 1.0), closeTo(73, 3));
  });

  test('envelope mapping: 5 bands to 3 and band tracker onset', () {
    const bands = AudioBands(
      bass: 0.8,
      lowMid: 0.3,
      mid: 0.6,
      vocal: 0.4,
      treble: 0.2,
    );
    final mapped = dioramaMapAudioBands(bands);
    expect(mapped.bass, closeTo(0.8, 1e-9));
    expect(mapped.mid, closeTo(0.5, 1e-9));
    expect(mapped.treble, closeTo(0.2, 1e-9));
    final env = FoliaEnvelopeSnapshot.zero;
    final combined = dioramaMapEnvelope(env, bands);
    expect(combined.bass, closeTo(0.44, 1e-9));
    expect(dioramaFlowSpeed(1), 1.55);
    expect(dioramaFlowSpeed(0), 0.3);

    var state = DioramaBandState.zero;
    for (var i = 0; i < 60; i++) {
      state = dioramaBandTrackerStep(state, 0.9, 1 / 60);
    }
    expect(state.onset, isTrue);
    expect(state.fast, greaterThan(0.8));
    expect(dioramaBandTrackerStep(state, 0, 1 / 5).onset, isFalse);
  });

  test('ripple and spring are deterministic', () {
    expect(dioramaRipple(0, 0), 0);
    final r1 = dioramaRipple(3, 0.5);
    final r2 = dioramaRipple(3, 0.5);
    expect(r1, r2);
    final spring = dioramaSpringStep(0, 0, 1);
    expect(spring.value, greaterThan(0));
    expect(spring.value, lessThan(1));
  });

  test('three-color mix and keyword coloring', () {
    const primary = Color(0xFFFFFFFF);
    const accent = Color(0xFFFFB547);
    const secondary = Color(0xFF71717A);
    final mixed = dioramaThreeColorMix(primary, accent, secondary, 0, 0);
    final hot = dioramaThreeColorMix(primary, accent, secondary, 0, 1);
    expect(mixed, isA<Color>());
    expect(hot, isA<Color>());
    final theme = FoliaTheme.fallback.copyWith(
      wordColors: const [FoliaWordColor(word: '心', color: Color(0xFFFF0000))],
    );
    expect(
      dioramaColorForWord('心', theme, keywordColoring: true),
      const Color(0xFFFF0000),
    );
    expect(
      dioramaColorForWord('心', theme, keywordColoring: false),
      theme.primary,
    );
  });

  test('glyph timing and gradient', () {
    final line = _line(1000, 3000, '风起', const [
      KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
    ]);
    final glyphs = dioramaGlyphsForLine(line);
    expect(glyphs.length, 2);
    expect(glyphs[0].sungMixAt(1500), closeTo(0.5, 1e-9));
    expect(glyphs[0].offsetInLine(2), -1);
    expect(dioramaGradientEnergy(1, 0.2), 1);
    expect(dioramaGradientEnergy(1, 3), 0);
  });

  testWidgets('renders with envelope and word timing without crash',
      (tester) async {
    const words = [
      KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
    ];
    final stage = _stage(
      lyrics: KaraokeLyrics([_line(1000, 3000, '风起', words)]),
      envelope: FoliaApproxEnvelopeSource.fixed(
        const AudioBands(bass: 0.4, lowMid: 0, mid: 0.3, vocal: 0.2, treble: 0.1),
      ),
      positionMs: 1500,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('renders with no envelope and empty lyrics', (tester) async {
    final stage = _stage(lyrics: const KaraokeLyrics([]));
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('frozen clock with playing=true does not crash', (tester) async {
    final stage = _stage(
      lyrics: KaraokeLyrics([
        _line(0, 5000, '镜台', const [
          KaraokeWordTiming(text: '镜', startMs: 0, endMs: 2500),
          KaraokeWordTiming(text: '台', startMs: 2500, endMs: 5000),
        ]),
      ]),
      positionMs: 1000,
      playing: true,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}

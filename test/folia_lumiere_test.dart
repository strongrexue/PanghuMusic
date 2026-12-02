import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/lumiere_line_art.dart';
import 'package:panghu_music/features/folia/lumiere_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(
  int start,
  int end,
  String text, [
  List<KaraokeWordTiming> words = const <KaraokeWordTiming>[],
]) {
  return KaraokeLyricLine(
    startMs: start,
    endMs: end,
    text: text,
    words: words,
  );
}

FoliaStageContext _stage(
  KaraokeLyrics lyrics,
  int Function() position, {
  FoliaEnvelopeSource? envelopeSource,
}) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'lumiere-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
    lyricsFont: const FoliaLyricsFontSettings(),
    envelopeSource: envelopeSource,
  );
}

class _FixedEnvelopeSource extends FoliaEnvelopeSource {
  _FixedEnvelopeSource(this.snapshot);

  final FoliaEnvelopeSnapshot snapshot;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) => snapshot;
}

FoliaEnvelopeSnapshot _snapshot({double bass = 0, double treble = 0, double energy = 0}) {
  return FoliaEnvelopeSnapshot(
    drums: 0,
    bass: bass,
    vocals: 0,
    other: 0,
    energy: energy,
    kick: 0,
    snare: 0,
    hat: 0,
    vocalAir: 0,
    brightness: 0,
    vocalBody: 0,
    pad: 0,
  );
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 800,
        height: 400,
        child: LumiereStageWidget(stage: stage),
      ),
    ),
  );
}

void main() {
  group('style identity', () {
    test('id / label', () {
      final FoliaStageStyle style = lumiereStageStyle();
      expect(style.id, 'lumiere');
      expect(style.label, '绘光');
    });

    testWidgets('builder builds a LumiereStageWidget', (WidgetTester tester) async {
      final FoliaStageStyle style = lumiereStageStyle();
      final FoliaStageContext stage = _stage(
        const KaraokeLyrics(<KaraokeLyricLine>[]),
        () => 0,
      );
      late Widget built;
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (BuildContext context) {
          built = style.builder(context, stage);
          return const SizedBox.shrink();
        }),
      ));
      expect(built, isA<LumiereStageWidget>());
      expect((built as LumiereStageWidget).stage, same(stage));
    });
  });

  group('data layer', () {
    test('100 profiles, 10 per family', () {
      expect(kLumiereProfiles.length, 100);
      for (final LumiereFamily family in LumiereFamily.values) {
        expect(
          lumiereFamilyProfiles(family).length,
          10,
          reason: 'family $family should have 10 profiles',
        );
      }
      final Set<String> kinds =
          kLumiereProfiles.map((LumiereProfile p) => p.kind).toSet();
      expect(kinds.length, 100);
    });

    test('profileOf falls back to zenith', () {
      expect(lumiereProfileOf('zenith-shaft').kind, 'zenith-shaft');
      final LumiereProfile fallback = lumiereProfileOf('no-such-kind');
      expect(fallback.kind, kLumiereProfiles.first.kind);
      expect(fallback.family, LumiereFamily.zenith);
    });

    test('family labels cover every family', () {
      for (final LumiereFamily family in LumiereFamily.values) {
        expect(kLumiereFamilyLabels[family], isNotNull);
        expect(kLumiereFamilyLooks[family], isNotNull);
      }
    });
  });

  group('program layer', () {
    test('moodsForEnergy boundaries', () {
      expect(lumiereMoodsForEnergy(0),
          <LumiereMood>[LumiereMood.quiet, LumiereMood.neutral]);
      expect(lumiereMoodsForEnergy(.329), isNotNull);
      expect(lumiereMoodsForEnergy(.33), isNull);
      expect(lumiereMoodsForEnergy(.659), isNull);
      expect(lumiereMoodsForEnergy(.66),
          <LumiereMood>[LumiereMood.neutral, LumiereMood.loud]);
      expect(lumiereMoodsForEnergy(1),
          <LumiereMood>[LumiereMood.neutral, LumiereMood.loud]);
    });

    test('planShots inserts bridge shots across a long gap', () {
      final KaraokeLyrics lyrics = KaraokeLyrics(<KaraokeLyricLine>[
        _line(0, 2000, '第一句'),
        _line(2500, 4000, '第二句'),
        _line(9000, 11000, '第三句'),
      ]);
      final List<LumiereLine> lines = lumiereLinesFrom(lyrics);
      expect(lines.length, 3);

      final List<LumiereParagraph> paragraphs = lumiereParagraphs(lines);
      final List<LumiereShot> shots = lumierePlanShots(paragraphs);
      final List<LumiereShot> bridges =
          shots.where((LumiereShot s) => s.bridge).toList();

      expect(bridges, isNotEmpty, reason: '4s+ gap should yield a bridge shot');
      for (final LumiereShot bridge in bridges) {
        expect(bridge.lines, isEmpty);
        expect(bridge.end, greaterThan(bridge.start));
      }
      // 镜头首尾相接且单调。
      for (int i = 1; i < shots.length; i++) {
        expect(shots[i].start, greaterThanOrEqualTo(shots[i - 1].start - 1e-9));
      }
    });

    test('short lines merge two per shot', () {
      final List<LumiereLine> lines = <LumiereLine>[
        const LumiereLine(index: 0, start: 0, end: 1.2, text: 'a'),
        const LumiereLine(index: 1, start: 1.2, end: 2.4, text: 'b'),
        const LumiereLine(index: 2, start: 2.4, end: 3.6, text: 'c'),
      ];
      final List<List<LumiereLine>> groups = lumiereGroupLines(lines);
      expect(groups.length, 2);
      expect(groups.first.length, 2);
    });

    test('castShot avoids the recent three and same family', () {
      final List<LumiereProfile> recent = <LumiereProfile>[
        kLumiereProfiles[0],
        kLumiereProfiles[1],
        kLumiereProfiles[2],
      ];
      final Set<String> recentKinds =
          recent.map((LumiereProfile p) => p.kind).toSet();
      for (int i = 0; i < 20; i++) {
        final LumiereProfile cast = lumiereCastShot(
          seed: 'song',
          paragraphIndex: i,
          energy: .8,
          recent: recent,
        );
        expect(recentKinds.contains(cast.kind), isFalse);
      }
    });

    test('castShot is deterministic for the same seed', () {
      final LumiereProfile a = lumiereCastShot(
        seed: 'song',
        paragraphIndex: 3,
        energy: .2,
      );
      final LumiereProfile b = lumiereCastShot(
        seed: 'song',
        paragraphIndex: 3,
        energy: .2,
      );
      expect(a.kind, b.kind);
    });

    test('bridge pool stays inside bridge families', () {
      final List<LumiereProfile> pool = kLumiereProfiles
          .where((LumiereProfile p) => kLumiereBridgeFamilies.contains(p.family))
          .toList(growable: false);
      expect(pool, isNotEmpty);
      for (int i = 0; i < 10; i++) {
        final LumiereProfile cast = lumiereCastShot(
          seed: 'song',
          paragraphIndex: i,
          energy: .5,
          pool: pool,
        );
        expect(kLumiereBridgeFamilies.contains(cast.family), isTrue);
      }
    });

    test('transitions are deterministic and never repeat the previous kind', () {
      LumiereTransitionKind? previous;
      for (int i = 0; i < 12; i++) {
        final LumiereTransitionKind kind =
            lumiereChooseTransition('song', i, previous);
        expect(kind == previous, isFalse);
        final LumiereTransitionKind again =
            lumiereChooseTransition('song', i, previous);
        expect(again, kind);
        previous = kind;
      }
    });

    test('transition durations match the blueprint clamps', () {
      expect(lumiereTransitionDuration(LumiereTransitionKind.focusPull, 4), .6);
      expect(lumiereTransitionDuration(LumiereTransitionKind.lightsOut, 4), 1.1);
      expect(lumiereTransitionDuration(LumiereTransitionKind.flareCut, 4), 1.1);
      expect(lumiereTransitionEnterClamp(LumiereTransitionKind.focusPull), .3);
      expect(lumiereTransitionEnterClamp(LumiereTransitionKind.lightsOut), .4);
    });
  });

  group('audio layer', () {
    test('audioLift follows 1 + 0.15 * bass^1.5', () {
      expect(lumiereAudioLift(0), 1);
      expect(lumiereAudioLift(1), closeTo(1.15, 1e-9));
      expect(lumiereAudioLift(4), closeTo(1 + .15 * 8, 1e-9));
      expect(lumiereAudioLift(-1), 1);
    });

    test('low-pass attacks fast, releases slow and zeroes on pause', () {
      final LumiereAudioSmoother smoother = LumiereAudioSmoother();
      smoother.sample(_snapshot(bass: 1, treble: 1, energy: 1), nowMs: 1000, paused: false);
      expect(smoother.bass, greaterThan(.9));
      expect(smoother.power, greaterThan(.9));

      // 100ms 后掉到 0：一阶低通按 RELEASE 缓慢下降，不会立刻归零。
      smoother.sample(_snapshot(), nowMs: 1100, paused: false);
      expect(smoother.bass, greaterThan(0));
      expect(smoother.bass, lessThan(.9));

      smoother.sample(_snapshot(bass: 1), nowMs: 1200, paused: true);
      expect(smoother.bass, 0);
      expect(smoother.power, 0);
    });

    test('sample with a null envelope zeroes the levels', () {
      final LumiereAudioSmoother smoother = LumiereAudioSmoother();
      smoother.sample(_snapshot(bass: 1), nowMs: 0, paused: false);
      smoother.sample(null, nowMs: 16, paused: false);
      expect(smoother.bass, 0);
      expect(smoother.treble, 0);
      expect(smoother.power, 0);
    });
  });

  group('text layer', () {
    test('glyphProgress clamps and uses a 0.08s floor', () {
      const LumiereGlyphTiming timing = LumiereGlyphTiming(1.0, 1.5);
      expect(lumiereGlyphProgress(.9, timing), 0);
      expect(lumiereGlyphProgress(1.25, timing), closeTo(.5, 1e-9));
      expect(lumiereGlyphProgress(2.0, timing), 1);

      const LumiereGlyphTiming instant = LumiereGlyphTiming(2.0, 2.0);
      expect(lumiereGlyphProgress(2.04, instant), closeTo(.5, 1e-9));
      expect(lumiereGlyphProgress(2.2, instant), 1);
    });

    test('flashEnvelope rises for 0.15s then decays', () {
      expect(lumiereFlashEnvelope(0), 0);
      expect(lumiereFlashEnvelope(-1), 0);
      expect(lumiereFlashEnvelope(.075), closeTo(.5, 1e-9));
      expect(lumiereFlashEnvelope(.15), closeTo(1, 1e-9));
      expect(lumiereFlashEnvelope(1.15), closeTo(math.exp(-2), 1e-9));
    });

    test('glyph timings cover every syllable of the line', () {
      final LumiereLine line = LumiereLine(
        index: 0,
        start: 1.0,
        end: 3.0,
        text: '一二三',
      );
      final List<LumiereGlyphTiming> timings = lumiereBuildGlyphTimings(line);
      expect(timings, isNotEmpty);
      expect(timings.first.start, closeTo(1.0, 1e-6));
      expect(timings.last.end, closeTo(3.0, 1e-6));
      for (int i = 1; i < timings.length; i++) {
        expect(timings[i].start, greaterThanOrEqualTo(timings[i - 1].start));
      }
    });
  });

  group('dark field', () {
    test('light background is darkened to near-black with alpha floor 0.94',
        () {
      // 蓝本 lumiereDarkField.ts：浅色主题（亮度 > 0.18）颜色压暗到
      // 6%、alpha 保底 0.94，否则光束等浅色元素画在浅底上全被洗掉
      //（A 有光、B 无光就是这么来的：B 是浅色模式 #F5F5F4）。
      final ({Color color, double alpha}) field =
          lumiereDarkField(const Color(0xFFF5F5F4), 0.75);
      expect(field.color.red, lessThanOrEqualTo(20));
      expect(field.color.green, lessThanOrEqualTo(20));
      expect(field.color.blue, lessThanOrEqualTo(20));
      expect(field.alpha, closeTo(0.94, 1e-9));
    });

    test('dark background uses the darkField value', () {
      final ({Color color, double alpha}) field =
          lumiereDarkField(const Color(0xFF09090B), 0.75);
      expect(field.color.red, lessThanOrEqualTo(2));
      expect(field.color.green, lessThanOrEqualTo(2));
      expect(field.color.blue, lessThanOrEqualTo(2));
      expect(field.alpha, closeTo(0.75, 1e-9));
    });

    test('darkField is floored at 0.94 for bright themes, kept for dark ones',
        () {
      final bright = lumiereDarkField(const Color(0xFFF5F5F4), 0.5);
      expect(bright.alpha, closeTo(0.94, 1e-9));
      final dark = lumiereDarkField(const Color(0xFF09090B), 0.5);
      expect(dark.alpha, closeTo(0.5, 1e-9));
    });
  });

  group('hero size, camera, cpu light, line art', () {
    test('heroPx is heroSize * height (scene.ts:303)', () {
      // 之前多乘了 1.9 再 clamp 到 108：862px 屏上 0.085 的光位算出 139
      // 再压到 108，比蓝本的 73 大约 1.5 倍。
      expect(lumiereHeroPx(862, 0.085), closeTo(73.27, 0.01));
      expect(lumiereHeroPx(800, 0.085), closeTo(68, 1e-9));
      expect(lumiereHeroPx(2000, 0.085), 108);
      expect(lumiereHeroPx(100, 0.085), 16);
    });

    test('camera transform matches createLumiereCamera at span start', () {
      final LumiereCameraTransform t = lumiereCameraTransform(
        camera: const LumiereCamera(0.035, 0, -0.006),
        time: 0,
        startTime: 0,
        endTime: 100,
        aspect: 1.5,
      );
      expect(t.pivotX, closeTo(0.75, 1e-9));
      expect(t.pivotY, closeTo(0.5, 1e-9));
      expect(t.x, closeTo(0.7555, 1e-3));
      expect(t.y, closeTo(0.5023, 1e-3));
      expect(t.scale, closeTo(1.00515, 1e-4));
      expect(t.rotation, closeTo(0.00345, 1e-4));
    });

    test('camera pushes in over the span', () {
      const LumiereCamera camera = LumiereCamera(0.035, 0, -0.006);
      final LumiereCameraTransform start = lumiereCameraTransform(
        camera: camera, time: 0, startTime: 0, endTime: 100, aspect: 1.5);
      final LumiereCameraTransform end = lumiereCameraTransform(
        camera: camera, time: 100, startTime: 0, endTime: 100, aspect: 1.5);
      expect(end.scale, greaterThan(start.scale));
      expect(end.scale, closeTo(1.0373, 1e-3));
      expect(end.rotation.abs(), lessThanOrEqualTo(0.004));
    });

    test('beamMask is bright on axis, zero behind and off axis', () {
      LumiereResolvedBeam beam() => LumiereResolvedBeam(
            ox: 0.75,
            oy: 0,
            dx: 0,
            dy: 1,
            halfWidth: 0.025,
            tanSpread: math.tan(0.09),
            softness: 0.6,
            length: 0.8,
            intensity: 0.95,
            streaks: 0.6,
            streakFreq: 7,
            streakPhase: 0,
            color: const <double>[1, 1, 1],
            core: 0.75,
            goboPattern: 0,
            goboFrequency: 0,
            goboDuty: 1,
            goboPhase: 0,
            spectrum: 0,
            reach: 0,
          );
      final LumiereResolvedBeam b = beam();
      expect(lumiereBeamMask(b, 0.75, 0.4), greaterThan(0.2));
      expect(lumiereBeamMask(b, 0.75, 0.4), lessThan(0.3));
      expect(lumiereBeamMask(b, 0.75, -0.1), 0);
      expect(lumiereBeamMask(b, 0.2, 0.4), 0);
      expect(lumiereLightAt(<LumiereResolvedBeam>[b, b], 0.75, 0.4),
          closeTo(2 * lumiereBeamMask(b, 0.75, 0.4), 1e-9));
      expect(lumiereCompressLight(0), 0);
      expect(lumiereCompressLight(1), closeTo(1 - math.exp(-1), 1e-9));
      expect(lumiereCompressLight(10), greaterThan(0.9999));
    });

    test('standard art has paths, nodes and a dashed halo arc', () {
      final LumiereLineRng rng = LumiereLineRng(42);
      final LumiereLineArtSpec spec =
          lumiereStandardArt(aspect: 1.5, random: rng.next);
      expect(spec.paths, isNotEmpty);
      expect(spec.nodes, isNotEmpty);
      expect(spec.paths.any((LumiereLinePath p) => p.dash != null), isTrue);
      expect(spec.paths.every((LumiereLinePath p) => p.span > 0), isTrue);
      expect(spec.paths.every((LumiereLinePath p) => p.total > 0), isTrue);
    });

    test('line art spec selection follows family and lineArt enum', () {
      final LumiereProfile lattice = kLumiereProfiles.firstWhere(
          (LumiereProfile p) =>
              p.family == LumiereFamily.lattice &&
              p.lineArt == LumiereLineArt.custom);
      final LumiereLineArtSpec latticeSpec = lumiereLineArtSpecFor(
        profile: lattice,
        aspect: 1.5,
        seed: lumiereLineArtSeed(lattice.kind, 0),
        beams: const <LumiereResolvedBeam>[],
      );
      expect(latticeSpec.paths, isNotEmpty);

      final LumiereProfile standard = kLumiereProfiles.firstWhere(
          (LumiereProfile p) => p.lineArt == LumiereLineArt.standard);
      expect(
          lumiereLineArtSpecFor(
            profile: standard,
            aspect: 1.5,
            seed: lumiereLineArtSeed(standard.kind, 0),
            beams: const <LumiereResolvedBeam>[],
          ).paths,
          isNotEmpty);

      final LumiereProfile lamps = kLumiereProfiles.firstWhere(
          (LumiereProfile p) => p.lineArt == LumiereLineArt.lamps);
      final LumiereResolvedBeam beam = LumiereResolvedBeam(
        ox: 0.75,
        oy: 0,
        dx: 0,
        dy: 1,
        halfWidth: 0.025,
        tanSpread: 0.1,
        softness: 0.6,
        length: 0.8,
        intensity: 0.9,
        streaks: 0.5,
        streakFreq: 7,
        streakPhase: 0,
        color: const <double>[1, 1, 1],
        core: 0.5,
        goboPattern: 0,
        goboFrequency: 0,
        goboDuty: 1,
        goboPhase: 0,
        spectrum: 0,
        reach: 0,
      );
      final LumiereLineArtSpec lampsSpec = lumiereLineArtSpecFor(
        profile: lamps,
        aspect: 1.5,
        seed: lumiereLineArtSeed(lamps.kind, 0),
        beams: <LumiereResolvedBeam>[beam],
      );
      expect(lampsSpec.paths, isNotEmpty);
      expect(lampsSpec.nodes, isNotEmpty);
    });

    test('line art seed is deterministic per kind and shot', () {
      expect(lumiereLineArtSeed('zenith-shaft', 0),
          lumiereLineArtSeed('zenith-shaft', 0));
      expect(lumiereLineArtSeed('zenith-shaft', 0),
          isNot(lumiereLineArtSeed('zenith-shaft', 1)));
      expect(lumiereLineArtSeed('zenith-shaft', 0),
          isNot(lumiereLineArtSeed('zenith-fan', 0)));
    });

    testWidgets('a sung glyph flashes from its start, not its end',
        (WidgetTester tester) async {
      // 1.25s 时第二音节（1.0–2.0s）正唱到一半：按蓝本 age = time -
      // start，flash 应 > 0；旧代码用 time - end（还是负数）会得 0。
      final KaraokeLyrics lyrics = KaraokeLyrics(<KaraokeLyricLine>[
        _line(0, 4000, '绘光测试'),
      ]);
      await tester.pumpWidget(_wrap(_stage(lyrics, () => 1250)));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final CustomPaint painted =
          tester.widget<CustomPaint>(find.byType(CustomPaint).last);
      final LumiereStagePainter painter =
          painted.painter as LumiereStagePainter;
      final List<LumiereGlyphBox> mid = painter.glyphs
          .where((LumiereGlyphBox g) => g.progress > 0 && g.progress < 1)
          .toList(growable: false);
      expect(mid, isNotEmpty);
      expect(mid.every((LumiereGlyphBox g) => g.flash > 0), isTrue);
      // 线稿与运镜也已接上：当前镜头的线稿非空且包络 > 0。
      expect(painter.lineArt.paths, isNotEmpty);
      expect(painter.lineArtFade, greaterThan(0));
      expect(painter.camera.scale, greaterThanOrEqualTo(1));
    });
  });

  group('widget', () {
    testWidgets('renders without an envelope source', (WidgetTester tester) async {
      int now = 1500;
      final KaraokeLyrics lyrics = KaraokeLyrics(<KaraokeLyricLine>[
        _line(0, 2000, '绘光测试'),
        _line(2000, 4000, '第二句'),
      ]);
      await tester.pumpWidget(_wrap(_stage(lyrics, () => now)));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsWidgets);

      now = 2500;
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders with an envelope source', (WidgetTester tester) async {
      final KaraokeLyrics lyrics = KaraokeLyrics(<KaraokeLyricLine>[
        _line(0, 3000, '有包络'),
      ]);
      await tester.pumpWidget(_wrap(_stage(
        lyrics,
        () => 1200,
        envelopeSource: _FixedEnvelopeSource(
          _snapshot(bass: .8, treble: .4, energy: .7),
        ),
      )));
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty lyrics render nothing', (WidgetTester tester) async {
      await tester.pumpWidget(_wrap(
        _stage(const KaraokeLyrics(<KaraokeLyricLine>[]), () => 0),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(LumiereStageWidget), findsOneWidget);
    });

    testWidgets('frozen clock keeps a stable frame', (WidgetTester tester) async {
      final KaraokeLyrics lyrics = KaraokeLyrics(<KaraokeLyricLine>[
        _line(0, 4000, '冻结时钟'),
      ]);
      await tester.pumpWidget(_wrap(_stage(lyrics, () => 1000)));
      await tester.pump(const Duration(milliseconds: 16));
      final CustomPaint first = tester.widget<CustomPaint>(
        find.byType(CustomPaint).last,
      );
      await tester.pump(const Duration(milliseconds: 500));
      final CustomPaint second = tester.widget<CustomPaint>(
        find.byType(CustomPaint).last,
      );
      expect(tester.takeException(), isNull);
      expect(first.size, second.size);
    });
  });
}

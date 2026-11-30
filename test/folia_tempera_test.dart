import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/folia/tempera_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

/// Minimal KaraokeLyrics fixture: three lines, each with two timed words.
KaraokeLyrics _lyrics() {
  const l1 = KaraokeLyricLine(
    startMs: 0,
    endMs: 2000,
    text: '凝彩歌词',
    words: [
      KaraokeWordTiming(text: '凝彩', startMs: 0, endMs: 900),
      KaraokeWordTiming(text: '歌词', startMs: 900, endMs: 2000),
    ],
  );
  const l2 = KaraokeLyricLine(
    startMs: 2500,
    endMs: 4600,
    text: '夏日街角',
    words: [
      KaraokeWordTiming(text: '夏日', startMs: 2500, endMs: 3500),
      KaraokeWordTiming(text: '街角', startMs: 3500, endMs: 4600),
    ],
  );
  const l3 = KaraokeLyricLine(
    startMs: 5200,
    endMs: 7200,
    text: '光影交错',
    words: [
      KaraokeWordTiming(text: '光影', startMs: 5200, endMs: 6200),
      KaraokeWordTiming(text: '交错', startMs: 6200, endMs: 7200),
    ],
  );
  return KaraokeLyrics([l1, l2, l3]);
}

class _FixedEnvelopeSource extends FoliaEnvelopeSource {
  _FixedEnvelopeSource(this.snapshot);

  final FoliaEnvelopeSnapshot snapshot;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) => snapshot;
}

Widget _wrap(Widget child) => MaterialApp(
  theme: ThemeData(useMaterial3: true),
  home: Scaffold(body: child),
);

FoliaStageContext _stage({
  KaraokeLyrics? lyrics,
  FoliaEnvelopeSource? envelopeSource,
  Stream<AudioAnalysisFrame>? analysis,
  FoliaLyricsFontSettings? lyricsFont,
  int Function()? positionNow,
  bool Function()? playingNow,
}) {
  final position = positionNow ?? (() => 1000);
  return FoliaStageContext(
    lyrics: lyrics ?? _lyrics(),
    theme: FoliaTheme.fallback,
    analysis: analysis ?? const Stream<AudioAnalysisFrame>.empty(),
    songId: 'tempera-test-song',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: playingNow ?? () => true,
    envelopeSource: envelopeSource,
    lyricsFont: lyricsFont ?? const FoliaLyricsFontSettings(),
  );
}

void main() {
  group('tempera style entry / API contract', () {
    test('style id and label match blueprint', () {
      final style = temperaStageStyle();
      expect(style.id, 'tempera');
      expect(style.label, '凝彩');
      expect(style.builder, isNotNull);
    });

    test('tempera order is 20 (blueprint entry.tsx:22)', () {
      expect(temperaOrder, 20);
    });

    test('builder returns a TemperaStageWidget', () {
      final widget = temperaStageStyle().builder(_FakeBuildContext(), _stage());
      expect(widget, isA<TemperaStageWidget>());
    });
  });

  group('TemperaTuning defaults (blueprint types.ts:888-914)', () {
    test('all DEFAULT_TEMPERA_TUNING scalar fields match', () {
      const t = TemperaTuning.defaults;
      expect(t.cameraIntensity, 1);
      expect(t.glyphMotion, 1);
      expect(t.wholeLineLyrics, isFalse);
      expect(t.glyphSettleStretch, 0.5);
      expect(t.depthOfField, 1);
      expect(t.depthPan, 1);
      expect(t.glyphDepth, 1);
      expect(t.colorMode, 'duo');
      expect(t.showBlocks, isTrue);
      expect(t.showDecor, isTrue);
      expect(t.showCornerMarks, isTrue);
      expect(t.textInversion, isTrue);
      expect(t.layerImageFrequency, 0.6);
      expect(t.enableTransitions, isTrue);
      expect(t.textureResolution, 1.5);
      expect(t.postProcessEnabled, isTrue);
      expect(t.postProcessTextureCompression, isFalse);
      expect(t.postProcessGrain, 0.2);
      expect(t.postProcessContrast, 0);
      expect(t.postProcessRgbShift, 0);
      expect(t.postProcessVignette, 0.85);
      expect(t.postProcessLensDistortion, 0.3);
    });

    test('copyWith overrides only named fields', () {
      const t = TemperaTuning.defaults;
      final copy = t.copyWith(
        glyphMotion: 0.4,
        showCornerMarks: false,
        postProcessVignette: 0.2,
      );
      expect(copy.glyphMotion, 0.4);
      expect(copy.showCornerMarks, isFalse);
      expect(copy.postProcessVignette, 0.2);
      expect(copy.colorMode, 'duo');
      expect(copy.postProcessGrain, 0.2);
    });
  });

  group('shot compilation + geometry determinism', () {
    test('lyricEndTime is last word end; endTime is tiled to next shot', () {
      final shots = compileTemperaShots(_lyrics(), seed: 1);
      final main = shots.where((s) => !s.isBridge).toList();
      expect(main.length, 3);
      expect(main[0].lyricEndTime, 2000);
      // endTime tiled up to the next line's start (2500), not 2000.
      expect(main[0].endTime, 2500);
      expect(main[1].lyricEndTime, 4600);
      expect(main[1].endTime, 5200);
      expect(main[2].lyricEndTime, 7200);
      expect(main[2].endTime, 7200);
    });

    test('bridge injected for instrumental gap >= 1200ms', () {
      final shots = compileTemperaShots(_lyrics(), seed: 1);
      final bridges = shots.where((s) => s.isBridge).toList();
      // gaps are 500ms and 600ms, so no bridge.
      expect(bridges, isEmpty);

      const gapped = KaraokeLyrics([
        KaraokeLyricLine(
          startMs: 0,
          endMs: 1000,
          text: '前',
          words: [KaraokeWordTiming(text: '前', startMs: 0, endMs: 1000)],
        ),
        KaraokeLyricLine(
          startMs: 4000,
          endMs: 5000,
          text: '后',
          words: [KaraokeWordTiming(text: '后', startMs: 4000, endMs: 5000)],
        ),
      ]);
      final gappedShots = compileTemperaShots(gapped, seed: 2);
      expect(gappedShots.any((s) => s.isBridge), isTrue);
    });

    test('composition and hatch are deterministic for the same seed', () {
      final shot = compileTemperaShots(_lyrics(), seed: 3).first;
      const size = Size(400, 300);
      final a = buildTemperaComposition(
        shot: shot,
        size: size,
        ink: Colors.black,
        paper: Colors.white,
        accent: Colors.deepOrange,
      );
      final b = buildTemperaComposition(
        shot: shot,
        size: size,
        ink: Colors.black,
        paper: Colors.white,
        accent: Colors.deepOrange,
      );
      expect(a.blocks.length, b.blocks.length);
      for (var i = 0; i < a.blocks.length; i++) {
        expect(a.blocks[i].rect, b.blocks[i].rect);
        expect(a.blocks[i].color.toARGB32(), b.blocks[i].color.toARGB32());
        expect(a.blocks[i].hatch.angle, b.blocks[i].hatch.angle);
        expect(a.blocks[i].hatch.spacing, b.blocks[i].hatch.spacing);
        expect(a.blocks[i].staggerMs, b.blocks[i].staggerMs);
      }
      final hatch = buildTemperaHatchLines(
        a.blocks.first.rect,
        a.blocks.first.hatch,
      );
      expect(hatch.length, greaterThan(0));
      expect(hatch.length, lessThanOrEqualTo(320 * 2));
    });

    test('hash01 is deterministic and normalized', () {
      expect(temperaHash01(123, 4, 5), temperaHash01(123, 4, 5));
      for (var i = 0; i < 20; i++) {
        final value = temperaHash01(99, i, 7);
        expect(value, greaterThanOrEqualTo(0));
        expect(value, lessThanOrEqualTo(1));
      }
    });
  });

  group('stagger driven by lyricEndTime, NOT endTime', () {
    test('stagger window ignores shot.endTime changes', () {
      final shot = compileTemperaShots(_lyrics(), seed: 1).first;
      final padded = TemperaShot(
        id: shot.id,
        kind: shot.kind,
        lineIndex: shot.lineIndex,
        startTime: shot.startTime,
        endTime: shot.endTime + 5000,
        lyricEndTime: shot.lyricEndTime,
        flowAngle: shot.flowAngle,
        seed: shot.seed,
      );
      expect(temperaStaggerWindowMs(padded), temperaStaggerWindowMs(shot));
      for (var i = 0; i < 4; i++) {
        expect(
          temperaStaggerStartMs(padded, i, 4),
          temperaStaggerStartMs(shot, i, 4),
        );
      }
    });

    test('stagger window uses the lyric window (0.34s + 0.5 stretch)', () {
      // lyricEnd 2000, start 0 -> 340 + (2000-340)*0.5 = 1170ms.
      final shot = compileTemperaShots(_lyrics(), seed: 1).first;
      expect(temperaStaggerWindowMs(shot), closeTo(1170, 0.001));
      expect(temperaStaggerStartMs(shot, 0, 4), shot.startTime);
      expect(
        temperaStaggerStartMs(shot, 3, 4),
        closeTo(shot.startTime + 1170, 0.001),
      );
    });
  });

  group('three word states', () {
    test('waiting / active / passed boundaries', () {
      expect(temperaWordState(99, 100, 200), TemperaWordState.waiting);
      expect(temperaWordState(100, 100, 200), TemperaWordState.active);
      expect(temperaWordState(150, 100, 200), TemperaWordState.active);
      expect(temperaWordState(200, 100, 200), TemperaWordState.active);
      expect(temperaWordState(201, 100, 200), TemperaWordState.passed);
    });

    test('reveal alpha ramps for active, 0 for waiting, 0.82 for passed', () {
      expect(temperaRevealAlpha(TemperaWordState.waiting, 1), 0);
      expect(
        temperaRevealAlpha(TemperaWordState.passed, 1),
        closeTo(0.82, 1e-9),
      );
      final a = temperaRevealAlpha(TemperaWordState.active, 0);
      final b = temperaRevealAlpha(TemperaWordState.active, 0.5);
      final c = temperaRevealAlpha(TemperaWordState.active, 1);
      expect(b, greaterThan(a));
      expect(c, greaterThanOrEqualTo(b));
      expect(c, lessThanOrEqualTo(1));
    });
  });

  group('music motion / post-process approximation (CustomPainter)', () {
    FoliaEnvelopeSnapshot levels({
      double bass = 0.6,
      double vocals = 0.5,
      double energy = 0.5,
      double other = 0.4,
    }) {
      return FoliaEnvelopeSnapshot(
        drums: 0.5,
        bass: bass,
        vocals: vocals,
        other: other,
        energy: energy,
        kick: 0.7,
        snare: 0.6,
        hat: 0.3,
        vocalAir: 0.4,
        brightness: 0.4,
        vocalBody: 0.5,
        pad: 0.3,
      );
    }

    test('motion layers mirror the four GLSL over passes', () {
      final layers = temperaMusicMotion(levels: levels(), timeSec: 1);
      expect(layers.vignette, greaterThan(0));
      expect(layers.glow, greaterThan(0));
      expect(layers.lift, closeTo(0.016, 1e-9));
      expect(layers.stripe, closeTo(0.4 * 0.055, 1e-9));
    });

    test('off flag suppresses every layer (MIN_VISIBLE_ALPHA=0.004)', () {
      final layers = temperaMusicMotion(
        levels: levels(),
        timeSec: 1,
        off: true,
      );
      expect(layers.maxAlpha, 0);
    });

    test('ink flash uses a FIXED sigma and three layers', () {
      expect(temperaInkBlurSigma, 6.0);
      final blots = temperaInkFlash(
        timeSec: 0.02,
        levels: levels(),
        size: const Size(400, 300),
        ink: Colors.deepOrange,
        seed: 5,
      );
      expect(blots.length, lessThanOrEqualTo(3));
      for (final blot in blots) {
        expect(blot.alpha, greaterThan(0));
        expect(blot.alpha, lessThanOrEqualTo(1));
      }
    });

    test('difference approximation picks contrasting tone', () {
      final ink = temperaPickTone(
        backdrop: Colors.white,
        ink: Colors.black,
        paper: Colors.white,
      );
      final paper = temperaPickTone(
        backdrop: Colors.black,
        ink: Colors.black,
        paper: Colors.white,
      );
      expect(ink.toARGB32(), Colors.black.toARGB32());
      expect(paper.toARGB32(), Colors.white.toARGB32());
    });

    test('sampleTint is a normalized 4-stop ramp', () {
      final a = Colors.red;
      final b = Colors.green;
      final c = Colors.blue;
      final d = Colors.yellow;
      expect(temperaSampleTint(0, a, b, c, d).toARGB32(), a.toARGB32());
      expect(temperaSampleTint(1, a, b, c, d).toARGB32(), d.toARGB32());
      expect(temperaSampleTint(1 / 3, a, b, c, d).toARGB32(), b.toARGB32());
      expect(temperaSampleTint(2 / 3, a, b, c, d).toARGB32(), c.toARGB32());
    });
  });

  group('font injection', () {
    test('custom family first, then style family, then fallbacks', () {
      final families = temperaFontFamilies('serif', 'CustomFont', const [
        'ExtraA',
        'ExtraB',
      ]);
      expect(families.first, 'CustomFont');
      expect(families, contains('Noto Serif CJK SC'));
      expect(families, contains('ExtraA'));
    });

    test('applyLyricsFont scales size and applies opacity', () {
      const font = FoliaLyricsFontSettings(fontScale: 1.5, lyricsOpacity: 0.5);
      final textStyle = temperaApplyLyricsFont(
        const TextStyle(fontSize: 20, color: Colors.black),
        font,
        families: const ['A', 'B'],
      );
      expect(textStyle.fontSize, 30);
      expect(textStyle.fontFamily, 'A');
      expect(textStyle.fontFamilyFallback, ['B']);
      expect(textStyle.color!.a, closeTo(0.5, 1e-6));
    });
  });

  group('widget smoke', () {
    testWidgets('builds in the active state with an envelope source', (
      tester,
    ) async {
      final source = _FixedEnvelopeSource(
        FoliaEnvelopeSnapshot(
          drums: 0.6,
          bass: 0.6,
          vocals: 0.5,
          other: 0.4,
          energy: 0.5,
          kick: 0.7,
          snare: 0.6,
          hat: 0.3,
          vocalAir: 0.4,
          brightness: 0.4,
          vocalBody: 0.5,
          pad: 0.3,
        ),
      );
      await tester.pumpWidget(
        _wrap(TemperaStageWidget(stage: _stage(envelopeSource: source))),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TemperaStageWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not crash when audio approximation is absent', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(TemperaStageWidget(stage: _stage())));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('frozen clock holds when not playing', (tester) async {
      var position = 1200;
      await tester.pumpWidget(
        _wrap(
          TemperaStageWidget(
            stage: _stage(positionNow: () => position, playingNow: () => false),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(TemperaStageWidget), findsOneWidget);
      position = 5000;
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty lyrics renders without error', (tester) async {
      await tester.pumpWidget(
        _wrap(
          TemperaStageWidget(stage: _stage(lyrics: const KaraokeLyrics([]))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    });
  });
}

/// Builder takes a BuildContext but this factory only needs to construct the
/// widget, so a stub implementing BuildContext is sufficient.
class _FakeBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

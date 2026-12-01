import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_smart_settings.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_syllable_timing.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/pendolo_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(int start, int end, String text,
    [List<KaraokeWordTiming> words = const [], String? roman, String? translation]) {
  return KaraokeLyricLine(
    startMs: start,
    endMs: end,
    text: text,
    roman: roman,
    translation: translation,
    words: words,
  );
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 800, height: 400, child: PendoloStageWidget(stage: stage)),
    ),
  );
}

FoliaStageContext _stage({
  required KaraokeLyrics lyrics,
  required int positionMs,
  bool playing = false,
  FoliaEnvelopeSource? envelopeSource,
}) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'pendolo-test',
    positionNow: () => Duration(milliseconds: positionMs),
    playingNow: () => playing,
    envelopeSource: envelopeSource,
  );
}

class _EnvelopeStub implements FoliaEnvelopeSource {
  const _EnvelopeStub(this.snapshot);

  final FoliaEnvelopeSnapshot snapshot;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) => snapshot;
}

void main() {
  group('pendoloStageStyle', () {
    test('exposes id pendolo and label 时计', () {
      final style = pendoloStageStyle();
      expect(style.id, 'pendolo');
      expect(style.label, '时计');
      expect(style.builder, isNotNull);
    });

    testWidgets('builder creates PendoloStageWidget', (tester) async {
      final stage = _stage(lyrics: const KaraokeLyrics([]), positionMs: 0);
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      final built = pendoloStageStyle()
          .builder(tester.element(find.byType(MaterialApp)), stage);
      expect(built, isA<PendoloStageWidget>());
    });
  });

  test('resolvePendoloLayout follows blueprint defaults', () {
    final layout = resolvePendoloLayout(800, 400);
    expect(layout.centerX, 0);
    expect(layout.centerY, 200);
    expect(layout.baseRadius, 168);
    expect(layout.lyricRadiusOffset, 24);
    expect(layout.lyricRingRadius, 192);
    expect(layout.angleStepRad, closeTo(100 * math.pi / 180 / 8, 1e-12));
    expect(layout.sideSign, 1);

    final mirrored = resolvePendoloLayout(800, 400, mirror: true);
    expect(mirrored.centerX, 800);
    expect(mirrored.sideSign, -1);
  });

  test('wheel layout is deterministic: active index 0, scale and rotation', () {
    final lines = [
      _line(0, 1000, '一'),
      _line(1000, 2000, '二'),
      _line(2000, 3000, '三'),
    ];
    final layout = resolvePendoloLayout(800, 400);
    final heights = List<double>.filled(lines.length, 40);
    final items = calculatePendoloWheelLayout(
      lines: lines,
      targetLineIndex: 0,
      layout: layout,
      lineBlockHeights: heights,
    );
    expect(items.length, greaterThan(1));
    expect(items.first.index, 0);
    expect(items.first.isActive, true);
    expect(items.first.angleRad, 0);
    expect(items.first.scale, PendoloTuning.activeScale);
    expect(items.first.x, closeTo(layout.centerX + layout.baseRadius, 1e-10));
    expect(items.first.y, closeTo(layout.centerY, 1e-10));

    final again = calculatePendoloWheelLayout(
      lines: lines,
      targetLineIndex: 0,
      layout: layout,
      lineBlockHeights: heights,
    );
    for (var i = 0; i < items.length; i++) {
      expect(again[i].index, items[i].index);
      expect(again[i].x, closeTo(items[i].x, 1e-12));
      expect(again[i].alpha, closeTo(items[i].alpha, 1e-12));
    }

    expect(
      resolvePendoloRotatingLineOpacity(0, 110, 0.9),
      0,
    );
    expect(
      resolvePendoloRotatingLineOpacity(0, 0, 0.9),
      closeTo(0.9, 1e-12),
    );
  });

  test('fallback anchor keeps fractional gap semantics', () {
    final lines = [
      _line(0, 1000, '一'),
      _line(2000, 3000, '二'),
    ];
    expect(
      resolvePendoloFallbackAnchorIndex(
        lines: lines,
        currentLineIndex: -1,
        lastValidLineIndex: 0,
        hasObservedLine: true,
        currentTimeMs: 1500,
      ),
      0.5,
    );
  });

  test('bass normalization and motion freeze', () {
    expect(pendoloNormalizeBass(0.25), closeTo(0.25, 1e-12));
    expect(pendoloNormalizeBass(128), closeTo(128 / 255, 1e-12));
    expect(pendoloNormalizeBass(-1), 0);
    expect(pendoloNormalizeBass(999), 1);

    final profile = pendoloMotionProfile('normal');
    expect(profile.balanceSpeedMultiplier, 1);
    expect(pendoloMotionProfile('unknown'), same(pendoloNormalProfile));

    final moving = PendoloMotionState();
    final frozen = PendoloMotionState();
    stepPendoloMotion(moving, 0.05, 0.6, false, profile);
    stepPendoloMotion(frozen, 0.05, 0.6, true, profile);
    expect(moving.phase, greaterThan(0));
    expect(frozen.phase, 0);
    expect(frozen.smoothedBass, greaterThan(0.15));

    final beatState = PendoloMotionState();
    final beatFrame = stepPendoloMotion(
      beatState,
      0.05,
      0.6,
      false,
      profile,
      hasBeat: true,
      downbeat: true,
      gain: 1,
    );
    expect(beatState.secondStep, -15);
    expect(beatState.balanceDirection, -1);
    expect(beatFrame.transBeatAngle, beatState.transAngle);
  });

  test('spring moves toward active line target', () {
    final spring = PendoloSpring()
      ..target = 2
      ..step(0.01);
    expect(spring.value, greaterThan(0));
    expect(spring.value, lessThan(2));
  });

  test('wave lens math is deterministic', () {
    final waveState = PendoloWaveState();
    expect(resolvePendoloWave(waveState, 100, 100, 500), isNull);
    triggerPendoloWave(waveState,
        nowMs: 100, beatPeriodMs: 500, gain: 1, punch: 0.8);
    expect(waveState.waveDurationMs, 425);
    expect(waveState.waveGain, 1);

    final wave = resolvePendoloWave(waveState, 100, 100, 500);
    expect(wave, isNotNull);
    expect(wave!.progress, 0);
    expect(wave.start, closeTo(8, 1e-12));
    expect(wave.radius, closeTo(8, 1e-12));
    expect(wave.band, closeTo(340, 1e-12));
    expect(wave.strength, closeTo(1.3, 1e-12));
    expect(wave.haloOpacity, closeTo(0.8, 1e-12));

    final mid = resolvePendoloWave(waveState, 100 + 425 * 0.5, 100, 500);
    expect(mid, isNotNull);
    expect(mid!.progress, closeTo(0.5, 1e-12));

    final bumpHere = pendoloWaveBump(mid, 100);
    expect(bumpHere, greaterThan(0));
    expect(pendoloWaveBump(mid, mid.radius - mid.band), 0);
    expect(pendoloWaveBump(mid, mid.radius), 0);

    final point = resolvePendoloPointWave(mid, 100, 0);
    expect(point.dx, closeTo(100 * 0.2 * mid.strength * bumpHere, 1e-10));
    expect(point.dy, 0);

    final line = resolvePendoloLineWave(mid, 100, 0);
    expect(line.light, greaterThanOrEqualTo(0));
    expect(line.light, lessThanOrEqualTo(1));
    expect(resolvePendoloLineWave(mid, 0, 0).dx, 0);
    expect(resolvePendoloLitOpacity(0.5, 0), 0.5);
    expect(resolvePendoloLitOpacity(0.5, 1), greaterThan(0.5));

    final layout = resolvePendoloLayout(800, 400);
    expect(resolvePendoloWaveReach(layout),
        closeTo(math.sqrt(800 * 800 + 200 * 200) * 1.05, 1e-10));
  });

  test('subtitle tracks follow mode and sizes', () {
    const line = KaraokeLyricLine(
      startMs: 0,
      endMs: 1000,
      text: '词',
      roman: 'ci',
      translation: 'word',
    );
    final hidden = resolvePendoloSubtitleTracks(
      line: line,
      mode: 'translation',
      hidden: true,
      focal: true,
      subtitleFontScale: 1,
    );
    expect(hidden, isEmpty);

    final tracks = resolvePendoloSubtitleTracks(
      line: line,
      mode: 'both',
      hidden: false,
      focal: true,
      subtitleFontScale: 1,
    );
    expect(tracks.map((t) => t.role), ['romanization', 'translation']);
    expect(tracks[0].fontPx, 16);
    expect(tracks[0].lineHeightPx, 24);
    expect(tracks[0].fontWeightFallback, 500);
    expect(tracks[1].fontPx, 14);
    expect(tracks[1].opacityFactor, closeTo(0.82, 1e-12));
    expect(tracks[1].fontWeightFallback, 400);
  });

  test('fill fraction uses word timing then falls back to line progress', () {
    final words = [
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
    ];
    final line = _line(1000, 3000, '风起', words);
    expect(pendoloFillFraction(line, 500, const []), 0);
    expect(pendoloFillFraction(line, 3500, const []), 1);
    expect(pendoloFillFraction(line, 1500, const []), closeTo(0.25, 1e-12));

    final syllables = words
        .map((w) => FoliaSyllable(text: w.text, startMs: w.startMs, endMs: w.endMs))
        .toList();
    expect(pendoloFillFraction(line, 1500, syllables), closeTo(0.25, 1e-12));
    expect(pendoloFillFraction(line, 2500, syllables), closeTo(0.75, 1e-12));
  });

  group('pendolo visual-line sweep', () {
    const text = '我悄悄关上门带着希望上去';
    final words = <KaraokeWordTiming>[
      for (var i = 0; i < text.length; i++)
        KaraokeWordTiming(
          text: text[i],
          startMs: 1000 + i * 100,
          endMs: 1000 + (i + 1) * 100,
        ),
    ];
    final line = _line(1000, 2200, text, words);
    final style = const TextStyle(fontSize: 24, height: 1.2);
    final timings = buildPendoloGraphemeTimeline(line);
    final layout = layoutPendoloVisualLines(
      text: line.text,
      timings: timings,
      style: style,
      maxWidth: 170,
      measure: (grapheme, _) => grapheme.runes.length * 24.0,
    );

    PendoloVisualLineLayout visualLayoutFor(KaraokeLyricLine target) =>
        layoutPendoloVisualLines(
          text: target.text,
          timings: buildPendoloGraphemeTimeline(target),
          style: style,
          maxWidth: 170,
          measure: (grapheme, _) => grapheme.runes.length * 24.0,
        );

    double widthAt(int visualIndex, int positionMs,
        {PendoloVisualLineLayout? source, bool isActive = true}) {
      final current = source ?? layout;
      final visual = current.lines[visualIndex];
      return pendoloVisualLineSweepWidth(
        line: visual,
        lineTimings: current.timings.sublist(
          visual.graphemeStart,
          visual.graphemeEnd,
        ),
        positionMs: positionMs,
        lineEndMs: line.endMs,
        isActive: isActive,
      );
    }

    test('wraps into two visual lines with stable grapheme ranges', () {
      expect(layout.lines.length, 2);
      expect(layout.lines.first.graphemeStart, 0);
      expect(layout.lines.last.graphemeEnd, timings.length);
      expect(
        layout.lines.first.graphemeEnd,
        lessThan(layout.lines.last.graphemeEnd),
      );
    });

    test('second row stays dark until its own graphemes start', () {
      final firstLastStart = timings[layout.lines.first.graphemeEnd - 1].startMs;
      expect(widthAt(0, firstLastStart - 1), lessThan(layout.lines.first.width));
      expect(widthAt(1, firstLastStart - 1), 0);
      expect(widthAt(1, firstLastStart), 0);

      final secondStart = timings[layout.lines.last.graphemeStart].startMs;
      final secondMiddle = timings[layout.lines.last.graphemeStart + 1].endMs;
      expect(widthAt(1, secondStart - 1), 0);
      expect(widthAt(1, secondMiddle), greaterThan(0));
      expect(
        widthAt(1, secondMiddle),
        lessThanOrEqualTo(layout.lines.last.width),
      );
    });

    test('inactive rows never paint a sweep', () {
      final inactiveLine = _line(1000, 2200, text);
      final inactiveLayout = visualLayoutFor(inactiveLine);
      expect(widthAt(1, 2000, source: inactiveLayout, isActive: false), 0);
    });
  });

  testWidgets('renders clockwork and lyric painters', (tester) async {
    final stage = _stage(
      lyrics: KaraokeLyrics([_line(900, 1800, '时计')]),
      positionMs: 1200,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));

    final paints = find.byWidgetPredicate((w) =>
        w is CustomPaint &&
        (w.painter is PendoloClockworkPainter ||
            w.foregroundPainter is PendoloLyricPainter));
    expect(paints, findsWidgets);
  });

  testWidgets('renders without envelopeSource and with approximate envelope',
      (tester) async {
    const snapshot = FoliaEnvelopeSnapshot(
      drums: 0.8,
      bass: 0.6,
      vocals: 0.2,
      other: 0.1,
      energy: 0.7,
      kick: 0.9,
      snare: 0.5,
      hat: 0.4,
      vocalAir: 0.2,
      brightness: 0.3,
      vocalBody: 0.25,
      pad: 0.1,
    );

    for (final source in <FoliaEnvelopeSource?>[
      null,
      const _EnvelopeStub(snapshot),
    ]) {
      final stage = _stage(
        lyrics: KaraokeLyrics([_line(0, 3000, '时计')]),
        positionMs: 1000,
        envelopeSource: source,
      );
      await tester.pumpWidget(_wrap(stage));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      expect(find.byType(PendoloStageWidget), findsOneWidget);
    }
  });

  testWidgets('paused clock freezes while a ticker still runs', (tester) async {
    var positionMs = 1200;
    final stage = FoliaStageContext(
      lyrics: KaraokeLyrics([_line(900, 1800, '时计')]),
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'pendolo-freeze',
      positionNow: () => Duration(milliseconds: positionMs),
      playingNow: () => false,
      lyricsFont: const FoliaLyricsFontSettings(fontStyle: 'sans'),
      subtitleSettings: const FoliaSubtitleSettings(
        subtitleContentMode: 'none',
      ),
      smartBeat: SmartBeatSettings.defaults,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));

    CustomPaint paintAt(WidgetTester t) => t.widget<CustomPaint>(
          find.byWidgetPredicate((w) => w is CustomPaint &&
              w.painter is PendoloClockworkPainter).first,
        );
    final before = paintAt(tester).painter! as PendoloClockworkPainter;
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final after = paintAt(tester).painter! as PendoloClockworkPainter;
    expect(after.frame.phase, closeTo(before.frame.phase, 1e-12));
    expect(after.frame.secondGearAngle, closeTo(before.frame.secondGearAngle, 1e-12));
    expect(after.frame.escapementAngle, closeTo(before.frame.escapementAngle, 1e-12));
  });

  test('中心暗晕固定用蓝本深色，不随浅色主题变白', () {
    expect(PendoloClockworkPainter.gradientInk, const Color(0xFF09090B));
    expect(PendoloClockworkPainter.gradientInk.computeLuminance(), lessThan(0.05));
  });
}

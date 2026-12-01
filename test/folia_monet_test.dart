import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/monet_stage.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(
  int start,
  int end,
  String text, [
  List<KaraokeWordTiming> words = const [],
]) =>
    KaraokeLyricLine(
      startMs: start,
      endMs: end,
      text: text,
      words: words,
    );

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: SizedBox(width: 800, height: 400, child: child),
      ),
    );

FoliaStageContext _stage(
  KaraokeLyrics lyrics,
  int position, {
  FoliaLyricsFontSettings font = const FoliaLyricsFontSettings(),
  FoliaEnvelopeSource? envelopeSource,
}) =>
    FoliaStageContext(
      lyrics: lyrics,
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'monet-test-song',
      positionNow: () => Duration(milliseconds: position),
      playingNow: () => false,
      lyricsFont: font,
      envelopeSource: envelopeSource,
    );

class _FixedEnvelopeSource extends FoliaEnvelopeSource {
  _FixedEnvelopeSource(this.snapshot);
  final FoliaEnvelopeSnapshot snapshot;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) => snapshot;
}

void main() {
  group('monet style identity', () {
    test('id / label follow blueprint', () {
      final style = monetStageStyle();
      expect(style.id, 'monet');
      expect(style.label, '莫奈');
      expect(style.builder, isA<Function>());
    });

    test('builder produces MonetStageWidget', () {
      final stage = _stage(const KaraokeLyrics([]), 0);
      final widget = monetStageStyle().builder(StubBuildContext(), stage);
      expect(widget, isA<MonetStageWidget>());
      expect((widget as MonetStageWidget).stage, same(stage));
    });
  });

  group('monet tuning defaults (blueprint DEFAULT_MONET_TUNING)', () {
    test('fontScale default 1.2 clamped to [0.7, 1.5]', () {
      expect(MonetTuning.defaults.fontScale, 1.2);
      expect(MonetTuning.defaults.clampedFontScale, 1.2);
      expect(const MonetTuning(fontScale: 0.1).clampedFontScale, 0.7);
      expect(const MonetTuning(fontScale: 9).clampedFontScale, 1.5);
    });

    test('boolean / string defaults match blueprint', () {
      final t = MonetTuning.defaults;
      expect(t.keywordColoringEnabled, isTrue);
      expect(t.showDescription, isTrue);
      expect(t.descriptionVisibility, 'auto');
      expect(t.showAudioVisualization, isTrue);
      expect(t.audioStyle, 'bar');
      expect(t.portraitSource, 'cover');
      expect(t.portraitStyle, 'square');
      expect(t.showPortraitDragHanger, isTrue);
      expect(t.portraitHangerVisibility, 'auto');
      expect(t.mirrorLayout, isFalse);
      expect(t.customDescription, '');
    });

    test('background tuning defaults', () {
      final b = MonetBackgroundTuning.defaults;
      expect(b.backgroundBlurPx, 6);
      expect(b.backgroundOverlayOpacity, 0.74);
      expect(b.backgroundGrayscale, 0);
      expect(b.backgroundSaturation, 1.05);
      expect(b.backgroundWash, 0.34);
    });
  });

  group('monet pure motion math', () {
    test('glow ramps up then decays (blueprint smoothstep)', () {
      expect(monetResolveGlow(0.5, 1, 2, 3), 0);
      final peak = monetResolveGlow(2.18, 1, 2, 3);
      expect(peak, greaterThan(0.9));
      expect(monetResolveGlow(3.5, 1, 2, 3), lessThan(peak));
      expect(monetResolveGlow(10, 1, 2, 3), 0);
    });

    test('fill width uses word timings when present', () {
      final offsets = <double>[0, 10, 20, 30];
      final timings = [
        const MonetWordTimingLite(startTime: 1, endTime: 2),
        const MonetWordTimingLite(startTime: 2, endTime: 3),
        const MonetWordTimingLite(startTime: 3, endTime: 4),
      ];
      expect(monetResolveFillWidth(0.5, 1, 4, offsets, timings), 0);
      expect(monetResolveFillWidth(1.5, 1, 4, offsets, timings), closeTo(5, 1e-6));
      expect(monetResolveFillWidth(5, 1, 4, offsets, timings), 30);
      expect(monetResolveFillWidth(2.5, 1, 4, offsets), closeTo(15, 1e-6));
    });

    test('tone: active vs waiting vs passed', () {
      expect(monetResolveLineTone(MonetLineStatus.active, 0, 0.8).opacity, 1);
      final w = monetResolveLineTone(MonetLineStatus.waiting, 1, 0.8);
      final p = monetResolveLineTone(MonetLineStatus.passed, -1, 0.8);
      expect(w.opacity, greaterThan(p.opacity));
      expect(w.scale, greaterThanOrEqualTo(0.68));
      expect(p.blur, greaterThan(0));
    });

    test('line status and gap', () {
      expect(monetResolveRailLineStatus(2, 2), MonetLineStatus.active);
      expect(monetResolveRailLineStatus(1, 2), MonetLineStatus.passed);
      expect(monetResolveRailLineStatus(3, 2), MonetLineStatus.waiting);
      expect(monetResolveLineGap(true, 40), closeTo(19.6, 1e-6));
      expect(monetResolveLineGap(false, 40), 15.2);
    });

    test('large-screen scale and clamp font', () {
      expect(monetResolveLargeScreenScale(1000), 1);
      expect(monetResolveLargeScreenScale(1536), 1);
      expect(monetResolveLargeScreenScale(2200), closeTo(1.16, 1e-6));
      expect(monetResolveClampFontPx(1.34, 2.75, 2.28, 1280),
          closeTo(1280 * 2.75 / 100, 1e-6));
    });
  });

  group('monet audio approximation', () {
    test('spectrum anchors are 11 and clamped', () {
      final a = monetBuildSpectrumAnchors(
          const AudioBands(bass: 0.5, lowMid: 0.3, mid: 0.7, vocal: 0.9, treble: 0.2));
      expect(a.length, 11);
      for (final v in a) {
        expect(v, greaterThanOrEqualTo(0));
        expect(v, lessThanOrEqualTo(1));
      }
    });

    test('bands to Uint8 and byte alignment', () {
      final bytes = monetBandsToUint8(
          const AudioBands(bass: 1, lowMid: 0, mid: 0.5, vocal: 0.25, treble: 0.75));
      expect(bytes, [255, 0, 128, 64, 191]);
    });

    test('smoothTowards raises and falls monotonically', () {
      final up = monetSmoothTowards(0, 1, 0.1, rising: true);
      expect(up, greaterThan(0));
      expect(monetSmoothTowards(1, 0, 0.1), lessThan(1));
    });

    test('beatFx reacts to envelopes when enabled', () {
      final quiet = monetResolveBeatFx(
        env: FoliaEnvelopeSnapshot.zero,
        strength: 1,
      );
      expect(quiet.layerScale, 1);
      expect(quiet.glowBrightness, 1);
      final loudEnv = const FoliaEnvelopeSnapshot(
        drums: 0, bass: 0, vocals: 0, other: 0, energy: 0,
        kick: 0, snare: 0, hat: 0, vocalAir: 1, brightness: 1,
        vocalBody: 0, pad: 1,
      );
      final loud = monetResolveBeatFx(
        env: loudEnv,
        strength: 1,
        sinceBeatSec: 0,
      );
      expect(loud.layerScale, greaterThan(1));
      expect(loud.glowBrightness, greaterThan(1));

      final disabled = monetResolveBeatFx(env: loudEnv, strength: 0);
      expect(disabled.layerScale, 1);
      expect(disabled.glowBrightness, 1);
    });
  });

  group('rail geometry determinism', () {
    final lyric = KaraokeLyrics([
      _line(0, 1000, 'line0'),
      _line(1000, 2000, 'line1'),
      _line(2000, 3000, 'line2'),
      _line(3000, 4000, 'line3'),
      _line(4000, 5000, 'line4'),
    ]);

    test('scrollable entries cover anchor ±4', () {
      final entries = monetBuildScrollableRailEntries(
          lines: lyric.lines, anchor: 2, active: 2);
      expect(entries.length, 5);
      expect(entries.map((e) => e.offset), [-2, -1, 0, 1, 2]);
      expect(entries[2].status, MonetLineStatus.active);
      expect(entries[0].status, MonetLineStatus.passed);
      expect(entries[4].status, MonetLineStatus.waiting);
    });

    test('positioned entries are deterministic', () {
      double measure(MonetRailEntry e, double fontPx) =>
          (e.line.text.length + 1) * fontPx * 1.18;
      final entries = monetBuildScrollableRailEntries(
          lines: lyric.lines, anchor: 2, active: 2);
      final a = monetBuildPositionedEntries(
        entries: entries,
        railWidth: 400,
        railHeight: 340,
        lyricFontPx: 40,
        inactiveFontPx: 28,
        measureVisualHeight: measure,
      );
      final b = monetBuildPositionedEntries(
        entries: entries,
        railWidth: 400,
        railHeight: 340,
        lyricFontPx: 40,
        inactiveFontPx: 28,
        measureVisualHeight: measure,
      );
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].y, closeTo(b[i].y, 1e-9));
        expect(a[i].scaledHeight, closeTo(b[i].scaledHeight, 1e-9));
        expect(a[i].tone.opacity, closeTo(b[i].tone.opacity, 1e-9));
      }
      expect(a[2].y, closeTo(340 * 0.46 - a[2].scaledHeight / 2, 1e-9));
      for (var i = 1; i < a.length; i++) {
        expect(a[i].y, greaterThan(a[i - 1].y));
      }
    });
  });

  group('widget build', () {
    final lyric = KaraokeLyrics([
      _line(0, 1000, '第一行'),
      _line(1000, 2000, '第二行', [
        const KaraokeWordTiming(text: '第', startMs: 1000, endMs: 1300),
        const KaraokeWordTiming(text: '二', startMs: 1300, endMs: 1600),
      ]),
      _line(2000, 3000, '第三行'),
    ]);

    testWidgets('renders active state without error', (tester) async {
      await tester.pumpWidget(_wrap(MonetStageWidget(stage: _stage(lyric, 1500))));
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(MonetStageWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders passed state without error', (tester) async {
      await tester.pumpWidget(_wrap(MonetStageWidget(stage: _stage(lyric, 500))));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders waiting state without error', (tester) async {
      await tester.pumpWidget(_wrap(MonetStageWidget(stage: _stage(lyric, 2500))));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('custom font settings do not crash', (tester) async {
      const font = FoliaLyricsFontSettings(
        fontScale: 1.3,
        fontWeight: 700,
        customFontFamily: 'Noto Serif CJK SC',
        lyricsOpacity: 0.8,
      );
      await tester.pumpWidget(_wrap(MonetStageWidget(
          stage: _stage(lyric, 1500, font: font))));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('null envelope source and empty lyrics do not crash',
        (tester) async {
      await tester.pumpWidget(_wrap(MonetStageWidget(
          stage: _stage(const KaraokeLyrics([]), 0))));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('envelope source present does not crash', (tester) async {
      const env = FoliaEnvelopeSnapshot(
        drums: 0.5, bass: 0.5, vocals: 0.5, other: 0.5, energy: 0.5,
        kick: 0.5, snare: 0.5, hat: 0.5, vocalAir: 0.5, brightness: 0.5,
        vocalBody: 0.5, pad: 0.5,
      );
      await tester.pumpWidget(_wrap(MonetStageWidget(
          stage: _stage(lyric, 1500,
              envelopeSource: _FixedEnvelopeSource(env)))));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    test('lyric rail is not scaled or glow-washed by beat fx', () {
      final source = File('lib/features/folia/monet_stage.dart').readAsStringSync();
      expect(source, isNot(contains('canvas.scale(beatFx.layerScale')));
      expect(source, isNot(contains('BlendMode.screen')));
    });
  });
}

/// Minimal [BuildContext] only used to call the style builder in a pure unit
/// test; Flutter never touches it because the widget is not mounted there.
class StubBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  bool get mounted => false;
}

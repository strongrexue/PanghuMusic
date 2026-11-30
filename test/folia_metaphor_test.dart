import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/metaphor_stage.dart';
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

List<KaraokeLyricLine> _testLyrics() => [
      _line(1200, 5200, '隐喻在纸上生长', [
        const KaraokeWordTiming(text: '隐喻', startMs: 1200, endMs: 2200),
        const KaraokeWordTiming(text: '在', startMs: 2200, endMs: 2800),
        const KaraokeWordTiming(text: '纸上', startMs: 2800, endMs: 4000),
        const KaraokeWordTiming(text: '生长', startMs: 4000, endMs: 5200),
      ]),
      _line(7000, 9800, '词语化为墨迹', [
        const KaraokeWordTiming(text: '词语', startMs: 7000, endMs: 8100),
        const KaraokeWordTiming(text: '化为', startMs: 8100, endMs: 9100),
        const KaraokeWordTiming(text: '墨迹', startMs: 9100, endMs: 9800),
      ]),
    ];

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 800, height: 400, child: MetaphorStageWidget(stage: stage)),
    ),
  );
}

void main() {
  test('metaphorStageStyle exposes id metaphor and label 隐喻', () {
    final style = metaphorStageStyle();
    expect(style.id, 'metaphor');
    expect(style.label, '隐喻');
    expect(style.builder, isNotNull);
  });

  testWidgets('stage builder returns MetaphorStageWidget', (tester) async {
    final stage = FoliaStageContext(
      lyrics: KaraokeLyrics(_testLyrics()),
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'metaphor-builder',
      positionNow: () => Duration.zero,
      playingNow: () => false,
    );
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final widget = metaphorStageStyle().builder(context, stage);
    expect(widget, isA<MetaphorStageWidget>());
    expect((widget as MetaphorStageWidget).stage, same(stage));
  });

  test('hash and rng are deterministic FNV-1a and mulberry32', () {
    expect(metaphorHashSeed('metaphor'), 821719021);
    final first = MetaphorRng(metaphorMixSeed(metaphorHashSeed('metaphor'), 17));
    final second = MetaphorRng(metaphorMixSeed(metaphorHashSeed('metaphor'), 17));
    final values = List<double>.generate(16, (_) => first.next());
    for (final value in values) {
      expect(second.next(), value);
    }
  });

  test('palette keeps paper and ink distinguishable', () {
    final palette = resolveMetaphorPalette(FoliaTheme.fallback);
    expect(palette.paper, FoliaTheme.fallback.background);
    expect((metaphorLuma(palette.ink) - metaphorLuma(palette.paper)).abs(), greaterThanOrEqualTo(0.18));
    final flipped = resolveMetaphorPalette(FoliaTheme.fallback, flip: true);
    expect(flipped.paper, palette.ink);
    expect(flipped.ink, palette.paper);
  });

  test('program, cue and shot selection are deterministic', () {
    final lines = _testLyrics();
    final first = compileMetaphorProgram(lines, seed: 12345);
    final second = compileMetaphorProgram(lines, seed: 12345);
    expect(first.cues.length, second.cues.length);
    expect(first.cues.map((cue) => cue.lineIndex), second.cues.map((cue) => cue.lineIndex));
    expect(
      first.cues.map((cue) => cue.shots.map((shot) => '${shot.kind.name}:${shot.seed}').toList()),
      second.cues.map((cue) => cue.shots.map((shot) => '${shot.kind.name}:${shot.seed}').toList()),
    );
    final cue = findMetaphorCue(first, 2.0)!;
    expect(cue.lineIndex, 0);
    expect(resolveMetaphorCueTime(cue, cue.start + 0.25), closeTo(0.25, 1e-9));
    final shot = findMetaphorShot(cue, cue.start + 0.01);
    expect(cue.shots, contains(shot));
  });

  test('develop params follow blueprint still and flood state', () {
    final shot = MetaphorShot(
      start: 0,
      end: 2,
      kind: MetaphorShotKind.wide,
      roll: 0,
      offsetX: 0,
      offsetY: 0,
      invert: false,
      screenAngle: 0.52,
      seed: 0.37,
    );
    final params = metaphorDevelopParams(time: 3, audio: 1, shot: shot);
    expect(params.flow, closeTo(1.6, 1e-9));
    expect(params.dot, metaphorDotSize);
    expect(params.angle, 0.52);
    expect(params.seed, 0.37);
    final still = metaphorDevelopParams(time: 3, audio: 1, shot: shot, still: true);
    expect(still.flow, 0.5);
    expect(still.angle, closeTo(0.5235987755982988, 1e-9));
    expect(params.withFlood(1.15).flood, 1.15);

    final lines = _testLyrics();
    final program = compileMetaphorProgram(lines, seed: 77);
    final lyricCue = program.cues.firstWhere((cue) => cue.lineIndex == 0);
    expect(metaphorReveal(lyricCue, lyricCue.start), 0);
    expect(metaphorReveal(lyricCue, lyricCue.start + 0.5), 1);
    expect(metaphorMelt(lyricCue, lyricCue.start), 0);
  });

  test('layout and field plan are deterministic', () {
    final tokens = metaphorTokensForLine(_testLyrics().first);
    double measure(String char) => char.trim().isEmpty ? 0.3 : 1.0;
    final first = buildMetaphorLayout(
      tokens: tokens,
      composition: MetaphorComposition.scatter,
      measure: measure,
      rng: MetaphorRng(31),
    );
    final second = buildMetaphorLayout(
      tokens: tokens,
      composition: MetaphorComposition.scatter,
      measure: measure,
      rng: MetaphorRng(31),
    );
    expect(first.glyphs.length, second.glyphs.length);
    expect(first.words.length, second.words.length);
    for (var i = 0; i < first.glyphs.length; i++) {
      expect(first.glyphs[i].char, second.glyphs[i].char);
      expect(first.glyphs[i].x, second.glyphs[i].x);
      expect(first.glyphs[i].y, second.glyphs[i].y);
      expect(first.glyphs[i].seed, second.glyphs[i].seed);
    }
    expect(first.bounds.x0, second.bounds.x0);
    final plan = planMetaphorField(
      cueIndex: 0,
      layout: first,
      interlude: false,
      amount: 1,
      aspect: 2,
      rng: MetaphorRng(91),
    );
    final again = planMetaphorField(
      cueIndex: 0,
      layout: first,
      interlude: false,
      amount: 1,
      aspect: 2,
      rng: MetaphorRng(91),
    );
    expect(plan.shapes.length, again.shapes.length);
    expect(plan.collisions.length, again.collisions.length);
    for (var i = 0; i < plan.shapes.length; i++) {
      expect(plan.shapes[i].x, again.shapes[i].x);
      expect(plan.shapes[i].ink, again.shapes[i].ink);
    }
  });

  testWidgets('renders without envelope under a frozen clock', (tester) async {
    var positionMs = 1500;
    final stage = FoliaStageContext(
      lyrics: KaraokeLyrics(_testLyrics()),
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'metaphor-no-envelope',
      positionNow: () => Duration(milliseconds: positionMs),
      playingNow: () => false,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(find.byType(MetaphorStageWidget), findsOneWidget);
    positionMs = 7500;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders with envelope and does not crash', (tester) async {
    final stage = FoliaStageContext(
      lyrics: KaraokeLyrics(_testLyrics()),
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'metaphor-envelope',
      positionNow: () => const Duration(milliseconds: 2000),
      playingNow: () => false,
      envelopeSource: FoliaApproxEnvelopeSource.fixed(const AudioBands(
        bass: 0.6,
        lowMid: 0.4,
        mid: 0.3,
        vocal: 0.7,
        treble: 0.2,
      )),
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.byType(MetaphorStageWidget), findsOneWidget);
  });
}

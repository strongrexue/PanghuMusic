import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/fume_stage.dart';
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

List<KaraokeWordTiming> _words(String text, int start, int step) {
  final out = <KaraokeWordTiming>[];
  for (var i = 0; i < text.runes.length; i++) {
    final s = start + i * step;
    out.add(KaraokeWordTiming(
      text: String.fromCharCode(text.runes.elementAt(i)),
      startMs: s,
      endMs: s + step,
    ));
  }
  return out;
}

KaraokeLyrics _multiLineLyrics() {
  return KaraokeLyrics([
    _line(1000, 3000, '第一句浮名随风起', _words('第一句浮名随风起', 1000, 220)),
    _line(3000, 5000, '第二句云淡风也轻', _words('第二句云淡风也轻', 3000, 220)),
    _line(5000, 7000, '第三句甲乙与丙丁', _words('第三句甲乙与丙丁', 5000, 220)),
    _line(7000, 9000, '第四句谁解其中意', _words('第四句谁解其中意', 7000, 220)),
    _line(9000, 11000, '第五句留白在人间', _words('第五句留白在人间', 9000, 220)),
    _line(11000, 13000, '第六句字字皆成文', _words('第六句字字皆成文', 11000, 220)),
  ]);
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 800, height: 400, child: FumeStageWidget(stage: stage)),
    ),
  );
}

FumePainter _fumePainter(WidgetTester tester) {
  return tester
      .widget<CustomPaint>(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is FumePainter),
      )
      .painter! as FumePainter;
}

FoliaStageContext _stage(KaraokeLyrics lyrics, int Function() position) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'fume-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
  );
}

void main() {
  test('fumeStageStyle exposes id fume and label 浮名', () {
    final style = fumeStageStyle();
    expect(style.id, 'fume');
    expect(style.label, '浮名');
    expect(style.builder, isNotNull);
  });

  test('buildFumeArticle lays a whole song out as a multi-block article', () {
    final lyrics = _multiLineLyrics();
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    expect(article.blocks.length, lyrics.lines.length);
    expect(article.paperWidth, greaterThanOrEqualTo(920.0));
    expect(article.paperWidth, lessThanOrEqualTo(2400.0));
    expect(article.columnCount, greaterThanOrEqualTo(1));
    expect(article.paperHeight, greaterThanOrEqualTo(400 * 2.45));
    // Every block keeps its line text and has a centre inside the paper.
    for (final block in article.blocks) {
      expect(block.text, isNotEmpty);
      expect(block.center.dx, greaterThanOrEqualTo(0.0));
      expect(block.center.dx, lessThanOrEqualTo(article.paperWidth + 1));
      expect(block.center.dy, greaterThanOrEqualTo(0.0));
      expect(block.center.dy, lessThanOrEqualTo(article.paperHeight + 1));
      expect(block.wrappedLines.join(), block.text);
      expect(block.fontPx, greaterThan(0));
    }
    // At least one hero block (large type) among six lines.
    expect(article.blocks.any((b) => b.isHero), isTrue);
  });

  test('resolveFumeLineVisual maps waiting/active/passed to blueprint opacities',
      () {
    final lyrics = _multiLineLyrics();
    final line = lyrics.lines[0];
    final tuning = FumeTuning.defaults; // textHoldRatio = 1 → never fade

    final waiting = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: -1,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    expect(waiting.phase, FumeLinePhase.waiting);
    expect(waiting.opacity, closeTo(0.06, 1e-6));

    final active = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: 1000,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    expect(active.phase, FumeLinePhase.active);
    expect(active.opacity, closeTo(0.985, 1e-6));
    expect(active.glow, closeTo(1.0, 1e-6));
    expect(active.printedWords, greaterThan(0));
    expect(active.printedWords, lessThanOrEqualTo(8));

    final passed = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: 4000,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    expect(passed.phase, FumeLinePhase.passed);
    // textHoldRatio = 1 keeps the active-level opacity (never dims).
    expect(passed.opacity, closeTo(0.985, 1e-6));
  });

  test('textHoldRatio < 1 fades passed lines toward dimmed', () {
    final lyrics = _multiLineLyrics();
    final line = lyrics.lines[0];
    final tuning = FumeTuning(textHoldRatio: 0.1);
    final passed = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: 60000,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    expect(passed.phase, FumeLinePhase.passed);
    expect(passed.opacity, lessThan(0.74));
    expect(passed.opacity, closeTo(0.11, 1e-9));
  });

  test('camera focus and scale follow the active line', () {
    final lyrics = _multiLineLyrics();
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    final focus0 = fumeFocusPoint(article, 0, 500, lyrics);
    final focus3 = fumeFocusPoint(article, 3, 7000, lyrics);
    expect(focus0, isNot(focus3));
    final scale = fumeCameraScale(
      article,
      0,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    expect(scale, greaterThanOrEqualTo(0.88));
    expect(scale, lessThanOrEqualTo(2.2));
  });

  testWidgets('article renders and visuals change as position advances',
      (tester) async {
    final lyrics = _multiLineLyrics();
    var positionMs = 500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 100));

    final painter0 = _fumePainter(tester);
    expect(painter0.article.blocks.length, lyrics.lines.length);
    final first0 = painter0.visuals[0]!;
    expect(first0.phase, FumeLinePhase.waiting);

    // Advance into the first line → it becomes active and prints words.
    positionMs = 1000;
    await tester.pump(const Duration(milliseconds: 100));
    final painter1 = _fumePainter(tester);
    final first1 = painter1.visuals[0]!;
    expect(first1.phase, FumeLinePhase.active);
    expect(first1.printedWords, greaterThan(first0.printedWords));
    expect(first1.opacity, greaterThan(first0.opacity));

    // Seek past the first line → it becomes passed; camera focus moves.
    positionMs = 7000;
    await tester.pump(const Duration(milliseconds: 100));
    final painter2 = _fumePainter(tester);
    expect(painter2.visuals[0]!.phase, FumeLinePhase.passed);
    expect(painter2.visuals[3]!.phase, FumeLinePhase.active);
  });

  testWidgets('article layout is cached across frames (no per-frame reflow)',
      (tester) async {
    final lyrics = _multiLineLyrics();
    var positionMs = 1500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 16));
    final p1 = _fumePainter(tester);
    final article1 = p1.article;
    // Word split is precomputed alongside the layout, not per paint.
    expect(p1.wordsByBlock.isNotEmpty, isTrue);
    expect(p1.wordsByBlock[0]!.isNotEmpty, isTrue);

    // Several ticker frames later the very same article object is reused —
    // proof that buildFumeArticle/_wrapText are not re-run every frame.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    final p2 = _fumePainter(tester);
    expect(identical(p2.article, article1), isTrue);
  });

  testWidgets('empty lyrics render nothing', (tester) async {
    await tester.pumpWidget(_wrap(_stage(const KaraokeLyrics([]), () => 1000)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(FumeStageWidget), findsOneWidget);
    final painter = _fumePainter(tester);
    expect(painter.article.blocks, isEmpty);
  });
}

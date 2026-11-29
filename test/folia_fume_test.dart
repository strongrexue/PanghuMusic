import 'dart:math' as math;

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
    // paperWidth now includes the horizontal margins on both sides.
    expect(article.paperWidth, greaterThanOrEqualTo(920.0));
    expect(article.paperWidth, lessThanOrEqualTo(3200.0));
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

  test('camera focus follows the printed glyph frontier, not the block centre',
      () {
    final lyrics = _multiLineLyrics();
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    // Blocks are stored in seeded-shuffled order; resolve by line index.
    final block = article.blocks.firstWhere((b) => b.index == 0);
    final early = FumeLineVisual(
      phase: FumeLinePhase.active,
      opacity: 0.985,
      glow: 1,
      printedWords: 1,
      printedRunes: 1,
      printedProgress: 1.0,
    );
    final late = FumeLineVisual(
      phase: FumeLinePhase.active,
      opacity: 0.985,
      glow: 1,
      printedWords: 8,
      printedRunes: 8,
      printedProgress: 8.0,
    );
    final focusEarly = fumeFocusPoint(article, 0, 1500, lyrics,
        visual: early, mode: FumeCameraTrackingMode.stepped);
    final focusLate = fumeFocusPoint(article, 0, 2500, lyrics,
        visual: late, mode: FumeCameraTrackingMode.stepped);
    // Frontier advances strictly rightwards as more glyphs are printed.
    expect(focusLate.dx, greaterThan(focusEarly.dx));
    // y stays on the block's line, x differs from the static block centre.
    expect(focusEarly.dy, closeTo(block.center.dy, 1e-6));
  });

  test('camera focus y walks wrapped lines vertically, not just horizontally',
      () {
    // A long single line forces the article into multiple wrapped render lines.
    final longText = '风' * 90;
    final lyrics = KaraokeLyrics([
      _line(1000, 30000, longText, _words(longText, 1000, 300)),
    ]);
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    final block = article.blocks[0];
    expect(block.wrappedLines.length, greaterThan(1));

    FumeLineVisual visualAt(double progress) => FumeLineVisual(
          phase: FumeLinePhase.active,
          opacity: 1,
          glow: 1,
          printedWords: 1,
          printedRunes: progress.round(),
          printedProgress: progress,
        );

    final focusTop = fumeFocusPoint(article, 0, 1500, lyrics,
        visual: visualAt(2.0), mode: FumeCameraTrackingMode.smooth);
    final focusBottom = fumeFocusPoint(article, 0, 1500, lyrics,
        visual: visualAt(longText.runes.length.toDouble()),
        mode: FumeCameraTrackingMode.smooth);

    // The frontier starts on the first wrapped line and ends on the last, so
    // the camera must travel downward — the missing "extra dimension".
    expect(focusBottom.dy, greaterThan(focusTop.dy + block.lineHeight * 0.5));
  });

  test('stepped vs smooth tracking use integer vs fractional frontier', () {
    final lyrics = _multiLineLyrics();
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    final visual = FumeLineVisual(
      phase: FumeLinePhase.active,
      opacity: 0.985,
      glow: 1,
      printedWords: 2,
      printedRunes: 2,
      printedProgress: 2.6,
    );
    final stepped = fumeFocusPoint(article, 0, 1500, lyrics,
        visual: visual, mode: FumeCameraTrackingMode.stepped);
    final smooth = fumeFocusPoint(article, 0, 1500, lyrics,
        visual: visual, mode: FumeCameraTrackingMode.smooth);
    // Fractional progress (2.6) puts the smooth focus past the stepped (2).
    expect(smooth.dx, greaterThan(stepped.dx));
  });

  test('per-glyph reveal advances one rune at a time', () {
    final lyrics = _multiLineLyrics();
    final line = lyrics.lines[0];
    final tuning = FumeTuning.defaults;
    final atStart = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: line.startMs,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    final midway = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: (line.startMs + line.endMs) ~/ 2,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    final atEnd = resolveFumeLineVisual(
      line: line,
      index: 0,
      nowMs: line.endMs,
      isHero: true,
      tuning: tuning,
      lyrics: lyrics,
    );
    // At the line start the first glyph has already begun revealing.
    expect(atStart.printedRunes, lessThanOrEqualTo(1));
    expect(midway.printedRunes, greaterThan(atStart.printedRunes));
    expect(atEnd.printedRunes, line.text.runes.length);
    expect(atEnd.printedProgress, line.text.runes.length.toDouble());
  });

  test('wrapped line widths come from real TextPainter measurement', () {
    final lyrics = _multiLineLyrics();
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: 800,
      viewportHeight: 400,
    );
    for (final block in article.blocks) {
      // Each wrapped line has a measured width matching its line count, and
      // the widths are non-negative (real advances, never 0.55em estimates).
      expect(block.lineWidths.length, block.wrappedLines.length);
      for (final w in block.lineWidths) {
        expect(w, greaterThanOrEqualTo(0.0));
      }
    }
  });

  test('dt camera spring moves toward the focus and stays bounded', () {
    final s = FumeCameraState();
    // First step initialises onto the focus point.
    stepFumeCamera(s,
        focusX: 100, focusY: 50, focusScale: 1.2,
        dt: 0.016, nowSec: 0, sourceLineIndex: 0);
    expect(s.x, closeTo(100, 1e-6));
    expect(s.initialized, isTrue);
    // Retarget to a new line: successive dt steps converge without overshoot
    // past the target and remain finite.
    for (var i = 1; i <= 60; i++) {
      stepFumeCamera(s,
          focusX: 400, focusY: 50, focusScale: 1.2,
          dt: 0.016, nowSec: i * 0.016, sourceLineIndex: 1);
      expect(s.x.isFinite, isTrue);
      expect(s.x, lessThan(450));
    }
    expect(s.x, greaterThan(100));
    expect(s.x, closeTo(400, 5));
  });

  test('cameraSpeed shortens retarget and advances the camera faster', () {
    const target = 400.0;

    FumeCameraState runAtSpeed(double speed) {
      final s = FumeCameraState();
      stepFumeCamera(s,
          focusX: 100, focusY: 50, focusScale: 1.2,
          dt: 0.016, nowSec: 0, sourceLineIndex: 0, cameraSpeed: speed);
      for (var i = 1; i <= 8; i++) {
        stepFumeCamera(s,
            focusX: target, focusY: 50, focusScale: 1.2,
            dt: 0.016, nowSec: i * 0.016, sourceLineIndex: 1,
            cameraSpeed: speed);
      }
      return s;
    }

    final slow = runAtSpeed(0.55);
    final fast = runAtSpeed(1.85);

    // Blueprint divides retarget duration by cameraSpeed (fumeCameraStep.ts:161).
    expect(fast.retargetDuration, lessThan(slow.retargetDuration));
    expect(slow.retargetDuration, closeTo(0.3, 1e-6)); // clamp(0.18/0.55)
    expect(fast.retargetDuration, closeTo(0.18 / 1.85, 1e-6));
    // Higher speed -> shorter retarget -> camera travels further in the same
    // number of frames, and neither overshoots the focus.
    expect(fast.x, greaterThan(slow.x + 5));
    expect(fast.x, lessThan(target + 1));
    expect(slow.x, greaterThan(100));
  });

  test('cameraSpeed does not compound across successive line changes', () {
    // 蓝本每次换句都从固定基准重新除 speed（fumeCameraStep.ts:161）；
    // 连续换句时 retargetDuration 必须稳定，不能被反复除到下限。
    final s = FumeCameraState();
    const speed = 1.85;
    final expected = 0.18 / speed;
    // 先初始化一次（首帧走 initialized 分支，不设 retargetDuration）。
    stepFumeCamera(s,
        focusX: 300, focusY: 50, focusScale: 1.2,
        dt: 0.016, nowSec: 0, sourceLineIndex: -1, cameraSpeed: speed);
    for (var line = 0; line < 8; line++) {
      stepFumeCamera(s,
          focusX: 300, focusY: 50, focusScale: 1.2,
          dt: 0.016, nowSec: line * 0.4,
          sourceLineIndex: line, cameraSpeed: speed);
      expect(s.retargetDuration, closeTo(expected, 1e-6));
    }
  });

  test('idle float breathes with the wall clock and freezes when paused', () {
    // No active lyric -> weight 1 -> focus drifts over time.
    final t0 = fumeIdleFloat(nowSec: 0, targetScale: 1.2);
    final t2 = fumeIdleFloat(nowSec: 2.0, targetScale: 1.2);
    expect(t0.dx, isNot(closeTo(t2.dx, 1e-3)));
    expect(t0.dy, isNot(closeTo(t2.dy, 1e-3)));

    // Paused: the song clock is frozen, so re-reading at the same clock value
    // reproduces the exact same offset — no breathing while paused.
    final paused = fumeIdleFloat(nowSec: 2.0, targetScale: 1.2);
    expect(paused.dx, closeTo(t2.dx, 1e-9));
    expect(paused.dy, closeTo(t2.dy, 1e-9));

    // An active lyric (weight 0) suppresses the drift entirely.
    final withLyric = fumeIdleFloat(nowSec: 2.0, targetScale: 1.2, weight: 0);
    expect(withLyric.dx, 0);
    expect(withLyric.dy, 0);
    expect(withLyric.scaleMul, closeTo(1.0, 1e-9));

    // Partial weight scales the drift, so the fade in/out has no snap.
    final half = fumeIdleFloat(nowSec: 2.0, targetScale: 1.2, weight: 0.5);
    expect(half.dx, closeTo(t2.dx * 0.5, 1e-9));
    expect(half.dy, closeTo(t2.dy * 0.5, 1e-9));
  });

  test('print stamp pulses: drop rises then fades out', () {
    final glyph = FumeGlyphTime(startMs: 1000, endMs: 1200, wordIndex: 0);
    const lineDuration = 2000.0;
    // trailStart = 1000 + 200*0.18 = 1036; lead = clamp(min(200*0.86,
    // 2000*0.16=320), 55, 160) = 160; dropStart = 1036 - 160 = 876.
    final before = fumeStampPulse(
        nowMs: 880, glyph: glyph, lineDurationMs: lineDuration);
    final dropping = fumeStampPulse(
        nowMs: 960, glyph: glyph, lineDurationMs: lineDuration);
    final peak = fumeStampPulse(
        nowMs: 1036, glyph: glyph, lineDurationMs: lineDuration);
    final after = fumeStampPulse(
        nowMs: 1160, glyph: glyph, lineDurationMs: lineDuration);
    // Drop phase lifts the stamp (dropProgress rises 0→1 up to trailStart).
    expect(dropping.dropProgress, greaterThan(before.dropProgress));
    expect(peak.dropProgress, closeTo(1.0, 1e-6));
    // Pulse peaks near the trail start then fades out after the release.
    expect(peak.pulse, greaterThan(before.pulse));
    expect(after.pulse, lessThan(peak.pulse));
    expect(after.pulse, closeTo(0.0, 1e-9));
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
    // Background layer still exists even with empty lyrics.
    expect(painter.background, isNotNull);
    expect(painter.background!.shapes, isNotEmpty);
  });

  // -------------------------------------------------------------------------
  // Decorative background layer
  // -------------------------------------------------------------------------

  group('fume decorative background', () {
    test('landscape scene has 8 base + 12 spark = 20 depth-sorted shapes', () {
      final scene = buildFumeBackgroundScene(
        viewport: const Size(1200, 600),
        world: const Size(2000, 1000),
        seed: 'fume-test',
      );
      expect(scene.shapes.length, 20);
      expect(
        scene.shapes.where((s) => s.kind == FumeBackgroundShapeKind.spark).length,
        12,
      );
      expect(
        scene.shapes.where((s) => s.kind != FumeBackgroundShapeKind.spark).length,
        8,
      );
      for (var i = 1; i < scene.shapes.length; i++) {
        expect(scene.shapes[i].depth,
            greaterThanOrEqualTo(scene.shapes[i - 1].depth));
      }
    });

    test('portrait scene has 7 base + 9 spark = 16 shapes with all 4 kinds', () {
      final scene = buildFumeBackgroundScene(
        viewport: const Size(600, 1200),
        world: const Size(1000, 2000),
        seed: 'fume-test',
      );
      expect(scene.shapes.length, 16);
      final kinds = scene.shapes.map((s) => s.kind).toSet();
      expect(kinds, containsAll(<FumeBackgroundShapeKind>[
        FumeBackgroundShapeKind.ring,
        FumeBackgroundShapeKind.square,
        FumeBackgroundShapeKind.cross,
        FumeBackgroundShapeKind.spark,
      ]));
    });

    test('base rotation/speed and spark rotation/speed stay within spec ranges',
        () {
      final scene = buildFumeBackgroundScene(
        viewport: const Size(1200, 600),
        world: const Size(2000, 1000),
        seed: 'fume-test',
      );
      for (final s in scene.shapes) {
        if (s.kind == FumeBackgroundShapeKind.spark) {
          expect(s.rotation, inInclusiveRange(-math.pi, math.pi));
          expect(s.rotationSpeed, inInclusiveRange(-0.18, 0.18));
        } else {
          expect(s.rotation, inInclusiveRange(-math.pi * 0.2, math.pi * 0.2));
          expect(s.rotationSpeed, inInclusiveRange(-0.045, 0.045));
        }
        expect(s.depth, inInclusiveRange(0, 1));
        expect(s.color,
            anyOf(equals(FumeBackgroundShapeColor.secondary),
                equals(FumeBackgroundShapeColor.accent)));
      }
    });

    test('resolveFumeBackgroundView mixes camera and clamps scale', () {
      final scene = FumeBackgroundScene(
        width: 2000,
        height: 1000,
        shapes: const <FumeBackgroundShape>[],
      );
      final view = resolveFumeBackgroundView(
        scene: scene,
        camera: const FumeCameraSnapshot(x: 1000, y: 500, scale: 1.5),
        viewport: const Size(800, 600),
      );
      expect(view.x, closeTo(_mix(1000, 1000, 0.9), 1e-9));
      // y = mix(500, 500, 0.74) - clamp(600*0.22/1.5, 48, 180)
      final offset = (600 * 0.22 / 1.5).clamp(48.0, 180.0);
      expect(view.y, closeTo(500 - offset, 1e-9));
      expect(view.scale, closeTo(1.5 * 0.94, 1e-9));
    });

    test('parallax offset sign flips at depth ~0.724', () {
      final scene = FumeBackgroundScene(
        width: 2000,
        height: 1000,
        shapes: const <FumeBackgroundShape>[],
      );
      // Camera ahead of centre ⇒ positive (view.x - centre).
      final view = FumeBackgroundView(x: 1200, y: 500, scale: 1);
      final low = fumeBackgroundParallaxOffset(
          view: view, scene: scene, depth: 0.0);
      final high = fumeBackgroundParallaxOffset(
          view: view, scene: scene, depth: 1.0);
      expect(low.dx, greaterThan(0));
      expect(high.dx, lessThan(0));
      // layerResponse(0.724)=0.58+0.58*0.724≈0.999 ⇒ factor≈0.
      final mid = fumeBackgroundParallaxOffset(
          view: view, scene: scene, depth: 0.724);
      expect(mid.dx.abs(), lessThan(2));
    });

    test('rotation converts milliseconds to seconds', () {
      final shape = FumeBackgroundShape(
        id: 's',
        kind: FumeBackgroundShapeKind.ring,
        x: 0,
        y: 0,
        width: 100,
        height: 100,
        rotation: 0.5,
        rotationSpeed: 0.2,
        strokeWidth: 1,
        opacity: 0.1,
        color: FumeBackgroundShapeColor.accent,
        depth: 0.5,
      );
      expect(fumeBackgroundRotationAt(shape, 2000), closeTo(0.5 + 2 * 0.2, 1e-9));
      expect(fumeBackgroundRotationAt(shape, 500), closeTo(0.5 + 0.5 * 0.2, 1e-9));
    });

    testWidgets('painter paints background without throwing', (tester) async {
      await tester.pumpWidget(_wrap(_stage(_multiLineLyrics(), () => 2000)));
      await tester.pump(const Duration(milliseconds: 16));
      final painter = _fumePainter(tester);
      expect(painter.background, isNotNull);
      expect(painter.backgroundView, isNotNull);
      // Force a repaint (which exercises _paintFumeBackground on a real canvas).
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    });
  });

  group('fume 2D flight (overview + continuous float)', () {
    test('idle float is Y-dominant and never zero while a line is printing', () {
      // Blueprint fumeCameraStep.ts:211-233 applies the float unconditionally:
      // Y travels ~±22px, X only ~±6px. Sample a full 7s cycle and compare.
      var maxAbsX = 0.0;
      var maxAbsY = 0.0;
      for (var t = 0.0; t <= 7.0; t += 0.05) {
        final f = fumeIdleFloat(nowSec: t, targetScale: 1.0);
        maxAbsX = math.max(maxAbsX, f.dx.abs());
        maxAbsY = math.max(maxAbsY, f.dy.abs());
      }
      expect(maxAbsY, greaterThan(maxAbsX * 2.5),
          reason: 'Y drift must dominate X to read as up/down motion');
      expect(maxAbsY, greaterThan(15));
      expect(maxAbsX, lessThan(10));

      // No weight gate: the float is applied every frame even while printing.
      final printing = fumeIdleFloat(nowSec: 2.0, targetScale: 1.0, weight: 1);
      expect(printing.dx, isNot(0));
      expect(printing.dy, isNot(0));
    });

    test('overview attenuation shrinks the float to 0.36x', () {
      const t = 2.0;
      final normal = fumeIdleFloat(nowSec: t, targetScale: 1.0);
      final overview = fumeIdleFloat(
          nowSec: t, targetScale: 1.0, attenuation: 0.36);
      expect(overview.dx, closeTo(normal.dx * 0.36, 1e-9));
      expect(overview.dy, closeTo(normal.dy * 0.36, 1e-9));
    });

    test('fumeOverviewStartMs fires at the last line midpoint', () {
      final lyrics = _multiLineLyrics();
      // Last line is 11000..13000 -> midpoint 12000.
      expect(fumeOverviewStartMs(lyrics), 12000);
      expect(fumeOverviewStartMs(KaraokeLyrics([])), 0x3fffffff);
    });

    test('fumeOverviewCamera frames all blocks and fits inside the viewport', () {
      final article = buildFumeArticle(
        _multiLineLyrics(),
        viewportWidth: 800,
        viewportHeight: 400,
        tuning: const FumeTuning(),
      );
      final cam = fumeOverviewCamera(
        article,
        viewportWidth: 800,
        viewportHeight: 400,
      );
      expect(cam.scale, greaterThanOrEqualTo(0.22));
      expect(cam.scale, lessThanOrEqualTo(0.72));
      expect(cam.x, greaterThan(0));
      expect(cam.y, greaterThan(0));
      expect(cam.x, lessThanOrEqualTo(article.paperWidth));
      expect(cam.y, lessThanOrEqualTo(article.paperHeight));
    });

    test('flight bridge is suppressed for short moves and arcs for long ones', () {
      final overview = FumeCameraSnapshot(x: 500, y: 500, scale: 0.4);
      // Short hop: no bridge.
      expect(
        fumeOverviewFlightBridge(
          fromX: 0,
          fromY: 0,
          fromScale: 1,
          targetX: 100,
          targetY: 0,
          targetScale: 1,
          overview: overview,
          viewportWidth: 800,
          viewportHeight: 400,
        ),
        isNull,
      );
      // Many-screen jump: bridge with an overview waypoint pulled toward the
      // overview center and a duration in [0.3, 0.68].
      final flight = fumeOverviewFlightBridge(
        fromX: 0,
        fromY: 0,
        fromScale: 1.2,
        targetX: 3000,
        targetY: 2000,
        targetScale: 1.2,
        overview: overview,
        viewportWidth: 800,
        viewportHeight: 400,
      );
      expect(flight, isNotNull);
      // Waypoint is pulled from the segment midpoint (1500) toward the
      // overview center (500) by centerBias in [0.18, 0.42] -> [1080, 1320].
      expect(flight!.waypointX, lessThan(1500));
      expect(flight.waypointX, greaterThan(500));
      expect(flight.waypointY, lessThan(2000));
      expect(flight.duration, inInclusiveRange(0.3, 0.68));
      expect(flight.waypointPhase, inInclusiveRange(0.26, 0.44));
    });

    test('quadratic Bezier passes through endpoints at t=0 and t=1', () {
      expect(fumeQuadraticBezier(10, 50, 90, 0), closeTo(10, 1e-9));
      expect(fumeQuadraticBezier(10, 50, 90, 1), closeTo(90, 1e-9));
      expect(fumeQuadraticBezier(10, 50, 90, 0.5), closeTo(50, 1e-9));
    });

    test('stepFumeCamera flies along the overview bridge arc', () {
      final s = FumeCameraState()
        ..x = 0
        ..y = 0
        ..scale = 1.2
        ..initialized = true
        ..retargetSource = 0
        ..retargetStartedAt = 0
        ..retargetDuration = 0.5;
      // Trigger a retarget to a far target with an overview target supplied.
      stepFumeCamera(
        s,
        focusX: 3000,
        focusY: 2000,
        focusScale: 0.4,
        dt: 0.016,
        nowSec: 0.01,
        sourceLineIndex: 1,
        overviewTarget: FumeCameraSnapshot(x: 500, y: 500, scale: 0.4),
        viewportWidth: 800,
        viewportHeight: 400,
        showOverview: true,
      );
      expect(s.bridgeMode, 2, reason: 'far line -> overview must take the arc');
      // At phase 0 the Bezier sits exactly on the start point; advance the
      // clock partway into the retarget so the camera moves along the arc.
      stepFumeCamera(
        s,
        focusX: 3000,
        focusY: 2000,
        focusScale: 0.4,
        dt: 0.016,
        nowSec: 0.26,
        sourceLineIndex: 1,
        overviewTarget: FumeCameraSnapshot(x: 500, y: 500, scale: 0.4),
        viewportWidth: 800,
        viewportHeight: 400,
        showOverview: true,
      );
      expect(s.x, greaterThan(0));
      expect(s.y, greaterThan(0));
    });
  });

  group('fume article 打散布局（蓝本对齐）', () {
    // A full-length lyric gives the binary search enough content to choose
    // multiple columns; a 6-line snippet legitimately collapses to 1 column.
    KaraokeLyrics longLyrics() => KaraokeLyrics([
          for (var i = 0; i < 24; i++)
            _line(
              i * 2000,
              (i + 1) * 2000,
              '第${i + 1}句${'浮名随风' * 6}',
              _words('第${i + 1}句${'浮名随风' * 6}', i * 2000, 60),
            ),
        ]);

    FumeArticle layout() => buildFumeArticle(
          longLyrics(),
          viewportWidth: 800,
          viewportHeight: 400,
        );

    test('块 center.dx 的不同取值数 ≥ 4（打破左中右三列）', () {
      final article = layout();
      final distinctX = article.blocks
          .map((b) => b.center.dx.toStringAsFixed(2))
          .toSet()
          .length;
      expect(distinctX, greaterThanOrEqualTo(4),
          reason: '块应散布到整张纸的多个 x 位置，而非三列固定值');
    });

    test('存在 hero 块宽度大于 body 块宽度（hero 跨列）', () {
      final article = layout();
      final heroWidths = article.blocks.where((b) => b.isHero).map((b) => b.width);
      final bodyWidths = article.blocks.where((b) => !b.isHero).map((b) => b.width);
      expect(heroWidths, isNotEmpty);
      expect(bodyWidths, isNotEmpty);
      expect(heroWidths.reduce(math.max), greaterThan(bodyWidths.reduce(math.min)));
    });

    test('块的 top 差异 > 400（纵向散布，而非单行走廊）', () {
      final article = layout();
      final tops = article.blocks.map((b) => b.top).toList();
      final spread = tops.reduce(math.max) - tops.reduce(math.min);
      expect(spread, greaterThan(400.0),
          reason: '块应纵向散布在整张纸，而非同一水平带');
    });

    test('放置顺序被 seeded 打乱：按行序相邻块 x 不再固定递增', () {
      final article = layout();
      final byIndex = [...article.blocks]..sort((a, b) => a.index.compareTo(b.index));
      // 若仍是三列瀑布流，相邻 index 的 x 会以 3 为周期机械重复；打乱后应打破。
      final adjacentX = <double>[];
      for (var i = 1; i < byIndex.length; i++) {
        adjacentX.add((byIndex[i].center.dx - byIndex[i - 1].center.dx).abs());
      }
      final distinctDelta = adjacentX.map((d) => d.toStringAsFixed(2)).toSet().length;
      expect(distinctDelta, greaterThanOrEqualTo(3),
          reason: '相邻行 x 间距应多样，说明放置顺序已打乱');
    });

    test('所有块几何合法且落在文章范围内', () {
      final article = layout();
      for (final block in article.blocks) {
        expect(block.left, greaterThanOrEqualTo(0.0));
        expect(block.top, greaterThanOrEqualTo(0.0));
        expect(block.width, greaterThan(0.0));
        expect(block.height, greaterThan(0.0));
        expect(block.center.dx, lessThanOrEqualTo(article.paperWidth + 1));
        expect(block.center.dy, lessThanOrEqualTo(article.paperHeight + 1));
        expect(block.center.dx, closeTo(block.left + block.width / 2, 1e-9));
        expect(block.center.dy, closeTo(block.top + block.height / 2, 1e-9));
        expect(block.height, closeTo(block.lineHeight * block.wrappedLines.length, 1e-9));
      }
    });

    test('overviewCamera 仍框住所有打散后的块', () {
      final article = layout();
      final cam = fumeOverviewCamera(
        article,
        viewportWidth: 800,
        viewportHeight: 400,
      );
      var minX = double.infinity, maxX = -double.infinity;
      var minY = double.infinity, maxY = -double.infinity;
      for (final b in article.blocks) {
        minX = math.min(minX, b.left);
        maxX = math.max(maxX, b.left + b.width);
        minY = math.min(minY, b.top);
        maxY = math.max(maxY, b.top + b.height);
      }
      // Camera centre is the midpoint of the block union.
      expect(cam.x, closeTo((minX + maxX) / 2, 1e-6));
      expect(cam.y, closeTo((minY + maxY) / 2, 1e-6));
      expect(cam.scale, inInclusiveRange(0.22, 0.72));
    });

    test('布局确定性：同一歌词两次构建得到相同块位置', () {
      final a = layout();
      final b = layout();
      expect(a.blocks.length, b.blocks.length);
      for (var i = 0; i < a.blocks.length; i++) {
        expect(a.blocks[i].index, b.blocks[i].index);
        expect(a.blocks[i].left, closeTo(b.blocks[i].left, 1e-9));
        expect(a.blocks[i].top, closeTo(b.blocks[i].top, 1e-9));
      }
    });
  });
}

double _mix(double a, double b, double t) => a + (b - a) * t;

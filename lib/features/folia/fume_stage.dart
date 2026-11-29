import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';
import 'sonnet_tuning.dart';

/// Fume（浮名）stage — a "文章穿行" lyric style ported from
/// src/components/visualizer/fume/ (entry.tsx, fumeArticleLayout.ts,
/// fumeCamera.ts, fumeReveal.ts, fumeTextStyle.ts, fumeMath.ts).
///
/// The whole song is laid out as one long article of columns; a spring
/// camera flies through it following the active line. Each line is
/// waiting / active / passed with the blueprint's opacities, glyphs are
/// revealed word by word, and keyword words take theme.wordColors.
///
/// Chromium's live-raster / Intl.Segmenter / @chenglou/pretext are not
/// available in Flutter; layout uses TextPainter and grapheme counts use
/// runes. This is a "神似" port: the core look is preserved, not pixels.

/// Blueprint camera tracking modes (tuning.ts).
enum FumeCameraTrackingMode { stepped, smooth }

/// Fume tuning fields (types.ts:549-559 / fume/tuning.ts). Kept as data
/// even though the drawer does not expose them yet.
@immutable
class FumeTuning {
  const FumeTuning({
    this.renderScale = 1,
    this.renderAntialias = true,
    this.hidePrintSymbols = false,
    this.disableGeometricBackground = true,
    this.backgroundObjectOpacity = 0.5,
    this.textHoldRatio = 1,
    this.cameraTrackingMode = FumeCameraTrackingMode.smooth,
    this.cameraSpeed = 1,
    this.glowIntensity = 1,
    this.heroScale = 1,
  });

  static const FumeTuning defaults = FumeTuning();

  final double renderScale;
  final bool renderAntialias;
  final bool hidePrintSymbols;
  final bool disableGeometricBackground;
  final double backgroundObjectOpacity;
  final double textHoldRatio;
  final FumeCameraTrackingMode cameraTrackingMode;
  final double cameraSpeed;
  final double glowIntensity;
  final double heroScale;

  double get safeCameraSpeed => cameraSpeed.clamp(0.55, 1.85);
  double get safeGlow => glowIntensity.clamp(0.0, 1.8);
  double get safeHeroScale => heroScale.clamp(0.82, 1.32);
  double get safeTextHoldRatio => textHoldRatio.clamp(0.0, 1.0);
}

/// A line's phase in the article (blueprint waiting/active/passed).
enum FumeLinePhase { waiting, active, passed }

@immutable
class FumeLineVisual {
  const FumeLineVisual({
    required this.phase,
    required this.opacity,
    required this.glow,
    required this.printedWords,
  });

  final FumeLinePhase phase;
  final double opacity;
  final double glow;

  /// Number of leading words already printed (per-glyph reveal).
  final int printedWords;
}

@immutable
class FumeBlock {
  const FumeBlock({
    required this.index,
    required this.text,
    required this.isHero,
    required this.fontPx,
    required this.center,
    required this.lineHeight,
    required this.wrappedLines,
    required this.startMs,
    required this.endMs,
  });

  final int index;
  final String text;
  final bool isHero;
  final double fontPx;
  final Offset center;
  final double lineHeight;
  final List<String> wrappedLines;
  final int startMs;
  final int endMs;
}

@immutable
class FumeArticle {
  const FumeArticle({
    required this.paperWidth,
    required this.paperHeight,
    required this.columnCount,
    required this.blocks,
  });

  final double paperWidth;
  final double paperHeight;
  final int columnCount;
  final List<FumeBlock> blocks;
}

@immutable
class FumeCameraSnapshot {
  const FumeCameraSnapshot({required this.x, required this.y, required this.scale});

  final double x;
  final double y;
  final double scale;
}

// ---------------------------------------------------------------------------
// Pure helpers (testable without a widget tree)
// ---------------------------------------------------------------------------

double _fumeClamp(double v, double lo, double hi) => v.clamp(lo, hi).toDouble();

/// FNV-1a hash + seeded value (fumeMath.ts hashString / seeded).
double _fumeSeeded(int seed) {
  var hash = 0x811c9dc5;
  final s = seed.toString();
  for (var i = 0; i < s.length; i++) {
    hash ^= s.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return (hash.abs() % 10000) / 10000;
}

int _graphemeCount(String text) => text.runes.length;

bool _isHeroLine(int index, int count) {
  if (count < 4) return index == 0;
  if (count <= 22 && (index + 1) % 6 == 0) return true;
  if (count >= 4 && count <= 28 && _fumeSeeded(index) > 0.965) return true;
  return (index + 1) % 6 == 0;
}

/// Wraps text into [maxWidth] by character advance (CJK = fontPx,
/// ASCII ≈ 0.55 fontPx). Mirrors fumeArticleLayout runLayoutInSlices.
List<String> _wrapText(String text, double fontPx, double maxWidth) {
  if (text.isEmpty) return const [''];
  final lines = <String>[];
  var buffer = StringBuffer();
  var width = 0.0;
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final advance = ch.trim().isEmpty ? fontPx * 0.5 : fontPx * 0.55;
    if (width + advance > maxWidth && buffer.isNotEmpty) {
      lines.add(buffer.toString());
      buffer = StringBuffer();
      width = 0;
    }
    buffer.write(ch);
    width += advance;
  }
  if (buffer.isNotEmpty) lines.add(buffer.toString());
  return lines.isEmpty ? const [''] : lines;
}

/// Builds the article layout (fumeArticleLayout.ts buildArticleLayout).
/// paperWidth = clamp(max(vw*1.95, vw+520), 920, 2400); columns chosen by
/// width; blocks land in the shortest column, heroes span two columns.
FumeArticle buildFumeArticle(
  KaraokeLyrics lyrics, {
  required double viewportWidth,
  required double viewportHeight,
  FumeTuning tuning = FumeTuning.defaults,
}) {
  final paperWidth =
      math.max(viewportWidth * 1.95, viewportWidth + 520).clamp(920.0, 2400.0);
  final maxColumns =
      paperWidth >= 1120 ? 4 : paperWidth >= 760 ? 3 : paperWidth >= 500 ? 2 : 1;
  final columns = math.max(1, math.min(maxColumns, math.max(1, lyrics.lines.length)));
  final colWidth = paperWidth / columns * 0.92;
  final lineGap = 18.0;

  final heights = List<double>.filled(columns, 0.0);
  final blocks = <FumeBlock>[];

  for (var i = 0; i < lyrics.lines.length; i++) {
    final line = lyrics.lines[i];
    final count = _graphemeCount(line.text);
    final isHero = _isHeroLine(i, lyrics.lines.length);
    final density = count + line.words.length * 1.4;
    var fontPx = isHero
        ? (paperWidth / math.max(math.sqrt(density) * 1.5, 4.5)).clamp(24.0, 54.0)
        : (paperWidth / math.max(math.sqrt(density) * 2.25, 7)).clamp(14.0, 28.0);
    if (isHero) fontPx *= tuning.safeHeroScale;

    final lines = _wrapText(line.text, fontPx, colWidth);
    final lineHeight = fontPx * 1.35;
    final blockHeight = lines.length * lineHeight + lineGap;

    // Shortest column (blueprint: body lands in the shortest column).
    var col = 0;
    for (var c = 1; c < columns; c++) {
      if (heights[c] < heights[col]) col = c;
    }
    final cx = (col + 0.5) * (paperWidth / columns);
    final cy = heights[col] + blockHeight / 2;
    heights[col] += blockHeight;

    blocks.add(FumeBlock(
      index: i,
      text: line.text,
      isHero: isHero,
      fontPx: fontPx,
      center: Offset(cx, cy),
      lineHeight: lineHeight,
      wrappedLines: lines,
      startMs: line.startMs,
      endMs: line.endMs,
    ));
  }

  final paperHeight = math.max(
    heights.isEmpty ? 0.0 : heights.reduce(math.max),
    viewportHeight * 2.45,
  );
  return FumeArticle(
    paperWidth: paperWidth,
    paperHeight: paperHeight,
    columnCount: columns,
    blocks: blocks,
  );
}

/// Passed-fade duration: ratio >= 1 → infinity (never fades), otherwise
/// clamp(totalDuration * ratio, 2.4s, 130s) (fumeTextStyle.ts:46-82).
double _passedFadeMs(KaraokeLyrics lyrics, double ratio) {
  if (ratio >= 1) return double.infinity;
  if (lyrics.lines.isEmpty) return 2400;
  final total = (lyrics.lines.last.endMs - lyrics.lines.first.startMs).toDouble();
  return _fumeClamp(total * ratio, 2400, 130000);
}

/// Resolves one line's phase, opacity, glow and printed-word count.
/// Opacities: waiting hero .06/body .035, active hero .985/body .92,
/// passed standard hero .74/body .58, dimmed hero .11/body .075.
FumeLineVisual resolveFumeLineVisual({
  required KaraokeLyricLine line,
  required int index,
  required int nowMs,
  required bool isHero,
  required FumeTuning tuning,
  required KaraokeLyrics lyrics,
}) {
  final words = sonnetWordsForLine(line, limitMs: line.endMs);
  var printed = 0;
  for (final w in words) {
    if (nowMs >= w.startMs) printed++;
  }

  FumeLinePhase phase;
  if (nowMs < line.startMs) {
    phase = FumeLinePhase.waiting;
  } else if (nowMs <= line.endMs) {
    phase = FumeLinePhase.active;
  } else {
    phase = FumeLinePhase.passed;
  }

  final fadeMs = _passedFadeMs(lyrics, tuning.safeTextHoldRatio);
  var opacity = 0.0;
  var glow = 0.0;
  switch (phase) {
    case FumeLinePhase.waiting:
      opacity = isHero ? 0.06 : 0.035;
      break;
    case FumeLinePhase.active:
      opacity = isHero ? 0.985 : 0.92;
      glow = tuning.safeGlow;
      break;
    case FumeLinePhase.passed:
      // textHoldRatio = 1 → never fades: stay at the active level.
      if (fadeMs.isInfinite) {
        opacity = isHero ? 0.985 : 0.92;
      } else {
        final age = nowMs - line.endMs;
        final t = _fumeClamp(age / fadeMs, 0, 1);
        final dim = t * t * t; // easeInCubic
        final standardOpacity = isHero ? 0.74 : 0.58;
        final dimmedOpacity = isHero ? 0.11 : 0.075;
        opacity = standardOpacity + (dimmedOpacity - standardOpacity) * dim;
      }
      break;
  }

  return FumeLineVisual(
    phase: phase,
    opacity: opacity,
    glow: glow,
    printedWords: printed,
  );
}

/// Camera focus point for the active line (fumeCamera.ts
/// resolveSmoothBlockFocusPoint / resolveFocusBlock).
Offset fumeFocusPoint(
  FumeArticle article,
  int activeIndex,
  int nowMs,
  KaraokeLyrics lyrics,
) {
  if (article.blocks.isEmpty) {
    return Offset(article.paperWidth / 2, article.paperHeight / 2);
  }
  var idx = activeIndex.clamp(0, article.blocks.length - 1);
  var block = article.blocks[idx];
  // Before the first line starts, focus the article centre.
  if (nowMs < lyrics.lines.first.startMs) {
    return Offset(article.paperWidth / 2, article.paperHeight / 2);
  }
  // If the active index has no block, use the last printed block.
  if (nowMs > block.endMs) {
    for (var i = article.blocks.length - 1; i >= 0; i--) {
      if (nowMs >= article.blocks[i].startMs) {
        idx = i;
        block = article.blocks[i];
        break;
      }
    }
  }
  return block.center;
}

/// Camera scale for a block: clamp(targetLineHeight / block.lineHeight,
/// 0.88, 2.2), targetLineHeight = clamp(min(vw,vh)*0.115, 64, 124).
double fumeCameraScale(
  FumeArticle article,
  int activeIndex, {
  required double viewportWidth,
  required double viewportHeight,
}) {
  if (article.blocks.isEmpty) return 1.18;
  final block = article.blocks[activeIndex.clamp(0, article.blocks.length - 1)];
  final target = _fumeClamp(
    math.min(viewportWidth, viewportHeight) * 0.115,
    64,
    124,
  );
  return _fumeClamp(target / math.max(block.lineHeight, 1), 0.88, 2.2);
}

// ---------------------------------------------------------------------------
// Painter
// ---------------------------------------------------------------------------

/// Exposed for widget tests: reads the article / camera / visuals that a
/// frame was painted from.
class FumePainter extends CustomPainter {
  FumePainter({
    required this.article,
    required this.nowMs,
    required this.camera,
    required this.visuals,
    required this.theme,
    required this.tuning,
    required this.font,
    required this.viewport,
  });

  final FumeArticle article;
  final int nowMs;
  final FumeCameraSnapshot camera;
  final Map<int, FumeLineVisual> visuals;
  final FoliaTheme theme;
  final FumeTuning tuning;
  final FoliaLyricsFontSettings font;
  final Size viewport;

  List<String> _families() {
    final out = <String>[];
    void add(String? f) {
      if (f == null || f.isEmpty || out.contains(f)) return;
      out.add(f);
    }

    add(font.customFontFamily);
    if (font.fontStyle == 'serif') add('Noto Serif CJK SC');
    if (font.fontStyle == 'mono') add('monospace');
    for (final f in kPlayerFontFallback) {
      add(f);
    }
    for (final f in font.fallbackFamilies) {
      add(f);
    }
    return out;
  }

  TextStyle _style(double fontPx, Color color, {double? glowBlur}) {
    final families = _families();
    final weight = font.fontWeight == null
        ? FontWeight.w500
        : FontWeight(font.fontWeight!);
    return TextStyle(
      fontSize: fontPx * font.fontScale,
      fontFamily: families.isEmpty ? null : families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: weight,
      color: color.withValues(alpha: color.a * font.lyricsOpacity),
      shadows: glowBlur == null || glowBlur <= 0
          ? null
          : [Shadow(blurRadius: glowBlur, color: color.withValues(alpha: 0.5))],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (article.blocks.isEmpty) return;
    final cx = viewport.width / 2;
    final cy = viewport.height / 2;

    canvas.save();
    // Camera: translate so the focus point sits at viewport centre, then zoom.
    canvas.translate(cx, cy);
    canvas.scale(camera.scale);
    canvas.translate(-camera.x, -camera.y);
    // Initial article centering offset (paper coordinate origin).
    canvas.translate(0, 0);

    for (final block in article.blocks) {
      final visual = visuals[block.index];
      if (visual == null) continue;
      final isActive = visual.phase == FumeLinePhase.active;
      final words = sonnetWordsForLine(
        KaraokeLyricLine(
          startMs: block.startMs,
          endMs: block.endMs,
          text: block.text,
        ),
        limitMs: block.endMs,
      );

      var wordCursor = 0;
      final topLeft = Offset(
        block.center.dx - article.paperWidth / article.columnCount * 0.46,
        block.center.dy - block.lineHeight * block.wrappedLines.length / 2,
      );

      for (var lineNo = 0; lineNo < block.wrappedLines.length; lineNo++) {
        final lineText = block.wrappedLines[lineNo];
        final y = topLeft.dy + lineNo * block.lineHeight;
        final baseColor = theme.primary;
        final tp = TextPainter(
          text: TextSpan(
            text: lineText,
            style: _style(
              block.fontPx,
              baseColor.withValues(alpha: baseColor.a * visual.opacity),
              glowBlur: isActive ? block.fontPx * 0.3 * tuning.safeGlow : null,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        tp.layout();
        tp.paint(canvas, Offset(topLeft.dx, y));

        // Keyword colouring + per-word print: overlay printed words with
        // their theme colour and a light "印章" block behind active words.
        if (visual.printedWords == 0) continue;
        var xCursor = topLeft.dx;
        for (var ci = 0; ci < lineText.runes.length; ci++) {
          final ch = String.fromCharCode(lineText.runes.elementAt(ci));
          final advance = ch.trim().isEmpty
              ? block.fontPx * 0.5
              : block.fontPx * 0.55;
          if (wordCursor < words.length &&
              wordCursor < visual.printedWords &&
              isActive &&
              ch.trim().isNotEmpty) {
            final color = resolveFoliaWordColor(
              ch,
              theme.wordColors,
              theme.accent,
              mode: FoliaCjkMatchMode.bidirectionalContains,
            );
            if (!tuning.hidePrintSymbols) {
              final rect = Rect.fromLTWH(
                xCursor,
                y + block.fontPx * 0.08,
                advance,
                block.fontPx * 0.82,
              );
              canvas.drawRect(
                rect,
                Paint()..color = color.withValues(alpha: 0.16 * visual.opacity),
              );
            }
            final glyph = TextPainter(
              text: TextSpan(text: ch, style: _style(block.fontPx, color)),
              textDirection: TextDirection.ltr,
            );
            glyph.layout();
            glyph.paint(canvas, Offset(xCursor, y));
          }
          xCursor += advance;
        }
        // Advance the word cursor by the words roughly covered by this line.
        wordCursor += (lineText.runes.length / 2).ceil();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FumePainter old) =>
      old.nowMs != nowMs ||
      old.camera.x != camera.x ||
      old.camera.y != camera.y ||
      old.camera.scale != camera.scale ||
      old.article.blocks.length != article.blocks.length ||
      old.tuning != tuning ||
      old.theme != theme;
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class FumeStageWidget extends StatefulWidget {
  const FumeStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<FumeStageWidget> createState() => _FumeStageState();
}

class _FumeStageState extends State<FumeStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  static const int _maxBackwardJumpMs = 1500;
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;

  FumeArticle? _article;
  Size _viewport = Size.zero;
  double _camX = 0;
  double _camY = 0;
  double _camScale = 1.18;
  bool _cameraReady = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      _advanceCamera();
      if (mounted) setState(() {});
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    final wall = DateTime.now().millisecondsSinceEpoch;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      final backwardJump = _anchorMs - raw;
      if (backwardJump <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (_pendingBackwardRawMs == null) {
        _pendingBackwardRawMs = raw;
      } else if (raw >= _pendingBackwardRawMs! &&
          raw - _pendingBackwardRawMs! <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (raw > _anchorMs) {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      } else if (raw < _anchorMs - _maxBackwardJumpMs) {
        _pendingBackwardRawMs = raw;
      } else {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      }
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs + (wall - _anchorWallMs);
  }

  void _advanceCamera() {
    final article = _article;
    if (article == null || article.blocks.isEmpty || _viewport == Size.zero) return;
    final nowMs = _effectiveNowMs();
    final lyrics = widget.stage.lyrics;
    final idx = lyrics.lines.isEmpty
        ? 0
        : lyrics.activeIndex(Duration(milliseconds: nowMs));
    final focus = fumeFocusPoint(article, idx, nowMs, lyrics);
    final targetScale = fumeCameraScale(
      article,
      idx,
      viewportWidth: _viewport.width,
      viewportHeight: _viewport.height,
    );

    if (!_cameraReady) {
      _camX = article.paperWidth / 2;
      _camY = article.paperHeight / 2;
      _camScale = 1.18;
      _cameraReady = true;
      return;
    }

    // Critically-damped spring, scaled by cameraSpeed (fumeCameraStep.ts).
    final speed = FumeTuning.defaults.safeCameraSpeed;
    final k = 0.06 * speed;
    final ks = 0.04 * speed;
    _camX += (focus.dx - _camX) * k;
    _camY += (focus.dy - _camY) * k;
    _camScale += (targetScale - _camScale) * ks;
    _camScale = _fumeClamp(_camScale, 0.22, 2.24);
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    final lyrics = widget.stage.lyrics;
    final theme = widget.stage.theme.resolveForBrightness(
      Theme.of(context).brightness,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 800.0,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 400.0,
        );
        _viewport = viewport;
        final tuning = FumeTuning.defaults;
        final article = buildFumeArticle(
          lyrics,
          viewportWidth: viewport.width,
          viewportHeight: viewport.height,
          tuning: tuning,
        );
        _article = article;

        final visuals = <int, FumeLineVisual>{};
        for (final block in article.blocks) {
          if (block.index >= lyrics.lines.length) continue;
          visuals[block.index] = resolveFumeLineVisual(
            line: lyrics.lines[block.index],
            index: block.index,
            nowMs: nowMs,
            isHero: block.isHero,
            tuning: tuning,
            lyrics: lyrics,
          );
        }

        return CustomPaint(
          painter: FumePainter(
            article: article,
            nowMs: nowMs,
            camera: FumeCameraSnapshot(
              x: _camX,
              y: _camY,
              scale: _camScale,
            ),
            visuals: visuals,
            theme: theme,
            tuning: tuning,
            font: widget.stage.lyricsFont,
            viewport: viewport,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

/// Registers the fume stage style with the Folia registry.
FoliaStageStyle fumeStageStyle() => FoliaStageStyle(
      id: 'fume',
      label: '浮名',
      builder: (c, s) => FumeStageWidget(stage: s),
    );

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

// FumeTuning / FumeCameraTrackingMode were moved into sonnet_tuning.dart
// to break the registry import cycle; re-export so existing importers of
// fume_stage.dart keep seeing them.
export 'sonnet_tuning.dart' show FumeTuning, FumeCameraTrackingMode;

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

/// FumeTuning + FumeCameraTrackingMode now live in sonnet_tuning.dart
/// (imported above) to avoid a circular import via folia_stage_registry.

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

  /// True while the line is active and has begun revealing glyphs.
  bool get isPrinting => phase == FumeLinePhase.active && printedWords > 0;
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

/// A fully laid-out article plus the per-block word split. Computed once
/// per (viewport, lyrics, tuning) combination and reused every frame; only
/// the cheap time-dependent resolve (opacity / glow / printed count) and the
/// camera spring run per frame.
@immutable
class FumeLayout {
  const FumeLayout({
    required this.viewport,
    required this.lyrics,
    required this.tuning,
    required this.article,
    required this.wordsByBlock,
  });

  final Size viewport;
  final KaraokeLyrics lyrics;
  final FumeTuning tuning;
  final FumeArticle article;
  final Map<int, List<SonnetWord>> wordsByBlock;

  bool matches(Size viewport, KaraokeLyrics lyrics, FumeTuning tuning) =>
      this.viewport == viewport &&
      identical(this.lyrics, lyrics) &&
      this.tuning == tuning;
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
  List<SonnetWord>? words,
}) {
  // [words] is cached by the stage alongside the article layout. Callers
  // that already have it pass it in so no frame re-splits every line.
  words ??= sonnetWordsForLine(line, limitMs: line.endMs);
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
    required this.wordsByBlock,
  });

  final FumeArticle article;
  final int nowMs;
  final FumeCameraSnapshot camera;
  final Map<int, FumeLineVisual> visuals;
  final FoliaTheme theme;
  final FumeTuning tuning;
  final FoliaLyricsFontSettings font;
  final Size viewport;

  /// Cached per-block per-word split (same object as the layout cache).
  final Map<int, List<SonnetWord>> wordsByBlock;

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

  static int _utf16Offset(String text, int runeCount) {
    var n = 0;
    var i = 0;
    for (final r in text.runes) {
      if (i >= runeCount) break;
      n += r > 0xffff ? 2 : 1;
      i++;
    }
    return n;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (article.blocks.isEmpty) return;
    final cx = viewport.width / 2;
    final cy = viewport.height / 2;

    // Paper-space rectangle currently visible through the camera. Blocks
    // outside it are skipped so a long article does not repaint in full
    // every frame — this is what keeps the camera glued to the beat.
    final halfW = viewport.width / (2 * camera.scale);
    final halfH = viewport.height / (2 * camera.scale);
    const margin = 240.0;
    final viewLeft = camera.x - halfW - margin;
    final viewRight = camera.x + halfW + margin;
    final viewTop = camera.y - halfH - margin;
    final viewBottom = camera.y + halfH + margin;

    canvas.save();
    // Camera: translate so the focus point sits at viewport centre, then zoom.
    canvas.translate(cx, cy);
    canvas.scale(camera.scale);
    canvas.translate(-camera.x, -camera.y);

    final baseColor = theme.primary;
    for (final block in article.blocks) {
      final visual = visuals[block.index];
      if (visual == null) continue;
      final isActive = visual.phase == FumeLinePhase.active;
      final words = wordsByBlock[block.index] ?? const <SonnetWord>[];

      final topLeft = Offset(
        block.center.dx - article.paperWidth / article.columnCount * 0.46,
        block.center.dy - block.lineHeight * block.wrappedLines.length / 2,
      );
      final blockWidth = article.paperWidth / article.columnCount * 0.92;
      final blockBottom = topLeft.dy + block.lineHeight * block.wrappedLines.length;
      // View culling: skip blocks wholly outside the visible paper rect.
      if (topLeft.dx > viewRight ||
          topLeft.dx + blockWidth < viewLeft ||
          topLeft.dy > viewBottom ||
          blockBottom < viewTop) {
        continue;
      }

      // Resolve a per-rune colour map for the whole (unwrapped) line. Printed
      // words take their keyword colour; everything else stays the base
      // colour. This map is indexed by global rune position in block.text.
      final runeColor =
          List<Color>.filled(block.text.runes.length, baseColor);
      var globalRune = 0;
      for (var w = 0; w < words.length && globalRune < runeColor.length; w++) {
        final word = words[w];
        final rl = word.text.runes.length;
        if (w < visual.printedWords && isActive && word.isWordLike) {
          final color = resolveFoliaWordColor(
            word.text,
            theme.wordColors,
            theme.accent,
            mode: FoliaCjkMatchMode.bidirectionalContains,
          );
          final end = math.min(globalRune + rl, runeColor.length);
          for (var i = globalRune; i < end; i++) {
            runeColor[i] = color;
          }
        }
        globalRune += rl;
      }

      var lineRuneCursor = 0;
      for (var lineNo = 0; lineNo < block.wrappedLines.length; lineNo++) {
        final lineText = block.wrappedLines[lineNo];
        final y = topLeft.dy + lineNo * block.lineHeight;
        final runes = lineText.runes.toList();
        if (runes.isEmpty) continue;
        final n = runes.length;

        // Build one TextSpan per rune with its resolved colour, then lay the
        // whole line out ONCE. Coloured glyphs therefore sit at exactly the
        // same advance as the base text — no second overlay pass, no offset.
        final children = <InlineSpan>[];
        for (var i = 0; i < n; i++) {
          final c = runeColor[(lineRuneCursor + i).clamp(0, runeColor.length - 1)];
          children.add(TextSpan(
            text: String.fromCharCode(runes[i]),
            style: _style(
              block.fontPx,
              c.withValues(alpha: c.a * visual.opacity),
              glowBlur: isActive && c != baseColor
                  ? block.fontPx * 0.3 * tuning.safeGlow
                  : null,
            ),
          ));
        }
        final tp = TextPainter(
          text: TextSpan(children: children),
          textDirection: TextDirection.ltr,
        );
        tp.layout();

        // 印章 block behind printed active words, positioned from the SAME
        // laid-out line so it aligns with the glyphs it backs.
        if (!tuning.hidePrintSymbols && visual.printedWords > 0) {
          var wordRune = 0;
          for (var w = 0; w < words.length && wordRune < runeColor.length; w++) {
            final word = words[w];
            final rl = word.text.runes.length;
            final gs = wordRune;
            final ge = math.min(wordRune + rl, runeColor.length);
            final overlapStart = math.max(gs, lineRuneCursor);
            final overlapEnd = math.min(ge, lineRuneCursor + n);
            if (w < visual.printedWords &&
                word.isWordLike &&
                overlapEnd > overlapStart) {
              final localStart = overlapStart - lineRuneCursor;
              final localEnd = overlapEnd - lineRuneCursor;
              final boxes = tp.getBoxesForSelection(
                TextSelection(
                  baseOffset: _utf16Offset(lineText, localStart),
                  extentOffset: _utf16Offset(lineText, localEnd),
                ),
              );
              final x1 = boxes.isEmpty ? 0.0 : boxes.first.left;
              final x2 = boxes.isEmpty ? block.fontPx : boxes.last.right;
              canvas.drawRect(
                Rect.fromLTWH(
                  topLeft.dx + x1,
                  y + block.fontPx * 0.08,
                  math.max(2.0, x2 - x1),
                  block.fontPx * 0.82,
                ),
                Paint()
                  ..color = runeColor[gs].withValues(alpha: 0.16 * visual.opacity),
              );
            }
            wordRune += rl;
          }
        }

        tp.paint(canvas, Offset(topLeft.dx, y));
        lineRuneCursor += n;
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
  FumeLayout? _layout;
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
  void didUpdateWidget(covariant FumeStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The article layout bakes in lyrics + tuning; drop the cache when either
    // changes so the next frame lays out with the new inputs.
    if (!identical(oldWidget.stage.lyrics, widget.stage.lyrics) ||
        oldWidget.stage.fumeTuning != widget.stage.fumeTuning) {
      _layout = null;
      _article = null;
    }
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
    final speed = widget.stage.fumeTuning.safeCameraSpeed;
    final k = 0.06 * speed;
    final ks = 0.04 * speed;
    _camX += (focus.dx - _camX) * k;
    _camY += (focus.dy - _camY) * k;
    _camScale += (targetScale - _camScale) * ks;
    _camScale = _fumeClamp(_camScale, 0.22, 2.24);
  }

  /// Lays out the whole article + word split ONCE per (viewport, lyrics,
  /// tuning) and reuses it on every ticker frame. Only the cheap, time-
  /// dependent resolve (opacity / glow / printed count) runs per frame.
  FumeLayout _layoutFor(Size viewport, KaraokeLyrics lyrics, FumeTuning tuning) {
    final cached = _layout;
    if (cached != null && cached.matches(viewport, lyrics, tuning)) {
      return cached;
    }
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: viewport.width,
      viewportHeight: viewport.height,
      tuning: tuning,
    );
    final wordsByBlock = <int, List<SonnetWord>>{};
    for (final block in article.blocks) {
      if (block.index < lyrics.lines.length) {
        wordsByBlock[block.index] = sonnetWordsForLine(
          lyrics.lines[block.index],
          limitMs: lyrics.lines[block.index].endMs,
        );
      }
    }
    final layout = FumeLayout(
      viewport: viewport,
      lyrics: lyrics,
      tuning: tuning,
      article: article,
      wordsByBlock: wordsByBlock,
    );
    _layout = layout;
    _article = article; // camera spring reads this each ticker frame
    return layout;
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
        final tuning = widget.stage.fumeTuning;
        final layout = _layoutFor(viewport, lyrics, tuning);
        final article = layout.article;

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
            words: layout.wordsByBlock[block.index],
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
            wordsByBlock: layout.wordsByBlock,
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

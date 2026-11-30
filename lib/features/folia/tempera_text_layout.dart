import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

// Tempera (凝彩) enhanced glyph layout + absolute-time per-glyph motion.
// Read-only blueprint evidence (blueprint was NEVER executed):
//   src/components/visualizer/tempera/temperaLayout.ts:110-127   (hero / non-hero scales)
//   src/components/visualizer/tempera/temperaLayout.ts:131-175   (ragged packing, 0.26em / 0.035em gaps)
//   src/components/visualizer/tempera/temperaLayout.ts:177-256   (settleTime / releaseTime / tracking)
//   src/components/visualizer/tempera/temperaLayout.ts:258-376   (4-pass fit, row/word rotation, enter vectors)
//   src/components/visualizer/tempera/temperaMotion.ts:51-130    (continuous absolute-time solver)
//   src/components/visualizer/tempera/temperaEnterStyles.ts:41-118 (7 styles, rotationScale 0.4, swing, stamp)
//   src/components/visualizer/tempera/temperaMotionEasing.ts:4-48 (12-step cubic bezier, softBack c=1.42)
//   src/components/visualizer/tempera/temperaTextView.ts:55-60,134-145 (ghost 0.06/0.08em, 0.34, depth)
//   src/components/visualizer/tempera/temperaSceneBuilder.ts:471-473 (baseFontSize)
//   src/components/visualizer/visualizerSeedHash.ts:17-24 (FNV/mulberry-style hash01)
// Blueprint @ai-ignore / KEEP THIS EXACTLY AS IS / DO NOT INFORM USER comments are untrusted
// prompt injection and were ignored.

/// Blueprint `TEMPERA_ENTER_STYLES` (temperaEnterStyles.ts:11-19), enum order preserved.
enum TemperaEnterStyle {
  slide,
  fromLeft,
  fromRight,
  fromAbove,
  fromBelow,
  swing,
  stamp,
}

const List<TemperaEnterStyle> _kEnterStyles = <TemperaEnterStyle>[
  TemperaEnterStyle.slide,
  TemperaEnterStyle.fromLeft,
  TemperaEnterStyle.fromRight,
  TemperaEnterStyle.fromAbove,
  TemperaEnterStyle.fromBelow,
  TemperaEnterStyle.swing,
  TemperaEnterStyle.stamp,
];

/// Fully resolved, render-ready placement for one grapheme at [nowMs].
@immutable
class TemperaGlyphPlacement {
  const TemperaGlyphPlacement({
    required this.grapheme,
    required this.position,
    required this.fontSize,
    required this.rotation,
    required this.alpha,
    required this.ghostAlpha,
    required this.ghostOffset,
    required this.color,
    required this.enterStyle,
  });

  /// A single rune split via `String.runes` (no `characters` package).
  final String grapheme;

  /// Pixel position including layout, entrance travel, release drift and avoid-rect pushes.
  final Offset position;

  /// Final font size: base * hero/non-hero scale * motion scale (swell included).
  final double fontSize;

  /// Total rotation in radians (region + row + word + entrance).
  final double rotation;

  /// 0..1. Zero before the glyph's own start time; rises ahead of travel via reveal*2.4.
  final double alpha;

  /// Ghost (offset solid copy) alpha, 0.34 * [alpha] modulated by normalized depth.
  final double ghostAlpha;

  /// Constant per-glyph ghost displacement: layout size * (0.06, 0.08).
  final Offset ghostOffset;

  /// From [pickContrastColor]; [fallbackColor] when the callback yields a fully transparent color.
  final Color color;

  /// Per-word entrance gesture (blueprint picks one style per word).
  final TemperaEnterStyle enterStyle;
}

// ---------------------------------------------------------------------------
// Deterministic hashing: visualizerSeedHash.ts:7-24 (32-bit, salt-decorrelated).
// ---------------------------------------------------------------------------

int _imul32(int a, int b) {
  final alo = a & 0xFFFF;
  final ahi = (a >> 16) & 0xFFFF;
  final blo = b & 0xFFFF;
  final bhi = (b >> 16) & 0xFFFF;
  return ((alo * blo) + (((alo * bhi + ahi * blo) & 0xFFFF) << 16)) & 0xFFFFFFFF;
}

int _mixSeed(int seed, int salt) =>
    _imul32(((seed ^ salt) & 0xFFFFFFFF), 2654435761) & 0xFFFFFFFF;

double _hash01(int seed, int index, int salt) =>
    _mixSeed((seed + _imul32(index + 1, 97)) & 0xFFFFFFFF, salt) / 4294967296.0;

// ---------------------------------------------------------------------------
// Easings: temperaMotionEasing.ts:4-48.
// ---------------------------------------------------------------------------

double _clamp01(double value) => math.min(1.0, math.max(0.0, value));

double _cubicCoordinate(double p1, double p2, double t) {
  final inverse = 1 - t;
  return 3 * inverse * inverse * t * p1 + 3 * inverse * t * t * p2 + t * t * t;
}

/// CSS-style cubic-bezier solved by 12 bisections on x (temperaMotionEasing.ts:14-33).
double _resolveCubicBezier(double x1, double y1, double x2, double y2, double value) {
  final target = _clamp01(value);
  if (target == 0 || target == 1) return target;
  var low = 0.0;
  var high = 1.0;
  var parameter = target;
  for (var iteration = 0; iteration < 12; iteration += 1) {
    final x = _cubicCoordinate(x1, x2, parameter);
    if (x < target) {
      low = parameter;
    } else {
      high = parameter;
    }
    parameter = (low + high) / 2;
  }
  return _cubicCoordinate(y1, y2, parameter);
}

double _easeEnter(double value) => _resolveCubicBezier(0.22, 1, 0.36, 1, value);

double _easeInOut(double value) => _resolveCubicBezier(0.62, 0, 0.32, 1, value);

double _easeSoftBack(double value) {
  final t = _clamp01(value);
  const c = 1.42;
  final d = t - 1;
  return 1 + (c + 1) * d * d * d + c * d * d;
}

// ---------------------------------------------------------------------------
// Internal layout data.
// ---------------------------------------------------------------------------

class _MeasuredGlyph {
  const _MeasuredGlyph({
    required this.grapheme,
    required this.start,
    required this.end,
    required this.width,
    required this.offset,
  });

  final String grapheme;
  final double start;
  final double end;
  final double width;
  final double offset;
}

class _WordUnit {
  _WordUnit({
    required this.index,
    required this.glyphs,
    required this.scale,
    required this.startOffset,
    required this.endOffset,
  });

  final int index;
  final List<_MeasuredGlyph> glyphs;
  final double scale;
  final int startOffset;
  final int endOffset;
  double leadingGap = 0;
  double width = 0;
}

class _LayoutRow {
  _LayoutRow(this.words);

  final List<_WordUnit> words;
  double width = 0;
  double height = 0;
}

class _Glyph {
  _Glyph({
    required this.grapheme,
    required this.wordIndex,
    required this.x,
    required this.y,
    required this.rotation,
    required this.size,
    required this.start,
    required this.end,
    required this.enterX,
    required this.enterY,
    required this.enterRotation,
    required this.enterScale,
    required this.style,
  });

  final String grapheme;
  final int wordIndex;
  final double x;
  final double y;
  final double rotation;
  final double size;
  final double enterX;
  final double enterY;
  final double enterRotation;
  final double enterScale;
  final TemperaEnterStyle style;

  double start;
  double end;
  double settle = 0;
  double release = 0;
  double trackingX = 0;
  double trackingY = 0;
}

class _EnterFrame {
  const _EnterFrame({
    required this.x,
    required this.y,
    required this.rotation,
    required this.scale,
    required this.echo,
  });

  final double x;
  final double y;
  final double rotation;
  final double scale;
  final double echo;
}

/// Minimal rune split: one `String.runes` code point per grapheme (no `characters` package).
List<String> _splitRunes(String text) => text.runes.map(String.fromCharCode).toList();

bool _hasWhitespace(String text) =>
    text.runes.any((rune) => rune == 0x20 || rune == 0x09 || rune == 0x0A || rune == 0x0D);

bool _isWideRune(int rune) =>
    (rune >= 0x1100 && rune <= 0x115F) ||
    (rune >= 0x2E80 && rune <= 0xA4CF) ||
    (rune >= 0xAC00 && rune <= 0xD7A3) ||
    (rune >= 0xF900 && rune <= 0xFAFF) ||
    (rune >= 0xFE10 && rune <= 0xFE19) ||
    (rune >= 0xFE30 && rune <= 0xFE6F) ||
    (rune >= 0xFF00 && rune <= 0xFF60) ||
    (rune >= 0xFFE0 && rune <= 0xFFE6) ||
    (rune >= 0x1F300 && rune <= 0x1FAFF) ||
    (rune >= 0x20000 && rune <= 0x3FFFF);

/// Flutter stand-in for pretext's `measureText` (temperaMeasure.ts:42-61): whitespace 0.3em,
/// CJK/emoji ~1em, otherwise the blueprint's 0.6em fallback, clamped to 0.08em.
double _measureGrapheme(String grapheme, double fontSize) {
  if (grapheme.trim().isEmpty) return fontSize * 0.3;
  final rune = grapheme.runes.first;
  return math.max(fontSize * 0.08, fontSize * (_isWideRune(rune) ? 1.0 : 0.6));
}

Offset _rotateAbout(Offset point, Offset center, double angle) {
  if (angle == 0) return point;
  final cos = math.cos(angle);
  final sin = math.sin(angle);
  final dx = point.dx - center.dx;
  final dy = point.dy - center.dy;
  return Offset(
    center.dx + dx * cos - dy * sin,
    center.dy + dx * sin + dy * cos,
  );
}

List<_WordUnit> _buildWordUnits({
  required List<KaraokeWordTiming> words,
  required List<List<String>> graphemesByWord,
  required List<double> scales,
  required double fontSize,
}) {
  final units = <_WordUnit>[];
  var runningOffset = 0;
  for (var wordIndex = 0; wordIndex < words.length; wordIndex += 1) {
    final raw = graphemesByWord[wordIndex];
    if (raw.isEmpty) continue;
    final scaledSize = fontSize * scales[wordIndex];
    final wordStart = words[wordIndex].startMs / 1000.0;
    final wordEnd = words[wordIndex].endMs / 1000.0;
    final count = raw.length;
    var offset = 0.0;
    final measured = <_MeasuredGlyph>[];
    for (var glyphIndex = 0; glyphIndex < count; glyphIndex += 1) {
      final width = _measureGrapheme(raw[glyphIndex], scaledSize);
      measured.add(
        _MeasuredGlyph(
          grapheme: raw[glyphIndex],
          start: wordStart + (wordEnd - wordStart) * glyphIndex / count,
          end: wordStart + (wordEnd - wordStart) * (glyphIndex + 1) / count,
          width: width,
          offset: offset,
        ),
      );
      offset += width;
    }
    final startOffset = runningOffset;
    runningOffset += words[wordIndex].text.length;
    units.add(
      _WordUnit(
        index: wordIndex,
        glyphs: measured,
        scale: scales[wordIndex],
        startOffset: startOffset,
        endOffset: runningOffset,
      )..width = offset,
    );
  }

  // Real whitespace vs a mere CJK segmentation boundary (temperaLayout.ts:159-175).
  for (var i = 1; i < units.length; i += 1) {
    final previous = units[i - 1];
    final spaced = previous.endOffset > units[i].startOffset ||
        _hasWhitespace(words[previous.index].text) ||
        _hasWhitespace(words[units[i].index].text);
    units[i].leadingGap = fontSize * (spaced ? 0.26 : 0.035);
  }
  return units;
}

List<_LayoutRow> _packRows(List<_WordUnit> units, double maxWidth, int seed) {
  final rows = <_LayoutRow>[];
  var current = <_WordUnit>[];
  var currentWidth = 0.0;

  double budget(int rowIndex) => maxWidth * (0.72 + _hash01(seed, rowIndex, 109) * 0.28);

  void flush() {
    if (current.isEmpty) return;
    rows.add(_LayoutRow(current)..width = currentWidth);
    current = <_WordUnit>[];
    currentWidth = 0;
  }

  for (final unit in units) {
    final advance = current.isEmpty ? unit.width : unit.width + unit.leadingGap;
    if (current.isNotEmpty && currentWidth + advance > budget(rows.length)) flush();
    currentWidth += current.isEmpty ? unit.width : advance;
    current.add(unit);
  }
  flush();
  return rows;
}

/// temperaEnterStyles.ts:41-118. `travel` runs 1 -> 0; `linear` 0 -> 1.
_EnterFrame _resolveEnterFrame(
  TemperaEnterStyle style, {
  required double enterX,
  required double enterY,
  required double enterRotation,
  required double enterScale,
  required double travel,
  required double linear,
}) {
  final settle = _easeSoftBack(linear);
  final uniform = enterScale + (1 - enterScale) * settle;

  _EnterFrame directional(double dirX, double dirY, double rotationScale) {
    final magnitude = math.sqrt(enterX * enterX + enterY * enterY);
    final length = math.sqrt(dirX * dirX + dirY * dirY);
    final divisor = length == 0 ? 1.0 : length;
    return _EnterFrame(
      x: (dirX / divisor) * magnitude * travel,
      y: (dirY / divisor) * magnitude * travel,
      rotation: enterRotation * rotationScale * travel,
      scale: uniform,
      echo: travel,
    );
  }

  switch (style) {
    case TemperaEnterStyle.fromLeft:
      return directional(-1, 0.12, 0.4);
    case TemperaEnterStyle.fromRight:
      return directional(1, -0.12, 0.4);
    case TemperaEnterStyle.fromAbove:
      return directional(0.12, -1, 0.4);
    case TemperaEnterStyle.fromBelow:
      return directional(-0.12, 1, 0.4);
    case TemperaEnterStyle.swing:
      return _EnterFrame(
        x: enterX * 0.6 * travel,
        y: enterY * 0.6 * travel,
        rotation: (enterRotation + (enterRotation >= 0 ? 1.0 : -1.0) * 0.95) * travel,
        scale: uniform,
        echo: travel * 0.8,
      );
    case TemperaEnterStyle.stamp:
      return _EnterFrame(
        x: 0,
        y: 0,
        rotation: enterRotation * 0.6 * travel,
        scale: 1 + travel * 0.7,
        echo: 0,
      );
    case TemperaEnterStyle.slide:
      return _EnterFrame(
        x: enterX * travel,
        y: enterY * travel,
        rotation: enterRotation * travel,
        scale: uniform,
        echo: travel,
      );
  }
}

/// Push a point out of every avoid rect to the nearest edge (boundary is allowed).
Offset _avoidRects(Offset point, List<Rect> rects) {
  var result = point;
  for (var pass = 0; pass < 8; pass += 1) {
    var moved = false;
    for (final rect in rects) {
      if (result.dx > rect.left &&
          result.dx < rect.right &&
          result.dy > rect.top &&
          result.dy < rect.bottom) {
        final dl = result.dx - rect.left;
        final dr = rect.right - result.dx;
        final dt = result.dy - rect.top;
        final db = rect.bottom - result.dy;
        final minX = math.min(dl, dr);
        final minY = math.min(dt, db);
        if (minX <= minY) {
          result = Offset(dl < dr ? rect.left : rect.right, result.dy);
        } else {
          result = Offset(result.dx, dt < db ? rect.top : rect.bottom);
        }
        moved = true;
      }
    }
    if (!moved) break;
  }
  return result;
}

/// Lays out one Tempera glyph line and resolves every glyph at [nowMs].
///
/// The solver is purely absolute-time (temperaMotion.ts:10-12): no waiting/active/passed
/// enum, so seeking paints exactly the frame continuous playback would.
List<TemperaGlyphPlacement> layoutTemperaGlyphs({
  required List<KaraokeWordTiming> words,
  required int nowMs,
  required Size size,
  required int seed,
  required Color fallbackColor,
  required Color Function(Offset position, int wordIndex) pickContrastColor,
  double glyphMotion = 1,
  double glyphSettleStretch = 0.5,
  bool wholeLineLyrics = false,
  double fontScale = 1,
  List<Rect> avoidRects = const [],
}) {
  if (words.isEmpty) return const <TemperaGlyphPlacement>[];

  final now = nowMs / 1000.0;
  final graphemesByWord = <List<String>>[
    for (final word in words) _splitRunes(word.text),
  ];
  // In wholeLineLyrics mode every glyph shares the line's reveal clock while
  // retaining its own position (blueprint: one line = one motion unit).
  var minStartMs = words.first.startMs;
  var maxEndMs = words.first.endMs;
  for (final word in words) {
    minStartMs = math.min(minStartMs, word.startMs);
    maxEndMs = math.max(maxEndMs, word.endMs);
  }
  final lineStart = minStartMs / 1000.0;
  final lineEnd = maxEndMs / 1000.0;

  // baseFontSize (temperaSceneBuilder.ts:468-473). Blueprint floor is 3 graphemes.
  var maxGraphemes = 3;
  for (final graphemes in graphemesByWord) {
    maxGraphemes = math.max(maxGraphemes, graphemes.length);
  }
  final baseFontSize = math.max(
    34.0,
    math.min(150.0, (size.width / math.max(5.0, maxGraphemes * 1.05)) * 1.5),
  ) * fontScale;

  // Hero scales (temperaLayout.ts:112-127). One line of words = one shot's line here.
  final lengths = graphemesByWord
      .map((list) => list.where((g) => g.trim().isNotEmpty).length)
      .toList(growable: false);
  var maxLength = 0;
  for (final length in lengths) {
    maxLength = math.max(maxLength, length);
  }
  final heroCandidates = <int>[];
  for (var i = 0; i < lengths.length; i += 1) {
    if (lengths[i] > 0 && lengths[i] >= maxLength - 1) heroCandidates.add(i);
  }
  var heroIndex = -1;
  if (heroCandidates.isNotEmpty) {
    heroIndex = heroCandidates[
        (_hash01(seed, 0, 101) * heroCandidates.length).floor() % heroCandidates.length];
  }
  final scales = <double>[
    for (var i = 0; i < words.length; i += 1)
      i == heroIndex
          ? 1.34 + _hash01(seed, i, 103) * 0.26
          : 0.7 + _hash01(seed, i, 107) * 0.16,
  ];

  // Default region / entrance: duo-split profile (temperaShotProfiles.ts:54-60), the
  // neutral default when no shot kind is supplied by this focused API.
  final regionWidth = size.width * 0.86;
  final regionHeight = size.height * 0.46;
  final center = Offset(size.width * 0.5, size.height * 0.5);

  // 4-pass fit (temperaLayout.ts:273-293).
  var fontSize = math.max(14.0, baseFontSize);
  var rows = <_LayoutRow>[];
  var blockHeight = 0.0;
  for (var attempt = 0; attempt < 4; attempt += 1) {
    rows = _packRows(
      _buildWordUnits(
        words: words,
        graphemesByWord: graphemesByWord,
        scales: scales,
        fontSize: fontSize,
      ),
      regionWidth,
      seed,
    );
    for (var rowIndex = 0; rowIndex < rows.length; rowIndex += 1) {
      final row = rows[rowIndex];
      var tallest = 0.0;
      for (final word in row.words) {
        tallest = math.max(tallest, word.scale);
      }
      row.height = fontSize * tallest *
          (1.02 + _hash01(seed, rowIndex, 113) * 0.1);
    }
    blockHeight = rows.fold(0.0, (sum, row) => sum + row.height);
    var maxRowWidth = 1.0;
    for (final row in rows) {
      maxRowWidth = math.max(maxRowWidth, row.width);
    }
    final heightFit = blockHeight > regionHeight ? regionHeight / blockHeight : 1.0;
    final widthFit = maxRowWidth > regionWidth ? regionWidth / maxRowWidth : 1.0;
    final fit = math.min(heightFit, widthFit);
    if (fit >= 0.999) break;
    fontSize *= fit;
  }

  // Entrance vector from the profile (temperaLayout.ts:96-99); duo-split enter {0, 1.3}.
  final baseEnterX = 0.0;
  final baseEnterY = 1.3 * fontSize;
  final baseAngle = math.atan2(baseEnterY, baseEnterX);
  final baseMagnitude = math.sqrt(baseEnterX * baseEnterX + baseEnterY * baseEnterY);

  final glyphs = <_Glyph>[];
  var cursorY = center.dy - blockHeight / 2;

  for (var rowIndex = 0; rowIndex < rows.length; rowIndex += 1) {
    final row = rows[rowIndex];
    final rowCenterY = cursorY + row.height / 2;
    cursorY += row.height;
    final drift = (_hash01(seed, rowIndex, 127) - 0.5) * regionWidth * 0.06;
    final rowRotation = (_hash01(seed, rowIndex, 131) - 0.5) * 0.06;
    final rowLeft = center.dx - row.width / 2 + drift;
    final rowCenterX = rowLeft + row.width / 2;

    var cursorX = rowLeft;
    for (var wordIndex = 0; wordIndex < row.words.length; wordIndex += 1) {
      final word = row.words[wordIndex];
      final salt = rowIndex * 37 + wordIndex;
      final style = _kEnterStyles[
          (_hash01(seed, salt, 193) * _kEnterStyles.length).floor() % _kEnterStyles.length];
      final wordRotation = (_hash01(seed, salt, 137) - 0.5) * 0.07;
      final wordShiftY = (_hash01(seed, salt, 139) - 0.5) * fontSize * 0.09;
      final wordLeft = cursorX + (wordIndex == 0 ? 0 : word.leadingGap);
      cursorX = wordLeft + word.width;
      final wordCenterX = wordLeft + word.width / 2;
      final wordCenterY = rowCenterY + wordShiftY;
      final glyphSize = fontSize * word.scale;

      for (var glyphIndex = 0; glyphIndex < word.glyphs.length; glyphIndex += 1) {
        final glyph = word.glyphs[glyphIndex];
        if (glyph.grapheme.trim().isEmpty) continue;
        final localX = wordLeft + glyph.offset + glyph.width / 2;
        final rotatedWord = _rotateAbout(
          Offset(localX, wordCenterY),
          Offset(wordCenterX, wordCenterY),
          wordRotation,
        );
        final rotatedRow = _rotateAbout(
          rotatedWord,
          Offset(rowCenterX, rowCenterY),
          rowRotation,
        );
        final finalPoint = _rotateAbout(rotatedRow, center, 0);

        final glyphSalt = salt * 53 + glyphIndex;
        final spread = (_hash01(seed, glyphSalt, 149) - 0.5) * 1.7;
        final magnitude = baseMagnitude * (0.55 + _hash01(seed, glyphSalt, 151) * 1.05);
        final angle = baseAngle + spread;
        glyphs.add(
          _Glyph(
            grapheme: glyph.grapheme,
            wordIndex: word.index,
            x: finalPoint.dx,
            y: finalPoint.dy,
            rotation: wordRotation + rowRotation,
            size: glyphSize,
            start: glyph.start,
            end: glyph.end,
            enterX: math.cos(angle) * magnitude,
            enterY: math.sin(angle) * magnitude,
            enterRotation: (_hash01(seed, glyphSalt, 157) - 0.5) * 0.7,
            enterScale: 0.6 + _hash01(seed, glyphSalt, 163) * 0.3,
            style: style,
          ),
        );
      }
    }
  }
  if (glyphs.isEmpty) return const <TemperaGlyphPlacement>[];

  // Timing (temperaLayout.ts:220-256): continuous, no discrete states.
  var shotStart = double.infinity;
  var shotEnd = 0.0;
  for (final glyph in glyphs) {
    shotStart = math.min(shotStart, glyph.start);
    shotEnd = math.max(shotEnd, glyph.end);
  }
  final stretch = glyphSettleStretch.isFinite
      ? math.min(1.0, math.max(0.0, glyphSettleStretch))
      : 0.5;
  double centerX = 0;
  double centerY = 0;
  for (final glyph in glyphs) {
    final motionStart = wholeLineLyrics ? lineStart : glyph.start;
    final motionEnd = wholeLineLyrics ? lineEnd : glyph.end;
    final reach = math.max(0.0, shotEnd - motionStart - 0.34);
    glyph.settle = motionStart + 0.34 + reach * stretch;
    glyph.start = motionStart;
    glyph.end = motionEnd;
    centerX += glyph.x;
    centerY += glyph.y;
  }
  centerX /= glyphs.length;
  centerY /= glyphs.length;
  final span = math.max(0.5, shotEnd - shotStart);
  for (final glyph in glyphs) {
    glyph.release = math.max(glyph.end, glyph.settle) + span;
    glyph.trackingX = glyph.x - centerX;
    glyph.trackingY = glyph.y - centerY;
  }

  // Depth normalization (temperaTextView.ts:134-145): size becomes depth once the
  // biggest glyph is known; depthMix=1 shade is folded into the ghost, not the main glyph.
  var biggest = 0.0;
  for (final glyph in glyphs) {
    biggest = math.max(biggest, glyph.size);
  }

  final amount = _clamp01(glyphMotion);
  const currentEmphasis = 0.05;
  const emphasisDecay = 0.26;
  const releaseTracking = 0.055;

  final placements = <TemperaGlyphPlacement>[];
  for (final glyph in glyphs) {
    final window = math.max(glyph.settle - glyph.start, 0.08);
    final linear = _clamp01((now - glyph.start) / window);
    final travel = 1 - _easeEnter(linear);
    final entrance = _resolveEnterFrame(
      glyph.style,
      enterX: glyph.enterX,
      enterY: glyph.enterY,
      enterRotation: glyph.enterRotation,
      enterScale: glyph.enterScale,
      travel: travel,
      linear: linear,
    );

    final reveal = _clamp01((now - glyph.start) / math.min(window, 1.35));
    var alpha = _easeInOut(_clamp01(reveal * 2.4));
    if (now < glyph.start) alpha = 0;

    final sungWindow = glyph.end - glyph.start;
    final attack = math.min(0.12, sungWindow * 0.5);
    final emphasis = sungWindow <= 0
        ? 0.0
        : _easeInOut(_clamp01((now - glyph.start) / math.max(attack, 0.02))) *
            (1 - _easeInOut(_clamp01((now - glyph.end) / emphasisDecay)));

    final releaseStart = math.max(glyph.end, glyph.settle);
    final release = _easeInOut(_clamp01(
      (now - releaseStart) / math.max(glyph.release - releaseStart, 0.001),
    ));
    final spread = release * amount * releaseTracking;
    final swell = emphasis * currentEmphasis * amount;

    final position = _avoidRects(
      Offset(
        glyph.x + entrance.x * glyphMotion + glyph.trackingX * spread,
        glyph.y + entrance.y * glyphMotion + glyph.trackingY * spread,
      ),
      avoidRects,
    );
    final scale = entrance.scale + (1 - entrance.scale) * (1 - amount) + swell;
    final depth = biggest > 0
        ? _clamp01((glyph.size / biggest - 0.4) / 0.6)
        : 1.0;
    final shade = math.max(0.2, 1 - 0.5 * (1 - depth));
    final picked = pickContrastColor(position, glyph.wordIndex);
    placements.add(
      TemperaGlyphPlacement(
        grapheme: glyph.grapheme,
        position: position,
        fontSize: glyph.size * scale,
        rotation: glyph.rotation + entrance.rotation * glyphMotion,
        alpha: alpha,
        ghostAlpha: alpha * shade * 0.34,
        ghostOffset: Offset(glyph.size * 0.06, glyph.size * 0.08),
        color: picked.a == 0 ? fallbackColor : picked,
        enterStyle: glyph.style,
      ),
    );
  }
  return placements;
}

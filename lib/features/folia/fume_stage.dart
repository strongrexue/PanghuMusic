import 'dart:math' as math;
import 'dart:ui' as ui;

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
/// fumeCamera.ts, fumeCameraStep.ts, fumeReveal.ts, fumeCanvasText.ts,
/// fumeTextStyle.ts, fumeMath.ts).
///
/// The whole song is laid out as one long article of columns; a dt-driven
/// second-order spring camera flies through it following the printed glyph
/// frontier. Each line is waiting / active / passed with the blueprint's
/// opacities, glyphs are revealed one grapheme at a time with per-glyph
/// keyword colouring and a drop+fade print stamp, and static blocks are
/// cached as laid-out painters so only the printing block is re-laid-out.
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
    required this.printedRunes,
    required this.printedProgress,
  });

  final FumeLinePhase phase;
  final double opacity;
  final double glow;

  /// Number of leading words whose reveal has started (word-level, legacy).
  final int printedWords;

  /// Number of leading visible runes already printed (grapheme-level reveal,
  /// fumeReveal.ts resolvePrintedGraphemeCount). Drives per-glyph colouring,
  /// the camera's printed frontier and the print-stamp animation.
  final int printedRunes;

  /// Continuous printed frontier in visible-rune units (fractional). Used by
  /// the smooth camera tracking mode (resolvePrintedGraphemeProgress).
  final double printedProgress;

  /// True while the line is active and has begun revealing glyphs.
  bool get isPrinting => phase == FumeLinePhase.active && printedRunes > 0;
}

@immutable
class FumeBlock {
  const FumeBlock({
    required this.index,
    required this.text,
    required this.isHero,
    required this.fontPx,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.lineHeight,
    required this.wrappedLines,
    required this.lineWidths,
    required this.startMs,
    required this.endMs,
  });

  final int index;
  final String text;
  final bool isHero;
  final double fontPx;

  /// Real article-space geometry of the block. [left]/[top] are the upper-left
  /// edge, [width]/[height] its extent (height = wrappedLines * lineHeight, no
  /// blockGap). [center] is derived for backward compatibility with readers
  /// that still address blocks by their centre.
  final double left;
  final double top;
  final double width;
  final double height;

  Offset get center => Offset(left + width / 2, top + height / 2);

  final double lineHeight;
  final List<String> wrappedLines;

  /// Real TextPainter-measured advance of each wrapped line, measured with the
  /// exact same style the painter uses. Both wrapping and painting consult
  /// this table so there is a single width model (no estimated 0.55em drift).
  final List<double> lineWidths;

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

/// Per-visible-glyph timing, built once alongside the article layout from the
/// cached word split (fumeReveal.ts buildWordGraphemeTimings).
@immutable
class FumeGlyphTime {
  const FumeGlyphTime({
    required this.startMs,
    required this.endMs,
    required this.wordIndex,
  });

  final int startMs;
  final int endMs;
  final int wordIndex;
}

/// A fully laid-out article plus the per-block word / glyph split. Computed
/// once per (viewport, lyrics, tuning, font) combination and reused every
/// frame; only the cheap time-dependent resolve and the camera spring run
/// per frame.
@immutable
class FumeLayout {
  const FumeLayout({
    required this.viewport,
    required this.lyrics,
    required this.tuning,
    required this.font,
    required this.article,
    required this.wordsByBlock,
    required this.glyphsByBlock,
  });

  final Size viewport;
  final KaraokeLyrics lyrics;
  final FumeTuning tuning;
  final FoliaLyricsFontSettings font;
  final FumeArticle article;
  final Map<int, List<SonnetWord>> wordsByBlock;
  final Map<int, List<FumeGlyphTime>> glyphsByBlock;

  bool matches(
    Size viewport,
    KaraokeLyrics lyrics,
    FumeTuning tuning,
    FoliaLyricsFontSettings font,
  ) =>
      this.viewport == viewport &&
      identical(this.lyrics, lyrics) &&
      this.tuning == tuning &&
      this.font == font;
}

/// Mutable frame state for the dt-driven second-order camera spring
/// (fumeCameraStep.ts createFumeCameraState). Kept as a plain class so the
/// spring is testable without a widget tree.
class FumeCameraState {
  FumeCameraState();

  double x = 0;
  double y = 0;
  double scale = 1.18;
  double velocityX = 0;
  double velocityY = 0;
  double velocityScale = 0;
  double focusX = 0;
  double focusY = 0;
  double focusScale = 1.18;

  /// Source-line identity the current retarget belongs to (-1 = none).
  int retargetSource = -1;
  double retargetStartedAt = 0;
  double retargetDuration = 0.18;
  bool initialized = false;

  /// 0..1 blend of the idle-float drift. Kept at 1 so the wall-clock breathing
  /// runs on EVERY frame (blueprint fumeCameraStep.ts:211-233), including while
  /// a line is printing — this Y-dominant drift is the "up/down" motion.
  double floatWeight = 1;

  // --- overview flight bridge (fumeCameraStep.ts retarget.bridge*) ---------
  /// 0 = none, 1 = direct (easeInOutCubic mix), 2 = overview (quadratic Bezier
  /// arc through an overview waypoint).
  int bridgeMode = 0;
  double bridgeFromX = 0;
  double bridgeFromY = 0;
  double bridgeFromScale = 1;
  double bridgeWaypointX = 0;
  double bridgeWaypointY = 0;
  double bridgeWaypointScale = 1;
  double bridgeWaypointPhase = 0.36;
}

// ---------------------------------------------------------------------------
// Pure helpers (testable without a widget tree)
// ---------------------------------------------------------------------------

double _fumeClamp(double v, double lo, double hi) => v.clamp(lo, hi).toDouble();

double _fumeLerp(double a, double b, double t) => a + (b - a) * t;

double _easeOutCubic(double t) {
  final u = 1 - t;
  return 1 - u * u * u;
}

double _easeInOutCubic(double t) => t < 0.5
    ? 4 * t * t * t
    : 1 - math.pow(-2 * t + 2, 3) / 2;

/// Print-stamp drop+fade pulse for one glyph (fumeCanvasText.ts §5.1). Pure
/// and public so the drop/fade animation is unit-testable without a painter.
/// [pulse] drives alpha; [dropProgress] 0→1 lifts the stamp from its drop
/// offset into the glyph. Outside the stamp window [pulse] is 0.
({double pulse, double dropProgress}) fumeStampPulse({
  required int nowMs,
  required FumeGlyphTime glyph,
  required double lineDurationMs,
  bool isHero = false,
}) {
  final glyphWindow = math.max(glyph.endMs - glyph.startMs, 40.0);
  final lead = _fumeClamp(
    math.min(glyphWindow * 0.86, lineDurationMs * 0.16),
    55.0,
    isHero ? 200.0 : 160.0,
  );
  final release = lead * 0.42;
  final trailStart = glyph.startMs + (glyph.endMs - glyph.startMs) * 0.18;
  final dropStart = trailStart - lead;
  final dropPhase = _fumeClamp((nowMs - dropStart) / lead, 0, 1);
  final dropProgress = _easeOutCubic(dropPhase);
  final fadeProgress = _easeInOutCubic(
      _fumeClamp((nowMs - trailStart) / math.max(release, 1), 0, 1));
  final pulse = nowMs < trailStart
      ? _fumeLerp(0.18, 1.0, math.pow(dropProgress, 0.78).toDouble())
      : math.pow(1 - fadeProgress, 1.2).toDouble();
  return (pulse: pulse, dropProgress: dropProgress);
}

double _easeInCubic(double t) => t * t * t;

/// FNV-1a hash + seeded value (fumeMath.ts hashString / seeded).
double _fumeSeeded(int seed) => _fumeSeededString(seed.toString());

/// String-key overload of [_fumeSeeded] with the identical 32-bit FNV-1a loop
/// (FumeBackground.ts hashString/seeded). Background shape keys carry a full
/// `seed:worldWidth:worldHeight:index:suffix` string, so the hash must accept
/// text rather than an int actor index.
double _fumeSeededString(String input) {
  var hash = 0x811c9dc5;
  for (var i = 0; i < input.length; i++) {
    hash ^= input.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return (hash.abs() % 10000) / 10000;
}

// ---------------------------------------------------------------------------
// Decorative background layer (FumeBackground.ts / fumeCameraStep.ts).
// Immutable data + pure builders/pure geometry so the layer is testable
// without a widget tree.
// ---------------------------------------------------------------------------

enum FumeBackgroundShapeKind { ring, square, cross, spark }

enum FumeBackgroundShapeColor { secondary, accent }

@immutable
class FumeBackgroundShape {
  const FumeBackgroundShape({
    required this.id,
    required this.kind,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.rotation,
    required this.rotationSpeed,
    required this.strokeWidth,
    required this.opacity,
    required this.color,
    required this.depth,
    this.ringGapStart,
    this.ringGapSize,
  });

  final String id;
  final FumeBackgroundShapeKind kind;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final double rotationSpeed;
  final double strokeWidth;
  final double opacity;
  final FumeBackgroundShapeColor color;
  final double depth;
  final double? ringGapStart;
  final double? ringGapSize;
}

@immutable
class FumeBackgroundScene {
  const FumeBackgroundScene({
    required this.width,
    required this.height,
    required this.shapes,
  });

  final double width;
  final double height;
  final List<FumeBackgroundShape> shapes;
}

@immutable
class FumeBackgroundView {
  const FumeBackgroundView({required this.x, required this.y, required this.scale});

  final double x;
  final double y;
  final double scale;
}

typedef FumeBackgroundBounds = ({
  double left,
  double top,
  double right,
  double bottom
});

/// Paper-halo anchor for a base shape (choosePaperHaloAnchor :175-261):
/// 22% land inside the paper band, the rest hug one of its four edges.
Offset _backgroundAnchor({
  required double left,
  required double top,
  required double right,
  required double bottom,
  required double worldWidth,
  required double worldHeight,
  required double width,
  required double height,
  required String seedKey,
}) {
  if (_fumeSeededString('$seedKey:inside-chance') < 0.22) {
    return Offset(
      _fumeClamp(
          _fumeLerp(left + width * 0.12, right - width * 0.12,
              _fumeSeededString('$seedKey:inside-x')),
          0,
          worldWidth),
      _fumeClamp(
          _fumeLerp(top + height * 0.12, bottom - height * 0.12,
              _fumeSeededString('$seedKey:inside-y')),
          0,
          worldHeight),
    );
  }
  final side = (_fumeSeededString('$seedKey:side') * 4).floor() % 4;
  final overflowX =
      width * _fumeLerp(0.16, 0.24, _fumeSeededString('$seedKey:overflow-x'));
  final overflowY =
      height * _fumeLerp(0.16, 0.24, _fumeSeededString('$seedKey:overflow-y'));
  final jitterX =
      width * _fumeLerp(-0.18, 0.18, _fumeSeededString('$seedKey:span-jitter-x'));
  final jitterY = height *
      _fumeLerp(-0.18, 0.18, _fumeSeededString('$seedKey:span-jitter-y'));
  if (side == 0) {
    return Offset(
      _fumeClamp(left - overflowX, 0, worldWidth),
      _fumeClamp(
          _fumeLerp(top - height * 0.12, bottom + height * 0.12,
                  _fumeSeededString('$seedKey:y')) +
              jitterY,
          0,
          worldHeight),
    );
  }
  if (side == 1) {
    return Offset(
      _fumeClamp(right + overflowX, 0, worldWidth),
      _fumeClamp(
          _fumeLerp(top - height * 0.12, bottom + height * 0.12,
                  _fumeSeededString('$seedKey:y')) +
              jitterY,
          0,
          worldHeight),
    );
  }
  if (side == 2) {
    return Offset(
      _fumeClamp(
          _fumeLerp(left - width * 0.12, right + width * 0.12,
                  _fumeSeededString('$seedKey:x')) +
              jitterX,
          0,
          worldWidth),
      _fumeClamp(top - overflowY, 0, worldHeight),
    );
  }
  return Offset(
    _fumeClamp(
        _fumeLerp(left - width * 0.12, right + width * 0.12,
                _fumeSeededString('$seedKey:x')) +
            jitterX,
        0,
        worldWidth),
    _fumeClamp(bottom + overflowY, 0, worldHeight),
  );
}

/// Builds the depth-sorted decorative shape scene
/// (buildFumeBackgroundScene FumeBackground.ts:263-381): 8 base + 12 spark in
/// landscape, 7 + 9 in portrait. Invalid sizes yield an empty scene.
FumeBackgroundScene buildFumeBackgroundScene({
  required Size viewport,
  required Size world,
  FumeBackgroundBounds? paperBounds,
  required String seed,
}) {
  if (viewport.width <= 0 ||
      viewport.height <= 0 ||
      world.width <= 0 ||
      world.height <= 0) {
    return FumeBackgroundScene(
      width: math.max(world.width, math.max(viewport.width, 1)),
      height: math.max(world.height, math.max(viewport.height, 1)),
      shapes: const <FumeBackgroundShape>[],
    );
  }

  final worldWidth = math.max(world.width, viewport.width * 1.2);
  final worldHeight = math.max(world.height, viewport.height * 1.2);
  final baseUnit =
      _fumeClamp(math.min(viewport.width, viewport.height) * 0.72, 320, 760);

  final bounds = paperBounds ??
      (
        left: worldWidth * 0.24,
        top: worldHeight * 0.18,
        right: worldWidth * 0.76,
        bottom: worldHeight * 0.82,
      );
  final left = _fumeClamp(math.min(bounds.left, bounds.right), 0, worldWidth);
  final top = _fumeClamp(math.min(bounds.top, bounds.bottom), 0, worldHeight);
  final right = _fumeClamp(math.max(bounds.left, bounds.right), 0, worldWidth);
  final bottom = _fumeClamp(math.max(bounds.top, bounds.bottom), 0, worldHeight);

  final landscape = worldWidth > worldHeight;
  final shapeCount = landscape ? 8 : 7;
  final sparkCount = landscape ? 12 : 9;
  const kinds = <FumeBackgroundShapeKind>[
    FumeBackgroundShapeKind.ring,
    FumeBackgroundShapeKind.square,
    FumeBackgroundShapeKind.cross,
    FumeBackgroundShapeKind.ring,
    FumeBackgroundShapeKind.square,
    FumeBackgroundShapeKind.cross,
  ];

  final sparkLeft = worldWidth * 0.2;
  final sparkRight = worldWidth * 0.8;
  final sparkTop = worldHeight * 0.18;
  final sparkBottom = worldHeight * 0.82;
  final sparkAreaWidth = sparkRight - sparkLeft;
  final sparkAreaHeight = sparkBottom - sparkTop;
  final sparkColumns = math.max(
      1,
      math.sqrt(sparkCount * (worldWidth / math.max(worldHeight, 1))).ceil());
  final sparkRows = (sparkCount / sparkColumns).ceil();
  final cellWidth = sparkAreaWidth / sparkColumns;
  final cellHeight = sparkAreaHeight / sparkRows;

  final shapes = <FumeBackgroundShape>[];

  for (var index = 0; index < shapeCount; index++) {
    final localSeed = '$seed:$worldWidth:$worldHeight:$index';
    final kind = kinds[index % kinds.length];
    final width = baseUnit *
        _fumeLerp(0.82, 1.36, _fumeSeededString('$localSeed:size'));
    final height = width;
    final anchor = _backgroundAnchor(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      worldWidth: worldWidth,
      worldHeight: worldHeight,
      width: width,
      height: height,
      seedKey: localSeed,
    );
    final ring = kind == FumeBackgroundShapeKind.ring;
    shapes.add(FumeBackgroundShape(
      id: 'fume-bg-$index',
      kind: kind,
      x: anchor.dx,
      y: anchor.dy,
      width: width,
      height: height,
      rotation: _fumeLerp(-math.pi * 0.2, math.pi * 0.2,
          _fumeSeededString('$localSeed:rotation')),
      rotationSpeed: _fumeLerp(
          -0.045, 0.045, _fumeSeededString('$localSeed:rotation-speed')),
      strokeWidth: _fumeLerp(
          0.25, 2.1, _fumeSeededString('$localSeed:stroke-width')),
      opacity:
          _fumeLerp(0.01, 0.16, _fumeSeededString('$localSeed:opacity')),
      color: _fumeSeededString('$localSeed:color') > 0.5
          ? FumeBackgroundShapeColor.accent
          : FumeBackgroundShapeColor.secondary,
      depth: _fumeSeededString('$localSeed:depth'),
      ringGapStart: ring
          ? _fumeLerp(-math.pi, math.pi,
              _fumeSeededString('$localSeed:gap-start'))
          : null,
      ringGapSize: ring
          ? _fumeLerp(math.pi * 0.12, math.pi * 0.24,
              _fumeSeededString('$localSeed:gap-size'))
          : null,
    ));
  }

  for (var index = 0; index < sparkCount; index++) {
    final localSeed = '$seed:$worldWidth:$worldHeight:spark:$index';
    final width = baseUnit *
        _fumeLerp(0.1, 0.24, _fumeSeededString('$localSeed:size'));
    final column = index % sparkColumns;
    final row = index ~/ sparkColumns;
    final jitterX = _fumeLerp(
            -0.32, 0.32, _fumeSeededString('$localSeed:jitter-x')) *
        cellWidth;
    final jitterY = _fumeLerp(
            -0.32, 0.32, _fumeSeededString('$localSeed:jitter-y')) *
        cellHeight;
    shapes.add(FumeBackgroundShape(
      id: 'fume-spark-$index',
      kind: FumeBackgroundShapeKind.spark,
      x: _fumeClamp(
          sparkLeft + (column + 0.5) * cellWidth + jitterX,
          sparkLeft,
          sparkRight),
      y: _fumeClamp(
          sparkTop + (row + 0.5) * cellHeight + jitterY,
          sparkTop,
          sparkBottom),
      width: width,
      height: width,
      rotation: _fumeLerp(
          -math.pi, math.pi, _fumeSeededString('$localSeed:rotation')),
      rotationSpeed: _fumeLerp(
          -0.18, 0.18, _fumeSeededString('$localSeed:rotation-speed')),
      strokeWidth: _fumeLerp(
          0.75, 1.7, _fumeSeededString('$localSeed:stroke-width')),
      opacity:
          _fumeLerp(0.08, 0.22, _fumeSeededString('$localSeed:opacity')),
      color: _fumeSeededString('$localSeed:color') > 0.5
          ? FumeBackgroundShapeColor.accent
          : FumeBackgroundShapeColor.secondary,
      depth: _fumeSeededString('$localSeed:depth'),
    ));
  }

  shapes.sort((a, b) => a.depth.compareTo(b.depth));
  return FumeBackgroundScene(
    width: worldWidth,
    height: worldHeight,
    shapes: shapes,
  );
}

/// Camera-derived background view (fumeCameraStep.ts:377-412): trails the
/// camera on x/y, sits a little lower and zooms less than the foreground.
FumeBackgroundView resolveFumeBackgroundView({
  required FumeBackgroundScene scene,
  required FumeCameraSnapshot camera,
  required Size viewport,
}) {
  const parallaxX = 0.9;
  const parallaxY = 0.74;
  const scaleFactor = 0.94;
  const verticalRatio = 0.22;
  const scaleMin = 0.22;
  const scaleMax = 2.24;
  final centerX = scene.width * 0.5;
  final centerY = scene.height * 0.5;
  final verticalOffset = _fumeClamp(
    viewport.height * verticalRatio / math.max(camera.scale, 0.001),
    48,
    180,
  );
  return FumeBackgroundView(
    x: _fumeLerp(centerX, camera.x, parallaxX),
    y: _fumeLerp(centerY, camera.y, parallaxY) - verticalOffset,
    scale: _fumeClamp(camera.scale * scaleFactor, scaleMin, scaleMax),
  );
}

/// Per-depth parallax offset (FumeBackground.ts:495-502). layerResponse =
/// mix(0.58, 1.16, depth), so (1-layerResponse) = 0.42 - 0.58*depth is zero at
/// depth≈0.724 and negative above it: deeper shapes follow the foreground in
/// reverse. Origin is the scene centre (backgroundCenterX/Y from the view).
Offset fumeBackgroundParallaxOffset({
  required FumeBackgroundView view,
  required FumeBackgroundScene scene,
  required double depth,
  double strength = 0.72,
}) {
  final layerResponse = _fumeLerp(0.58, 1.16, depth);
  final factor = (1 - layerResponse) * strength;
  return Offset(
    (view.x - scene.width * 0.5) * factor,
    (view.y - scene.height * 0.5) * factor,
  );
}

/// Blueprint rotation is radians/second on a seconds clock; the target runs
/// on a millisecond clock, so divide by 1000 (FumeBackground.ts:510).
double fumeBackgroundRotationAt(FumeBackgroundShape shape, int nowMs) =>
    shape.rotation + (nowMs / 1000) * shape.rotationSpeed;

int _graphemeCount(String text) => text.runes.length;

bool _isWhitespaceRune(int r) =>
    r == 0x20 || r == 0x09 || r == 0x0a || r == 0x0d;

bool _isHeroLine(int index, int count) {
  if (count < 4) return index == 0;
  if (count <= 22 && (index + 1) % 6 == 0) return true;
  if (count >= 4 && count <= 28 && _fumeSeeded(index) > 0.965) return true;
  return (index + 1) % 6 == 0;
}

/// Single source of truth for the font fallback chain, shared by wrapping and
/// painting so both measure glyph advances with the same family list.
List<String> _familiesFor(FoliaLyricsFontSettings font) {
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

TextStyle _textStyleFor(
  double fontPx,
  FoliaLyricsFontSettings font,
  Color color, {
  double? glowBlur,
  List<String>? familiesCache,
}) {
  final families = familiesCache ?? _familiesFor(font);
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

/// Wraps [text] into [maxWidth] using REAL TextPainter advances measured with
/// the exact style the painter uses (fumeArticleLayout runLayoutInSlices).
/// Returns the wrapped lines plus each line's measured advance, so painting
/// and wrapping share one width model — no 0.55em estimate drift.
({List<String> lines, List<double> widths}) _wrapTextMeasured(
  String text,
  double fontPx,
  double maxWidth,
  FoliaLyricsFontSettings font,
  List<String> families,
) {
  if (text.isEmpty) {
    return (lines: const <String>[''], widths: const <double>[0.0]);
  }
  final style = _textStyleFor(fontPx, font, const Color(0xff000000),
      familiesCache: families);
  final tp = TextPainter(textDirection: TextDirection.ltr);
  final lines = <String>[];
  final widths = <double>[];
  var buffer = StringBuffer();

  double measure(String s) {
    if (s.isEmpty) return 0.0;
    tp.text = TextSpan(text: s, style: style);
    tp.layout();
    return tp.width;
  }

  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final candidate = buffer.toString() + ch;
    if (buffer.isNotEmpty && measure(candidate) > maxWidth) {
      final line = buffer.toString();
      lines.add(line);
      widths.add(measure(line));
      buffer = StringBuffer(ch);
    } else {
      buffer.write(ch);
    }
  }
  if (buffer.isNotEmpty) {
    final line = buffer.toString();
    lines.add(line);
    widths.add(measure(line));
  }
  if (lines.isEmpty) return (lines: const <String>[''], widths: const <double>[0.0]);
  return (lines: lines, widths: widths);
}

/// One internal layout attempt: the ordered (shuffled) lines that get placed,
/// the raw geometry of every block, and the resulting article height. No
/// TextPainter work here — the measure passes call this 8x per column count.
class _FumeLayoutAttempt {
  _FumeLayoutAttempt({
    required this.columns,
    required this.gap,
    required this.columnWidth,
    required this.horizontalMargin,
    required this.verticalMargin,
    required this.paperWidth,
    required this.ordered,
    required this.placements,
    required this.height,
  });

  final int columns;
  final double gap;
  final double columnWidth;
  final double horizontalMargin;
  final double verticalMargin;
  final double paperWidth;

  /// Non-empty lyric lines in seeded-shuffled placement order: (originalIndex, line).
  final List<({int index, KaraokeLyricLine line})> ordered;

  /// Raw geometry in placement order: (orderPos, variant, left, top, width, height, fontPx, lineHeight).
  final List<({
    int order,
    bool isHero,
    double left,
    double top,
    double width,
    double height,
    double fontPx,
    double lineHeight,
  })> placements;

  final double height;
}

/// Font size for a single line. Mirrors fumeArticleLayout.ts chooseFontPx:
/// the existing paperWidth-based formula is kept verbatim (so text size does
/// not regress), then scaled by [densityScale] and clamped again.
double _fumeFontPx(
  KaraokeLyricLine line,
  bool isHero,
  double paperWidth,
  double densityScale,
  FumeTuning tuning,
) {
  final count = _graphemeCount(line.text);
  final density = count + line.words.length * 1.4;
  var fontPx = isHero
      ? (paperWidth / math.max(math.sqrt(density) * 1.5, 4.5)).clamp(24.0, 54.0)
      : (paperWidth / math.max(math.sqrt(density) * 2.25, 7)).clamp(14.0, 28.0);
  if (isHero) fontPx *= tuning.safeHeroScale;
  fontPx = (fontPx * densityScale).clamp(
    isHero ? 24.0 : 14.0,
    isHero ? 54.0 : 28.0,
  );
  return fontPx;
}

/// Lightweight measure-only attempt (no TextPainter): just fontPx + wrapped
/// line count per block + column packing. Used by the binary search.
_FumeLayoutAttempt _fumeMeasureAttempt(
  KaraokeLyrics lyrics, {
  required double viewportWidth,
  required double viewportHeight,
  required int columns,
  required double gap,
  required double densityScale,
  required String seedKey,
  required FumeTuning tuning,
}) {
  final paperWidth = math
      .max(viewportWidth * 1.95, viewportWidth + 520)
      .clamp(920.0, 2400.0)
      .toDouble();
  final horizontalMargin = math.max(viewportWidth * 0.86, 280.0);
  final verticalMargin = math.max(viewportHeight * 0.82, 220.0);
  final columnWidth = (paperWidth - gap * (columns - 1)) / columns;

  final ordered = <({int index, KaraokeLyricLine line})>[];
  for (var i = 0; i < lyrics.lines.length; i++) {
    final line = lyrics.lines[i];
    if (line.text.trim().isEmpty) continue;
    ordered.add((index: i, line: line));
  }
  ordered.sort((a, b) => _fumeSeededString('$seedKey:${a.index}:${a.line.text}')
      .compareTo(_fumeSeededString('$seedKey:${b.index}:${b.line.text}')));

  final heights = List<double>.filled(columns, verticalMargin);
  var bodyColumnTieCursor = 0;
  var heroPlacementTieCursor = 0;
  final placements = <({
    int order,
    bool isHero,
    double left,
    double top,
    double width,
    double height,
    double fontPx,
    double lineHeight,
  })>[];
  final total = ordered.length;

  for (var order = 0; order < ordered.length; order++) {
    final entry = ordered[order];
    final line = entry.line;
    final isHero = _isHeroLine(entry.index, total);
    final heroSpanColumns = isHero ? math.min(columns, columns <= 1 ? 1 : 2) : 1;
    final heroSpanWidth = heroSpanColumns > 1
        ? columnWidth * heroSpanColumns + gap * (heroSpanColumns - 1)
        : paperWidth;
    final blockWidth = isHero
        ? (heroSpanColumns == 1
            ? paperWidth
            : columns == 2
                ? columnWidth * 1.5 + gap * 0.5
                : heroSpanWidth)
        : columnWidth;

    final fontPx = _fumeFontPx(line, isHero, paperWidth, densityScale, tuning);
    // Lightweight line-count estimate: ceil(graphemes / charsPerLine). The
    // render pass replaces this with a real TextPainter measurement.
    final charsPerLine = math.max(1.0, blockWidth / math.max(fontPx, 1.0));
    final lineCount = math.max(
      1,
      (_graphemeCount(line.text) / charsPerLine).ceil(),
    );
    final lineHeight = isHero
        ? (fontPx * 1.02).roundToDouble()
        : (fontPx * 1.06).roundToDouble();
    final blockGap = isHero
        ? math.max((lineHeight * 0.2).round(), 6)
        : math.max((lineHeight * 0.08).round(), 2);
    final blockHeight = lineCount * lineHeight;

    late final double left;
    late final double top;

    if (isHero) {
      if (heroSpanColumns == 1) {
        top = heights.reduce(math.max);
        left = horizontalMargin;
        heights[0] = top + blockHeight + blockGap;
      } else {
        var bestHeight = double.infinity;
        var candidateStarts = <int>[];
        for (var start = 0; start <= columns - heroSpanColumns; start++) {
          var covered = 0.0;
          for (var c = start; c < start + heroSpanColumns; c++) {
            covered = math.max(covered, heights[c]);
          }
          if (covered < bestHeight) {
            bestHeight = covered;
            candidateStarts = [start];
          } else if (covered == bestHeight) {
            candidateStarts.add(start);
          }
        }
        final targetStart = candidateStarts.isEmpty
            ? 0
            : candidateStarts[heroPlacementTieCursor % candidateStarts.length];
        heroPlacementTieCursor++;
        top = bestHeight;
        left = horizontalMargin +
            targetStart * (columnWidth + gap) +
            math.max((heroSpanWidth - blockWidth) * 0.5, 0.0);
        for (var c = targetStart; c < targetStart + heroSpanColumns; c++) {
          heights[c] = top + blockHeight + blockGap;
        }
      }
    } else {
      var minHeight = heights[0];
      var candidateColumns = <int>[0];
      for (var c = 1; c < columns; c++) {
        if (heights[c] < minHeight) {
          minHeight = heights[c];
          candidateColumns = [c];
        } else if (heights[c] == minHeight) {
          candidateColumns.add(c);
        }
      }
      final targetColumn =
          candidateColumns[bodyColumnTieCursor % candidateColumns.length];
      bodyColumnTieCursor++;
      left = horizontalMargin + targetColumn * (columnWidth + gap);
      top = heights[targetColumn];
      heights[targetColumn] = top + blockHeight + blockGap;
    }

    placements.add((
      order: order,
      isHero: isHero,
      left: left,
      top: top,
      width: blockWidth,
      height: blockHeight,
      fontPx: fontPx,
      lineHeight: lineHeight,
    ));
  }

  final height = heights.isEmpty ? 0.0 : heights.reduce(math.max);
  return _FumeLayoutAttempt(
    columns: columns,
    gap: gap,
    columnWidth: columnWidth,
    horizontalMargin: horizontalMargin,
    verticalMargin: verticalMargin,
    paperWidth: paperWidth,
    ordered: ordered,
    placements: placements,
    height: height,
  );
}

/// Builds the article layout (fumeArticleLayout.ts buildArticleLayout).
/// Blocks are seeded-shuffled and scattered across the whole paper: heroes
/// span 1-2 columns and sit in the calmest (lowest) starting column, bodies
/// drop into the shortest column with tie rotation. Column count and density
/// are chosen by an 8-step binary search that lands closest to the target
/// article height. Paper width includes the horizontal margins on both sides.
FumeArticle buildFumeArticle(
  KaraokeLyrics lyrics, {
  required double viewportWidth,
  required double viewportHeight,
  FumeTuning tuning = FumeTuning.defaults,
  FoliaLyricsFontSettings font = FoliaLyricsFontSettings.defaults,
}) {
  final innerWidth = math
      .max(viewportWidth * 1.95, viewportWidth + 520)
      .clamp(920.0, 2400.0)
      .toDouble();
  final safeViewportHeight = math.max(viewportHeight, 240.0);
  final maxColumns = innerWidth >= 1120
      ? 4
      : innerWidth >= 760
          ? 3
          : innerWidth >= 500
              ? 2
              : 1;
  final targetHeight = safeViewportHeight * 2.45;
  final seedKey = 'fume-layout';
  final families = _familiesFor(font);

  _FumeLayoutAttempt? best;
  var bestScore = double.infinity;
  for (var columns = maxColumns; columns >= 1; columns--) {
    final gap = (innerWidth * (columns >= 4
            ? 0.0065
            : columns == 3
                ? 0.0085
                : 0.0115))
        .round()
        .clamp(6, 14)
        .toDouble();
    var low = 0.82;
    var high = 1.42;
    for (var iteration = 0; iteration < 8; iteration++) {
      final densityScale = (low + high) / 2;
      final attempt = _fumeMeasureAttempt(
        lyrics,
        viewportWidth: viewportWidth,
        viewportHeight: viewportHeight,
        columns: columns,
        gap: gap,
        densityScale: densityScale,
        seedKey: '$seedKey:$columns:${innerWidth.round()}',
        tuning: tuning,
      );
      final articleHeight = attempt.height + attempt.verticalMargin;
      final coveragePenalty = (articleHeight - targetHeight).abs();
      final overflowPenalty = articleHeight < targetHeight
          ? 0.0
          : (articleHeight - targetHeight) * 0.14;
      final score = coveragePenalty + overflowPenalty;
      if (score < bestScore) {
        bestScore = score;
        best = attempt;
      }
      if (articleHeight < targetHeight) {
        low = densityScale;
      } else {
        high = densityScale;
      }
    }
  }

  final attempt = best ??
      _fumeMeasureAttempt(
        lyrics,
        viewportWidth: viewportWidth,
        viewportHeight: viewportHeight,
        columns: 1,
        gap: 6.0,
        densityScale: 1.0,
        seedKey: seedKey,
        tuning: tuning,
      );

  final blocks = <FumeBlock>[];
  for (final placement in attempt.placements) {
    final order = placement.order;
    if (order >= attempt.ordered.length) continue;
    final entry = attempt.ordered[order];
    final line = entry.line;
    final fontPx = placement.fontPx;
    final wrapped = _wrapTextMeasured(
      line.text,
      fontPx,
      placement.width,
      font,
      families,
    );
    final lineHeight = placement.lineHeight;
    final blockHeight = wrapped.lines.length * lineHeight;
    blocks.add(FumeBlock(
      index: entry.index,
      text: line.text,
      isHero: placement.isHero,
      fontPx: fontPx,
      left: placement.left,
      top: placement.top,
      width: placement.width,
      height: blockHeight,
      lineHeight: lineHeight,
      wrappedLines: wrapped.lines,
      lineWidths: wrapped.widths,
      startMs: line.startMs,
      endMs: line.endMs,
    ));
  }

  final paperWidth = innerWidth + attempt.horizontalMargin * 2;
  final paperHeight = math.max(attempt.height + attempt.verticalMargin, targetHeight);
  return FumeArticle(
    paperWidth: paperWidth,
    paperHeight: paperHeight,
    columnCount: attempt.columns,
    blocks: blocks,
  );
}

/// Builds one glyph timing per visible rune of a block from its cached word
/// split (graphemeTiming.ts buildWordGraphemeTimings + buildLineGraphemeTimeline).
List<FumeGlyphTime> _buildGlyphTimings(List<SonnetWord> words) {
  final out = <FumeGlyphTime>[];
  for (var wi = 0; wi < words.length; wi++) {
    final w = words[wi];
    final n = w.visibleLength;
    if (n <= 0) continue;
    final span = math.max(w.endMs - w.startMs, 1);
    for (var g = 0; g < n; g++) {
      out.add(FumeGlyphTime(
        startMs: w.startMs + (span * g / n).round(),
        endMs: w.startMs + (span * (g + 1) / n).round(),
        wordIndex: wi,
      ));
    }
  }
  return out;
}

/// resolvePrintedGraphemeCount + resolvePrintedGraphemeProgress from
/// fumeReveal.ts: an integer frontier and a continuous frontier at [nowMs].
({int count, double progress}) _resolvePrinted(
  List<FumeGlyphTime> glyphs,
  int nowMs,
  int lineStart,
  int lineEnd,
) {
  if (nowMs < lineStart || glyphs.isEmpty) return (count: 0, progress: 0.0);
  if (nowMs >= lineEnd) {
    return (count: glyphs.length, progress: glyphs.length.toDouble());
  }
  var count = 0;
  var progress = 0.0;
  for (final g in glyphs) {
    final dur = math.max(g.endMs - g.startMs, 1);
    progress += _fumeClamp((nowMs - g.startMs) / dur, 0, 1);
    if (nowMs >= g.startMs) count++;
  }
  return (count: count, progress: progress);
}

/// Passed-fade duration: ratio >= 1 → infinity (never fades), otherwise
/// clamp(totalDuration * ratio, 2.4s, 130s) (fumeTextStyle.ts:46-82).
double _passedFadeMs(KaraokeLyrics lyrics, double ratio) {
  if (ratio >= 1) return double.infinity;
  if (lyrics.lines.isEmpty) return 2400;
  final total = (lyrics.lines.last.endMs - lyrics.lines.first.startMs).toDouble();
  return _fumeClamp(total * ratio, 2400, 130000);
}

/// Resolves one line's phase, opacity, glow and printed glyph frontier.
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
  List<FumeGlyphTime>? glyphs,
}) {
  // [words] / [glyphs] are cached by the stage alongside the article layout.
  words ??= sonnetWordsForLine(line, limitMs: line.endMs);
  glyphs ??= _buildGlyphTimings(words);
  final printed = _resolvePrinted(glyphs, nowMs, line.startMs, line.endMs);
  var printedWords = 0;
  for (final w in words) {
    if (nowMs >= w.startMs) printedWords++;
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
        final dim = _easeInCubic(t);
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
    printedWords: printedWords,
    printedRunes: printed.count,
    printedProgress: printed.progress,
  );
}

/// x advance of the printed frontier inside [block], using the SAME measured
/// line widths the painter uses. [frontier] is in visible-glyph units; a
/// fractional value (smooth tracking mode) yields a sub-glyph position.
double _printedFrontierX(FumeBlock block, double frontier) {
  if (block.wrappedLines.isEmpty) return 0.0;
  var seen = 0.0;
  for (var li = 0; li < block.wrappedLines.length; li++) {
    final vis = block.wrappedLines[li].runes
        .where((r) => !_isWhitespaceRune(r))
        .length;
    final end = seen + vis;
    if (frontier <= end || li == block.wrappedLines.length - 1) {
      final local = (frontier - seen).clamp(0.0, vis.toDouble());
      final width = li < block.lineWidths.length
          ? block.lineWidths[li]
          : block.fontPx * vis;
      return width * (vis == 0 ? 0.0 : local / vis);
    }
    seen = end;
  }
  return block.lineWidths.isEmpty ? 0.0 : block.lineWidths.last;
}

/// Vertical focus inside a block: the centre of the render line holding the
/// printed frontier, cross-faded to the neighbouring line near a line boundary
/// (blueprint resolveSteppedBlockFocusPoint / resolveSmoothBlockFocusPoint y,
/// fumeCamera.ts:43/84 and the crossLineBlendWindow=0.7 blend at :91-117).
/// Uses the same visible-rune boundaries as the x frontier, so x and y always
/// describe the same glyph. This is what makes the camera travel vertically
/// across wrapped lines instead of only sliding horizontally.
double _focusYForFrontier(FumeBlock block, double frontier) {
  final lines = block.wrappedLines;
  if (lines.isEmpty) return block.top;
  final lh = block.lineHeight;
  final count = lines.length;
  double lineCenterY(int i) => block.top + (i + 0.5) * lh;

  // Cumulative visible-rune end offset of each render line.
  final ends = <double>[];
  var seen = 0.0;
  for (final line in lines) {
    seen += line.runes.where((r) => !_isWhitespaceRune(r)).length;
    ends.add(seen);
  }
  var idx = 0;
  for (; idx < ends.length - 1; idx++) {
    if (frontier <= ends[idx]) break;
  }

  var y = lineCenterY(idx);
  const window = 0.7;
  final lineStart = idx == 0 ? 0.0 : ends[idx - 1];
  final lineEnd = ends[idx];
  if (idx > 0 && frontier < lineStart + window) {
    final blend = _easeInOutCubic(
        _fumeClamp(1 - (frontier - lineStart) / window, 0, 1));
    y = _fumeLerp(y, lineCenterY(idx - 1), blend);
  } else if (idx < count - 1 && frontier > lineEnd - window) {
    final blend = _easeInOutCubic(
        _fumeClamp((frontier - (lineEnd - window)) / window, 0, 1));
    y = _fumeLerp(y, lineCenterY(idx + 1), blend);
  }
  return y;
}

/// Camera focus point for the active line. Follows the printed glyph frontier
/// (fumeCamera.ts resolveSteppedBlockFocusPoint / resolveSmoothBlockFocusPoint)
/// instead of the block centre, so the camera keeps up with the reveal.
Offset fumeFocusPoint(
  FumeArticle article,
  int activeIndex,
  int nowMs,
  KaraokeLyrics lyrics, {
  FumeLineVisual? visual,
  FumeCameraTrackingMode mode = FumeCameraTrackingMode.smooth,
}) {
  if (article.blocks.isEmpty) {
    return Offset(article.paperWidth / 2, article.paperHeight / 2);
  }
  // Blocks are stored in seeded-shuffled placement order, so resolve the
  // active playback index by the block's preserved original line index.
  FumeBlock blockForIndex(int index) {
    for (final b in article.blocks) {
      if (b.index == index) return b;
    }
    return article.blocks.first;
  }

  var block = blockForIndex(activeIndex);
  // Before the first line starts, focus the article centre.
  if (lyrics.lines.isEmpty || nowMs < lyrics.lines.first.startMs) {
    return Offset(article.paperWidth / 2, article.paperHeight / 2);
  }
  // If the active index has already passed, use the last printed block in
  // original line order (not placement order).
  if (nowMs > block.endMs) {
    for (var i = article.blocks.length - 1; i >= 0; i--) {
      final candidate = article.blocks[i];
      if (candidate.index <= activeIndex && nowMs >= candidate.startMs) {
        if (block.index < candidate.index || nowMs > block.endMs) {
          block = candidate;
        }
      }
    }
  }
  if (visual == null || visual.printedRunes <= 0) return block.center;

  final frontier = mode == FumeCameraTrackingMode.stepped
      ? visual.printedRunes.toDouble()
      : visual.printedProgress;
  final x = block.left + _printedFrontierX(block, frontier);
  final y = _focusYForFrontier(block, frontier);
  return Offset(x, y);
}

/// Blueprint resolveArticleOverviewCamera (fumeCamera.ts:263-306): frame the
/// whole article into view with viewport-proportional padding. The camera
/// retargets here near the end of the song — this large 2D move is the main
/// source of the "up/down + left/right" motion an x-only lyric follow lacks.
FumeCameraSnapshot fumeOverviewCamera(
  FumeArticle article, {
  required double viewportWidth,
  required double viewportHeight,
}) {
  if (article.blocks.isEmpty) {
    final fit = math.min(
      viewportWidth / math.max(article.paperWidth, 1),
      viewportHeight / math.max(article.paperHeight, 1),
    );
    return FumeCameraSnapshot(
      x: article.paperWidth / 2,
      y: article.paperHeight / 2,
      scale: _fumeClamp(fit * 0.92, 0.22, 0.72),
    );
  }
  // Blueprint frames the union of all block bounds (fumeCamera.ts:280-299),
  // not the paper rectangle. Use the blocks' real article-space geometry.
  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = -double.infinity;
  var maxY = -double.infinity;
  for (final block in article.blocks) {
    minX = math.min(minX, block.left);
    maxX = math.max(maxX, block.left + block.width);
    minY = math.min(minY, block.top);
    maxY = math.max(maxY, block.top + block.height);
  }
  final padX = _fumeClamp(viewportWidth * 0.2, 120, 280);
  final padY = _fumeClamp(viewportHeight * 0.2, 96, 220);
  final framedW = math.max(maxX - minX + padX * 2, 1);
  final framedH = math.max(maxY - minY + padY * 2, 1);
  final fit = math.min(viewportWidth / framedW, viewportHeight / framedH);
  return FumeCameraSnapshot(
    x: (minX + maxX) / 2,
    y: (minY + maxY) / 2,
    scale: _fumeClamp(fit, 0.22, 0.72),
  );
}

/// Time (ms) at which the blueprint flies out to the overview shot: the last
/// renderable line's start + half its render duration
/// (VisualizerFume.tsx:236-244). With no renderable line the shot never fires.
int fumeOverviewStartMs(KaraokeLyrics lyrics) {
  for (var i = lyrics.lines.length - 1; i >= 0; i--) {
    final line = lyrics.lines[i];
    if (line.text.trim().isNotEmpty) {
      final dur = math.max(line.endMs - line.startMs, 0);
      return line.startMs + (dur * 0.5).round();
    }
  }
  return 0x3fffffff;
}

/// Quadratic Bezier interpolation (blueprint quadraticBezier helper used by
/// the overview flight bridge, fumeCameraStep.ts:287-304).
double fumeQuadraticBezier(double a, double b, double c, double t) {
  final u = 1 - t;
  return u * u * a + 2 * u * t * b + t * t * c;
}

/// Blueprint resolveOverviewFlightBridge (fumeCamera.ts:188-261). Returns a
/// waypoint + duration for the arcing camera fly-out when the distance from
/// the current camera to the overview target spans several screens; returns
/// null when the move is too short to bridge. `FUME_CAMERA_TELEPORT_TRIGGER_SCREENS=2.75`.
({double waypointX, double waypointY, double waypointScale, double waypointPhase, double duration})?
    fumeOverviewFlightBridge({
  required double fromX,
  required double fromY,
  required double fromScale,
  required double targetX,
  required double targetY,
  required double targetScale,
  required FumeCameraSnapshot overview,
  required double viewportWidth,
  required double viewportHeight,
}) {
  const teleportTriggerScreens = 2.75;
  final safeScale = math.max(fromScale, math.max(targetScale, math.max(overview.scale, 0.001)));
  final minSide = math.max(math.min(viewportWidth, viewportHeight), 1);
  final deltaX = fromX - targetX;
  final deltaY = fromY - targetY;
  final worldDistance = math.sqrt(deltaX * deltaX + deltaY * deltaY);
  final screenDistance = worldDistance * safeScale;
  if (worldDistance <= 0 ||
      screenDistance < minSide * teleportTriggerScreens) {
    return null;
  }
  final loftStrength = _fumeClamp(
    (screenDistance / minSide - teleportTriggerScreens) / 3.4,
    0,
    1,
  );
  final midpointX = _fumeLerp(fromX, targetX, 0.5);
  final midpointY = _fumeLerp(fromY, targetY, 0.5);
  final centerBias = _fumeLerp(0.18, 0.42, loftStrength);
  final waypointX = _fumeLerp(midpointX, overview.x, centerBias);
  final waypointY = _fumeLerp(midpointY, overview.y, centerBias);
  final endpointScale = math.max(fromScale, math.max(targetScale, 0.001));
  final loftedScale = endpointScale * _fumeLerp(0.62, 0.4, loftStrength);
  final overviewLimitedScale = overview.scale * _fumeLerp(1.85, 1.55, loftStrength);
  final waypointScale = _fumeClamp(
    math.max(loftedScale, overviewLimitedScale),
    0.22,
    math.max(endpointScale * 0.92, 0.22),
  );
  final distFromStart = math.sqrt(
          math.pow(waypointX - fromX, 2) + math.pow(waypointY - fromY, 2)) *
      math.max(fromScale, math.max(waypointScale, 0.001));
  final distToTarget = math.sqrt(
          math.pow(targetX - waypointX, 2) + math.pow(targetY - waypointY, 2)) *
      math.max(targetScale, math.max(waypointScale, 0.001));
  final totalLeg = distFromStart + distToTarget;
  final waypointPhase = totalLeg <= 0
      ? 0.36
      : _fumeClamp(distFromStart / totalLeg, 0.26, 0.44);
  final duration = _fumeClamp(
    0.26 + (screenDistance / (minSide * 5.5)) * 0.28,
    0.3,
    0.68,
  );
  return (
    waypointX: waypointX,
    waypointY: waypointY,
    waypointScale: waypointScale,
    waypointPhase: waypointPhase,
    duration: duration,
  );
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
  FumeBlock block = article.blocks.first;
  for (final b in article.blocks) {
    if (b.index == activeIndex) {
      block = b;
      break;
    }
  }
  final target = _fumeClamp(
    math.min(viewportWidth, viewportHeight) * 0.115,
    64,
    124,
  );
  return _fumeClamp(target / math.max(block.lineHeight, 1), 0.88, 2.2);
}

/// One dt step of the second-order camera spring with retarget + entry-focus
/// bias. When [overviewTarget] is supplied and the move is large enough, the
/// camera flies through an overview waypoint on a quadratic Bezier arc
/// (fumeCameraStep.ts stepFumeCamera, both the bridge and spring branches).
void stepFumeCamera(
  FumeCameraState s, {
  required double focusX,
  required double focusY,
  required double focusScale,
  required double dt,
  required double nowSec,
  required int sourceLineIndex,
  double minScale = 0.22,
  double maxScale = 2.24,
  // Blueprint divides retarget duration by cameraSpeed (fumeCameraStep.ts:161,
  // :120, :177). 1.0 keeps the port's original fixed 0.18 duration.
  double cameraSpeed = 1,
  FumeCameraSnapshot? overviewTarget,
  double viewportWidth = 0,
  double viewportHeight = 0,
  bool showOverview = false,
}) {
  if (!s.initialized) {
    s.x = focusX;
    s.y = focusY;
    s.scale = focusScale;
    s.focusX = focusX;
    s.focusY = focusY;
    s.focusScale = focusScale;
    s.initialized = true;
    return;
  }
  final step = dt.clamp(0.0, 0.05);
  if (step <= 0) return;

  bool didRetarget = false;
  if (sourceLineIndex != s.retargetSource) {
    s.retargetSource = sourceLineIndex;
    s.retargetStartedAt = nowSec;
    // speed>1 -> shorter retarget -> camera catches the line faster.
    // 蓝本每次换句都从固定基准重新除（fumeCameraStep.ts:161），不能在
    // 上次结果上累积再除——否则 speed≠1 时连续换句会反复衰减撞下限。
    final baseDuration = showOverview
        ? _fumeClamp(
            math.min(viewportWidth, viewportHeight) / 1500, 0.38, 0.58)
        : 0.18;
    s.retargetDuration = _fumeClamp(
      baseDuration / (cameraSpeed == 0 ? 1 : cameraSpeed),
      showOverview ? 0.12 : 0.03,
      showOverview ? 1.2 : 0.3,
    );
    // Snapshot the camera position the retarget started from (blueprint
    // retarget.fromX/Y/Scale, used by the flight bridge).
    s.bridgeFromX = s.x;
    s.bridgeFromY = s.y;
    s.bridgeFromScale = s.scale;
    s.bridgeMode = 0;
    didRetarget = true;
  }
  final d = s.retargetDuration <= 0 ? 0.09 : s.retargetDuration;
  final phase = _fumeClamp((nowSec - s.retargetStartedAt) / d, 0, 1);
  final boost = 1 - _easeOutCubic(phase);
  final bias = math.pow(boost, 0.58).toDouble();

  // Entry-focus bias blends the target toward the current position at the
  // start of a re-target so the camera eases into a new line. Not applied to
  // the overview shot (blueprint has no entryFocusPoint there).
  if (!showOverview) {
    s.focusX = focusX + (s.x - focusX) * bias * 0.35;
    s.focusY = focusY + (s.y - focusY) * bias * 0.35;
    s.focusScale = focusScale + (s.scale - focusScale) * bias * 0.2;
  } else {
    s.focusX = focusX;
    s.focusY = focusY;
    s.focusScale = focusScale;
  }

  // Did a retarget this frame: decide whether a bridge arc is warranted.
  if (didRetarget) {
    final bridgeScale = math.max(s.scale, math.max(focusScale, 0.001));
    final screenDeltaX = (focusX - s.bridgeFromX).abs() * bridgeScale;
    final screenDeltaY = (focusY - s.bridgeFromY).abs() * bridgeScale;
    final screenDist = math.sqrt(screenDeltaX * screenDeltaX +
        screenDeltaY * screenDeltaY);
    final minSide = math.max(math.min(viewportWidth, viewportHeight), 1);
    s.bridgeMode = screenDist >= minSide * 0.42 ? 1 : 0;
    s.bridgeWaypointX = focusX;
    s.bridgeWaypointY = focusY;
    s.bridgeWaypointScale = focusScale;
    s.bridgeWaypointPhase = 0.5;
    // Blueprint resolves the overview flight arc only for line->overview
    // retargets (sourceLineIndex >= 0), never for overview->line.
    if (sourceLineIndex >= 0 && overviewTarget != null) {
      final flight = fumeOverviewFlightBridge(
        fromX: s.bridgeFromX,
        fromY: s.bridgeFromY,
        fromScale: s.bridgeFromScale,
        targetX: focusX,
        targetY: focusY,
        targetScale: focusScale,
        overview: overviewTarget,
        viewportWidth: viewportWidth,
        viewportHeight: viewportHeight,
      );
      if (flight != null) {
        s.bridgeMode = 2;
        s.bridgeWaypointX = flight.waypointX;
        s.bridgeWaypointY = flight.waypointY;
        s.bridgeWaypointScale = flight.waypointScale;
        s.bridgeWaypointPhase = flight.waypointPhase;
        s.retargetDuration = math.max(
          s.retargetDuration,
          _fumeClamp(
            flight.duration / (cameraSpeed == 0 ? 1 : cameraSpeed),
            0.16,
            0.9,
          ),
        );
      }
    }
  }

  // Bridge branch: move along the arc (blueprint fumeCameraStep.ts:278-327).
  if (s.bridgeMode != 0 && phase < 1) {
    final isOverview = s.bridgeMode == 2;
    final bridgePhase = isOverview ? _easeOutCubic(phase) : _easeInOutCubic(phase);
    final bx = fumeQuadraticBezier(
        s.bridgeFromX, s.bridgeWaypointX, focusX, bridgePhase);
    final by = fumeQuadraticBezier(
        s.bridgeFromY, s.bridgeWaypointY, focusY, bridgePhase);
    final bs = fumeQuadraticBezier(
        s.bridgeFromScale, s.bridgeWaypointScale, focusScale, bridgePhase);
    final catchUp = 1 - math.exp(-step *
        (isOverview ? _fumeLerp(12.5, 22, 1 - phase) : _fumeLerp(10.5, 17.5, 1 - phase)));
    s.focusX = bx;
    s.focusY = by;
    s.focusScale = bs;
    s.x += (bx - s.x) * catchUp;
    s.y += (by - s.y) * catchUp;
    s.scale += (bs - s.scale) * catchUp;
    s.scale = _fumeClamp(s.scale, minScale, maxScale);
    s.velocityX *= 0.72;
    s.velocityY *= 0.72;
    s.velocityScale *= 0.68;
    return;
  }

  // Spring branch (blueprint fumeCameraStep.ts:328-372).
  final scaleCatch = 1 - math.exp(-step * _fumeLerp(5.4, 12.8, boost));
  s.focusScale += (focusScale - s.focusScale) * scaleCatch;

  final k = _fumeLerp(208.0, _fumeClamp(15.8 / (d * d), 260, 780), boost);
  final damping = _fumeLerp(24.0, _fumeClamp(math.sqrt(k) * 1.36, 24, 40), boost);
  final dist = (s.focusX - s.x).abs();
  final maxV = _fumeLerp(1320.0, _fumeClamp(dist / (d * 0.28), 2600, 8800), boost);

  var ax = (s.focusX - s.x) * k - s.velocityX * damping;
  s.velocityX = _fumeClamp(s.velocityX + ax * step, -maxV, maxV);
  s.x += s.velocityX * step;

  var ay = (s.focusY - s.y) * k - s.velocityY * damping;
  final maxVY = _fumeLerp(1320.0, _fumeClamp((s.focusY - s.y).abs() / (d * 0.28), 2600, 8800), boost);
  s.velocityY = _fumeClamp(s.velocityY + ay * step, -maxVY, maxVY);
  s.y += s.velocityY * step;

  final ks = _fumeLerp(54.0, 108.0, boost);
  final ds = _fumeLerp(13.5, 21.0, boost);
  final as = (s.focusScale - s.scale) * ks - s.velocityScale * ds;
  s.velocityScale = _fumeClamp(s.velocityScale + as * step, -1.6, 1.6);
  s.scale = _fumeClamp(s.scale + s.velocityScale * step, minScale, maxScale);
}

/// Wall-clock breathing drift applied to the camera focus on EVERY frame
/// (blueprint fumeCameraStep.ts:211-233 applies idle float unconditionally;
/// `normal` intensity: distance 18 / duration 7s / scaleAmplitude 0.011).
/// The blueprint's Y drift is ~3.6x the X drift (±22px vs ±6px), which is the
/// dominant source of the "up/down" motion an x-only lyric follow lacks.
/// Pure and public so the drift is unit-testable without a widget tree.
///
/// [nowSec] is the song clock in seconds: it advances only while playing and
/// jumps on seek, so a paused clock freezes the drift and a seek follows it.
/// The returned [dx]/[dy] are the world-space amounts to SUBTRACT from the
/// focus; [scaleMul] multiplies the target scale. All three are already
/// blended by [weight] (0..1) and scaled by [attenuation] (blueprint
/// overviewAttenuation = 0.36 during the overview shot, 1 otherwise).
({double dx, double dy, double scaleMul}) fumeIdleFloat({
  required double nowSec,
  required double targetScale,
  double weight = 1,
  double distance = 18,
  double duration = 7,
  double scaleAmplitude = 0.011,
  double attenuation = 1,
}) {
  if (weight <= 0) return (dx: 0, dy: 0, scaleMul: 1);
  final phase = (nowSec / duration) * 2 * math.pi;
  final screenX = math.sin(phase * 0.74 + 0.8) * distance * 0.34 * attenuation;
  final screenY = (math.sin(phase) * distance +
          math.sin(phase * 0.5 + 1.1) * distance * 0.22) *
      attenuation;
  final divisor = math.max(targetScale, 0.001);
  final rawScaleMul = 1 + math.sin(phase + 0.9) * scaleAmplitude * attenuation;
  return (
    dx: (screenX / divisor) * weight,
    dy: (screenY / divisor) * weight,
    scaleMul: 1 + (rawScaleMul - 1) * weight,
  );
}

// ---------------------------------------------------------------------------
// Painter
// ---------------------------------------------------------------------------

/// One laid-out line (shared across frames) plus the x-ranges of each VISIBLE
/// glyph, measured once from the real TextPainter when the line is built. The
/// boxes align one-to-one, in order, with the block's glyph timing list, so
/// print stamps land exactly on their glyph with no estimate/kerning drift.
class LinePaint {
  LinePaint(this.painter, this.glyphBoxes, this.glyphStart);

  final TextPainter painter;
  final List<double> glyphBoxes; // [x1, x2, x1, x2, ...] per visible glyph, relative to line left
  final int glyphStart; // global visible-glyph index of glyphBoxes[0] in the block
}

/// Persistent paint cache (lives in the widget state, survives FumePainter
/// instances). Static blocks are laid out once; only the printing block is
/// re-laid-out when its printed-glyph frontier advances by one glyph.
class FumePaintCache {
  final Map<String, List<LinePaint>> _lines = <String, List<LinePaint>>{};

  List<LinePaint> get(String key, List<LinePaint> Function() build) =>
      _lines.putIfAbsent(key, build);

  void clear() => _lines.clear();

  void retainOnly(Set<String> keys) =>
      _lines.removeWhere((k, _) => !keys.contains(k));
}

// ---------------------------------------------------------------------------
// Background geometry + painting (FumeBackground.ts:79-131, 389-536)
// ---------------------------------------------------------------------------

/// Outlined geometry only — every shape is stroked, never filled.
/// ring is an open ellipse with a gap, square a rect, cross a 12-point
/// polygon, spark a 4-point star (FumeBackground.ts buildShapePath).
Path _buildShapePath(FumeBackgroundShape shape) {
  final path = Path();
  switch (shape.kind) {
    case FumeBackgroundShapeKind.ring:
      final gapStart = shape.ringGapStart ?? -math.pi * 0.18;
      final gapSize =
          _fumeClamp(shape.ringGapSize ?? math.pi * 0.2, 0.18, math.pi * 0.6);
      path.addArc(
        Rect.fromCircle(center: Offset.zero, radius: shape.width * 0.5),
        gapStart + gapSize,
        math.pi * 2 - gapSize,
      );
      break;
    case FumeBackgroundShapeKind.square:
      final s = shape.width;
      path.addRect(Rect.fromLTWH(-s * 0.5, -s * 0.5, s, s));
      break;
    case FumeBackgroundShapeKind.cross:
      final s = shape.width;
      final arm = s * 0.3;
      path
        ..moveTo(-arm, -s * 0.5)
        ..lineTo(arm, -s * 0.5)
        ..lineTo(arm, -arm)
        ..lineTo(s * 0.5, -arm)
        ..lineTo(s * 0.5, arm)
        ..lineTo(arm, arm)
        ..lineTo(arm, s * 0.5)
        ..lineTo(-arm, s * 0.5)
        ..lineTo(-arm, arm)
        ..lineTo(-s * 0.5, arm)
        ..lineTo(-s * 0.5, -arm)
        ..lineTo(-arm, -arm)
        ..close();
      break;
    case FumeBackgroundShapeKind.spark:
      final outer = shape.width * 0.5;
      final inner = shape.width * 0.13;
      path
        ..moveTo(0, -outer)
        ..lineTo(inner, -inner)
        ..lineTo(outer, 0)
        ..lineTo(inner, inner)
        ..lineTo(0, outer)
        ..lineTo(-inner, inner)
        ..lineTo(-outer, 0)
        ..lineTo(-inner, -inner)
        ..close();
      break;
  }
  return path;
}

Color _fumeBgColor(Color color, double alpha) =>
    color.withValues(alpha: _fumeClamp(alpha, 0, 1));

  Shader _fumeBgGradient(
  FumeBackgroundShape shape,
  FoliaTheme theme,
  double opacity,
) {
  final secondary = theme.secondaryColor;
  final accent = theme.accent;
  return ui.Gradient.linear(
    Offset(-shape.width * 0.55, -shape.height * 0.28),
    Offset(shape.width * 0.55, shape.height * 0.28),
    <Color>[
      _fumeBgColor(secondary, opacity * 0.18),
      _fumeBgColor(Color.lerp(secondary, accent, 0.24)!, opacity * 0.58),
      _fumeBgColor(Color.lerp(secondary, accent, 0.62)!, opacity * 0.92),
      _fumeBgColor(accent, opacity * 0.7),
    ],
    const <double>[0, 0.28, 0.54, 1],
  );
}

/// Strokes every background shape in depth order over the caller's already
/// translated/scaled background camera transform. audioScale/boost stay at 1
/// because the target has no audio-band data stream (blueprint's undefined
/// band branch). [objectOpacityMultiplier] is tuning.backgroundObjectOpacity*2.
void _paintFumeBackground({
  required Canvas canvas,
  required FumeBackgroundScene scene,
  required FoliaTheme theme,
  required int nowMs,
  required FumeBackgroundView view,
  required double objectOpacityMultiplier,
  double parallaxStrength = 0.72,
}) {
  final resolvedMultiplier = _fumeClamp(objectOpacityMultiplier, 0, 2);
  for (final shape in scene.shapes) {
    // No audio band data in the target port → audioScale/boost are 1.
    const audioScale = 1.0;
    const audioOpacityBoost = 1.0;
    final shapeColor = shape.color == FumeBackgroundShapeColor.accent
        ? theme.accent
        : theme.secondaryColor;

    final parallax = fumeBackgroundParallaxOffset(
      view: view,
      scene: scene,
      depth: shape.depth,
      strength: parallaxStrength,
    );
    final renderedX = shape.x + parallax.dx;
    final renderedY = shape.y + parallax.dy;
    final renderedWidth = shape.width * audioScale;
    final renderedHeight = shape.height * audioScale;
    final rotation = fumeBackgroundRotationAt(shape, nowMs);

    canvas.save();
    canvas.translate(renderedX, renderedY);
    canvas.rotate(rotation);

    if (shape.kind == FumeBackgroundShapeKind.spark) {
      final path = _buildShapePath(shape);
      final opacity = _fumeClamp(
          shape.opacity * audioOpacityBoost * resolvedMultiplier, 0, 0.42);
      // shadowBlur = 10 * audioScale (audioScale = 1).
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = shape.strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = _fumeBgColor(
              shapeColor, shape.opacity * 0.75 * resolvedMultiplier)
          ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = shape.strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = _fumeBgColor(shapeColor, opacity),
      );
    } else {
      final drawn = FumeBackgroundShape(
        id: shape.id,
        kind: shape.kind,
        x: renderedX,
        y: renderedY,
        width: renderedWidth,
        height: renderedHeight,
        rotation: rotation,
        rotationSpeed: shape.rotationSpeed,
        strokeWidth: shape.strokeWidth,
        opacity: shape.opacity,
        color: shape.color,
        depth: shape.depth,
        ringGapStart: shape.ringGapStart,
        ringGapSize: shape.ringGapSize,
      );
      final opacity = _fumeClamp(
          shape.opacity * audioOpacityBoost * resolvedMultiplier, 0, 0.42);
      final baseWidth = math.max(shape.strokeWidth * 0.28, 0.14);
      final topWidth = math.max(shape.strokeWidth * 0.92, 0.78);
      final path = _buildShapePath(drawn);
      // One path, stroked twice with bottom/top gradients.
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = baseWidth
          ..strokeCap = StrokeCap.round
          ..shader = _fumeBgGradient(drawn, theme, opacity * 0.56),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = topWidth
          ..strokeCap = StrokeCap.round
          ..shader = _fumeBgGradient(drawn, theme, opacity),
      );
    }
    canvas.restore();
  }
}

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
    required this.glyphsByBlock,
    required this.paintCache,
    this.background,
    this.backgroundView,
  });

  final FumeArticle article;
  final int nowMs;
  final FumeCameraSnapshot camera;
  final Map<int, FumeLineVisual> visuals;
  final FoliaTheme theme;
  final FumeTuning tuning;
  final FoliaLyricsFontSettings font;
  final Size viewport;

  /// Decorative background layer scene + resolved camera view. Null when the
  /// stage has no background to paint; optional so existing painters stay valid.
  final FumeBackgroundScene? background;
  final FumeBackgroundView? backgroundView;

  /// Cached per-block per-word / per-glyph split (same object as the layout cache).
  final Map<int, List<SonnetWord>> wordsByBlock;
  final Map<int, List<FumeGlyphTime>> glyphsByBlock;

  /// Shared across frames so laid-out lines are reused.
  final FumePaintCache paintCache;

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

  /// Builds the laid-out, per-glyph-coloured lines for one block. Called only
  /// on a cache miss — static blocks build once, the printing block rebuilds
  /// only when its frontier crosses a glyph.
  List<LinePaint> _buildLines(
    FumeBlock block,
    FumeLineVisual visual,
    List<SonnetWord> words,
    List<String> families,
  ) {
    final baseColor = theme.primary;
    final isActive = visual.phase == FumeLinePhase.active;

    // Per-rune colour map over the whole (unwrapped) line. A word takes its
    // keyword colour; each visible rune is switched on individually at the
    // printed frontier so the emphasis colour is strictly per-glyph.
    final runeColor = List<Color>.filled(block.text.runes.length, baseColor);
    var globalRune = 0;
    var glyphIndex = 0;
    for (final w in words) {
      final rl = w.text.runes.length;
      final color = resolveFoliaWordColor(
        w.text,
        theme.wordColors,
        theme.accent,
        mode: FoliaCjkMatchMode.bidirectionalContains,
      );
      for (var i = 0; i < rl && globalRune + i < runeColor.length; i++) {
        final r = w.text.runes.elementAt(i);
        if (_isWhitespaceRune(r)) continue;
        if (glyphIndex < visual.printedRunes && isActive && w.isWordLike) {
          runeColor[globalRune + i] = color;
        }
        glyphIndex++;
      }
      globalRune += rl;
    }

    final out = <LinePaint>[];
    var lineRuneCursor = 0;
    var visibleGlyphCursor = 0; // global visible-glyph index across all lines
    for (var lineNo = 0; lineNo < block.wrappedLines.length; lineNo++) {
      final lineText = block.wrappedLines[lineNo];
      final runes = lineText.runes.toList();
      if (runes.isEmpty) {
        out.add(LinePaint(
            TextPainter(textDirection: TextDirection.ltr),
            const <double>[],
            visibleGlyphCursor));
        continue;
      }
      final n = runes.length;
      final children = <InlineSpan>[];
      for (var i = 0; i < n; i++) {
        final c =
            runeColor[(lineRuneCursor + i).clamp(0, runeColor.length - 1)];
        final glowBlur = isActive && c != baseColor
            ? (block.fontPx * 0.3 * tuning.safeGlow).roundToDouble()
            : null;
        children.add(TextSpan(
          text: String.fromCharCode(runes[i]),
          style: _textStyleFor(
            block.fontPx,
            font,
            c.withValues(alpha: c.a * visual.opacity),
            glowBlur: glowBlur,
            familiesCache: families,
          ),
        ));
      }
      final tp = TextPainter(
        text: TextSpan(children: children),
        textDirection: TextDirection.ltr,
      );
      tp.layout();

      // Stamp boxes measured ONCE from the real laid-out painter, one pair
      // per VISIBLE glyph in this line, in the same order as the glyph timing
      // list. This removes the estimate/kerning drift between the stamp and
      // the coloured glyph (fumeCanvasText.ts drawFumeLiveBlock).
      final boxes = <double>[];
      final glyphStartHere = visibleGlyphCursor;
      for (var i = 0; i < n; i++) {
        final rune = runes[i];
        if (_isWhitespaceRune(rune)) continue;
        final rects = tp.getBoxesForSelection(TextSelection(
          baseOffset: _utf16Offset(lineText, i),
          extentOffset: _utf16Offset(lineText, i + 1),
        ));
        boxes.add(rects.isEmpty ? 0.0 : rects.first.left);
        boxes.add(rects.isEmpty ? block.fontPx : rects.last.right);
        visibleGlyphCursor++;
      }
      out.add(LinePaint(tp, boxes, glyphStartHere));
      lineRuneCursor += n;
    }
    return out;
  }

  /// Per-glyph print-stamp alpha / drop offset (fumeCanvasText.ts §5.1),
  /// cheap enough to recompute each frame (no TextPainter.layout).
  ({double alpha, double drop, double width, double height}) _stamp(
    FumeGlyphTime g,
    FumeBlock block,
    FumeLineVisual visual,
    double glyphAdvance,
  ) {
    final lineDuration = math.max(block.endMs - block.startMs, 1).toDouble();
    final stamp = fumeStampPulse(
      nowMs: nowMs,
      glyph: g,
      lineDurationMs: lineDuration,
      isHero: block.isHero,
    );
    final pulse = stamp.pulse;
    final dropProgress = stamp.dropProgress;
    if (pulse <= 0.001) return (alpha: 0, drop: 0, width: 0, height: 0);
    final alpha = pulse * (block.isHero ? 0.82 : 0.72) * visual.opacity;
    final drop = block.lineHeight * (block.isHero ? 0.24 : 0.2) *
        (1 - dropProgress);
    final visualWidth = math.max(
      glyphAdvance * 0.88,
      block.fontPx * (block.isHero ? 0.56 : 0.38),
    );
    return (
      alpha: alpha,
      drop: drop,
      width: visualWidth + block.fontPx * (block.isHero ? 0.18 : 0.12),
      height: block.fontPx * (block.isHero ? 0.72 : 0.62),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scene = background;
    final bgView = backgroundView;
    if (article.blocks.isEmpty && scene == null) return;
    final cx = viewport.width / 2;
    final cy = viewport.height / 2;

    // Decorative background sits behind the foreground camera transform.
    if (scene != null && bgView != null) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(bgView.scale);
      canvas.translate(-bgView.x, -bgView.y);
      _paintFumeBackground(
        canvas: canvas,
        scene: scene,
        theme: theme,
        nowMs: nowMs,
        view: bgView,
        objectOpacityMultiplier: tuning.backgroundObjectOpacity * 2,
      );
      canvas.restore();
    }

    if (article.blocks.isEmpty) return;

    // Paper-space rectangle currently visible. Margin tightened to one line
    // height so a long article does not repaint in full every frame.
    final halfW = viewport.width / (2 * camera.scale);
    final halfH = viewport.height / (2 * camera.scale);
    final margin = 80.0;
    final viewLeft = camera.x - halfW - margin;
    final viewRight = camera.x + halfW + margin;
    final viewTop = camera.y - halfH - margin;
    final viewBottom = camera.y + halfH + margin;

    final families = _familiesFor(font);
    final baseColor = theme.primary;
    final validKeys = <String>{};

    canvas.save();
    // Camera: translate so the focus point sits at viewport centre, then zoom.
    canvas.translate(cx, cy);
    canvas.scale(camera.scale);
    canvas.translate(-camera.x, -camera.y);

    for (final block in article.blocks) {
      final visual = visuals[block.index];
      if (visual == null) continue;
      final words = wordsByBlock[block.index] ?? const <SonnetWord>[];
      final glyphs = glyphsByBlock[block.index] ?? const <FumeGlyphTime>[];

      final topLeft = Offset(block.left, block.top);
      final blockWidth = block.width;
      final blockBottom = block.top + block.height;
      // View culling: skip blocks wholly outside the visible paper rect.
      if (topLeft.dx > viewRight ||
          topLeft.dx + blockWidth < viewLeft ||
          topLeft.dy > viewBottom ||
          blockBottom < viewTop) {
        continue;
      }

      // Cache key: a static block is built once; the printing block rebuilds
      // only when the frontier crosses a glyph or its appearance changes.
      final key = '${block.index}|${visual.phase.index}|'
          '${visual.opacity.toStringAsFixed(3)}|${visual.printedRunes}|'
          '${theme.hashCode}|${tuning.hashCode}|${font.hashCode}|'
          '${tuning.hidePrintSymbols}';
      validKeys.add(key);
      final linePaints = paintCache.get(key, () {
        final built = _buildLines(block, visual, words, families);
        return built;
      });

      for (var lineNo = 0;
          lineNo < block.wrappedLines.length && lineNo < linePaints.length;
          lineNo++) {
        final y = block.top + lineNo * block.lineHeight;
        final linePaint = linePaints[lineNo];

        // Per-glyph print stamp: each visible glyph is positioned from the
        // SAME laid-out painter that draws its coloured copy (measured x, no
        // estimate), with a drop+fade animation from that glyph's own timing.
        if (!tuning.hidePrintSymbols && visual.isPrinting) {
          final boxCount = linePaint.glyphBoxes.length ~/ 2;
          for (var b = 0; b < boxCount; b++) {
            final glyphNo = linePaint.glyphStart + b;
            if (glyphNo >= glyphs.length || glyphNo >= visual.printedRunes) {
              break;
            }
            final g = glyphs[glyphNo];
            final x1 = linePaint.glyphBoxes[b * 2];
            final x2 = linePaint.glyphBoxes[b * 2 + 1];
            final glyphAdvance = math.max(1.0, x2 - x1);
            final st = _stamp(g, block, visual, glyphAdvance);
            if (st.alpha > 0.001) {
              final rect = Rect.fromLTWH(
                topLeft.dx + x1 + glyphAdvance * 0.5 - st.width * 0.5,
                y - block.fontPx * 0.38 - st.drop + st.height * 0.5,
                math.max(2.0, st.width),
                st.height,
              );
              // Blur quantised (roundShadowBlur) so the glyph raster is reused.
              final blur = ((8 + block.fontPx * 0.24) *
                      st.alpha *
                      tuning.safeGlow)
                  .roundToDouble();
              final color = baseColor.withValues(alpha: st.alpha * 0.56);
              canvas.drawRect(
                rect,
                Paint()
                  ..color = color.withValues(alpha: st.alpha * 0.6)
                  ..maskFilter = blur > 0
                      ? ui.MaskFilter.blur(ui.BlurStyle.normal, blur)
                      : null,
              );
            }
          }
        }

        linePaint.painter.paint(canvas, Offset(topLeft.dx, y));
      }
    }
    paintCache.retainOnly(validKeys);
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
      old.theme != theme ||
      old.viewport != viewport ||
      old.background != background ||
      old.backgroundView != backgroundView;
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

  FumeLayout? _layout;
  FumePaintCache _paintCache = FumePaintCache();
  Size _viewport = Size.zero;

  /// Cached decorative-background scene, rebuilt only when its inputs change
  /// (viewport / article paper size / theme seed).
  FumeBackgroundScene? _backgroundScene;
  String? _backgroundSceneKey;

  final FumeCameraState _camera = FumeCameraState();
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
      _lastTick = elapsed;
      _advanceCamera(dt);
      if (mounted) setState(() {});
    });
    _ticker.start();
  }

  @override
  void didUpdateWidget(covariant FumeStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The article layout bakes in lyrics + tuning + font; drop the caches
    // when any of them changes so the next frame lays out with the new inputs.
    if (!identical(oldWidget.stage.lyrics, widget.stage.lyrics) ||
        oldWidget.stage.fumeTuning != widget.stage.fumeTuning ||
        oldWidget.stage.lyricsFont != widget.stage.lyricsFont) {
      _layout = null;
      _camera.initialized = false;
      _paintCache = FumePaintCache();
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

  /// Cheap time-dependent resolve for every block, reused by build and camera.
  Map<int, FumeLineVisual> _computeVisuals(
    int nowMs,
    FumeLayout layout,
  ) {
    final lyrics = layout.lyrics;
    final visuals = <int, FumeLineVisual>{};
    for (final block in layout.article.blocks) {
      if (block.index >= lyrics.lines.length) continue;
      visuals[block.index] = resolveFumeLineVisual(
        line: lyrics.lines[block.index],
        index: block.index,
        nowMs: nowMs,
        isHero: block.isHero,
        tuning: layout.tuning,
        lyrics: lyrics,
        words: layout.wordsByBlock[block.index],
        glyphs: layout.glyphsByBlock[block.index],
      );
    }
    return visuals;
  }

  void _advanceCamera(double dt) {
    final layout = _layout;
    if (layout == null || layout.article.blocks.isEmpty || _viewport == Size.zero) {
      return;
    }
    final nowMs = _effectiveNowMs();
    final lyrics = layout.lyrics;
    final idx = lyrics.lines.isEmpty
        ? 0
        : lyrics.activeIndex(Duration(milliseconds: nowMs));
    final visuals = _computeVisuals(nowMs, layout);
    final visual = visuals[idx];
    final mode = layout.tuning.cameraTrackingMode;
    final article = layout.article;
    final overviewAt = fumeOverviewStartMs(lyrics);
    final showOverview = nowMs >= overviewAt;
    // The blueprint always computes the overview framing — it doubles as the
    // waypoint for long-distance line->line flight bridges, not just the
    // end-of-song shot (VisualizerFume.tsx:257-260, fumeCameraStep.ts:249).
    final overviewCam = article.blocks.isEmpty
        ? null
        : fumeOverviewCamera(
            article,
            viewportWidth: _viewport.width,
            viewportHeight: _viewport.height,
          );

    // Focus target: the overview shot frames the whole article; otherwise the
    // per-line follow (which already tracks wrapped lines on both x and y).
    final Offset focus;
    final double targetScale;
    if (showOverview && overviewCam != null) {
      focus = Offset(overviewCam.x, overviewCam.y);
      targetScale = overviewCam.scale;
    } else {
      focus = fumeFocusPoint(
        article,
        idx,
        nowMs,
        lyrics,
        visual: visual,
        mode: mode,
      );
      targetScale = fumeCameraScale(
        article,
        idx,
        viewportWidth: _viewport.width,
        viewportHeight: _viewport.height,
      );
    }

    // Idle float: the blueprint applies wall-clock breathing on EVERY frame —
    // including while a line is printing — and its Y drift (~±22px) dominates
    // X (~±6px). This is the up/down motion the old printing gate killed.
    // Only the overview shot attenuates it to 0.36.
    final float = fumeIdleFloat(
      nowSec: nowMs / 1000,
      targetScale: targetScale,
      weight: _camera.floatWeight,
      attenuation: showOverview ? 0.36 : 1.0,
    );
    stepFumeCamera(
      _camera,
      focusX: focus.dx - float.dx,
      focusY: focus.dy - float.dy,
      focusScale: targetScale * float.scaleMul,
      dt: dt,
      nowSec: DateTime.now().millisecondsSinceEpoch / 1000,
      sourceLineIndex: showOverview ? -2 : idx,
      cameraSpeed: layout.tuning.safeCameraSpeed,
      overviewTarget: overviewCam,
      viewportWidth: _viewport.width,
      viewportHeight: _viewport.height,
      showOverview: showOverview,
    );
  }

  /// Lays out the whole article + word/glyph split ONCE per (viewport, lyrics,
  /// tuning, font) and reuses it on every ticker frame. Only the cheap,
  /// time-dependent resolve and the camera spring run per frame.
  FumeLayout _layoutFor(
    Size viewport,
    KaraokeLyrics lyrics,
    FumeTuning tuning,
    FoliaLyricsFontSettings font,
  ) {
    final cached = _layout;
    if (cached != null && cached.matches(viewport, lyrics, tuning, font)) {
      return cached;
    }
    final article = buildFumeArticle(
      lyrics,
      viewportWidth: viewport.width,
      viewportHeight: viewport.height,
      tuning: tuning,
      font: font,
    );
    final wordsByBlock = <int, List<SonnetWord>>{};
    final glyphsByBlock = <int, List<FumeGlyphTime>>{};
    for (final block in article.blocks) {
      if (block.index < lyrics.lines.length) {
        final words = sonnetWordsForLine(
          lyrics.lines[block.index],
          limitMs: lyrics.lines[block.index].endMs,
        );
        wordsByBlock[block.index] = words;
        glyphsByBlock[block.index] = _buildGlyphTimings(words);
      }
    }
    final layout = FumeLayout(
      viewport: viewport,
      lyrics: lyrics,
      tuning: tuning,
      font: font,
      article: article,
      wordsByBlock: wordsByBlock,
      glyphsByBlock: glyphsByBlock,
    );
    _layout = layout;
    _paintCache = FumePaintCache();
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
        final font = widget.stage.lyricsFont;
        final layout = _layoutFor(viewport, lyrics, tuning, font);
        final article = layout.article;
        final visuals = _computeVisuals(nowMs, layout);

        // Decorative background scene is stable across frames; rebuild only
        // when viewport, paper size or theme seed change.
        final bgKey = '${viewport.width.toInt()}x${viewport.height.toInt()}|'
            '${article.paperWidth.toInt()}x${article.paperHeight.toInt()}|'
            '${theme.name}';
        if (_backgroundSceneKey != bgKey || _backgroundScene == null) {
          _backgroundScene = buildFumeBackgroundScene(
            viewport: viewport,
            world: Size(
              math.max(article.paperWidth, viewport.width * 1.8),
              math.max(article.paperHeight, viewport.height * 1.8),
            ),
            seed: theme.name,
          );
          _backgroundSceneKey = bgKey;
        }
        final backgroundScene = _backgroundScene;
        final backgroundView = backgroundScene == null
            ? null
            : resolveFumeBackgroundView(
                scene: backgroundScene,
                camera: FumeCameraSnapshot(
                  x: _camera.x,
                  y: _camera.y,
                  scale: _camera.scale,
                ),
                viewport: viewport,
              );

        return CustomPaint(
          painter: FumePainter(
            article: article,
            nowMs: nowMs,
            camera: FumeCameraSnapshot(
              x: _camera.x,
              y: _camera.y,
              scale: _camera.scale,
            ),
            visuals: visuals,
            theme: theme,
            tuning: tuning,
            font: font,
            viewport: viewport,
            wordsByBlock: layout.wordsByBlock,
            glyphsByBlock: layout.glyphsByBlock,
            paintCache: _paintCache,
            background: backgroundScene,
            backgroundView: backgroundView,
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

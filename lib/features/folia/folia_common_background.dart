import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';

/// Folia's built-in "common" (通用) background, ported from
/// src/components/visualizer/backgrounds/common/ (entry.tsx,
/// GeometricBackground.tsx, GeometricBackground.css,
/// CommonBackgroundSettingsCard.tsx, FluidBackground.tsx).
///
/// Layers, in order (all full-screen, like the blueprint):
/// 1. Cover-colour fluid layer (only when useCoverColorBg is on):
///    the cover, blurred and zoomed 1.2×, under a diagonal
///    primary → transparent → secondary gradient at 0.4 with an
///    overlay blend (blueprint FluidBackground: the cover is baked
///    blurred 40px at 1.5× zoom, then shown at 1.2× scale).
///    No cover: the gradient alone.
/// 2. Base colour at opacity 1, or at the stored opacity while the
///    fluid layer is on (blueprint entry.tsx: the base div's opacity
///    is `useCoverColorBg ? opacity : 1`) — the lower the opacity,
///    the more cover shows through.
/// 3. Geometric layer: 15 drifting shapes + 20 rising particles,
///    pulsing gently with the audio bands, over a vignette.
///
/// Defaults, verified against the blueprint (entry.tsx +
/// CommonBackgroundSettingsCard.tsx + resetSettings):
/// useCoverColorBg = false, opacity = 0.75, disableVignette = false,
/// disableGeometricBackground = false.
///
/// What is common's own layer vs the sonnet style's MG decor: the
/// geometric shapes / particles / vignette below are common's. The
/// sonnet MG layer (guides, HUD, frames) is the style's own and is
/// already ported in sonnet_mg.dart — it is NOT redrawn here.
///
/// Performance: the fluid layer is a static blurred image per cover,
/// isolated in a RepaintBoundary so the 10Hz geometric repaints do
/// not re-raster it; no per-frame saveLayer anywhere (plain
/// fills/strokes in one CustomPaint, no blur, no ImageFilter in the
/// geometric layer itself). The drift itself is a pure function of
/// elapsed time, so nothing is allocated per frame.
FoliaStageBackground commonStageBackground() => FoliaStageBackground(
  id: 'common',
  label: '通用',
  builder: (context, stage) => FoliaCommonBackground(
    theme: stage.theme,
    seed: stage.songId,
    analysis: stage.analysis,
    playingNow: stage.playingNow,
    // 通用背景开关接舞台 context 里的当前设置（舞台页从
    // foliaCommonBackgroundProvider 传入）。
    disableGeometricBackground:
        stage.commonBackground.disableGeometricBackground,
    disableVignette: stage.commonBackground.disableVignette,
    useCoverColorBg: stage.commonBackground.useCoverColorBg,
    opacity: stage.commonBackground.opacity,
    coverImage: stage.coverImage,
  ),
);

/// The common background: brightness-resolved base + geometric layer
/// + vignette. Opaque: it covers the player page's background
/// (the KTV photo) when used as the folia stage's bottom layer.
class FoliaCommonBackground extends StatelessWidget {
  const FoliaCommonBackground({
    super.key,
    required this.theme,
    required this.seed,
    required this.analysis,
    required this.playingNow,
    this.disableGeometricBackground = false,
    this.disableVignette = false,
    this.useCoverColorBg = false,
    this.opacity = 0.75,
    this.coverImage,
  });

  /// Brightness-resolved base colour (blueprint theme.backgroundColor,
  /// resolved by FoliaTheme.resolveForBrightness).
  final FoliaTheme theme;

  /// Song id: the geometric layout is derived from it alone, so the
  /// same song always gets the same shapes (blueprint: seed).
  final String seed;

  /// Audio analysis frames, for the shapes' band-reactive scale.
  final Stream<AudioAnalysisFrame> analysis;

  /// Whether playback is running: pausing holds the drift loops
  /// where they are (blueprint: .geometric-paused).
  final bool Function() playingNow;

  /// Blueprint common.disableGeometricBackground (default false:
  /// the shapes are on).
  final bool disableGeometricBackground;

  /// Blueprint common.disableVignette (default false: the vignette
  /// is on).
  final bool disableVignette;

  /// Blueprint common.useCoverColorBg (default false: the fluid
  /// layer is off).
  final bool useCoverColorBg;

  /// Blueprint common.opacity 0–1: the base colour's opacity while
  /// the fluid layer is on (1 while it is off). Lower = more cover
  /// shows through.
  final double opacity;

  /// Current song's cover image for the fluid layer; null when the
  /// song has no cover (the gradient still draws).
  final ImageProvider<Object>? coverImage;

  @override
  Widget build(BuildContext context) {
    // Base colour: opaque while the fluid layer is off, at the
    // stored opacity while it is on (blueprint entry.tsx).
    final base = Container(color: theme.background);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (useCoverColorBg)
          FoliaCoverFluidLayer(
            coverImage: coverImage,
            primary: theme.primary,
            secondary: theme.secondaryColor,
          ),
        if (useCoverColorBg)
          Opacity(opacity: opacity, child: base)
        else
          base,
        if (!disableGeometricBackground)
          FoliaGeometricBackground(
            seed: seed,
            analysis: analysis,
            playingNow: playingNow,
            // Blueprint GeometricBackground: shape faces use the
            // theme's secondary colour, particles the accent. Our
            // theme carries a single saturated cover colour, so it
            // serves both roles.
            shapeColor: theme.accent,
            particleColor: theme.accent,
          ),
        if (!disableVignette) const FoliaVignette(),
      ],
    );
  }
}

/// The cover-colour fluid layer (blueprint FluidBackground):
/// blurred cover at 1.2× scale under a diagonal gradient
/// (primary → transparent → secondary) at 0.4 alpha with an
/// overlay blend. No cover: the gradient alone, at 0.4 alpha over
/// the base colour (blueprint draws the same gradient div when the
/// cover failed to load).
///
/// The blur is static per cover, so the whole layer sits in a
/// RepaintBoundary: the geometric layer's 10Hz repaints do not
/// re-raster it.
class FoliaCoverFluidLayer extends StatelessWidget {
  const FoliaCoverFluidLayer({
    super.key,
    required this.coverImage,
    required this.primary,
    required this.secondary,
  });

  final ImageProvider<Object>? coverImage;

  /// Blueprint theme.primaryColor.
  final Color primary;

  /// Blueprint theme.secondaryColor.
  final Color secondary;

  /// Blueprint gradient: linear-gradient(to bottom right, primary,
  /// transparent, secondary) — each half keeps its own colour and
  /// only its alpha falls to 0 at the middle.
  LinearGradient get _overlayGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Colors.transparent, Colors.transparent, secondary],
    stops: const [0.0, 0.5, 0.5, 1.0],
  );

  @override
  Widget build(BuildContext context) {
    final cover = coverImage;
    if (cover == null) {
      // No cover: gradient alone, src-over at the blueprint's 0.4.
      return Opacity(
        opacity: 0.4,
        child: Container(decoration: BoxDecoration(gradient: _overlayGradient)),
      );
    }
    // Blurred cover (sigma 20 ≈ the blueprint's 40px bake on a
    // small canvas) at 1.2×, with the gradient overlaid in overlay
    // blend at 0.4 alpha (baked into the gradient's solid stops).
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        primary.withValues(alpha: 0.4),
        Colors.transparent,
        Colors.transparent,
        secondary.withValues(alpha: 0.4),
      ],
      stops: const [0.0, 0.5, 0.5, 1.0],
    );
    return RepaintBoundary(
      child: ShaderMask(
        shaderCallback: (bounds) => gradient.createShader(bounds),
        blendMode: BlendMode.overlay,
        child: Transform.scale(
          scale: 1.2,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Image(
              image: cover,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      ),
    );
  }
}

/// Vignette: radial gradient, transparent in the middle, black 60%
/// at the corners (blueprint GeometricBackground.tsx:112-119:
/// `radial-gradient(circle, transparent 40%, rgba(0,0,0,0.6) 100%)`).
/// CSS `radial-gradient(circle, ...)` defaults to `farthest-corner`,
/// so the gradient line reaches the screen corners and its 40% stop
/// sits far outside the visible area — no hard circle. Flutter's
/// [RadialGradient.radius] is a fraction of the box's shortest side,
/// so convert farthest-corner distance to that unit; a fixed small
/// radius would pull the black ring into view as a visible circle.
class FoliaVignette extends StatelessWidget {
  const FoliaVignette({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final shortest = w < h ? w : h;
        final farthestCorner = math.sqrt(w * w + h * h) / 2;
        final radius = shortest > 0 ? farthestCorner / shortest : 1.0;
        // Blueprint (GeometricBackground.tsx:112-119) is a smooth CSS
        // radial-gradient(`transparent 40%, rgba(0,0,0,0.6) 100%`),
        // which the browser dithers. A plain 2-stop Flutter
        // RadialGradient has a slope discontinuity at the 40% stop: on
        // 8-bit screens it quantises into a visible hairline ring at
        // 0.4 * radius (exactly the "fixed circle" users saw). Keep the
        // blueprint's farthest-corner radius, 40% start and 0.6 end
        // alpha, but ease alpha in with a smoothstep curve whose slope
        // starts at zero, so no iso-line ring is drawn.
        const steps = 32;
        final colors = List<Color>.generate(steps + 1, (i) {
          final t = i / steps;
          final eased = t * t * (3 - 2 * t);
          return Color.fromARGB((eased * 0x99).round(), 0, 0, 0);
        });
        final stops = List<double>.generate(
          steps + 1,
          (i) => 0.4 + 0.6 * (i / steps),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: radius,
                  colors: colors,
                  stops: stops,
                ),
              ),
            ),
            // Dither: the smoothstep ramp above still quantises into
            // concentric bands on 8-bit screens (the gradient runs from
            // transparent to 60% black over 1000+ px, so each 1/255 step
            // spans several px). Browsers dither CSS gradients; Flutter
            // does not. A 128×128 deterministic noise tile (fixed seed,
            // generated once, cached) tiled over the vignette at ~4%
            // breaks the bands without visible grain. The tile is baked
            // black/white at alpha 10/255; the layer is static, so a
            // RepaintBoundary rasterises it once.
            const RepaintBoundary(
              child: CustomPaint(painter: _VignetteDitherPainter()),
            ),
          ],
        );
      },
    );
  }
}

/// Deterministic 128×128 grayscale noise tile for vignette dithering,
/// generated once (fixed seed: identical pixels every run, no flicker)
/// and cached for the app's lifetime.
ui.Image? _vignetteDitherTile;

ui.Image _vignetteDitherTileImage() {
  final cached = _vignetteDitherTile;
  if (cached != null) return cached;
  const size = 128;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final random = math.Random(0xD17E12);
  final paint = ui.Paint();
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      // Random black or white pixel, alpha 10/255 (~4%): just enough
      // to break 8-bit banding, far below visible grain.
      paint.color = random.nextBool()
          ? const Color.fromARGB(10, 255, 255, 255)
          : const Color.fromARGB(10, 0, 0, 0);
      canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
    }
  }
  final image = recorder.endRecording().toImageSync(size, size);
  _vignetteDitherTile = image;
  return image;
}

/// Tiles the dither noise over the vignette. Static (no inputs), so
/// `shouldRepaint` is false and the RepaintBoundary above caches it.
class _VignetteDitherPainter extends CustomPainter {
  const _VignetteDitherPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = ImageShader(
        _vignetteDitherTileImage(),
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// One drifting shape (blueprint GeometricBackground.tsx).
class FoliaGeometricShape {
  const FoliaGeometricShape({
    required this.type,
    required this.xPercent,
    required this.yPercent,
    required this.size,
    required this.durationMs,
    required this.delayMs,
    required this.opacity,
    required this.reverse,
    required this.filled,
    required this.rotationDegrees,
  });

  final FoliaGeometricShapeType type;

  /// Position as a share of the canvas (blueprint initialX/Y %).
  final double xPercent;
  final double yPercent;

  /// Edge length in logical pixels (blueprint 40–140).
  final double size;

  /// Drift loop length (blueprint 30–60s).
  final int durationMs;

  /// Loop phase offset (blueprint delay 0–5s).
  final int delayMs;

  /// Face opacity (blueprint 0.11–0.19).
  final double opacity;

  /// Drift direction (blueprint --geometric-dir ±1).
  final bool reverse;

  /// Filled face vs 1px stroke (blueprint: 30% filled; only
  /// circle/square can be stroked).
  final bool filled;

  /// Starting rotation in degrees (blueprint 0–360).
  final double rotationDegrees;
}

enum FoliaGeometricShapeType { circle, square, triangle, cross }

/// One rising particle (blueprint GeometricBackground.tsx).
class FoliaGeometricParticle {
  const FoliaGeometricParticle({
    required this.size,
    required this.leftPercent,
    required this.topPercent,
    required this.opacity,
    required this.durationMs,
    required this.delayMs,
  });

  /// Diameter in logical pixels (blueprint 1–5).
  final double size;
  final double leftPercent;
  final double topPercent;

  /// Peak opacity (blueprint 0–0.3).
  final double opacity;

  /// Rise loop length (blueprint 15–35s).
  final int durationMs;

  /// Loop phase offset (blueprint delay 0–10s).
  final int delayMs;
}

/// 15 shapes, laid out from the seed alone (blueprint: useMemo on
/// seed; icon slots are skipped — our theme has no lyric icons, so
/// every shape shows its face, as the blueprint does with no icons).
List<FoliaGeometricShape> foliaGeometricShapes(String seed) {
  const types = FoliaGeometricShapeType.values;
  final random = _SeededRandom(_fnv1a(seed));
  return List.generate(15, (_) {
    return FoliaGeometricShape(
      type: types[(random.nextDouble() * types.length).floor()],
      xPercent: random.nextDouble() * 100,
      yPercent: random.nextDouble() * 100,
      size: 40 + random.nextDouble() * 100,
      durationMs: 30000 + (random.nextDouble() * 30000).round(),
      delayMs: (random.nextDouble() * 5000).round(),
      opacity: 0.11 + random.nextDouble() * 0.08,
      reverse: random.nextDouble() > 0.5,
      filled: random.nextDouble() < 0.3,
      rotationDegrees: random.nextDouble() * 360,
    );
  });
}

/// 20 particles, laid out from the seed alone (blueprint: useMemo
/// on seed).
List<FoliaGeometricParticle> foliaGeometricParticles(String seed) {
  final random = _SeededRandom(_fnv1a('particles:$seed'));
  return List.generate(20, (_) {
    return FoliaGeometricParticle(
      size: random.nextDouble() * 4 + 1,
      leftPercent: random.nextDouble() * 100,
      topPercent: random.nextDouble() * 100,
      opacity: random.nextDouble() * 0.3,
      durationMs: 15000 + (random.nextDouble() * 20000).round(),
      delayMs: (random.nextDouble() * 10000).round(),
    );
  });
}

/// The geometric layer: drifting shapes + rising particles. Repaints
/// at most ~10Hz on a timer (the drift is a pure function of
/// elapsed time) and picks up the latest audio bands at that same
/// cadence — no per-frame work.
class FoliaGeometricBackground extends StatefulWidget {
  const FoliaGeometricBackground({
    super.key,
    required this.seed,
    required this.analysis,
    required this.playingNow,
    required this.shapeColor,
    required this.particleColor,
  });

  final String seed;
  final Stream<AudioAnalysisFrame> analysis;
  final bool Function() playingNow;
  final Color shapeColor;
  final Color particleColor;

  @override
  State<FoliaGeometricBackground> createState() =>
      _FoliaGeometricBackgroundState();
}

class _FoliaGeometricBackgroundState
    extends State<FoliaGeometricBackground> {
  late List<FoliaGeometricShape> _shapes;
  late List<FoliaGeometricParticle> _particles;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioBands _bands = const AudioBands.zero();
  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _shapes = foliaGeometricShapes(widget.seed);
    _particles = foliaGeometricParticles(widget.seed);
    _analysisSub = widget.analysis.listen((frame) {
      _bands = frame.bands;
    });
    // ~10Hz repaint: the drift moves ~1px/s, so this is smooth
    // enough and keeps the layer cheap.
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      if (!widget.playingNow()) return;
      _elapsedMs += 100;
      setState(() {});
    });
  }

  @override
  void didUpdateWidget(FoliaGeometricBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed) {
      _shapes = foliaGeometricShapes(widget.seed);
      _particles = foliaGeometricParticles(widget.seed);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_analysisSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: FoliaGeometricPainter(
        shapes: _shapes,
        particles: _particles,
        elapsedMs: _elapsedMs,
        bands: _bands,
        shapeColor: widget.shapeColor,
        particleColor: widget.particleColor,
      ),
    );
  }
}

/// Draws the geometric shapes + particles. Pure functions of
/// (elapsedMs, bands): no allocations beyond the paths per paint.
class FoliaGeometricPainter extends CustomPainter {
  FoliaGeometricPainter({
    required this.shapes,
    required this.particles,
    required this.elapsedMs,
    required this.bands,
    required this.shapeColor,
    required this.particleColor,
  });

  final List<FoliaGeometricShape> shapes;
  final List<FoliaGeometricParticle> particles;
  final int elapsedMs;
  final AudioBands bands;
  final Color shapeColor;
  final Color particleColor;

  /// Audio-reactive scale: the blueprint maps its band value
  /// [10, 200] to [0.95, 1.45]; our bands are normalised 0–1, so
  /// the same span is 0.95 + band * 0.5. Circle reads bass, square
  /// low-mid, triangle mid, cross treble.
  @visibleForTesting
  static double shapeScaleFor(FoliaGeometricShapeType type, AudioBands b) {
    final band = switch (type) {
      FoliaGeometricShapeType.circle => b.bass,
      FoliaGeometricShapeType.square => b.lowMid,
      FoliaGeometricShapeType.triangle => b.mid,
      FoliaGeometricShapeType.cross => b.treble,
    };
    return 0.95 + band.clamp(0.0, 1.0) * 0.5;
  }

  /// Drift loop phase: (elapsed + delay) / duration, wrapped to
  /// [0, 1). The blueprint's CSS loop is linear with a delay that
  /// shows the loop's first frame, i.e. it starts partway through.
  double _phase(int durationMs, int delayMs) {
    final total = elapsedMs + delayMs;
    return (total % durationMs) / durationMs;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final shape in shapes) {
      _paintShape(canvas, size, shape);
    }
    for (final particle in particles) {
      _paintParticle(canvas, size, particle);
    }
  }

  void _paintShape(Canvas canvas, Size size, FoliaGeometricShape shape) {
    final phase = _phase(shape.durationMs, shape.delayMs);
    final dir = shape.reverse ? -1.0 : 1.0;
    // Blueprint geometric-drift keyframes: 0% translate(-15, +30)
    // rotate(r); 50% translate(+15, -30) rotate(r+180); 100% back
    // to 0%. A triangle wave in both translation and rotation.
    final t = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    final dx = (-15 + 30 * t) * dir;
    final dy = (30 - 60 * t) * dir;
    final rotation =
        (shape.rotationDegrees + 360 * phase) * math.pi / 180;
    final scale = shapeScaleFor(shape.type, bands);

    final cx = shape.xPercent / 100 * size.width + dx;
    final cy = shape.yPercent / 100 * size.height + dy;
    final half = shape.size / 2 * scale;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(rotation);
    final isCircleOrSquare =
        shape.type == FoliaGeometricShapeType.circle ||
        shape.type == FoliaGeometricShapeType.square;
    final stroked = isCircleOrSquare && !shape.filled;
    final paint = Paint()
      ..color = shapeColor.withValues(alpha: shape.opacity)
      ..style = stroked ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = 1;
    switch (shape.type) {
      case FoliaGeometricShapeType.circle:
        canvas.drawCircle(Offset.zero, half, paint);
      case FoliaGeometricShapeType.square:
        canvas.drawRect(Rect.fromCenter(
          center: Offset.zero,
          width: half * 2,
          height: half * 2,
        ), paint);
      case FoliaGeometricShapeType.triangle:
        canvas.drawPath(
          Path()
            ..moveTo(0, -half)
            ..lineTo(-half, half)
            ..lineTo(half, half)
            ..close(),
          paint,
        );
      case FoliaGeometricShapeType.cross:
        canvas.drawPath(_crossPath(half), paint);
    }
    canvas.restore();
  }

  Path _crossPath(double half) {
    // Blueprint cross clip-path, as fractions of the box:
    // polygon(20% 0%, 0% 20%, 30% 50%, 0% 80%, 20% 100%, 50% 70%,
    // 80% 100%, 100% 80%, 70% 50%, 100% 20%, 80% 0%, 50% 30%).
    const points = [
      (0.2, 0.0),
      (0.0, 0.2),
      (0.3, 0.5),
      (0.0, 0.8),
      (0.2, 1.0),
      (0.5, 0.7),
      (0.8, 1.0),
      (1.0, 0.8),
      (0.7, 0.5),
      (1.0, 0.2),
      (0.8, 0.0),
      (0.5, 0.3),
    ];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = (points[i].$1 * 2 - 1) * half;
      final y = (points[i].$2 * 2 - 1) * half;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  void _paintParticle(
    Canvas canvas,
    Size size,
    FoliaGeometricParticle particle,
  ) {
    final phase = _phase(particle.durationMs, particle.delayMs);
    // Blueprint geometric-rise: 0% translateY(0) opacity 0;
    // 50% opacity peak; 100% translateY(-100px) opacity 0.
    final dy = -100 * phase;
    final opacity =
        particle.opacity * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
    if (opacity <= 0.001) return;
    final paint = Paint()
      ..color = particleColor.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(
        particle.leftPercent / 100 * size.width,
        particle.topPercent / 100 * size.height + dy,
      ),
      particle.size / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(FoliaGeometricPainter oldDelegate) {
    return oldDelegate.elapsedMs != elapsedMs ||
        oldDelegate.bands != bands ||
        !identical(oldDelegate.shapes, shapes) ||
        !identical(oldDelegate.particles, particles) ||
        oldDelegate.shapeColor != shapeColor ||
        oldDelegate.particleColor != particleColor;
  }
}

/// FNV-1a 32-bit hash (same as the storyboard compiler's seed).
int _fnv1a(String input) {
  var hash = 0x811c9dc5;
  for (var i = 0; i < input.length; i++) {
    hash ^= input.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

/// Mulberry32: small deterministic PRNG for the seeded layout.
class _SeededRandom {
  _SeededRandom(int seed) : _state = seed & 0xFFFFFFFF;

  int _state;

  double nextDouble() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var z = _state;
    z = ((z ^ (z >> 15)) * (z | 1)) & 0xFFFFFFFF;
    z ^= z + (((z ^ (z >> 7)) * (z | 61)) & 0xFFFFFFFF);
    return ((z ^ (z >> 14)) & 0xFFFFFFFF) / 4294967296.0;
  }
}

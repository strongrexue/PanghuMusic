import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';

/// Folia latent (隐现) background. Blueprint:
/// src/components/visualizer/backgrounds/latent/LatentBackground.tsx —
/// a full-screen mesh-gradient canvas plus a 4x4 warp-dithering canvas
/// in soft-light blend, closed by a 0.35 theme-background wash.
/// Defaults from src/types.ts:1371-1386 (displayMode both,
/// colorSource cover-theme, overlay 0.35, mesh 0.3 / distortion 0.8 /
/// swirl 0.1, dithering 0.1 / size 2.5 / opacity 0.55).
///
/// Flutter note: ui.FragmentProgram is a fragment-only GLSL ES 100 subset;
/// the paper-design uniforms are ported into two .frag programs and the
/// colours are transported as flattened float arrays (uColors[10]).
FoliaStageBackground latentStageBackground() => FoliaStageBackground(
  id: 'latent',
  label: '隐现',
  builder: (context, stage) => FoliaLatentBackground(stage: stage),
);

class FoliaLatentBackground extends StatefulWidget {
  const FoliaLatentBackground({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<FoliaLatentBackground> createState() => _FoliaLatentBackgroundState();
}

class _FoliaLatentBackgroundState extends State<FoliaLatentBackground>
    with SingleTickerProviderStateMixin {
  static const double kMeshSpeed = 0.3;
  static const double kMeshAudioSpeed = 2.0;
  static const double kMeshDistortion = 0.8;
  static const double kMeshSwirl = 0.1;
  static const double kDitherSpeed = 0.1;
  static const double kDitherAudioSpeed = 1.2;
  static const double kDitherSize = 2.5;
  static const double kDitherOpacity = 0.55;
  static const double kOverlayOpacity = 0.35;

  ui.FragmentProgram? _meshProgram;
  ui.FragmentProgram? _ditherProgram;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  Ticker? _ticker;
  AudioAnalysisFrame? _latestFrame;
  List<Color> _swatches = const <Color>[];
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  int _coverGeneration = 0;
  double _audioAmount = 0;
  double _previousEnergy = 0;
  double _onsetPulse = 0;
  DateTime? _lastTick;
  double _lastElapsed = 0;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
    _resolveCover();
    _analysisSub = widget.stage.analysis.listen(
      (frame) => _latestFrame = frame,
      onError: (_) {},
    );
    _ticker = createTicker(_onTick);
    if (_shouldAnimate) _ticker!.start();
  }

  bool get _shouldAnimate => widget.stage.playingNow();

  Future<void> _loadPrograms() async {
    final results = await Future.wait(<Future<ui.FragmentProgram?>>[
      _safeLoad('shaders/latent_mesh_gradient.frag'),
      _safeLoad('shaders/latent_dithering.frag'),
    ]);
    if (!mounted) return;
    setState(() {
      _meshProgram = results[0];
      _ditherProgram = results[1];
    });
  }

  Future<ui.FragmentProgram?> _safeLoad(String asset) async {
    try {
      return await ui.FragmentProgram.fromAsset(asset);
    } catch (_) {
      // Fragment shaders are unavailable on some backends; the static
      // theme-colour base below remains a valid background.
      return null;
    }
  }

  void _resolveCover() {
    final provider = widget.stage.coverImage;
    if (provider == null) {
      _releaseCover();
      if (mounted) setState(() => _swatches = const <Color>[]);
      return;
    }
    _releaseCover();
    final generation = _coverGeneration;
    final listener = ImageStreamListener((info, synchronousCall) {
      if (!mounted) {
        return;
      }
      // Clone the cache-owned image so this widget owns a handle it can
      // dispose once the asynchronous RGBA read is complete.
      final ownedImage = info.image.clone();
      _sampleCoverColors(ownedImage).then((swatches) {
        if (!mounted || generation != _coverGeneration) return;
        setState(() => _swatches = swatches);
      }, onError: (_) {}).whenComplete(ownedImage.dispose);
    });
    _imageListener = listener;
    _imageStream = provider.resolve(ImageConfiguration.empty);
    _imageStream!.addListener(listener);
  }

  void _releaseCover() {
    _coverGeneration++;
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
    // Resolved image info comes from the shared image cache — this
    // widget does not own the bytes and must not dispose them here.
  }

  /// Approximation of the blueprint's extractRepresentativeColors(cover, 6)
  /// (colorExtractor.ts:182-188): a 4-bit-per-channel population histogram
  /// of a 6x6 area grid, sorted by count, with bucket-mean swatches.
  /// Unlike the blueprint's full-resolution k-means pass this samples a
  /// coarse grid and is NOT a 1:1 port.
  static Future<List<Color>> _sampleCoverColors(ui.Image image) async {
    const grid = 6;
    final buckets = <int, _Swatch>{};
    final byteData =
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) return const <Color>[];
    final rgba = Uint8List.view(byteData.buffer);
    final w = image.width;
    final h = image.height;
    if (rgba.length < w * h * 4) return const <Color>[];
    for (var gy = 0; gy < grid; gy++) {
      for (var gx = 0; gx < grid; gx++) {
        final px = ((gx + 0.5) * w / grid).floor().clamp(0, w - 1);
        final py = ((gy + 0.5) * h / grid).floor().clamp(0, h - 1);
        final i = (py * w + px) * 4;
        if (rgba[i + 3] < 125) continue;
        final r = rgba[i];
        final g = rgba[i + 1];
        final b = rgba[i + 2];
        final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
        final bucket = buckets.putIfAbsent(key, _Swatch.new);
        bucket.count++;
        bucket.r += r;
        bucket.g += g;
        bucket.b += b;
      }
    }
    final swatches = buckets.values
        .map(
          (bucket) => Color.fromRGBO(
            (bucket.r / bucket.count).round(),
            (bucket.g / bucket.count).round(),
            (bucket.b / bucket.count).round(),
            1,
          ),
        )
        .toList()
      ..sort((a, b) => _luminance(b).compareTo(_luminance(a)));
    return swatches.take(6).toList();
  }

  static double _luminance(Color color) =>
      0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;

  /// Blueprint resolveLatentBroadbandEnergy /
  /// resolveLatentOnsetPulse / resolveLatentAudioSpeedTarget
  /// (LatentBackground.tsx:72-107). Simplification: bands arrive already
  /// normalized 0..1 from AudioAnalysisProcessor, so no /255; the
  /// smoothing/ease constants of the 33Hz RAF loop are not reproduced.
  void _onTick(Duration elapsed) {
    final now = DateTime.now();
    final dt = _lastTick == null
        ? 0.0
        : now.difference(_lastTick!).inMilliseconds / 1000.0;
    _lastTick = now;
    final playing = widget.stage.playingNow();
    // Ticker start/stop is handled in didUpdateWidget; here we only
    // accrue wall time while playing so a pause freezes the shaders.
    if (playing && dt > 0) {
      _lastElapsed += dt;
    }
    final frame = _latestFrame;
    if (!playing || frame == null) {
      _audioAmount = 0;
      _previousEnergy = 0;
      _onsetPulse = 0;
      if (mounted) setState(() {});
      return;
    }
    final bands = frame.bands;
    final energy = math.pow(
      bands.bass * 0.22 +
          bands.lowMid * 0.18 +
          bands.mid * 0.22 +
          bands.vocal * 0.28 +
          bands.treble * 0.1,
      0.55,
    ).toDouble().clamp(0.0, 1.0);
    final pulse = math.max(
      _onsetPulse * 0.84,
      ((energy - _previousEnergy) * 7).clamp(0.0, 1.0),
    );
    _previousEnergy = energy;
    _onsetPulse = pulse;
    final target = (energy * 0.42 + pulse * 0.85).clamp(0.0, 1.0);
    _audioAmount += (target - _audioAmount) *
        (target > _audioAmount ? 0.42 : 0.14);
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant FoliaLatentBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.coverImage != widget.stage.coverImage) {
      _resolveCover();
    }
    if (oldWidget.stage.analysis != widget.stage.analysis) {
      _analysisSub?.cancel();
      _analysisSub = widget.stage.analysis.listen(
        (frame) => _latestFrame = frame,
        onError: (_) {},
      );
    }
    if (oldWidget.stage.playingNow() != widget.stage.playingNow()) {
      if (widget.stage.playingNow()) {
        _lastTick = null;
        _ticker!.start();
      } else {
        _ticker!.stop();
      }
    }
  }

  @override
  void dispose() {
    _analysisSub?.cancel();
    _ticker?.stop();
    _ticker?.dispose();
    _releaseCover();
    super.dispose();
  }

  /// Blueprint resolveLatentShaderColors with colorSource='cover-theme',
  /// then the [theme.backgroundColor, ditheringBack, ditheringFront, ...mesh]
  /// blend array in LatentBackground.tsx:205-213.
  List<Color> _shaderColors(FoliaTheme theme) {
    final cover = _swatches;
    final cover0 = cover.isNotEmpty ? cover[0] : theme.primary;
    final cover1 = cover.length > 1 ? cover[1] : theme.primary;
    final cover2 = cover.length > 2 ? cover[2] : cover0;
    final cover3 = cover.length > 3 ? cover[3] : cover1;
    return <Color>[
      theme.background,
      theme.background,
      cover0,
      cover0,
      cover1,
      cover2,
      cover3,
      theme.background,
      theme.accent,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.stage.theme;
    final colors = _shaderColors(theme);
    final meshSpeed = _shouldAnimate
        ? math.min(
                2.0,
                kMeshSpeed +
                    (kMeshAudioSpeed - kMeshSpeed) * _audioAmount,
              )
        : 0.0;
    final ditherSpeed = _shouldAnimate
        ? math.min(
                2.0,
                kDitherSpeed +
                    (kDitherAudioSpeed - kDitherSpeed) * _audioAmount,
              )
        : 0.0;
    final distortion = kMeshDistortion + _audioAmount * 0.62;
    final swirl = kMeshSwirl + _audioAmount * 0.38;
    final pxSize = math.max(
      0.5,
      kDitherSize - (frameBass(_latestFrame) * kDitherSize * 0.34),
    );
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Base: blendedColors[0] = theme.backgroundColor (Latent:201-214).
        DecoratedBox(decoration: BoxDecoration(color: theme.background)),
        if (_meshProgram != null)
          RepaintBoundary(
            child: Transform.scale(
              scale: 1.025,
              child: CustomPaint(
                painter: _LatentMeshPainter(
                  program: _meshProgram!,
                  colors: colors.skip(3).toList(),
                  time: _lastElapsed * meshSpeed,
                  distortion: distortion,
                  swirl: swirl,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
                isComplex: true,
              ),
            ),
          ),
        if (_ditherProgram != null)
          RepaintBoundary(
            child: Opacity(
              opacity: kDitherOpacity,
              child: Transform.scale(
                scale: 1.015,
                child: CustomPaint(
                  foregroundPainter: _LatentDitherPainter(
                    program: _ditherProgram!,
                    back: colors[1],
                    front: colors[2],
                    time: _lastElapsed * ditherSpeed,
                    pxSize: pxSize,
                    pixelRatio: MediaQuery.devicePixelRatioOf(context),
                    blendMode: BlendMode.softLight,
                  ),
                  isComplex: true,
                ),
              ),
            ),
          ),
        // Top wash: blueprint overlay 0.35 of theme.backgroundColor.
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.background.withValues(
              alpha: (theme.background.a * kOverlayOpacity).clamp(0.0, 1.0),
            ),
          ),
        ),
      ],
    );
  }
}

double frameBass(AudioAnalysisFrame? frame) =>
    frame == null ? 0.0 : frame.bands.bass.clamp(0.0, 1.0);

class _Swatch {
  int count = 0;
  int r = 0;
  int g = 0;
  int b = 0;
}

void _setColor3(ui.FragmentShader shader, int slot, Color color) {
  shader
    ..setFloat(slot, color.r)
    ..setFloat(slot + 1, color.g)
    ..setFloat(slot + 2, color.b);
}

class _LatentMeshPainter extends CustomPainter {
  const _LatentMeshPainter({
    required this.program,
    required this.colors,
    required this.time,
    required this.distortion,
    required this.swirl,
    required this.pixelRatio,
  });

  final ui.FragmentProgram program;
  final List<Color> colors;
  final double time;
  final double distortion;
  final double swirl;
  final double pixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shader = program.fragmentShader();
    try {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, time);
      // uColors[10] occupies float slots 3..32 (each vec3 = three floats,
      // tightly packed — Flutter does not pad vec3 to 4 floats).
      for (var i = 0; i < 10; i++) {
        _setColor3(shader, 3 + i * 3, i < colors.length ? colors[i] : colors.last);
      }
      shader
        ..setFloat(33, colors.length.toDouble())
        ..setFloat(34, distortion)
        ..setFloat(35, swirl)
        ..setFloat(36, 0.0) // grainMixer = 0 (blueprint)
        ..setFloat(37, 0.01); // grainOverlay = 0.01 (blueprint)
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = shader
          ..blendMode = BlendMode.srcOver,
      );
    } finally {
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _LatentMeshPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.distortion != distortion ||
      oldDelegate.swirl != swirl ||
      oldDelegate.colors.length != colors.length ||
      oldDelegate.pixelRatio != pixelRatio;
}

class _LatentDitherPainter extends CustomPainter {
  const _LatentDitherPainter({
    required this.program,
    required this.back,
    required this.front,
    required this.time,
    required this.pxSize,
    required this.pixelRatio,
    required this.blendMode,
  });

  final ui.FragmentProgram program;
  final Color back;
  final Color front;
  final double time;
  final double pxSize;
  final double pixelRatio;
  final BlendMode blendMode;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shader = program.fragmentShader();
    try {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, time)
        ..setFloat(3, pxSize)
        ..setFloat(4, pixelRatio)
        ..setFloat(5, size.width)
        ..setFloat(6, size.height);
      _setColor3(shader, 7, back);
      _setColor3(shader, 10, front);
      shader
        ..setFloat(13, 2.0) // shape = warp
        ..setFloat(14, 3.0); // type = 4x4 (NOT 8x8)
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = shader
          ..blendMode = blendMode,
      );
    } finally {
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _LatentDitherPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.pxSize != pxSize ||
      oldDelegate.back != back ||
      oldDelegate.front != front;
}

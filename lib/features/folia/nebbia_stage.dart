import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_semantic_colors.dart';
import 'folia_stage_registry.dart';
import 'folia_syllable_timing.dart';
import 'folia_theme.dart';
import 'folia_word_colors.dart';
import 'sonnet_tuning.dart';

// Nebbia (雾笺) — rain-on-glass fog writing. Blueprint is ~6960 lines of
// WebGL2 multi-pass/FBO work (_analysis/probe_b_nebbia.md §7); Flutter has
// single-pass fragment shaders only, so this is a deliberate approximation:
// shader street/fog/spots + CustomPainter glyph mist, handwritten strokes,
// droplets, refog and breath halo. No new dependencies.

/// Style identity — zh label from zh-CN.ts:2449 via probe §1.
FoliaStageStyle nebbiaStageStyle() => FoliaStageStyle(
      id: 'nebbia',
      label: '雾笺',
      builder: (context, stage) => NebbiaStageWidget(stage: stage),
    );

// Blueprint nebbiaConstants.ts:5-16 / createNebbiaRuntime.ts:158 /
// nebbiaScene.ts:60-63 / nebbiaSceneClock.ts:8-9.
const double kNebbiaEndBeadMinMs = 48;
const double kNebbiaMaskScale = 0.5;
const int kNebbiaFogDiv = 4;
const double kNebbiaLingerMaxSec = 16;
const int kNebbiaLingerLines = 3;
const int kNebbiaSceneResetMs = 1000;
const int kNebbiaSceneWrapMs = 3600;
const double kNebbiaBreathGhost = 0.08;
const double kNebbiaDefaultHoldSec = 7;
const double kNebbiaDefaultRefogSec = 5;
const double kNebbiaDefaultWriteSpeed = 1;

// Private fixed blur/drip constants — top-level so they are compile-time
// constants usable in `const MaskFilter(...)` and never scale with energy.
const double _kBlurSigma = 9;
const double _kDripSpeed = 34;

/// `smooth = t*t*(3-2t)` (nebbiaConstants.ts:16); clamps to [0,1].
double nebbiaSmooth(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// `naturalWriteTime=(total*0.28+(strokes-1)*0.06)/speed` (nebbiaScene.ts:88).
double nebbiaWriteSeconds(int syllables, double speed) {
  if (syllables <= 0) return 0;
  final s = speed <= 0 ? kNebbiaDefaultWriteSpeed : speed;
  return math.max(0.0, (syllables * 0.28 + (syllables - 1) * 0.06) / s);
}

/// `fogStartOf=Math.min(next,end+6)+hold` (nebbiaScene.ts:60), seconds.
double nebbiaFogStartMs(
  int lineEndMs,
  int nextStartMs,
  double holdSec,
) =>
    math.min(nextStartMs.toDouble(), lineEndMs + 6000.0) +
    holdSec * 1000.0;

/// Song loudness `2**((top+17.4)/8)`, clamped 0.5..3 (nebbiaHits.ts:67).
double nebbiaLoudness(double topDb) =>
    math.pow(2.0, (topDb + 17.4) / 8.0).clamp(0.5, 3.0).toDouble();

/// Day/night fog colour from createNebbiaRuntime.ts:158.
Color nebbiaFogColor(bool night) => night
    ? const Color.fromRGBO(18, 20, 26, 1)
    : const Color.fromRGBO(219, 227, 235, 1);

@immutable
class NebbiaSyllableSlice {
  const NebbiaSyllableSlice({
    required this.text,
    required this.startMs,
    required this.endMs,
    required this.color,
  });

  final String text;
  final int startMs;
  final int endMs;
  final Color color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NebbiaSyllableSlice &&
          other.text == text &&
          other.startMs == startMs &&
          other.endMs == endMs &&
          other.color == color;

  @override
  int get hashCode => Object.hash(text, startMs, endMs, color);
}

/// Deterministic line layout: syllables + per-syllable color ranges.
/// Keeps glyph/time geometry independent of build/paint so it can be cached.
List<NebbiaSyllableSlice> nebbiaSyllablesForLine(
  KaraokeLyricLine line,
  Color fallback,
  List<FoliaWordColor> wordColors,
) {
  final syllables = line.hasWordTiming
      ? syllablesForWords(line.words)
      : syllablesForWord(line.text, line.startMs, line.endMs);
  if (syllables.isEmpty) return const <NebbiaSyllableSlice>[];
  final ranges = buildFoliaWordColorRanges(line.text, wordColors);
  var cursor = 0;
  return syllables.map((syllable) {
    final start = math.min(cursor, line.text.length);
    final end = math.min(start + syllable.text.length, line.text.length);
    cursor = end;
    final color = _colorInRanges(start, end, ranges) ??
        resolveFoliaWordColor(syllable.text, wordColors, fallback);
    return NebbiaSyllableSlice(
      text: syllable.text,
      startMs: syllable.startMs,
      endMs: syllable.endMs,
      color: color,
    );
  }).toList(growable: false);
}

Color? _colorInRanges(int start, int end, List<FoliaWordColorRange> ranges) {
  for (final range in ranges) {
    if (range.startOffset <= start && end <= range.endOffset) return range.color;
  }
  return null;
}

class NebbiaStageWidget extends StatefulWidget {
  const NebbiaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<NebbiaStageWidget> createState() => _NebbiaStageState();
}

class _NebbiaStageState extends State<NebbiaStageWidget>
    with SingleTickerProviderStateMixin {
  static const double _baseFontSize = 40;
  static const int _kGlyphSeed = 0x4e65;

  ui.FragmentProgram? _sceneProgram;
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  FoliaEnvelopeSnapshot _envelope = FoliaEnvelopeSnapshot.zero;

  final Map<String, List<NebbiaSyllableSlice>> _syllableCache = {};
  final Map<String, _TextLayout> _textLayoutCache = {};
  final Map<int, List<_Droplet>> _dropletsBySeed = {};
  int _lastSongIdHash = 0;
  int _lastSceneSeed = 0;

  @override
  void initState() {
    super.initState();
    _loadSceneProgram();
    _analysisSub = widget.stage.analysis.listen((frame) {
      // Keep the analysis stream alive; the unified envelope source is
      // sampled on tick so stages need no separate band bookkeeping.
      final source = widget.stage.envelopeSource;
      if (source != null) {
        _envelope = source.sampleAt(widget.stage.positionNow());
      }
    });
    _ticker = createTicker((_) {
      if (!mounted) return;
      final source = widget.stage.envelopeSource;
      if (source != null) {
        _envelope = source.sampleAt(widget.stage.positionNow());
      }
      setState(() {});
    });
    _ticker.start();
  }

  Future<void> _loadSceneProgram() async {
    try {
      final program =
          await ui.FragmentProgram.fromAsset('shaders/nebbia_scene.frag');
      if (mounted) setState(() => _sceneProgram = program);
    } catch (_) {
      // Backend/shader unavailable: CustomPainter background still draws.
    }
  }

  @override
  void dispose() {
    _analysisSub?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.stage;
    final bGroup = stage.bGroupTunings;
    final writeSpeed = bGroup.d('nebbia', 'writeSpeed', kNebbiaDefaultWriteSpeed);
    // schema 默认值已按蓝本上限从旧常量 7 改为 6，抽屉默认与无调参时保持一致。
    final holdSec = bGroup.d('nebbia', 'holdSec', 6.0);
    final refogSec = bGroup.d('nebbia', 'refogSec', kNebbiaDefaultRefogSec);
    final size = MediaQuery.sizeOf(context);
    final theme = stage.theme.resolveForBrightness(Theme.of(context).brightness);
    final position = stage.positionNow();
    final now = position.inMilliseconds;
    final night = Theme.of(context).brightness == Brightness.dark;

    final songHash = stage.songId.hashCode;
    if (songHash != _lastSongIdHash) {
      _lastSongIdHash = songHash;
      _syllableCache.clear();
      _textLayoutCache.clear();
      _dropletsBySeed.clear();
    }
    final seed = _sceneSeed(theme.accent.toARGB32());
    if (seed != _lastSceneSeed) {
      _lastSceneSeed = seed;
      _dropletsBySeed.clear();
    }

    final active = stage.lyrics.activeIndex(position);
    final activeLine =
        active >= 0 && active < stage.lyrics.lines.length ? stage.lyrics.lines[active] : null;
    final paused = !stage.playingNow();
    final energy = (_envelope.vocals * 0.7 + _envelope.kick * 0.3)
        .clamp(0.0, 1.0)
        .toDouble();

    final slices = _slicesFor(activeLine, theme);
    final style = _textStyle(theme, stage.lyricsFont);
    final layout = _layoutFor(activeLine, slices, style, size.width);

    final sceneSeed = seed % 10000 / 10000.0;
    final sceneTime = sceneSeed * 17 + (paused ? 0 : now / 1000.0);
    final spot = _spotFor(activeLine, slices, layout, now, stage.lyricsFont.fontScale);

    final scene = Stack(
      fit: StackFit.expand,
      children: [
        if (_sceneProgram != null)
          CustomPaint(
            painter: _NebbiaSceneShaderPainter(
              program: _sceneProgram!,
              size: size,
              night: night,
              accent: theme.accent,
              energy: energy,
              time: sceneTime,
              rain: 0.45 + energy * 0.35,
              fog: nebbiaFogColor(night),
              spot: spot,
              positionMs: now,
            ),
            child: const SizedBox.expand(),
          )
        else
          CustomPaint(
            painter: _NebbiaSceneFallbackPainter(
              size: size,
              night: night,
              accent: theme.accent,
              energy: energy,
              time: sceneTime,
            ),
            child: const SizedBox.expand(),
          ),
        CustomPaint(
          painter: _NebbiaFogPainter(
            size: size,
            night: night,
            seed: seed,
            sceneTime: sceneTime,
            energy: energy,
            paused: paused,
          ),
          child: const SizedBox.expand(),
        ),
        if (activeLine != null && layout != null)
          CustomPaint(
            painter: _NebbiaWritingPainter(
              line: activeLine,
              slices: slices,
              style: style,
              layout: layout,
              fontScale: stage.lyricsFont.fontScale,
              positionMs: now,
              energy: energy,
              seed: seed,
              paused: paused,
              drops: _dropletsFor(seed, slices.length),
              writeSpeed: writeSpeed,
              holdSec: holdSec,
              refogSec: refogSec,
            ),
            child: const SizedBox.expand(),
          ),
        if (spot != null)
          CustomPaint(
            painter: _NebbiaSpotlightPainter(
              spot: spot,
              accent: theme.accent,
              size: size,
              positionMs: now,
            ),
            child: const SizedBox.expand(),
          ),
      ],
    );
    return SizedBox.expand(child: scene);
  }

  int _sceneSeed(int accentArgb) => _kGlyphSeed ^ accentArgb ^ _lastSongIdHash;

  TextStyle _textStyle(FoliaTheme theme, FoliaLyricsFontSettings font) {
    final family = font.customFontFamily ??
        (font.fontStyle == 'serif'
            ? 'serif'
            : font.fontStyle == 'mono'
                ? 'monospace'
                : null);
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: font.fallbackFamilies.isEmpty
          ? null
          : font.fallbackFamilies,
      fontSize: _baseFontSize * font.fontScale,
      fontWeight: FontWeight.w600,
      color: theme.primary,
      shadows: const [
        Shadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x66000000)),
      ],
    );
  }

  List<NebbiaSyllableSlice> _slicesFor(KaraokeLyricLine? line, FoliaTheme theme) {
    if (line == null) return const <NebbiaSyllableSlice>[];
    final key = '${line.startMs}|${line.endMs}|${line.text}|'
        '${theme.accent.toARGB32()}|${theme.primary.toARGB32()}|'
        '${theme.wordColors.length}';
    final cached = _syllableCache[key];
    if (cached != null) return cached;
    final colors = theme.wordColors.isNotEmpty
        ? theme.wordColors
        : semanticColorsForLyrics(line.text);
    final result = nebbiaSyllablesForLine(
      line,
      theme.primary,
      colors,
    );
    _syllableCache[key] = result;
    return result;
  }

  _TextLayout? _layoutFor(KaraokeLyricLine? line,
      List<NebbiaSyllableSlice> slices, TextStyle style, double width) {
    if (line == null || slices.isEmpty) return null;
    final key = '${line.startMs}|${line.endMs}|${line.text}|'
        '${style.fontSize}|${style.color?.toARGB32()}|${width.round()}';
    final cached = _textLayoutCache[key];
    if (cached != null) return cached;
    final cache = _NebbiaTextCache();
    final painters = <TextPainter>[];
    var total = 0.0;
    var maxHeight = 0.0;
    for (final slice in slices) {
      final painter = cache.painter(slice.text, slice.color, style, width);
      painters.add(painter);
      total += painter.width;
      maxHeight = math.max(maxHeight, painter.height);
    }
    final result = _TextLayout(
      painters: painters,
      totalWidth: total,
      height: maxHeight,
      offsets: _offsetsFor(painters, total, width),
    );
    _textLayoutCache[key] = result;
    return result;
  }

  List<Offset> _offsetsFor(
      List<TextPainter> painters, double total, double width) {
    final maxWidth = math.max(1.0, width - 64);
    var x = (width - math.min(total, maxWidth)) / 2;
    return painters.map((painter) {
      final offset = Offset(x, 0);
      x += painter.width;
      return offset;
    }).toList(growable: false);
  }

  List<_Droplet> _dropletsFor(int seed, int count) {
    final actualSeed = seed ^ count;
    final cached = _dropletsBySeed[actualSeed];
    if (cached != null) return cached;
    final random = math.Random(seed);
    final drops = <_Droplet>[];
    for (var i = 0; i < count; i++) {
      drops.add(_Droplet(
        glyph: i,
        localX: random.nextDouble(),
        phase: random.nextDouble() * 10,
        size: 1.4 + random.nextDouble() * 2.2,
      ));
    }
    _dropletsBySeed[actualSeed] = drops;
    return drops;
  }

  _Spot? _spotFor(KaraokeLyricLine? line, List<NebbiaSyllableSlice> slices,
      _TextLayout? layout, int nowMs, double scale) {
    if (line == null || layout == null || slices.isEmpty) return null;
    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      if (nowMs < slice.startMs || nowMs >= slice.endMs) continue;
      final progress = (nowMs - slice.startMs) /
          math.max(1, slice.endMs - slice.startMs);
      final center = layout.offsets[i]. translate(
          layout.painters[i].width * progress, layout.height / 2);
      return _Spot(center, nowMs);
    }
    return null;
  }
}

@immutable
class _TextLayout {
  const _TextLayout({
    required this.painters,
    required this.totalWidth,
    required this.height,
    required this.offsets,
  });

  final List<TextPainter> painters;
  final double totalWidth;
  final double height;
  final List<Offset> offsets;
}

class _NebbiaTextCache {
  final Map<String, TextPainter> _cache = {};

  TextPainter painter(String text, Color color, TextStyle style, double width) {
    final key = '$text|${color.toARGB32()}|${style.fontSize}|${width.round()}';
    final cached = _cache[key];
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style.copyWith(color: color)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width - 32);
    _cache[key] = painter;
    return painter;
  }
}

@immutable
class _Droplet {
  const _Droplet({
    required this.glyph,
    required this.localX,
    required this.phase,
    required this.size,
  });

  final int glyph;
  final double localX;
  final double phase;
  final double size;
}

@immutable
class _Spot {
  const _Spot(this.center, this.startMs);

  final Offset center;
  final int startMs;
}

/// Draws the single-pass Flutter fragment shader for the window scene.
/// Shader instances are disposed every frame because their uniforms change
/// with song position and audio envelope.
class _NebbiaSceneShaderPainter extends CustomPainter {
  const _NebbiaSceneShaderPainter({
    required this.program,
    required this.size,
    required this.night,
    required this.accent,
    required this.energy,
    required this.time,
    required this.rain,
    required this.fog,
    required this.spot,
    required this.positionMs,
  });

  final ui.FragmentProgram program;
  final Size size;
  final bool night;
  final Color accent;
  final double energy;
  final double time;
  final double rain;
  final Color fog;
  final _Spot? spot;
  final int positionMs;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final shader = program.fragmentShader();
    try {
      // uSize engine-set; vec4 uniforms occupy float slots 2..21.
      shader
        ..setFloat(2, time)
        ..setFloat(3, energy)
        ..setFloat(4, night ? 1.0 : 0.0)
        ..setFloat(5, rain)
        ..setFloat(14, fog.r)
        ..setFloat(15, fog.g)
        ..setFloat(16, fog.b)
        ..setFloat(17, 0.62)
        ..setFloat(18, accent.r)
        ..setFloat(19, accent.g)
        ..setFloat(20, accent.b)
        ..setFloat(21, 0.55 + 0.25 * energy);
      final currentSpot = spot;
      final spotA = currentSpot == null
          ? const _Spot(Offset.zero, 0)
          : _Spot(
              Offset(
                  currentSpot.center.dx / math.max(1.0, size.width),
                  1.0 - currentSpot.center.dy / math.max(1.0, size.height)),
              currentSpot.startMs,
            );
      final spotB = _spotBFor(currentSpot, size);
      final fadeA = _spotFade(currentSpot, positionMs);
      final fadeB = _spotFade(currentSpot, positionMs);
      shader
        ..setFloat(6, spotA.center.dx)
        ..setFloat(7, spotA.center.dy)
        ..setFloat(8, 0.16)
        ..setFloat(9, fadeA)
        ..setFloat(10, spotB.center.dx)
        ..setFloat(11, spotB.center.dy)
        ..setFloat(12, 0.16)
        ..setFloat(13, fadeB);
      canvas.drawRect(
        Offset.zero & canvasSize,
        Paint()..shader = shader,
      );
    } finally {
      shader.dispose();
    }
  }

  static _Spot _spotBFor(_Spot? spot, Size size) {
    if (spot == null) return const _Spot(Offset.zero, 0);
    return _Spot(
      Offset(
        spot.center.dx / math.max(1.0, size.width) + 0.06,
        1.0 - spot.center.dy / math.max(1.0, size.height),
      ),
      spot.startMs,
    );
  }

  static double _spotFade(_Spot? spot, int positionMs) {
    if (spot == null) return 0;
    return nebbiaSmooth(
      1 - (positionMs - spot.startMs) / 800.0, // 0.8s extinguish
    );
  }

  @override
  bool shouldRepaint(covariant _NebbiaSceneShaderPainter old) =>
      old.program != program ||
      old.night != night ||
      old.accent != accent ||
      old.energy != energy ||
      old.time != time ||
      old.rain != rain ||
      old.fog != fog ||
      old.spot != spot ||
      old.positionMs != positionMs;
}

class _NebbiaSceneFallbackPainter extends CustomPainter {
  const _NebbiaSceneFallbackPainter({
    required this.size,
    required this.night,
    required this.accent,
    required this.energy,
    required this.time,
  });

  final Size size;
  final bool night;
  final Color accent;
  final double energy;
  final double time;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final base = night ? const Color(0xFF0A0B10) : const Color(0xFF65707E);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final horizon = size.height * 0.73;
    final random = math.Random(917);
    for (var i = 0; i < 34; i++) {
      final w = 12 + random.nextDouble() * 44;
      final h = 26 + random.nextDouble() * size.height * 0.30;
      final x = random.nextDouble() * size.width;
      canvas.drawRect(
        Rect.fromLTWH(x, horizon - h, w, h),
        Paint()
          ..color = (night ? const Color(0xFF121522) : const Color(0xFF3E4759))
              .withValues(alpha: night ? 0.92 : 0.55),
      );
    }
    // Wet-road reflection stripe.
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, size.height - horizon),
      Paint()
        ..color = accent.withValues(alpha: night ? 0.07 : 0.04),
    );
    // Slant rain count scales with the envelope, but no blur radius does.
    final rainCount = (18 + energy * 32).round();
    final rainRandom = math.Random(31);
    final rainPaint = Paint()
      ..color = Colors.white.withValues(alpha: night ? 0.16 : 0.22)
      ..strokeWidth = 1;
    for (var i = 0; i < rainCount; i++) {
      final x = rainRandom.nextDouble() * size.width;
      final y = rainRandom.nextDouble() * size.height;
      final offset = (time * 190) % size.height;
      canvas.drawLine(
        Offset(x, (y + offset) % size.height),
        Offset(x + 4, (y + offset + 22) % size.height),
        rainPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NebbiaSceneFallbackPainter old) =>
      old.night != night ||
      old.accent != accent ||
      (old.energy - energy).abs() > 0.02 ||
      (old.time - time).abs() > 0.016;
}

/// Day/night fog layer: deterministic value-noise mist, no FBO ping-pong
/// (blueprint fog pre-render at FOG_DIV=4, kNebbiaFogDiv here is documentation).
class _NebbiaFogPainter extends CustomPainter {
  const _NebbiaFogPainter({
    required this.size,
    required this.night,
    required this.seed,
    required this.sceneTime,
    required this.energy,
    required this.paused,
  });

  final Size size;
  final bool night;
  final int seed;
  final double sceneTime;
  final double energy;
  final bool paused;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final fog = nebbiaFogColor(night);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = fog.withValues(alpha: night ? 0.52 : 0.38),
    );
    final random = math.Random(seed ^ 0x5eed);
    for (var i = 0; i < 13; i++) {
      final cx = random.nextDouble() * size.width;
      final cy = random.nextDouble() * size.height;
      final r = 40 + random.nextDouble() * 130;
      final drift = paused ? 0 : math.sin(sceneTime * 0.25 + i) * 18;
      canvas.drawCircle(
        Offset(cx + drift, cy),
        r,
        Paint()
          ..color = fog.withValues(alpha: (night ? 0.09 : 0.07) + energy * 0.03)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _kBlurSigma),
      );
    }
    // Vignette.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height / 2),
          math.max(size.width, size.height) * 0.72,
          <Color>[Colors.transparent, Colors.black.withValues(alpha: 0.34)],
          <double>[0.45, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _NebbiaFogPainter old) =>
      old.night != night ||
      old.seed != seed ||
      old.paused != paused ||
      (old.sceneTime - sceneTime).abs() > 0.05 ||
      (old.energy - energy).abs() > 0.05;
}

/// Glyph mist + handwriting strokes + beads/droplets + refog + breath halo.
class _NebbiaWritingPainter extends CustomPainter {
  const _NebbiaWritingPainter({
    required this.line,
    required this.slices,
    required this.style,
    required this.layout,
    required this.fontScale,
    required this.positionMs,
    required this.energy,
    required this.seed,
    required this.paused,
    required this.drops,
    required this.writeSpeed,
    required this.holdSec,
    required this.refogSec,
  });

  final KaraokeLyricLine line;
  final List<NebbiaSyllableSlice> slices;
  final TextStyle style;
  final _TextLayout layout;
  final double fontScale;
  final int positionMs;
  final double energy;
  final int seed;
  final bool paused;
  final List<_Droplet> drops;
  final double writeSpeed;
  final double holdSec;
  final double refogSec;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final centerY = canvasSize.height / 2 - layout.height / 2;
    final endMs = line.endMs;
    final nextStartMs = endMs + 1200;
    final fogStartMs = nebbiaFogStartMs(
      endMs,
      nextStartMs,
      holdSec,
    );
    final refogMs = refogSec * 1000;
    final writeSec = nebbiaWriteSeconds(slices.length, writeSpeed);

    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final painter = layout.painters[i];
      final origin = layout.offsets[i].translate(0, centerY);

      // Appear: handwritten stroke wipe, naturalWriteTime cadence (write mode).
      final writeStart = slice.startMs - writeSec * 1000 * 0.15;
      final reveal = nebbiaSmooth(
        (positionMs - writeStart) /
            math.max(1.0, writeSec * 1000 * 0.75),
      );
      // Disappear: fog creeps back (nebbiaScene.ts:60 fogStartOf).
      final refog = nebbiaSmooth(
        (positionMs - fogStartMs) / math.max(1.0, refogMs),
      );
      final glow = 0.55 + 0.25 * energy;

      canvas.save();
      if (reveal > 0.001) {
        canvas.clipRect(Rect.fromLTWH(
          origin.dx,
          origin.dy,
          painter.width * reveal,
          painter.height + 8,
        ));
        painter.paint(canvas, origin);
      }
      canvas.restore();

      if (refog > 0.001) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(
          origin.dx + painter.width * refog,
          origin.dy,
          painter.width * (1 - refog),
          painter.height + 8,
        ));
        painter.paint(canvas, origin);
        canvas.restore();
      }

      // Breath ghost + condensation halo (BREATH_GHOST=0.08).
      if (reveal > 0 && refog < 1) {
        final ghost = kNebbiaBreathGhost * (paused ? 1 : 0.5 + 0.5 * energy);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(origin.dx - 3, origin.dy - 3,
                painter.width + 6, painter.height + 6),
            const Radius.circular(6),
          ),
          Paint()
            ..color = slice.color.withValues(alpha: ghost)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _kBlurSigma),
        );
      }

      // Strokes: a hand-drawn baseline sweep; finite, deterministic.
      if (reveal > 0 && reveal < 1) {
        final sweepX = origin.dx + painter.width * reveal;
        canvas.drawLine(
          Offset(origin.dx, origin.dy + painter.height * 0.82),
          Offset(sweepX, origin.dy + painter.height * 0.82),
          Paint()
            ..color = slice.color.withValues(alpha: 0.72)
            ..strokeWidth = math.max(1.2, painter.height * 0.045)
            ..strokeCap = StrokeCap.round,
        );
      }

      // Droplets: seeded per-glyph, fall along the stroke (nebbiaDrops.ts).
      for (final drop in drops) {
        if (drop.glyph != i) continue;
        if (positionMs < slice.startMs) continue;
        final localTime = ((positionMs - slice.startMs) / 1000.0 +
                drop.phase) *
            (paused ? 0 : 1);
        final x = origin.dx + painter.width * drop.localX;
        final y = origin.dy + (localTime * _kDripSpeed) %
            math.max(1.0, painter.height + 30);
        canvas.drawCircle(
          Offset(x, y),
          drop.size,
          Paint()
            ..color = slice.color.withValues(alpha: 0.30 * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NebbiaWritingPainter old) =>
      old.line != line ||
      old.positionMs != positionMs ||
      old.paused != paused ||
      old.writeSpeed != writeSpeed ||
      old.holdSec != holdSec ||
      old.refogSec != refogSec ||
      (old.energy - energy).abs() > 0.02;
}

/// Two follow spotlights: spring-smoothed position (nebbiaSpot.ts:42-53)
/// is approximated by tracking the current syllable; fixed blur radius.
class _NebbiaSpotlightPainter extends CustomPainter {
  const _NebbiaSpotlightPainter({
    required this.spot,
    required this.accent,
    required this.size,
    required this.positionMs,
  });

  final _Spot spot;
  final Color accent;
  final Size size;
  final int positionMs;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final elapsed = positionMs - spot.startMs;
    final fade = nebbiaSmooth(1 - elapsed / 800); // 0.8s extinguish
    if (fade <= 0) return;
    final radius = 90.0; // fixed, never energy-driven
    for (final offset in <Offset>[
      spot.center.translate(-radius * 0.22, 0),
      spot.center.translate(radius * 0.22, 0),
    ]) {
      canvas.drawCircle(
        offset,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            offset,
            radius,
            <Color>[
              accent.withValues(alpha: 0.20 * fade),
              Colors.transparent,
            ],
            <double>[0, 1],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _kBlurSigma),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NebbiaSpotlightPainter old) =>
      old.spot != spot || old.accent != accent || old.positionMs != positionMs;
}

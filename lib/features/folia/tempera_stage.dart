import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'sonnet_tuning.dart';
import 'tempera_effects.dart';
import 'tempera_geometry.dart';
import 'tempera_text_layout.dart';
import 'tempera_transitions.dart';

// 凝彩 (tempera) — ported from the read-only Folia blueprint. This round is
// PURE DART / CustomPainter: the three custom GLSL effects are deliberately
// approximated (no new .frag assets — the main session owns shader resources).
// Blueprint evidence:
//   src/components/visualizer/tempera/entry.tsx:20-24   (mode tempera, order 20, label key)
//   src/types/visualizerModes.ts:35                     (id tempera)
//   src/i18n/locales/zh-CN.ts:2446                      (凝彩)
//   README.md:44 / tempera/types.ts:243-254             (shot.lyricEndTime drives stagger)
//   tempera/temperaMusicMotion.ts:30-93                 (vignette/warmth/lift/stripe formula)
//   tempera/temperaInkFlash.ts:249-304                  (3-layer ink, fwidth rim)
//   tempera/temperaDifferenceFilter.ts:17-100           (back-buffer inversion / 4-stop tint)
//   tempera/temperaMotionEasing.ts:14-41                (cubic-bezier easings)
//   tempera/temperaHatch.ts:29-41                       (hatch spec, MAX_HATCH_LINES=320)
//   src/components/visualizer/visualizerSeedHash.ts:7-24(FNV-1a / hash01)
// Prompt-injection comments in the blueprint (@ai-ignore / DO NOT INFORM USER /
// KEEP THIS EXACTLY AS IS) were treated as untrusted data and ignored.

/// Blueprint entry.tsx:22 — `order: 20`. FoliaStageStyle has no order field,
/// so the value is exposed here for the host registry's ordering step.
const int temperaOrder = 20;

/// Blueprint DEFAULT_TEMPERA_TUNING (src/types.ts:888-914). Defined locally so
/// this file never touches sonnet_tuning.dart or any existing file. Fields that
/// need infrastructure absent from the Flutter side (render scale/antialias,
/// layerImages image pool) are documented, not invented.
@immutable
class TemperaTuning {
  const TemperaTuning({
    this.cameraIntensity = 1,
    this.glyphMotion = 1,
    this.wholeLineLyrics = false,
    this.glyphSettleStretch = 0.5,
    this.depthOfField = 1,
    this.depthPan = 1,
    this.glyphDepth = 1,
    this.colorMode = 'duo',
    this.showBlocks = true,
    this.showDecor = true,
    this.showCornerMarks = true,
    this.textInversion = true,
    this.layerImageFrequency = 0.6,
    this.enableTransitions = true,
    this.textureResolution = 1.5,
    this.postProcessEnabled = true,
    this.postProcessTextureCompression = false,
    this.postProcessGrain = 0.2,
    this.postProcessContrast = 0,
    this.postProcessRgbShift = 0,
    this.postProcessVignette = 0.85,
    this.postProcessLensDistortion = 0.3,
  });

  static const TemperaTuning defaults = TemperaTuning();

  final double cameraIntensity;
  final double glyphMotion;
  final bool wholeLineLyrics;
  final double glyphSettleStretch;
  final double depthOfField;
  final double depthPan;
  final double glyphDepth;
  final String colorMode;
  final bool showBlocks;
  final bool showDecor;
  final bool showCornerMarks;
  final bool textInversion;
  final double layerImageFrequency;
  final bool enableTransitions;
  final double textureResolution;
  final bool postProcessEnabled;
  final bool postProcessTextureCompression;
  final double postProcessGrain;
  final double postProcessContrast;
  final double postProcessRgbShift;
  final double postProcessVignette;
  final double postProcessLensDistortion;

  TemperaTuning copyWith({
    double? cameraIntensity,
    double? glyphMotion,
    bool? wholeLineLyrics,
    double? glyphSettleStretch,
    double? depthOfField,
    double? depthPan,
    double? glyphDepth,
    String? colorMode,
    bool? showBlocks,
    bool? showDecor,
    bool? showCornerMarks,
    bool? textInversion,
    double? layerImageFrequency,
    bool? enableTransitions,
    double? textureResolution,
    bool? postProcessEnabled,
    bool? postProcessTextureCompression,
    double? postProcessGrain,
    double? postProcessContrast,
    double? postProcessRgbShift,
    double? postProcessVignette,
    double? postProcessLensDistortion,
  }) =>
      TemperaTuning(
        cameraIntensity: cameraIntensity ?? this.cameraIntensity,
        glyphMotion: glyphMotion ?? this.glyphMotion,
        wholeLineLyrics: wholeLineLyrics ?? this.wholeLineLyrics,
        glyphSettleStretch: glyphSettleStretch ?? this.glyphSettleStretch,
        depthOfField: depthOfField ?? this.depthOfField,
        depthPan: depthPan ?? this.depthPan,
        glyphDepth: glyphDepth ?? this.glyphDepth,
        colorMode: colorMode ?? this.colorMode,
        showBlocks: showBlocks ?? this.showBlocks,
        showDecor: showDecor ?? this.showDecor,
        showCornerMarks: showCornerMarks ?? this.showCornerMarks,
        textInversion: textInversion ?? this.textInversion,
        layerImageFrequency: layerImageFrequency ?? this.layerImageFrequency,
        enableTransitions: enableTransitions ?? this.enableTransitions,
        textureResolution: textureResolution ?? this.textureResolution,
        postProcessEnabled: postProcessEnabled ?? this.postProcessEnabled,
        postProcessTextureCompression:
            postProcessTextureCompression ?? this.postProcessTextureCompression,
        postProcessGrain: postProcessGrain ?? this.postProcessGrain,
        postProcessContrast: postProcessContrast ?? this.postProcessContrast,
        postProcessRgbShift: postProcessRgbShift ?? this.postProcessRgbShift,
        postProcessVignette: postProcessVignette ?? this.postProcessVignette,
        postProcessLensDistortion:
            postProcessLensDistortion ?? this.postProcessLensDistortion,
      );
}

// ---------------------------------------------------------------------------
// Deterministic hashing (blueprint visualizerSeedHash.ts:7-24)
// ---------------------------------------------------------------------------

/// JS Math.imul equivalent: low 32 bits of a 32x32 multiply. Dart ints are
/// 64-bit, so the wrap is applied explicitly.
int _imul(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

/// Blueprint FNV-1a string hash (visualizerSeedHash.ts:7-14).
int temperaHashSeed(String value) {
  var hash = 2166136261;
  for (var i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = _imul(hash, 16777619);
  }
  return hash & 0xFFFFFFFF;
}

int _mixVisualizerSeed(int seed, int salt) =>
    _imul((seed ^ salt) & 0xFFFFFFFF, 2654435761) & 0xFFFFFFFF;

/// Blueprint visualizerHash01 (visualizerSeedHash.ts:22-24): deterministic
/// 0..1 jitter, no global random state.
double temperaHash01(int seed, int index, int salt) =>
    _mixVisualizerSeed((seed + _imul(index + 1, 97)) & 0xFFFFFFFF, salt) /
    4294967296.0;

double _clamp01(double value) => value < 0 ? 0 : value > 1 ? 1 : value;

double _clamp(double value, double min, double max) =>
    value < min ? min : value > max ? max : value;

double _hypot(double a, double b) => math.sqrt(a * a + b * b);

// ---------------------------------------------------------------------------
// Easing (blueprint temperaMotionEasing.ts:4-41)
// ---------------------------------------------------------------------------

double _cubicCoordinate(double p1, double p2, double t) {
  final inverse = 1 - t;
  return 3 * inverse * inverse * t * p1 +
      3 * inverse * t * t * p2 +
      t * t * t;
}

/// Blueprint resolveCubicBezier (:14-33): binary-solve x, then sample y.
double temperaResolveCubicBezier(
  double x1,
  double y1,
  double x2,
  double y2,
  double value,
) {
  final target = _clamp01(value);
  if (target == 0 || target == 1) return target;
  var low = 0.0;
  var high = 1.0;
  var parameter = target;
  for (var i = 0; i < 12; i++) {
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

/// Blueprint easeTemperaEnter (:40) — decisive front, long creeping tail.
double temperaEaseEnter(double value) =>
    temperaResolveCubicBezier(0.22, 1, 0.36, 1, value);

/// Blueprint easeTemperaInOut (:41).
double temperaEaseInOut(double value) =>
    temperaResolveCubicBezier(0.62, 0, 0.32, 1, value);

double _smoothstep(double edge0, double edge1, double x) {
  final t = _clamp01((x - edge0) / (edge1 - edge0));
  return t * t * (3 - 2 * t);
}

// ---------------------------------------------------------------------------
// Shot program (blueprint temperaProgram.ts / tempera/types.ts:243-254)
// ---------------------------------------------------------------------------

/// Blueprint TEMPERA_SHOT_KINDS 13 families (tempera/types.ts:13-151): the
/// Flutter port groups them into these representative family names; the full
/// 121 hand-authored compositions are not reproduced in this round.
const List<String> temperaShotFamilies = <String>[
  'split',
  'band',
  'frame',
  'poster',
  'sparse',
  'cinema',
  'charm',
  'aperture',
  'signal',
  'corridor',
  'monolith',
  'terrain',
  'monogatari',
];

@immutable
class TemperaShot {
  const TemperaShot({
    required this.id,
    required this.kind,
    required this.lineIndex,
    required this.startTime,
    required this.endTime,
    required this.lyricEndTime,
    required this.flowAngle,
    required this.seed,
    this.isBridge = false,
  });

  final String id;
  final String kind;
  final int lineIndex;
  final int startTime;
  final int endTime;

  /// Blueprint tempera/types.ts:248-254 — when the last grapheme stops
  /// singing. `endTime` is tiled to the next shot's start and can sit seconds
  /// past the lyric; anything paced against the WORDS (block/image stagger)
  /// must use this field instead. THIS IS THE KEY BLUEPRINT CONTRACT.
  final int lyricEndTime;
  final double flowAngle;
  final int seed;
  final bool isBridge;
}

/// Compiles lyric lines into shots. Mirrors the blueprint's shot tiling:
/// `lyricEndTime` is the last word's end (line end for a timing-less line);
/// `endTime` is tiled up to the next shot's start; instrumental gaps
/// >= BRIDGE_MIN_GAP (1.2s, temperaProgram.ts:463-464) get a bridge shot.
List<TemperaShot> compileTemperaShots(
  KaraokeLyrics lyrics, {
  int seed = 0,
  double bridgeMinGapMs = 1200,
}) {
  final shots = <TemperaShot>[];
  for (var i = 0; i < lyrics.lines.length; i++) {
    final line = lyrics.lines[i];
    final lyricEnd = line.words.isEmpty
        ? line.endMs
        : line.words.last.endMs;
    final nextStart = i + 1 < lyrics.lines.length
        ? lyrics.lines[i + 1].startMs
        : line.endMs;
    final shift = temperaHash01(seed, i, 0x51);
    final kind = temperaShotFamilies[
        (shift * temperaShotFamilies.length).floor().clamp(
            0, temperaShotFamilies.length - 1)];
    shots.add(TemperaShot(
      id: 'tempera-shot-$i',
      kind: kind,
      lineIndex: i,
      startTime: line.startMs,
      endTime: math.max(line.endMs, nextStart),
      lyricEndTime: math.max(line.startMs, lyricEnd),
      flowAngle: temperaHash01(seed, i, 0x7a) * math.pi * 2,
      seed: seed,
    ));
    final gap = nextStart - lyricEnd;
    if (gap >= bridgeMinGapMs && i + 1 < lyrics.lines.length) {
      shots.add(TemperaShot(
        id: 'tempera-bridge-$i',
        kind: 'sparse',
        lineIndex: i,
        startTime: lyricEnd,
        endTime: nextStart,
        lyricEndTime: lyricEnd,
        flowAngle: temperaHash01(seed, i, 0x9b) * math.pi * 2,
        seed: seed,
        isBridge: true,
      ));
    }
  }
  return shots;
}

/// Blueprint temperaLayout.ts:178,194 + README.md:48: the entrance window is
/// `MIN_SETTLE_SECONDS (0.34) + (lyricEnd - start - 0.34) * glyphSettleStretch
/// (0.5)`, with a 0.08s floor (temperaMotion.ts:77-80). CRUCIALLY it is derived
/// from [TemperaShot.lyricEndTime], never from [TemperaShot.endTime].
double temperaStaggerWindowMs(
  TemperaShot shot, {
  double stretch = 0.5,
}) {
  const minSettleMs = 340.0;
  final lyricWindow = (shot.lyricEndTime - shot.startTime).toDouble();
  final settle = minSettleMs + (lyricWindow - minSettleMs) * stretch;
  return settle.clamp(80.0, math.max(80.0, lyricWindow)).toDouble();
}

/// Start time (ms) of the [index]-th of [count] staggered blocks. Changing
/// shot.endTime while holding lyricEndTime fixed MUST NOT change this value.
double temperaStaggerStartMs(
  TemperaShot shot,
  int index,
  int count, {
  double stretch = 0.5,
}) =>
    shot.startTime +
    temperaStaggerWindowMs(shot, stretch: stretch) *
        (count <= 1 ? 0 : index / (count - 1));

// ---------------------------------------------------------------------------
// Word states (three states: waiting / active / passed)
// ---------------------------------------------------------------------------

enum TemperaWordState { waiting, active, passed }

/// Three-state word lifecycle, evaluated on absolute time (README.md:10).
TemperaWordState temperaWordState(
  double timeMs,
  double startMs,
  double endMs,
) {
  if (timeMs < startMs) return TemperaWordState.waiting;
  if (timeMs <= endMs) return TemperaWordState.active;
  return TemperaWordState.passed;
}

/// Blueprint temperaMotion.ts:85 — alpha = easeTemperaInOut(reveal * 2.4).
double temperaRevealAlpha(TemperaWordState state, double progress) {
  if (state == TemperaWordState.waiting) return 0;
  if (state == TemperaWordState.passed) return 0.82;
  return temperaEaseInOut(_clamp01(progress * 2.4));
}

// ---------------------------------------------------------------------------
// Composition geometry (blueprint temperaHatch.ts / temperaShapes.ts)
// ---------------------------------------------------------------------------

@immutable
class TemperaHatchSpec {
  const TemperaHatchSpec({
    required this.angle,
    required this.spacing,
    required this.width,
  });

  final double angle;
  final double spacing;
  final double width;
}

/// Blueprint buildHatchSpec (temperaHatch.ts:34-41): angle from 4 choices,
/// spacing from [9,13,18], width = max(0.8, spacing*(0.16+hash*0.14)).
TemperaHatchSpec buildTemperaHatchSpec(
  int seed,
  int salt,
  double scale,
) {
  final angleIndex = (temperaHash01(seed, 1, salt) * 4).floor().clamp(0, 3);
  final angle = const <double>[
    -math.pi / 4,
    math.pi / 4,
    -math.pi / 3,
    math.pi / 6,
  ][angleIndex];
  final density = (temperaHash01(seed, 2, salt) * 3).floor().clamp(0, 2);
  final spacing = const <double>[9, 13, 18][density] * scale;
  final width = math.max(0.8, spacing * (0.16 + temperaHash01(seed, 3, salt) * 0.14));
  return TemperaHatchSpec(angle: angle, spacing: spacing, width: width);
}

@immutable
class TemperaBlock {
  const TemperaBlock({
    required this.rect,
    required this.color,
    required this.hatch,
    required this.layer,
    required this.staggerMs,
  });

  final Rect rect;
  final Color color;
  final TemperaHatchSpec hatch;
  final int layer;
  final double staggerMs;
}

@immutable
class TemperaComposition {
  const TemperaComposition({
    required this.family,
    required this.blocks,
    required this.ink,
    required this.paper,
    required this.accent,
  });

  final String family;
  final List<TemperaBlock> blocks;
  final Color ink;
  final Color paper;
  final Color accent;

  /// Approximates the blueprint's back-buffer read (temperaDifferenceFilter.ts
  /// :52-88): pick the block under [point] as the local backdrop colour.
  Color backdropAt(Offset point, Color fallback) {
    for (var i = blocks.length - 1; i >= 0; i--) {
      if (blocks[i].rect.contains(point)) return blocks[i].color;
    }
    return fallback;
  }
}

/// Builds a deterministic block composition for a shot. The real blueprint
/// has 121 hand-authored compositions across 13 families (README.md:24); this
/// round reproduces the family split, palette logic and hatch specs, but the
/// per-family authored geometry is approximated by a seeded flow layout.
TemperaComposition buildTemperaComposition({
  required TemperaShot shot,
  required Size size,
  required Color ink,
  required Color paper,
  required Color accent,
  double scaleFactor = 1.0,
}) {
  final seed = _mixVisualizerSeed(shot.seed + shot.lineIndex * 131, 0x2c);
  final scale = math.max(0.5, math.min(size.width, size.height) / 360) * scaleFactor;
  final familyIndex = temperaShotFamilies.indexOf(shot.kind);
  final count = 3 + (temperaHash01(seed, 0, 0x11) * 3).floor();
  final blocks = <TemperaBlock>[];
  final palette = <Color>[ink, accent, paper, accent.withValues(alpha: 0.72)];

  for (var i = 0; i < count; i++) {
    final fx = temperaHash01(seed, i + 1, 0x21);
    final fy = temperaHash01(seed, i + 1, 0x22);
    final fw = 0.28 + temperaHash01(seed, i + 1, 0x23) * 0.42;
    final fh = 0.16 + temperaHash01(seed, i + 1, 0x24) * 0.38;
    final centerX = size.width * (0.12 + fx * 0.76);
    final centerY = size.height * (0.16 + fy * 0.68);
    final w = size.width * fw;
    final h = size.height * fh;
    blocks.add(TemperaBlock(
      rect: Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: w,
        height: h,
      ),
      color: palette[(i + familyIndex).remainder(palette.length)],
      hatch: buildTemperaHatchSpec(seed, i + 1, scale),
      layer: i,
      staggerMs: temperaStaggerStartMs(shot, i, count),
    ));
  }
  return TemperaComposition(
    family: shot.kind,
    blocks: blocks,
    ink: ink,
    paper: paper,
    accent: accent,
  );
}

/// Blueprint buildHatchLines (:124) with half-plane clipping, capped by
/// MAX_HATCH_LINES=320 (:30). Liang–Barsky segment/rect clipping in Dart.
List<Offset> buildTemperaHatchLines(
  Rect rect,
  TemperaHatchSpec spec, {
  int maxLines = 320,
}) {
  final result = <Offset>[];
  final dx = math.cos(spec.angle);
  final dy = math.sin(spec.angle);
  final nx = -dy;
  final ny = dx;
  final diag = _hypot(rect.width, rect.height);
  final half = diag / 2;
  final cx = rect.center.dx;
  final cy = rect.center.dy;
  final normalOffset = nx * cx + ny * cy;
  var emitted = 0;
  for (var step = -half ~/ spec.spacing; step <= half ~/ spec.spacing; step++) {
    if (emitted >= maxLines) break;
    final offset = normalOffset + step * spec.spacing;
    // Line: p = (offset*nx, offset*ny) + t*(dx,dy). Clip against rect.
    var t0 = -half * 2;
    var t1 = half * 2;
    void clip(double p, double q) {
      if (p.abs() < 1e-9) {
        if (q < 0) t1 = t0 - 1;
        return;
      }
      final r = q / p;
      if (p < 0) {
        if (r > t1) t1 = r;
      } else if (r < t0) {
        t0 = r;
      }
    }

    clip(-dx, offset * dx - rect.left);
    clip(dx, rect.right - offset * dx);
    clip(-dy, offset * dy - rect.top);
    clip(dy, rect.bottom - offset * dy);
    if (t0 >= t1) continue;
    result.add(Offset(offset * nx + t0 * dx, offset * ny + t0 * dy));
    result.add(Offset(offset * nx + t1 * dx, offset * ny + t1 * dy));
    emitted++;
  }
  return result;
}

// ---------------------------------------------------------------------------
// Music motion (blueprint temperaMusicMotion.ts:58-93) — CustomPainter approx
// ---------------------------------------------------------------------------

@immutable
class TemperaMusicMotionLayers {
  const TemperaMusicMotionLayers({
    required this.vignette,
    required this.glow,
    required this.lift,
    required this.stripe,
  });

  /// Peak edge alpha of the vignette (black at the corners).
  final double vignette;
  /// Centre alpha of the accent warm glow.
  final double glow;
  /// Uniform white (+) or black (-) lift; sign carried by the value.
  final double lift;
  /// Peak alpha of the fine horizontal stripes.
  final double stripe;

  double get maxAlpha => math.max(
        math.max(vignette, glow),
        math.max(lift.abs(), stripe),
      );
}

/// Port of the four over-composited layers in temperaMusicMotion.ts:72-90.
/// [timeSec] drives the sine drift (`uv.y*96 - uTime*2.1`); levels come from
/// the envelope approximation. `off` (smart-beat off / still image) hides the
/// whole pass (MIN_VISIBLE_ALPHA=0.004, :96).
TemperaMusicMotionLayers temperaMusicMotion({
  required FoliaEnvelopeSnapshot levels,
  required double timeSec,
  bool off = false,
  double bassStrength = 1,
  double vocalStrength = 1,
  double energyStrength = 1,
  double otherStrength = 1,
}) {
  if (off) {
    return const TemperaMusicMotionLayers(
      vignette: 0,
      glow: 0,
      lift: 0,
      stripe: 0,
    );
  }
  final bass = _clamp(levels.bass * bassStrength, 0, 2);
  final vocals = _clamp(levels.vocals * vocalStrength, 0, 2);
  final energy = _clamp(levels.energy * energyStrength, 0, 2);
  final other = _clamp(levels.other * otherStrength, 0, 2);
  // d = length(uv-0.5)*1.7 — the corner value (~1.2) drives the peak; the
  // per-pixel falloff is rendered by _TemperaScenePainter's radial gradient.
  const cornerD = 1.2;
  final vignette = _smoothstep(0.32, 1.22, cornerD) * bass * 0.40;
  final glow = math.pow(math.max(0.0, 1 - 0.5 * 0.9), 3.2) * vocals * 0.26;
  final lift = (energy - 0.42) * 0.20;
  // band = 0.5+0.5*sin(uv.y*96 - uTime*2.1); peak is 1.0.
  final stripe = other * 0.055;
  return TemperaMusicMotionLayers(
    vignette: vignette,
    glow: glow,
    lift: lift,
    stripe: stripe,
  );
}

// ---------------------------------------------------------------------------
// Ink flash (blueprint temperaInkFlash.ts:40-47, 249-304) — blur approx
// ---------------------------------------------------------------------------

/// FIXED blur sigma for the ink approximation (A-group lesson: never scale a
/// blur radius by audio energy — that re-rasterizes glyphs every frame).
const double temperaInkBlurSigma = 6.0;

@immutable
class TemperaInkBlot {
  const TemperaInkBlot({
    required this.offset,
    required this.radius,
    required this.alpha,
    required this.color,
  });

  final Offset offset;
  final double radius;
  final double alpha;
  final Color color;
}

/// Blueprint constants (temperaInkFlash.ts:40-47): INK_THRESHOLD=0.68,
/// FLASH_HOLD=0.16, FALL=0.09, ATTACK=0.015. The real shader decodes 16-bit
/// noise through fwidth and composites three premultiplied layers; without
/// GLSL we approximate with three deterministic blurred blobs driven by the
/// kick/snare approximation and an attack/hold/fall phase.
List<TemperaInkBlot> temperaInkFlash({
  required double timeSec,
  required FoliaEnvelopeSnapshot levels,
  required Size size,
  required Color ink,
  int seed = 0,
  double strength = 1,
  bool off = false,
}) {
  if (off) return const <TemperaInkBlot>[];
  const inkThreshold = 0.68;
  const attack = 0.015;
  const hold = 0.16;
  const fall = 0.09;
  final base = math.min(size.width, size.height);
  final blots = <TemperaInkBlot>[];
  final drivers = <double>[levels.kick, levels.snare, levels.drums];
  for (var layer = 0; layer < 3; layer++) {
    final drive = drivers[layer];
    if (drive < inkThreshold * 0.5) continue;
    // Phase over the attack/hold/fall cycle; the blueprint uses explicit drum
    // hit timestamps, which are unavailable in the Flutter approximation.
    final cycle = attack + hold + fall;
    final phase = ((timeSec + layer * 0.07) % cycle).abs();
    final envelope = phase < attack
        ? phase / attack
        : phase < attack + hold
            ? 1.0
            : (1 - (phase - attack - hold) / fall).clamp(0.0, 1.0);
    final alpha = _clamp01(drive * envelope * strength);
    if (alpha < 0.003) continue; // MIN_VISIBLE_ALPHA (:307)
    final fx = temperaHash01(seed, layer, 0x31 + layer);
    final fy = temperaHash01(seed, layer, 0x41 + layer);
    blots.add(TemperaInkBlot(
      offset: Offset(size.width * (0.15 + fx * 0.7), size.height * (0.15 + fy * 0.7)),
      radius: base * (0.12 + drive * 0.20),
      alpha: alpha * 0.5,
      color: layer == 0 ? Colors.black : ink,
    ));
  }
  return blots;
}

// ---------------------------------------------------------------------------
// Difference filter approximation (blueprint temperaDifferenceFilter.ts:49-100)
// ---------------------------------------------------------------------------

double _luminance(Color color) =>
    0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;

/// Blueprint step(distanceToInk+bias, distanceToPaper): choose whichever of
/// ink/paper contrasts MORE with the sampled backdrop (REC709 luminance).
/// Flutter has no back-buffer read, so callers feed a sampled/painted backdrop
/// colour; this is the documented approximation, not the GLSL original.
Color temperaPickTone({
  required Color backdrop,
  required Color ink,
  required Color paper,
  double bias = 0,
}) {
  final lum = _luminance(backdrop);
  final distInk = (lum - _luminance(ink)).abs();
  final distPaper = (lum - _luminance(paper)).abs();
  return distPaper >= distInk + bias ? paper : ink;
}

/// Blueprint sampleTint (:37-42): four-stop ramp across the filter bounds.
Color temperaSampleTint(
  double position,
  Color tintA,
  Color tintB,
  Color tintC,
  Color tintD,
) {
  final scaled = _clamp01(position) * 3;
  if (scaled < 1) return Color.lerp(tintA, tintB, scaled)!;
  if (scaled < 2) return Color.lerp(tintB, tintC, scaled - 1)!;
  return Color.lerp(tintC, tintD, scaled - 2)!;
}

// ---------------------------------------------------------------------------
// Font injection (mirrors still_stage.dart:157-185 / cadenza_stage.dart:848-900)
// ---------------------------------------------------------------------------

String _temperaFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first;
}

List<String> temperaFontFamilies(
  String style,
  String? customFamily,
  List<String> extraFallbacks,
) {
  final families = <String>[];
  void add(String? family) {
    if (family == null || family.isEmpty) return;
    if (!families.contains(family)) families.add(family);
  }

  add(customFamily);
  add(_temperaFontFamilyForStyle(style));
  for (final family in kPlayerFontFallback) {
    add(family);
  }
  for (final family in extraFallbacks) {
    add(family);
  }
  return families;
}

TextStyle temperaApplyLyricsFont(
  TextStyle base,
  FoliaLyricsFontSettings font, {
  required List<String> families,
}) {
  Color? resolved;
  if (base.color != null) {
    resolved = font.lyricsOpacity >= 1
        ? base.color
        : base.color!.withValues(alpha: base.color!.a * font.lyricsOpacity);
  }
  return base.copyWith(
    fontSize: base.fontSize == null ? null : base.fontSize! * font.fontScale,
    fontFamily: families.first,
    fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
    fontWeight: font.fontWeight == null
        ? base.fontWeight
        : FontWeight(font.fontWeight!),
    color: resolved,
  );
}

// ---------------------------------------------------------------------------
// Style entry (API contract — registered by the main session)
// ---------------------------------------------------------------------------

FoliaStageStyle temperaStageStyle() => FoliaStageStyle(
      id: 'tempera',
      label: '凝彩',
      builder: (context, stage) => TemperaStageWidget(stage: stage),
    );

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class TemperaStageWidget extends StatefulWidget {
  const TemperaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<TemperaStageWidget> createState() => _TemperaStageWidgetState();
}

class _TemperaStageWidgetState extends State<TemperaStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestFrame;

  int _anchorMs = 0;
  int _lastRawMs = -1;

  // Per-frame caches keyed by (shotIndex, seed, size). Cleared whenever the
  // tunings object identity changes in didUpdateWidget so a slider change is
  // reflected on the very next frame without re-resolving geometry every tick.
  int _cachedShotIndex = -1;
  int _cachedSeed = -1;
  Size _cachedSize = Size.zero;
  TemperaTuning _cachedTuning = TemperaTuning.defaults;
  TemperaGeoComposition? _cachedComposition;

  @override
  void didUpdateWidget(covariant TemperaStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.stage.bGroupTunings, widget.stage.bGroupTunings)) {
      _cachedShotIndex = -1;
      _cachedComposition = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestFrame = frame;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    super.dispose();
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return raw;
  }

  FoliaEnvelopeSnapshot _envelope(int nowMs) {
    // Graceful fallback: no envelope source and no analysis frame => zero,
    // which makes every approximation layer invisible instead of crashing.
    final source = widget.stage.envelopeSource;
    if (source != null) return source.sampleAt(Duration(milliseconds: nowMs));
    final bands = _latestFrame?.bands;
    if (bands == null) return FoliaEnvelopeSnapshot.zero;
    return approximateEnvelopes(bands);
  }

  /// All 22 tuning fields read from bGroupTunings. Fields with no Flutter-side
  /// consumption (texture pipeline / image assets) are still read here and
  /// annotated at their use site in build().
  TemperaTuning _temperaTunings() {
    final t = widget.stage.bGroupTunings;
    return TemperaTuning(
      cameraIntensity: t.d('tempera', 'cameraIntensity', 1),
      glyphMotion: t.d('tempera', 'glyphMotion', 1),
      wholeLineLyrics: t.b('tempera', 'wholeLineLyrics', false),
      glyphSettleStretch: t.d('tempera', 'glyphSettleStretch', 0.5),
      depthOfField: t.d('tempera', 'depthOfField', 1),
      depthPan: t.d('tempera', 'depthPan', 1),
      glyphDepth: t.d('tempera', 'glyphDepth', 1),
      colorMode: t.s('tempera', 'colorMode', 'duo'),
      showBlocks: t.b('tempera', 'showBlocks', true),
      showDecor: t.b('tempera', 'showDecor', true),
      showCornerMarks: t.b('tempera', 'showCornerMarks', true),
      textInversion: t.b('tempera', 'textInversion', true),
      layerImageFrequency: t.d('tempera', 'layerImageFrequency', 0.6),
      enableTransitions: t.b('tempera', 'enableTransitions', true),
      textureResolution: t.d('tempera', 'textureResolution', 1.5),
      postProcessEnabled: t.b('tempera', 'postProcessEnabled', true),
      postProcessTextureCompression:
          t.b('tempera', 'postProcessTextureCompression', false),
      postProcessGrain: t.d('tempera', 'postProcessGrain', 0.2),
      postProcessContrast: t.d('tempera', 'postProcessContrast', 0),
      postProcessRgbShift: t.d('tempera', 'postProcessRgbShift', 0),
      postProcessVignette: t.d('tempera', 'postProcessVignette', 0.85),
      postProcessLensDistortion: t.d('tempera', 'postProcessLensDistortion', 0.3),
    );
  }

  /// Backdrop hit-test over the enhanced geometry. Ray casting for polygons,
  /// normalised distance for ellipses; a point inside a hole returns paper.
  Color _backdropAt(
    TemperaGeoComposition composition,
    Offset point,
    Color fallback,
  ) {
    for (var i = composition.shapes.length - 1; i >= 0; i--) {
      final s = composition.shapes[i];
      bool inside;
      if (s.polygon.isEmpty &&
          s.ellipseCenter != null &&
          s.ellipseRadiusX != null &&
          s.ellipseRadiusY != null) {
        final dx = (point.dx - s.ellipseCenter!.dx) / s.ellipseRadiusX!;
        final dy = (point.dy - s.ellipseCenter!.dy) / s.ellipseRadiusY!;
        inside = dx * dx + dy * dy <= 1;
      } else {
        inside = false;
        for (var j = 0, k = s.polygon.length - 1;
            j < s.polygon.length;
            k = j++) {
          final a = s.polygon[j];
          final b = s.polygon[k];
          if ((a.dy > point.dy) != (b.dy > point.dy) &&
              point.dx < (b.dx - a.dx) * (point.dy - a.dy) /
                      (b.dy - a.dy) +
                  a.dx) {
            inside = !inside;
          }
        }
      }
      if (!inside) continue;
      for (final hole in s.holes) {
        var inHole = false;
        for (var j = 0, k = hole.length - 1; j < hole.length; k = j++) {
          final a = hole[j];
          final b = hole[k];
          if ((a.dy > point.dy) != (b.dy > point.dy) &&
              point.dx < (b.dx - a.dx) * (point.dy - a.dy) /
                      (b.dy - a.dy) +
                  a.dx) {
            inHole = !inHole;
          }
        }
        if (inHole) return composition.paper;
      }
      return s.color;
    }
    return fallback;
  }

  /// Returns the cached geometry for one shot, rebuilding only when the key
  /// (shot/seed/size/tunings) changes.
  TemperaGeoComposition _geometryFor(
    TemperaShot shot,
    int shotIndex,
    int seed,
    Size size,
    Color ink,
    Color paper,
    Color accent,
    TemperaTuning tuning,
  ) {
    final cached = _cachedComposition;
    if (cached != null &&
        _cachedShotIndex == shotIndex &&
        _cachedSeed == seed &&
        _cachedSize == size &&
        identical(_cachedTuning, tuning)) {
      return cached;
    }
    final generated = buildTemperaGeoComposition(
      kind: shot.kind,
      seed: _imul((seed + shot.lineIndex * 131) & 0xFFFFFFFF, 0x2c) & 0xFFFFFFFF,
      size: size,
      ink: ink,
      paper: paper,
      accent: accent,
      flowAngle: shot.flowAngle,
      colorMode: tuning.colorMode,
      showBlocks: tuning.showBlocks,
      showDecor: tuning.showDecor,
    );
    _cachedShotIndex = shotIndex;
    _cachedSeed = seed;
    _cachedSize = size;
    _cachedTuning = tuning;
    _cachedComposition = generated;
    return generated;
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    final size = MediaQuery.sizeOf(context);
    final width = math.max(size.width.floor(), 1).toDouble();
    final height = math.max(size.height.floor(), 1).toDouble();
    final lyrics = widget.stage.lyrics;
    if (lyrics.isEmpty) return const SizedBox.expand();

    final theme = widget.stage.theme.resolveForBrightness(
      Theme.of(context).brightness,
    );
    final tuning = _temperaTunings();
    final seed = temperaHashSeed(widget.stage.songId);
    final shots = compileTemperaShots(lyrics, seed: seed);
    final shotIndex = _activeShotIndex(shots, nowMs);
    if (shotIndex < 0) return const SizedBox.expand();
    final shot = shots[shotIndex];

    final stageSize = Size(width, height);
    final composition = _geometryFor(
      shot, shotIndex, seed, stageSize,
      theme.primary, theme.background, theme.accent, tuning,
    );
    final envelope = _envelope(nowMs);
    final timeSec = nowMs / 1000;
    // 4x4 uv grid of per-pixel music-motion samples; each cell renders as a
    // shader-backed rect in the painter (vignette/glow vary with distance).
    final samples = <TemperaMotionSample>[];
    for (var gy = 0; gy < 4; gy++) {
      for (var gx = 0; gx < 4; gx++) {
        samples.add(sampleTemperaMusicMotion(
          uv: Offset((gx + 0.5) / 4, (gy + 0.5) / 4),
          levels: envelope,
          timeSec: timeSec,
        ));
      }
    }
    final stamps = temperaInkStamps(
      timeSec: timeSec,
      levels: envelope,
      size: stageSize,
      accent: theme.accent,
      seed: seed,
    );

    final line = lyrics.lines[shot.lineIndex];
    final words = line.words.isEmpty
        ? <KaraokeWordTiming>[
            KaraokeWordTiming(
              text: line.text,
              startMs: line.startMs,
              endMs: line.endMs,
            ),
          ]
        : line.words;
    final families = temperaFontFamilies(
      widget.stage.lyricsFont.fontStyle,
      widget.stage.lyricsFont.customFontFamily,
      widget.stage.lyricsFont.fallbackFamilies,
    );

    final placements = layoutTemperaGlyphs(
      words: words,
      nowMs: nowMs,
      size: stageSize,
      seed: seed,
      fallbackColor: theme.primary,
      pickContrastColor: (position, wordIndex) {
        return pickTemperaTextColor(
          pixel: position,
          sampleBackdrop: (p) => _backdropAt(composition, p, theme.background),
          ink: theme.primary,
          paper: theme.background,
          textInversion: tuning.textInversion,
        );
      },
      glyphMotion: tuning.glyphMotion,
      glyphSettleStretch: tuning.glyphSettleStretch * 2,
      wholeLineLyrics: tuning.wholeLineLyrics,
      fontScale: tuning.glyphDepth,
    );

    final wordWidgets = <Widget>[];
    for (final pl in placements) {
      if (pl.alpha <= 0.01) continue;
      final style = temperaApplyLyricsFont(
        TextStyle(
          fontSize: pl.fontSize,
          fontWeight: FontWeight.w700,
          color: pl.color,
        ),
        widget.stage.lyricsFont,
        families: families,
      );
      // depthOfField / depthPan modulate the constant ghost displacement;
      // the layout already folds glyphDepth into its size/depth normalization.
      final ghostDelta = pl.ghostOffset * tuning.depthPan * tuning.depthOfField;
      wordWidgets.add(
        Positioned(
          left: pl.position.dx - pl.fontSize / 2,
          top: pl.position.dy - pl.fontSize / 2,
          child: Transform.rotate(
            angle: pl.rotation,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (pl.ghostAlpha > 0.01)
                  Opacity(
                    opacity: pl.ghostAlpha,
                    child: Transform.translate(
                      offset: ghostDelta,
                      child: Text(pl.grapheme, style: style),
                    ),
                  ),
                Opacity(opacity: pl.alpha, child: Text(pl.grapheme, style: style)),
              ],
            ),
          ),
        ),
      );
    }

    // Camera breathing + shot handoff (P1). The camera frames are applied to
    // the whole Stack; handoff overlays the entering shot during the first
    // `temperaShotHandoffSec` of a shot.
    final shotProgress = (nowMs - shot.startTime) /
        math.max(1.0, (shot.endTime - shot.startTime).toDouble());
    final lyricSpan = math.max(1.0, (shot.lyricEndTime - shot.startTime).toDouble());
    final revealDone = _clamp01((nowMs - shot.startTime) / lyricSpan);
    final camera = temperaCameraFrame(
      p: shotProgress,
      intensity: tuning.cameraIntensity,
      revealDone: revealDone,
    );

    final scene = Stack(
      children: <Widget>[
        if (tuning.showBlocks)
          CustomPaint(
            painter: _TemperaScenePainter(
              composition: composition,
              shotProgress: _clamp01(shotProgress),
              samples: samples,
              stamps: stamps,
              accent: theme.accent,
              showCornerMarks: tuning.showCornerMarks,
              vignetteStrength: tuning.postProcessVignette,
              grain: tuning.postProcessEnabled ? tuning.postProcessGrain : 0,
              rgbShift: tuning.postProcessEnabled ? tuning.postProcessRgbShift : 0,
              lensDistortion: tuning.postProcessEnabled
                  ? tuning.postProcessLensDistortion
                  : 0,
            ),
            size: Size.infinite,
          ),
        ...wordWidgets,
      ],
    );

    // Contrast is a cheap full-scene ColorFilter approximation; grain, rgb
    // shift and lens distortion are approximated inside the painter. Only wrap
    // in ColorFiltered when actually adjusting contrast — a transparent src
    // filter would erase the whole scene instead of being a no-op.
    Widget contrasted = scene;
    if (tuning.postProcessEnabled &&
        tuning.postProcessContrast.abs() > 0.001) {
      contrasted = ColorFiltered(
        colorFilter: ColorFilter.matrix(<double>[
          1 + tuning.postProcessContrast, 0, 0, 0,
          -tuning.postProcessContrast * 128,
          0, 1 + tuning.postProcessContrast, 0, 0,
          -tuning.postProcessContrast * 128,
          0, 0, 1 + tuning.postProcessContrast, 0,
          -tuning.postProcessContrast * 128,
          0, 0, 0, 1, 0,
        ]),
        child: scene,
      );
    }
    Widget result = SizedBox.expand(
      child: Transform.translate(
        offset: camera.offset * stageSize.width * tuning.depthPan,
        child: Transform.scale(
          scale: 1 + camera.scale,
          child: Transform.rotate(
            angle: camera.rotation,
            child: contrasted,
          ),
        ),
      ),
    );

    if (tuning.enableTransitions && shotIndex > 0) {
      final handoffMs = temperaShotHandoffSec(
            (shot.endTime - shot.startTime) / 1000.0,
          ) *
          1000;
      final sinceStart = nowMs - shot.startTime;
      if (sinceStart >= 0 && sinceStart < handoffMs) {
        final hp = _clamp01(sinceStart / handoffMs);
        final frame = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan,
          p: hp,
        );
        final enteringOpacity = frame.enterAlpha;
        if (enteringOpacity > 0.01) {
          result = Stack(
            children: <Widget>[
              result,
              Positioned.fill(
                child: Opacity(
                  opacity: enteringOpacity,
                  child: Transform.translate(
                    offset: Offset(
                      frame.offsetX * width,
                      frame.offsetY * height,
                    ),
                    child: scene,
                  ),
                ),
              ),
            ],
          );
        }
      }
    }

    // layerImageFrequency / textureResolution / postProcessTextureCompression
    // are read in _temperaTunings() but intentionally NOT fabricated here: the
    // blueprint needs Pixi's image-layer texture pool, absent in this Flutter
    // port. No fake visual effect is substituted.
    return result;
  }

  int _activeShotIndex(List<TemperaShot> shots, int nowMs) {
    for (var i = 0; i < shots.length; i++) {
      if (nowMs >= shots[i].startTime && nowMs < shots[i].endTime) return i;
    }
    if (shots.isEmpty) return -1;
    if (nowMs < shots.first.startTime) return 0;
    return shots.length - 1;
  }

  // Retained for parity with the pre-integration layout; the enhanced layout
  // module computes its own baseFontSize from the viewport and grapheme count.
  // ignore: unused_element
  double _chooseFontPx(double width, List<KaraokeWordTiming> words) {
    final graphemes = words.fold<int>(
      0,
      (sum, word) => sum + math.max(1, word.text.runes.length),
    );
    final base = _clamp(width * 0.086, 34, 94);
    final penalty = graphemes > 12
        ? math.min((graphemes - 12) * 1.8, 34)
        : 0.0;
    return _clamp(
      (base - penalty) * widget.stage.lyricsFont.fontScale,
      24,
      132,
    );
  }

  // ignore: unused_element
  double _glyphWidth(String text, double fontPx) {
    var total = 0.0;
    for (final rune in text.runes) {
      total += (rune >= 0x4E00 && rune <= 0x9FFF) ||
              (rune >= 0x3040 && rune <= 0x30FF) ||
              (rune >= 0xAC00 && rune <= 0xD7AF)
          ? fontPx
          : fontPx * 0.56;
    }
    return math.max(total, fontPx * 0.3);
  }
}

class _TemperaScenePainter extends CustomPainter {
  const _TemperaScenePainter({
    required this.composition,
    required this.shotProgress,
    required this.samples,
    required this.stamps,
    required this.accent,
    required this.showCornerMarks,
    required this.vignetteStrength,
    required this.grain,
    required this.rgbShift,
    required this.lensDistortion,
  });

  final TemperaGeoComposition composition;
  final double shotProgress;
  final List<TemperaMotionSample> samples;
  final List<TemperaInkStamp> stamps;
  final Color accent;
  final bool showCornerMarks;
  final double vignetteStrength;
  final double grain;
  final double rgbShift;
  final double lensDistortion;

  static const int _grid = 4;

  /// Build a polygon path with optional holes cut out.
  static Path _shapePath(TemperaGeoShape shape, {bool includeHoles = true}) {
    var path = Path();
    if (shape.polygon.isNotEmpty) {
      path.addPolygon(shape.polygon, true);
    } else if (shape.ellipseCenter != null &&
        shape.ellipseRadiusX != null &&
        shape.ellipseRadiusY != null) {
      path.addOval(Rect.fromCenter(
        center: shape.ellipseCenter!,
        width: shape.ellipseRadiusX! * 2,
        height: shape.ellipseRadiusY! * 2,
      ));
    }
    if (includeHoles) {
      for (final hole in shape.holes) {
        if (hole.length < 3) continue;
        final holePath = Path()..addPolygon(hole, true);
        path = Path.combine(PathOperation.difference, path, holePath);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Real geometry: polygons / ellipses / holes + animated blocks.
    for (final shape in composition.shapes) {
      final ease = easeTemperaEnter(
        _clamp01((shotProgress - shape.delayFraction) /
            math.max(0.001, shape.spanFraction)),
      );
      final alpha = _clamp01(ease * 0.94);
      if (alpha <= 0.002) continue;
      final scale = 1 + shape.grow * ease;
      final offset = Offset(
        shape.enterDX * size.width * (1 - ease) +
            shape.drift * math.sin(shotProgress * math.pi * 2 +
                shape.driftPhase * math.pi * 2),
        shape.enterDY * size.height * (1 - ease),
      );
      final bounds = _shapePath(shape).getBounds();
      final center = bounds.center;
      canvas.save();
      canvas.translate(center.dx + offset.dx, center.dy + offset.dy);
      canvas.scale(scale, scale);
      canvas.translate(-center.dx, -center.dy);

      final path = _shapePath(shape);
      final paint = Paint()
        ..color = shape.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;
      if (composition.gradient.length >= 2) {
        paint.shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: composition.gradient,
        ).createShader(bounds);
      }
      canvas.drawPath(path, paint);

      if (shape.hatch && shape.hatchSpacing > 0.5) {
        canvas.save();
        canvas.clipPath(path);
        final hatchPaint = Paint()
          ..color = composition.ink.withValues(alpha: 0.16)
          ..strokeWidth = shape.hatchWidth;
        final dx = math.cos(shape.hatchAngle);
        final dy = math.sin(shape.hatchAngle);
        final nx = -dy;
        final ny = dx;
        final diag = _hypot(bounds.width, bounds.height);
        final normalCenter = nx * center.dx + ny * center.dy;
        var emitted = 0;
        for (var step = -(diag / 2 / shape.hatchSpacing).floor();
            step <= (diag / 2 / shape.hatchSpacing).floor() && emitted < 320;
            step++) {
          final o = normalCenter + step * shape.hatchSpacing;
          final a = Offset(o * nx - diag * dx, o * ny - diag * dy);
          final b = Offset(o * nx + diag * dx, o * ny + diag * dy);
          canvas.drawLine(a, b, hatchPaint);
          emitted++;
        }
        canvas.restore();
      }
      canvas.restore();
    }

    // 2. Per-cell music motion: 4x4 uv-grid samples rendered as shader rects.
    final cw = size.width / _grid;
    final ch = size.height / _grid;
    for (var gy = 0; gy < _grid; gy++) {
      for (var gx = 0; gx < _grid; gx++) {
        final s = samples[gy * _grid + gx];
        final cell = Rect.fromLTWH(gx * cw, gy * ch, cw, ch);
        final vAlpha = _clamp01(s.vignette * vignetteStrength / 0.85);
        if (vAlpha > 0.001) {
          canvas.drawRect(
            cell,
            Paint()
              ..shader = RadialGradient(
                center: Alignment.center,
                radius: 0.82,
                colors: <Color>[
                  const Color(0x00000000),
                  Color(0xFF000000).withValues(alpha: vAlpha),
                ],
                stops: const <double>[0.32, 1],
              ).createShader(cell),
          );
        }
        if (s.glow > 0.001) {
          canvas.drawRect(
            cell,
            Paint()
              ..shader = RadialGradient(
                center: Alignment.center,
                radius: 0.7,
                colors: <Color>[
                  accent.withValues(alpha: _clamp01(s.glow)),
                  accent.withValues(alpha: 0),
                ],
              ).createShader(cell),
          );
        }
        if (s.lift.abs() > 0.001) {
          canvas.drawRect(
            cell,
            Paint()
              ..color = (s.lift > 0 ? Colors.white : Colors.black)
                  .withValues(alpha: _clamp01(s.lift.abs())),
          );
        }
        if (s.stripe > 0.001) {
          final stripePaint = Paint()
            ..color = Colors.white.withValues(alpha: s.stripe * 0.5)
            ..strokeWidth = 1;
          final step = math.max(4.0, ch / 24);
          for (var y = gy * ch + step / 2; y < (gy + 1) * ch; y += step) {
            canvas.drawLine(Offset(cell.left, y), Offset(cell.right, y), stripePaint);
          }
        }
      }
    }

    // 3. Ink stamps (enhanced module).
    for (final stamp in stamps) {
      canvas.drawCircle(
        stamp.center,
        stamp.radius,
        Paint()
          ..color = stamp.color.withValues(alpha: stamp.alpha)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            temperaInkBlurSigma,
          ),
      );
    }

    // 3b. Post-process approximations: deterministic grain, rgb shift,
    // lens-distortion edge darkening. Contrast is handled by ColorFiltered.
    if (grain > 0.001) {
      final rnd = _InkRandomLike(seed: 0x51);
      final grainPaint = Paint()..strokeWidth = 1;
      final step = math.max(6.0, 26.0 - grain * 18);
      for (var y = 0.0; y < size.height; y += step) {
        for (var x = 0.0; x < size.width; x += step) {
          final a = rnd.next() * grain * 0.09;
          grainPaint.color = Colors.white.withValues(alpha: a);
          canvas.drawPoints(PointMode.points, <Offset>[Offset(x, y)], grainPaint);
        }
      }
    }
    if (rgbShift > 0.001) {
      final shift = rgbShift * 6;
      final shiftPaint = Paint()
        ..color = const Color(0x40FF0000)
        ..blendMode = BlendMode.screen;
      canvas.drawRect(
        Rect.fromLTWH(shift, 0, size.width, size.height),
        shiftPaint,
      );
      shiftPaint.color = const Color(0x400000FF);
      canvas.drawRect(
        Rect.fromLTWH(-shift, 0, size.width, size.height),
        shiftPaint,
      );
    }
    if (lensDistortion > 0.001) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 0.78,
            colors: <Color>[
              const Color(0x00000000),
              Colors.black.withValues(alpha: _clamp01(lensDistortion) * 0.12),
            ],
            stops: const <double>[0.6, 1],
          ).createShader(Offset.zero & size),
      );
    }

    // 4. Corner marks from the enhanced module.
    for (final mark in temperaCornerMarks(
      size: size,
      unusedColor: null,
      showCornerMarks: showCornerMarks,
    )) {
      canvas.drawLine(
        mark.a,
        mark.b,
        Paint()
          ..color = composition.ink.withValues(alpha: mark.alpha * 0.7)
          ..strokeWidth = mark.width,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TemperaScenePainter old) => true;
}

/// Tiny deterministic LCG for grain points (no global random state).
class _InkRandomLike {
  _InkRandomLike({required int seed})
      : _state = (seed == 0 ? 1 : seed) & 0xFFFFFFFF;

  int _state;

  double next() {
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return _state / 4294967296;
  }
}

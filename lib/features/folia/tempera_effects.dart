import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';

/// Per-pixel strength of the four tempera music-motion layers.
///
/// Blueprint: `temperaMusicMotion.ts:64-92`. [lift] is the signed value from
/// `:84`; its sign selects white (+) vs black (-) in the over composite, while
/// `lift.abs()` is the layer alpha. The other three fields are 0..1 alphas.
@immutable
class TemperaMotionSample {
  const TemperaMotionSample({
    required this.vignette,
    required this.glow,
    required this.lift,
    required this.stripe,
  });

  /// `smoothstep(0.32, 1.22, d) * bass * 0.40` (`:74`).
  final double vignette;

  /// `pow(max(0, 1 - d*0.9), 3.2) * vocals * 0.26` (`:79`), per-pixel d.
  final double glow;

  /// `(energy - 0.42) * 0.20` (`:84`), signed.
  final double lift;

  /// `(0.5 + 0.5*sin(uv.y*96 - timeSec*2.1)) * other * 0.055` (`:89-90`).
  final double stripe;
}

double _clamp(double value, double min, double max) =>
    value < min ? min : value > max ? max : value;

double _smoothstep(double edge0, double edge1, double x) {
  final t = _clamp((x - edge0) / (edge1 - edge0), 0, 1);
  return t * t * (3 - 2 * t);
}

/// Samples the four over-composited music-motion layers at one viewport uv.
///
/// `d = length(uv - 0.5) * 1.7` is evaluated per pixel (blueprint `:67`), unlike
/// the older constant-corner approximation in `tempera_stage.dart`.
/// Frequency mapping follows blueprint `:190-196`: `pad` stands in for harmony,
/// `energy = max(pad, vocalBody * 0.9)` (not the raw `levels.energy`), and the
/// glow uses `levels.vocals` while the fine stripe uses `levels.other`.
TemperaMotionSample sampleTemperaMusicMotion({
  required Offset uv,
  required FoliaEnvelopeSnapshot levels,
  required double timeSec,
  bool off = false,
}) {
  if (off) {
    return const TemperaMotionSample(
      vignette: 0,
      glow: 0,
      lift: 0,
      stripe: 0,
    );
  }

  final d = math.sqrt(
        math.pow(uv.dx - 0.5, 2).toDouble() +
            math.pow(uv.dy - 0.5, 2).toDouble(),
      ) *
      1.7;
  final bass = _clamp(levels.bass, 0, 2);
  final vocals = _clamp(levels.vocals, 0, 2);
  final energy = _clamp(
    math.max(levels.pad, levels.vocalBody * 0.9),
    0,
    2,
  );
  final other = _clamp(levels.other, 0, 2);

  final vignette = _smoothstep(0.32, 1.22, d) * bass * 0.40;
  final glow =
      math.pow(math.max(0.0, 1 - d * 0.9), 3.2).toDouble() * vocals * 0.26;
  final lift = (energy - 0.42) * 0.20;
  final band = 0.5 + 0.5 * math.sin(uv.dy * 96 - timeSec * 2.1);
  final stripe = band * other * 0.055;

  return TemperaMotionSample(
    vignette: _clamp(vignette, 0, 1),
    glow: _clamp(glow, 0, 1),
    lift: lift,
    stripe: _clamp(stripe, 0, 1),
  );
}

/// One blurred ink deposit; the caller paints it with `MaskFilter.blur`.
@immutable
class TemperaInkStamp {
  const TemperaInkStamp({
    required this.center,
    required this.radius,
    required this.alpha,
    required this.color,
  });

  final Offset center;
  final double radius;
  final double alpha;
  final Color color;
}

// Blueprint temperaInkFlash.ts:35-49.
const double _hitFloor = 0.4;
const double _hitGap = 0.2;
const double _flashAttack = 0.015;
const double _flashHold = 0.16;
const double _flashFall = 0.09;
const double _flashAlpha = 0.28;
const double _stainAlpha = 0.07;
const double _inkThreshold = 0.68;
const double _stainLift = 0.9;
const double _minVisibleAlpha = 0.003;
const int _textureH = 320;

/// Mirrors `seededRandom` (temperaInkFlash.ts:54-60): LCG with uint32 wrap.
class _InkRandom {
  _InkRandom(int seed)
      : _state = ((seed * 2654435761 + 12345) & 0xffffffff) == 0
            ? 1
            : ((seed * 2654435761 + 12345) & 0xffffffff);

  int _state;

  double next() {
    _state = (_state * 1664525 + 1013904223) & 0xffffffff;
    return _state / 4294967296;
  }
}

double _flashEnvelope(double age) {
  if (age < 0) return 0;
  if (age < _flashAttack) return age / _flashAttack;
  if (age < _flashAttack + _flashHold) return 1;
  return math.exp(-(age - _flashAttack - _flashHold) / _flashFall);
}

/// Approximates the blueprint's flash + resting stain as blurred stamps.
///
/// `FoliaEnvelopeSnapshot` has no drum-hit timestamps, so kick/snare drive the
/// current 0.2 s slot (`timeSec` modulo `_hitGap`) and the hat is intentionally
/// never a candidate (blueprint `:204` excludes `DRUM_HAT`). Strength below
/// `_hitFloor` and repeated hits inside `_hitGap` are likewise excluded
/// (`:204-208`). The 16-bit fBm noise field is replaced by deterministic LCG
/// placement; `_inkThreshold` controls the approximate blot coverage, matching
/// the blueprint's ~30%-inked field (`:46-47`).
List<TemperaInkStamp> temperaInkStamps({
  required double timeSec,
  required FoliaEnvelopeSnapshot levels,
  required Size size,
  required Color accent,
  int seed = 0,
  double strength = 1,
  bool off = false,
}) {
  if (off || strength <= 0) return const <TemperaInkStamp>[];
  if (timeSec < 0) {
    // A hit in the future has no flash envelope (blueprint :228).
    return <TemperaInkStamp>[];
  }

  final int slot = (timeSec / _hitGap).floor();
  final slotStart = slot * _hitGap;
  final age = timeSec - slotStart;
  final envelope = _flashEnvelope(age);

  final drivers = <double>[levels.kick, levels.snare];
  final picked = <int>[];
  for (var i = 0; i < drivers.length; i++) {
    if (drivers[i] >= _hitFloor) picked.add(i);
  }
  // Only one hit per 0.2 s slot: reject a second candidate in the same slot.
  if (picked.length > 1) picked.removeRange(1, picked.length);

  final lift = picked.isEmpty ? 0.0 : envelope;
  final stamps = <TemperaInkStamp>[];
  final diagonal = math.sqrt(
    size.width * size.width + size.height * size.height,
  );
  final shortSide = math.min(size.width, size.height);

  // Resting water stain: STAIN_ALPHA * min(1, strength) * (1 - STAIN_LIFT*lift)
  // (blueprint :448). It is wiped away by up to 90% during a flash.
  final stainAlpha = _stainAlpha *
      math.min(1.0, strength) *
      (1 - _stainLift * _clamp(lift, 0, 1));
  if (stainAlpha >= _minVisibleAlpha) {
    final random = _InkRandom(seed + 7919);
    final drift = timeSec * shortSide * 0.006; // blueprint :447
    stamps.add(TemperaInkStamp(
      center: Offset(
        size.width * random.next(),
        size.height * random.next() - drift,
      ),
      radius: diagonal * (0.18 + (1 - _inkThreshold) * 0.25),
      alpha: stainAlpha,
      color: accent,
    ));
  }

  if (picked.isEmpty) return stamps;

  final layer = picked.first;
  final flashAlpha = envelope * _flashAlpha * strength;
  if (flashAlpha < _minVisibleAlpha) return stamps;

  // One texture pick + placement per hit (blueprint :436-441). The shader's
  // rotation/mirror is unrepresentable in a circle, but the seeded placement
  // and diagonal-cover scale keep the silhouette deterministic and full-bleed.
  final seedBase = seed + slot * 7919 + layer * 104729;
  final random = _InkRandom(seedBase);
  random.next(); // texture slot choice; all four use the same placement rules.
  final cover = diagonal / _textureH; // blueprint :418
  final rotationJitter = (random.next() - 0.5) * 0.7;
  final scaleJitter = 1 + random.next() * 0.15;
  final mirror = random.next() < 0.5 ? -1.0 : 1.0;
  stamps.add(TemperaInkStamp(
    center: Offset(
      size.width * (0.5 + (random.next() - 0.5) * 0.55 * mirror),
      size.height * (0.5 + (random.next() - 0.5) * 0.55),
    ),
    radius: math.min(
          diagonal * 0.5,
          _textureH * cover * scaleJitter * (0.16 + 0.04 * rotationJitter.abs()),
        ) *
        (0.85 + 0.15 * drivers[layer]),
    alpha: _clamp(flashAlpha, 0, 1),
    color: accent,
  ));

  return stamps;
}

/// Blueprints `backLuminance` (temperaDifferenceFilter.ts:52-59): undo Pixi's
/// premultiplied alpha, REC709 luminance, then treat transparent backdrop as
/// the paper luminance.
double _backdropLuminance(Color raw, double paperLuminance) {
  // Flutter's Color channels are already 0..1 floats (ColorSpace.sRGB).
  final alpha = _clamp(raw.a, 0, 1);
  final invAlpha = 1 / math.max(alpha, 1e-4);
  // Undo premultiplication like backLuminance in temperaDifferenceFilter.ts:55.
  final straightR = _clamp(raw.r * invAlpha, 0, 1);
  final straightG = _clamp(raw.g * invAlpha, 0, 1);
  final straightB = _clamp(raw.b * invAlpha, 0, 1);
  final lum = 0.2126 * straightR + 0.7152 * straightG + 0.0722 * straightB;
  final mixIn = _clamp(alpha * 3, 0, 1);
  return paperLuminance + (lum - paperLuminance) * mixIn;
}

double _rec709(Color color) =>
    0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;

/// Picks ink or paper by luminance contrast against the sampled backdrop.
///
/// Blueprint `:49-89`: a 5-tap weighted average (centre 0.4, four neighbours
/// 0.15 each, 0.004 uv offset), premultiply undo, alpha normalisation and
/// `step(distanceToInk + bias, distanceToPaper)`. With [textInversion] false
/// the simplified path returns [ink] directly; gradient tinting stays with the
/// main session.
Color pickTemperaTextColor({
  required Offset pixel,
  required Color Function(Offset pixel) sampleBackdrop,
  required Color ink,
  required Color paper,
  bool textInversion = true,
  double bias = 0,
}) {
  if (!textInversion) return ink;

  const tap = 0.004;
  final paperLuminance = _rec709(paper);
  final inkLuminance = _rec709(ink);
  final lum = _backdropLuminance(sampleBackdrop(pixel), paperLuminance) * 0.4 +
      _backdropLuminance(
            sampleBackdrop(Offset(pixel.dx + tap, pixel.dy)),
            paperLuminance,
          ) *
          0.15 +
      _backdropLuminance(
            sampleBackdrop(Offset(pixel.dx - tap, pixel.dy)),
            paperLuminance,
          ) *
          0.15 +
      _backdropLuminance(
            sampleBackdrop(Offset(pixel.dx, pixel.dy + tap)),
            paperLuminance,
          ) *
          0.15 +
      _backdropLuminance(
            sampleBackdrop(Offset(pixel.dx, pixel.dy - tap)),
            paperLuminance,
          ) *
          0.15;

  final distanceToPaper = (lum - paperLuminance).abs();
  final distanceToInk = (lum - inkLuminance).abs();
  return distanceToPaper >= distanceToInk + bias ? paper : ink;
}

/// One vector corner-registration segment; the caller strokes it directly.
@immutable
class TemperaCornerMark {
  const TemperaCornerMark({
    required this.a,
    required this.b,
    required this.alpha,
    required this.width,
  });

  final Offset a;
  final Offset b;
  final double alpha;
  final double width;
}

/// Pure vector corner marks from temperaOverlay.ts:33-41.
///
/// [unusedColor] is a reserved compatibility placeholder (the main session
/// passes null); the blueprint's colour is applied by the caller's stroke.
List<TemperaCornerMark> temperaCornerMarks({
  required Size size,
  required Color? unusedColor,
  required bool showCornerMarks,
}) {
  if (!showCornerMarks) return const <TemperaCornerMark>[];
  // [unusedColor] is retained only for API compatibility with the main session.

  const arm = 14.0;
  const alpha = 0.5;
  const width = 1.5;
  final paddingX = math.max(28.0, size.width * 0.045);
  final paddingY = math.max(28.0, size.height * 0.045);
  final right = size.width - paddingX;
  final bottom = size.height - paddingY;

  return <TemperaCornerMark>[
    TemperaCornerMark(
      a: Offset(paddingX, paddingY + arm),
      b: Offset(paddingX, paddingY),
      alpha: alpha,
      width: width,
    ),
    TemperaCornerMark(
      a: Offset(paddingX, paddingY),
      b: Offset(paddingX + arm, paddingY),
      alpha: alpha,
      width: width,
    ),
    TemperaCornerMark(
      a: Offset(right - arm, bottom),
      b: Offset(right, bottom),
      alpha: alpha,
      width: width,
    ),
    TemperaCornerMark(
      a: Offset(right, bottom),
      b: Offset(right, bottom - arm),
      alpha: alpha,
      width: width,
    ),
  ];
}

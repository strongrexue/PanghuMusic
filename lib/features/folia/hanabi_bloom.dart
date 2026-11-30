import 'dart:math' as math;

import 'package:flutter/material.dart';

// Folia hanabi — bloom structure + flash dual-core helpers.
// Blueprint evidence (read-only):
//   hanabi/mg/glow.ts:10-17                 BASE strength/threshold/knee/levels/spread/tint
//   hanabi/hanabiScreenBloom.ts:17-64       chorus ramp + .45/.9 strength mix
//   pixi/bloomFilter.ts:19-50               level-1 soft-knee prefilter
//   pixi/bloomFilter.ts:52-81               8-tap tent upsample weights
//   pixi/bloomFilter.ts:83-105              combine / peak hue-preserving clamp
//   hanabi/mg/burstPlan.ts:654-663          flash halo + WHITE core
//   hanabi/mg/fireworks.ts:39-69            flash uses glow texture in additive pool
// The lumiereScaleMask/LUMIERE_NEUTRAL_OFFSET lines at pixi/bloomFilter.ts:5-8
// are inert dead code and were ignored.

/// Bloom parameters equivalent to `glow.ts:10-17` + `hanabiScreenBloom.ts:17-64`.
@immutable
class HanabiBloomSpec {
  const HanabiBloomSpec({
    required this.threshold,
    required this.knee,
    required this.levels,
    required this.spread,
    required this.strength,
    required this.chorusWeight,
  });

  final double threshold;
  final double knee;
  final int levels;
  final double spread;
  final double strength;
  final double chorusWeight;
}

/// One flash draw item; the caller merges these into the particle pool.
@immutable
class HanabiFlashCore {
  const HanabiFlashCore({
    required this.center,
    required this.size,
    required this.alpha,
    required this.color,
    required this.isWhiteCore,
  });

  final Offset center;
  final double size;
  final double alpha;
  final Color color;
  final bool isWhiteCore;
}

double _clamp01(double value) {
  if (!value.isFinite) return 0.0;
  if (value <= 0) return 0.0;
  if (value >= 1) return 1.0;
  return value;
}

double _clampRange(double value, double lo, double hi) {
  if (!value.isFinite) return lo;
  if (value < lo) return lo;
  if (value > hi) return hi;
  return value;
}

double _positiveOrZero(double value) =>
    value.isFinite && value > 0 ? value : 0.0;

int _byte(double value) {
  final v = (value * 255).round();
  if (v < 0) return 0;
  if (v > 255) return 255;
  return v;
}

/// Frame bloom strength: `.45 * baseGlow + .9 * chorusBloom * weight`.
///
/// With the existing tuning defaults `baseGlow = .8`, this is the `.36`
/// constant floor plus the smoothed chorus term (`hanabiScreenBloom.ts:63-64`).
double hanabiBloomStrengthV2({
  required double baseGlow,
  required double chorusBloom,
  required double chorusWeight,
}) {
  return _positiveOrZero(baseGlow) * 0.45 +
      _positiveOrZero(chorusBloom) * 0.9 * _clamp01(chorusWeight);
}

/// Soft-knee brightness extraction, returning a 0..1 contribution factor.
///
/// `bloomFilter.ts:41-46`: `br = max(rgb)`, `knee = max(knee, 1e-4)`,
/// `soft = clamp(br - threshold + knee, 0, 2knee)`, `soft = soft²/(4knee)`,
/// `contrib = max(soft, br - threshold) / max(br, 1e-4)`.
double hanabiBloomSoftKnee(double brightness, double threshold, double knee) {
  if (!brightness.isFinite || brightness <= 0) return 0.0;
  if (!threshold.isFinite || !knee.isFinite) return 0.0;

  final br = brightness;
  final k = math.max(knee, 1e-4);
  final soft = _clampRange(br - threshold + k, 0.0, 2.0 * k);
  final softContribution = (soft * soft) / (4.0 * k);
  final contribution =
      math.max(softContribution, br - threshold) / math.max(br, 1e-4);
  return _clamp01(contribution);
}

/// Normalized 8-tap tent weights, matching `bloomFilter.ts:69-77`.
///
/// Offsets: `(-2,0),(-1,1),(0,2),(1,1),(2,0),(1,-1),(0,-2),(-1,-1)`;
/// raw weights `1,2,1,2,1,2,1,2`, divided by 12 (sums to exactly 1).
List<double> hanabiBloomTentWeights() {
  return List<double>.unmodifiable(const <double>[
    1.0 / 12.0,
    2.0 / 12.0,
    1.0 / 12.0,
    2.0 / 12.0,
    1.0 / 12.0,
    2.0 / 12.0,
    1.0 / 12.0,
    2.0 / 12.0,
  ]);
}

/// Add bloom while preserving hue at high intensity (`bloomFilter.ts:94-103`).
///
/// `glow` is already tinted/strength-scaled by the caller; [a] is the base
/// alpha (`base.a` in the shader). `rgb = base + glow*(1 - a*.5)`; when
/// `peak = max(rgb) > 1`, scale the whole vector by `1/peak` then mix 20%
/// toward white by `0.2*(1 - 1/peak)` instead of hard channel clipping.
Color hanabiBloomCombine(Color base, Color glow, double a) {
  final baseAlpha = _clamp01(a);
  final addFactor = 1.0 - baseAlpha * 0.5;

  final gr = _clamp01(glow.r);
  final gg = _clamp01(glow.g);
  final gb = _clamp01(glow.b);

  var r = _clamp01(base.r) + gr * addFactor;
  var g = _clamp01(base.g) + gg * addFactor;
  var b = _clamp01(base.b) + gb * addFactor;

  final peak = math.max(r, math.max(g, b));
  if (peak > 1.0) {
    final toWhite = 0.2 * (1.0 - 1.0 / peak);
    final keep = 1.0 - toWhite;
    r = (r / peak) * keep + toWhite;
    g = (g / peak) * keep + toWhite;
    b = (b / peak) * keep + toWhite;
  }

  r = _clamp01(r);
  g = _clamp01(g);
  b = _clamp01(b);

  final maxGlow = math.max(gr, math.max(gg, gb));
  final resultAlpha = baseAlpha + maxGlow * (1.0 - baseAlpha);
  final alpha = _clamp01(math.max(resultAlpha, math.max(r, math.max(g, b))));

  return Color.fromARGB(
    _byte(alpha),
    _byte(r),
    _byte(g),
    _byte(b),
  );
}

/// Flash halo + WHITE core (`burstPlan.ts:658-662`).
///
/// [size] is the flash item size and [alpha] is the already-computed frame
/// alpha. The blueprint's `k` is recovered from the post-ignition alpha
/// (`alpha = (1-k)²`) as `k = 1 - sqrt(alpha)`; halo is
/// `size*(.55 + .6*sqrt(k))` at `alpha*.55`, core is
/// `size*.35*(1 - k*.6)` at full alpha with a white tint.
List<HanabiFlashCore> hanabiFlashCores({
  required Offset center,
  required double size,
  required double alpha,
  required Color tint,
}) {
  final a = _clamp01(alpha);
  final baseSize = size.isFinite && size > 0 ? size : 0.0;
  final k = 1.0 - math.sqrt(a);
  final haloSize = baseSize * (0.55 + 0.6 * math.sqrt(k));
  final coreSize = baseSize * 0.35 * (1.0 - k * 0.6);

  return <HanabiFlashCore>[
    HanabiFlashCore(
      center: center,
      size: haloSize,
      alpha: a * 0.55,
      color: tint,
      isWhiteCore: false,
    ),
    HanabiFlashCore(
      center: center,
      size: coreSize,
      alpha: a,
      color: const Color(0xFFFFFFFF),
      isWhiteCore: true,
    ),
  ];
}

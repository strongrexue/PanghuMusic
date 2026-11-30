import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Tempera (凝彩) paragraph-transition and shot-camera math.
///
/// Pure, seek-stable functions ported from the read-only Folia blueprint:
///   temperaMotionEasing.ts:4-48   — clamp01 / cubic-bezier solver / easings
///   temperaTransitions.ts:38-92   — block-wipe / camera-pan / shape-carry
///   temperaCamera.ts:10-65        — shot camera amount + deterministic breath
///   temperaShotFrame.ts:52-58     — shot handoff = paced duration
///   temperaSceneFrame.ts:34-36    — trans. duration = clamp(0.35, 1, ...)
///
/// No state, no randomness: every frame is a function of its progress alone.

/// CSS-style cubic-bezier timing: 12 bisection iterations solve x -> t, then
/// sample y. Exact at value 0 and 1 (temperaMotionEasing.ts:14-33).
double temperaCubicBezier(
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

double _cubicCoordinate(double p1, double p2, double t) {
  final inverse = 1 - t;
  return 3 * inverse * inverse * t * p1 +
      3 * inverse * t * t * p2 +
      t * t * t;
}

/// Long, soft deceleration: cubic-bezier(0.22, 1, 0.36, 1)
/// (temperaMotionEasing.ts:40).
double easeTemperaEnter(double value) =>
    temperaCubicBezier(0.22, 1, 0.36, 1, value);

/// Symmetric in-out: cubic-bezier(0.62, 0, 0.32, 1)
/// (temperaMotionEasing.ts:41). Drives all three paragraph transitions.
double easeTemperaInOut(double value) =>
    temperaCubicBezier(0.62, 0, 0.32, 1, value);

/// Mild anticipation, c = 1.42 (temperaMotionEasing.ts:44-48).
double easeTemperaSoftBack(double value) {
  final t = _clamp01(value);
  const c = 1.42;
  final u = t - 1;
  return 1 + (c + 1) * u * u * u + c * u * u;
}

double _clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

/// Paragraph transition kinds (types.ts:157-162).
enum TemperaTransitionKind { blockWipe, cameraPan, shapeCarry }

/// One pose of a paragraph boundary.
///
/// [p] spans the *whole* boundary: 0..0.5 is the outgoing (exit) composition,
/// 0.5..1 the incoming (enter) one. The swap happens at p=0.5, mirroring the
/// blueprint's 0..2 wipe travel where 1 is full cover
/// (temperaTransitions.ts:49-58). Both alphas are always present so a caller
/// can pick the side it is currently drawing.
///
/// Because the API carries no flow angle, the flow vector is fixed to +X
/// (flowAngle = 0: cos = 1, sin = 0), so all travel lives in [offsetX].
class TemperaTransitionFrame {
  final TemperaTransitionKind kind;

  /// 0..2 sweep: 0..1 exit, 1..2 enter (1 = full cover).
  final double wipe;

  /// Viewport-fraction displacement along the flow vector.
  final double offsetX;
  final double offsetY;

  final double scale;
  final double blurSigma;
  final double exitAlpha;
  final double enterAlpha;

  const TemperaTransitionFrame({
    required this.kind,
    required this.wipe,
    required this.offsetX,
    required this.offsetY,
    required this.scale,
    required this.blurSigma,
    required this.exitAlpha,
    required this.enterAlpha,
  });
}

/// Resolve a paragraph-boundary frame at progress [p] (0..1).
///
/// Formulas are the blueprint's exit/enter effect frames
/// (temperaTransitions.ts:38-92), with the boundary split into two halves:
///   exit linear = clamp01(p * 2), enter linear = clamp01((p - 0.5) * 2)
///   eased = easeTemperaInOut(linear)
///
/// - block-wipe: the scene stays put and opaque; only the wipe sweeps 0..2.
/// - camera-pan: exit offset = +eased*0.5, enter = -(1-eased)*0.5;
///   exit alpha holds until linear 0.72 then fades over 0.28; enter alpha
///   ramps over its first 0.3; scale = 1 + away*0.03.
/// - shape-carry: drift = (exit ? eased : eased-1)*0.09;
///   away = exit ? eased : 1-eased; scale = 1+away*0.07;
///   exit alpha fades after linear 0.55 over 0.45, enter ramps over 0.45;
///   blur = away*6.
TemperaTransitionFrame temperaTransitionFrame({
  required TemperaTransitionKind kind,
  required double p,
}) {
  final progress = _clamp01(p);
  final isExit = progress <= 0.5;
  // Exit and enter progress are independent so both alphas are correct at the
  // p=0.5 boundary (exit fully faded, enter not yet faded in).
  final exitLinear = _clamp01(progress * 2);
  final enterLinear = _clamp01((progress - 0.5) * 2);
  final linear = isExit ? exitLinear : enterLinear;
  final eased = easeTemperaInOut(linear);

  switch (kind) {
    case TemperaTransitionKind.blockWipe:
      // Scene is fully opaque and in place; the overlay block carries the
      // swap under full coverage (temperaTransitions.ts:49-59).
      return TemperaTransitionFrame(
        kind: kind,
        wipe: isExit ? eased : 1 + eased,
        offsetX: 0,
        offsetY: 0,
        scale: 1,
        blurSigma: 0,
        exitAlpha: 1,
        enterAlpha: 1,
      );

    case TemperaTransitionKind.cameraPan:
      // travel = 0.5; alpha held until nearly off frame so no empty screen
      // (temperaTransitions.ts:61-77).
      final offset = isExit ? eased * 0.5 : -(1 - eased) * 0.5;
      return TemperaTransitionFrame(
        kind: kind,
        wipe: 0,
        offsetX: offset,
        offsetY: 0,
        scale: 1 + (isExit ? eased : 1 - eased) * 0.03,
        blurSigma: 0,
        exitAlpha: 1 - _clamp01((exitLinear - 0.72) / 0.28),
        enterAlpha: _clamp01(enterLinear / 0.3),
      );

    case TemperaTransitionKind.shapeCarry:
      // Drift, dilate and soften along the flow; no hard cut
      // (temperaTransitions.ts:79-92).
      final drift = (isExit ? eased : eased - 1) * 0.09;
      final away = isExit ? eased : 1 - eased;
      return TemperaTransitionFrame(
        kind: kind,
        wipe: 0,
        offsetX: drift,
        offsetY: 0,
        scale: 1 + away * 0.07,
        blurSigma: away * 6,
        exitAlpha: 1 - _clamp01((exitLinear - 0.55) / 0.45),
        enterAlpha: _clamp01(enterLinear / 0.45),
      );
  }
}

/// Shot-level camera pose: viewport-fraction [offset], [scale], [rotation].
///
/// No shake — only the blueprint's deterministic breathing float, layered on
/// the shot path amount (temperaCamera.ts:28-65). The path amount is
/// `eased + overshoot` where `eased = clamp*0.5 + easeInOut(clamp)*0.5` and
/// `overshoot = max(0, p-1)*0.35`; it advances the breath phase so the camera
/// keeps drifting through inter-line gaps.
///
/// Amplitudes are the blueprint maxima scaled by [intensity]
/// (tuning.cameraIntensity) and gated by [revealDone] (0..1 lyric-reveal
/// weight), which fades the float in only after the line has been revealed
/// (temperaCamera.ts:43-45, 61-65). The breath is re-based to rest at p=0
/// so a shot never opens with a jump.
class TemperaCameraFrame {
  final Offset offset;
  final double scale;
  final double rotation;

  const TemperaCameraFrame({
    required this.offset,
    required this.scale,
    required this.rotation,
  });
}

TemperaCameraFrame temperaCameraFrame({
  required double p,
  required double intensity,
  required double revealDone,
}) {
  final clamped = _clamp01(p);
  final eased = clamped * 0.5 + _easeInOut(clamped) * 0.5;
  final overshoot = math.max(0.0, p - 1.0) * 0.35;
  final amount = eased + overshoot;
  final weight = _clamp01(revealDone) * intensity;
  final tau = amount * math.pi * 2;

  // temperaCamera.ts:49-58, with the cos term re-based by -1 so tau=0 is rest.
  final x = (math.sin(tau * 0.13) * 0.65 + math.sin(tau * 0.31) * 0.35) * 0.006;
  final y = ((math.cos(tau * 0.11) - 1) * 0.65 +
          math.sin(tau * 0.29) * 0.35) *
      0.006;
  final scale = math.sin(tau * 0.09) * 0.002;
  final rotation = math.sin(tau * 0.07) * 0.0015;

  return TemperaCameraFrame(
    offset: Offset(x * weight, y * weight),
    scale: scale * weight,
    rotation: rotation * weight,
  );
}

/// Cubic ease-in-out used by the shot camera path (temperaCamera.ts:12-15).
double _easeInOut(double value) {
  final t = _clamp01(value);
  if (t < 0.5) return 4 * t * t * t;
  final u = -2 * t + 2;
  return 1 - (u * u * u) / 2;
}

/// How long a finished shot keeps sliding out while the next slides in.
///
/// `min(1.1, max(0.4, duration * 0.3))` — resolveShotPacedDuration with
/// fraction 0.3, clamp 0.4..1.1 (temperaShotFrame.ts:52-54,
/// temperaMotion.ts:138-143). The overlap is a push, not a dissolve:
/// alpha = 1 - exit (temperaShotFrame.ts:110-111).
double temperaShotHandoffSec(double shotDurationSec) =>
    (shotDurationSec * 0.3).clamp(0.4, 1.1).toDouble();

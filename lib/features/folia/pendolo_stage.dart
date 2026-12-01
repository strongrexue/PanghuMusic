/// Folia B 组「时计 / pendolo」样式。
///
/// 蓝本（只读核对）：
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\VisualizerPendolo.tsx
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloClockworkDraw2d.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloClockworkScene.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloGeometry.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloClockworkMotion.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloMotionProfile.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloTimeline.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloSubtitleTracks.ts
///   D:\projects\folia-sonnet-research\src\components\visualizer\pendolo\pendoloBeatFx.ts
///   D:\projects\folia-sonnet-research\src\types.ts
///
/// 逐笔对应蓝本自带的 Canvas2D 回退 `pendoloClockworkDraw2d.ts`（最可靠蓝本）。
/// FragmentShader 版本依赖顶点位移/z-buffer，Flutter 端用 CustomPainter 等价绘制。
/// 鼓面特效在蓝本中来自 `DrumHits` 的真实时间序列（时间/类型/力度）；本工程只有
/// `stage.envelopeSource` 提供的近似包络，因此不存在伪造的 drum-hit 序列：这里只用
/// kick/snare/hat 的平滑包络触发同一套 wave lens 数学，属于有记录的近似还原。
/// 蓝本的可交互滚轮（点击/拖动/自动 instrumental commit）需要 seek 回调，
/// FoliaStageContext 不提供，故未还原。字幕在蓝本中位于时钟内部，这里同样在
/// 透镜文字层内部绘制，不依赖全局字幕层。
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show Image;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'folia_syllable_timing.dart';
import 'folia_word_colors.dart';
import 'sonnet_tuning.dart';

// ---------------------------------------------------------------------------
// 蓝本默认参数（src/types.ts DEFAULT_PENDOLO_TUNING）。FoliaStageContext 无
// pendolo tuning 字段，按用户要求不改 registry，故固定使用蓝本默认值。
// ---------------------------------------------------------------------------

class PendoloTuning {
  static const double arcRadius = 0.42;
  static const double arcAngleDeg = 100;
  static const double wheelCenterX = 0;
  static const double wheelCenterY = 0.5;
  static const double tickSnappiness = 2;
  static const double activeScale = 1.25;
  static const String decor = 'subtle'; // none / subtle / full
  static const bool centerGradient = true;
  static const bool cover = false;
  static const bool lineGlow = false;
  static const bool mirror = false; // Canvas2D fallback also forces tilt=0, hub=false
}

double _clampDouble(double v, double min, double max) =>
    v < min ? min : (v > max ? max : v);

double _hypot(double x, double y) => math.sqrt(x * x + y * y);

Color _withAlpha(Color color, double opacity) => opacity >= 1
    ? color
    : color.withValues(alpha: color.a * _clampDouble(opacity, 0, 1));

Color _mixColor(Color a, Color b, double t) {
  final k = _clampDouble(t, 0, 1);
  return Color.fromARGB(
    255,
    (a.r * (1 - k) + b.r * k).round(),
    (a.g * (1 - k) + b.g * k).round(),
    (a.b * (1 - k) + b.b * k).round(),
  );
}

// ---------------------------------------------------------------------------
// 字体注入：与 still_stage.dart:127-188 / tilt_stage.dart:205-253 保持一致。
// 这些 helper 是私有的，按项目惯例在样式文件内复制，不跨文件 import。
// ---------------------------------------------------------------------------

String _fontFamilyForStyle(String style) {
  switch (style) {
    case 'serif':
      return 'Noto Serif CJK SC';
    case 'mono':
      return 'monospace';
    default:
      return kPlayerFontFallback.first;
  }
}

List<String> _fontFamilies(
    String style, String? customFamily, List<String> extraFallbacks) {
  final out = <String>[];
  void add(String? f) {
    if (f != null && f.isNotEmpty && !out.contains(f)) out.add(f);
  }

  add(customFamily);
  add(_fontFamilyForStyle(style));
  for (final f in kPlayerFontFallback) {
    add(f);
  }
  for (final f in extraFallbacks) {
    add(f);
  }
  return out;
}

FontWeight? _fontWeight(int? weight) =>
    weight == null ? null : FontWeight(weight);

TextStyle _applyLyricsFont(
    TextStyle base, FoliaLyricsFontSettings font) {
  final families =
      _fontFamilies(font.fontStyle, font.customFontFamily, font.fallbackFamilies);
  return base.copyWith(
    fontSize: (base.fontSize ?? 22) * font.fontScale,
    fontFamily: families.first,
    fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
    fontWeight: _fontWeight(font.fontWeight),
    color: base.color == null
        ? null
        : _withAlpha(base.color!, font.lyricsOpacity),
  );
}

// ---------------------------------------------------------------------------
// 布局（pendoloGeometry.ts）
// ---------------------------------------------------------------------------

@immutable
class PendoloLayout {
  const PendoloLayout({
    required this.width,
    required this.height,
    required this.centerX,
    required this.centerY,
    required this.baseRadius,
    required this.lyricRadiusOffset,
    required this.lyricRingRadius,
    required this.availableTextWidth,
    required this.sideSign,
    required this.totalArcRad,
    required this.angleStepRad,
  });

  final double width;
  final double height;
  final double centerX;
  final double centerY;
  final double baseRadius;
  final double lyricRadiusOffset;
  final double lyricRingRadius;
  final double availableTextWidth;
  final double sideSign;
  final double totalArcRad;
  final double angleStepRad;
}

PendoloLayout resolvePendoloLayout(double width, double height,
    {double radiusOffset = 0,
    bool mirror = PendoloTuning.mirror,
    double arcRadius = PendoloTuning.arcRadius,
    double arcAngleDeg = PendoloTuning.arcAngleDeg,
    double wheelCenterX = PendoloTuning.wheelCenterX}) {
  final sideSign = mirror ? -1.0 : 1.0;
  final centerX = mirror
      ? width * (1 - wheelCenterX)
      : width * wheelCenterX;
  final centerY = height * PendoloTuning.wheelCenterY;
  final baseRadius = math.min(width, height) * arcRadius + radiusOffset;
  final lyricRadiusOffset = math.min(width, height) * 0.06;
  final lyricRingRadius = baseRadius + lyricRadiusOffset;
  final maxItemX = centerX + baseRadius;
  final availableTextWidth = math.max(
      140.0,
      math.min(
        width * 0.46,
        mirror ? centerX - baseRadius - 48 : width - maxItemX - 48,
      ));
  final totalArc = arcAngleDeg * math.pi / 180;
  return PendoloLayout(
    width: width,
    height: height,
    centerX: centerX,
    centerY: centerY,
    baseRadius: baseRadius,
    lyricRadiusOffset: lyricRadiusOffset,
    lyricRingRadius: lyricRingRadius,
    availableTextWidth: availableTextWidth,
    sideSign: sideSign,
    totalArcRad: totalArc,
    angleStepRad: totalArc / 8,
  );
}

@immutable
class PendoloLineItem {
  const PendoloLineItem({
    required this.index,
    required this.angleRad,
    required this.x,
    required this.y,
    required this.isActive,
    required this.distanceFromActive,
    required this.alpha,
    required this.scale,
  });

  final int index;
  final double angleRad;
  final double x;
  final double y;
  final bool isActive;
  final double distanceFromActive;
  final double alpha;
  final double scale;

  double get angleDeg => angleRad * 180 / math.pi;
}

/// pendoloGeometry.ts:20-138
List<PendoloLineItem> calculatePendoloWheelLayout({
  required List<KaraokeLyricLine> lines,
  required double targetLineIndex,
  required PendoloLayout layout,
  required List<double> lineBlockHeights,
  double escapementAngleOffsetRad = 0,
  bool mirror = PendoloTuning.mirror,
  double activeScale = PendoloTuning.activeScale,
}) {
  if (lines.isEmpty) return const <PendoloLineItem>[];
  final len = lines.length;
  final isIntegerTarget =
      (targetLineIndex - targetLineIndex.roundToDouble()).abs() < 1e-9;
  final activeIndex = isIntegerTarget &&
          targetLineIndex >= 0 &&
          targetLineIndex < len
      ? targetLineIndex.round()
      : -1;
  final centerRef = (targetLineIndex >= 0 ? targetLineIndex : 0)
      .floor()
      .clamp(0, len - 1);
  final windowStart = math.max(0, centerRef - 8);
  final windowEnd = math.min(len - 1, centerRef + 8);
  final visualAngles = <int, double>{};
  final step = layout.angleStepRad;
  final radius = layout.baseRadius;

  if (activeIndex >= windowStart && activeIndex <= windowEnd) {
    visualAngles[activeIndex] = 0;
    for (var i = activeIndex + 1; i <= windowEnd; i++) {
      final prevH = i - 1 >= 0 ? (i - 1 < lineBlockHeights.length ? lineBlockHeights[i - 1] : 0) : 0;
      final curH = i < lineBlockHeights.length ? lineBlockHeights[i] : 0;
      final spacing =
          math.max(step, (prevH + curH + 24) / (2 * math.max(1, radius)));
      visualAngles[i] = (visualAngles[i - 1] ?? 0) + spacing;
    }
    for (var i = activeIndex - 1; i >= windowStart; i--) {
      final nextH =
          i + 1 < len && i + 1 < lineBlockHeights.length ? lineBlockHeights[i + 1] : 0;
      final curH = i < lineBlockHeights.length ? lineBlockHeights[i] : 0;
      final spacing =
          math.max(step, (nextH + curH + 24) / (2 * math.max(1, radius)));
      visualAngles[i] = (visualAngles[i + 1] ?? 0) - spacing;
    }
  }

  final sideSign = mirror ? -1.0 : 1.0;
  final items = <PendoloLineItem>[];
  for (var i = windowStart; i <= windowEnd; i++) {
    final distanceIndex = i - targetLineIndex;
    final rawAngle = (visualAngles[i] ?? distanceIndex * step) +
        escapementAngleOffsetRad;
    if (rawAngle.abs() >= math.pi / 2) continue;
    final absDistance = distanceIndex.abs();
    final isActive = activeIndex >= 0 && i == activeIndex;
    final alpha = math.max(
        0.12,
        math.pow(math.cos(rawAngle * 0.75), 2.5) *
            (1 - absDistance * 0.18));
    final scale = isActive
        ? activeScale
        : math.max(0.7, 1 - absDistance * 0.08);
    items.add(PendoloLineItem(
      index: i,
      angleRad: rawAngle,
      x: layout.centerX + sideSign * radius * math.cos(rawAngle),
      y: layout.centerY + radius * math.sin(rawAngle),
      isActive: isActive,
      distanceFromActive: absDistance,
      alpha: _clampDouble(alpha, 0, 1),
      scale: scale,
    ));
  }
  return items;
}

/// pendoloTimeline.ts:54-63
double resolvePendoloRotatingLineOpacity(
    double baseAngleDeg, double wheelRotationDeg, double baseOpacity) {
  final visible = (baseAngleDeg + wheelRotationDeg).abs();
  if (visible >= 110) return 0;
  return baseOpacity * math.min(1, (110 - visible) / 28);
}

/// pendoloTimeline.ts:16-48。Dart 的 activeIndex 不会返回 -1，这里按蓝本语义
/// 额外传入「是否观测到有效行」与「上一有效行」以还原 fractional anchor。
double resolvePendoloFallbackAnchorIndex({
  required List<KaraokeLyricLine> lines,
  required int currentLineIndex,
  required int lastValidLineIndex,
  required bool hasObservedLine,
  required int currentTimeMs,
}) {
  if (lines.isEmpty) return -1;
  final currentValid =
      currentLineIndex >= 0 && currentLineIndex < lines.length;
  if (currentValid) return currentLineIndex.toDouble();
  if (!hasObservedLine) return -1;
  if (currentTimeMs > lines.last.endMs) return lines.length.toDouble();
  return lastValidLineIndex + 0.5;
}

// ---------------------------------------------------------------------------
// 运动（pendoloClockworkMotion.ts / pendoloMotionProfile.ts）
// ---------------------------------------------------------------------------

@immutable
class PendoloMotionProfile {
  const PendoloMotionProfile({
    required this.balanceSpeedMultiplier,
    required this.balanceAmplitudeMultiplier,
    required this.bassResponseMultiplier,
    required this.escapementSpringMultiplier,
    required this.escapementDampingMultiplier,
    required this.chorusHaloOpacity,
    required this.chorusHaloScale,
    required this.chorusGlowMultiplier,
    required this.chorusTransitionDuration,
  });

  final double balanceSpeedMultiplier;
  final double balanceAmplitudeMultiplier;
  final double bassResponseMultiplier;
  final double escapementSpringMultiplier;
  final double escapementDampingMultiplier;
  final double chorusHaloOpacity;
  final double chorusHaloScale;
  final double chorusGlowMultiplier;
  final double chorusTransitionDuration;
}

const pendoloNormalProfile = PendoloMotionProfile(
  balanceSpeedMultiplier: 1,
  balanceAmplitudeMultiplier: 1,
  bassResponseMultiplier: 1,
  escapementSpringMultiplier: 1,
  escapementDampingMultiplier: 1,
  chorusHaloOpacity: 0.34,
  chorusHaloScale: 1.026,
  chorusGlowMultiplier: 1,
  chorusTransitionDuration: 0.42,
);
const pendoloCalmProfile = PendoloMotionProfile(
  balanceSpeedMultiplier: 0.72,
  balanceAmplitudeMultiplier: 0.58,
  bassResponseMultiplier: 0.62,
  escapementSpringMultiplier: 0.72,
  escapementDampingMultiplier: 1.2,
  chorusHaloOpacity: 0.22,
  chorusHaloScale: 1.012,
  chorusGlowMultiplier: 0.72,
  chorusTransitionDuration: 0.52,
);
const pendoloChaoticProfile = PendoloMotionProfile(
  balanceSpeedMultiplier: 1.3,
  balanceAmplitudeMultiplier: 1.42,
  bassResponseMultiplier: 1.38,
  escapementSpringMultiplier: 1.3,
  escapementDampingMultiplier: 0.84,
  chorusHaloOpacity: 0.5,
  chorusHaloScale: 1.045,
  chorusGlowMultiplier: 1.42,
  chorusTransitionDuration: 0.3,
);

PendoloMotionProfile pendoloMotionProfile(String mode) {
  switch (mode) {
    case 'calm':
      return pendoloCalmProfile;
    case 'chaotic':
      return pendoloChaoticProfile;
    default:
      return pendoloNormalProfile;
  }
}

@immutable
class PendoloChorusPresentation {
  const PendoloChorusPresentation({
    required this.isActive,
    required this.accentMix,
    required this.haloOpacity,
    required this.haloScale,
    required this.glowMultiplier,
    required this.transitionDuration,
  });

  final bool isActive;
  final double accentMix;
  final double haloOpacity;
  final double haloScale;
  final double glowMultiplier;
  final double transitionDuration;
}

PendoloChorusPresentation resolvePendoloChorusPresentation(
    bool isChorus, bool isPlaybackActive, PendoloMotionProfile profile) {
  final active = isChorus && isPlaybackActive;
  return PendoloChorusPresentation(
    isActive: active,
    accentMix: active ? 0.58 : 0.32,
    haloOpacity: active ? profile.chorusHaloOpacity : 0,
    haloScale: active ? profile.chorusHaloScale : 1,
    glowMultiplier: active ? profile.chorusGlowMultiplier : 0,
    transitionDuration: profile.chorusTransitionDuration,
  );
}

class PendoloMotionState {
  PendoloMotionState({
    this.phase = 0,
    this.smoothedBass = 0.15,
    this.secondElapsed = 0,
    this.secondStep = 0,
    this.secondAngle = 0,
    this.secondVelocity = 0,
    this.balanceDirection = 1,
    this.balanceAmplitude = 0,
    this.balanceAngle = 0,
    this.balanceVelocity = 0,
    this.transBeatTarget = 0,
    this.transAngle = 0,
    this.transVelocity = 0,
  });

  double phase;
  double smoothedBass;
  double secondElapsed;
  int secondStep;
  double secondAngle;
  double secondVelocity;
  int balanceDirection;
  double balanceAmplitude;
  double balanceAngle;
  double balanceVelocity;
  double transBeatTarget;
  double transAngle;
  double transVelocity;

  PendoloMotionState copy() => PendoloMotionState(
        phase: phase,
        smoothedBass: smoothedBass,
        secondElapsed: secondElapsed,
        secondStep: secondStep,
        secondAngle: secondAngle,
        secondVelocity: secondVelocity,
        balanceDirection: balanceDirection,
        balanceAmplitude: balanceAmplitude,
        balanceAngle: balanceAngle,
        balanceVelocity: balanceVelocity,
        transBeatTarget: transBeatTarget,
        transAngle: transAngle,
        transVelocity: transVelocity,
      );
}

@immutable
class PendoloMotionFrame {
  const PendoloMotionFrame({
    required this.bassOscillation,
    required this.transBeatAngle,
    required this.secondGearAngle,
    required this.phase,
  });

  final double bassOscillation;
  final double transBeatAngle;
  final double secondGearAngle;
  final double phase;
}

/// pendoloClockworkMotion.ts:84-87
double pendoloNormalizeBass(double value) {
  var v = value;
  if (v > 1) v /= 255;
  return _clampDouble(v, 0, 1);
}

/// pendoloClockworkMotion.ts:93-168
PendoloMotionFrame stepPendoloMotion(
  PendoloMotionState state,
  double dt,
  double rawBass,
  bool paused,
  PendoloMotionProfile profile, {
  bool hasBeat = false,
  bool downbeat = false,
  double gain = 0,
}) {
  const transTeeth = 24;
  const secondTeeth = 15;
  const beatStiffness = 260.0;
  const beatDamping = 19.0;
  const swingBase = 0.25;
  const swingGain = 0.6;
  const swingStiffness = 140.0;
  const swingDamping = 9.0;
  final bass = pendoloNormalizeBass(rawBass);
  final safeDt = dt.isFinite ? _clampDouble(dt, 0, 0.05) : 0;

  state.smoothedBass += (bass - state.smoothedBass) *
      math.min(0.24, 0.12 * profile.bassResponseMultiplier);
  if (!paused) {
    state.phase += safeDt *
        (2.8 + bass * 3.5 * profile.bassResponseMultiplier) *
        profile.balanceSpeedMultiplier;
  }

  if (hasBeat) {
    if (downbeat) {
      state.transBeatTarget += math.pi * 2;
      state.secondStep -= secondTeeth;
    } else {
      state.transBeatTarget += (math.pi * 2) / transTeeth;
      state.secondStep -= 1;
    }
    final damp = math.exp(-beatDamping * safeDt);
    final secondTarget = state.secondStep * (math.pi * 2) / secondTeeth;
    state.secondVelocity +=
        (secondTarget - state.secondAngle) * beatStiffness * safeDt;
    state.secondVelocity *= damp;
    state.secondAngle += state.secondVelocity * safeDt;

    state.transVelocity +=
        (state.transBeatTarget - state.transAngle) * beatStiffness * safeDt;
    state.transVelocity *= damp;
    state.transAngle += state.transVelocity * safeDt;

    state.balanceDirection = -state.balanceDirection;
    state.balanceAmplitude =
        (swingBase + swingGain * math.min(1, gain)) *
        profile.balanceAmplitudeMultiplier;
    final swingTarget = state.balanceDirection * state.balanceAmplitude;
    state.balanceVelocity +=
        (swingTarget - state.balanceAngle) * swingStiffness * safeDt;
    state.balanceVelocity *= math.exp(-swingDamping * safeDt);
    state.balanceAngle += state.balanceVelocity * safeDt;
  } else {
    state.secondElapsed += safeDt;
    final completed = state.secondElapsed.floor();
    if (completed > 0) {
      state.secondStep += completed;
      state.secondElapsed -= completed;
    }
    final target = state.secondStep * (math.pi * 2) / secondTeeth;
    state.secondVelocity += (target - state.secondAngle) *
        92 *
        profile.escapementSpringMultiplier *
        safeDt;
    state.secondVelocity *=
        math.exp(-13 * profile.escapementDampingMultiplier * safeDt);
    state.secondAngle += state.secondVelocity * safeDt;
  }

  final bassOscillation = hasBeat
      ? state.balanceAngle
      : math.sin(state.phase) *
          (0.15 + bass * 0.70 * profile.bassResponseMultiplier) *
          profile.balanceAmplitudeMultiplier;
  return PendoloMotionFrame(
    bassOscillation: bassOscillation,
    transBeatAngle: hasBeat ? state.transAngle : 0,
    secondGearAngle: state.secondAngle,
    phase: state.phase,
  );
}

/// 歌词 ratchet 弹簧（VisualizerPendolo.tsx:349-364）。
class PendoloSpring {
  PendoloSpring(
      {this.value = 0,
      this.target = 0,
      this.tickSnappiness = PendoloTuning.tickSnappiness})
      : velocity = 0;

  double value;
  double target;
  double velocity;
  double tickSnappiness;

  void step(double dt) {
    const mass = 0.8;
    final stiffness = 180 * tickSnappiness;
    final damping = (18 + 4 / math.max(0.5, tickSnappiness));
    final safeDt = dt.isFinite ? _clampDouble(dt, 0, 0.05) : 0;
    final accel = (-stiffness * (value - target) - damping * velocity) / mass;
    velocity += accel * safeDt;
    value += velocity * safeDt;
  }
}

// ---------------------------------------------------------------------------
// 鼓面 wave lens（pendoloBeatFx.ts:280-459）
// ---------------------------------------------------------------------------

class PendoloWaveState {
  PendoloWaveState({
    this.waveStartMs = -1,
    this.waveDurationMs = 500,
    this.waveGain = 0,
    this.wavePunch = 0,
  });

  double waveStartMs;
  double waveDurationMs;
  double waveGain;
  double wavePunch;
}

void triggerPendoloWave(
  PendoloWaveState state, {
  required double nowMs,
  required double beatPeriodMs,
  required double gain,
  required double punch,
}) {
  state.waveDurationMs =
      math.min(500, math.max(300, 0.85 * beatPeriodMs));
  state.waveGain = math.min(1.5, gain);
  state.wavePunch = punch;
  state.waveStartMs = nowMs;
}

@immutable
class PendoloWave {
  const PendoloWave({
    required this.start,
    required this.radius,
    required this.band,
    required this.strength,
    required this.haloOpacity,
    required this.progress,
  });

  final double start;
  final double radius;
  final double band;
  final double strength;
  final double haloOpacity;
  final double progress;
}

PendoloWave? resolvePendoloWave(PendoloWaveState state, double nowMs,
    double baseRadius, double maxRadius) {
  if (state.waveStartMs < 0) return null;
  final progress =
      (nowMs - state.waveStartMs) / math.max(1, state.waveDurationMs);
  if (progress < 0 || progress > 1) return null;
  final eased = 0.3 * progress + 0.7 * progress * progress;
  final start = baseRadius * 0.08;
  return PendoloWave(
    start: start,
    radius: start + (maxRadius - start) * eased,
    band: 200 + 140 * state.waveGain,
    strength: math.pow(1 - progress, 0.8) *
        math.min(1.3, 1.3 * state.waveGain),
    haloOpacity: state.wavePunch * math.sqrt(math.max(0, 1 - progress)),
    progress: progress,
  );
}

double pendoloWaveBump(PendoloWave wave, double distance) {
  final u = (distance - (wave.radius - wave.band)) / wave.band;
  if (u <= 0 || u >= 1) return 0;
  final s = math.sin(math.pi * u);
  return s * s;
}

@immutable
class PendoloPointWave {
  const PendoloPointWave(this.dx, this.dy);
  final double dx;
  final double dy;
}

PendoloPointWave resolvePendoloPointWave(
    PendoloWave wave, double dx, double dy) {
  final bump = pendoloWaveBump(wave, _hypot(dx, dy));
  final push = 0.2 * wave.strength * bump;
  return PendoloPointWave(dx * push, dy * push);
}

@immutable
class PendoloLineWave {
  const PendoloLineWave(this.dx, this.dy, this.light);
  final double dx;
  final double dy;
  final double light;
}

/// LINE_TEXT_REACH = 40（pendoloBeatFx.ts:425-443）
PendoloLineWave resolvePendoloLineWave(
    PendoloWave wave, double dx, double dy) {
  final length = _hypot(dx, dy);
  if (length == 0) return const PendoloLineWave(0, 0, 0);
  final bump = pendoloWaveBump(wave, length + 40);
  if (bump <= 0) return const PendoloLineWave(0, 0, 0);
  final push = (length + 40) * 0.2 * wave.strength * bump;
  return PendoloLineWave(
    dx / length * push,
    dy / length * push,
    math.min(1, 1.8 * wave.strength * bump),
  );
}

double resolvePendoloLitOpacity(double opacity, double light) => light > 0
    ? opacity + (1 - opacity) * light * math.min(1, opacity * 4)
    : opacity;

double resolvePendoloWaveReach(PendoloLayout layout) =>
    math.sqrt(
        math.pow(math.max(layout.centerX, layout.width - layout.centerX), 2) +
            math.pow(
                math.max(layout.centerY, layout.height - layout.centerY), 2)) *
    1.05;

// ---------------------------------------------------------------------------
// 字幕轨道（pendoloSubtitleTracks.ts / subtitleTrackStyle.ts / alternateText.ts）
// ---------------------------------------------------------------------------

@immutable
class PendoloSubtitleTrack {
  const PendoloSubtitleTrack({
    required this.role,
    required this.text,
    required this.fontPx,
    required this.lineHeightPx,
    required this.gapEm,
    required this.opacityFactor,
    required this.fontWeightFallback,
  });

  final String role;
  final String text;
  final double fontPx;
  final double lineHeightPx;
  final double gapEm;
  final double opacityFactor;
  final int fontWeightFallback;
}

bool isPendoloReadableSubtitle(String text) =>
    RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(text);

List<PendoloSubtitleTrack> resolvePendoloSubtitleTracks({
  required KaraokeLyricLine line,
  required String mode,
  required bool hidden,
  required bool focal,
  required double subtitleFontScale,
}) {
  if (hidden || mode == 'none') return const <PendoloSubtitleTrack>[];
  final roles = mode == 'both'
      ? const <String>['romanization', 'translation']
      : <String>[mode];
  final basePx = (focal ? 16 : 12) * subtitleFontScale;
  final seen = <String>{};
  final tracks = <PendoloSubtitleTrack>[];
  for (var i = 0; i < roles.length; i++) {
    final role = roles[i];
    final text = role == 'translation' ? line.translation : line.roman;
    if (text == null || text.isEmpty || !isPendoloReadableSubtitle(text)) {
      continue;
    }
    if (!seen.add(text)) continue;
    final secondary = i > 0;
    final fontPx = (secondary ? basePx * 0.88 : basePx).round().toDouble();
    tracks.add(PendoloSubtitleTrack(
      role: role,
      text: text,
      fontPx: fontPx,
      lineHeightPx: fontPx * 1.5,
      gapEm: 0.25,
      opacityFactor: secondary ? 0.82 : 1,
      fontWeightFallback: secondary ? 400 : 500,
    ));
  }
  return tracks;
}

// ---------------------------------------------------------------------------
// 静态几何缓存：表盘几何与 TextPainter 不随每帧重建（性能约束）。
// ---------------------------------------------------------------------------

class PendoloGeometry {
  PendoloGeometry(PendoloLayout layout)
      : ticks = _ticksPath(layout),
        rings = _ringsPath(layout),
        guilloche = _guillochePath(layout),
        rivets = _rivetsPath(layout),
        mainTeeth = _gearPath(layout.baseRadius + 8, 36, 10),
        mainSpokes = _spokesPath(layout.baseRadius * 0.2,
            layout.baseRadius * 0.85, 6),
        mainBevel = _bevelPath(layout.baseRadius),
        sunTeeth = _gearPath(layout.baseRadius * 0.22, 12, 6),
        planetTeeth = _gearPath(layout.baseRadius * 0.16, 14, 5),
        balanceTeeth = _gearPath(layout.baseRadius * 0.28, 20, 7),
        balanceSeat = _circlePath(layout.baseRadius * 0.28 * 0.52),
        hairspring = _hairspringPath(
            layout.baseRadius * 0.28 * 0.56,
            layout.baseRadius * 0.28 * 0.88,
            3.5),
        transTeeth = _gearPath(layout.baseRadius * 0.34, 24, 7),
        transSpokes = _spokesPath(layout.baseRadius * 0.34 * 0.25,
            layout.baseRadius * 0.34 * 0.85, 5),
        geneva = _genevaPath(layout.baseRadius * 0.34),
        secondTeeth = _gearPath(layout.baseRadius * 0.16, 15, 5),
        secondSpokes = _spokesPath(layout.baseRadius * 0.16 * 0.28,
            layout.baseRadius * 0.16 * 0.76, 4),
        idlerTeeth = _gearPath(layout.baseRadius * 0.08, 10, 3.5),
        idlerRing = _circlePath(layout.baseRadius * 0.08 * 0.45),
        axis = _axisPath(layout);

  final Path ticks;
  final Path rings;
  final Path guilloche;
  final Path rivets;
  final Path mainTeeth;
  final Path mainSpokes;
  final Path mainBevel;
  final Path sunTeeth;
  final Path planetTeeth;
  final Path balanceTeeth;
  final Path balanceSeat;
  final Path hairspring;
  final Path transTeeth;
  final Path transSpokes;
  final Path geneva;
  final Path secondTeeth;
  final Path secondSpokes;
  final Path idlerTeeth;
  final Path idlerRing;
  final Path axis;

  static Path _gearPath(double radius, int teeth, double depth) {
    final p = Path();
    final inner = radius - depth;
    final ap = math.pi * 2 / teeth;
    for (var i = 0; i < teeth; i++) {
      final base = i * ap;
      final a0 = base - 0.22 * ap;
      final a1 = base - 0.12 * ap;
      final a2 = base + 0.12 * ap;
      final a3 = base + 0.22 * ap;
      p.moveTo(inner * math.cos(a0), inner * math.sin(a0));
      p.lineTo(radius * math.cos(a1), radius * math.sin(a1));
      p.lineTo(radius * math.cos(a2), radius * math.sin(a2));
      p.lineTo(inner * math.cos(a3), inner * math.sin(a3));
      p.close();
    }
    return p;
  }

  static Path _spokesPath(double hub, double rim, int count) {
    final p = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: hub))
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: rim));
    final step = math.pi * 2 / count;
    final mid = (hub + rim) * 0.5;
    final hole = (rim - hub) * 0.22;
    for (var i = 0; i < count; i++) {
      final a = i * step;
      p.moveTo(hub * math.cos(a), hub * math.sin(a));
      p.lineTo(rim * math.cos(a), rim * math.sin(a));
      final h = a + step * 0.5;
      p.addOval(Rect.fromCircle(
          center: Offset(mid * math.cos(h), mid * math.sin(h)), radius: hole));
    }
    return p;
  }

  static Path _circlePath(double radius) => Path()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: radius));

  static Path _hairspringPath(double start, double end, double coils) {
    final p = Path();
    final total = coils * math.pi * 2;
    final steps = (coils * 60).round();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = t * total;
      final r = start + (end - start) * math.pow(t, 0.9);
      final x = r * math.cos(a);
      final y = r * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p;
  }

  static Path _ringsPath(PendoloLayout layout) {
    final p = Path();
    for (final k in [0.3, 0.6, 0.85, 1.15, 1.4]) {
      p.addOval(Rect.fromCircle(
          center: Offset.zero, radius: layout.baseRadius * k));
    }
    return p;
  }

  static Path _ticksPath(PendoloLayout layout) {
    final p = Path();
    final outer = layout.baseRadius * 1.15;
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi * 2 / 60;
      final major = i % 5 == 0;
      final len = major ? 12.0 : 6.0;
      final inner = outer - len;
      p.moveTo(inner * math.cos(a), inner * math.sin(a));
      p.lineTo(outer * math.cos(a), outer * math.sin(a));
    }
    return p;
  }

  static Path _guillochePath(PendoloLayout layout) {
    final p = Path();
    final r = layout.baseRadius;
    final innerOdd = 0.62 * r + (0.83 - 0.62) * r * 0.3;
    for (var i = 0; i < 48; i++) {
      final a = i * math.pi * 2 / 48;
      final inner = i.isEven ? 0.62 * r : innerOdd;
      p.moveTo(inner * math.cos(a), inner * math.sin(a));
      p.lineTo(0.83 * r * math.cos(a), 0.83 * r * math.sin(a));
    }
    return p;
  }

  static Path _rivetsPath(PendoloLayout layout) {
    final p = Path();
    final rr = layout.baseRadius * 0.96;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi * 2 / 12;
      p.addOval(Rect.fromCircle(
          center: Offset(rr * math.cos(a), rr * math.sin(a)), radius: 2.2));
    }
    return p;
  }

  static Path _bevelPath(double r) => Path()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.88 * r))
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.92 * r));

  static Path _genevaPath(double r) {
    final p = Path();
    final span = 1.6 * r;
    final step = span / 10;
    final half = r * 0.8;
    for (var i = 1; i <= 9; i++) {
      final y = -span / 2 + i * step;
      p.moveTo(-half, y);
      p.lineTo(half, y);
    }
    return p;
  }

  static Path _axisPath(PendoloLayout layout) {
    final p = Path();
    final start = layout.baseRadius * 0.8;
    final end = math.min(
        layout.lyricRingRadius - math.max(14, layout.baseRadius * 0.025),
        start + 1);
    p.moveTo(start, 0);
    p.lineTo(end, 0);
    p.moveTo(end, -4);
    p.lineTo(end + 8, 0);
    p.lineTo(end, 4);
    p.close();
    return p;
  }
}

class PendoloTextCache {
  final Map<String, TextPainter> _cache = <String, TextPainter>{};

  TextPainter painter(String text, TextStyle style,
      {double maxWidth = double.infinity, int? maxLines}) {
    final key = [
      text,
      style.fontSize,
      style.fontWeight?.value,
      style.color?.toARGB32(),
      style.fontFamily,
      style.fontFamilyFallback?.join(','),
      style.letterSpacing,
      maxWidth,
      maxLines,
    ].join('|');
    final cached = _cache[key];
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
    )..layout(maxWidth: maxWidth);
    _cache[key] = painter;
    return painter;
  }

  double width(String text, TextStyle style, {double maxWidth = double.infinity}) =>
      painter(text, style, maxWidth: maxWidth).width;

  double height(String text, TextStyle style, {double maxWidth = double.infinity}) =>
      painter(text, style, maxWidth: maxWidth).height;

  void dispose() {
    for (final p in _cache.values) {
      p.dispose();
    }
    _cache.clear();
  }
}

// ---------------------------------------------------------------------------
// 表盘 painter：逐笔对应 pendoloClockworkDraw2d.ts
// ---------------------------------------------------------------------------

@immutable
class PendoloClockworkFrame {
  const PendoloClockworkFrame({
    required this.escapementAngle,
    required this.phase,
    required this.bassOscillation,
    required this.secondGearAngle,
    required this.transBeatAngle,
  });

  final double escapementAngle;
  final double phase;
  final double bassOscillation;
  final double secondGearAngle;
  final double transBeatAngle;
}

@immutable
class PendoloClockworkAnchors {
  const PendoloClockworkAnchors({
    required this.balance,
    required this.balanceR,
    required this.trans,
    required this.transR,
    required this.second,
    required this.secondR,
    required this.idler,
    required this.idlerR,
    required this.orbitR,
    required this.planetR,
    required this.coverR,
    required this.gradientR,
  });

  final Offset balance;
  final double balanceR;
  final Offset trans;
  final double transR;
  final Offset second;
  final double secondR;
  final Offset idler;
  final double idlerR;
  final double orbitR;
  final double planetR;
  final double coverR;
  final double gradientR;
}

PendoloClockworkAnchors resolvePendoloClockworkAnchors(
    PendoloLayout layout) {
  final r = layout.baseRadius;
  final cx = layout.centerX;
  final cy = layout.centerY;
  final balance = Offset(cx + r * 0.2, cy - r * 0.75);
  final trans = Offset(cx + r * 0.32, cy + r * 0.78);
  final second = Offset(cx + r * 0.68, cy + r * 0.76);
  final idler = Offset((trans.dx + second.dx) * 0.5 + r * 0.04,
      (trans.dy + second.dy) * 0.5 - r * 0.02);
  return PendoloClockworkAnchors(
    balance: balance,
    balanceR: r * 0.28,
    trans: trans,
    transR: r * 0.34,
    second: second,
    secondR: r * 0.16,
    idler: idler,
    idlerR: r * 0.08,
    orbitR: r * 0.52,
    planetR: r * 0.16,
    coverR: r * 0.88,
    gradientR: r * 1.65,
  );
}

class PendoloClockworkPainter extends CustomPainter {
  /// 中心暗晕固定用蓝本默认背景色（baseThemes.ts:11 #09090b），
  /// 不随浅色主题（daylight #F5F5F4）变白，否则暗晕反转成亮白斑。
  static const Color gradientInk = Color(0xFF09090B);

  PendoloClockworkPainter({
    required this.layout,
    required this.anchors,
    required this.geometry,
    required this.frame,
    required this.primary,
    required this.accent,
    required this.background,
    required this.coverImage,
    required this.showGradient,
    required this.showCover,
    required this.decor,
  }) : _m = decor == 'full' ? 1.0 : 0.6;

  final PendoloLayout layout;
  final PendoloClockworkAnchors anchors;
  final PendoloGeometry geometry;
  final PendoloClockworkFrame frame;
  final Color primary;
  final Color accent;
  final Color background;
  final ui.Image? coverImage;
  final bool showGradient;
  final bool showCover;
  final String decor;

  // 蓝本 buildPendoloClockworkPalette：full => 1.0，其余（subtle）=> 0.6。
  final double _m;

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..color = c
    ..strokeWidth = w;

  static Paint _fill(Color c) => Paint()
    ..style = PaintingStyle.fill
    ..color = c;

  void _at(Canvas canvas, Offset center, double rotation, void Function() body) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (rotation != 0) canvas.rotate(rotation);
    body();
    canvas.restore();
  }

  void _jewel(Canvas canvas, Offset c, double outer, double inner,
      Color stroke, Color fill, double outerW, double innerW) {
    canvas.drawCircle(c, outer, _stroke(stroke, outerW));
    canvas.drawCircle(c, inner, _stroke(fill, innerW));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = layout.baseRadius;
    final cx = layout.centerX;
    final cy = layout.centerY;
    final center = Offset(cx, cy);
    final esc = frame.escapementAngle;

    // 中心径向渐变：0:.72 / .35:.52 / .7:.20 / 1:0
    // 蓝本设计意图是「暗晕/暗角」(pendoloClockworkDraw2d.ts:197-211
    // "Optional Central Dark Radial Gradient")，默认背景 #09090b。
    // 固定用该深色，不随浅色主题（daylight #F5F5F4）变白，否则暗晕
    // 会反转成中心亮白斑。
    if (showGradient) {
      canvas.drawCircle(
        center,
        anchors.gradientR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _withAlpha(gradientInk, 0.72),
              _withAlpha(gradientInk, 0.52),
              _withAlpha(gradientInk, 0.20),
              _withAlpha(gradientInk, 0),
            ],
            stops: const [0, 0.35, 0.7, 1],
          ).createShader(Rect.fromCircle(center: center, radius: anchors.gradientR)),
      );
    }
    // 封面：蓝本默认 showCover=false；有图时按 coverRadius 圆裁切。
    final image = showCover ? coverImage : null;
    if (image != null) {
      canvas.save();
      canvas.clipPath(Path()
        ..addOval(Rect.fromCircle(center: center, radius: anchors.coverR)));
      final dst = Rect.fromCircle(center: center, radius: anchors.coverR);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        dst,
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.42 * _m),
      );
      canvas.restore();
    }
    if (decor == 'none') return;

    final p10 = _withAlpha(primary, 0.10 * _m);
    final p15 = _withAlpha(primary, 0.15 * _m);
    final a35 = _withAlpha(accent, 0.35 * _m);
    final gearPrimary = _withAlpha(primary, 0.42 * _m);
    final gearSubtle = _withAlpha(primary, 0.32 * _m);
    final gearAccent = _withAlpha(accent, 0.58 * _m);
    final gearStrong = _withAlpha(accent, 0.72 * _m);
    final planet = _withAlpha(primary, 0.24 * _m);
    final jewelFill = _withAlpha(primary, 0.28 * _m);
    final jewelStroke = _withAlpha(primary, 0.65 * _m);
    final mainFill = _withAlpha(primary, 0.08 * _m);
    final balanceFill = _withAlpha(primary, 0.10 * _m);
    final secondFill = _withAlpha(primary, 0.06 * _m);
    final rivet = _withAlpha(primary, 0.25 * _m);
    final guillocheAlt = _withAlpha(accent, 0.07 * _m);
    final genevaAlt = _withAlpha(accent, 0.06 * _m);
    final idlerStroke = _withAlpha(accent, 0.28 * _m);
    final idlerInner = _withAlpha(primary, 0.18 * _m);

    // 表盘刻度圈
    _at(canvas, center, 0, () {
      canvas.drawPath(geometry.rings, _stroke(p15, 1));
      // ticks 带 escapement*.2 旋转
      canvas.save();
      canvas.rotate(esc * 0.2);
      canvas.drawPath(geometry.ticks, _stroke(p15, 1));
      canvas.restore();
      // 每 5 格长刻线叠加强调色
      final outer = r * 1.15;
      for (var i = 0; i < 60; i += 5) {
        final a = i * math.pi * 2 / 60 + esc * 0.2;
        canvas.drawLine(
          Offset((outer - 12) * math.cos(a), (outer - 12) * math.sin(a)),
          Offset(outer * math.cos(a), outer * math.sin(a)),
          _stroke(a35, 1.5),
        );
      }
    });

    // 主齿轮
    _at(canvas, center, esc, () {
      canvas.drawPath(geometry.mainTeeth, _fill(mainFill));
      canvas.drawPath(geometry.mainTeeth, _stroke(gearAccent, 2.2));
      canvas.drawPath(geometry.mainSpokes, _stroke(gearPrimary, 1.8));
      canvas.drawPath(geometry.mainBevel,
          _stroke(_withAlpha(primary, 0.18 * _m), 0.8));
      // guilloche：偶/奇射线颜色不同
      for (var i = 0; i < 48; i++) {
        final a = i * math.pi * 2 / 48;
        final inner = i.isEven
            ? 0.62 * r
            : 0.62 * r + (0.83 - 0.62) * r * 0.3;
        canvas.drawLine(
          Offset(inner * math.cos(a), inner * math.sin(a)),
          Offset(0.83 * r * math.cos(a), 0.83 * r * math.sin(a)),
          _stroke(i.isEven ? p10 : guillocheAlt, 0.7),
        );
      }
      canvas.drawPath(geometry.rivets, _stroke(rivet, 0.8));
    });

    // 太阳小齿轮 + 宝石
    _at(canvas, center, -esc * 2.5, () {
      canvas.drawPath(geometry.sunTeeth, _stroke(gearStrong, 2.1));
    });
    _jewel(canvas, center, 4.5, 2.5, jewelStroke, jewelFill, 1.2, 0.8);

    // 三颗行星齿轮
    for (var i = 0; i < 3; i++) {
      final a = esc * 0.4 + i * math.pi * 2 / 3;
      final c = Offset(cx + anchors.orbitR * math.cos(a),
          cy + anchors.orbitR * math.sin(a));
      _at(canvas, c, -esc * 3 + i * 0.5, () {
        canvas.drawPath(geometry.planetTeeth, _stroke(planet, 1.7));
      });
      _jewel(canvas, c, 3.5, 1.8, jewelStroke, jewelFill, 1, 0.7);
    }

    // 摆轮
    final balanceRot = frame.phase * 0.1;
    _at(canvas, anchors.balance, balanceRot, () {
      canvas.drawPath(geometry.balanceTeeth, _fill(balanceFill));
      canvas.drawPath(geometry.balanceTeeth, _stroke(gearStrong, 2.1));
    });
    _at(canvas, anchors.balance, 0, () {
      canvas.drawPath(geometry.balanceSeat, _stroke(gearSubtle, 1.8));
      canvas.save();
      canvas.rotate(frame.bassOscillation * 0.6 + balanceRot * 0.3);
      canvas.drawPath(
          geometry.hairspring,
          _stroke(_withAlpha(accent, 0.30 * _m), 0.8));
      canvas.restore();
    });
    _jewel(
        canvas, anchors.balance, 3.5, 1.8, jewelStroke, jewelFill, 1, 0.7);

    // 传动轮 + 日内瓦纹
    final transAngle = -esc * 1.4 + frame.transBeatAngle;
    _at(canvas, anchors.trans, transAngle, () {
      canvas.drawPath(geometry.transTeeth, _stroke(gearPrimary, 1.8));
      canvas.drawPath(geometry.transSpokes, _stroke(gearSubtle, 1.5));
      canvas.save();
      canvas.clipPath(Path()
        ..addOval(Rect.fromCircle(
            center: Offset.zero, radius: anchors.transR * 0.8)));
      for (var i = 1; i <= 9; i++) {
        final span = 1.6 * anchors.transR;
        final y = -span / 2 + i * span / 10;
        canvas.drawLine(
            Offset(-anchors.transR, y),
            Offset(anchors.transR, y),
            _stroke(i.isEven ? p10 : genevaAlt, 0.7));
      }
      canvas.restore();
    });
    _jewel(canvas, anchors.trans, 3.5, 1.8, jewelStroke, jewelFill, 1, 0.7);

    // 秒轮
    _at(canvas, anchors.second, frame.secondGearAngle, () {
      canvas.drawPath(geometry.secondTeeth, _fill(secondFill));
      canvas.drawPath(geometry.secondTeeth, _stroke(gearAccent, 1.8));
    });
    _at(canvas, anchors.second, -frame.secondGearAngle, () {
      canvas.drawPath(geometry.secondSpokes, _stroke(gearSubtle, 1.3));
    });
    _jewel(canvas, anchors.second, 2.8, 1.5, jewelStroke, jewelFill, 0.8, 0.6);

    // 惰轮
    _at(canvas, anchors.idler, esc * 2.2, () {
      canvas.drawPath(geometry.idlerTeeth, _stroke(idlerStroke, 1.3));
    });
    _at(canvas, anchors.idler, 0, () {
      canvas.drawPath(geometry.idlerRing, _stroke(idlerInner, 0.8));
    });
    _jewel(canvas, anchors.idler, 2.2, 1.2, jewelStroke, jewelFill, 0.7, 0.5);

    // 焦点轴 + 箭头
    _at(canvas, center, 0, () {
      canvas.drawPath(geometry.axis, _stroke(gearStrong, 2));
    });
  }

  @override
  bool shouldRepaint(covariant PendoloClockworkPainter old) =>
      old.frame != frame ||
      old.layout.baseRadius != layout.baseRadius ||
      old.primary != primary ||
      old.accent != accent ||
      old.background != background ||
      old.coverImage != coverImage ||
      old.showGradient != showGradient ||
      old.showCover != showCover ||
      old.decor != decor;
}

// ---------------------------------------------------------------------------
// 透镜文字层：歌词 ratchet + sweep + 行内字幕，固定在时钟内部。
// ---------------------------------------------------------------------------

@immutable
class PendoloLyricFrame {
  const PendoloLyricFrame({
    required this.items,
    required this.wheelRotationDeg,
    required this.textRotationCorrectionDeg,
    required this.positionMs,
    required this.tracksByIndex,
    required this.fillFractions,
  });

  final List<PendoloLineItem> items;
  final double wheelRotationDeg;
  final double textRotationCorrectionDeg;
  final int positionMs;
  final Map<int, List<PendoloSubtitleTrack>> tracksByIndex;
  final Map<int, double> fillFractions;
}

class PendoloLyricPainter extends CustomPainter {
  PendoloLyricPainter({
    required this.layout,
    required this.frame,
    required this.primary,
    required this.accent,
    required this.secondary,
    required this.fonts,
    required this.subtitleFonts,
    required this.textCache,
    required this.wordColors,
    required this.chorus,
    required this.wave,
    required this.lineGlow,
  });

  final PendoloLayout layout;
  final PendoloLyricFrame frame;
  final Color primary;
  final Color accent;
  final Color secondary;
  final FoliaLyricsFontSettings fonts;
  final FoliaSubtitleSettings subtitleFonts;
  final PendoloTextCache textCache;
  final List<FoliaWordColor> wordColors;
  final PendoloChorusPresentation chorus;
  final PendoloWave? wave;
  final bool lineGlow;

  TextStyle _lyricStyle(double fontPx, Color color, FontWeight? weight) =>
      _applyLyricsFont(
        TextStyle(
          fontSize: fontPx,
          color: _withAlpha(color, fonts.lyricsOpacity),
          fontWeight: weight,
          letterSpacing: 0.01 * fontPx,
          height: 1.2,
        ),
        fonts,
      );

  TextStyle _subtitleStyle(PendoloSubtitleTrack track, Color color) {
    final families = subtitleFonts.subtitleFontInheritsLyrics
        ? _fontFamilies(fonts.fontStyle, fonts.customFontFamily,
            fonts.fallbackFamilies)
        : _fontFamilies(subtitleFonts.subtitleFontStyle,
            subtitleFonts.subtitleFontFamily,
            subtitleFonts.subtitleFontFallbackFamilies);
    return TextStyle(
      fontSize: track.fontPx * subtitleFonts.subtitleFontScale,
      height: 1.5,
      letterSpacing: 0.01 * track.fontPx,
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: _fontWeight(subtitleFonts.subtitleFontWeight) ??
          _fontWeight(track.fontWeightFallback),
      color: _withAlpha(color, subtitleFonts.subtitleOverlayOpacity),
    );
  }

  void _drawLine(
      Canvas canvas, PendoloLineItem item, KaraokeLyricLine line, TextStyle base) {
    final maxWidth = layout.availableTextWidth / item.scale;
    final glowRadius = lineGlow && chorus.isActive
        ? math.max(4.0, (base.fontSize ?? 22) * 0.3 * chorus.glowMultiplier)
        : 4.0; // 固定 blur，不随 energy 变化
    final paintPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.001);
    if (lineGlow) {
      paintPaint.maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius);
    }
    final ranges = buildFoliaWordColorRanges(line.text, wordColors);
    final style = base.copyWith(
        color: _withAlpha(
            item.isActive ? _mixColor(primary, accent, chorus.accentMix) : primary,
            item.isActive ? 0.52 : 0.75));
    var painter = textCache.painter(line.text, style, maxWidth: maxWidth);
    final fill = item.isActive ? (frame.fillFractions[item.index] ?? 0) : 0;

    if (!item.isActive) {
      painter.paint(canvas, Offset.zero);
    } else {
      // 底层：primary alpha .52
      painter.paint(canvas, Offset.zero);
      if (fill > 0) {
        // 顶层：sweep 填充色，按 fillWidth 裁切
        final swept = style.copyWith(
            color: _withAlpha(_mixColor(primary, accent, chorus.accentMix), 1));
        final sweptPainter = textCache.painter(line.text, swept, maxWidth: maxWidth);
        canvas.save();
        final softness = _clampDouble((base.fontSize ?? 22) * 0.42, 8, 16);
        final fillWidth = math.max(0.0, painter.width * fill - softness);
        canvas.clipRect(Rect.fromLTWH(0, 0, fillWidth, painter.height + 40));
        if (chorus.isActive) {
          canvas.drawRect(
              Rect.fromLTWH(0, 0, fillWidth, painter.height), paintPaint);
        }
        sweptPainter.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }
    // 词色覆盖：按 UTF-16 range 绘制对应片段
    for (final range in ranges) {
      if (range.startOffset >= range.endOffset) continue;
      final token = line.text.substring(range.startOffset, range.endOffset);
      final colorStyle = style.copyWith(color: _withAlpha(range.color, 0.9));
      final tokenPainter = textCache.painter(token, colorStyle, maxWidth: maxWidth);
      final before = line.text.substring(0, range.startOffset);
      final beforePainter =
          textCache.painter(before, style, maxWidth: double.infinity);
      tokenPainter.paint(canvas, Offset(beforePainter.width, 0));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lines = frame.items;
    for (final item in lines) {
      // 隐藏超过 ±110° 的行（蓝本 rotating line opacity）
      final opacity = resolvePendoloRotatingLineOpacity(
          item.angleDeg, frame.wheelRotationDeg, item.alpha);
      if (opacity <= 0) continue;
      final dx = item.x - layout.centerX;
      final dy = item.y - layout.centerY;
      Offset offset = Offset(dx, dy);
      double light = 0;
      if (wave != null) {
        final lineWave = resolvePendoloLineWave(wave!, dx, dy);
        offset = Offset(dx + lineWave.dx, dy + lineWave.dy);
        light = lineWave.light;
      }
      canvas.save();
      canvas.translate(layout.centerX + offset.dx, layout.centerY + offset.dy);
      canvas.rotate(frame.textRotationCorrectionDeg * math.pi / 180);
      canvas.rotate(item.angleDeg * 0.35 * math.pi / 180);
      canvas.scale(item.scale);
      final finalOpacity =
          resolvePendoloLitOpacity(opacity, light);
      final fontPx = (item.isActive ? 28 : 22) * fonts.fontScale;
      final base = _lyricStyle(fontPx, primary, null).copyWith(
          color: _withAlpha(
              _withAlpha(primary, item.isActive ? 0.52 : 0.75), finalOpacity));
      _drawLine(canvas, item, _lineForIndex[item.index]!, base);
      final tracks = frame.tracksByIndex[item.index] ?? const [];
      var y = textCache
              .painter(_lineForIndex[item.index]!.text, base,
                  maxWidth: layout.availableTextWidth / item.scale)
              .height +
          6;
      for (final track in tracks) {
        final color = item.isActive
            ? secondary
            : _withAlpha(secondary, 0.6);
        final st = _subtitleStyle(track, color).copyWith(
            color: _withAlpha(color,
                track.opacityFactor * subtitleFonts.subtitleOverlayOpacity));
        final p = textCache.painter(track.text, st,
            maxWidth: layout.availableTextWidth / item.scale);
        p.paint(canvas, Offset(0, y));
        y += p.height + track.gapEm * track.fontPx;
      }
      canvas.restore();
    }
  }

  /// 由外部在绘制前设置（不可构造期持有，避免持有整个歌词列表）。
  static final Map<int, KaraokeLyricLine> _lineForIndex =
      <int, KaraokeLyricLine>{};

  @override
  bool shouldRepaint(covariant PendoloLyricPainter old) =>
      old.frame != frame ||
      old.layout.baseRadius != layout.baseRadius ||
      old.primary != primary ||
      old.accent != accent ||
      old.wave != wave ||
      old.lineGlow != lineGlow;
}

void _bindLyricLines(List<KaraokeLyricLine> lines) {
  PendoloLyricPainter._lineForIndex.clear();
  for (var i = 0; i < lines.length; i++) {
    PendoloLyricPainter._lineForIndex[i] = lines[i];
  }
}

/// 行内 sweep 比例：word timing 优先，缺失时按整行均匀推进。
double pendoloFillFraction(
    KaraokeLyricLine line, int positionMs, List<FoliaSyllable> syllables) {
  if (line.endMs <= line.startMs || positionMs <= line.startMs) return 0;
  if (positionMs >= line.endMs) return 1;
  if (syllables.isEmpty) {
    return lyricLineProgress(
        startMs: line.startMs, endMs: line.endMs, positionMs: positionMs);
  }
  var done = 0;
  for (final s in syllables) {
    if (positionMs >= s.endMs) {
      done++;
    } else if (positionMs >= s.startMs) {
      return (done + (positionMs - s.startMs) / math.max(1, s.endMs - s.startMs)) /
          syllables.length;
    }
  }
  return _clampDouble(done / syllables.length, 0, 1);
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class PendoloStageWidget extends StatefulWidget {
  const PendoloStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<PendoloStageWidget> createState() => _PendoloStageState();
}

class _PendoloStageState extends State<PendoloStageWidget>
    with SingleTickerProviderStateMixin {
  static const int _maxBackwardJumpMs = 1500;

  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;

  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;
  int _lastWallMs = 0;

  final PendoloMotionState _motion = PendoloMotionState();
  final PendoloSpring _spring = PendoloSpring();
  final PendoloWaveState _waveState = PendoloWaveState();
  final PendoloTextCache _textCache = PendoloTextCache();

  PendoloLayout _layout = resolvePendoloLayout(1, 1);
  PendoloClockworkAnchors? _anchors;
  PendoloGeometry? _geometry;
  int _geometryRadiusKey = -1;
  String _geometryTuningKey = '';
  double _lastLayoutWidth = 0;
  double _lastLayoutHeight = 0;
  ui.Image? _coverImage;
  bool _coverRequested = false;
  int _lastLineIndex = -1;
  double _lastEnvelopeMax = 0;
  int _lastWaveTriggerMs = -10000;

  @override
  void initState() {
    super.initState();
    _lastWallMs = DateTime.now().millisecondsSinceEpoch;
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((_) {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    _textCache.dispose();
    super.dispose();
  }

  /// 与 tilt_stage.dart:72-103 相同的锚点时钟：暂停时 freezes。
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

  void _ensureGeometry(PendoloLayout layout, String tuningKey) {
    if (_lastLayoutWidth == layout.width &&
        _lastLayoutHeight == layout.height &&
        _geometryRadiusKey == layout.baseRadius.round() &&
        _geometryTuningKey == tuningKey) {
      return;
    }
    _lastLayoutWidth = layout.width;
    _lastLayoutHeight = layout.height;
    _geometryRadiusKey = layout.baseRadius.round();
    _geometryTuningKey = tuningKey;
    _layout = layout;
    _anchors = resolvePendoloClockworkAnchors(layout);
    _geometry = PendoloGeometry(layout);
  }

  void _requestCover() {
    if (_coverRequested) return;
    _coverRequested = true;
    final provider = widget.stage.coverImage;
    if (provider == null) return;
    provider.resolve(ImageConfiguration.empty).addListener(
      ImageStreamListener((ImageInfo info, bool sync) {
        if (!mounted) return;
        setState(() => _coverImage = info.image);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.stage.theme.resolveForBrightness(Theme.of(context).brightness);
    final t = widget.stage.bGroupTunings;
    final arcRadius = t.d('pendolo', 'arcRadius', 0.42);
    final arcAngleDeg = t.d('pendolo', 'arcAngleDeg', 100.0);
    final wheelCenterX = t.d('pendolo', 'wheelCenterX', 0.0);
    final tickSnappiness = t.d('pendolo', 'tickSnappiness', 2.0);
    final activeScale = t.d('pendolo', 'activeScale', 1.25);
    final decor = t.s('pendolo', 'decor', 'subtle');
    final centerGradient = t.b('pendolo', 'centerGradient', true);
    final showCover = t.b('pendolo', 'cover', false);
    final lineGlow = t.b('pendolo', 'lineGlow', false);
    final mirror = t.b('pendolo', 'mirror', false);
    final geometryTuningKey =
        '$arcRadius|$arcAngleDeg|$wheelCenterX|$tickSnappiness|$activeScale|$decor|$centerGradient|$showCover|$lineGlow|$mirror';
    _spring.tickSnappiness = tickSnappiness;
    final nowMs = _effectiveNowMs();
    final wall = DateTime.now().millisecondsSinceEpoch;
    final rawDt = (wall - _lastWallMs) / 1000;
    _lastWallMs = wall;
    // 暂停时把 dt 归零 → 整个时钟（摆轮/秒轮/传动轮/歌词弹簧）冻结。
    final dt = widget.stage.playingNow()
        ? math.min(0.05, math.max(0.0, rawDt))
        : 0.0;

    return LayoutBuilder(builder: (context, constraints) {
      final width = math.max(1.0, constraints.maxWidth.isFinite ? constraints.maxWidth : 800.0);
      final height = math.max(1.0, constraints.maxHeight.isFinite ? constraints.maxHeight : 400.0);
      _requestCover();
      _ensureGeometry(
        resolvePendoloLayout(
          width,
          height,
          mirror: mirror,
          arcRadius: arcRadius,
          arcAngleDeg: arcAngleDeg,
          wheelCenterX: wheelCenterX,
        ),
        geometryTuningKey,
      );

      final layout = _layout;
      final anchors = _anchors!;
      final geometry = _geometry!;
      final lines = widget.stage.lyrics.lines;
      _bindLyricLines(lines);

      final activeIndex = lines.isEmpty
          ? -1
          : widget.stage.lyrics.activeIndex(Duration(milliseconds: nowMs));
      final target = activeIndex.toDouble();
      if (activeIndex >= 0 && activeIndex != _lastLineIndex) {
        _lastLineIndex = activeIndex;
      }

      final primary = theme.primary;
      final accent = theme.accent;
      final secondary = theme.secondaryColor;
      final font = widget.stage.lyricsFont;
      final subtitle = widget.stage.subtitleSettings;
      final baseStyle = _lyricMeasureStyle(font);
      final subtitleFontPx = (subtitle.subtitleFontInheritsLyrics
              ? font.fontScale
              : subtitle.subtitleFontScale) *
          subtitle.subtitleFontScale;
      final subtitleStyle = TextStyle(
          fontSize: 16 * subtitleFontPx,
          height: 1.5,
          fontFamily: _fontFamilies(font.fontStyle, font.customFontFamily,
              font.fallbackFamilies).first);

      final blockHeights = <double>[];
      for (var i = 0; i < lines.length; i++) {
        if ((i - target).abs() > 10) {
          blockHeights.add(0);
          continue;
        }
        final main = _textCache.height(
            lines[i].text, baseStyle,
            maxWidth: layout.availableTextWidth / activeScale);
        final tracks = resolvePendoloSubtitleTracks(
            line: lines[i],
            mode: subtitle.subtitleContentMode,
            hidden: subtitle.hidePlayerTranslationSubtitle,
            focal: i == activeIndex,
            subtitleFontScale: subtitle.subtitleFontScale);
        var extra = 0.0;
        for (final t in tracks) {
          extra += _textCache.height(t.text, subtitleStyle,
                  maxWidth: layout.availableTextWidth / activeScale) +
              t.gapEm * t.fontPx;
        }
        blockHeights.add((main + extra) * activeScale);
      }

      _spring.target = target;
      _spring.step(dt);
      final gearRotation = _spring.value * layout.angleStepRad;

      // 包络 → wave：stage.envelopeSource 为近似包络，无真实 DrumHits。
      // 这里只按阈值检测 kick/snare/hat 的上沿触发蓝本的 wave lens 数学，
      // 不构造、不伪造任何鼓点时间序列。
      final env = widget.stage.envelopeSource?.sampleAt(
              Duration(milliseconds: nowMs)) ??
          FoliaEnvelopeSnapshot.zero;
      final beatActive = widget.stage.smartBeat.active;
      final envelopeMax = math.max(env.kick, math.max(env.snare, env.hat));
      if (beatActive && envelopeMax > 0.34 && envelopeMax > _lastEnvelopeMax &&
          nowMs - _lastWaveTriggerMs > 180) {
        triggerPendoloWave(_waveState,
            nowMs: nowMs.toDouble(),
            beatPeriodMs: 500.0,
            gain: math.min(1, envelopeMax + env.drums * 0.5),
            punch: math.min(1, env.drums));
        _lastWaveTriggerMs = nowMs;
      }
      _lastEnvelopeMax = envelopeMax;

      final frame = stepPendoloMotion(
        _motion,
        dt,
        env.bass,
        !widget.stage.playingNow(),
        pendoloMotionProfile('normal'),
      );

      final items = calculatePendoloWheelLayout(
        lines: lines,
        targetLineIndex: target,
        layout: layout,
        lineBlockHeights: blockHeights,
        mirror: mirror,
        activeScale: activeScale,
      );
      final wheelRotationDeg =
          -(_spring.value - target) * layout.angleStepRad * 180 / math.pi;
      final railRotationDeg = wheelRotationDeg * layout.sideSign;
      final textCorrection = -railRotationDeg * 0.65;

      final tracksByIndex = <int, List<PendoloSubtitleTrack>>{};
      final fillFractions = <int, double>{};
      for (final item in items) {
        final line = lines[item.index];
        tracksByIndex[item.index] = resolvePendoloSubtitleTracks(
          line: line,
          mode: subtitle.subtitleContentMode,
          hidden: subtitle.hidePlayerTranslationSubtitle,
          focal: item.isActive,
          subtitleFontScale: subtitle.subtitleFontScale,
        );
        final syllables = line.hasWordTiming
            ? syllablesForWords(line.words)
            : <FoliaSyllable>[];
        fillFractions[item.index] =
            pendoloFillFraction(line, nowMs, syllables);
      }

      final chorus = resolvePendoloChorusPresentation(
          false, widget.stage.playingNow(), pendoloNormalProfile);
      final wave = resolvePendoloWave(
          _waveState, nowMs.toDouble(), layout.baseRadius, resolvePendoloWaveReach(layout));
      final clockFrame = PendoloClockworkFrame(
        escapementAngle: gearRotation,
        phase: frame.phase,
        bassOscillation: frame.bassOscillation,
        secondGearAngle: frame.secondGearAngle,
        transBeatAngle: frame.transBeatAngle,
      );
      final lyricFrame = PendoloLyricFrame(
        items: items,
        wheelRotationDeg: wheelRotationDeg,
        textRotationCorrectionDeg: textCorrection,
        positionMs: nowMs,
        tracksByIndex: tracksByIndex,
        fillFractions: fillFractions,
      );

      return CustomPaint(
        painter: PendoloClockworkPainter(
          layout: layout,
          anchors: anchors,
          geometry: geometry,
          frame: clockFrame,
          primary: primary,
          accent: accent,
          background: theme.background,
          coverImage: _coverImage,
          showGradient: centerGradient,
          showCover: showCover,
          decor: decor,
        ),
        foregroundPainter: PendoloLyricPainter(
          layout: layout,
          frame: lyricFrame,
          primary: primary,
          accent: accent,
          secondary: secondary,
          fonts: font,
          subtitleFonts: subtitle,
          textCache: _textCache,
          wordColors: theme.wordColors,
          chorus: chorus,
          wave: wave,
          lineGlow: lineGlow,
        ),
        child: const SizedBox.expand(),
      );
    });
  }
}

TextStyle _lyricMeasureStyle(FoliaLyricsFontSettings font) {
  final families =
      _fontFamilies(font.fontStyle, font.customFontFamily, font.fallbackFamilies);
  return TextStyle(
    fontSize: 28 * font.fontScale,
    height: 1.2,
    fontFamily: families.first,
    fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
    fontWeight: _fontWeight(font.fontWeight),
  );
}

FoliaStageStyle pendoloStageStyle() => FoliaStageStyle(
      id: 'pendolo',
      label: '时计',
      builder: (context, stage) => PendoloStageWidget(stage: stage),
    );

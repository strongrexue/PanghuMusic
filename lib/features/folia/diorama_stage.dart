/// Folia「镜台」(diorama) 样式：点阵文字在伪 3D 点云里穿行，镜头跟字运镜。
///
/// 蓝本核对（只读，见 _analysis/probe_b_diorama.md）：
///   src/types/visualizerModes.ts:21 / zh-CN.ts:2443 → id 'diorama'，中文名「镜台」。
///   entry.tsx:14-20 order=120, labelFallback '镜台'。
///   three.js + @react-three/fiber + 自定义 ShaderMaterial（顶点位移）无法
///   1:1 移植到 Flutter（仅片元 shader）；本实现用 CustomPainter 做 CPU 伪 3D：
///   手写透视投影 + 涟漪位移 + 三色粒子 + 三种跟唱观感（报告 §7/§8）。
///   字幕由宿主共享的 VisualizerSubtitleOverlay 负责，本样式不画字幕。
library;

import 'dart:async';
import 'dart:math' as math;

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

// ---------------------------------------------------------------------------
// 调音常量（报告 §2/§3：cameraPath / particleModel / sceneConstants）
// ---------------------------------------------------------------------------

/// 镜台可调参数；默认值取蓝本，纯值对象便于测试与非破坏 copyWith。
@immutable
class DioramaTuning {
  const DioramaTuning({
    this.cameraSpeed = 1.0, // 0.55–1.85
    this.motionAmount = 1.0, // 0.4–1.6
    this.audioReactivity = 0.8, // 0–1.5
    this.particleDensity = 900, // 96–1536 步 24；Flutter 总量上限见 safeDensity
    this.particleScale = 1.0, // 0.65–1.6
    this.fogNear = 12.0, // dioramaSceneConstants.ts:50-61
    this.fogFar = 30.0,
    this.fontPx = 0.62, // 字号（相对单位，乘屏幕尺寸）
    this.glowEnabled = true,
    this.glowIntensity = 1.0,
    // 蓝本 DEFAULT_DIORAMA_TUNING soulEnabled=true（灵魂出窍默认开，
    // 唱完脱离上浮；soulActiveEnabled 默认 false，只做唱后脱离）。
    this.soulEnabled = true,
    this.soulIntensity = 1.0,
    this.gradientEnabled = true,
    this.gradientIntensity = 1.0,
    this.keywordColoringEnabled = true,
  });

  final double cameraSpeed;
  final double motionAmount;
  final double audioReactivity;
  final int particleDensity;
  final double particleScale;
  final double fogNear;
  final double fogFar;
  final double fontPx;
  final bool glowEnabled;
  final double glowIntensity;
  final bool soulEnabled;
  final double soulIntensity;
  final bool gradientEnabled;
  final double gradientIntensity;
  final bool keywordColoringEnabled;

  static const DioramaTuning defaults = DioramaTuning();

  /// Flutter 上限：默认 ≤1200 点以防卡顿（报告 §7）。
  /// 蓝本密度是每簇点数（默认 576、单簇上限 1024），总量无上限；
  /// Flutter CPU 绘制扛不住总量，默认 900 点、用户可调到 1200。
  int get safeDensity => math.min(particleDensity, 1200);

  double get intensityClamped => math.max(
        0.1,
        math.min(1.5, math.max(math.max(glowIntensity, soulIntensity), gradientIntensity)),
      );
}

// ---------------------------------------------------------------------------
// 轻量 Vec3 + 手写透视投影（cameraPath.ts 移植）
// ---------------------------------------------------------------------------

@immutable
class DioramaVec3 {
  const DioramaVec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  DioramaVec3 operator +(DioramaVec3 o) =>
      DioramaVec3(x + o.x, y + o.y, z + o.z);
  DioramaVec3 operator -(DioramaVec3 o) =>
      DioramaVec3(x - o.x, y - o.y, z - o.z);
  DioramaVec3 operator *(double s) => DioramaVec3(x * s, y * s, z * s);

  DioramaVec3 normalize() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len <= 1e-9) return const DioramaVec3(0, 0, 1);
    return DioramaVec3(x / len, y / len, z / len);
  }
}

@immutable
class DioramaCameraPose {
  const DioramaCameraPose({
    required this.position,
    required this.yaw,
    required this.pitch,
    required this.roll,
  });
  final DioramaVec3 position;
  final double yaw;
  final double pitch;
  final double roll;

  // 值相等便于纯函数测试。
  @override
  bool operator ==(Object other) =>
      other is DioramaCameraPose &&
      other.position.x == position.x &&
      other.position.y == position.y &&
      other.position.z == position.z &&
      other.yaw == yaw &&
      other.pitch == pitch &&
      other.roll == roll;

  @override
  int get hashCode => Object.hash(position.x, position.y, position.z, yaw, pitch, roll);
}

@immutable
class DioramaProjected {
  const DioramaProjected({
    required this.x,
    required this.y,
    required this.depth,
    required this.scale,
    required this.visible,
  });
  final double x;
  final double y;
  final double depth;
  final double scale;
  final bool visible;
}

/// Unity 临界阻尼 smoothDamp（cameraPath.ts:121-132）。
double dioramaSmoothDamp(
  double current,
  double target,
  double velocity,
  double smoothTime,
  double delta,
) {
  if (smoothTime <= 0) return target;
  final omega = 2.0 / smoothTime;
  final x = omega * delta;
  final exp = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x);
  final change = current - target;
  final temp = (velocity + omega * change) * delta;
  return target + (change + temp) * exp;
}

/// 手写透视投影：先减相机位，再按 yaw / pitch 旋转到相机空间。
/// focal = min(w,h)/(2 tan(fov/2))，depth<=near 判为不可见。
DioramaProjected dioramaProject(
  DioramaVec3 point,
  DioramaCameraPose camera, {
  required Size viewport,
  double fov = 0.9,
  double near = 0.3,
}) {
  final dx = point.x - camera.position.x;
  final dy = point.y - camera.position.y;
  final dz = point.z - camera.position.z;

  final cy = math.cos(camera.yaw);
  final sy = math.sin(camera.yaw);
  final x1 = dx * cy - dz * sy;
  final z1 = dx * sy + dz * cy;

  final cp = math.cos(camera.pitch);
  final sp = math.sin(camera.pitch);
  final y1 = dy * cp - z1 * sp;
  final depth = dy * sp + z1 * cp;

  if (depth <= near) {
    return const DioramaProjected(x: 0, y: 0, depth: 0, scale: 0, visible: false);
  }
  final focal = math.min(viewport.width, viewport.height) /
      (2.0 * math.tan(fov / 2.0));
  final scale = focal / depth;
  return DioramaProjected(
    x: viewport.width / 2.0 + x1 * scale,
    y: viewport.height / 2.0 - y1 * scale,
    depth: depth,
    scale: scale,
    visible: true,
  );
}

/// 可见度（蓝本 dioramaSceneUnits.ts resolveTextLife + three.js Fog）：
/// 贴近镜头时溶解（TEXT_DISSOLVE 0.9–2.0，smoothstep），2.0–near 全显，
/// near–far 线性雾化到背景色，far 之外不可见。旧版把 near（12）当溶解
/// 带用，导致 12 以内的歌词/粒子全被抹掉，且在 depth 24 处跳变。
double dioramaFogAlpha(double depth, double near, double far) {
  // 近端溶解：TEXT_DISSOLVE_END 0.9 → TEXT_DISSOLVE_START 2.0。
  const dissolveEnd = 0.9;
  const dissolveStart = 2.0;
  if (depth <= dissolveEnd) return 0;
  if (depth < dissolveStart) {
    final t = (depth - dissolveEnd) / (dissolveStart - dissolveEnd);
    return t * t * (3 - 2 * t);
  }
  // three.js Fog：near 之前全显，near–far 线性淡出。
  if (depth <= near) return 1;
  if (depth >= far) return 0;
  return 1 - (depth - near) / (far - near);
}

// ---------------------------------------------------------------------------
// 相机路径 / 13 种运镜（cameraPath.ts:344-362）
// ---------------------------------------------------------------------------

/// 蓝本 13 种运镜手法。
enum DioramaShot {
  pushIn,
  pullBack,
  orbit,
  track,
  crane,
  hold,
  swell,
  spiral,
  pendulum,
  flyby,
  arc,
  float,
  glide,
}

const List<DioramaShot> kDioramaShots = DioramaShot.values;

/// 稳定选择运镜：按行序 + 段落类型映射，纯函数、确定性。
DioramaShot dioramaShotForLine(int lineIndex, {String section = 'verse'}) {
  if (section == 'hook' || section == 'drop') {
    return kDioramaShots[(lineIndex * 3 + 2) % kDioramaShots.length];
  }
  return kDioramaShots[lineIndex % kDioramaShots.length];
}

/// buildDioramaPath 的逐行 yaw/pitch 正弦步进（cameraPath.ts:38-45,223-254）。
/// STEP_DISTANCE=8 / MAX_YAW=0.5 / MAX_PITCH=0.32。
({double yaw, double pitch}) dioramaPathAngles(int lineIndex, int seed) {
  final phase = lineIndex * 0.7 + (seed % 97) * 0.019;
  return (
    yaw: 0.5 * math.sin(phase),
    pitch: 0.32 * math.sin(phase * 0.63 + 1.1),
  );
}

/// resolveReadHeadTruck：allowed*tanh(wordOffset/allowed) 饱和跟字。
double dioramaResolveReadHeadTruck(
  double wordOffset, {
  double allowed = 1.4,
}) {
  if (allowed <= 0) return 0;
  final x = wordOffset / allowed;
  // tanh 饱和：2/(1+e^-2x)-1，避免依赖 dart:math 的 tanh（SDK 版本差异）。
  return allowed * (2 / (1 + math.exp(-2 * x)) - 1);
}

/// 逐行相机位姿：沿 -Z 前进（STEP_DISTANCE=8），叠加运镜偏移与跟字横移。
/// [progress] 为该行内 0..1，[wordOffset] 为当前字相对行中心的归一化偏移。
DioramaCameraPose dioramaCameraPose({
  required int lineIndex,
  required double progress,
  required double wordOffset,
  required int seed,
  required DioramaShot shot,
  double stepDistance = 8.0,
  double motionAmount = 1.0,
  double cameraSpeed = 1.0,
}) {
  final angles = dioramaPathAngles(lineIndex, seed);
  final t = progress * cameraSpeed;
  final truck = dioramaResolveReadHeadTruck(wordOffset);

  var x = math.sin(angles.yaw * 2.2 + t) * 0.6 * motionAmount + truck;
  var y = math.cos(angles.pitch * 2.0 + t) * 0.35 * motionAmount;
  var z = -lineIndex * stepDistance - t * stepDistance * 0.25;
  var yaw = angles.yaw;
  var pitch = angles.pitch;
  var roll = 0.0;

  switch (shot) {
    case DioramaShot.pushIn:
      z += t * 2.2;
      break;
    case DioramaShot.pullBack:
      z -= t * 2.0;
      break;
    case DioramaShot.orbit:
      x += math.sin(t * math.pi * 2) * 1.2 * motionAmount;
      yaw += math.sin(t * math.pi * 2) * 0.35;
      break;
    case DioramaShot.track:
      x += t * 1.6 * motionAmount;
      break;
    case DioramaShot.crane:
      y += t * 1.4 * motionAmount;
      pitch -= t * 0.18;
      break;
    case DioramaShot.hold:
      x *= 0.25;
      y *= 0.25;
      break;
    case DioramaShot.swell:
      z += math.sin(t * math.pi) * 1.0;
      break;
    case DioramaShot.spiral:
      x += math.sin(t * math.pi * 4) * 0.9 * motionAmount;
      y += math.cos(t * math.pi * 4) * 0.9 * motionAmount;
      roll += t * 0.12;
      break;
    case DioramaShot.pendulum:
      x += math.sin(t * math.pi * 2) * 1.4 * motionAmount;
      roll += math.sin(t * math.pi * 2) * 0.08;
      break;
    case DioramaShot.flyby:
      x += (t - 0.5) * 4.0 * motionAmount;
      break;
    case DioramaShot.arc:
      y += math.sin(t * math.pi) * 1.1 * motionAmount;
      yaw += math.cos(t * math.pi) * 0.2;
      break;
    case DioramaShot.float:
      y += math.sin(t * math.pi * 3) * 0.4 * motionAmount;
      break;
    case DioramaShot.glide:
      x += math.sin(t * math.pi) * 0.8 * motionAmount;
      z -= t * 1.0;
      break;
  }

  return DioramaCameraPose(
    position: DioramaVec3(x, y, z),
    yaw: yaw,
    pitch: pitch,
    roll: roll,
  );
}

// ---------------------------------------------------------------------------
// 包络 / 频段追踪（dioramaParticleModel.ts:274-342,353-382）
// ---------------------------------------------------------------------------

/// 通用包络跟随（attack / release 指数），与引擎 stepDioramaEnvelope 同式。
double dioramaEnvelopeStep(
  double current,
  double target,
  double attack,
  double release,
  double delta,
) {
  final rate = target > current ? attack : release;
  return current + (target - current) * (1.0 - math.exp(-rate * delta));
}

/// 5 段 AudioBands → 蓝本 3 段（bass / mid+vocal / treble）。
({double bass, double mid, double treble}) dioramaMapAudioBands(
  AudioBands bands,
) =>
    (
      bass: bands.bass.clamp(0.0, 1.0),
      mid: ((bands.mid + bands.vocal) * 0.5).clamp(0.0, 1.0),
      treble: bands.treble.clamp(0.0, 1.0),
    );

/// 从统一包络源映射到像素点音频响应三元组（报告 §4 5→3 映射）。
({double bass, double mid, double treble}) dioramaMapEnvelope(
  FoliaEnvelopeSnapshot env,
  AudioBands bands,
) {
  final mapped = dioramaMapAudioBands(bands);
  return (
    bass: (mapped.bass * 0.55 + env.bass * 0.45).clamp(0.0, 1.0),
    mid: (mapped.mid * 0.55 + env.vocals * 0.45).clamp(0.0, 1.0),
    treble: (mapped.treble * 0.55 + env.hat * 0.45).clamp(0.0, 1.0),
  );
}

@immutable
class DioramaBandState {
  const DioramaBandState({
    this.fast = 0,
    this.floor = 0,
    this.peak = 0.001,
    this.transient = 0,
    this.sustained = 0,
    this.onset = false,
  });
  final double fast;
  final double floor;
  final double peak;
  final double transient;
  final double sustained;
  final bool onset;

  static const zero = DioramaBandState();
}

/// 单频段 tracker：Schmitt HIGH=0.42 / LOW=0.2 触发单帧 onset。
/// 常量 FAST_ATTACK 22/RELEASE 7，FLOOR_RISE 2.5/FALL 4，PEAK_RISE 9/FALL 0.28。
DioramaBandState dioramaBandTrackerStep(
  DioramaBandState state,
  double level,
  double delta,
) {
  const fastAttack = 22.0;
  const fastRelease = 7.0;
  const floorRise = 2.5;
  const floorFall = 4.0;
  const peakRise = 9.0;
  const peakFall = 0.28;
  const high = 0.42;
  const low = 0.2;

  final fast = dioramaEnvelopeStep(
    state.fast,
    level,
    fastAttack,
    fastRelease,
    delta,
  );
  final floorRate = level > state.floor ? floorRise : floorFall;
  final floor = state.floor +
      (level - state.floor) * (1.0 - math.exp(-floorRate * delta));
  final peakRate = level > state.peak ? peakRise : peakFall;
  final peak = state.peak +
      (level - state.peak) * (1.0 - math.exp(-peakRate * delta));
  final span = math.max(0.001, peak - floor);
  final value = ((fast - floor) / span).clamp(0.0, 1.0);

  var onset = state.onset;
  if (!state.onset && value >= high) {
    onset = true;
  } else if (state.onset && value <= low) {
    onset = false;
  }
  return DioramaBandState(
    fast: fast,
    floor: floor,
    peak: peak,
    transient: state.onset ? 0 : value,
    sustained: (fast / math.max(0.001, peak)).clamp(0.0, 1.0),
    onset: onset,
  );
}

/// resolveDioramaParticleAudioResponse 简化式：flowSpeed 0.3+sustained*1.25 (≤1.55)。
double dioramaFlowSpeed(double sustained) =>
    math.min(1.55, 0.3 + sustained.clamp(0.0, 1.0) * 1.25);

// ---------------------------------------------------------------------------
// 涟漪（dioramaParticleShaders.ts:130-173）：高斯包络 × sin
// ---------------------------------------------------------------------------

/// 单涟漪对距离 d 的位移：波峰沿 distance = age*speed 传播，包络随时间衰减。
double dioramaRipple(
  double distance,
  double age, {
  double speed = 6.0,
  double width = 1.8,
  double amplitude = 1.0,
}) {
  if (age <= 0) return 0;
  final center = age * speed;
  final offset = distance - center;
  final envelope = math.exp(-(offset * offset) / (2.0 * width * width));
  return envelope * math.sin(offset * 3.2) * amplitude *
      math.exp(-age * 0.8);
}

/// 欠阻尼弹簧（dioramaParticleModel.ts:491-507）：acc=(target-v)*150-vel*15。
({double value, double velocity}) dioramaSpringStep(
  double value,
  double velocity,
  double target, {
  double dt = 1.0 / 240.0,
}) {
  var v = value;
  var vel = velocity;
  var remaining = dt.clamp(0.0, 1.0 / 30.0);
  const step = 1.0 / 240.0;
  while (remaining > 0) {
    final h = remaining < step ? remaining : step;
    final acc = (target - v) * 150.0 - vel * 15.0;
    vel += acc * h;
    v += vel * h;
    remaining -= h;
  }
  return (value: v, velocity: vel);
}

// ---------------------------------------------------------------------------
// 三色粒子配色（dioramaParticleShaders.ts:285-337）
// ---------------------------------------------------------------------------

/// primary/accent/secondary 余弦相位混合；hot 时向 accent 偏移。
Color dioramaThreeColorMix(
  Color primary,
  Color accent,
  Color secondary,
  double phase,
  double hot,
) {
  final t = phase * math.pi * 2;
  var w0 = (1 + math.cos(t)) * 0.5;
  var w1 = (1 + math.cos(t - 2 * math.pi / 3)) * 0.5;
  var w2 = (1 + math.cos(t - 4 * math.pi / 3)) * 0.5;
  final sum = w0 + w1 + w2;
  w0 /= sum;
  w1 /= sum;
  w2 /= sum;
  // hot 把权重推向 accent。
  final shift = hot.clamp(0.0, 1.0) * 0.5;
  w1 += shift;
  final norm = w0 + w1 + w2;
  final r = (primary.r * w0 + accent.r * w1 + secondary.r * w2) / norm;
  final g = (primary.g * w0 + accent.g * w1 + secondary.g * w2) / norm;
  final b = (primary.b * w0 + accent.b * w1 + secondary.b * w2) / norm;
  return Color.fromRGBO(
    (r.clamp(0.0, 1.0) * 255).round(),
    (g.clamp(0.0, 1.0) * 255).round(),
    (b.clamp(0.0, 1.0) * 255).round(),
    1,
  );
}

/// 关键字着色：主题 wordColors + 语义色兜底，唱到才显现由调用方按 sungMix 控制。
Color dioramaColorForWord(
  String word,
  FoliaTheme theme, {
  bool keywordColoring = true,
  Color? fallback,
}) {
  final base = fallback ?? theme.primary;
  if (!keywordColoring) return base;
  final configured = resolveFoliaWordColor(word, theme.wordColors, base);
  if (configured != base) return configured;
  final semantic = semanticColorForWord(word);
  return semantic ?? base;
}

// ---------------------------------------------------------------------------
// 10 族粒子场（dioramaParticleSurfaces.ts:45-56 + geometryVisibility）
// ---------------------------------------------------------------------------

/// 10 族：点云 / 长廊 / 立方体 / 圆柱 / 圆环 / 四面晶体 / 环带 / 团块 / 缎带 /  strands。
enum DioramaFamily {
  pointCloud,
  corridor,
  box,
  cylinder,
  torus,
  tetra,
  rings,
  blobs,
  ribbons,
  strands,
}

const List<DioramaFamily> kDioramaFamilies = DioramaFamily.values;

/// 族尺寸常量（蓝本 BOX 0.55 / CYLINDER 0.58 / TORUS 0.68+TUBE 0.12 / CORRIDOR 7.4）。
double dioramaFamilySize(DioramaFamily family) {
  switch (family) {
    case DioramaFamily.pointCloud:
      return 1.0;
    case DioramaFamily.corridor:
      return 7.4;
    case DioramaFamily.box:
      return 0.55;
    case DioramaFamily.cylinder:
      return 0.58;
    case DioramaFamily.torus:
      return 0.68;
    case DioramaFamily.tetra:
      return 1.0;
    case DioramaFamily.rings:
      return 0.8;
    case DioramaFamily.blobs:
      return 0.6;
    case DioramaFamily.ribbons:
      return 0.7;
    case DioramaFamily.strands:
      return 0.5;
  }
}

/// 固定种子 LCG：粒子场确定性（同 seed/count/family 必得同序列）。
double dioramaRand(int seed, int index) {
  final raw = (seed * 1664525 + index * 1013904223 + 1013904223) &
      0x7fffffff;
  return raw / 0x7fffffff;
}

@immutable
class DioramaParticle {
  const DioramaParticle({
    required this.base,
    required this.normal,
    required this.phase,
    required this.radius,
    required this.family,
  });
  final DioramaVec3 base;
  final DioramaVec3 normal;
  final double phase; // 三色相位种子 0..1
  final double radius; // localRadius
  final DioramaFamily family;
}

/// 生成粒子场：按族把 0..1 的均匀采样映射到对应几何表面。
List<DioramaParticle> dioramaBuildParticleField({
  required int count,
  required int seed,
  DioramaFamily family = DioramaFamily.pointCloud,
}) {
  final n = count.clamp(0, 65536);
  final particles = <DioramaParticle>[];
  final size = dioramaFamilySize(family);
  for (var i = 0; i < n; i++) {
    final a = dioramaRand(seed, i * 3) * math.pi * 2;
    final b = dioramaRand(seed, i * 3 + 1) * math.pi * 2;
    final c = dioramaRand(seed, i * 3 + 2);
    late DioramaVec3 base;
    late DioramaVec3 normal;
    switch (family) {
      case DioramaFamily.corridor:
        final r = size * (0.75 + c * 0.25);
        base = DioramaVec3(r * math.cos(a), r * math.sin(a), b * 2 - size);
        normal = DioramaVec3(math.cos(a), math.sin(a), 0);
        break;
      case DioramaFamily.box:
        base = DioramaVec3(
          (c - 0.5) * size * 2,
          (dioramaRand(seed, i + 7) - 0.5) * size * 2,
          (dioramaRand(seed, i + 19) - 0.5) * size * 2,
        );
        normal = DioramaVec3(math.cos(a), math.sin(a), math.cos(b));
        break;
      case DioramaFamily.cylinder:
        base = DioramaVec3(
          size * math.cos(a),
          size * math.sin(a),
          (c - 0.5) * size * 4,
        );
        normal = DioramaVec3(math.cos(a), math.sin(a), 0);
        break;
      case DioramaFamily.torus:
        final tube = 0.12;
        final r = size + tube * math.cos(b);
        base = DioramaVec3(
          r * math.cos(a),
          tube * math.sin(b),
          r * math.sin(a),
        );
        normal = DioramaVec3(
          math.cos(a) * math.cos(b),
          math.sin(b),
          math.sin(a) * math.cos(b),
        );
        break;
      case DioramaFamily.tetra:
        // 4 面：用三个方向符号近似顶点云。
        final face = i % 4;
        final u = c - 0.5;
        final v = dioramaRand(seed, i + 31) - 0.5;
        base = DioramaVec3(
          u * size * 2 + (face == 0 ? size : 0),
          v * size * 2 + (face == 1 ? size : 0),
          (face == 2 ? size : 0) + (face == 3 ? -size : 0),
        );
        normal = DioramaVec3(u, v, 0.5).normalize();
        break;
      case DioramaFamily.rings:
        final r = size * (0.6 + (i % 3) * 0.2);
        base = DioramaVec3(r * math.cos(a), r * math.sin(a) * 0.15, r * math.sin(a));
        normal = DioramaVec3(math.cos(a), 0, math.sin(a));
        break;
      case DioramaFamily.blobs:
        final r = size * math.sqrt(c);
        base = DioramaVec3(
          r * math.cos(a) * math.sin(b),
          r * math.cos(b),
          r * math.sin(a) * math.sin(b),
        );
        normal = DioramaVec3(base.x, base.y, base.z).normalize();
        break;
      case DioramaFamily.ribbons:
        base = DioramaVec3(
          (c - 0.5) * size * 6,
          math.sin(a) * size,
          math.cos(a) * size * 0.4,
        );
        normal = DioramaVec3(0, math.cos(a), -math.sin(a));
        break;
      case DioramaFamily.strands:
        base = DioramaVec3(
          (c - 0.5) * size * 8,
          (dioramaRand(seed, i + 41) - 0.5) * size * 2,
          math.sin(a) * size,
        );
        normal = DioramaVec3(0, math.cos(b), math.sin(a));
        break;
      case DioramaFamily.pointCloud:
        final r = size * (1.5 + c * 4.5);
        base = DioramaVec3(
          r * math.cos(a) * math.sin(b),
          r * math.cos(b),
          r * math.sin(a) * math.sin(b),
        );
        normal = DioramaVec3(base.x, base.y, base.z).normalize();
        break;
    }
    particles.add(
      DioramaParticle(
        base: base,
        normal: normal,
        phase: c,
        radius: size * (0.045 + c * 0.06),
        family: family,
      ),
    );
  }
  return particles;
}

/// 走廊点阵场（蓝本 dioramaGeometry.ts：box/sphere/cone 簇沿走廊排布，
/// 行距 DIORAMA_STEP_DISTANCE=8）。粒子分三层：沿走廊的形状簇
/// （圆柱/方块/球/四面体 —— 蓝本的 box/sphere/cone 在本移植里对应
/// box/blobs/cylinder，cone 对应 tetra）、半径 7.4 的隧道环层
/// （蓝本 dioramaParticleCorridor.ts 的固定圆柱隧道），其余为环境
/// 点云尘。单用 pointCloud 只能得到弥散球形尘，形不成蓝本视频里
/// 那种点阵圆柱/结构。
List<DioramaParticle> dioramaBuildCorridorField({
  required int count,
  required int seed,
}) {
  // 蓝本 buildFormation 按运镜配单族造型：box/sphere/cone 为主
  // （sphere 在本移植里是 cylinder 圆柱面，cone 是 tetra 四面体面），
  // torus 只在 orbit/arc/hold 三种运镜出现。旧版五簇里 torus/rings
  // 占两席，画面上读成扁平圆环；现改为 cylinder/box/blobs/tetra，
  // cylinder 占两席（点阵圆柱是镜台的标志造型）。
  const clusterFamilies = <DioramaFamily>[
    DioramaFamily.cylinder,
    DioramaFamily.box,
    DioramaFamily.blobs,
    DioramaFamily.tetra,
    DioramaFamily.cylinder,
  ];
  // 簇沿走廊的 z 槽（相对场中心；场中心在相机前方 8 单位，
  // 深度 ≈ 8 + z，落在可见/雾化带 2–30 内）。
  const clusterZ = [-4.0, 2.0, 8.0, 14.0, 20.0];
  // 簇放大倍数：族尺寸 0.55–0.8 太小，放大后才读得出结构。
  const clusterScale = 2.2;
  final n = count.clamp(0, 65536);
  final particles = <DioramaParticle>[];
  // 预算：形状簇 55% + 隧道环 20% + 环境尘 25%。
  final clusterBudget = (n * 0.55).round();
  final perCluster = clusterBudget ~/ clusterZ.length;
  for (var k = 0; k < clusterZ.length; k++) {
    final family = clusterFamilies[(seed + k) % clusterFamilies.length];
    final cx = (dioramaRand(seed, k * 13 + 1) - 0.5) * 6.0;
    final cy = (dioramaRand(seed, k * 13 + 2) - 0.5) * 4.0;
    final cluster = dioramaBuildParticleField(
      count: perCluster,
      seed: seed + k * 1000,
      family: family,
    );
    for (final p in cluster) {
      particles.add(
        DioramaParticle(
          base: DioramaVec3(
            p.base.x * clusterScale + cx,
            p.base.y * clusterScale + cy,
            p.base.z * clusterScale + clusterZ[k],
          ),
          normal: p.normal,
          phase: p.phase,
          radius: p.radius * clusterScale,
          family: p.family,
        ),
      );
    }
  }
  // 隧道环层：半径 7.4 的圆柱隧道环，沿路径排布，读出走廊体量。
  particles.addAll(
    dioramaBuildTunnelRings(
      count: (n * 0.2).round(),
      seed: seed + 555,
    ),
  );
  particles.addAll(
    dioramaBuildParticleField(
      count: n - particles.length,
      seed: seed + 777,
      family: DioramaFamily.pointCloud,
    ),
  );
  return particles;
}

/// 粒子位移：base + normal*(swell*localRadius)，swell 由音频+涟漪合成。
DioramaVec3 dioramaDisplaceParticle(
  DioramaParticle particle,
  double swell,
  double ripple,
) {
  final amount = swell * particle.radius + ripple;
  return particle.base + particle.normal * amount;
}

// ---------------------------------------------------------------------------
// 逐字时间（folia_syllable_timing.dart）+ 行布局缓存
// ---------------------------------------------------------------------------

@immutable
class DioramaGlyph {
  const DioramaGlyph({
    required this.text,
    required this.startMs,
    required this.endMs,
    required this.column,
  });
  final String text;
  final int startMs;
  final int endMs;
  final int column;

  /// 唱到的混合量 0..1（show/sungMix，dioramaSceneFrame.ts:197-200）。
  double sungMixAt(int nowMs) {
    if (endMs <= startMs) return nowMs >= startMs ? 1 : 0;
    return ((nowMs - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
  }

  /// 行内归一化中心偏移，用于跟字运镜。
  double offsetInLine(int totalColumns) =>
      totalColumns <= 1 ? 0 : (column / (totalColumns - 1)) * 2 - 1;
}

/// 把一行歌词拆成逐字（有逐字时间用音节边界，否则按行时间均分）。
List<DioramaGlyph> dioramaGlyphsForLine(
  KaraokeLyricLine line, {
  int maxGlyphs = 24,
}) {
  final syllables = line.hasWordTiming
      ? syllablesForWords(line.words)
      : syllablesForWord(line.text, line.startMs, line.endMs);
  final limited = syllables.length > maxGlyphs
      ? syllables.sublist(0, maxGlyphs)
      : syllables;
  return <DioramaGlyph>[
    for (var i = 0; i < limited.length; i++)
      DioramaGlyph(
        text: limited[i].text,
        startMs: limited[i].startMs,
        endMs: limited[i].endMs,
        column: i,
      ),
  ];
}

/// 渐变能量 resolveGradientEnergy：smoothstep 起 + HOLD 0.35s + TRAIL 1.8s。
double dioramaGradientEnergy(double sungMix, double sinceSung) {
  if (sungMix <= 0) return 0;
  if (sinceSung <= 0.35) return sungMix;
  final trail = 1.0 - ((sinceSung - 0.35) / 1.8).clamp(0.0, 1.0);
  return sungMix * trail;
}

/// 逐行适配缩放（蓝本 resolveFrameFitScale / MIN_FIT_SCALE=0.28）：
/// 行跨 5.2 世界单位（偏移 ±2.6），相邻字中心距 5.2/(total-1)，
/// 字宽 LINE_FONT_SIZE=0.62；缩放使字宽不超过字距，避免长行重叠。
/// 留 5% 余量，防字体实际 advance 略大于 1em。
double dioramaGlyphFitScale(int total) {
  if (total <= 1) return 1.0;
  final advance = 5.2 / (total - 1);
  return (advance / 0.62 * 0.95).clamp(0.28, 1.0);
}

/// 歌词 canvas 缩放：把字渲染成 LINE_FONT_SIZE（0.62）世界单位高
/// （×逐行适配），即屏幕高度 = 0.62 × projected.scale × fitScale。
double dioramaGlyphScale(double projectedScale, double fontPx, double fitScale) {
  return (0.62 * projectedScale * fitScale / fontPx).clamp(0.2, 4.0);
}

/// smoothstep 0→1（蓝本 stepEnvelope / smoothstep01）。
double dioramaSmoothstep01(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// 邻行透明度（蓝本 resolveNeighborLineOpacity，dioramaSceneUnits.ts）：
/// 唱过行 -1 0.3、-2 0.1；未来行 +1 0.34、+2 0.16、+3 0.06。
/// 本移植相机朝向 +Z，未来行在相机后方不可见，只挂 -1/-2 两行。
double dioramaNeighborLineOpacity(int behind) {
  switch (behind) {
    case 1:
      return 0.3;
    case 2:
      return 0.1;
    default:
      return 0;
  }
}

/// 行摆放（蓝本 frameQuaternion，dioramaSceneUnits.ts：TEXT_OFFSET_R=1.8、
/// TEXT_OFFSET_U=1.2、TEXT_ROLL=0.2、TEXT_YAW=0.16）。
/// 每行一个确定性随机摆放：roll 让字面斜向透视、offset 让行偏离中线。
/// 本移植相机不做 look 补偿（全量 offset 会把字推出框），offset 按 0.35
/// 缩放；yaw 是 3D 偏航，2D 画布上只做 roll。
({double roll, double offsetR, double offsetU}) dioramaTextPlacement(
  int lineIndex,
  int seed,
) {
  final rand = math.Random(seed ^ (lineIndex * 0x9E3779B9));
  return (
    roll: (rand.nextDouble() - 0.5) * 2 * 0.2,
    offsetR: (rand.nextDouble() - 0.5) * 2 * 1.8 * 0.35,
    offsetU: (rand.nextDouble() - 0.5) * 2 * 1.2 * 0.35,
  );
}

/// z 包裹：把 z 包进 [min, max) 区间，供隧道流光循环用。
double dioramaWrapZ(double z, double min, double max) {
  final span = max - min;
  if (span <= 0) return z;
  var v = (z - min) % span;
  if (v < 0) v += span;
  return v + min;
}

/// 灵魂出窍状态（蓝本 dioramaSceneFrame.ts updateDioramaActiveUnits +
/// dioramaSceneConstants.ts SOUL_*）：
/// 唱完后 0.5s 内 flightMix 0→1（SOUL_HANDOFF_SECONDS），随后脱离：
/// 上浮 SOUL_DETACH_LIFT_EM=0.5em、膨胀 SOUL_DETACH_SWELL=0.3、
/// 透明度 ≤SOUL_MAX_OPACITY=0.6，并在约 1.5s 内淡出。
/// soulActiveEnabled 默认 false，唱时不贴字，只做唱后脱离。
({double liftEm, double swell, double alpha}) dioramaSoulState(
  double sinceSungSec,
) {
  final flightMix = dioramaSmoothstep01(sinceSungSec / 0.5);
  final fade = 1.0 -
      dioramaSmoothstep01((sinceSungSec - 0.5) / 1.5);
  return (
    liftEm: 0.5 * flightMix,
    swell: 1.0 + 0.3 * flightMix,
    alpha: 0.6 * flightMix * fade,
  );
}

/// 隧道环层（蓝本 dioramaParticleCorridor.ts：半径 7.4 的固定圆柱隧道，
/// 环沿路径排布）。每环在同一 z 槽上绕轴一圈布点，读出隧道体量。
/// 返回的点 family 均为 corridor，供流光（flow）按环处理。
List<DioramaParticle> dioramaBuildTunnelRings({
  required int count,
  required int seed,
  double radius = 7.4,
  int ringCount = 5,
}) {
  const ringZ = [-4.0, 2.0, 8.0, 14.0, 20.0];
  final n = count.clamp(0, 65536);
  final perRing = n ~/ ringCount;
  final particles = <DioramaParticle>[];
  for (var k = 0; k < ringCount; k++) {
    for (var i = 0; i < perRing; i++) {
      final a = (i / perRing) * math.pi * 2 +
          dioramaRand(seed, k * 17 + i) * 0.1;
      particles.add(
        DioramaParticle(
          base: DioramaVec3(
            radius * math.cos(a),
            radius * math.sin(a),
            ringZ[k % ringZ.length],
          ),
          normal: DioramaVec3(math.cos(a), math.sin(a), 0),
          phase: i / perRing,
          radius: 0.05,
          family: DioramaFamily.corridor,
        ),
      );
    }
  }
  return particles;
}

/// 挂在主行后方的邻行（蓝本 LINES_BEHIND=2）：只存绘制所需数据，
/// 由 widget 每帧按 activeIndex 组装。
class DioramaNeighborLine {
  const DioramaNeighborLine({
    required this.glyphs,
    required this.depthOffset,
    required this.alpha,
    required this.lineIndex,
  });

  final List<DioramaGlyph> glyphs;

  /// 相对主行的深度偏移（世界单位，行距 8）。
  final double depthOffset;

  /// 邻行透明度（蓝本 resolveNeighborLineOpacity）。
  final double alpha;

  final int lineIndex;
}

// ---------------------------------------------------------------------------
// 缓存的字形 painter（TextPainter 代替 CanvasTexture）
// ---------------------------------------------------------------------------

class _DioramaTextCache {
  final Map<String, TextPainter> _painters = <String, TextPainter>{};

  TextPainter painter(String text, TextStyle style) {
    final fallback = style.fontFamilyFallback?.join(',') ?? '';
    final shadows = style.shadows
            ?.map((s) => '${s.color.toARGB32()}:${s.blurRadius}')
            .join(',') ??
        '';
    final key = '$text|${style.fontSize}|${style.fontWeight}|'
        '${style.color?.toARGB32()}|${style.fontFamily}|$fallback|$shadows';
    final cached = _painters[key];
    if (cached != null) return cached;
    final fresher = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    _painters[key] = fresher;
    return fresher;
  }

  void dispose() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}

/// 镜台舞台 widget：只画歌词/点云层，字幕由宿主共享 overlay 负责。
class DioramaStageWidget extends StatefulWidget {
  const DioramaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<DioramaStageWidget> createState() => _DioramaStageWidgetState();
}

class _DioramaStageWidgetState extends State<DioramaStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestAnalysis;

  // 缓存：粒子场（seed + count + family）、逐行 glyph、TextPainter。
  final Map<String, List<DioramaParticle>> _particleCache =
      <String, List<DioramaParticle>>{};
  final Map<int, List<DioramaGlyph>> _glyphCache =
      <int, List<DioramaGlyph>>{};
  final _DioramaTextCache _textCache = _DioramaTextCache();

  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;

  // 音频状态机（bass/mid/treble 三个 tracker + 涟漪 age）。
  DioramaBandState _bassBand = DioramaBandState.zero;
  DioramaBandState _midBand = DioramaBandState.zero;
  DioramaBandState _trebleBand = DioramaBandState.zero;
  double _rippleAge = 0;
  int _lastOnsetMs = -1;
  double _lastFrameWallMs = 0;

  // 隧道流光累积（世界单位）：隧道环与环境尘沿 -Z 流向相机，
  // 速度取蓝本 flowSpeed = 0.3 + sustained*1.25；32 单位一循环。
  double _flowAccum = 0;

  @override
  void initState() {
    super.initState();
    _anchorWallMs = DateTime.now().millisecondsSinceEpoch;
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestAnalysis = frame;
    });
  }

  @override
  void didUpdateWidget(covariant DioramaStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.analysis != widget.stage.analysis) {
      _analysisSub?.cancel();
      _latestAnalysis = null;
      _analysisSub = widget.stage.analysis.listen((frame) {
        _latestAnalysis = frame;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    _textCache.dispose();
    super.dispose();
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
      _anchorWallMs = DateTime.now().millisecondsSinceEpoch;
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs +
        (DateTime.now().millisecondsSinceEpoch - _anchorWallMs);
  }

  List<DioramaGlyph> _glyphsFor(int index) {
    final cached = _glyphCache[index];
    if (cached != null) return cached;
    final lines = widget.stage.lyrics.lines;
    if (index < 0 || index >= lines.length) return const <DioramaGlyph>[];
    final glyphs = dioramaGlyphsForLine(lines[index]);
    _glyphCache[index] = glyphs;
    return glyphs;
  }

  List<DioramaParticle> _particles(DioramaTuning tuning) {
    final key = '${tuning.safeDensity}|${widget.stage.songId}|corridor';
    final cached = _particleCache[key];
    if (cached != null) return cached;
    final seed = widget.stage.songId.hashCode & 0x7fffffff;
    final particles = dioramaBuildCorridorField(
      count: tuning.safeDensity,
      seed: seed,
    );
    _particleCache[key] = particles;
    return particles;
  }

  void _stepAudio(int nowMs) {
    final wall = DateTime.now().millisecondsSinceEpoch.toDouble();
    final delta = _lastFrameWallMs <= 0
        ? 1.0 / 60.0
        : ((wall - _lastFrameWallMs) / 1000.0).clamp(0.0, 0.25);
    _lastFrameWallMs = wall;

    final bands = _latestAnalysis?.bands ?? const AudioBands.zero();
    final env = widget.stage.envelopeSource?.sampleAt(
          Duration(milliseconds: nowMs),
        ) ??
        FoliaEnvelopeSnapshot.zero;
    final mapped = dioramaMapEnvelope(env, bands);

    _bassBand = dioramaBandTrackerStep(_bassBand, mapped.bass, delta);
    _midBand = dioramaBandTrackerStep(_midBand, mapped.mid, delta);
    _trebleBand = dioramaBandTrackerStep(_trebleBand, mapped.treble, delta);
    if (nowMs != _lastOnsetMs &&
        (_bassBand.onset || _midBand.onset || _trebleBand.onset)) {
      _rippleAge = 0;
      _lastOnsetMs = nowMs;
    } else {
      _rippleAge += delta;
    }
    // 隧道流光：蓝本 dioramaParticleModel.ts flowSpeed = 0.3 + sustained*1.25。
    final flowSpeed = 0.3 + _bassBand.sustained * 1.25;
    _flowAccum = (_flowAccum + flowSpeed * delta) % 32.0;
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    _stepAudio(nowMs);

    final lines = widget.stage.lyrics.lines;
    final activeIndex = widget.stage.lyrics.activeIndex(
      Duration(milliseconds: nowMs),
    );
    final t = widget.stage.bGroupTunings;
    final tuning = DioramaTuning(
      cameraSpeed: t.d('diorama', 'cameraSpeed', 1.0),
      motionAmount: t.d('diorama', 'motionAmount', 1.0),
      audioReactivity: t.d('diorama', 'audioReactivity', 0.8),
      particleDensity: t.get<int>('diorama', 'particleDensity', 900),
      particleScale: t.d('diorama', 'particleScale', 1.0),
      fogNear: t.d('diorama', 'fogNear', 12.0),
      fogFar: t.d('diorama', 'fogFar', 30.0),
      fontPx: t.d('diorama', 'fontPx', 0.62),
      glowEnabled: t.b('diorama', 'glowEnabled', true),
      soulEnabled: t.b('diorama', 'soulEnabled', true),
      soulIntensity: t.d('diorama', 'soulIntensity', 1.0),
      keywordColoringEnabled: t.b('diorama', 'keywordColoringEnabled', true),
    );
    final glyphs = _glyphsFor(activeIndex);
    // 邻行挂载（蓝本 LINES_BEHIND=2）：唱过行 -1/-2 挂在主行后方，
    // 透明度按 resolveNeighborLineOpacity（0.3 / 0.1），深度各退 8 单位。
    // 未来行 +1/+2/+3 在相机后方（本移植相机朝向 +Z），不可见，不挂。
    final neighborLines = <DioramaNeighborLine>[];
    for (var j = activeIndex - 1; j >= activeIndex - 2 && j >= 0; j--) {
      final behind = activeIndex - j;
      neighborLines.add(
        DioramaNeighborLine(
          glyphs: _glyphsFor(j),
          depthOffset: behind * 8.0,
          alpha: dioramaNeighborLineOpacity(behind),
          lineIndex: j,
        ),
      );
    }
    final line = activeIndex >= 0 && activeIndex < lines.length
        ? lines[activeIndex]
        : null;

    final nowActive = line == null
        ? <DioramaGlyph>[]
        : glyphs.where((g) => nowMs >= g.startMs).toList(growable: false);
    final currentGlyph = nowActive.isEmpty ? null : nowActive.last;
    final wordOffset = currentGlyph == null
        ? 0.0
        : currentGlyph.offsetInLine(glyphs.isEmpty ? 1 : glyphs.length);
    final progress = line == null
        ? 0.0
        : ((nowMs - line.startMs) /
                math.max(1, line.endMs - line.startMs))
            .clamp(0.0, 1.0);

    final shot = dioramaShotForLine(activeIndex < 0 ? 0 : activeIndex);
    final camera = dioramaCameraPose(
      lineIndex: activeIndex < 0 ? 0 : activeIndex,
      progress: progress,
      wordOffset: wordOffset,
      seed: widget.stage.songId.hashCode & 0x7fffffff,
      shot: shot,
      motionAmount: tuning.motionAmount,
      cameraSpeed: tuning.cameraSpeed,
    );

    final theme = widget.stage.theme;
    final font = widget.stage.lyricsFont;
    // 蓝本字号 0.62（相对单位）：以短边为基准映射到屏幕像素。
    final fontPx = font.fontScale * 30.0 * tuning.fontPx * 1.6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 800,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 400,
        );
        return CustomPaint(
          size: size,
          painter: _DioramaPainter(
            nowMs: nowMs,
            camera: camera,
            particles: _particles(tuning),
            glyphs: glyphs,
            activeLineIndex: activeIndex,
            neighborLines: neighborLines,
            songSeed: widget.stage.songId.hashCode & 0x7fffffff,
            flowOffset: _flowAccum,
            tuning: tuning,
            theme: theme,
            fontPx: fontPx,
            fontWeight: font.fontWeight,
            customFontFamily: font.customFontFamily,
            fallbackFamilies: font.fallbackFamilies,
            lyricsOpacity: font.lyricsOpacity,
            bass: _bassBand,
            mid: _midBand,
            treble: _trebleBand,
            rippleAge: _rippleAge,
            audioReactivity: tuning.audioReactivity,
            textCache: _textCache,
          ),
        );
      },
    );
  }
}

class _DioramaPainter extends CustomPainter {
  _DioramaPainter({
    required this.nowMs,
    required this.camera,
    required this.particles,
    required this.glyphs,
    required this.activeLineIndex,
    required this.neighborLines,
    required this.songSeed,
    required this.flowOffset,
    required this.tuning,
    required this.theme,
    required this.fontPx,
    required this.fontWeight,
    required this.customFontFamily,
    required this.fallbackFamilies,
    required this.lyricsOpacity,
    required this.bass,
    required this.mid,
    required this.treble,
    required this.rippleAge,
    required this.audioReactivity,
    required this.textCache,
  });

  final int nowMs;
  final DioramaCameraPose camera;
  final List<DioramaParticle> particles;
  final List<DioramaGlyph> glyphs;
  final int activeLineIndex;
  final List<DioramaNeighborLine> neighborLines;
  final int songSeed;
  final double flowOffset;
  final DioramaTuning tuning;
  final FoliaTheme theme;
  final double fontPx;
  final int? fontWeight;
  final String? customFontFamily;
  final List<String> fallbackFamilies;
  final double lyricsOpacity;
  final DioramaBandState bass;
  final DioramaBandState mid;
  final DioramaBandState treble;
  final double rippleAge;
  final double audioReactivity;
  final _DioramaTextCache textCache;

  // 性能：blur 半径固定，绝不随 energy 每帧变化（A 组卡顿教训）。
  static const double glyphGlowBlur = 10.0;
  static const double particleHaloFactor = 2.4;

  /// Diorama 是暗色 3D 场景（蓝本：雾化向暗色背景色，默认 latent 暗色，
  /// 歌词白色）。强制暗色内容配色，让场景在日光模式下也读作暗空间
  /// （日光下全局 common 背景是浅色，会把场景洗白）；保留歌曲 accent
  /// 做唱到高亮。已是暗色主题时原样返回。
  /// 雾色 = 主题背景色（蓝本 DioramaScene.tsx:404，Fog(bg, 12, 30)）：
  /// 日光模式的浅底不再强制中性黑，保留色相压暗到 lightness 0.06，
  /// 封面暖调留下来做暖雾底。
  static FoliaTheme _darkSceneTheme(FoliaTheme theme) {
    if (theme.background.computeLuminance() < 0.5) return theme;
    final hsl = HSLColor.fromColor(theme.background);
    return theme.copyWith(
      background: hsl.withLightness(0.06).toColor(),
      primary: Colors.white,
      secondaryColor: const Color(0xFF71717a),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final darkTheme = _darkSceneTheme(theme);
    // 不透明暗底：蓝本的镜台是暗 3D 空间，不透出浅色全局背景。
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = darkTheme.background,
    );
    _paintParticles(canvas, size, darkTheme);
    _paintGlyphs(canvas, size, darkTheme, glyphs, lineIndex: activeLineIndex);
    for (final neighbor in neighborLines) {
      _paintGlyphs(
        canvas,
        size,
        darkTheme,
        neighbor.glyphs,
        depthOffset: neighbor.depthOffset,
        lineAlpha: neighbor.alpha,
        lineIndex: neighbor.lineIndex,
        isActiveLine: false,
      );
    }
  }

  void _paintParticles(Canvas canvas, Size size, FoliaTheme theme) {
    // 音频响应：bass 慢宽长波、treble 快窄紧波（报告 §2）。
    final swell = (bass.sustained * 1.6 + treble.transient * 0.8)
        .clamp(-1.6, 1.6) *
        audioReactivity;
    // 粒子场中心固定在相机前方，形成穿行感。
    final center = DioramaVec3(
      camera.position.x,
      camera.position.y,
      camera.position.z + 8.0,
    );
    final timePhase = nowMs / 1000.0 * 0.08;

    for (final particle in particles) {
      final ripple = dioramaRipple(
            particle.base.z.abs(),
            rippleAge,
            speed: 6.0,
            width: bass.transient > 0 ? 2.4 : 1.2,
            amplitude: audioReactivity,
          ) *
          audioReactivity;
      final displaced = dioramaDisplaceParticle(particle, swell, ripple);
      // 隧道流光：隧道环与环境尘沿 -Z 流向相机、到近端后包回远端，
      // 形成连续飞掠感（蓝本 dioramaParticleModel.ts flowTime）。
      // 形状簇是固定造型，不参与流动。
      final flowedZ =
          particle.family == DioramaFamily.corridor ||
              particle.family == DioramaFamily.pointCloud
          ? dioramaWrapZ(displaced.z - flowOffset, -8.0, 24.0)
          : displaced.z;
      final world = DioramaVec3(
        center.x + displaced.x,
        center.y + displaced.y,
        center.z + flowedZ,
      );
      final projected = dioramaProject(world, camera, viewport: size);
      if (!projected.visible) continue;
      final fog = dioramaFogAlpha(
        projected.depth,
        tuning.fogNear,
        tuning.fogFar,
      );
      if (fog <= 0.01) continue;

      final hot = (mid.transient * 0.6 + treble.transient * 0.4)
          .clamp(0.0, 1.0);
      final color = dioramaThreeColorMix(
        theme.primary,
        theme.accent,
        theme.secondaryColor,
        particle.phase + timePhase,
        hot,
      );
      final radius = (particle.radius * projected.scale * tuning.particleScale)
          .clamp(1.4, 26.0);
      final alpha = fog * (0.45 + hot * 0.45);
      canvas.drawCircle(
        Offset(projected.x, projected.y),
        radius,
        Paint()..color = color.withValues(alpha: alpha),
      );
      // 辉光层（蓝本 dioramaParticleMaterials.ts 的独立加性层）：
      // 只在音频能量到时才亮（alpha ∝ hot），平时只有实心对比盘；
      // 旧版每点都画固定 halo，整场读成一片大 bokeh。
      if (hot > 0.12) {
        canvas.drawCircle(
          Offset(projected.x, projected.y),
          (radius * particleHaloFactor).clamp(0.0, 40.0),
          Paint()
            ..color = color.withValues(
              alpha: alpha * 0.2 * ((hot - 0.12) / 0.5).clamp(0.0, 1.0),
            ),
        );
      }
    }
  }

  void _paintGlyphs(
    Canvas canvas,
    Size size,
    FoliaTheme theme,
    List<DioramaGlyph> lineGlyphs, {
    double depthOffset = 0.0,
    double lineAlpha = 1.0,
    required int lineIndex,
    bool isActiveLine = true,
  }) {
    if (lineGlyphs.isEmpty) return;
    final family = <String>[
      if (customFontFamily != null && customFontFamily!.isNotEmpty)
        customFontFamily!,
      ...fallbackFamilies,
    ];
    final baseStyle = TextStyle(
      fontSize: fontPx,
      fontWeight: fontWeight == null ? FontWeight.w700 : FontWeight(fontWeight!),
      fontFamily: family.isEmpty ? null : family.first,
      fontFamilyFallback: family.length > 1 ? family.sublist(1) : null,
      color: theme.primary,
    );

    final total = lineGlyphs.length;
    // 蓝本 DIORAMA_HERO_DISTANCE=5.2：相机跟在读头后 5.2 单位。
    // 旧值 18 太远，投影后字只有 ~17px；5.2 处字约 0.62 世界单位高，
    // 在 592px 短边上约 70px。
    const glyphZ = 5.2;
    final fitScale = dioramaGlyphFitScale(total);
    // 行摆放（蓝本 frameQuaternion）：每行 roll + 偏离中线，
    // 整行绕行中心旋转（2D 近似 3D roll）。
    final placement = dioramaTextPlacement(lineIndex, songSeed);
    final meanOffset =
        lineGlyphs.fold<double>(0, (sum, g) => sum + g.offsetInLine(total)) /
        total;
    final centerWorld = DioramaVec3(
      camera.position.x + meanOffset * 2.6 + placement.offsetR,
      camera.position.y + placement.offsetU,
      camera.position.z + glyphZ + depthOffset,
    );
    final centerProjected =
        dioramaProject(centerWorld, camera, viewport: size);
    canvas.save();
    if (centerProjected.visible) {
      canvas.translate(centerProjected.x, centerProjected.y);
      canvas.rotate(placement.roll);
      canvas.translate(-centerProjected.x, -centerProjected.y);
    }
    for (final glyph in lineGlyphs) {
      final sungMix = glyph.sungMixAt(nowMs);
      final offset = glyph.offsetInLine(total);
      final world = DioramaVec3(
        camera.position.x + offset * 2.6 + placement.offsetR,
        camera.position.y + placement.offsetU,
        camera.position.z + glyphZ + depthOffset,
      );
      final projected = dioramaProject(world, camera, viewport: size);
      if (!projected.visible) continue;
      final fog = dioramaFogAlpha(
        projected.depth,
        tuning.fogNear,
        tuning.fogFar,
      );
      if (fog <= 0.01) continue;

      final wordColor = dioramaColorForWord(
        glyph.text,
        theme,
        keywordColoring: tuning.keywordColoringEnabled,
      );
      // 唱后多久（秒）：渐变尾迹与灵魂脱离都按它算（旧版写死 0.35，
      // 渐变永不衰减、唱完的字一直停在 accent 色）。
      final sinceSungSec =
          glyph.endMs <= nowMs ? (nowMs - glyph.endMs) / 1000.0 : 0.0;
      final gradient = dioramaGradientEnergy(sungMix, sinceSungSec);
      final lit = Color.lerp(wordColor, theme.accent, gradient * 0.7) ??
          wordColor;
      // 辉光改 TextStyle.shadows：旧实现用 drawPaint + maskFilter，
      // Paint 默认黑色，先画了一个带模糊的不透明黑矩形（黑条根因）。
      // 辉光只在主行上（邻行是素面，蓝本 DioramaActiveUnitPlanes 只画主行）。
      final style = baseStyle.copyWith(
        color: lit.withValues(
          // 蓝本 UNSUNG_UNIT_OPACITY=0.5、ACTIVE_LINE_OPACITY=0.92
          // （旧版未唱 0.2，黑底上几乎看不见）。
          alpha: (0.5 + 0.42 * sungMix) * lyricsOpacity * fog * lineAlpha,
        ),
        shadows: isActiveLine && tuning.glowEnabled && sungMix > 0.01
            ? <Shadow>[
                Shadow(
                  color: theme.accent.withValues(
                    alpha: 0.45 * sungMix * lyricsOpacity,
                  ),
                  blurRadius: glyphGlowBlur,
                ),
              ]
            : null,
      );
      final painter = textCache.painter(glyph.text, style);
      final dx = projected.x - painter.width / 2.0;
      final dy = projected.y - painter.height / 2.0;
      final scale = dioramaGlyphScale(projected.scale, fontPx, fitScale);

      // 灵魂出窍（蓝本 dioramaSceneFrame.ts）：唱完后脱离上浮 + 膨胀 +
      // 淡出，画在主字之下（renderOrder soul 18 < base 19）。
      // 邻行不画灵魂（蓝本灵魂只挂在主行单元上）。
      if (isActiveLine && tuning.soulEnabled && sungMix > 0.01) {
        final soul = dioramaSoulState(sinceSungSec);
        if (soul.alpha > 0.01) {
          final soulStyle = baseStyle.copyWith(
            color: wordColor.withValues(
              alpha: soul.alpha *
                  lyricsOpacity *
                  fog *
                  lineAlpha *
                  tuning.soulIntensity,
            ),
          );
          final soulPainter = textCache.painter(glyph.text, soulStyle);
          final liftPx = soul.liftEm * fontPx * scale;
          canvas.save();
          canvas.translate(projected.x, projected.y - liftPx);
          canvas.scale(scale * soul.swell);
          canvas.translate(
            -soulPainter.width / 2.0,
            -soulPainter.height / 2.0,
          );
          soulPainter.paint(canvas, Offset.zero);
          canvas.restore();
        }
      }

      canvas.save();
      canvas.translate(projected.x, projected.y);
      canvas.scale(scale);
      canvas.translate(-painter.width / 2.0, -painter.height / 2.0);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
      // dx/dy 仅用于调试投影中心，实际以 translate 为准。
      assert(dx.isFinite && dy.isFinite);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DioramaPainter oldDelegate) => true;
}

FoliaStageStyle dioramaStageStyle() => FoliaStageStyle(
      id: 'diorama',
      label: '镜台',
      builder: (context, stage) => DioramaStageWidget(stage: stage),
    );

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import 'audio_analysis.dart';
import 'folia_b_group_params.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'hanabi_ambient_overlay.dart' as ambient_overlay;
import 'hanabi_bloom.dart' as bloom;
import 'hanabi_catalog.dart';
import 'hanabi_collage.dart' as collage;
import 'hanabi_composition.dart' as composition;
import 'hanabi_effects.dart' as effects;
import 'hanabi_ornaments.dart' as ornaments;
import 'hanabi_particles.dart' as particles;
import 'hanabi_program.dart' as program;
import 'hanabi_shot_line.dart' as shot_line;
import 'hanabi_text_layout.dart' as text_layout;

// 花火 (hanabi) —ported from the read-only Folia blueprint
//   src/components/visualizer/hanabi/entry.tsx            (order 26, label 花火)
//   src/components/visualizer/hanabi/timeline.ts          (rise/spin/camera f(t))
//   src/components/visualizer/hanabi/mg/burstPlan.ts      (closed-form particles)
//   src/components/visualizer/hanabi/hanabiBeatFx.ts      (beat pulse scale/rotation)
//   src/components/visualizer/hanabi/hanabiSky.ts         (4-stop night sky)
//   src/i18n/locales/zh-CN.ts:2450                        (花火)
// Report: _analysis/probe_b_hanabi.md (95 lines, file:line evidence).
// Pure Dart + CustomPainter this round; no shader assets, no shared files,
// no audio-energy-driven blur radius (A-group re-raster lesson).

// ---------------------------------------------------------------------------
// Blueprint timeline.ts constants (:61-83) — pure f(t)
// ---------------------------------------------------------------------------

const double hanabiRiseBefore = 0.6;
const double hanabiRiseAfter = 0.6;
const double hanabiLaunchDuration = 0.45;
const double hanabiEnterLead = 0.4;
const double hanabiDriftPerSecond = 0.03;
const double hanabiDriftMax = 0.15;
const int hanabiSwingSharpness = 4;
const double hanabiSpinCruise = 0.2;
const double hanabiSpinCruiseTotal = 0.85;
const double hanabiSpinSwingMin = 0.6;
const double hanabiSpinSwingRange = 0.8;
const double hanabiSpinFlip = 0.2;

// ---------------------------------------------------------------------------
// Blueprint mg/burstPlan.ts constants (:80-81)
// ---------------------------------------------------------------------------

const double hanabiGolden = 0.6180339887498949;
const double hanabiGoldenAngle = 2.399963229728653;
const int hanabiMaxParticlesPerShot = 750;

/// Exit-tail window for the 退场 state (report §2 animations: 7 exit poses).
const double hanabiExitTailMs = 350;

double _hanabiClamp(double value, double min, double max) =>
    value < min ? min : value > max ? max : value;

// ---------------------------------------------------------------------------
// Pure timeline math (blueprint timeline.ts:95-124)
// ---------------------------------------------------------------------------

/// Blueprint `easeSeptic(t) = t⁴(35 + t(−84 + t(70 − 20t)))` (timeline.ts:95-98).
/// The degree-7 smootherstep: easeSeptic(0)=0, easeSeptic(1)=1, symmetric.
double hanabiEaseSeptic(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final t2 = v * v;
  final t4 = t2 * t2;
  return t4 * (35 + v * (-84 + v * (70 - 20 * v)));
}

/// Antiderivative of easeSeptic = 7t⁵ − 14t⁶ + 10t⁷ − (5/2)t⁸; normalized
/// by ×2 so it maps 0→1 (blueprint `easeSepticIntegral`, timeline.ts:107-124).
double hanabiEaseSepticIntegral(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final t2 = v * v;
  final t3 = t2 * v;
  final t5 = t3 * t2;
  final t6 = t5 * v;
  final t7 = t6 * v;
  final t8 = t7 * v;
  return 2 * (7 * t5 - 14 * t6 + 10 * t7 - 2.5 * t8);
}

/// Blueprint `easeSwing` (timeline.ts:107-124): normalized antiderivative of
/// the rounded dome (1−u²)⁴ over u∈[−1,1]; an S-curve used to fling angles at
/// shot boundaries. F(1) = 128/315.
double hanabiEaseSwing(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final u = 2 * v - 1;
  final u2 = u * u;
  final u3 = u2 * u;
  final u5 = u3 * u2;
  final u7 = u5 * u2;
  final u9 = u7 * u2;
  const f1 = 128 / 315; // F(1) = 1 − 4/3 + 6/5 − 4/7 + 1/9
  final f = u - (4 / 3) * u3 + (6 / 5) * u5 - (4 / 7) * u7 + (1 / 9) * u9;
  return _hanabiClamp((f + f1) / (2 * f1), 0, 1);
}

/// Camera rise (report §3 `rise(t)`, timeline.ts:252-274): smootherstep over
/// the rise-in window; continuous at both ends.
double hanabiRise(double t) =>
    hanabiEaseSeptic(_hanabiClamp(t / hanabiRiseBefore, 0, 1));

/// Horizontal drift (timeline.ts:61-83): DRIFT_PER_SECOND capped at MAX.
double hanabiDrift(double t) =>
    math.min(hanabiDriftMax, math.max(0, t) * hanabiDriftPerSecond);

/// Camera push-in f(t) (report §3 `camera(t)`): gentle zoom over the launch.
double hanabiCameraScale(double t) =>
    1 + 0.06 * hanabiEaseSeptic(_hanabiClamp(t / hanabiLaunchDuration, 0, 1));

// ---------------------------------------------------------------------------
// Spin plan (blueprint timeline.ts:132-153,252-274)
// ---------------------------------------------------------------------------

@immutable
class HanabiSpinPlan {
  const HanabiSpinPlan({
    required this.baseAngle,
    required this.swingAngle,
    required this.cruiseRate,
    required this.flip,
    required this.duration,
  });

  final double baseAngle;
  final double swingAngle;
  final double cruiseRate;
  final double flip;
  final double duration;
}

/// `planSpin` (timeline.ts:132-153): deterministic per-shot angle编排.
HanabiSpinPlan hanabiPlanSpin({
  required double duration,
  required int seed,
  double spin = 1.0,
}) {
  final d = duration > 0 ? duration : 0.001;
  final r0 = hanabiSeededUnit(seed, 11);
  final r1 = hanabiSeededUnit(seed, 12);
  final r2 = hanabiSeededUnit(seed, 13);
  return HanabiSpinPlan(
    baseAngle: r0 * 360,
    swingAngle: (hanabiSpinSwingMin + r1 * hanabiSpinSwingRange) * 20 * spin,
    cruiseRate: hanabiSpinCruise * spin * 30,
    flip: r2 < hanabiSpinFlip ? -1.0 : 1.0,
    duration: d,
  );
}

/// World angle at time t (report §3 `spin(t)`, timeline.ts:252-274): slow
/// secular turn via easeSepticIntegral, boundary flings via easeSwing.
double hanabiSpinAt(HanabiSpinPlan plan, double t) {
  final d = plan.duration;
  final tt = _hanabiClamp(t, 0, d);
  final cruiseWindow = d * hanabiSpinCruiseTotal;
  final cruiseP = cruiseWindow > 0 ? _hanabiClamp(tt / cruiseWindow, 0, 1) : 1.0;
  final cruise = plan.cruiseRate * hanabiEaseSepticIntegral(cruiseP) * cruiseWindow.toDouble();
  final inSwing = hanabiEaseSwing(_hanabiClamp(tt / hanabiRiseBefore, 0, 1));
  final outStart = d - hanabiRiseAfter;
  final outSwing = 1 -
      hanabiEaseSwing(
        hanabiRiseAfter > 0
            ? _hanabiClamp((tt - outStart) / hanabiRiseAfter, 0, 1)
            : 1,
      );
  final swing = plan.swingAngle * inSwing * outSwing;
  return plan.baseAngle + plan.flip * (cruise + swing);
}

// ---------------------------------------------------------------------------
// Deterministic seeding (report §3: 用 FNV-1a，不用 Random())
// ---------------------------------------------------------------------------

/// FNV-1a 32-bit hash — stable across runs/platforms (no `Random()`).
int hanabiFnv1a(String text, [int seed = 0x811c9dc5]) {
  var h = seed & 0xFFFFFFFF;
  for (final unit in text.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h & 0xFFFFFFFF;
}

/// Deterministic hash → [0,1), used in place of the blueprint's seeded PRNG.
double hanabiSeededUnit(int seed, int index) {
  var h = (seed ^ (index * 0x9E3779B1)) & 0xFFFFFFFF;
  h ^= h >> 16;
  h = (h * 0x7feb352d) & 0xFFFFFFFF;
  h ^= h >> 15;
  h = (h * 0x846ca68b) & 0xFFFFFFFF;
  h ^= h >> 16;
  return (h & 0xFFFFFFFF) / 4294967296.0;
}

// ---------------------------------------------------------------------------
// Closed-form particles (blueprint mg/burstPlan.ts:8,49-50,80-81,92)
// p(τ) = p0 + v0(1−e^{−kτ})/k + vt(τ − (1−e^{−kτ})/k)
// ---------------------------------------------------------------------------

Offset hanabiParticlePosition(
  double tau,
  Offset p0,
  Offset v0,
  Offset vt,
  double k,
) {
  if (tau <= 0) return p0;
  if (k <= 1e-6) {
    // No drag: ballistic limit p0 + v0·τ + vt·τ²/2.
    return Offset(
      p0.dx + v0.dx * tau + 0.5 * vt.dx * tau * tau,
      p0.dy + v0.dy * tau + 0.5 * vt.dy * tau * tau,
    );
  }
  final decay = (1 - math.exp(-k * tau)) / k;
  final tail = tau - decay;
  return Offset(
    p0.dx + v0.dx * decay + vt.dx * tail,
    p0.dy + v0.dy * decay + vt.dy * tail,
  );
}

@immutable
class HanabiParticle {
  const HanabiParticle({
    required this.seed,
    required this.rank,
    required this.birth,
    required this.life,
    required this.origin,
    required this.velocity,
    required this.drift,
    required this.color,
    required this.radius,
    required this.asStar,
  });

  final int seed;
  final int rank;
  final double birth;
  final double life;
  final Offset origin;
  final Offset velocity;
  final Offset drift;
  final Color color;
  final double radius;
  final bool asStar;

  Offset positionAt(double tau, double drag) => hanabiParticlePosition(
        tau,
        origin,
        velocity,
        drift,
        drag,
      );
}

/// `planBurst` (burstPlan.ts:92): low-discrepancy radial/directional sampling
/// with GOLDEN / GOLDEN_ANGLE; `rank` thins by sprite-pool cap (≤750).
List<HanabiParticle> hanabiBuildBurst({
  required int seed,
  required int count,
  required Offset center,
  required Color color,
  double birth = 0,
  double life = 1.8,
  double speed = 140,
  double drag = 1.6,
}) {
  final n = count.clamp(0, hanabiMaxParticlesPerShot);
  final phase = hanabiSeededUnit(seed, 0) * math.pi * 2;
  final particles = <HanabiParticle>[];
  for (var i = 0; i < n; i++) {
    // rank-thinning is implicit: a shot never exceeds the 750 cap.
    final u = ((i + 1) * hanabiGolden) % 1.0;
    final angle = i * hanabiGoldenAngle + phase;
    final spd = speed * (0.35 + 0.65 * math.sqrt(u));
    final drift = Offset(
      (hanabiSeededUnit(seed, i + 2000) - 0.5) * 18,
      18 + hanabiSeededUnit(seed, i + 3000) * 22,
    );
    particles.add(
      HanabiParticle(
        seed: seed,
        rank: i,
        birth: birth,
        life: life,
        origin: center,
        velocity: Offset(math.cos(angle) * spd, math.sin(angle) * spd),
        drift: drift,
        color: color,
        radius: 1.6 + 2.4 * hanabiSeededUnit(seed, i + 4000),
        asStar: i % 5 == 0,
      ),
    );
  }
  return particles;
}

// ---------------------------------------------------------------------------
// Word three-state poses (report §2 catalog.ts / animations.ts:66-71)
// ---------------------------------------------------------------------------

enum HanabiWordPhase { waiting, enter, sing, exit }

HanabiWordPhase hanabiWordPhase(
  double nowMs,
  double startMs,
  double endMs,
) {
  final enterStart = startMs - hanabiEnterLead * 1000;
  if (nowMs < enterStart) return HanabiWordPhase.waiting;
  if (nowMs < startMs) return HanabiWordPhase.enter;
  if (nowMs <= endMs) return HanabiWordPhase.sing;
  return HanabiWordPhase.exit;
}

double hanabiWordPhaseProgress(
  HanabiWordPhase phase,
  double nowMs,
  double startMs,
  double endMs,
) {
  switch (phase) {
    case HanabiWordPhase.waiting:
      return 0;
    case HanabiWordPhase.enter:
      final span = hanabiEnterLead * 1000;
      return _hanabiClamp((nowMs - (startMs - span)) / span, 0, 1);
    case HanabiWordPhase.sing:
      return _hanabiClamp((nowMs - startMs) / math.max(1, endMs - startMs), 0, 1);
    case HanabiWordPhase.exit:
      return _hanabiClamp((nowMs - endMs) / hanabiExitTailMs, 0, 1);
  }
}

// ---------------------------------------------------------------------------
// Beat pulse (blueprint hanabiBeatFx.ts:95-98)
// ---------------------------------------------------------------------------

@immutable
class HanabiBeatPulse {
  const HanabiBeatPulse({required this.scale, required this.rotation});

  final double scale;
  final double rotation;
}

HanabiBeatPulse hanabiBeatPulse(
  double beatImpact,
  double downbeatImpact, {
  double kickDeg = 6,
  double sign = 1,
}) {
  final k = _hanabiClamp(beatImpact, 0, 1);
  final d = _hanabiClamp(downbeatImpact, 0, 1);
  // scale = 1 + 0.035k + 0.045d; rotation = kickDeg·π/180·k·sign
  return HanabiBeatPulse(
    scale: 1 + 0.035 * k + 0.045 * d,
    rotation: kickDeg * math.pi / 180 * k * sign,
  );
}

// ---------------------------------------------------------------------------
// 12 word color blocks (report §2 catalog.ts:844-854)
// ---------------------------------------------------------------------------

enum HanabiBlockStyle {
  none,
  tile,
  band,
  slant,
  doubleBlock,
  pill,
  split,
  ticket,
  marker,
  outline,
  glow,
  blossom,
}

HanabiBlockStyle hanabiBlockStyleFor(int index) =>
    HanabiBlockStyle.values[index % HanabiBlockStyle.values.length];

// ---------------------------------------------------------------------------
// Night sky + chorus weight (report §2 hanabiSky.ts:38-60, §3 bloom:44-65)
// ---------------------------------------------------------------------------

/// 4-stop vertical gradient: deep indigo → violet → peach-purple festival
/// glow; hue pulled 30% toward the theme accent (hanabiSky.ts:38-48,50-60).
List<Color> hanabiSkyColors(Color accent) {
  const base = <Color>[
    Color(0xFF0B0A2A), // upper deep indigo
    Color(0xFF2A1B5E), // indigo-violet
    Color(0xFF6B3A8C), // violet
    Color(0xFFE39BA8), // peach-purple festival light
  ];
  return base.map((c) => Color.lerp(c, accent, 0.30)!).toList(growable: false);
}

/// Chorus weight approximated from the shared envelope tracks (report §7).
double hanabiChorusWeight(FoliaEnvelopeSnapshot snapshot) =>
    _hanabiClamp(snapshot.energy * 0.6 + snapshot.vocals * 0.4, 0, 1);

// ---------------------------------------------------------------------------
// Style entry (API contract for the host registration)
// ---------------------------------------------------------------------------

FoliaStageStyle hanabiStageStyle() => FoliaStageStyle(
      id: 'hanabi',
      label: '花火',
      builder: (context, stage) => HanabiStageWidget(stage: stage),
    );

// ---------------------------------------------------------------------------
// Runtime tuning / cached enhanced scene model (internal only)
// ---------------------------------------------------------------------------

@immutable
class _HanabiRuntime {
  const _HanabiRuntime({
    required this.colorMode,
    required this.sparkAmount,
    required this.textMotion,
    required this.blockOpacity,
    required this.glow,
    required this.bloom,
    required this.chorusBloom,
    required this.textOnly,
    required this.sky,
    required this.ornamentAmount,
    required this.riseSpeed,
    required this.spin,
    required this.ambient,
    required this.launches,
    required this.overlayFrame,
    required this.collage,
    required this.renderQuality,
  });

  factory _HanabiRuntime.from(FoliaBGroupTunings t) => _HanabiRuntime(
        colorMode: t.s('hanabi', 'colorMode', 'mixed'),
        sparkAmount: t.d('hanabi', 'sparkAmount', 1),
        textMotion: t.d('hanabi', 'textMotion', 1),
        blockOpacity: t.d('hanabi', 'blockOpacity', 1),
        glow: t.d('hanabi', 'glow', 1),
        bloom: t.d('hanabi', 'bloom', 0.8),
        chorusBloom: t.d('hanabi', 'chorusBloom', 1.3),
        textOnly: t.b('hanabi', 'textOnly', false),
        sky: t.d('hanabi', 'sky', 0.85),
        ornamentAmount: t.d('hanabi', 'ornamentAmount', 1),
        riseSpeed: t.d('hanabi', 'riseSpeed', 1),
        spin: t.d('hanabi', 'spin', 1),
        ambient: t.d('hanabi', 'ambient', 1),
        launches: t.b('hanabi', 'launches', true),
        overlayFrame: t.b('hanabi', 'overlayFrame', true),
        collage: t.d('hanabi', 'collage', 1),
        renderQuality: t.s('hanabi', 'renderQuality', 'full'),
      );

  final String colorMode;
  final double sparkAmount;
  final double textMotion;
  final double blockOpacity;
  final double glow;
  final double bloom;
  final double chorusBloom;
  final bool textOnly;
  final double sky;
  final double ornamentAmount;
  final double riseSpeed;
  final double spin;
  final double ambient;
  final bool launches;
  final bool overlayFrame;
  final double collage;
  final String renderQuality;

  @override
  bool operator ==(Object other) =>
      other is _HanabiRuntime &&
      other.colorMode == colorMode &&
      other.sparkAmount == sparkAmount &&
      other.textMotion == textMotion &&
      other.blockOpacity == blockOpacity &&
      other.glow == glow &&
      other.bloom == bloom &&
      other.chorusBloom == chorusBloom &&
      other.textOnly == textOnly &&
      other.sky == sky &&
      other.ornamentAmount == ornamentAmount &&
      other.riseSpeed == riseSpeed &&
      other.spin == spin &&
      other.ambient == ambient &&
      other.launches == launches &&
      other.overlayFrame == overlayFrame &&
      other.collage == collage &&
      other.renderQuality == renderQuality;

  @override
  int get hashCode => Object.hash(
        colorMode,
        sparkAmount,
        textMotion,
        blockOpacity,
        glow,
        bloom,
        chorusBloom,
        textOnly,
        sky,
        ornamentAmount,
        riseSpeed,
        spin,
        ambient,
        launches,
        overlayFrame,
        collage,
        renderQuality,
      );
}

@immutable
class _HanabiShotScene {
  const _HanabiShotScene({
    required this.shotIndex,
    required this.weight,
    required this.bursts,
    required this.words,
    required this.layout,
    required this.enter,
    required this.sing,
    required this.exit,
    required this.blockStyle,
    required this.decorRecipe,
    required this.decorSeed,
    required this.profile,
    required this.palette,
  });

  final int shotIndex;
  final double weight;
  final List<particles.HanabiBurstPlan> bursts;
  final List<KaraokeWordTiming> words;
  final text_layout.HanabiLayout layout;
  final text_layout.HanabiEnterFx enter;
  final text_layout.HanabiSingFx sing;
  final text_layout.HanabiExitFx exit;
  final String blockStyle;
  final collage.HanabiCollageRecipe decorRecipe;
  final int decorSeed;

  /// 这一镜的成套预设（字号/调色板角色/烟花/装饰件都从这里取）。
  final HanabiProfileData profile;

  /// 按 profile.palette 解出的本镜调色板（role 固定，见 color.ts）。
  final text_layout.HanabiPalette palette;
}

@immutable
class _HanabiSceneCache {
  const _HanabiSceneCache({
    required this.key,
    required this.compiledProgram,
    required this.timings,
    required this.quality,
    required this.palette,
    required this.shots,
    required this.decor,
    required this.credits,
  });

  final Object key;
  final program.HanabiProgram compiledProgram;
  final List<program.HanabiShotTiming> timings;
  final ({double glowScale, double ambientScale, int levelDrop, int maxParticles}) quality;
  final text_layout.HanabiPalette palette;
  final List<_HanabiShotScene> shots;
  final List<collage.HanabiDecorItem> decor;
  final List<collage.HanabiDecorItem> credits;
}

/// 主烟花开花位置（蓝本 burstAt）：behind → 字组中心；above → 字组上方；
/// sides → 左右两侧（3 发按左/右/中排）；sky → 高空。3 发之间保留旧的
/// (k-1)×0.18 unit 横向散开。region 是预设的文字区。
Offset _hanabiBurstCenter({
  required String burstAt,
  required double regionCx,
  required double regionCy,
  required Size size,
  required double unit,
  required int seed,
  required int k,
}) {
  final cx = size.width * regionCx;
  final cy = size.height * regionCy;
  final jx = (hanabiSeededUnit(seed, 5) - 0.5) * unit * 0.12;
  final jy = (hanabiSeededUnit(seed, 6) - 0.5) * unit * 0.08;
  final spread = Offset((k - 1) * unit * 0.18, k * unit * 0.04);
  switch (burstAt) {
    case 'above':
      return Offset(cx + jx, cy - unit * 0.25 + jy) + spread;
    case 'sides':
      final side = k == 0 ? -1.0 : k == 1 ? 1.0 : 0.0;
      return Offset(cx + side * size.width * 0.3 + jx, cy + jy) + spread;
    case 'sky':
      return Offset(cx + jx, size.height * 0.18 + jy) + spread;
    case 'behind':
    default:
      return Offset(cx + jx, cy + jy) + spread;
  }
}

particles.HanabiBurstPreset _particlePreset(String id) =>
    particles.HanabiBurstPreset.values.firstWhere(
      // 蓝本 kind 名是 kebab-case（如 'willow-ring'）；枚举名是 camelCase
      // （willowRing），去掉 '-' 后再忽略大小写比较，否则 willow-ring
      // 会误退回 kiku。
      (v) => v.name.toLowerCase() == id.replaceAll('-', '').toLowerCase(),
      orElse: () => particles.HanabiBurstPreset.kiku,
    );

text_layout.HanabiLayout _textLayout(String id) => switch (id) {
      'left' => text_layout.HanabiLayout.left,
      'right' => text_layout.HanabiLayout.right,
      'stagger' => text_layout.HanabiLayout.stagger,
      'diagonal' => text_layout.HanabiLayout.diagonal,
      'arc' => text_layout.HanabiLayout.arc,
      'vertical' => text_layout.HanabiLayout.vertical,
      'vertical-split' => text_layout.HanabiLayout.verticalSplit,
      'scatter' => text_layout.HanabiLayout.scatter,
      _ => text_layout.HanabiLayout.center,
    };

text_layout.HanabiEnterFx _enterFx(String id) => switch (id) {
      'drop' => text_layout.HanabiEnterFx.drop,
      'rise' => text_layout.HanabiEnterFx.rise,
      'spin' => text_layout.HanabiEnterFx.spin,
      'wipe' => text_layout.HanabiEnterFx.wipe,
      'type' => text_layout.HanabiEnterFx.type,
      'scramble' => text_layout.HanabiEnterFx.scramble,
      'stretch' => text_layout.HanabiEnterFx.stretch,
      'elastic' => text_layout.HanabiEnterFx.elastic,
      'split' => text_layout.HanabiEnterFx.split,
      'spiral' => text_layout.HanabiEnterFx.spiral,
      'flip' => text_layout.HanabiEnterFx.flip,
      'glitch' => text_layout.HanabiEnterFx.glitch,
      'stamp' => text_layout.HanabiEnterFx.stamp,
      'wave' => text_layout.HanabiEnterFx.wave,
      'zoom' => text_layout.HanabiEnterFx.zoom,
      'burst' => text_layout.HanabiEnterFx.burst,
      _ => text_layout.HanabiEnterFx.pop,
    };

text_layout.HanabiSingFx _singFx(String id) => switch (id) {
      'flash' => text_layout.HanabiSingFx.flash,
      'swell' => text_layout.HanabiSingFx.swell,
      'shake' => text_layout.HanabiSingFx.shake,
      'jump' => text_layout.HanabiSingFx.jump,
      'glow' => text_layout.HanabiSingFx.glow,
      'underline' => text_layout.HanabiSingFx.underline,
      'color' => text_layout.HanabiSingFx.color,
      'none' => text_layout.HanabiSingFx.none,
      _ => text_layout.HanabiSingFx.bounce,
    };

text_layout.HanabiExitFx _exitFx(String id) => switch (id) {
      'ascend' => text_layout.HanabiExitFx.ascend,
      'shrink' => text_layout.HanabiExitFx.shrink,
      'slide' => text_layout.HanabiExitFx.slide,
      'scatter' => text_layout.HanabiExitFx.scatter,
      'dissolve' => text_layout.HanabiExitFx.dissolve,
      'blink' => text_layout.HanabiExitFx.blink,
      'fall' => text_layout.HanabiExitFx.fall,
      // 旧名兼容：'rise' 即 ascend，'burst' 即 scatter。
      'rise' => text_layout.HanabiExitFx.ascend,
      'burst' => text_layout.HanabiExitFx.scatter,
      _ => text_layout.HanabiExitFx.fall,
    };

collage.HanabiCollageRecipe _decorRecipe(program.HanabiShot shot) {
  if (shot.isBridge) return collage.HanabiCollageRecipe.bridge;
  return switch (shot.typography) {
    'center' => collage.HanabiCollageRecipe.scrapbook,
    'left' => collage.HanabiCollageRecipe.strips,
    'right' => collage.HanabiCollageRecipe.echo,
    'stagger' => collage.HanabiCollageRecipe.window,
    'diagonal' => collage.HanabiCollageRecipe.stickerbomb,
    'vertical' || 'vertical-split' => collage.HanabiCollageRecipe.quiet,
    _ => collage.HanabiCollageRecipe.scrapbook,
  };
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class HanabiStageWidget extends StatefulWidget {
  const HanabiStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<HanabiStageWidget> createState() => _HanabiStageWidgetState();
}

class _HanabiStageWidgetState extends State<HanabiStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestFrame;
  int _anchorMs = 0;
  int _lastRawMs = -1;
  _HanabiSceneCache? _sceneCache;
  List<ui.Image>? _atlas;
  double? _atlasScale;

  /// Legacy sprite-pool cache retained for the public burst planner API;
  /// the enhanced scene caches its own plans in [_HanabiSceneCache].
  final Map<int, List<HanabiParticle>> _burstCache = {};

  /// Keeps the legacy burst template cache warm without using it in the
  /// enhanced painter path, so the old API stays behaviourally intact.
  void _primeBurstCache(int seed, Color color, {int count = 96}) {
    _burstFor(seed, Offset.zero, color, count: count);
  }

  /// Legacy sky painter retained so callers referencing the old class keep
  /// compiling; the enhanced build uses [_HanabiSkyGradientPainter].
  CustomPainter? _legacySkyPainter(List<Color> colors, double opacity) =>
      _HanabiSkyPainter(colors, opacity);

  /// Legacy particle painter retained for the old closed-form burst path.
  CustomPainter? _legacyParticlePainter(
    List<_LiveParticle> particles, {
    required double blurSigma,
    required double glow,
  }) =>
      _HanabiParticlePainter(particles, blurSigma: blurSigma, glow: glow);

  /// Legacy block painter retained for the old _BlockSpec path.
  CustomPainter? _legacyBlockPainter(List<_BlockSpec> specs) =>
      _HanabiBlockPainter(specs);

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
  void didUpdateWidget(covariant HanabiStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.songId != widget.stage.songId ||
        oldWidget.stage.bGroupTunings != widget.stage.bGroupTunings) {
      _burstCache.clear();
      _sceneCache = null;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    for (final image in _atlas ?? const <ui.Image>[]) {
      image.dispose();
    }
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

  List<HanabiParticle> _burstFor(
    int seed,
    Offset center,
    Color color, {
    int count = 96,
  }) {
    final cached = _burstCache[seed];
    if (cached != null) return cached;
    final built = hanabiBuildBurst(
      seed: seed,
      count: count,
      center: center,
      color: color,
      birth: 0,
    );
    _burstCache[seed] = built;
    return built;
  }

  List<ui.Image> _ensureAtlas(double scale) {
    final current = _atlas;
    if (current != null && _atlasScale == scale) return current;
    for (final image in current ?? const <ui.Image>[]) {
      image.dispose();
    }
    final atlas = <ui.Image>[
      for (final kind in particles.HanabiTexture.values)
        particles.buildHanabiTexture(kind, scale),
    ];
    _atlas = atlas;
    _atlasScale = scale;
    return atlas;
  }

  _HanabiSceneCache _scene(
    BuildContext context,
    Size size,
    double dpr,
    int seed,
    _HanabiRuntime rt,
  ) {
    final cacheKey = Object.hash(
      widget.stage.lyrics,
      seed,
      size,
      dpr,
      rt,
      widget.stage.theme.primary,
      widget.stage.theme.accent,
      widget.stage.theme.secondaryColor,
      Theme.of(context).brightness,
    );
    final cached = _sceneCache;
    if (cached != null && cached.key == cacheKey) return cached;

    final lines = widget.stage.lyrics.lines;
    final theme = widget.stage.theme;
    final compiled = program.compileHanabiProgram(lines, seed: seed);
    final timings = program.buildHanabiTimings(
      compiled.shots,
      height: math.max(size.height, 1),
      riseSpeed: rt.riseSpeed,
      spinAmount: rt.spin,
    );
    final quality = effects.resolveHanabiQuality(rt.renderQuality, dpr);
    final palette = text_layout.resolveHanabiPalette(
      colorMode: rt.colorMode,
      primary: theme.primary,
      accent: theme.accent,
      secondary: theme.secondaryColor,
      // The sky is always the dark night gradient (hanabiSky.ts:40-48 ignores
      // brightness), so the palette must be resolved against that backdrop —
      // not the app UI brightness, which would hand back dark ink on a dark sky.
      background: collage.hanabiSkyBackdrop,
    );
    final unit = math.max(1.0, math.min(size.width, size.height));

    final scenes = <_HanabiShotScene>[];
    for (var i = 0; i < compiled.shots.length; i++) {
      final shot = compiled.shots[i];
      final profile = hanabiProfileOf(shot.preset);
      // 本镜调色板：role 取自预设（蓝本 color.ts: resolveHanabiPalette），
      // 其余与整首歌的解析一致（theme 颜色 + 夜空背景）。
      final shotPalette = text_layout.resolveHanabiPalette(
        colorMode: rt.colorMode,
        primary: theme.primary,
        accent: theme.accent,
        secondary: theme.secondaryColor,
        background: collage.hanabiSkyBackdrop,
        roleName: profile.palette,
      );
      final bursts = <particles.HanabiBurstPlan>[];
      final burstSpec = profile.burst;
      if (rt.launches && profile.launch && burstSpec != null) {
        final preset = _particlePreset(burstSpec.kind);
        for (var k = 0; k < 3; k++) {
          final colorIndex = burstSpec.colors.isEmpty
              ? 0
              : burstSpec.colors[k % burstSpec.colors.length];
          bursts.add(particles.planHanabiBurst(
            preset: preset,
            seed: seed + shot.id * 7919 + k * 131,
            center: _hanabiBurstCenter(
              burstAt: profile.burstAt,
              regionCx: profile.region.cx,
              regionCy: profile.region.cy,
              size: size,
              unit: unit,
              seed: seed + shot.id * 7919 + k * 131,
              k: k,
            ),
            color: shotPalette.sparks[
                colorIndex % shotPalette.sparks.length],
            unit: unit,
            scale: quality.glowScale,
            amount: rt.sparkAmount,
            birth: shot.startTime + k * 0.35,
            count: burstSpec.count,
            radius: burstSpec.radius,
            duration: burstSpec.duration,
            trail: burstSpec.trail,
            spread: burstSpec.twinkle,
          ));
        }
      }

      // 字符偏移不是毫秒：按 lineIndex 分组，逐组走逐词比例映射。
      final words = <KaraokeWordTiming>[];
      final slicesByLine = <int, List<program.HanabiSlice>>{};
      for (final slice in shot.slices) {
        if (slice.lineIndex < 0 || slice.lineIndex >= lines.length) continue;
        slicesByLine.putIfAbsent(slice.lineIndex, () => <program.HanabiSlice>[]).add(
          program.HanabiSlice(
            lineIndex: 0,
            startOffset: slice.startOffset,
            endOffset: slice.endOffset,
          ),
        );
      }
      for (final entry in slicesByLine.entries) {
        final line = lines[entry.key];
        words.addAll(shot_line.hanabiShotLineWords(
          line: line,
          slices: entry.value,
          lineText: line.text,
        ));
      }
      if (words.isEmpty) {
        for (final slice in shot.slices) {
          if (slice.lineIndex < 0 || slice.lineIndex >= lines.length) continue;
          final line = lines[slice.lineIndex];
          words.add(KaraokeWordTiming(
            text: line.text,
            startMs: line.startMs,
            endMs: line.endMs,
          ));
        }
      }
      scenes.add(_HanabiShotScene(
        shotIndex: i,
        weight: 1,
        bursts: List.unmodifiable(bursts),
        words: List.unmodifiable(words),
        layout: _textLayout(shot.typography),
        enter: _enterFx(shot.enter),
        sing: _singFx(shot.sing),
        exit: _exitFx(shot.exit),
        blockStyle: shot.block,
        decorRecipe: _decorRecipe(shot),
        decorSeed: seed + shot.id * 104729,
        profile: profile,
        palette: shotPalette,
      ));
    }

    final decor = <collage.HanabiDecorItem>[];
    if (rt.collage > 0) {
      final shotScenes = scenes.isEmpty ? <_HanabiShotScene>[] : scenes;
      for (final entry in shotScenes) {
        decor.addAll(collage.planHanabiCollage(
          recipe: entry.decorRecipe,
          seed: entry.decorSeed,
          size: size,
          amount: rt.collage * (0.6 + 0.4 * rt.ornamentAmount),
          resolution: quality.glowScale,
          primary: theme.primary,
          accent: theme.accent,
          ink: palette.ink,
          paper: palette.paper,
        ));
      }
    }

    final credits = <collage.HanabiDecorItem>[];
    if (lines.isNotEmpty) {
      final last = lines.last;
      credits.addAll(collage.buildHanabiCredits(collage.HanabiCreditsSpec(
        title: widget.stage.songTitle.isNotEmpty
            ? widget.stage.songTitle
            : widget.stage.songId,
        artist: widget.stage.songArtist,
        album: widget.stage.songAlbum,
        elapsedSec: last.endMs / 1000.0,
        seed: seed,
        size: size,
        primary: theme.primary,
        accent: theme.accent,
        ink: palette.ink,
        paper: palette.paper,
      )));
    }

    final result = _HanabiSceneCache(
      key: cacheKey,
      compiledProgram: compiled,
      timings: timings,
      quality: quality,
      palette: palette,
      shots: List.unmodifiable(scenes),
      decor: List.unmodifiable(decor),
      credits: List.unmodifiable(credits),
    );
    _sceneCache = result;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final nowMs = _effectiveNowMs().toDouble();
    final tSec = nowMs / 1000.0;
    final size = mq.size;
    final w = math.max(size.width, 1).toDouble();
    final h = math.max(size.height, 1).toDouble();
    final unit = math.max(1.0, math.min(w, h));
    final lyrics = widget.stage.lyrics;
    final theme = widget.stage.theme;
    final rt = _HanabiRuntime.from(widget.stage.bGroupTunings);
    final seed = hanabiFnv1a(widget.stage.songId);
    final cache = _scene(context, size, mq.devicePixelRatio, seed, rt);
    _primeBurstCache(seed, theme.accent);
    _legacySkyPainter(hanabiSkyColors(theme.accent), rt.sky);
    _legacyParticlePainter(const <_LiveParticle>[],
        blurSigma: 4, glow: rt.glow);
    _legacyBlockPainter(const <_BlockSpec>[]);
    final palette = cache.palette;
    final quality = cache.quality;

    final skyGradient = collage.hanabiSkyGradient(theme.accent);
    final sky = CustomPaint(
      painter: _HanabiSkyGradientPainter(
        gradient: skyGradient,
        opacity: rt.sky,
        legacyColors: hanabiSkyColors(theme.accent),
      ),
      size: Size.infinite,
      isComplex: true,
    );
    Widget withFrame(Widget child) {
      if (!rt.overlayFrame || rt.textOnly) return child;
      return Stack(
        children: <Widget>[
          child,
          CustomPaint(
            painter: _HanabiOverlayPainter(
              accent: palette.accent,
              ink: palette.ink,
              paper: palette.paper,
              unit: unit,
            ),
            size: Size.infinite,
          ),
        ],
      );
    }

    if (lyrics.isEmpty || cache.compiledProgram.shots.isEmpty) {
      return SizedBox.expand(
        child: withFrame(rt.textOnly ? const SizedBox.expand() : sky),
      );
    }

    final frame = _latestFrame;
    final chorusSpans = effects.resolveHanabiChorusSpans(lyrics.lines);
    final chorusWeight = effects.hanabiChorusWeightAt(tSec, chorusSpans);
    // beatStrength 是效果强度系数（非 beatImpact 包络），composition 自己取包络并门控。
    final comp = composition.resolveHanabiComposition(
      audio: frame,
      textOnly: rt.textOnly,
      staticMode: false,
      beatStrength: 1.0,
      baseGlow: rt.glow,
      chorusBloom: rt.chorusBloom,
      chorusWeight: chorusWeight,
    );
    final beatImpact01 =
        frame == null ? 0.0 : _hanabiClamp(frame.beatImpact, 0, 1);
    // V2 与 composition.scene.bloomStrength 使用同一公式（.45 base + .9 chorus*weight）。
    final bloomStrength = bloom.hanabiBloomStrengthV2(
      baseGlow: rt.glow,
      chorusBloom: rt.chorusBloom,
      chorusWeight: chorusWeight,
    );
    final bloomSigmas = effects.hanabiBloomBlurSigmas(
      effects.HanabiBloomLayer.firework,
      glowScale: quality.glowScale * math.max(0.35, rt.glow),
      levelDrop: quality.levelDrop,
    );

    // 段落生命窗重叠：前句退场 + 当前 + 后句入场同时可见。
    final activeShots =
        shot_line.hanabiActiveShots(program: cache.compiledProgram, tSec: tSec);
    final activeIndices = <int, double>{};
    for (final active in activeShots) {
      final index = cache.compiledProgram.shots.indexOf(active.shot);
      if (index >= 0) activeIndices[index] = active.weight;
    }
    final shots = <_HanabiShotScene>[];
    for (final entry in activeIndices.entries) {
      if (entry.key < 0 || entry.key >= cache.shots.length) continue;
      final scene = cache.shots[entry.key];
      shots.add(_HanabiShotScene(
        shotIndex: scene.shotIndex,
        weight: entry.value,
        bursts: scene.bursts,
        words: scene.words,
        layout: scene.layout,
        enter: scene.enter,
        sing: scene.sing,
        exit: scene.exit,
        blockStyle: scene.blockStyle,
        decorRecipe: scene.decorRecipe,
        decorSeed: scene.decorSeed,
        profile: scene.profile,
        palette: scene.palette,
      ));
    }

    final activeIndex = lyrics.activeIndex(Duration(milliseconds: nowMs.toInt()));
    if (shots.isEmpty && (activeIndex < 0 || activeIndex >= lyrics.lines.length)) {
      return SizedBox.expand(
        child: withFrame(rt.textOnly ? const SizedBox.expand() : sky),
      );
    }

    final plans = <particles.HanabiBurstPlan>[];
    for (final scene in shots) {
      for (final burst in scene.bursts) {
        plans.add(burst);
      }
    }
    final beatShell = rt.launches
        ? effects.resolveHanabiBeatShell(
            tSec: tSec,
            downbeat: frame != null && frame.downbeatImpact > 0,
            gain: rt.sparkAmount,
            strength: math.max(beatImpact01, chorusWeight),
            seed: seed,
          )
        : null;
    if (beatShell != null) {
      plans.add(particles.planHanabiBurst(
        preset: _particlePreset(beatShell.spec.blueprintId),
        seed: beatShell.seed,
        center: Offset(w * beatShell.sx, h * beatShell.sy),
        color: palette.sparks[beatShell.colorIndices.first % palette.sparks.length],
        unit: math.min(w, h),
        scale: quality.glowScale,
        amount: rt.sparkAmount,
        birth: beatShell.t,
      ));
    }
    final ops = particles.drawHanabiBursts(
      plans,
      tSec: tSec,
      budget: quality.maxParticles,
      resolution: quality.glowScale,
      detail: rt.renderQuality.toLowerCase().trim() != 'low',
    );
    if (!rt.textOnly && rt.ambient > 0) {
      ops.addAll(particles.hanabiAmbientOps(
        tSec: tSec,
        size: size,
        seed: seed,
        density: rt.ambient * quality.ambientScale,
        energy: math.max(beatImpact01, chorusWeight),
        palette: palette.sparks,
      ));
    }
    final atlas = _ensureAtlas(quality.glowScale);

    final glyphs = <text_layout.HanabiGlyphPlacement>[];
    final blocks = <text_layout.HanabiBlockPainterSpec>[];
    // 每镜的装饰件（按 profile.ornaments 规划，back 在字形前、front 在字形后）。
    final ornamentBack = <ornaments.HanabiOrnament>[];
    final ornamentFront = <ornaments.HanabiOrnament>[];
    for (final scene in shots) {
      if (scene.words.isEmpty) continue;
      final shotIndex = scene.shotIndex;
      if (shotIndex >= 0 && shotIndex < cache.timings.length) {
        final timing = cache.timings[shotIndex];
        final transition = cache.compiledProgram.shots[shotIndex].transitionIn;
        if (transition != null) {
          final p = _hanabiClamp((tSec - timing.riseInFrom) /
              math.max(0.01, timing.riseInTo - timing.riseInFrom), 0, 1);
          final frameTransition = program.hanabiTransitionFrame(
            kind: transition,
            p: p,
            isEnter: true,
          );
          if (frameTransition.alpha <= 0.01) continue;
        }
      }
      final profile = scene.profile;
      final placed = text_layout.layoutHanabiText(
        words: scene.words,
        layout: scene.layout,
        nowMs: nowMs,
        size: size,
        seed: seed + shotIndex * 7919,
        palette: scene.palette,
        enter: scene.enter,
        sing: scene.sing,
        exit: scene.exit,
        textMotion: rt.textMotion,
        blockOpacity: rt.blockOpacity,
        emphasis: profile.emphasis,
        heroSize: profile.heroSize,
        stagger: profile.stagger,
        tilt: profile.tilt,
        hardShadow: profile.hardShadow,
        outline: profile.outline,
        region: (
          cx: profile.region.cx,
          cy: profile.region.cy,
          w: profile.region.w,
          h: profile.region.h,
        ),
      );
      for (final glyph in placed) {
        glyphs.add(glyph);
      }
      if (rt.blockOpacity > 0) {
        blocks.addAll(text_layout.hanabiBlockSpecs(
          placed,
          blockStyle: scene.blockStyle,
          palette: scene.palette,
          opacity: rt.blockOpacity * scene.weight,
          nowSec: tSec,
        ));
      }
      // 本镜装饰件：落点取本镜字组包围盒与字位（unit 空间，原点屏中心）；
      // 无字时退回预设文字区。生命周期取本镜 timing。
      if (!rt.textOnly && rt.ornamentAmount > 0 && profile.ornaments.isNotEmpty) {
        var minX = double.infinity;
        var maxX = -double.infinity;
        var minY = double.infinity;
        var maxY = -double.infinity;
        final glyphSites = <ornaments.HanabiGlyphSite>[];
        for (final g in placed) {
          if (g.blank) continue;
          final gx = (g.position.dx - size.width / 2) / unit;
          final gy = (g.position.dy - size.height / 2) / unit;
          final hw = g.boxW / 2 / unit;
          final hh = g.boxH / 2 / unit;
          minX = math.min(minX, gx - hw);
          maxX = math.max(maxX, gx + hw);
          minY = math.min(minY, gy - hh);
          maxY = math.max(maxY, gy + hh);
          glyphSites.add((x: gx, y: gy, size: g.size / unit, sungAt: g.startMs / 1000));
        }
        final bounds = minX.isFinite
            ? (
                cx: (minX + maxX) / 2,
                cy: (minY + maxY) / 2,
                hw: (maxX - minX) / 2,
                hh: (maxY - minY) / 2,
              )
            : (
                cx: (profile.region.cx - 0.5) * size.width / unit,
                cy: (profile.region.cy - 0.5) * size.height / unit,
                hw: profile.region.w * size.width / 2 / unit,
                hh: profile.region.h * size.height / 2 / unit,
              );
        final timing = shotIndex >= 0 && shotIndex < cache.timings.length
            ? cache.timings[shotIndex]
            : null;
        final items = ornaments.planHanabiOrnaments(
          seed: seed + shotIndex * 7919,
          tSec: tSec,
          size: size,
          amount: rt.ornamentAmount,
          palette: scene.palette,
          specs: profile.ornaments,
          enterAt: timing?.enterAt ?? 0,
          exitAt: timing?.exitAt ?? double.infinity,
          exitDuration: timing?.exitDuration ?? 0.5,
          bounds: bounds,
          glyphs: glyphSites,
          vertical: scene.layout == text_layout.HanabiLayout.vertical ||
              scene.layout == text_layout.HanabiLayout.verticalSplit,
        );
        for (final item in items) {
          if (item.layer == 'front') {
            ornamentFront.add(item);
          } else {
            ornamentBack.add(item);
          }
        }
      }
    }

    final decorBack = <collage.HanabiDecorItem>[];
    final decorFront = <collage.HanabiDecorItem>[];
    // credits 改为独立层，不进 sceneLayer 的 decorBack/decorFront。
    final allDecor = <collage.HanabiDecorItem>[...cache.decor];
    for (final item in allDecor) {
      if (item.layer == collage.HanabiDecorLayer.back) {
        decorBack.add(item);
      } else {
        decorFront.add(item);
      }
    }

    // 逐字姿态 painter：蓝本每个字形是独立 Text + 13 通道连续姿态
    // （scaleX/scaleY 挤压、skew、scramble、rgbSplit、split、backside、
    // reveal、滞后阴影、halo）——旧 Transform.rotate+Opacity+Text 把这些
    // 全丢了，正是「歌词出现方式不对」的根因。走 paintHanabiGlyphs。
    final glyphPainter = _HanabiGlyphPainter(
      glyphs: glyphs,
      shadowColor: palette.ink,
      outlineColor: palette.ink,
      glowColor: palette.glow,
    );

    final ambientSpecs = (!rt.textOnly && rt.ambient > 0)
        ? ambient_overlay.planHanabiAmbient(
            tSec: tSec,
            size: size,
            seed: seed,
            density: rt.ambient * quality.ambientScale,
            energy: math.max(beatImpact01, chorusWeight),
            palette: palette.sparks,
          )
        : <ambient_overlay.HanabiAmbientSpec>[];

    Widget sceneLayer({required bool textOnly}) {
      final children = <Widget>[];
      if (!textOnly) {
        // 背景环境（星/烟/远景烟花）——只进 sceneLayer，sky 不跳。
        if (ambientSpecs.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiAmbientPainter(ambientSpecs, front: false),
            size: Size.infinite,
            isComplex: true,
          ));
        }
        // 单元级满屏网点 + 左缘竖排胶片：上升不跟随 beat。
        if (rt.collage > 0.01) {
          children.add(CustomPaint(
            painter: _HanabiUnitCollagePainter(
              tSec: tSec,
              amount: rt.collage,
              seed: seed,
              paper: palette.paper,
              rise: 0,
            ),
            size: Size.infinite,
            isComplex: true,
          ));
        }
        children.add(CustomPaint(
          painter: _HanabiOpsPainter(
            ops: ops,
            atlas: atlas,
            sigmas: bloomSigmas,
            bloomStrength: bloomStrength,
            glow: rt.glow,
          ),
          size: Size.infinite,
          isComplex: true,
        ));
        if (blocks.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiBlocksPainter(blocks),
            size: Size.infinite,
          ));
        }
        if (decorBack.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiDecorPainter(decorBack, tSec),
            size: Size.infinite,
          ));
        }
        // 每镜装饰 back 层：unit 空间（中心 + 短边缩放），字形之前。
        if (ornamentBack.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiOrnamentsPainter(ornamentBack, size, unit),
            size: Size.infinite,
            isComplex: true,
          ));
        }
      }
      // 逐字全 13 通道姿态（阴影/描边/main/reveal/halo/rgbSplit/split）。
      children.add(CustomPaint(
        painter: glyphPainter,
        size: Size.infinite,
        isComplex: true,
      ));
      if (!textOnly) {
        // 每镜装饰 front 层：glyph 之后、前景 decor 之前。
        if (ornamentFront.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiOrnamentsPainter(ornamentFront, size, unit),
            size: Size.infinite,
            isComplex: true,
          ));
        }
        if (decorFront.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiDecorPainter(decorFront, tSec),
            size: Size.infinite,
          ));
        }
        // 前景环境（余烬/bokeh）。
        if (ambientSpecs.isNotEmpty) {
          children.add(CustomPaint(
            painter: _HanabiAmbientPainter(ambientSpecs, front: true),
            size: Size.infinite,
            isComplex: true,
          ));
        }
      }
      return Stack(children: children);
    }

    // 四层兄弟栈：sky / (beat 只包 sceneLayer) / credits / overlay。
    final lyricEndTime = lyrics.lines.isEmpty ? 0.0 : lyrics.lines.last.endMs / 1000.0;
    final creditsFrame = collage.resolveHanabiCreditsFrame(
      tSec - lyricEndTime,
      lyricEndTime: lyricEndTime,
      timeSec: tSec,
    );
    Widget content = Stack(
      children: <Widget>[
        if (!rt.textOnly) sky,
        Positioned.fill(
          child: Transform.rotate(
            angle: comp.scene.rotation,
            alignment: Alignment.center,
            child: Transform.scale(
              scale: comp.scene.scale,
              alignment: Alignment.center,
              child: sceneLayer(textOnly: rt.textOnly),
            ),
          ),
        ),
        if (creditsFrame.active)
          Positioned.fill(
            child: Opacity(
              opacity: creditsFrame.posterAlpha,
              child: CustomPaint(
                painter: _HanabiDecorPainter(cache.credits, tSec),
                size: Size.infinite,
              ),
            ),
          ),
      ],
    );
    // withFrame 已统一为新 overlay painter（textOnly 时不画），不再重复画框。
    return SizedBox.expand(child: withFrame(content));
  }
}

@immutable
class _LiveParticle {
  const _LiveParticle(this.template, this.tau);

  final HanabiParticle template;
  final double tau;
}

@immutable
class _BlockSpec {
  const _BlockSpec({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.color,
    required this.style,
    required this.alpha,
    required this.opacity,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final Color color;
  final HanabiBlockStyle style;
  final double alpha;
  final double opacity;
}

class _HanabiSkyPainter extends CustomPainter {
  const _HanabiSkyPainter(this.colors, this.opacity);

  final List<Color> colors;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors.map((c) => c.withValues(alpha: opacity)).toList(),
      stops: const <double>[0, 0.36, 0.68, 1],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = gradient.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_HanabiSkyPainter old) =>
      old.colors != colors || old.opacity != opacity;
}

class _HanabiSkyGradientPainter extends CustomPainter {
  const _HanabiSkyGradientPainter({
    required this.gradient,
    required this.opacity,
    required this.legacyColors,
  });

  final LinearGradient gradient;
  final double opacity;
  final List<Color> legacyColors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (opacity <= 0.001) {
      canvas.drawPaint(Paint()..color = legacyColors.first.withValues(alpha: 1));
      return;
    }
    final shaderGradient = opacity >= 0.999
        ? gradient
        : LinearGradient(
            begin: gradient.begin,
            end: gradient.end,
            colors: gradient.colors
                .map((c) => c.withValues(alpha: c.a * opacity))
                .toList(growable: false),
            stops: gradient.stops,
            transform: gradient.transform,
          );
    canvas.drawRect(rect, Paint()..shader = shaderGradient.createShader(rect));
  }

  @override
  bool shouldRepaint(_HanabiSkyGradientPainter old) =>
      old.gradient != gradient ||
      old.opacity != opacity ||
      old.legacyColors != legacyColors;
}

/// 逐字全姿态绘制：走 text_layout.paintHanabiGlyphs 的 6 槽合成，
/// 替代旧 Transform.rotate + Text（丢了 scaleX/Y、skew、scramble、
/// rgbSplit、split、backside、reveal、滞后阴影）。
class _HanabiGlyphPainter extends CustomPainter {
  const _HanabiGlyphPainter({
    required this.glyphs,
    this.shadowColor,
    this.outlineColor,
    this.glowColor,
  });

  final List<text_layout.HanabiGlyphPlacement> glyphs;
  final Color? shadowColor;
  final Color? outlineColor;
  final Color? glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    text_layout.paintHanabiGlyphs(
      canvas,
      glyphs: glyphs,
      shadowColor: shadowColor,
      outlineColor: outlineColor,
      glowColor: glowColor,
    );
  }

  @override
  bool shouldRepaint(_HanabiGlyphPainter old) =>
      old.glyphs != glyphs ||
      old.shadowColor != shadowColor ||
      old.outlineColor != outlineColor ||
      old.glowColor != glowColor;
}

/// 单元级满屏网点 + 左缘竖排胶片（蓝本 compose：画面空着也一直上升）。
class _HanabiUnitCollagePainter extends CustomPainter {
  const _HanabiUnitCollagePainter({
    required this.tSec,
    required this.amount,
    required this.seed,
    required this.paper,
    required this.rise,
  });

  final double tSec;
  final double amount;
  final int seed;
  final Color paper;
  final double rise;

  @override
  void paint(Canvas canvas, Size size) {
    collage.paintHanabiUnitCollage(
      canvas,
      size,
      tSec: tSec,
      amount: amount,
      seed: seed,
      paper: paper,
      rise: rise,
    );
  }

  @override
  bool shouldRepaint(_HanabiUnitCollagePainter old) =>
      old.tSec != tSec ||
      old.amount != amount ||
      old.seed != seed ||
      old.paper != paper ||
      old.rise != rise;
}

class _HanabiOpsPainter extends CustomPainter {
  const _HanabiOpsPainter({
    required this.ops,
    required this.atlas,
    required this.sigmas,
    required this.bloomStrength,
    required this.glow,
  });

  final List<particles.HanabiDrawOp> ops;
  final List<ui.Image> atlas;
  final List<double> sigmas;
  final double bloomStrength;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    particles.paintHanabiOps(canvas, ops, atlas);
    if (bloomStrength <= 0.01 || sigmas.isEmpty || glow <= 0) return;
    final rect = Offset.zero & size;
    for (var i = 0; i < sigmas.length; i++) {
      final sigma = sigmas[i];
      if (sigma <= 0) continue;
      final layerStrength = bloomStrength / (i + 1);
      canvas.saveLayer(
        rect,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma)
          ..colorFilter = ColorFilter.mode(
            Color(0xFFFFF5E6).withValues(
              alpha: _hanabiClamp(layerStrength * 0.10, 0, 0.35),
            ),
            BlendMode.srcATop,
          ),
      );
      particles.paintHanabiOps(canvas, ops, atlas);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_HanabiOpsPainter old) =>
      old.ops != ops ||
      old.atlas != atlas ||
      old.sigmas != sigmas ||
      old.bloomStrength != bloomStrength ||
      old.glow != glow;
}

class _HanabiBlocksPainter extends CustomPainter {
  const _HanabiBlocksPainter(this.specs);

  final List<text_layout.HanabiBlockPainterSpec> specs;

  @override
  void paint(Canvas canvas, Size size) {
    text_layout.paintHanabiBlocks(canvas, specs);
  }

  @override
  bool shouldRepaint(_HanabiBlocksPainter old) => old.specs != specs;
}

class _HanabiDecorPainter extends CustomPainter {
  const _HanabiDecorPainter(this.items, this.tSec);

  final List<collage.HanabiDecorItem> items;
  final double tSec;

  @override
  void paint(Canvas canvas, Size size) {
    collage.paintHanabiDecor(canvas, items, tSec: tSec);
  }

  @override
  bool shouldRepaint(_HanabiDecorPainter old) =>
      old.items != items || old.tSec != tSec;
}

class _HanabiAmbientPainter extends CustomPainter {
  const _HanabiAmbientPainter(this.specs, {required this.front});

  final List<ambient_overlay.HanabiAmbientSpec> specs;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    ambient_overlay.paintHanabiAmbient(canvas, specs, front: front);
  }

  @override
  bool shouldRepaint(_HanabiAmbientPainter old) =>
      old.specs != specs || old.front != front;
}

class _HanabiOrnamentsPainter extends CustomPainter {
  const _HanabiOrnamentsPainter(this.items, this.size, this.unit);

  final List<ornaments.HanabiOrnament> items;
  final Size size;
  final double unit;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(unit, unit);
    ornaments.paintHanabiOrnaments(canvas, items);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HanabiOrnamentsPainter old) =>
      old.items != items || old.unit != unit || old.size != size;
}

class _HanabiOverlayPainter extends CustomPainter {
  const _HanabiOverlayPainter({
    required this.accent,
    required this.ink,
    required this.paper,
    required this.unit,
  });

  final Color accent;
  final Color ink;
  final Color paper;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    ambient_overlay.paintHanabiOverlay(
      canvas,
      size,
      accent: accent,
      ink: ink,
      paper: paper,
      unit: unit,
    );
  }

  @override
  bool shouldRepaint(_HanabiOverlayPainter old) =>
      old.accent != accent ||
      old.ink != ink ||
      old.paper != paper ||
      old.unit != unit;
}

class _HanabiParticlePainter extends CustomPainter {
  const _HanabiParticlePainter(
    this.particles, {
    required this.blurSigma,
    required this.glow,
  });

  final List<_LiveParticle> particles;
  final double blurSigma;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final bloom = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma)
      ..colorFilter = ColorFilter.mode(
        const Color(0xFFFFFFFF),
        BlendMode.srcATop,
      );
    for (final live in particles) {
      final p = live.template;
      final tau = live.tau;
      if (tau < 0 || tau > p.life) continue;
      final fade = 1 - _hanabiClamp(tau / p.life, 0, 1);
      final pos = p.positionAt(tau, 1.6);
      final radius = p.radius * (0.8 + 0.5 * fade);
      final alpha = fade * fade;
      final lit = _hanabiClamp(alpha * glow, 0, 1);
      if (p.asStar) {
        // Four-corner star via two crossing elongated diamonds.
        final paint = Paint()
          ..color = p.color.withValues(alpha: lit)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.4);
        _drawStar(canvas, pos, radius * 3.2, paint);
      } else {
        final shader = RadialGradient(
          colors: <Color>[
            p.color.withValues(alpha: lit),
            p.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: pos, radius: radius * 3));
        canvas.drawCircle(
          pos,
          radius * 3,
          Paint()..shader = shader,
        );
      }
      // Bloom halo pass.
      canvas.saveLayer(
        Rect.fromCircle(center: pos, radius: radius * 4),
        bloom,
      );
      canvas.drawCircle(
        pos,
        radius * 1.4,
        Paint()..color = p.color.withValues(alpha: lit * 0.5),
      );
      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.16, c.dy - r * 0.16)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + r * 0.16, c.dy + r * 0.16)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.16, c.dy + r * 0.16)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - r * 0.16, c.dy - r * 0.16)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HanabiParticlePainter old) => true;
}

class _HanabiBlockPainter extends CustomPainter {
  const _HanabiBlockPainter(this.specs);

  final List<_BlockSpec> specs;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in specs) {
      final rect = Rect.fromLTWH(s.left, s.top, s.width, s.height);
      final fill = s.color.withValues(alpha: 0.26 * s.alpha * s.opacity);
      final paint = Paint()..color = fill;
      switch (s.style) {
        case HanabiBlockStyle.none:
          break;
        case HanabiBlockStyle.tile:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            paint,
          );
          break;
        case HanabiBlockStyle.band:
          canvas.drawRect(
            Rect.fromLTWH(
              s.left,
              s.top + s.height * 0.78,
              s.width,
              s.height * 0.22,
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.slant:
          final path = Path()
            ..moveTo(s.left + s.width * 0.2, s.top)
            ..lineTo(s.left + s.width, s.top)
            ..lineTo(s.left + s.width * 0.8, s.top + s.height)
            ..lineTo(s.left, s.top + s.height)
            ..close();
          canvas.drawPath(path, paint);
          break;
        case HanabiBlockStyle.doubleBlock:
          canvas.drawRect(rect, paint);
          canvas.drawRect(
            Rect.fromLTWH(
              s.left + 2,
              s.top + s.height * 0.5,
              s.width - 4,
              s.height * 0.5 - 2,
            ),
            paint..color =
                s.color.withValues(alpha: 0.4 * s.alpha * s.opacity),
          );
          break;
        case HanabiBlockStyle.pill:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              rect,
              Radius.circular(s.height / 2),
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.split:
          canvas.drawRect(
            Rect.fromLTWH(s.left, s.top, s.width / 2 - 1, s.height),
            paint,
          );
          canvas.drawRect(
            Rect.fromLTWH(
              s.left + s.width / 2 + 1,
              s.top,
              s.width / 2 - 1,
              s.height,
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.ticket:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            paint,
          );
          break;
        case HanabiBlockStyle.marker:
          canvas.drawRect(
            Rect.fromLTWH(s.left, s.top + s.height * 0.55, s.width, s.height * 0.45),
            paint,
          );
          break;
        case HanabiBlockStyle.outline:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = s.color.withValues(alpha: 0.7 * s.alpha * s.opacity),
          );
          break;
        case HanabiBlockStyle.glow:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(8)),
            Paint()
              ..color = fill
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
          break;
        case HanabiBlockStyle.blossom:
          final c = rect.center;
          canvas.drawCircle(
            c,
            math.min(s.width, s.height) * 0.5,
            paint,
          );
          break;
      }
    }
  }

  @override
  bool shouldRepaint(_HanabiBlockPainter old) => true;
}

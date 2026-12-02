import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// 花火粒子模块：14 种预设的闭式解、全局预算抽稀、环境层与白色贴图。
///
/// 本文件是独立增强模块，不改动 `hanabi_stage.dart` 中的旧 API。
/// 所有随机量来自 seed，任意时刻只由绝对时间求值，因此支持 seek。

const double _hanabiTau = math.pi * 2;
const double _hanabiGolden = 0.6180339887498949;
const double _hanabiGoldenAngle = 2.399963229728653;

const Color _hanabiWhite = Color(0xffffffff);
const Color _hanabiGold = Color(0xffffc760);
const Color _hanabiEmber = Color(0xffff9a3c);

/// 花火预设。顺序与蓝本 `types.ts` 的 14 种 BurstKind 对齐。
enum HanabiBurstPreset {
  kiku,
  botan,
  yanagi,
  kamuro,
  senrin,
  ring,
  heart,
  star,
  palm,
  crossette,
  strobe,
  hachi,
  willowRing,
  mine,
}

/// 白色贴图种类，顺序即 [paintHanabiOps] 的 atlas 下标。
enum HanabiTexture { dot, glow, star4, streak, ring, square, triangle, petal }

/// 预设基准参数。
///
/// [spread] 对应深挖报告中的 twinkle 列（方案文档要求该字段名为 spread）。
@immutable
class HanabiBurstSpec {
  const HanabiBurstSpec({
    required this.count,
    required this.radius,
    required this.duration,
    required this.trail,
    required this.spread,
  });

  final int count;
  final double radius;
  final double duration;
  final double trail;
  final double spread;
}

const Map<HanabiBurstPreset, HanabiBurstSpec> hanabiBurstCatalog =
    <HanabiBurstPreset, HanabiBurstSpec>{
  HanabiBurstPreset.kiku: HanabiBurstSpec(
    count: 96,
    radius: 0.30,
    duration: 1.9,
    trail: 0.65,
    spread: 0.2,
  ),
  HanabiBurstPreset.botan: HanabiBurstSpec(
    count: 84,
    radius: 0.26,
    duration: 1.4,
    trail: 0.10,
    spread: 0.1,
  ),
  HanabiBurstPreset.yanagi: HanabiBurstSpec(
    count: 64,
    radius: 0.30,
    duration: 3.2,
    trail: 0.90,
    spread: 0.3,
  ),
  HanabiBurstPreset.kamuro: HanabiBurstSpec(
    count: 110,
    radius: 0.36,
    duration: 3.6,
    trail: 0.95,
    spread: 0.55,
  ),
  HanabiBurstPreset.senrin: HanabiBurstSpec(
    count: 72,
    radius: 0.22,
    duration: 1.7,
    trail: 0.30,
    spread: 0.45,
  ),
  HanabiBurstPreset.ring: HanabiBurstSpec(
    count: 60,
    radius: 0.26,
    duration: 1.4,
    trail: 0.30,
    spread: 0.1,
  ),
  HanabiBurstPreset.heart: HanabiBurstSpec(
    count: 60,
    radius: 0.20,
    duration: 1.6,
    trail: 0.20,
    spread: 0.2,
  ),
  HanabiBurstPreset.star: HanabiBurstSpec(
    count: 55,
    radius: 0.20,
    duration: 1.6,
    trail: 0.20,
    spread: 0.3,
  ),
  HanabiBurstPreset.palm: HanabiBurstSpec(
    count: 36,
    radius: 0.32,
    duration: 2.3,
    trail: 0.80,
    spread: 0.1,
  ),
  HanabiBurstPreset.crossette: HanabiBurstSpec(
    count: 40,
    radius: 0.26,
    duration: 1.9,
    trail: 0.40,
    spread: 0.2,
  ),
  HanabiBurstPreset.strobe: HanabiBurstSpec(
    count: 72,
    radius: 0.28,
    duration: 2.3,
    trail: 0.15,
    spread: 1.0,
  ),
  HanabiBurstPreset.hachi: HanabiBurstSpec(
    count: 50,
    radius: 0.24,
    duration: 1.6,
    trail: 0.60,
    spread: 0.5,
  ),
  HanabiBurstPreset.willowRing: HanabiBurstSpec(
    count: 100,
    radius: 0.34,
    duration: 2.8,
    trail: 0.70,
    spread: 0.3,
  ),
  HanabiBurstPreset.mine: HanabiBurstSpec(
    count: 84,
    radius: 0.50,
    duration: 1.8,
    trail: 0.70,
    spread: 0.3,
  ),
};

/// 一颗星的完整闭式解参数。
@immutable
class HanabiSpark {
  const HanabiSpark({
    required this.seed,
    required this.rank,
    required this.birth,
    required this.life,
    required this.x0,
    required this.y0,
    required this.vx,
    required this.vy,
    required this.drag,
    required this.fall,
    required this.size,
    required this.color,
    required this.endColor,
    required this.shift,
    required this.trailColor,
    required this.trail,
    required this.trailSegments,
    required this.strobe,
    required this.strobeFrom,
    required this.twinkle,
    required this.glitter,
    required this.spiral,
    required this.spin,
    required this.phase,
    required this.depth,
    required this.texture,
    this.split,
    this.fadeTail = 0.3,
  });

  final int seed;
  final double rank;
  final double birth;
  final double life;
  final double x0;
  final double y0;
  final double vx;
  final double vy;
  final double drag;
  final double fall;
  final double size;
  final Color color;
  final Color endColor;
  final double shift;
  final Color trailColor;
  final double trail;
  final int trailSegments;
  final double strobe;
  final double strobeFrom;
  final double twinkle;
  final double glitter;
  final double spiral;
  final double spin;
  final double phase;
  final double depth;
  final HanabiTexture texture;
  final double? split;

  /// 末段熄灭区间的长度（秒）；botan 用 0.12。
  final double fadeTail;
}

/// 一次开花的解析方案。
///
/// [sparks] 是主体星，[starHeads] 是芯/头星；两者都参与预算和绘制。
@immutable
class HanabiBurstPlan {
  const HanabiBurstPlan({
    required this.sparks,
    required this.starHeads,
    required this.flashAt,
    required this.kind,
  });

  final List<HanabiSpark> sparks;
  final List<HanabiSpark> starHeads;
  final double? flashAt;
  final HanabiBurstPreset kind;
}

/// 一帧最终提交给 painter 的绘制原语。
@immutable
class HanabiDrawOp {
  const HanabiDrawOp({
    required this.texture,
    required this.rect,
    required this.rotation,
    required this.alpha,
    required this.tint,
    required this.additive,
  });

  final HanabiTexture texture;
  final Rect rect;
  final double rotation;
  final double alpha;
  final Color tint;
  final bool additive;

  HanabiDrawOp copyWith({
    HanabiTexture? texture,
    Rect? rect,
    double? rotation,
    double? alpha,
    Color? tint,
    bool? additive,
  }) {
    return HanabiDrawOp(
      texture: texture ?? this.texture,
      rect: rect ?? this.rect,
      rotation: rotation ?? this.rotation,
      alpha: alpha ?? this.alpha,
      tint: tint ?? this.tint,
      additive: additive ?? this.additive,
    );
  }
}

/// [paintHanabiOpsWithObserver] 汇报的一帧实际绘制参数。
///
/// [destRect] 是以 [center] 为原点、已按 [rotation] 旋转后的局部矩形；
/// [paintColor] 只携带 alpha（RGB 恒为白），[tint] 作为 [colorFilter] 的
/// 最终源色（srcIn），不会被逐通道乘暗。
@immutable
class HanabiPaintEvent {
  const HanabiPaintEvent({
    required this.texture,
    required this.center,
    required this.rotation,
    required this.destRect,
    required this.paintColor,
    required this.tint,
    required this.colorFilter,
    required this.blendMode,
    required this.additive,
  });

  final HanabiTexture texture;
  final Offset center;
  final double rotation;
  final Rect destRect;
  final Color paintColor;
  final Color tint;
  final ColorFilter colorFilter;
  final BlendMode blendMode;
  final bool additive;
}

/// 绘制观察回调；用于验证 rotation/tint/blend 没有在最后一步丢失。
typedef HanabiPaintObserver = void Function(HanabiPaintEvent event);

double _clamp01(double v) => v < 0 ? 0 : v > 1 ? 1 : v;

double _clamp(double v, double min, double max) =>
    v < min ? min : v > max ? max : v;

int _clampInt(int v, int min, int max) => v < min ? min : v > max ? max : v;

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// 32 位整数乘法，等价于 JS 的 Math.imul（只保留低 32 位）。
int _imul(int a, int b) {
  final al = a & 0xffff;
  final ah = (a >> 16) & 0xffff;
  final bl = b & 0xffff;
  final bh = (b >> 16) & 0xffff;
  var r = al * bl;
  var t = ah * bl + (r >> 16);
  var w = (t & 0xffff) * 0x10000 + (r & 0xffff);
  r = w;
  t = al * bh + (r >> 16);
  w = (t & 0xffff) * 0x10000 + (r & 0xffff);
  return (w + ah * bh * 0x10000) & 0xffffffff;
}

/// JavaScript fract(sin(...)*43758.5453123) 的 Dart 对应。
double _hash01(int n, double salt) {
  final x = math.sin(n * 127.1 + salt * 311.7) * 43758.5453123;
  return x - x.floor();
}

/// 逐通道整数混合，避免 Color.lerp 的浮点色彩空间差异。
int _mixArgb(int a, int b, double t) {
  final k = _clamp01(t);
  final ai = (a >> 24) & 0xff;
  final ar = (a >> 16) & 0xff;
  final ag = (a >> 8) & 0xff;
  final ab = a & 0xff;
  final bi = (b >> 24) & 0xff;
  final br = (b >> 16) & 0xff;
  final bg = (b >> 8) & 0xff;
  final bb = b & 0xff;
  return (((ai + (bi - ai) * k).round() & 0xff) << 24) |
      (((ar + (br - ar) * k).round() & 0xff) << 16) |
      (((ag + (bg - ag) * k).round() & 0xff) << 8) |
      ((ab + (bb - ab) * k).round() & 0xff);
}

Color _mixColor(Color a, Color b, double t) =>
    Color(_mixArgb(a.toARGB32(), b.toARGB32(), t));

/// mulberry32 风格的确定性 PRNG，零依赖。
class _HanabiRandom {
  _HanabiRandom(int seed) : _state = seed & 0xffffffff;

  int _state;

  double next() {
    _state = (_state + 0x6d2b79f5) & 0xffffffff;
    var z = _state;
    z = _imul(z ^ (z >> 15), z | 1) & 0xffffffff;
    z ^= (z + _imul(z ^ (z >> 7), z | 61)) & 0xffffffff;
    return ((z ^ (z >> 14)) & 0xffffffff) / 4294967296;
  }

  double range(double min, double max) => min + (max - min) * next();

  int rangeInt(int min, int max) => min + nextInt(max - min + 1);

  int nextInt(int bound) => (next() * bound).floor();
}

class _SpherePoint {
  const _SpherePoint(this.x, this.y, this.z, this.depth);

  final double x;
  final double y;
  final double z;
  final double depth;
}

class _PlanBuilder {
  _PlanBuilder({
    required this.preset,
    required this.seed,
    required this.center,
    required this.color,
    required this.unit,
    required this.scale,
    required this.amount,
    required this.birth,
    required this.delay,
    this.countOverride,
    this.radiusOverride,
    this.durationOverride,
    this.trailOverride,
    this.spreadOverride,
  })  : spec = hanabiBurstCatalog[preset]!,
        rng = _HanabiRandom(seed ^ 0x9e3779b9) {
    radius = math.max(4.0, (radiusOverride ?? spec.radius) * unit * scale);
    duration = math.max(0.2, durationOverride ?? spec.duration);
    count = _clampInt(
        ((countOverride ?? spec.count) * math.max(0, amount)).round(),
        10,
        160);
    trailK = _clamp01(trailOverride ?? spec.trail);
    twinkleK = _clamp01(spreadOverride ?? spec.spread);
    minSize = math.max(1.4, unit * 0.0022);
  }

  final HanabiBurstPreset preset;
  final int seed;
  final Offset center;
  final Color color;
  final double unit;
  final double scale;
  final double amount;
  final double birth;
  final double delay;
  final int? countOverride;
  final double? radiusOverride;
  final double? durationOverride;
  final double? trailOverride;
  final double? spreadOverride;
  final HanabiBurstSpec spec;
  final _HanabiRandom rng;

  late final double radius;
  late final double duration;
  late final int count;
  late final double trailK;
  late final double twinkleK;
  late final double minSize;

  final List<HanabiSpark> sparks = <HanabiSpark>[];
  final List<HanabiSpark> heads = <HanabiSpark>[];

  int get total => sparks.length + heads.length;

  double life(double low, double high) => duration * rng.range(low, high);

  _SpherePoint sphere(int i, int total, double jitter) {
    final tiltA = rng.next() * _hanabiTau;
    final tiltCos = math.cos(tiltA);
    final tiltSin = math.sin(tiltA);
    final z = 1 - 2 * (i + 0.5) / math.max(1, total);
    final r = math.sqrt(math.max(0, 1 - z * z));
    final phi = i * _hanabiGoldenAngle + (rng.next() - 0.5) * jitter;
    final x = r * math.cos(phi);
    final y0 = r * math.sin(phi);
    return _SpherePoint(
      x,
      y0 * tiltCos - z * tiltSin,
      y0 * tiltSin + z * tiltCos,
      0.62 + 0.38 * (z + 1) / 2,
    );
  }

  HanabiTexture pickTexture() {
    if (preset == HanabiBurstPreset.strobe && rng.next() < 0.30) {
      return HanabiTexture.star4;
    }
    if (preset == HanabiBurstPreset.hachi && rng.next() < 0.45) {
      return HanabiTexture.glow;
    }
    return rng.next() < 0.08 ? HanabiTexture.glow : HanabiTexture.dot;
  }

  void add({
    required double x0,
    required double y0,
    required double vx,
    required double vy,
    required double drag,
    required double fall,
    required double lifeSeconds,
    required double size,
    required Color baseColor,
    required Color endColor,
    double shift = 0.9,
    double trail = 0,
    int segments = 0,
    double glitter = 0,
    double strobe = 0,
    double strobeFrom = 0,
    double twinkle = 0,
    double spiral = 0,
    double spin = 0,
    double? phase,
    double depth = 1,
    double starDelay = 0,
    double? split,
    bool head = false,
    HanabiTexture? texture,
    double fadeTail = 0.3,
  }) {
    final start = birth + delay + starDelay;
    final allowed = duration - delay - starDelay - 0.02;
    final life = math.min(lifeSeconds, allowed);
    if (life <= 0.05) return;

    final rank = ((total + 1) * _hanabiGolden) % 1.0;
    final spark = HanabiSpark(
      seed: seed,
      rank: rank,
      birth: start,
      life: life,
      x0: x0,
      y0: y0,
      vx: vx,
      vy: vy,
      drag: math.max(0.1, drag),
      fall: fall,
      size: math.max(minSize, size),
      color: baseColor,
      endColor: endColor,
      shift: shift,
      trailColor: _mixColor(baseColor, _hanabiEmber, 0.3),
      trail: math.max(0, trail),
      trailSegments: trail <= 0 ? 0 : math.max(1, segments),
      strobe: strobe,
      strobeFrom: strobeFrom,
      twinkle: _clamp01(twinkle > 0 ? twinkle : twinkleK),
      glitter: _clamp01(glitter),
      spiral: spiral,
      spin: spin,
      phase: phase ?? rng.next() * _hanabiTau,
      depth: depth,
      texture: texture ?? pickTexture(),
      split: split,
      fadeTail: math.max(0, fadeTail),
    );
    if (head) {
      heads.add(spark);
    } else {
      sparks.add(spark);
    }
  }

  void addPolar({
    required Offset dir,
    required double speedR,
    double reach = 1,
    double drag = 3.2,
    double fallR = 0.3,
    required double low,
    required double high,
    required double sizeR,
    double speedJitterLow = 1,
    double speedJitterHigh = 1,
    double extraUpR = 0,
    double trail = 0,
    int segments = 0,
    Color? baseColor,
    Color? endColor,
    double shift = 0.9,
    double glitter = 0,
    double strobe = 0,
    double strobeFrom = 0,
    double twinkle = 0,
    double spiral = 0,
    double spin = 0,
    double depth = 1,
    double starDelay = 0,
    bool head = false,
    HanabiTexture? texture,
    double fadeTail = 0.3,
  }) {
    final jitter = rng.range(speedJitterLow, speedJitterHigh);
    final speed = radius * speedR * jitter;
    add(
      x0: center.dx + dir.dx * radius * reach,
      y0: center.dy + dir.dy * radius * reach,
      vx: dir.dx * speed,
      vy: dir.dy * speed - radius * extraUpR,
      drag: drag,
      fall: radius * fallR,
      lifeSeconds: life(low, high),
      size: radius * sizeR,
      baseColor: baseColor ?? color,
      endColor: endColor ?? _mixColor(color, _hanabiWhite, 0.55),
      shift: shift,
      trail: trail,
      segments: segments,
      glitter: glitter,
      strobe: strobe,
      strobeFrom: strobeFrom,
      twinkle: twinkle,
      spiral: spiral,
      spin: spin,
      depth: depth,
      starDelay: starDelay,
      head: head,
      texture: texture,
      fadeTail: fadeTail,
    );
  }

  HanabiBurstPlan build() {
    switch (preset) {
      case HanabiBurstPreset.kiku:
        _buildKiku();
      case HanabiBurstPreset.botan:
        _buildBotan();
      case HanabiBurstPreset.yanagi:
        _buildYanagi();
      case HanabiBurstPreset.kamuro:
        _buildKamuro();
      case HanabiBurstPreset.senrin:
        _buildSenrin();
      case HanabiBurstPreset.ring:
        _buildRing();
      case HanabiBurstPreset.heart:
      case HanabiBurstPreset.star:
        _buildOutline(preset == HanabiBurstPreset.heart);
      case HanabiBurstPreset.palm:
        _buildPalm();
      case HanabiBurstPreset.crossette:
        _buildCrossette();
      case HanabiBurstPreset.strobe:
        _buildStrobe();
      case HanabiBurstPreset.hachi:
        _buildHachi();
      case HanabiBurstPreset.willowRing:
        _buildWillowRing();
      case HanabiBurstPreset.mine:
        _buildMine();
    }
    return HanabiBurstPlan(
      sparks: List<HanabiSpark>.unmodifiable(sparks),
      starHeads: List<HanabiSpark>.unmodifiable(heads),
      flashAt: delay < duration ? birth + delay : null,
      kind: preset,
    );
  }

  void _buildKiku() {
    final core = (count * 0.2).round();
    for (var i = 0; i < count - core; i++) {
      final p = sphere(i, count - core, 0.25);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 1,
        drag: 3.2,
        fallR: 0.3,
        low: 0.78,
        high: 0.98,
        sizeR: 0.02,
        speedJitterLow: 0.94,
        speedJitterHigh: 1.06,
        trail: 0.1 + trailK * 0.38,
        segments: 3,
        endColor: _mixColor(color, _hanabiWhite, 0.65),
        shift: 0.7,
        twinkle: twinkleK,
        depth: p.depth,
      );
    }
    for (var i = 0; i < core; i++) {
      final p = sphere(i, core, 0.25);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 3.6 * 0.42,
        drag: 3.6,
        fallR: 0.2,
        low: 0.4,
        high: 0.55,
        sizeR: 0.017,
        speedJitterLow: 0.95,
        speedJitterHigh: 1.05,
        trail: 0.04 + trailK * 0.08,
        segments: 1,
        baseColor: _mixColor(color, _hanabiWhite, 0.3),
        endColor: _hanabiWhite,
        shift: 0.6,
        depth: p.depth,
        head: true,
        texture: HanabiTexture.glow,
      );
    }
  }

  void _buildBotan() {
    final core = (count * 0.22).round();
    for (var i = 0; i < count - core; i++) {
      final p = sphere(i, count - core, 0.12);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 1,
        drag: 3.6,
        fallR: 0.24,
        low: 0.85,
        high: 0.97,
        sizeR: 0.034,
        speedJitterLow: 0.97,
        speedJitterHigh: 1.03,
        baseColor: color,
        endColor: _mixColor(color, _hanabiWhite, 0.35),
        shift: 0.48,
        twinkle: twinkleK,
        depth: p.depth,
        texture: HanabiTexture.dot,
        fadeTail: 0.12,
      );
    }
    for (var i = 0; i < core; i++) {
      final p = sphere(i, core, 0.12);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 0.5,
        drag: 3.6,
        fallR: 0.2,
        low: 0.6,
        high: 0.72,
        sizeR: 0.03,
        baseColor: _mixColor(color, _hanabiWhite, 0.35),
        endColor: _hanabiWhite,
        shift: 0.5,
        depth: p.depth,
        head: true,
        texture: HanabiTexture.glow,
      );
    }
  }

  void _buildYanagi() {
    final gold = _mixColor(color, _hanabiGold, 0.6);
    for (var i = 0; i < count; i++) {
      final p = sphere(i, count, 0.4);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 0.72,
        drag: 2.5,
        fallR: 0.95,
        low: 0.88,
        high: 0.99,
        sizeR: 0.013,
        speedJitterLow: 0.9,
        speedJitterHigh: 1.1,
        extraUpR: 0.25,
        trail: 0.35 + trailK * 0.95,
        segments: 4,
        baseColor: gold,
        endColor: _mixColor(gold, _hanabiEmber, 0.6),
        shift: 0.6,
        glitter: 0.25,
        twinkle: twinkleK,
        depth: p.depth,
      );
    }
  }

  void _buildKamuro() {
    final gold = _mixColor(color, _hanabiGold, 0.78);
    for (var i = 0; i < count; i++) {
      final p = sphere(i, count, 0.25);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 1.05,
        drag: 3,
        fallR: 0.55,
        low: 0.9,
        high: 0.99,
        sizeR: 0.017,
        speedJitterLow: 0.95,
        speedJitterHigh: 1.05,
        extraUpR: 0.12,
        trail: 0.45 + trailK * 0.8,
        segments: 4,
        baseColor: gold,
        endColor: _mixColor(gold, _hanabiEmber, 0.5),
        shift: 0.55,
        glitter: 0.55 + twinkleK * 0.45,
        twinkle: twinkleK,
        depth: p.depth,
      );
    }
  }

  void _buildSenrin() {
    final flowers = _clampInt((count / 14).round(), 4, 10);
    final per = math.max(6, (count / flowers).round());
    for (var f = 0; f < flowers; f++) {
      final flowerCenter = Offset(
        math.cos(f * _hanabiGoldenAngle) * radius * 0.78 *
            math.sqrt((f + 0.5) / flowers),
        math.sin(f * _hanabiGoldenAngle) * radius * 0.78 *
            math.sqrt((f + 0.5) / flowers),
      );
      final flowerColor = _mixColor(color, _hanabiWhite, 0.08 * f);
      final delayF = 0.06 + (f / flowers) * duration * 0.42 + rng.range(0, 0.05);
      for (var i = 0; i < per; i++) {
        final a = rng.next() * _hanabiTau;
        final dir = Offset(math.cos(a), math.sin(a));
        final reach = rng.range(0.2, 0.28) * radius;
        add(
          x0: center.dx + flowerCenter.dx + dir.dx * reach * 0.25,
          y0: center.dy + flowerCenter.dy + dir.dy * reach * 0.25,
          vx: dir.dx * reach * rng.range(0.92, 1.08),
          vy: dir.dy * reach * rng.range(0.92, 1.08),
          drag: 4.4,
          fall: radius * 0.16,
          lifeSeconds: life(0.32, 0.44),
          size: radius * 0.017,
          baseColor: flowerColor,
          endColor: _mixColor(flowerColor, _hanabiWhite, 0.6),
          shift: 0.65,
          trail: trailK * 0.08,
          segments: 1,
          twinkle: twinkleK,
          starDelay: delayF,
        );
      }
    }
  }

  void _buildRing() {
    final outer = (count * 0.7).round();
    final inner = (count * 0.2).round();
    final core = count - outer - inner;
    _ringLayer(outer, 1, 3.4, 0.18, 0.85, 0.97, 0.022, _hanabiWhite, 0.5, 0.75);
    _ringLayer(inner, 0.58, 3.4, 0.18, 0.7, 0.82, 0.018, _hanabiWhite, 0.5, 0.75);
    _ringLayer(core, 0.18, 3.4, 0.15, 0.45, 0.6, 0.02, _hanabiWhite, 0.25, 0.6,
        head: true);
  }

  void _ringLayer(
    int total,
    double reach,
    double drag,
    double fallR,
    double low,
    double high,
    double sizeR,
    Color endMix,
    double endAmount,
    double shift, {
    bool head = false,
  }) {
    if (total <= 0) return;
    for (var i = 0; i < total; i++) {
      final a = (i / total) * _hanabiTau + rng.range(-0.03, 0.03);
      addPolar(
        dir: Offset(math.cos(a), math.sin(a)),
        speedR: reach,
        reach: reach,
        drag: drag,
        fallR: fallR,
        low: low,
        high: high,
        sizeR: sizeR,
        speedJitterLow: 0.99,
        speedJitterHigh: 1.01,
        trail: 0.05 + trailK * 0.2,
        segments: 2,
        endColor: _mixColor(color, endMix, endAmount),
        shift: shift,
        twinkle: twinkleK,
        head: head,
      );
    }
  }

  void _buildOutline(bool isHeart) {
    final outline = math.max(12, (count * 0.88).round());
    for (var i = 0; i < outline; i++) {
      final u = (i + 0.5) / outline;
      final p = isHeart ? _heartPoint(u) : _starPoint(u);
      final jitter = rng.range(0.99, 1.01);
      add(
        x0: center.dx,
        y0: center.dy,
        vx: p.dx * radius * jitter,
        vy: p.dy * radius * jitter,
        drag: 3.4,
        fall: radius * 0.1,
        lifeSeconds: life(0.8, 0.92),
        size: radius * 0.024,
        baseColor: color,
        endColor: _mixColor(color, _hanabiWhite, 0.55),
        shift: 0.7,
        trail: 0.04 + trailK * 0.1,
        segments: 1,
        twinkle: twinkleK,
      );
    }
    final core = math.max(0, count - outline);
    for (var i = 0; i < core; i++) {
      final p = sphere(i, core, 0.25);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 0.15,
        drag: 3.4,
        fallR: 0.1,
        low: 0.4,
        high: 0.55,
        sizeR: 0.018,
        baseColor: _mixColor(color, _hanabiWhite, 0.35),
        endColor: _hanabiWhite,
        depth: p.depth,
        head: true,
        texture: HanabiTexture.glow,
      );
    }
  }

  Offset _heartPoint(double u) {
    final t = u * _hanabiTau;
    final s = math.sin(t);
    final x = 16 * s * s * s / 17;
    final y = -(13 * math.cos(t) -
            5 * math.cos(2 * t) -
            2 * math.cos(3 * t) -
            math.cos(4 * t)) /
        17;
    return Offset(x, y);
  }

  Offset _starPoint(double u) {
    final scaled = u * 10;
    final edge = math.min(9, scaled.floor());
    final f = scaled - edge;
    final a0 = -math.pi / 2 + edge * math.pi / 5;
    final a1 = a0 + math.pi / 5;
    final r0 = edge.isEven ? 1.0 : 0.4;
    final r1 = edge.isEven ? 0.4 : 1.0;
    return Offset(
      _lerp(math.cos(a0) * r0, math.cos(a1) * r1, f),
      _lerp(math.sin(a0) * r0, math.sin(a1) * r1, f),
    );
  }

  void _buildPalm() {
    final branches = _clampInt((count / 9).round(), 6, 14);
    final crumbs = _clampInt((count - branches) ~/ math.max(1, branches), 0, 6);
    final gold = _mixColor(color, _hanabiGold, 0.45);
    for (var b = 0; b < branches; b++) {
      final up = branches <= 1 ? 0 : (b / (branches - 1)) * 2 - 1;
      final reach = 1 + up * 0.15 + (rng.next() - 0.5) * 0.1;
      final a = -math.pi / 2 + up * 0.75 + rng.range(-0.08, 0.08);
      add(
        x0: center.dx,
        y0: center.dy,
        vx: math.cos(a) * radius * reach,
        vy: math.sin(a) * radius * reach,
        drag: 2.3,
        fall: radius * 0.7,
        lifeSeconds: life(0.88, 0.98),
        size: radius * 0.05,
        baseColor: gold,
        endColor: _mixColor(gold, _hanabiEmber, 0.55),
        shift: 0.6,
        trail: 0.4 + trailK * 0.55,
        segments: 5,
        twinkle: twinkleK,
      );
      for (var c = 0; c < crumbs && total < count; c++) {
        final ca = a + rng.range(-0.22, 0.22);
        final cr = radius * reach * rng.range(0.8, 1.05);
        add(
          x0: center.dx + math.cos(ca) * cr,
          y0: center.dy + math.sin(ca) * cr,
          vx: math.cos(ca) * radius * rng.range(0.12, 0.3),
          vy: math.sin(ca) * radius * rng.range(0.12, 0.3),
          drag: 2.3,
          fall: radius * 0.75,
          lifeSeconds: life(0.55, 0.85),
          size: radius * 0.014,
          baseColor: _mixColor(gold, _hanabiWhite, 0.3),
          endColor: _hanabiEmber,
          trail: 0.08,
          segments: 1,
          texture: HanabiTexture.glow,
        );
      }
    }
  }

  void _buildCrossette() {
    final parents = _clampInt((count / 5).round(), 6, 16);
    for (var p = 0; p < parents; p++) {
      final a = p * _hanabiGoldenAngle + rng.range(-0.2, 0.2);
      final dx = math.cos(a);
      final dy = math.sin(a);
      final speed = radius * 0.72 * rng.range(0.9, 1.1);
      final vx = dx * speed;
      final vy = dy * speed;
      final k = 2.8;
      final fall = radius * 0.32;
      final split = duration * rng.range(0.28, 0.36);
      final e = math.exp(-k * split);
      final f = (1 - e) / k;
      final sx = vx * f;
      final sy = vy * f + fall * (split - f);
      final svx = vx * e;
      final svy = (vy - fall) * e + fall;

      add(
        x0: center.dx,
        y0: center.dy,
        vx: vx,
        vy: vy,
        drag: k,
        fall: fall,
        lifeSeconds: split,
        size: radius * 0.024,
        baseColor: color,
        endColor: _mixColor(color, _hanabiWhite, 0.25),
        shift: 0.7,
        trail: 0.08 + trailK * 0.2,
        segments: 2,
        split: split,
      );

      final cs = radius * twinkleK * 0.36;
      for (var c = 0; c < 4; c++) {
        final ca = a + c * math.pi / 2 + rng.range(-0.12, 0.12);
        add(
          x0: center.dx + sx,
          y0: center.dy + sy,
          vx: svx * 0.35 + math.cos(ca) * cs,
          vy: svy * 0.35 + math.sin(ca) * cs,
          drag: 3.4,
          fall: radius * 0.38,
          lifeSeconds: duration * rng.range(0.45, 0.57),
          size: radius * 0.018,
          baseColor: _mixColor(color, _hanabiWhite, 0.25),
          endColor: _hanabiWhite,
          shift: 0.7,
          trail: 0.06 + trailK * 0.18,
          segments: 2,
          starDelay: split,
          twinkle: twinkleK,
        );
      }
    }
  }

  void _buildStrobe() {
    final white = _mixColor(color, _hanabiWhite, 0.55);
    for (var i = 0; i < count; i++) {
      final p = sphere(i, count, 0.6);
      final lifeSeconds = life(0.85, 0.99);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 0.88,
        drag: 4,
        fallR: 0.12,
        low: 0.85,
        high: 0.99,
        sizeR: 0.028,
        speedJitterLow: 0.8,
        speedJitterHigh: 1.1,
        baseColor: white,
        endColor: color,
        shift: 0.25,
        strobe: rng.range(7, 14),
        strobeFrom: lifeSeconds * 0.15,
        twinkle: twinkleK,
        depth: p.depth,
      );
    }
  }

  void _buildHachi() {
    final silver = _mixColor(color, _hanabiWhite, 0.7);
    for (var i = 0; i < count; i++) {
      final a = rng.next() * _hanabiTau;
      final dir = Offset(math.cos(a), math.sin(a));
      final spiral = radius * rng.range(0.05, 0.16);
      final spin = (rng.next() < 0.5 ? -1 : 1) * rng.range(9, 21);
      addPolar(
        dir: dir,
        speedR: rng.range(0.3, 0.9),
        drag: 2.5,
        fallR: 0.25,
        low: 0.5,
        high: 0.98,
        sizeR: 0.013,
        trail: 0.08 + trailK * 0.14,
        segments: 2,
        baseColor: silver,
        endColor: color,
        shift: 0.6,
        twinkle: twinkleK,
        spiral: spiral,
        spin: spin,
      );
    }
  }

  void _buildWillowRing() {
    final inner = (count * 0.35).round();
    final outer = count - inner;
    for (var i = 0; i < inner; i++) {
      final a = (i / math.max(1, inner)) * _hanabiTau;
      addPolar(
        dir: Offset(math.cos(a), math.sin(a)),
        speedR: 0.46,
        reach: 0.46,
        drag: 3.6,
        fallR: 0.15,
        low: 0.45,
        high: 0.55,
        sizeR: 0.03,
        baseColor: color,
        endColor: _hanabiWhite,
        shift: 0.6,
        twinkle: twinkleK,
        head: true,
        texture: HanabiTexture.glow,
      );
    }
    final gold = _mixColor(color, _hanabiGold, 0.7);
    for (var i = 0; i < outer; i++) {
      final p = sphere(i, outer, 0.4);
      addPolar(
        dir: Offset(p.x, p.y),
        speedR: 1,
        drag: 2.6,
        fallR: 0.9,
        low: 0.88,
        high: 0.99,
        sizeR: 0.013,
        speedJitterLow: 0.92,
        speedJitterHigh: 1.04,
        extraUpR: 0.2,
        trail: 0.35 + trailK * 0.9,
        segments: 4,
        baseColor: gold,
        endColor: _mixColor(gold, _hanabiEmber, 0.6),
        shift: 0.6,
        glitter: 0.2,
        twinkle: twinkleK,
        depth: p.depth,
      );
    }
  }

  void _buildMine() {
    final volleys = _clampInt((duration * 2.6).round(), 4, 8);
    final per = math.max(4, (count / volleys).round());
    for (var v = 0; v < volleys; v++) {
      final starDelay = (v / volleys) * duration * 0.48;
      final lifeV = math.min(0.9 + rng.next() * 0.5, duration * 0.6) *
          rng.range(0.8, 1);
      final volleyColor = _mixColor(color, _hanabiWhite, 0.18 * v);
      for (var i = 0; i < per; i++) {
        final lean =
            (v.isEven ? 1 : -1) * (0.12 + rng.next() * 0.2);
        final a = -math.pi / 2 +
            lean +
            ((i + 0.5) / per - 0.5) * 1.3 +
            (rng.next() - 0.5) * 0.12;
        add(
          x0: center.dx,
          y0: center.dy,
          vx: math.cos(a) * radius * rng.range(1.45, 1.9),
          vy: math.sin(a) * radius * rng.range(1.45, 1.9),
          drag: 1.7,
          fall: radius * 0.9,
          lifeSeconds: lifeV * rng.range(0.8, 1),
          size: radius * 0.02,
          baseColor: volleyColor,
          endColor: _mixColor(volleyColor, _hanabiWhite, 0.6),
          shift: 0.7,
          trail: 0.1 + trailK * 0.3,
          segments: 3,
          starDelay: starDelay,
          twinkle: twinkleK,
        );
      }
    }
  }
}

/// 由 seed 生成一份可 seek 的开花方案。
/// [count]/[radius]/[duration]/[trail]/[spread] override the catalog
/// preset (blueprint `burst()` patch); null keeps the preset value.
HanabiBurstPlan planHanabiBurst({
  required HanabiBurstPreset preset,
  required int seed,
  required Offset center,
  required Color color,
  required double unit,
  required double scale,
  double amount = 1,
  double birth = 0,
  double delay = 0,
  int? count,
  double? radius,
  double? duration,
  double? trail,
  double? spread,
}) {
  return _PlanBuilder(
    preset: preset,
    seed: seed,
    center: center,
    color: color,
    unit: unit,
    scale: scale,
    amount: amount,
    birth: birth,
    delay: delay,
    countOverride: count,
    radiusOverride: radius,
    durationOverride: duration,
    trailOverride: trail,
    spreadOverride: spread,
  ).build();
}

Offset _sparkPosition(HanabiSpark s, double tau) {
  final t = tau < 0 ? 0.0 : tau;
  final e = math.exp(-s.drag * t);
  final f = (1 - e) / s.drag;
  var x = s.x0 + s.vx * f;
  var y = s.y0 + s.vy * f + s.fall * (t - f);
  if (s.spiral > 0) {
    final r = s.spiral * (1 - math.exp(-3 * t));
    final a = s.phase + s.spin * t;
    x += r * math.cos(a);
    y += r * math.sin(a);
  }
  return Offset(x, y);
}

bool _isGlitter(HanabiSpark s, double tau) {
  if (s.glitter <= 0) return false;
  return _hash01((tau * 30).floor(), s.phase * 53) < s.glitter * 0.35;
}

/// 只含淡入 + smoothstep 熄灭的基础亮度；尾迹沿用它，不叠加 strobe/twinkle。
double _starBaseBrightness(HanabiSpark s, double tau) {
  if (tau < 0 || tau > s.life) return 0;
  final u = tau / s.life;
  var b = s.depth * _clamp01(tau / 0.035);
  if (u > 1 - s.fadeTail && s.fadeTail > 0) {
    final k = _clamp01((1 - u) / s.fadeTail);
    b *= k * k * (3 - 2 * k);
  }
  return _clamp01(b);
}

double _starBrightness(HanabiSpark s, double tau) {
  var b = _starBaseBrightness(s, tau);
  if (b <= 0) return 0;
  final u = tau / s.life;
  if (s.strobe > 0 && tau > s.strobeFrom) {
    b *= ((tau * s.strobe + s.phase) % 1) < 0.42 ? 1 : 0.05;
  }
  if (u > 0.5) {
    final n = _hash01((tau * 24).floor(), s.phase * 97);
    b *= 1 -
        s.twinkle * _clamp01((u - 0.5) / 0.2) * (n < 0.45 ? 0.85 : 0);
  }
  return _clamp01(b);
}

Color _starColor(HanabiSpark s, double tau) {
  final u = s.life <= 0 ? 0.0 : tau / s.life;
  var color = s.shift < 1
      ? _mixColor(s.color, s.endColor, (u - s.shift) / 0.1)
      : s.color;
  if (_isGlitter(s, tau)) color = _mixColor(color, _hanabiWhite, 0.75);
  return color;
}

double _starSize(HanabiSpark s, double tau) {
  final u = s.life <= 0 ? 0.0 : tau / s.life;
  final size = s.size * (1.0 - 0.45 * _clamp01(u));
  return _isGlitter(s, tau) ? size * 1.6 : size;
}

double _flashAlpha(double tau) {
  if (tau < 0 || tau > 0.32) return 0;
  final u = tau / 0.32;
  return _clamp01(tau / 0.035) * (1 - u) * (1 - u);
}

/// 把当前时刻的开花方案转成受全局预算约束的绘制原语。
List<HanabiDrawOp> drawHanabiBursts(
  List<HanabiBurstPlan> plans, {
  required double tSec,
  required int budget,
  required double resolution,
  bool detail = true,
}) {
  if (plans.isEmpty || budget <= 0) return <HanabiDrawOp>[];

  final drawScale = _clamp(resolution == 0 ? 1 : resolution, 0.5, 4);
  final active = <_ActiveStar>[];
  var flashDemand = 0;

  for (final plan in plans) {
    final flashTau = plan.flashAt == null ? -1.0 : tSec - plan.flashAt!;
    if (_flashAlpha(flashTau) > 0) flashDemand += 2;
    for (final star in plan.sparks) {
      _addActiveStar(active, star, tSec, detail);
    }
    for (final star in plan.starHeads) {
      _addActiveStar(active, star, tSec, detail);
    }
  }

  var starDemand = 0;
  for (final item in active) {
    starDemand += 1 + item.segments;
  }

  final keep = starDemand + flashDemand <= budget
      ? 2.0
      : math.max(0, (budget - flashDemand) * 0.97) /
          math.max(1, starDemand);

  final ops = <HanabiDrawOp>[];
  var used = 0;

  bool emit(HanabiDrawOp op) {
    if (used >= budget) return false;
    ops.add(op);
    used++;
    return true;
  }

  for (final plan in plans) {
    final flashTau = plan.flashAt == null ? -1.0 : tSec - plan.flashAt!;
    final alpha = _flashAlpha(flashTau);
    if (alpha <= 0) continue;
    final reference = plan.sparks.isNotEmpty
        ? plan.sparks.first
        : plan.starHeads.isNotEmpty
            ? plan.starHeads.first
            : null;
    if (reference == null) continue;
    final side = math.max(10.0, reference.size * 12 * drawScale);
    final rect = Rect.fromLTWH(
      reference.x0 - side / 2,
      reference.y0 - side / 2,
      side,
      side,
    );
    if (!emit(HanabiDrawOp(
      texture: HanabiTexture.glow,
      rect: rect,
      rotation: 0,
      alpha: alpha,
      tint: _mixColor(reference.color, _hanabiWhite, 0.7),
      additive: true,
    ))) {
      return ops;
    }
  }

  for (final item in active) {
    final star = item.star;
    if (keep < 2 && star.rank >= keep) continue;
    final tau = item.tau;
    final pos = item.position;
    final alpha = _starBrightness(star, tau);
    final trailBase = _starBaseBrightness(star, tau);
    if (alpha < 0.01 && trailBase < 0.01) continue;
    final side = math.max(1.2, _starSize(star, tau) * 3.4 * drawScale);
    if (!emit(HanabiDrawOp(
      texture: star.texture,
      rect: Rect.fromLTWH(pos.dx - side / 2, pos.dy - side / 2, side, side),
      rotation: star.phase,
      alpha: alpha,
      tint: _starColor(star, tau),
      additive: false,
    ))) {
      return ops;
    }

    if (star.trail <= 0 || item.segments <= 0) continue;
    final step = star.trail / item.segments;
    var prev = pos;
    for (var j = 1; j <= item.segments; j++) {
      final back = math.max(0.0, tau - step * j);
      if (back <= 0) break;
      final old = _sparkPosition(star, back);
      final dx = prev.dx - old.dx;
      final dy = prev.dy - old.dy;
      final length = math.sqrt(dx * dx + dy * dy);
      final fade = math.pow(1 - (j - 1) / item.segments, 1.3).toDouble();
      final trailAlpha = trailBase * fade * 0.95;
      final thickness = math.max(
        1.2,
        star.size * 0.75 * (1 - 0.45 * j / item.segments),
      );
      if (length >= 0.6 && trailAlpha >= 0.01) {
        final rect = Rect.fromLTWH(
          (prev.dx + old.dx) / 2 - thickness / 2,
          (prev.dy + old.dy) / 2 - (length + thickness * 0.5) / 2,
          thickness,
          length + thickness * 0.5,
        );
        if (!emit(HanabiDrawOp(
          texture: HanabiTexture.streak,
          rect: rect,
          rotation: math.atan2(dy, dx) + math.pi / 2,
          alpha: trailAlpha,
          tint: star.trailColor,
          additive: false,
        ))) {
          return ops;
        }
      }
      prev = old;
    }
  }

  return ops;
}

class _ActiveStar {
  const _ActiveStar(this.star, this.tau, this.position, this.segments);

  final HanabiSpark star;
  final double tau;
  final Offset position;
  final int segments;
}

void _addActiveStar(
  List<_ActiveStar> out,
  HanabiSpark star,
  double tSec,
  bool detail,
) {
  final tau = tSec - star.birth;
  if (tau < 0 || tau > star.life) return;
  final rawSegments = star.trailSegments;
  final segments = !detail && rawSegments > 0
      ? math.max(1, (rawSegments * 0.5).round())
      : rawSegments;
  out.add(_ActiveStar(star, tau, _sparkPosition(star, tau), segments));
}

double _wrap(double v, double span) => v - span * (v / span).floor();

double _parallaxY(
  double y0,
  double rise,
  double parallax,
  double drift,
  double height,
  double margin,
) {
  final span = height + 2 * margin;
  return _wrap(y0 + rise * parallax + drift + margin, span) - margin;
}

HanabiSpark _shiftSparkY(HanabiSpark s, double dy) => HanabiSpark(
      seed: s.seed,
      rank: s.rank,
      birth: s.birth,
      life: s.life,
      x0: s.x0,
      y0: s.y0 + dy,
      vx: s.vx,
      vy: s.vy,
      drag: s.drag,
      fall: s.fall,
      size: s.size,
      color: s.color,
      endColor: s.endColor,
      shift: s.shift,
      trailColor: s.trailColor,
      trail: s.trail,
      trailSegments: s.trailSegments,
      strobe: s.strobe,
      strobeFrom: s.strobeFrom,
      twinkle: s.twinkle,
      glitter: s.glitter,
      spiral: s.spiral,
      spin: s.spin,
      phase: s.phase,
      depth: s.depth,
      texture: s.texture,
      split: s.split,
    );

/// 环境层：星点 / 薄烟 / 火星 / 散景 / 远方烟花，均为确定性无状态求值。
List<HanabiDrawOp> hanabiAmbientOps({
  required double tSec,
  required Size size,
  required int seed,
  required double density,
  required double energy,
  required List<Color> palette,
}) {
  if (size.width <= 0 || size.height <= 0) return <HanabiDrawOp>[];
  final unit = math.min(size.width, size.height);
  final d = _clamp(density, 0, 2);
  final salt = (seed & 0xffff) + 0.37;
  final colors = palette.isEmpty ? <Color>[_hanabiWhite] : palette;
  final margin = unit * 0.36;
  final span = size.height + 2 * margin;
  final ops = <HanabiDrawOp>[];
  const maxOps = 1400;

  void push({
    required HanabiTexture texture,
    required double x,
    required double y,
    required double w,
    required double h,
    required double rotation,
    required double alpha,
    required Color tint,
    required bool additive,
  }) {
    if (ops.length >= maxOps || alpha <= 0.004 || w <= 0 || h <= 0) return;
    if (y < -h || y > size.height + h) return;
    ops.add(HanabiDrawOp(
      texture: texture,
      rect: Rect.fromLTWH(x - w / 2, y - h / 2, w, h),
      rotation: rotation,
      alpha: _clamp01(alpha),
      tint: tint,
      additive: additive,
    ));
  }

  Color sparkAt(int i) => colors[i % colors.length];

  final starCount = (110 * d).round();
  for (var i = 0; i < starCount; i++) {
    final bright = i % 12 == 0;
    final depth = _hash01(i * 5 + 1, salt);
    final parallax = _lerp(0.2, 0.42, depth);
    final x = size.width * _hash01(i * 5 + 2, salt);
    final y0 = span * _hash01(i * 5 + 3, salt);
    final y = _parallaxY(y0, tSec * unit * 0.01, parallax, 0, size.height, margin);
    final phase = _hash01(i * 5 + 4, salt) * _hanabiTau;
    final freq = _lerp(0.15, 0.85, _hash01(i * 5 + 5, salt));
    final twinkle = 0.55 + 0.45 * math.sin(tSec * freq * _hanabiTau + phase);
    final side = unit *
        (bright ? _lerp(0.012, 0.022, depth) : _lerp(0.002, 0.006, depth)) *
        (bright ? twinkle : 1);
    final alpha = bright ? 0.7 : _lerp(0.2, 0.75, depth);
    push(
      texture: bright ? HanabiTexture.star4 : HanabiTexture.dot,
      x: x,
      y: y,
      w: side,
      h: side,
      rotation: phase,
      alpha: alpha,
      tint: _mixColor(_hanabiWhite, sparkAt(i), bright ? 0.4 : 0.25),
      additive: false,
    );
  }

  final smokeCount = (5 * math.min(1.5, d)).round();
  for (var i = 0; i < smokeCount; i++) {
    final x0 = size.width * _hash01(i * 7 + 11, salt);
    final y0 = span * _hash01(i * 7 + 12, salt);
    final phase = _hash01(i * 7 + 13, salt) * _hanabiTau;
    final freq = _lerp(0.03, 0.07, _hash01(i * 7 + 14, salt));
    final sway = unit * _lerp(0.05, 0.13, _hash01(i * 7 + 15, salt));
    final x = x0 + math.sin(tSec * freq * _hanabiTau + phase) * sway;
    final y = _parallaxY(
      y0,
      tSec * unit * 0.01,
      0.3,
      -tSec * unit * 0.01,
      size.height,
      margin,
    );
    final side = unit * _lerp(0.6, 1.1, _hash01(i * 7 + 16, salt)) * 0.8;
    push(
      texture: HanabiTexture.glow,
      x: x,
      y: y,
      w: side,
      h: side,
      rotation: phase,
      alpha: _lerp(0.035, 0.07, _hash01(i * 7 + 17, salt)),
      tint: _mixColor(sparkAt(i), const Color(0xff9aa0b4), 0.6),
      additive: false,
    );
  }

  final emberCount = (40 * d).round();
  for (var i = 0; i < emberCount; i++) {
    final speed = unit * _lerp(0.05, 0.17, _hash01(i * 7 + 21, salt));
    final parallax = 1.25 + 0.1 * _hash01(i * 7 + 22, salt);
    final x0 = size.width * _hash01(i * 7 + 23, salt);
    final y0 = span * _hash01(i * 7 + 24, salt);
    final phase = _hash01(i * 7 + 25, salt) * _hanabiTau;
    final sway = unit * _lerp(0.008, 0.028, _hash01(i * 7 + 26, salt));
    final freq = _lerp(0.4, 1.3, _hash01(i * 7 + 27, salt));
    final flicker = _hash01((tSec * 14 + phase * 10).floor(), phase) < 0.25
        ? 0.35
        : 1.0;
    final y = _parallaxY(
      y0,
      tSec * unit * 0.01,
      parallax,
      -tSec * speed,
      size.height,
      margin,
    );
    final side = unit *
        _lerp(0.012, 0.028, _hash01(i * 7 + 28, salt)) *
        (0.8 + 0.4 * flicker);
    final fade = 0.35 + 0.65 * _clamp01(y / size.height);
    push(
      texture: HanabiTexture.glow,
      x: x0 + math.sin(tSec * freq * _hanabiTau + phase) * sway,
      y: y,
      w: side,
      h: side,
      rotation: phase,
      alpha: _lerp(0.55, 1, _hash01(i * 7 + 29, salt)) * flicker * fade,
      tint: _mixColor(_hanabiGold, sparkAt(i), 0.3),
      additive: false,
    );
  }

  final bokehCount = (6 * d).round();
  for (var i = 0; i < bokehCount; i++) {
    final speed = unit * _lerp(0.01, 0.03, _hash01(i * 7 + 31, salt));
    final x0 = size.width * _hash01(i * 7 + 32, salt);
    final y0 = span * _hash01(i * 7 + 33, salt);
    final phase = _hash01(i * 7 + 34, salt) * _hanabiTau;
    final y = _parallaxY(
      y0,
      tSec * unit * 0.01,
      1.45,
      -tSec * speed,
      size.height,
      margin,
    );
    final side = unit * _lerp(0.08, 0.18, _hash01(i * 7 + 35, salt));
    push(
      texture: HanabiTexture.glow,
      x: x0 + math.sin(tSec * _lerp(0.1, 0.3, _hash01(i * 7 + 36, salt)) *
              _hanabiTau +
          phase) *
          unit *
          0.02,
      y: y,
      w: side,
      h: side,
      rotation: 0,
      alpha: _lerp(0.06, 0.14, _hash01(i * 7 + 37, salt)) *
          (0.8 + 0.2 * math.sin(tSec * 0.5 + phase)),
      tint: sparkAt(i + 2),
      additive: false,
    );
  }

  final rate = energy < 0.33 ? 0.08 : energy < 0.66 ? 0.2 : 0.35;
  final distantMax = (240 * math.min(1.5, d)).round();
  final distantBudget = math.max(0, math.min(distantMax, maxOps - ops.length));
  if (distantBudget > 0 && rate > 0) {
    const kinds = <HanabiBurstPreset>[
      HanabiBurstPreset.kiku,
      HanabiBurstPreset.botan,
      HanabiBurstPreset.ring,
      HanabiBurstPreset.yanagi,
      HanabiBurstPreset.senrin,
      HanabiBurstPreset.kamuro,
      HanabiBurstPreset.strobe,
      HanabiBurstPreset.kiku,
      HanabiBurstPreset.botan,
    ];
    final last = math.min((tSec * rate).floor(), 63);
    final first = math.max(0, ((tSec - 2.6) * rate).floor() - 1);
    final distantPlans = <HanabiBurstPlan>[];
    for (var k = first; k <= last; k++) {
      double h(int i) => _hash01(k * 17 + i, salt);
      final at = (k + 0.1 + h(1) * 0.8) / rate;
      if (tSec < at || tSec > at + 2.6) continue;
      final preset = kinds[math.min(8, (h(2) * 9).floor())];
      final x = size.width * (0.06 + h(3) * 0.88);
      final y0 = span * h(4);
      final count = 26 + (h(5) * 20).floor();
      final radius = 0.045 + h(8) * 0.045;
      final spec = hanabiBurstCatalog[preset]!;
      final colorIndexes = <int>[
        (h(10) * colors.length).floor(),
        (h(11) * colors.length).floor(),
        (h(12) * colors.length).floor(),
      ].map((i) => i.clamp(0, colors.length - 1)).toList();
      final plan = planHanabiBurst(
        preset: preset,
        seed: seed ^ (k * 2654435761),
        center: Offset(x, y0),
        color: colors[colorIndexes[0]],
        unit: unit,
        scale: radius / spec.radius,
        amount: count / spec.count,
        birth: at,
      );
      final dy = _parallaxY(
        0,
        tSec * unit * 0.02,
        0.55,
        0,
        size.height,
        margin,
      ) - y0;
      distantPlans.add(HanabiBurstPlan(
        sparks: plan.sparks.map((s) => _shiftSparkY(s, dy)).toList(growable: false),
        starHeads: plan.starHeads
            .map((s) => _shiftSparkY(s, dy))
            .toList(growable: false),
        flashAt: plan.flashAt,
        kind: preset,
      ));
    }
    if (distantPlans.isNotEmpty) {
      final drawn = drawHanabiBursts(
        distantPlans,
        tSec: tSec,
        budget: distantBudget,
        resolution: 1,
        detail: false,
      );
      for (final op in drawn) {
        if (ops.length >= maxOps) break;
        ops.add(HanabiDrawOp(
          texture: op.texture,
          rect: op.rect,
          rotation: op.rotation,
          alpha: op.alpha * 0.6,
          tint: op.tint,
          additive: op.additive,
        ));
      }
    }
  }

  return ops;
}

/// 生成一张白色贴图；调用方负责缓存并在销毁时 dispose。
ui.Image buildHanabiTexture(HanabiTexture kind, double scale) {
  final s = _clamp(scale == 0 ? 1 : scale, 0.5, 4);
  int px(double base) => _clampInt((base * s).round(), 4, 1024);

  final w = switch (kind) {
    HanabiTexture.dot => px(32),
    HanabiTexture.glow => px(96),
    HanabiTexture.star4 => px(96),
    HanabiTexture.streak => px(16),
    HanabiTexture.ring => px(160),
    HanabiTexture.square => px(8),
    HanabiTexture.triangle => px(48),
    HanabiTexture.petal => px(32),
  };
  final h = switch (kind) {
    HanabiTexture.streak => px(128),
    HanabiTexture.petal => px(44),
    _ => w,
  };

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final rect = ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
  final white = Paint()..color = _hanabiWhite;
  final transparent = Color(0x00ffffff);

  switch (kind) {
    case HanabiTexture.dot:
      final r = w / 2;
      final edge = math.max(0.0, 1 - 2 / math.max(1, r));
      final shader = RadialGradient(
        center: Alignment.center,
        radius: 1,
        colors: <Color>[_hanabiWhite, _hanabiWhite, transparent],
        stops: <double>[0, edge, 1],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = shader);
      break;
    case HanabiTexture.glow:
      final shader = RadialGradient(
        center: Alignment.center,
        radius: 1,
        colors: <Color>[
          _hanabiWhite,
          const Color(0xf2ffffff),
          const Color(0x8cffffff),
          const Color(0x2effffff),
          const Color(0x0dffffff),
          transparent,
        ],
        stops: <double>[0, 0.1, 0.22, 0.42, 0.7, 1],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = shader);
      break;
    case HanabiTexture.star4:
      final c = w / 2;
      final r = w * 0.48;
      final core = RadialGradient(
        center: Alignment.center,
        radius: 0.5,
        colors: <Color>[const Color(0xe6ffffff), transparent],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = core);
      final pinch = r * 0.1;
      final path = Path()
        ..moveTo(c, c - r)
        ..quadraticBezierTo(c + pinch, c - pinch, c + r, c)
        ..quadraticBezierTo(c + pinch, c + pinch, c, c + r)
        ..quadraticBezierTo(c - pinch, c + pinch, c - r, c)
        ..quadraticBezierTo(c - pinch, c - pinch, c, c - r)
        ..close();
      canvas.drawPath(path, white);
      break;
    case HanabiTexture.streak:
      final vertical = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[_hanabiWhite, const Color(0x99ffffff), const Color(0x47ffffff)],
        stops: <double>[0, 0.6, 1],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..shader = vertical);
      final horizontal = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[transparent, const Color(0xd9ffffff), _hanabiWhite, const Color(0xd9ffffff), transparent],
        stops: <double>[0, 0.3, 0.5, 0.7, 1],
      ).createShader(rect);
      canvas.drawRect(rect, Paint()..blendMode = BlendMode.dstIn..shader = horizontal);
      break;
    case HanabiTexture.ring:
      final c = w / 2;
      final line = math.max(1.5, w * 0.05);
      canvas.drawCircle(
        ui.Offset(c, c),
        c - line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..color = _hanabiWhite,
      );
      break;
    case HanabiTexture.square:
      canvas.drawRect(rect, white);
      break;
    case HanabiTexture.triangle:
      final c = w / 2;
      final r = w * 0.48;
      final path = Path();
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + i * _hanabiTau / 3;
        final x = c + math.cos(a) * r;
        final y = c + math.sin(a) * r + r * 0.12;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, white);
      break;
    case HanabiTexture.petal:
      final cx = w / 2;
      final top = h * 0.06;
      final bottom = h * 0.96;
      final notch = h * 0.16;
      final path = Path()
        ..moveTo(cx, bottom)
        ..cubicTo(cx - 0.62 * w, 0.62 * h, cx - 0.5 * w, top, cx - 0.14 * w, top)
        ..lineTo(cx, top + notch)
        ..lineTo(cx + 0.14 * w, top)
        ..cubicTo(cx + 0.5 * w, top, cx + 0.62 * w, 0.62 * h, cx, bottom)
        ..close();
      canvas.drawPath(path, white);
      break;
  }

  final picture = recorder.endRecording();
  final image = picture.toImageSync(w, h);
  picture.dispose();
  return image;
}

/// 双池绘制：normal(srcOver) 先画，add(plus) 后画；不使用逐粒子 saveLayer。
///
/// 白色+alpha 贴图只提供形状；tint 通过 srcIn ColorFilter 作为最终颜色，
/// 避免 `Paint.color` 乘色把 tint 压暗；alpha 只走 Paint.color，不参与
/// ColorFilter 的颜色计算。rotation 在 translate/rotate 后的局部坐标系里生效。
void paintHanabiOps(Canvas canvas, List<HanabiDrawOp> ops, List<ui.Image> atlas) {
  paintHanabiOpsWithObserver(canvas, ops, atlas, null);
}

/// 与 [paintHanabiOps] 等价，但每绘制一项向 [observer] 汇报实际参数。
void paintHanabiOpsWithObserver(
  Canvas canvas,
  List<HanabiDrawOp> ops,
  List<ui.Image> atlas,
  HanabiPaintObserver? observer,
) {
  if (ops.isEmpty || atlas.isEmpty) return;
  for (final additive in <bool>[false, true]) {
    for (final op in ops) {
      if (op.additive != additive) continue;
      final index = op.texture.index;
      if (index < 0 || index >= atlas.length) continue;
      final image = atlas[index];
      final alpha = _clamp01(op.alpha);
      final mode = additive ? BlendMode.plus : BlendMode.srcOver;
      // srcIn uses only the filter color; alpha stays in Paint.color.
      final filter = ui.ColorFilter.mode(
        op.tint.withValues(alpha: 1),
        ui.BlendMode.srcIn,
      );
      final paintColor = const Color(0x00ffffff).withValues(alpha: alpha);
      final center = Offset(op.rect.center.dx, op.rect.center.dy);
      final w = op.rect.width;
      final h = op.rect.height;
      final dest = ui.Rect.fromLTWH(-w / 2, -h / 2, w, h);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(op.rotation);
      canvas.drawImageRect(
        image,
        ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        dest,
        Paint()
          ..blendMode = mode
          ..color = paintColor
          ..colorFilter = filter,
      );
      canvas.restore();
      observer?.call(HanabiPaintEvent(
        texture: op.texture,
        center: center,
        rotation: op.rotation,
        destRect: dest,
        paintColor: paintColor,
        tint: op.tint,
        colorFilter: filter,
        blendMode: mode,
        additive: additive,
      ));
    }
  }
}

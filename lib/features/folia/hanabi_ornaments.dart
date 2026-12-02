import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'hanabi_catalog.dart';
import 'hanabi_text_layout.dart' show HanabiPalette;

// 花火装饰独立子系统。蓝本只读依据：
//   mg/ornaments.ts:16-38（21 种 builder 注册表）、mg/ornamentKit.ts:82-255（调度）
//   mg/ornamentShapes.ts:21-630（ring/spokes/orbit/brackets/dashCircle/squares/rays/stamp/halftone）
//   mg/ornamentLines.ts:79-352（zigzag/wave/underline/dotsLine）
//   mg/ornamentParticles.ts:26-584（sparkle/cross/confetti/petals/shards/streaks/chevrons/glints）
//
// 坐标约定：unit 空间——原点在视口中心，1 unit = 视口短边。调用方 paint 前
// 先把 canvas 缩放使 1 unit = 视口短边（canvas.scale(unit, unit)），并把原
// 点移到视口中心；本文件所有几何都在该 unit 空间求值，不依赖像素尺寸。
// x/y 是落点中心，w/h 是落点半宽半高（蓝本 kit 的 site.w/site.h），size
// 是参考尺寸 = 字号中位数 × spec.scale（kit.size）。
//
// 生命周期（蓝本 ornamentKit.ts）：一件装饰只属于一镜（profile 的
// ornaments），start = enterAt + delay，end = exitAt + exitDuration；
// tSec 是局部时间（time - start），tAbs 是绝对歌曲时间（连续相位用），
// exitX 是退场进度 0..1。plan 时已按生命周期过滤并把 color 预乘了
// (1 - exitX)，painters 里 tSec 只作入场/触发包络。

const double _tau = math.pi * 2;

/// 21 种 builder 名，顺序与蓝本 `ornaments.ts:16-38` 的注册表一致。
const List<String> hanabiOrnamentKinds = <String>[
  'ring',
  'spokes',
  'sparkle',
  'orbit',
  'chevrons',
  'brackets',
  'cross',
  'zigzag',
  'wave',
  'halftone',
  'confetti',
  'shards',
  'dashCircle',
  'squares',
  'streaks',
  'petals',
  'stamp',
  'rays',
  'underline',
  'dotsLine',
  'glints',
];

/// 蓝本 kind 名（kebab-case，如 'dash-circle'）→ 内部 kind 名。
String hanabiNormalizeOrnamentKind(String kind) => switch (kind) {
      'dash-circle' => 'dashCircle',
      'dots-line' => 'dotsLine',
      _ => kind,
    };

/// 单个装饰绘制项（蓝本 ornamentKit.ts 的 Site + OrnamentSpec 的合体）。
/// 直接构造时只填 kind/x/y/tSec/seed/size/color 即可，其余取默认值
/// （start 0、exitAt +∞、tAbs = tSec、exitX 0），与旧调用兼容。
@immutable
class HanabiOrnament {
  const HanabiOrnament({
    required this.kind,
    required this.x,
    required this.y,
    required this.tSec,
    required this.seed,
    required this.size,
    required this.color,
    this.w = 0.1,
    this.h = 0.1,
    this.placement = 'behind',
    this.layer = 'back',
    this.start = 0,
    this.exitAt = double.infinity,
    this.exitDuration = 0.5,
    double? tAbs,
    this.lastSung = double.negativeInfinity,
    this.exitX = 0,
    this.count = 1,
    this.glyph = -1,
    this.vertical = false,
    this.density = 0.6,
  }) : tAbs = tAbs ?? tSec;

  final String kind;

  /// 落点中心（unit 空间，原点屏中心）。
  final double x;
  final double y;

  /// 落点半宽半高（unit 空间；behind/around 为字组包络半宽半高）。
  final double w;
  final double h;

  final String placement;
  final String layer;

  /// 入场时刻（enterAt + delay，绝对时间）。
  final double start;

  /// 退场开始（绝对时间）与退场时长。
  final double exitAt;
  final double exitDuration;

  /// 局部时间（time - start）：入场/触发包络用。
  final double tSec;

  /// 绝对歌曲时间：连续相位（旋转/sin/beat）用。
  final double tAbs;

  /// ≤ tAbs 的最近被唱字时刻（无则 -∞）：rays 的 tick 等用。
  final double lastSung;

  /// 退场进度 0..1（调用方/plan 时算好）。
  final double exitX;

  /// kit.count(base, min) 的结果：该件的元素个数。
  final int count;

  final int seed;
  final double size;
  final Color color;

  /// 'glyphs' 落点跟随的字下标，-1 为静态点。
  final int glyph;

  final bool vertical;
  final double density;

  @override
  bool operator ==(Object other) =>
      other is HanabiOrnament &&
      other.kind == kind &&
      other.x == x &&
      other.y == y &&
      other.w == w &&
      other.h == h &&
      other.placement == placement &&
      other.layer == layer &&
      other.start == start &&
      other.exitAt == exitAt &&
      other.exitDuration == exitDuration &&
      other.tSec == tSec &&
      other.tAbs == tAbs &&
      other.lastSung == lastSung &&
      other.exitX == exitX &&
      other.count == count &&
      other.seed == seed &&
      other.size == size &&
      other.color.toARGB32() == color.toARGB32() &&
      other.glyph == glyph &&
      other.vertical == vertical &&
      other.density == density;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        kind,
        x,
        y,
        w,
        h,
        placement,
        layer,
        start,
        exitAt,
        exitDuration,
        tSec,
        tAbs,
        lastSung,
        exitX,
        count,
        seed,
        size,
        color.toARGB32(),
        glyph,
        vertical,
        density,
      ]);
}

/// 一镜的字组包围盒（unit 空间，原点屏中心）：cx/cy 为中心，hw/hh 为半宽半高。
typedef HanabiGlyphBounds = ({
  double cx,
  double cy,
  double hw,
  double hh,
});

/// 一个非空白字（unit 空间坐标 + 字号 + 被唱时刻）：'glyphs' 落点用。
typedef HanabiGlyphSite = ({
  double x,
  double y,
  double size,
  double sungAt,
});

// ── 纯数学（对齐蓝本 mgMath.ts:5-48） ─────────────────────────────────────
double _clamp01(double v) => v <= 0 ? 0 : v >= 1 ? 1 : v;
double _lerp(double a, double b, double t) => a + (b - a) * t;
double _fract(double v) => v - v.floor();
double _wrap(double v, double span) => span <= 0 ? 0 : v - span * (v / span).floor();
double _easeOutCubic(double t) {
  final x = 1 - _clamp01(t);
  return 1 - x * x * x;
}

double _easeInCubic(double t) {
  final x = _clamp01(t);
  return x * x * x;
}

double _easeOutExpo(double t) {
  final x = _clamp01(t);
  return x >= 1 ? 1 : 1 - math.pow(2, -10 * x).toDouble();
}

double _easeOutBack(double t, [double s = 1.70158]) {
  final x = _clamp01(t) - 1;
  return 1 + x * x * ((s + 1) * x + s);
}

// 蓝本 mgMath.ts:32 easeInBack。
double _easeInBack(double t, [double s = 1.70158]) {
  final x = _clamp01(t);
  return x * x * ((s + 1) * x - s);
}

/// 蓝本 ornamentKit.ts 的 exit(time, stagger)：退场进度 0..1。
double _exitX(HanabiOrnament o, double stagger) => _clamp01(
      (o.tAbs - o.exitAt - stagger) / math.max(0.05, o.exitDuration - stagger),
    );

double _spring(double sec, [double freq = 2.6, double decay = 7]) =>
    sec <= 0 ? 0 : 1 - math.exp(-decay * sec) * math.cos(_tau * freq * sec);

double _beatSteps(double beats, [double snap = 0.35]) {
  final whole = beats.floor().toDouble();
  return whole + _easeOutBack(_fract(beats) / snap, 2.2);
}

double _hash01(double n, [double salt = 0]) =>
    _fract(math.sin(n * 127.1 + salt * 311.7) * 43758.5453123);

int _hashString(String key) {
  var h = 0x811c9dc5;
  for (var i = 0; i < key.length; i++) {
    h ^= key.codeUnitAt(i);
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

/// mulberry32，与蓝本 `hashString`+`createRng` 的确定性语义一致：同一 seed 永远同一序列。
class _Rng {
  _Rng(this._seed);
  int _seed;
  double next() {
    _seed = (_seed + 0x6d2b79f5) & 0xffffffff;
    var t = _seed;
    t = ((t ^ (t >> 15)) * (t | 1)) & 0xffffffff;
    t ^= (t + ((t ^ (t >> 7)) * (t | 61))) & 0xffffffff;
    return ((t ^ (t >> 14)) & 0xffffffff) / 4294967296;
  }
  int nextInt(int max) => max <= 0 ? 0 : (next() * max).floor();
}

// ── 调度（对齐 ornamentKit.ts:87 / 126-139 / 142-178） ─────────────────────
// 每种 kind 的 (baseCount, minCount)，供 kit.count(base, min) 用；
// spokes 的 base 按 placement 分大小件（ornamentShapes.ts: big ? 28 : 10）。
const Map<String, List<dynamic>> _kSchedule = <String, List<dynamic>>{
  'ring': <dynamic>[2.4, 1],
  'spokes': <dynamic>[10, 6],
  'sparkle': <dynamic>[14, 3],
  'orbit': <dynamic>[4, 2],
  'chevrons': <dynamic>[4, 2],
  'brackets': <dynamic>[4, 1],
  'cross': <dynamic>[12, 4],
  'zigzag': <dynamic>[2, 1],
  'wave': <dynamic>[2.4, 2],
  'halftone': <dynamic>[2, 1],
  'confetti': <dynamic>[26, 8],
  'shards': <dynamic>[18, 5],
  'dashCircle': <dynamic>[2, 1],
  'squares': <dynamic>[3.2, 2],
  'streaks': <dynamic>[20, 6],
  'petals': <dynamic>[16, 5],
  'stamp': <dynamic>[1, 1],
  'rays': <dynamic>[12, 6],
  'underline': <dynamic>[4, 1],
  'dotsLine': <dynamic>[48, 8],
  'glints': <dynamic>[16, 4],
};

/// 落点的「大件」半径（蓝本 ornamentShapes.ts:13 `siteRadius`）。
double _siteRadius(String placement, double w, double h, double fallback) {
  switch (placement) {
    case 'behind':
      return math.sqrt(w * w + h * h) * 0.8;
    case 'around':
      return math.sqrt(w * w + h * h) * 0.95;
    case 'screen':
      return math.min(w, h) * 0.75;
    default:
      return math.max(w, fallback) * 1.3;
  }
}

/// 取色（蓝本 ornamentKit.ts:131-140 `color(i)`）。
Color _ornamentColor(String name, HanabiPalette palette, int i) {
  List<Color> pick(List<Color> list, Color fallback) =>
      list.isEmpty ? <Color>[fallback] : list;
  switch (name) {
    case 'spark':
      final sparks = pick(palette.sparks, palette.accent);
      return sparks[i % sparks.length];
    case 'block':
      final blocks = pick(palette.blocks, palette.accent);
      return blocks[i % blocks.length];
    case 'paper':
      return palette.paper;
    case 'glow':
      return palette.glow;
    default:
      return palette.accent;
  }
}

/// 为一镜生成装饰项（蓝本 ornamentKit.ts + ornaments.ts:42）。
///
/// 只规划本镜 profile 的 ornaments（每种一件，不再每帧全量 21 种）；
/// 每件带落点（字组包络/字/屏角/行首行尾）、入场（enterAt + delay）与
/// 退场（exitAt/exitDuration），以及 kit.count 的元素个数。amount=0
/// 返回空；factor ≤ 0 的规约跳过。tSec 是绝对歌曲时间；返回的项已按
/// 生命周期过滤（未入场/已退场的不在内），color 已预乘 (1 - exitX)。
List<HanabiOrnament> planHanabiOrnaments({
  required int seed,
  required double tSec,
  required Size size,
  required double amount,
  required HanabiPalette palette,
  required List<HanabiOrnamentSpecData> specs,
  required double enterAt,
  required double exitAt,
  required double exitDuration,
  required HanabiGlyphBounds bounds,
  required List<HanabiGlyphSite> glyphs,
  required bool vertical,
}) {
  final items = <HanabiOrnament>[];
  if (amount <= 0 || specs.isEmpty) return items;
  if (size.width <= 0 || size.height <= 0) return items;
  final unit = math.min(size.width, size.height);

  // kit.ts: base = 字号中位数（已乘 spec.scale 的是 size）；无字时退回蓝本下限。
  final sizes = glyphs.map((g) => g.size).toList()..sort();
  final base = sizes.isEmpty
      ? math.max(0.06, math.min(bounds.hw, bounds.hh) * 0.8)
      : sizes[sizes.length ~/ 2];
  // 最近被唱到的字（rays 的 tick 用）。
  var lastSung = double.negativeInfinity;
  for (final g in glyphs) {
    if (g.sungAt <= tSec && g.sungAt > lastSung) lastSung = g.sungAt;
  }
  final pad = base * 0.35;

  // 落点（蓝本 ornamentKit.ts:142-178 `sites`）。mode 只有 'around' 的
  // hollow 与 'glyphs' 的上限有别；此处 single 模式，glyphs 上限 3。
  List<({double x, double y, double w, double h, double start, int glyph})>
  sitesFor(HanabiOrnamentSpecData spec) {
    final start = enterAt + spec.delay;
    switch (spec.placement) {
      case 'behind':
        return [
          (x: bounds.cx, y: bounds.cy, w: bounds.hw, h: bounds.hh, start: start, glyph: -1),
        ];
      case 'around':
        return [
          (x: bounds.cx, y: bounds.cy, w: bounds.hw + pad, h: bounds.hh + pad, start: start, glyph: -1),
        ];
      case 'corners':
        return [
          for (var k = 0; k < 4; k++)
            (
              x: bounds.cx + (k % 2 == 0 ? -1 : 1) * (bounds.hw + pad * 0.6),
              y: bounds.cy + (k < 2 ? -1 : 1) * (bounds.hh + pad * 0.6),
              w: base * 0.6,
              h: base * 0.6,
              start: start + k * 0.07,
              glyph: -1,
            ),
        ];
      case 'line-start':
        return [
          vertical
              ? (x: bounds.cx, y: bounds.cy - bounds.hh - pad, w: base * 0.7, h: base * 0.7, start: start, glyph: -1)
              : (x: bounds.cx - bounds.hw - pad, y: bounds.cy, w: base * 0.7, h: base * 0.7, start: start, glyph: -1),
        ];
      case 'line-end':
        return [
          vertical
              ? (x: bounds.cx, y: bounds.cy + bounds.hh + pad, w: base * 0.7, h: base * 0.7, start: start, glyph: -1)
              : (x: bounds.cx + bounds.hw + pad, y: bounds.cy, w: base * 0.7, h: base * 0.7, start: start, glyph: -1),
        ];
      case 'screen':
        return [
          (x: 0, y: 0, w: size.width / unit * 0.55, h: size.height / unit * 0.55, start: start, glyph: -1),
        ];
      case 'glyphs':
      default:
        if (glyphs.isEmpty) {
          return [
            (x: bounds.cx, y: bounds.cy, w: bounds.hw, h: bounds.hh, start: start, glyph: -1),
          ];
        }
        const limit = 3;
        final n = math.max(1, math.min(glyphs.length, limit));
        return [
          for (var i = 0; i < n; i++)
            () {
              final gi = ((i + 0.5) * glyphs.length ~/ n);
              final g = glyphs[gi];
              return (
                x: g.x,
                y: g.y,
                w: g.size * 0.55,
                h: g.size * 0.55,
                start: math.max(start, g.sungAt),
                glyph: gi,
              );
            }(),
        ];
    }
  }

  for (var si = 0; si < specs.length; si++) {
    final spec = specs[si];
    final kind = hanabiNormalizeOrnamentKind(spec.kind);
    final schedule = _kSchedule[kind];
    if (schedule == null) continue;
    // kit.ts:126: factor = amount × (0.35 + 0.9 × clamp01(density))。
    final factor = amount * (0.35 + 0.9 * _clamp01(spec.density));
    if (factor <= 0) continue;
    // spokes 大件（behind/around/screen）base 28，小件 10；streaks 屏上 30。
    final baseCount = kind == 'spokes' &&
            (spec.placement == 'behind' ||
                spec.placement == 'around' ||
                spec.placement == 'screen')
        ? 28.0
        : kind == 'streaks' && spec.placement == 'screen'
            ? 30.0
            : (schedule[0] as num).toDouble();
    final minCount = (schedule[1] as num).toInt();
    final count = math.max(minCount, (baseCount * factor).round());
    final color = _ornamentColor(spec.color, palette, si);
    final itemSize = base * math.max(0.1, spec.scale);
    for (final site in sitesFor(spec)) {
      final local = tSec - site.start;
      if (local < 0) continue;
      // oneShot 扇形只在入场后 1.2s 内可见（ornamentShapes.ts: rays）。
      if (kind == 'rays' && spec.placement == 'glyphs' && local > 1.2) continue;
      // kit.ts: exit(time, stagger)；单件 stagger 0。
      final exitX = _clamp01(
        (tSec - exitAt) / math.max(0.05, exitDuration),
      );
      if (exitX >= 1) continue;
      items.add(
        HanabiOrnament(
          kind: kind,
          x: site.x,
          y: site.y,
          w: site.w,
          h: site.h,
          placement: spec.placement,
          layer: spec.layer,
          start: site.start,
          exitAt: exitAt,
          exitDuration: exitDuration,
          tSec: local,
          tAbs: tSec,
          lastSung: lastSung,
          exitX: exitX,
          count: count,
          seed: _hashString('$seed:ornament:${spec.kind}:${spec.placement}:$si'),
          size: itemSize,
          color: _alpha(color, 1 - exitX),
          glyph: site.glyph,
          vertical: vertical,
          density: spec.density,
        ),
      );
    }
  }
  return items;
}

// ── 绘制基元 ──────────────────────────────────────────────────────────────
Color _alpha(Color c, double a) => c.withValues(alpha: _clamp01(c.a * _clamp01(a)));

ui.Paint _stroke(Color c, double w, {ui.StrokeCap cap = ui.StrokeCap.butt, ui.StrokeJoin join = ui.StrokeJoin.miter}) =>
    ui.Paint()
      ..color = c
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = w < 0.0001 ? 0.0001 : w
      ..strokeCap = cap
      ..strokeJoin = join;

ui.Paint _fill(Color c) => ui.Paint()..color = c..style = ui.PaintingStyle.fill;

void _circle(ui.Canvas c, double x, double y, double r, ui.Paint p) {
  if (r <= 0) return;
  c.drawCircle(ui.Offset(x, y), r, p);
}

void _ellipse(ui.Canvas c, double x, double y, double rx, double ry, double rot, ui.Paint p) {
  if (rx <= 0 || ry <= 0) return;
  c.save();
  c.translate(x, y);
  c.rotate(rot);
  c.drawOval(ui.Rect.fromLTWH(-rx, -ry, rx * 2, ry * 2), p);
  c.restore();
}

void _star4(ui.Canvas c, double x, double y, double r, double rot, ui.Paint p) {
  if (r <= 0) return;
  final path = ui.Path();
  for (var k = 0; k < 8; k++) {
    final a = rot - math.pi / 2 + k * math.pi / 4;
    final rad = k.isEven ? r : r * 0.22;
    final px = x + math.cos(a) * rad;
    final py = y + math.sin(a) * rad;
    if (k == 0) {
      path.moveTo(px, py);
    } else {
      path.lineTo(px, py);
    }
  }
  path.close();
  c.drawPath(path, p);
}

void _triangle(ui.Canvas c, double x, double y, double w, double h, double rot, ui.Paint p) {
  c.save();
  c.translate(x, y);
  c.rotate(rot);
  final path = ui.Path()
    ..moveTo(0, -h * 0.6)
    ..lineTo(w * 0.5, h * 0.4)
    ..lineTo(-w * 0.5, h * 0.4)
    ..close();
  c.drawPath(path, p);
  c.restore();
}

/// ornamentParticles.ts:461-471: 方框周长参数化，u∈[0,1) 从左上角顺时针。
({double x, double y}) _aroundBox(double u, double hw, double hh) {
  final perimeter = 4 * (hw + hh);
  if (perimeter <= 0) return (x: 0, y: 0);
  var d = _fract(u) * perimeter;
  if (d < 2 * hw) return (x: -hw + d, y: -hh);
  d -= 2 * hw;
  if (d < 2 * hh) return (x: hw, y: -hh + d);
  d -= 2 * hh;
  if (d < 2 * hw) return (x: hw - d, y: hh);
  d -= 2 * hw;
  return (x: -hw, y: hh - d);
}

// ── 21 种绘制（逐类贴蓝本形状与逐帧动画） ──────────────────────────────────
void _ring(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final time = o.tAbs;
  final oneShot = o.placement == 'glyphs';
  final line = s * 0.055;
  // ornamentShapes.ts:23：layers = oneShot ? 1 : min(3, count(2.4, 1))。
  final layers = oneShot ? 1 : math.min(3, o.count);
  // 半径：siteRadius(placement, site, size*0.5)，oneShot 再 ×1.3。
  final radius = _siteRadius(o.placement, o.w, o.h, s * 0.5) * (oneShot ? 1.3 : 1);
  for (var j = 0; j < layers; j++) {
    final local = t - j * 0.09;
    if (local < 0) continue;
    final x = _exitX(o, j * 0.05);
    if (x >= 1) continue;
    double scale;
    double alpha;
    if (oneShot) {
      final k = _clamp01(local / 0.8);
      scale = 0.3 + 1.1 * _easeOutExpo(k);
      alpha = math.pow(1 - k, 1.5).toDouble();
    } else {
      scale = _lerp(0.2, 1, _easeOutBack(local / 0.55, 2.4)) *
          (1 + 0.025 * math.sin(_tau * (time * 0.5 + j / 3)));
      alpha = _clamp01(local / 0.08);
      // 退场几何：scale 收；alpha 的 (1-x) 已由 plan 时 color 预乘承担，不再重复。
      scale *= 1 - _easeInBack(x, 2);
    }
    if (alpha <= 0.005 || scale <= 0.001) continue;
    _circle(c, o.x, o.y, radius * (1 + 0.14 * j) * scale,
        _stroke(_alpha(o.color, alpha), line * (j == 0 ? 1.6 : 0.8)));
  }
  // 脉冲圈（非 oneShot）：ornamentShapes.ts:71-78。
  if (!oneShot && t > 0.6) {
    final q = _fract((t - 0.6) / 1.8);
    final x = _exitX(o, 0);
    if (x < 1) {
      final pulseScale = 1 + 0.55 * _easeOutCubic(q);
      final a = 0.55 * (1 - q) * (1 - q);
      _circle(c, o.x, o.y, radius * pulseScale, _stroke(_alpha(o.color, a), line * 0.6));
    }
  }
}

void _spokes(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final time = o.tAbs;
  final oneShot = o.placement == 'glyphs';
  final big = o.placement == 'behind' || o.placement == 'around' || o.placement == 'screen';
  // ornamentShapes.ts: n = oneShot ? 8 : count(big ? 28 : 10, 6)。
  final n = oneShot ? 8 : o.count;
  final beat = (time * 12).floor().toDouble();
  final x = o.exitX;
  if (x >= 1) return;
  final pad = s * 0.45;
  for (var i = 0; i < n; i++) {
    final angle = _tau * i / n + (rng.next() - 0.5) * (_tau / n) * 0.7;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    // 大件：内缘贴着字组的椭圆包络；小件：site.w × 1.1。
    final inner = big
        ? 1 / math.sqrt(math.pow(cos / (o.w + pad), 2) + math.pow(sin / (o.h + pad), 2))
        : o.w * 1.1;
    final length = s * (oneShot ? 0.5 + rng.next() * 0.5 : 0.7 + rng.next() * 1.7);
    final thick = s * (0.035 + rng.next() * 0.05);
    final delay = (i % 6) * 0.015;
    final salt = i.toDouble();
    final local = t - delay;
    if (local < 0) continue;
    final grow = _easeOutExpo(local / 0.25);
    final jitter = 0.72 + 0.45 * _hash01(beat, salt);
    var len = length * grow * jitter * (1 - x);
    var push = s * 2.5 * _easeInCubic(x);
    var alpha = 0.55 + 0.45 * _hash01(beat + 7, salt);
    if (oneShot) {
      final k = _clamp01((local - 0.3) / 0.35);
      push += s * 0.8 * _easeOutCubic(k);
      len *= 1 - k;
      alpha *= 1 - k;
    }
    if (len <= 0 || alpha <= 0.01) continue;
    final start = inner + push;
    final p = _stroke(_alpha(o.color, alpha), thick * (1 - x * 0.5), cap: ui.StrokeCap.round);
    final path = ui.Path()
      ..moveTo(o.x + cos * start, o.y + sin * start)
      ..lineTo(o.x + cos * (start + len), o.y + sin * (start + len));
    c.drawPath(path, p);
    // 亮头：streak 纹理亮端
    _circle(c, o.x + cos * (start + len), o.y + sin * (start + len), thick * 0.9, _fill(_alpha(o.color, alpha * 0.8)));
  }
}

void _orbit(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final time = o.tAbs;
  const tilt = -0.18;
  // ornamentShapes.ts: big 时 rx/ry 围住字组包络，小件按包络放大。
  final big = o.placement == 'behind' || o.placement == 'around' || o.placement == 'screen';
  final rx = big ? o.w + s * 0.5 : o.w * 1.5;
  final ry = big ? o.h + s * 0.6 : o.h * 0.8;
  final trains = big ? math.max(2, math.min(6, o.count)) : 2;
  final cars = big ? 5 : 3;
  final cosT = math.cos(tilt);
  final sinT = math.sin(tilt);
  const omegas = <double>[0.55, -0.85];
  const reaches = <double>[1, 1.2];
  for (var r = 0; r < 2; r++) {
    final omega = omegas[r];
    final reach = reaches[r];
    final ringTrains = r == 0 ? trains : math.max(1, trains - 1);
    final local = t - r * 0.12;
    if (local < 0) continue;
    final x = _exitX(o, 0);
    if (x >= 1) continue;
    // 轨道椭圆：scale 含 easeOutBack 入场与退场外扩。
    final pathScale = math.max(
      0.001,
      _easeOutBack(local / 0.5, 1.8) * (1 + 1.2 * _easeInCubic(x)),
    );
    c.save();
    c.translate(o.x, o.y);
    c.rotate(tilt);
    _ellipse(
      c,
      0,
      0,
      rx * reach * pathScale,
      ry * reach * pathScale,
      0,
      _stroke(_alpha(o.color, 0.3 * _clamp01(local / 0.1)), s * 0.02),
    );
    c.restore();
    for (var train = 0; train < ringTrains; train++) {
      for (var car = 0; car < cars; car++) {
        final leader = car == 0;
        final delay = train * 0.06 + car * 0.03 + r * 0.12;
        final l = t - delay;
        if (l < 0) continue;
        final dotX = _exitX(o, ((train * cars + car) % 8) * 0.02);
        if (dotX >= 1) continue;
        final dotReach = _spring(l, 1.6, 5.5) * (1 + 1.2 * _easeInCubic(dotX));
        final theta = _tau * train / ringTrains + r * 0.5 -
            (omega >= 0 ? 1 : -1) * car * 0.11 +
            omega * time -
            (omega >= 0 ? 1 : -1) * 2.2 * (1 - _easeOutCubic(l / 0.9));
        final ox = math.cos(theta) * rx * reach * dotReach;
        final oy = math.sin(theta) * ry * reach * dotReach;
        final px = o.x + ox * cosT - oy * sinT;
        final py = o.y + ox * sinT + oy * cosT;
        final near = 0.5 + 0.5 * math.sin(theta);
        final sz = s * (leader ? 0.34 : 0.14 * (1 - car / (cars + 1))) * (0.65 + 0.35 * near);
        final paint = _fill(_alpha(o.color, _clamp01(l / 0.05) * (0.45 + 0.55 * near)));
        if (leader) {
          _star4(c, px, py, sz * 0.5, theta, paint);
        } else {
          _circle(c, px, py, sz * 0.5, paint);
        }
      }
    }
  }
}

void _brackets(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final time = o.tAbs;
  final thick = s * 0.08;
  final pad = s * 0.4;
  // ornamentShapes.ts: rw = hw + pad，rh = hh + pad*0.7；screen 用画面比例。
  final rw = o.placement == 'screen' ? o.w * (0.42 / 0.55) : o.w + pad;
  final rh = o.placement == 'screen' ? o.h * (0.38 / 0.55) : o.h + pad * 0.7;
  // chosen：behind/around 只画 TL+BR 两角（「」），line-start 只 TL，line-end 只 BR。
  final List<int> chosen;
  switch (o.placement) {
    case 'behind':
    case 'around':
      chosen = const [0, 2];
    case 'line-start':
      chosen = const [0];
    case 'line-end':
      chosen = const [2];
    default:
      chosen = const [0, 1, 2, 3];
  }
  const corners = <double>[-1, -1, 1, -1, 1, 1, -1, 1];
  double armA;
  double armB;
  if (o.placement == 'behind' ||
      o.placement == 'around' ||
      o.placement == 'line-start' ||
      o.placement == 'line-end') {
    // 「」：横臂短、竖臂长（竖排时反过来）。
    armA = o.vertical ? rw * 1.2 : s * 0.55;
    armB = o.vertical ? s * 0.55 : rh * 1.2;
  } else {
    armA = math.min(rw * 0.35, s * 0.9);
    armB = armA;
  }
  final beat = math.exp(-(time - o.lastSung) / 0.12);
  for (var k = 0; k < chosen.length; k++) {
    final ci = chosen[k];
    final local = t - k * 0.06;
    if (local < 0) continue;
    final x = _exitX(o, k * 0.04);
    if (x >= 1) continue;
    var off = (1 - _easeOutBack(local / 0.45, 2.6)) * s * 1.4;
    off += s * 0.06 * math.sin(_tau * time * 0.7) - s * 0.15 * beat;
    off += _easeInCubic(x) * s * 2;
    final flick = local < 0.12 ? ((local * 40).floor() % 2 == 0 ? 1.0 : 0.25) : 1.0;
    final sx = corners[ci * 2];
    final sy = corners[ci * 2 + 1];
    final cx = o.x + sx * (rw + off);
    final cy = o.y + sy * (rh + off);
    // 四角件时奇数角交换臂长（旋转后的方向）。
    final swap = k % 2 == 1 && chosen.length == 4;
    final armH = swap ? armB : armA;
    final armV = swap ? armA : armB;
    final path = ui.Path()
      ..moveTo(cx - sx * armH, cy)
      ..lineTo(cx, cy)
      ..lineTo(cx, cy - sy * armV);
    c.drawPath(path, _stroke(_alpha(o.color, flick), thick, cap: ui.StrokeCap.square));
  }
}

void _dashCircle(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final time = o.tAbs;
  final oneShot = o.placement == 'glyphs';
  final line = s * 0.05;
  // ornamentShapes.ts: r1 = oneShot ? site.w*1.35 : siteRadius(placement, site, size*0.6)*1.05。
  final r1 = oneShot ? o.w * 1.35 : _siteRadius(o.placement, o.w, o.h, s * 0.6) * 1.05;
  final r2 = r1 * 0.84;
  final dashes = r1 > s * 2 ? 36 : 18;
  final x = _exitX(o, 0);
  // 贴字时只陪着这个字转一会儿（1.4 秒后淡出）。
  final fadeOut = oneShot ? _clamp01((t - 1) / 0.4) : 0;
  if (t < 0 || x >= 1 || fadeOut >= 1) return;
  final scale = _lerp(0.55, 1, _easeOutBack(t / 0.5, 2)) * (1 + 0.3 * _easeInCubic(x));
  final spinIn = (1 - _easeOutCubic(t / 0.9)) * math.pi * 1.2;
  final alpha = _clamp01(t / 0.1) * (1 - fadeOut);
  final outerRot = 0.35 * time + spinIn + x * x * 3;
  final innerRot = -_beatSteps(t / 0.5) * (math.pi / 18) - spinIn;
  c.save();
  c.translate(o.x, o.y);
  c.rotate(outerRot);
  c.scale(scale, scale);
  for (var k = 0; k < dashes; k++) {
    final a0 = _tau * k / dashes;
    final a1 = a0 + (_tau / dashes) * 0.55;
    c.drawArc(ui.Rect.fromCircle(center: ui.Offset.zero, radius: r1), a0, a1 - a0, false,
        _stroke(_alpha(o.color, alpha), line, cap: ui.StrokeCap.round));
  }
  c.restore();
  c.save();
  c.translate(o.x, o.y);
  c.rotate(innerRot);
  c.scale(scale, scale);
  for (var k = 0; k < dashes * 2; k++) {
    final a = _tau * k / (dashes * 2);
    _circle(c, math.cos(a) * r2, math.sin(a) * r2, line * 0.7, _fill(_alpha(o.color, alpha * 0.85)));
  }
  c.restore();
}

void _squares(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final layers = math.min(4, math.max(2, o.count)); // 蓝本：min(4, max(2, count(3.2, 2)))
  final line = s * 0.05;
  final pad = s * 0.35;
  for (var j = 0; j < layers; j++) {
    final local = t - j * 0.07;
    if (local < 0) continue;
    final w = s * (1.1 + 0.3 * j) + pad * j;
    final beats = local + j * 0.25;
    final dir = j % 2 == 0 ? 1 : -1;
    final rotation = dir * _beatSteps(beats) * (math.pi / 4);
    final scale = _easeOutBack(local / 0.4, 2.2);
    final alpha = _clamp01(local / 0.06);
    c.save();
    c.translate(o.x, o.y);
    c.rotate(rotation);
    c.scale(scale, scale);
    c.drawRect(ui.Rect.fromLTWH(-w, -w, w * 2, w * 2), _stroke(_alpha(o.color, alpha), line * (j == 0 ? 1.5 : 1)));
    c.restore();
  }
}

void _rays(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final t = o.tSec;
  final time = o.tAbs;
  final oneShot = o.placement == 'glyphs';
  // ornamentShapes.ts:423-467：behind/screen 淡一档（0.26），其余 0.45。
  final baseAlpha = o.placement == 'behind' || o.placement == 'screen' ? 0.26 : 0.45;
  // 半径：screen 0.6×画面对角、behind/around 1.7×字组包络对角、其余 2.4×字宽。
  final radius = o.placement == 'screen'
      ? math.sqrt(o.w * o.w + o.h * o.h) * (0.6 / 0.55)
      : o.placement == 'behind' || o.placement == 'around'
          ? math.sqrt(o.w * o.w + o.h * o.h) * 1.7
          : o.w * 2.4;
  final wedges = oneShot ? 8 : math.max(6, o.count);
  final x = o.exitX;
  if (t < 0 || x >= 1 || (oneShot && t > 1.2)) return;
  final dir = o.seed % 2 == 0 ? 1 : -1;
  final tick = math.exp(-(time - o.lastSung) / 0.15);
  var scale = _easeOutBack(t / 0.6, 1.6) * (1 + 0.03 * math.sin(_tau * time * 0.8) + 0.04 * tick) * (1 + 0.25 * x);
  var alpha = baseAlpha * _clamp01(t / 0.1);
  if (oneShot) {
    final k = _clamp01((t - 0.5) / 0.7);
    alpha *= 1 - k;
    scale *= 1 + 0.3 * k;
  }
  final rot = dir * (time * 0.12 - 0.8 * (1 - _easeOutCubic(t / 0.8)) + x * x * 1.5);
  c.save();
  c.translate(o.x, o.y);
  c.rotate(rot);
  c.scale(math.max(0.001, scale), math.max(0.001, scale));
  final path = ui.Path();
  for (var k = 0; k < wedges; k++) {
    final a0 = _tau * k / wedges;
    final a1 = a0 + (_tau / wedges) * 0.5;
    path
      ..moveTo(0, 0)
      ..lineTo(math.cos(a0) * radius, math.sin(a0) * radius)
      ..lineTo(math.cos(a1) * radius, math.sin(a1) * radius)
      ..close();
  }
  c.drawPath(path, _fill(_alpha(o.color, alpha)));
  c.restore();
}

void _stamp(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  const chars = <String>['花', '火', '夏', '夜', '空', '光'];
  final s = o.size;
  final t = o.tSec;
  final radius = s * 0.72;
  final char = chars[rng.nextInt(chars.length)];
  final tilt = (rng.next() - 0.5) * 0.3;
  const slam = 0.18;
  double scale;
  double rotation;
  if (t < slam) {
    final k = _easeInCubic(t / slam);
    scale = _lerp(2.4, 1, k);
    rotation = _lerp(-0.5, tilt, k);
  } else {
    final after = t - slam;
    scale = 1 + 0.14 * math.exp(-after * 9) * math.cos(after * 38);
    rotation = tilt + 0.02 * math.sin(t * 0.6);
  }
  final alpha = _clamp01(t / 0.06);
  c.save();
  c.translate(o.x, o.y);
  c.rotate(rotation);
  c.scale(scale, scale);
  c.drawCircle(ui.Offset.zero, radius, _stroke(_alpha(o.color, alpha), radius * 0.1));
  c.drawCircle(ui.Offset.zero, radius * 0.8, _stroke(_alpha(o.color, alpha), radius * 0.035));
  final fs = radius * 1.02;
  if (fs > 0) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(fontFamily: 'serif', fontSize: fs, textAlign: ui.TextAlign.center),
    )
      ..pushStyle(ui.TextStyle(color: _alpha(o.color, alpha), fontWeight: ui.FontWeight.w900))
      ..addText(char);
    final para = builder.build()..layout(ui.ParagraphConstraints(width: fs * 2.2));
    c.drawParagraph(para, ui.Offset(-fs * 1.1, -fs * 1.15));
  }
  c.restore();
  final impact = t - slam;
  final k = _clamp01(impact / 0.45);
  if (impact >= 0 && k < 1) {
    final shockR = radius * (1 + 0.9 * _easeOutCubic(k));
    _circle(c, o.x, o.y, shockR * 2, _stroke(_alpha(o.color, (1 - k) * (1 - k) * 0.8), radius * 0.06));
  }
}

void _halftone(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final w = s * 1.4;
  const perSite = 40;
  final spacing = math.max(s * 0.18, math.sqrt((4 * w * w) / math.min(260, perSite)));
  final cols = math.max(2, (2 * w / spacing).round());
  final rows = cols;
  final dirA = (rng.nextInt(4) * math.pi) / 2 + math.pi / 4;
  final dx = math.cos(dirA);
  final dy = math.sin(dirA);
  for (var r = 0; r < rows; r++) {
    for (var col = 0; col < cols; col++) {
      final ox = (col - (cols - 1) / 2) * spacing + (r % 2 == 0 ? 0 : spacing * 0.5);
      final oy = (r - (rows - 1) / 2) * spacing;
      final proj = _clamp01(0.5 + (ox * dx + oy * dy) / (2 * math.sqrt(w * w + w * w)) * 1.4);
      final reveal = t - proj * 0.55;
      final pop = _easeOutBack(reveal / 0.22, 2.5);
      final wave = 0.22 * math.sin(_tau * (proj * 1.5 - t * 0.4));
      final value = _clamp01(1 - proj * 0.9 + wave);
      final dot = spacing * 0.92 * value * pop;
      if (dot > 0.004 && reveal > 0) {
        _circle(c, o.x + ox, o.y + oy, dot * 0.5, _fill(_alpha(o.color, 0.75)));
      }
    }
  }
}

void _zigzag(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final reach = s * (2.6 + rng.next() * 1.4);
  final amp = s * 0.18;
  final width = s * 0.06;
  final flip = (t * 6).floor() % 2 == 0 ? 0.0 : 0.5;
  final pump = 1 + 0.3 * ((t * 3).floor() % 3 == 0 ? 1 : 0);
  final teeth = math.max(3, (reach / (s * 0.34)).round());
  final to = _easeOutCubic(t / 0.5);
  for (final side in <double>[-1, 1]) {
    final path = ui.Path();
    final steps = teeth * 2;
    for (var i = 0; i <= steps; i++) {
      final sn = _lerp(0, to, i / steps);
      final k = ((sn * teeth + flip) * 2).round();
      final zig = (k % 2 == 0 ? 1 : -1) * amp * pump * math.min(1, sn * 6);
      final px = o.x + side * sn * reach;
      final py = o.y + zig;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    c.drawPath(path, _stroke(_alpha(o.color, 1), width, join: ui.StrokeJoin.miter, cap: ui.StrokeCap.square));
    // echo：沿法线平移再画一遍更细的暗线
    final echo = ui.Path();
    for (var i = 0; i <= steps; i++) {
      final sn = _lerp(0, to * 0.8, i / steps);
      final k = ((sn * teeth + flip) * 2).round();
      final zig = (k % 2 == 0 ? 1 : -1) * amp * pump * math.min(1, sn * 6);
      final px = o.x + side * sn * reach;
      final py = o.y + zig * 0.6 + amp * 1.8;
      if (i == 0) {
        echo.moveTo(px, py);
      } else {
        echo.lineTo(px, py);
      }
    }
    c.drawPath(echo, _stroke(_alpha(o.color, 0.6), width * 0.5, join: ui.StrokeJoin.miter));
  }
}

void _wave(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final reach = s * 4;
  final layers = math.min(3, math.max(2, o.count)); // 蓝本 ornamentLines.ts:126
  final wavelength = s * 1.6;
  final bump = 1 + 0.6 * math.exp(-_fract(t * 0.5) / 0.25);
  for (var j = 0; j < layers; j++) {
    final phase = j * 1.9;
    final amp = s * (0.22 - j * 0.05);
    final speed = 0.6 + j * 0.25;
    final width = s * (0.06 - j * 0.015);
    final local = t - j * 0.08;
    if (local < 0) continue;
    final to = _easeOutCubic(local / 0.7);
    final steps = math.min(140, math.max(16, (reach * 2 / (s * 0.12)).round()));
    final cycles = (reach * 2) / wavelength;
    final path = ui.Path();
    for (var i = 0; i <= steps; i++) {
      final sn = _lerp(0, to, i / steps);
      final dy = math.sin((sn * cycles - t * speed) * _tau + phase) * amp * bump * math.sin(math.pi * sn);
      final px = o.x + (sn - 0.5) * reach * 2;
      final py = o.y + dy;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    c.drawPath(path, _stroke(_alpha(o.color, j == 0 ? 1 : 0.65), width, cap: ui.StrokeCap.round, join: ui.StrokeJoin.round));
  }
}

void _underline(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final thick = s * 0.09;
  final length = s * 1.04;
  final grow = _easeOutExpo(t / 0.18);
  final retract = _easeInCubic((_fract(t * 0.5) - 0.6) / 0.25);
  if (grow - retract > 0.002) {
    final mid = (grow + retract) / 2 * length;
    c.drawRect(
      ui.Rect.fromLTWH(o.x - length / 2 + mid - (grow - retract) * length / 2, o.y + s * 0.6 - thick / 2, (grow - retract) * length, thick),
      _fill(_alpha(o.color, 1)),
    );
  }
  final growEcho = _easeOutExpo((t - 0.06) / 0.2);
  final retractEcho = _easeInCubic((_fract(t * 0.5) - 0.66) / 0.25);
  if (growEcho > retractEcho + 0.002) {
    c.drawRect(
      ui.Rect.fromLTWH(o.x - length / 2 + (growEcho + retractEcho) / 2 * length - (growEcho - retractEcho) * length / 2,
          o.y + s * 0.6 + thick * 1.6 - thick * 0.175, (growEcho - retractEcho) * length, thick * 0.35),
      _fill(_alpha(o.color, 0.9)),
    );
  }
}

void _dotsLine(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final spacing = s * 0.3;
  final n = math.max(3, math.min(o.count, (s * 2 / spacing).round())); // 蓝本：max(3, min(count(48, 8), round(length/spacing)))
  final runner = _fract(t / 2.4);
  for (var i = 0; i < n; i++) {
    final order = n <= 1 ? 0 : i / (n - 1);
    final litAt = order * 1.2;
    final appear = t - order * 0.5;
    if (appear < 0) continue;
    final lit = t >= litAt;
    final pop = lit ? 1 + 0.8 * math.exp(-(t - litAt) / 0.12) : 1;
    final run = math.max(0, 1 - (runner - order).abs() * 12);
    final sz = s * 0.12 * (lit ? 1 : 0.6) * pop * _easeOutBack(appear / 0.2, 2.5) * (1 + run * 0.6);
    if (sz <= 0.003) continue;
    _circle(
      c,
      o.x + (order - 0.5) * s * 2,
      o.y + s * 0.45,
      sz * 0.5,
      _fill(_alpha(o.color, lit ? 1 : 0.35 + run * 0.5)),
    );
  }
}

void _sparkle(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = o.count; // 蓝本：count(14, 3)
  for (var i = 0; i < n; i++) {
    final triggerAt = i * 0.18;
    final local = t - triggerAt;
    if (local < 0) continue;
    final side = rng.next() < 0.5 ? -1 : 1;
    final ox = (rng.next() * 2 - 1) * s;
    final oy = (rng.next() * 2 - 1) * s;
    final size = s * (0.55 + rng.next() * 0.35);
    final spin = (rng.next() - 0.5) * 1.2;
    final pop = _spring(local, 3.2, 8);
    final settle = _clamp01((local - 0.45) / 0.35);
    final idle = 0.32 + 0.1 * math.sin(t * 5 + i * 1.7);
    final scale = _lerp(1.25 * pop, idle, _easeOutCubic(settle));
    final ss = size * math.max(0, scale);
    final cx = o.x + ox;
    final cy = o.y + oy;
    if (ss > s * 0.05) {
      _star4(c, cx, cy, ss * 0.5, -math.pi / 4 * (1 - _easeOutCubic(local / 0.3)) + spin * local, _fill(_alpha(o.color, 1)));
    }
    // 卫星
    for (final sat in <({double delay, double dx, double dy, double k})>[
      (delay: 0.08, dx: side * 0.55, dy: 0.35, k: 0.45),
      (delay: 0.15, dx: -side * 0.4, dy: -0.5, k: 0.16),
    ]) {
      final l = local - sat.delay;
      final k = _clamp01(l / 0.5);
      if (l < 0 || k >= 1) continue;
      final sss = size * sat.k * math.sin(math.pi * k);
      _circle(c, cx + sat.dx * size, cy + sat.dy * size, sss * 0.5, _fill(_alpha(o.color, 1)));
    }
  }
}

void _cross(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = o.placement == 'glyphs' ? 2 : o.count; // 蓝本：oneShot ? 每字 2 : count(12, 4)
  for (var i = 0; i < n; i++) {
    final local = t - i * 0.06;
    if (local < 0) continue;
    final ox = (rng.next() * 2 - 1) * s;
    final oy = (rng.next() * 2 - 1) * s;
    final offset = rng.next();
    final rise = s * (0.1 + rng.next() * 0.2);
    final sz = s * (0.18 + rng.next() * 0.22);
    final scale = _easeOutBack(local / 0.3, 3);
    final py = o.y + oy - rise * math.sin(t * 0.8 + offset * _tau);
    final rot = _beatSteps(local / 1.2 + offset) * (math.pi / 2);
    c.save();
    c.translate(o.x + ox, py);
    c.rotate(rot);
    c.scale(scale, scale);
    c.drawRect(ui.Rect.fromLTWH(-sz * 0.5, -sz * 0.14, sz, sz * 0.28), _fill(_alpha(o.color, 1)));
    c.drawRect(ui.Rect.fromLTWH(-sz * 0.14, -sz * 0.5, sz * 0.28, sz), _fill(_alpha(o.color, 1)));
    c.restore();
  }
}

void _confetti(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = o.count; // 蓝本：count(26, 8)
  const burstLife = 2.2;
  for (var i = 0; i < n; i++) {
    final local = t - (i % 5) * 0.02;
    if (local < 0) continue;
    final angle = -math.pi / 2 + (rng.next() - 0.5) * 2.4;
    final speed = s * (3 + rng.next() * 4);
    final x0 = (rng.next() * 2 - 1) * s;
    final period = 3 + rng.next() * 2.5;
    final offset = rng.next();
    final sway = s * (0.2 + rng.next() * 0.35);
    final swayFreq = 0.4 + rng.next() * 0.5;
    final flip = 3 + rng.next() * 6;
    final spin = (rng.next() - 0.5) * 6;
    final size = s * (0.2 + rng.next() * 0.14);
    final aspect = i % 3 == 2 ? 1.0 : 0.5 + rng.next() * 0.3;
    final vx = math.cos(angle) * speed;
    final vy = math.sin(angle) * speed;
    final top = -s * 1.5 - s * 2;
    final bottom = s * 1.5;
    double ox;
    double oy;
    double alpha;
    if (local < burstLife) {
      final drag = 2.6;
      final e = math.exp(-drag * local);
      final f = (1 - e) / drag;
      ox = vx * f + math.sin(local * swayFreq * _tau) * sway * (1 - e);
      oy = vy * f + s * 1.6 * (local - f);
      alpha = 1 - _clamp01((local - burstLife + 0.4) / 0.4);
    } else {
      final cycle = _fract((local - burstLife) / period + offset);
      ox = x0 + math.sin(local * swayFreq * _tau) * sway;
      oy = _lerp(top, bottom, cycle);
      alpha = _clamp01(cycle / 0.1) * _clamp01((1 - cycle) / 0.15);
    }
    final flipVal = math.cos(local * flip);
    final paint = _fill(_alpha(o.color, alpha * (0.75 + 0.25 * flipVal.abs())));
    final w = size * math.max(0.08, flipVal.abs());
    final h = size * aspect;
    if (i % 3 == 2) {
      _triangle(c, o.x + ox, o.y + oy, w, h, local * spin, paint);
    } else {
      c.save();
      c.translate(o.x + ox, o.y + oy);
      c.rotate(local * spin);
      c.drawRect(ui.Rect.fromLTWH(-w / 2, -h / 2, w, h), paint);
      c.restore();
    }
  }
}

void _petals(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = o.count; // 蓝本：count(16, 5)
  for (var i = 0; i < n; i++) {
    final local = t - i * 0.05;
    if (local < 0) continue;
    final x0 = (rng.next() * 2 - 1) * s;
    final period = 4.5 + rng.next() * 3;
    final offset = rng.next();
    final sway = s * (0.3 + rng.next() * 0.4);
    final swayFreq = 0.25 + rng.next() * 0.3;
    final flip = 1.5 + rng.next() * 2.5;
    final spin = (rng.next() - 0.5) * 2;
    final size = s * (0.22 + rng.next() * 0.16);
    final cycle = _fract(local / period + offset);
    final top = -s * 1.5 - s * 2;
    final bottom = s * 1.5;
    final span = s * 2;
    final drift = _wrap(x0 + span + cycle * s * 2.5 + span, span * 2) - span;
    final ox = drift + math.sin(local * swayFreq * _tau) * sway;
    final oy = _lerp(top, bottom, cycle);
    final flipVal = math.cos(local * flip);
    final alpha = _clamp01(cycle / 0.1) * _clamp01((1 - cycle) / 0.15) * _clamp01(local / 0.3) * 0.9;
    final pop = _easeOutBack(local / 0.35, 2);
    final rot = 0.6 + math.sin(local * 0.9 + offset * _tau) * 0.7 + local * spin * 0.2;
    _ellipse(
      c,
      o.x + ox,
      o.y + oy,
      size * math.max(0.1, flipVal.abs()) * pop * 0.5,
      size * 1.35 * pop * 0.5,
      rot,
      _fill(_alpha(o.color, alpha)),
    );
  }
}

void _shards(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final per = o.placement == 'glyphs' ? 4 : math.max(3, o.count); // 蓝本：oneShot ? 4 : max(3, count(18, 5)/sites)
  for (var i = 0; i < per; i++) {
    final local = t;
    if (local < 0) continue;
    final angle = _tau * (i + rng.next() * 0.8) / per;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final edge = s * 0.8;
    final reach = s * (0.8 + rng.next() * 1.6);
    final size = s * (0.18 + rng.next() * 0.22);
    final rot = rng.next() * _tau;
    final spin = (rng.next() - 0.5) * 10;
    final stretch = 1.3 + rng.next() * 0.8;
    final out = reach * (1 - math.exp(-5 * local)) + s * 0.08 * local;
    final r = edge + out;
    final scale = _easeOutBack(local / 0.2, 2) * _lerp(1, 0.7, _clamp01(local / 3));
    final rotation = rot + spin * (1 - math.exp(-2 * local)) + 0.2 * local;
    _triangle(
      c,
      o.x + cos * r,
      o.y + sin * r,
      size * scale,
      size * scale * stretch,
      rotation,
      _fill(_alpha(o.color, 1)),
    );
  }
}

void _streaks(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = o.count; // 蓝本：count(screen ? 30 : 20, 6)
  for (var i = 0; i < n; i++) {
    final ox = (rng.next() * 2 - 1) * s;
    final y0 = rng.next();
    final length = s * (1.4 + rng.next() * 2.6);
    final thick = s * (0.025 + rng.next() * 0.05);
    final speed = s * (5 + rng.next() * 7);
    final delay = rng.next() * 0.3;
    final salt = (i * 13 + 1).toDouble();
    final local = t - delay;
    if (local < 0) continue;
    final top = -s * 2 - length;
    final span = s * 4 + length * 2;
    final travel = speed * local;
    final y = top + _wrap(y0 * span + travel, span);
    final cycle = (y - top) / span;
    final window = _clamp01(cycle / 0.15) * _clamp01((1 - cycle) / 0.15);
    final flicker = _hash01((t * 15).floor().toDouble(), salt) < 0.2 ? 0.3 : 1;
    if (window <= 0.01) continue;
    final alpha = window * flicker * _clamp01(local / 0.25) * 0.85;
    final x = o.x + ox;
    final path = ui.Path()
      ..moveTo(x, y - length * 0.5)
      ..lineTo(x, y + length * 0.5);
    c.drawPath(path, _stroke(_alpha(o.color, alpha), thick, cap: ui.StrokeCap.round));
    // 亮头朝下（rotation=π 的纹理亮端）
    _circle(c, x, y + length * 0.5, thick, _fill(_alpha(o.color, alpha * 0.9)));
  }
}

void _chevrons(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final perColumn = math.max(2, math.min(6, o.count)); // 蓝本：max(2, min(6, count(4, 2)))
  final spacing = s * 0.42;
  for (var j = 0; j < perColumn; j++) {
    final local = t - j * 0.05;
    if (local < 0) continue;
    final ss = spacing;
    final total = perColumn * ss;
    final travel = _beatSteps(local * 3.2, 0.4) * ss * 0.5;
    final y = _wrap(j * ss - travel, total);
    final k = y / total;
    final fade = math.sin(math.pi * _clamp01(k));
    final pop = _easeOutBack(local / 0.3, 2.4);
    final baseY = o.y - total / 2 + y;
    final scale = (s * 0.5) * pop;
    final path = ui.Path()
      ..moveTo(o.x - scale * 0.5, baseY + scale * 0.3)
      ..lineTo(o.x, baseY - scale * 0.2)
      ..lineTo(o.x + scale * 0.5, baseY + scale * 0.3);
    c.drawPath(
      path,
      _stroke(_alpha(o.color, fade), s * 0.06 * pop, cap: ui.StrokeCap.square, join: ui.StrokeJoin.miter),
    );
  }
}

void _glints(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  const run = 0.55;
  final s = o.size;
  final t = o.tSec;
  final n = o.count; // 蓝本：count(16, 4)
  for (var i = 0; i < n; i++) {
    final triggerAt = i * 0.2;
    final local = t - triggerAt;
    if (local < 0) continue;
    final corner = (rng.nextInt(4) / 4).toDouble();
    final half = s * 0.56;
    final k = _clamp01(local / run);
    if (k < 1) {
      final u = _easeOutCubic(k);
      final h = _aroundBox(u, half, half);
      final tl = _aroundBox(math.max(0, u - 0.08), half, half);
      final hs = s * 0.35;
      _circle(c, o.x + h.x, o.y + h.y, hs * 0.5, _fill(_alpha(o.color, 1)));
      _circle(c, o.x + tl.x, o.y + tl.y, hs * 0.125, _fill(_alpha(o.color, 0.7)));
    }
    final after = local - run;
    if (after >= 0) {
      final twinkle = _spring(after, 2.5, 6) * (0.55 + 0.45 * math.sin(t * 7 + corner * 20));
      final ss = s * 0.4 * twinkle;
      final cp = _aroundBox(corner, half, half);
      _star4(c, o.x + cp.x, o.y + cp.y, ss * 0.5, 0, _fill(_alpha(o.color, 1)));
    }
  }
}

/// 把装饰项画到 canvas（按 kind 分派到 ring/spokes/orbit/... 21 种绘制）。
/// 调用方需先把 canvas 缩放使 1 unit = 视口短边，并将原点移到视口中心。
void paintHanabiOrnaments(ui.Canvas canvas, List<HanabiOrnament> items) {
  for (final item in items) {
    // 生命周期：未入场或已退场的不画（plan 时已过滤，直接构造的项也守一次）。
    if (item.tSec < 0 || item.exitX >= 1) continue;
    final rng = _Rng(item.seed);
    switch (item.kind) {
      case 'ring':
        _ring(canvas, item, rng);
      case 'spokes':
        _spokes(canvas, item, rng);
      case 'sparkle':
        _sparkle(canvas, item, rng);
      case 'orbit':
        _orbit(canvas, item);
      case 'chevrons':
        _chevrons(canvas, item, rng);
      case 'brackets':
        _brackets(canvas, item);
      case 'cross':
        _cross(canvas, item, rng);
      case 'zigzag':
        _zigzag(canvas, item, rng);
      case 'wave':
        _wave(canvas, item, rng);
      case 'halftone':
        _halftone(canvas, item, rng);
      case 'confetti':
        _confetti(canvas, item, rng);
      case 'shards':
        _shards(canvas, item, rng);
      case 'dashCircle':
        _dashCircle(canvas, item);
      case 'squares':
        _squares(canvas, item, rng);
      case 'streaks':
        _streaks(canvas, item, rng);
      case 'petals':
        _petals(canvas, item, rng);
      case 'stamp':
        _stamp(canvas, item, rng);
      case 'rays':
        _rays(canvas, item, rng);
      case 'underline':
        _underline(canvas, item);
      case 'dotsLine':
        _dotsLine(canvas, item);
      case 'glints':
        _glints(canvas, item, rng);
    }
  }
}

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// 花火装饰独立子系统。蓝本只读依据：
//   mg/ornaments.ts:16-38（21 种 builder 注册表）、mg/ornamentKit.ts:82-255（调度）
//   mg/ornamentShapes.ts:21-630（ring/spokes/orbit/brackets/dashCircle/squares/rays/stamp/halftone）
//   mg/ornamentLines.ts:79-352（zigzag/wave/underline/dotsLine）
//   mg/ornamentParticles.ts:26-584（sparkle/cross/confetti/petals/shards/streaks/chevrons/glints）
//
// 坐标约定：x/y/size 都是「unit（视口短边）比例」值，x/y ∈ 0..1。
// 调用方paint 前先把 canvas 缩放使 1 unit = 视口短边（canvas.scale(unit, unit)），
// 并把原点移到视口中心；本文件所有几何都在该 unit 空间求值，不依赖像素尺寸。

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

/// 单个装饰绘制项。kind 是 21 种之一的字符串标识；
/// x/y 是相对 unit(视口短边)的 0..1 坐标；tSec 是当前时间；seed 决定随机相位；
/// palette 是颜色表；size 是相对 unit 的尺寸。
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
  });

  final String kind;
  final double x;
  final double y;
  final double tSec;
  final int seed;
  final double size;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is HanabiOrnament &&
      other.kind == kind &&
      other.x == x &&
      other.y == y &&
      other.tSec == tSec &&
      other.seed == seed &&
      other.size == size &&
      other.color.toARGB32() == color.toARGB32();

  @override
  int get hashCode => Object.hash(kind, x, y, tSec, seed, size, color.toARGB32());
}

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
// 每种 kind 的 (baseCount, minCount, placement, scale)。placement 决定落点分布，
// scale 决定 unit 尺寸；baseCount/minCount 用于 count() 公式。
const Map<String, List<dynamic>> _kSchedule = <String, List<dynamic>>{
  'ring': <dynamic>[2.4, 1, 'around', 0.20],
  'spokes': <dynamic>[10, 6, 'behind', 0.24],
  'sparkle': <dynamic>[14, 3, 'glyphs', 0.09],
  'orbit': <dynamic>[4, 2, 'around', 0.22],
  'chevrons': <dynamic>[4, 2, 'behind', 0.22],
  'brackets': <dynamic>[4, 1, 'corners', 0.18],
  'cross': <dynamic>[12, 4, 'around', 0.10],
  'zigzag': <dynamic>[2, 1, 'line-start', 0.14],
  'wave': <dynamic>[2.4, 2, 'screen', 0.18],
  'halftone': <dynamic>[2, 1, 'behind', 0.26],
  'confetti': <dynamic>[26, 8, 'screen', 0.13],
  'shards': <dynamic>[18, 5, 'around', 0.16],
  'dashCircle': <dynamic>[2, 1, 'around', 0.20],
  'squares': <dynamic>[3.2, 2, 'behind', 0.22],
  'streaks': <dynamic>[20, 6, 'screen', 0.16],
  'petals': <dynamic>[16, 5, 'screen', 0.14],
  'stamp': <dynamic>[1, 1, 'line-end', 0.14],
  'rays': <dynamic>[12, 6, 'behind', 0.26],
  'underline': <dynamic>[4, 1, 'glyphs', 0.09],
  'dotsLine': <dynamic>[2, 1, 'around', 0.16],
  'glints': <dynamic>[16, 4, 'glyphs', 0.09],
};

/// 为一个 shot 生成装饰项列表（21 种按蓝本 ornamentKit 调度概率/位置）。
/// amount=0 时返回空（ornaments.ts:42）；isChorus 提升 density 从而提高数量（kit.ts:126-127）。
List<HanabiOrnament> planHanabiOrnaments({
  required int seed,
  required double tSec,
  required Size size,
  required double amount,
  required List<Color> palette,
  required bool isChorus,
}) {
  final items = <HanabiOrnament>[];
  if (amount <= 0) return items;
  final colors = palette.isEmpty ? <Color>[const Color(0xffffffff)] : palette;
  // kit.ts:126: factor = amount * (0.35 + 0.9 * clamp01(density))
  final density = isChorus ? 1.0 : 0.5;
  final factor = amount * (0.35 + 0.9 * density);
  if (factor <= 0) return items;
  final portrait = size.height > size.width * 1.3;

  for (final kind in hanabiOrnamentKinds) {
    final spec = _kSchedule[kind]!;
    final baseCount = (spec[0] as num).toDouble();
    final minCount = (spec[1] as num).toInt();
    final placement = spec[2] as String;
    final baseScale = (spec[3] as num).toDouble();
    final count = math.max(minCount, (baseCount * factor).round());

    for (var i = 0; i < count; i++) {
      // kit.ts:87: rng seed = `${seed}:ornament:${kind}:${placement}`；再叠一枚实例序号。
      final rng = _Rng(_hashString('$seed:ornament:$kind:$placement:$i'));
      final pos = _site(placement, i, count, portrait, rng);
      final jitterX = (rng.next() * 2 - 1) * 0.04;
      final jitterY = (rng.next() * 2 - 1) * 0.04;
      final color = colors[_hashString('$seed:$kind:$i') % colors.length];
      // kit.ts:117: size = base * max(0.1, scale)；以 unit 归一化后落在 0.06..0.28。
      final scale = baseScale * (0.8 + rng.next() * 0.4);
      items.add(
        HanabiOrnament(
          kind: kind,
          x: _clamp01(pos.$1 + jitterX),
          y: _clamp01(pos.$2 + jitterY),
          tSec: tSec,
          seed: _hashString('$seed:ornament:$kind:$placement:$i:phase'),
          size: scale,
          color: color,
        ),
      );
    }
  }
  return items;
}

/// 蓝本 ornamentKit.ts:142-178 的落点近似（无字锚点，用画面中的文字带模拟）。
(double, double) _site(
  String placement,
  int i,
  int count,
  bool portrait,
  _Rng rng,
) {
  const cx = 0.5;
  const cy = 0.5;
  switch (placement) {
    case 'behind':
      return (cx, cy);
    case 'around':
      return (cx, cy);
    case 'corners':
      const corners = <double>[
        0.27, 0.27, 0.73, 0.27, 0.73, 0.73, 0.27, 0.73,
      ];
      final k = i % 4;
      return (corners[k * 2], corners[k * 2 + 1]);
    case 'line-start':
      return portrait ? (cx, 0.3) : (0.27, cy);
    case 'line-end':
      return portrait ? (cx, 0.7) : (0.73, cy);
    case 'screen':
      // kit.ts:165: screen 落点在 (0,0)，尺寸 w*.55/h*.55；换算到 0..1 即四象限散布。
      return (0.3 + rng.next() * 0.4, 0.3 + rng.next() * 0.4);
    case 'glyphs':
    default:
      final n = count <= 0 ? 1 : count;
      final s = n <= 1 ? 0.5 : i / (n - 1);
      return portrait
          ? (cx + (s - 0.5) * 0.02, 0.35 + s * 0.3)
          : (0.35 + s * 0.3, cy + (s - 0.5) * 0.02);
  }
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
  final line = s * 0.055;
  final layers = 1 + rng.nextInt(2); // ornamentShapes.ts:23 clamp(2.4,1,3)
  for (var j = 0; j < layers; j++) {
    final local = t - j * 0.09;
    if (local < 0) continue;
    final scale = _lerp(0.2, 1, _easeOutBack(local / 0.55, 2.4)) * (1 + 0.025 * math.sin(_tau * (t * 0.5 + j / 3)));
    final alpha = _clamp01(local / 0.08);
    final col = _alpha(o.color, alpha);
    _circle(c, o.x, o.y, s * 1.2 * (1 + 0.14 * j) * scale, _stroke(col, line * (j == 0 ? 1.6 : 0.8)));
  }
  // 脉冲圈：ornamentShapes.ts:71-78
  if (t > 0.6) {
    final q = _fract((t - 0.6) / 1.8);
    final pulseScale = 1 + 0.55 * _easeOutCubic(q);
    final a = 0.55 * (1 - q) * (1 - q);
    _circle(c, o.x, o.y, s * 1.2 * pulseScale, _stroke(_alpha(o.color, a), line * 0.6));
  }
}

void _spokes(ui.Canvas c, HanabiOrnament o, _Rng rng) {
  final s = o.size;
  final t = o.tSec;
  final n = 8 + rng.nextInt(4); // 蓝本 big?28:10，小件兜底 8..11
  final beat = (t * 12).floor().toDouble();
  for (var i = 0; i < n; i++) {
    final angle = _tau * i / n + (rng.next() - 0.5) * (_tau / n) * 0.7;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final inner = s * 1.1;
    final length = s * (0.7 + rng.next() * 1.7);
    final thick = s * (0.035 + rng.next() * 0.05);
    final delay = (i % 6) * 0.015;
    final salt = (i * 97).toDouble();
    final local = t - delay;
    if (local < 0) continue;
    final grow = _easeOutExpo(local / 0.25);
    final jitter = 0.72 + 0.45 * _hash01(beat, salt);
    final len = length * grow * jitter;
    final alpha = (0.55 + 0.45 * _hash01(beat + 7, salt));
    final p = _stroke(_alpha(o.color, alpha), thick, cap: ui.StrokeCap.round);
    final path = ui.Path()
      ..moveTo(o.x + cos * inner, o.y + sin * inner)
      ..lineTo(o.x + cos * (inner + len), o.y + sin * (inner + len));
    c.drawPath(path, p);
    // 亮头：streak 纹理亮端
    if (len > 0) {
      _circle(c, o.x + cos * (inner + len), o.y + sin * (inner + len), thick * 0.9, _fill(_alpha(o.color, alpha * 0.8)));
    }
  }
}

void _orbit(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  const tilt = -0.18;
  final rx = s * 1.5;
  final ry = s * 1.15;
  final cosT = math.cos(tilt);
  final sinT = math.sin(tilt);
  final rings = <({double omega, double reach, int trains})>[
    (omega: 0.55, reach: 1, trains: 3),
    (omega: -0.85, reach: 1.2, trains: 2),
  ];
  for (final ring in rings) {
    final local = t - ring.reach * 0.12;
    if (local < 0) continue;
    c.save();
    c.translate(o.x, o.y);
    c.rotate(tilt);
    _ellipse(
      c,
      0,
      0,
      rx * ring.reach,
      ry * ring.reach,
      0,
      _stroke(_alpha(o.color, 0.3 * _clamp01(local / 0.1)), s * 0.02),
    );
    c.restore();
    final cars = 3;
    for (var train = 0; train < ring.trains; train++) {
      for (var car = 0; car < cars; car++) {
        final leader = car == 0;
        final delay = train * 0.06 + car * 0.03 + ring.reach * 0.12;
        final l = t - delay;
        if (l < 0) continue;
        final reach = _spring(l, 1.6, 5.5);
        final theta = _tau * train / ring.trains + ring.reach * 0.5 -
            (ring.omega >= 0 ? 1 : -1) * car * 0.11 +
            ring.omega * t -
            (ring.omega >= 0 ? 1 : -1) * 2.2 * (1 - _easeOutCubic(l / 0.9));
        final ox = math.cos(theta) * rx * ring.reach * reach;
        final oy = math.sin(theta) * ry * ring.reach * reach;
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
  final thick = s * 0.08;
  final rw = s * 1.2;
  final rh = s * 1.2;
  const corners = <double>[-1, -1, 1, -1, 1, 1, -1, 1];
  final beat = math.exp(-_fract(t * 2) * 4);
  for (var k = 0; k < 4; k++) {
    final local = t - k * 0.06;
    if (local < 0) continue;
    var off = (1 - _easeOutBack(local / 0.45, 2.6)) * s * 1.4;
    off += s * 0.06 * math.sin(_tau * t * 0.7) - s * 0.15 * beat;
    final flick = local < 0.12 ? ((local * 40).floor() % 2 == 0 ? 1.0 : 0.25) : 1.0;
    final cx = o.x + corners[k * 2] * (rw + off);
    final cy = o.y + corners[k * 2 + 1] * (rh + off);
    final arm = s * 0.55;
    final sx = corners[k * 2];
    final sy = corners[k * 2 + 1];
    final path = ui.Path()
      ..moveTo(cx - sx * arm, cy)
      ..lineTo(cx, cy)
      ..lineTo(cx, cy - sy * arm);
    c.drawPath(path, _stroke(_alpha(o.color, flick), thick, cap: ui.StrokeCap.square));
  }
}

void _dashCircle(ui.Canvas c, HanabiOrnament o) {
  final s = o.size;
  final t = o.tSec;
  final line = s * 0.05;
  final r1 = s * 1.5;
  final r2 = r1 * 0.84;
  final dashes = r1 > s * 2 ? 36 : 18;
  final scale = _lerp(0.55, 1, _easeOutBack(t / 0.5, 2));
  final spinIn = (1 - _easeOutCubic(t / 0.9)) * math.pi * 1.2;
  final alpha = _clamp01(t / 0.1);
  final outerRot = 0.35 * t + spinIn;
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
  final layers = 2 + rng.nextInt(3);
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
  final s = o.size;
  final t = o.tSec;
  final radius = s * 2.4;
  final wedges = math.max(6, 12);
  final dir = rng.next() < 0.5 ? -1 : 1;
  final scale = _easeOutBack(t / 0.6, 1.6) * (1 + 0.03 * math.sin(_tau * t * 0.8));
  final alpha = 0.45 * _clamp01(t / 0.1);
  final rot = dir * (t * 0.12 - 0.8 * (1 - _easeOutCubic(t / 0.8)));
  c.save();
  c.translate(o.x, o.y);
  c.rotate(rot);
  c.scale(scale, scale);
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
  final layers = 2 + rng.nextInt(2);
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
  final n = math.max(3, math.min(48, (s * 2 / spacing).round()));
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
  final n = 3 + rng.nextInt(5);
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
  final n = 4 + rng.nextInt(5);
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
  final n = 8 + rng.nextInt(6);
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
  final n = 5 + rng.nextInt(4);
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
  const per = 4;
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
  final n = 6 + rng.nextInt(4);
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
  final perColumn = math.max(2, math.min(6, 2 + rng.nextInt(3)));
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
  final n = 4 + rng.nextInt(4);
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

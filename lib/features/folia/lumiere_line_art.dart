// Line art layer for the lumiere (绘光) stage.
//
// Ported from the Folia blueprint (folia-major):
//   src/components/visualizer/lumiere/lineart/lineArt.ts
//   src/components/visualizer/lumiere/lineart/recipes.ts
//   src/components/visualizer/lumiere/lineart/diagrams.ts
//   src/components/visualizer/lumiere/rigs/base.ts
//   src/components/visualizer/lumiere/rigs/stage.ts (lampsArt)
//
// Coordinates are in "height units": x spans 0..aspect (aspect = width/height),
// y spans 0..1. Multiply by the paint height to get pixels.
//
// A line-art spec is built once per shot (seeded RNG, so a song always draws
// the same art) and animated by the widget, which passes the blueprint's
// draw/fade envelope (scene.ts):
//   begin = shotIndex == 0 ? startTime + ignition - 0.6 : shot.startTime - 0.6
//   draw  = (time - begin) / 3.6
//   fade  = smooth((time - begin) / 1.2) * out * exit * artGain
//   out   = 1 - smooth((time - shot.endTime) / 0.8)
// Paths are drawn progressively (draw 0 -> 1), nodes twinkle, and brightness
// follows the beams (lightAt, rig.ts) — the same update() as lineArt.ts.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A polyline in height units. [points] is a list of (x, y) with x in
/// 0..aspect and y in 0..1. [width] and [dash] are in height units.
class LumiereLinePath {
  LumiereLinePath({
    required this.points,
    required this.width,
    this.alpha = 0.5,
    this.delay = 0.4,
    this.span = 0.55,
    this.dash,
  }) : lengths = _cumulativeLengths(points),
       total = _totalLength(points);

  final List<Offset> points;
  final double width;
  final double alpha;
  final double delay;
  final double span;

  /// Dash pattern [on, off] in height units, or null for a solid line.
  final List<double>? dash;

  /// Cumulative length at each point (lengths[0] == 0).
  final List<double> lengths;

  /// Total path length in height units.
  final double total;

  static List<double> _cumulativeLengths(List<Offset> points) {
    final out = <double>[0.0];
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += (points[i] - points[i - 1]).distance;
      out.add(sum);
    }
    return out;
  }

  static double _totalLength(List<Offset> points) {
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += (points[i] - points[i - 1]).distance;
    }
    return sum;
  }
}

/// A twinkling node (sparkle) in height units.
class LumiereLineNode {
  const LumiereLineNode({
    required this.at,
    required this.size,
    this.delay = 0.4,
    this.twinklePhase = 0.0,
  });

  final Offset at;
  final double size;
  final double delay;
  final double twinklePhase;
}

class LumiereLineArtSpec {
  const LumiereLineArtSpec({this.paths = const [], this.nodes = const []});

  final List<LumiereLinePath> paths;
  final List<LumiereLineNode> nodes;

  bool get isEmpty => paths.isEmpty && nodes.isEmpty;
}

/// Deterministic RNG (mulberry32), seeded per shot so a song always draws
/// the same line art. Matches the blueprint's seeded createRng usage.
class LumiereLineRng {
  LumiereLineRng(int seed) : _state = seed & 0xffffffff;

  int _state;

  double next() {
    _state = (_state + 0x6d2b79f5) & 0xffffffff;
    var t = _state;
    t = ((t ^ (t >> 15)) * (t | 1)) & 0xffffffff;
    t ^= t + (((t ^ (t >> 7)) * (t | 61)) & 0xffffffff);
    return ((t ^ (t >> 14)) & 0xffffffff) / 4294967296.0;
  }

  double range(double min, double max) => min + next() * (max - min);

  bool chance(double p) => next() < p;
}

double lumiereClamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

double _easeOutCubic(double t) {
  final u = 1 - t;
  return 1 - u * u * u;
}

/// Blueprint smoothstep (the `smooth` helper in scene.ts).
double lumiereSmooth(double t) {
  final x = lumiereClamp01(t);
  return x * x * (3 - 2 * x);
}

// ---------------------------------------------------------------------------
// Geometry helpers (recipes.ts)
// ---------------------------------------------------------------------------

/// Points along an arc. Angles are in radians, measured like the canvas
/// (0 = +x, positive = clockwise, y down). [steps] is the segment count.
List<Offset> lumiereArcPoints(
  Offset center,
  double radius,
  double startAngle,
  double endAngle, [
  int steps = 48,
]) {
  final out = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final a = startAngle + (endAngle - startAngle) * i / steps;
    out.add(Offset(
      center.dx + math.cos(a) * radius,
      center.dy + math.sin(a) * radius,
    ));
  }
  return out;
}

/// Points along a cubic bezier.
List<Offset> lumiereCubicPoints(
  Offset p0,
  Offset p1,
  Offset p2,
  Offset p3, [
  int steps = 24,
]) {
  final out = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final u = 1 - t;
    out.add(Offset(
      u * u * u * p0.dx +
          3 * u * u * t * p1.dx +
          3 * u * t * t * p2.dx +
          t * t * t * p3.dx,
      u * u * u * p0.dy +
          3 * u * u * t * p1.dy +
          3 * u * t * t * p2.dy +
          t * t * t * p3.dy,
    ));
  }
  return out;
}

/// Points along an ellipse (x radius [rx], y radius [ry]).
List<Offset> lumiereEllipsePoints(
  Offset center,
  double rx,
  double ry, [
  int steps = 64,
]) {
  final out = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final a = 2 * math.pi * i / steps;
    out.add(Offset(
      center.dx + math.cos(a) * rx,
      center.dy + math.sin(a) * ry,
    ));
  }
  return out;
}

LumiereLineArtSpec lumiereMergeSpecs(List<LumiereLineArtSpec> specs) {
  final paths = <LumiereLinePath>[];
  final nodes = <LumiereLineNode>[];
  for (final s in specs) {
    paths.addAll(s.paths);
    nodes.addAll(s.nodes);
  }
  return LumiereLineArtSpec(paths: paths, nodes: nodes);
}

// ---------------------------------------------------------------------------
// Renderer (lineArt.ts update() + redraw())
// ---------------------------------------------------------------------------

/// Paints one line-art spec.
///
/// [draw] is the 0..1 progressive-draw envelope, [fade] the overall fade,
/// [lightAt] returns the beam-lit brightness at a height-unit point
/// (0..~2, from rig.ts lightAt), [color] is the line colour (palette.light).
void paintLumiereLineArt(
  Canvas canvas,
  Size size,
  LumiereLineArtSpec spec,
  double time,
  double draw,
  double fade,
  double Function(double x, double y) lightAt,
  Color color,
) {
  if (spec.isEmpty || fade <= 0.001) return;
  final height = size.height;

  for (final path in spec.paths) {
    final local = lumiereClamp01((draw - path.delay) / path.span);
    if (local <= 0) continue;
    final eased = _easeOutCubic(local);
    final amount = eased * path.total;
    if (amount <= 0.001) continue;
    final mid = _pointAtLength(path, amount / 2);
    final lit = _compressLight(lightAt(mid.dx, mid.dy));
    final alpha = math.min(
      1.0,
      path.alpha * fade * (0.55 + 0.9 * lit),
    );
    if (alpha <= 0.003) continue;
    final sub = _subPath(path, amount, draw);
    if (sub == null) continue;
    // Wide faint under-stroke, then the core stroke (lineArt.ts redraw).
    _stroke(canvas, sub, height, path.width * 3.2,
        color.withAlpha((alpha * 0.12 * 255).round().clamp(0, 255)));
    _stroke(canvas, sub, height, path.width,
        color.withAlpha((alpha * 255).round().clamp(0, 255)));
  }

  for (final node in spec.nodes) {
    final appear = lumiereClamp01((draw - node.delay) / 0.08);
    if (appear <= 0) continue;
    final lit = _compressLight(lightAt(node.at.dx, node.at.dy));
    final twinkle = 0.55 + 0.45 * math.sin(time * 2.3 + node.twinklePhase);
    final alpha = appear * fade * (0.25 + 0.75 * lit) * twinkle;
    if (alpha <= 0.003) continue;
    final pop = 1 + (1 - appear) * 1.5;
    final sizePx = node.size * height * pop * (0.8 + 0.2 * twinkle);
    _drawSparkle(canvas, node.at * height, sizePx,
        color.withAlpha((alpha * 255).round().clamp(0, 255)));
  }
}

/// compressLight from rig.ts: 1 - exp(-v).
double _compressLight(double v) => 1 - math.exp(-v);

/// Point at [length] along [path] (height units).
Offset _pointAtLength(LumiereLinePath path, double length) {
  final pts = path.points;
  if (pts.isEmpty) return Offset.zero;
  if (length <= 0) return pts.first;
  if (length >= path.total) return pts.last;
  for (var i = 1; i < pts.length; i++) {
    if (path.lengths[i] >= length) {
      final segLen = path.lengths[i] - path.lengths[i - 1];
      if (segLen <= 0) return pts[i];
      final t = (length - path.lengths[i - 1]) / segLen;
      return Offset.lerp(pts[i - 1], pts[i], t)!;
    }
  }
  return pts.last;
}

/// The visible sub-path: the first [amount] of length, with the dash pattern
/// applied (dashPhase slides with draw, lineArt.ts redraw).
Path? _subPath(LumiereLinePath path, double amount, double draw) {
  final pts = path.points;
  if (pts.length < 2 || amount <= 0) return null;
  final dash = path.dash;
  if (dash == null || dash.length < 2) {
    return _plainSubPath(path, amount);
  }
  // Dashed: walk the path in small fixed steps and keep the segments whose
  // dash phase is "on". The pattern slides with draw
  // (dashOffset = -draw + total, lineArt.ts redraw).
  final on = dash[0];
  final off = dash[1];
  final period = on + off;
  if (period <= 0) return _plainSubPath(path, amount);
  final out = Path();
  var drawn = false;
  const step = 0.004; // height units per sample
  var d = 0.0;
  while (d < amount) {
    final next = math.min(d + step, amount);
    final mid = (d + next) / 2;
    final phase = (mid + (-draw + path.total)) % period;
    if (phase < on) {
      final a = _pointAtLength(path, d);
      final b = _pointAtLength(path, next);
      if (!drawn) {
        out.moveTo(a.dx, a.dy);
        drawn = true;
      } else {
        out.lineTo(a.dx, a.dy);
      }
      out.lineTo(b.dx, b.dy);
    }
    d = next;
  }
  return drawn ? out : null;
}

/// Plain (solid) sub-path: the first [amount] of length.
Path _plainSubPath(LumiereLinePath path, double amount) {
  final pts = path.points;
  final out = Path();
  out.moveTo(pts.first.dx, pts.first.dy);
  var walked = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final segLen = path.lengths[i] - path.lengths[i - 1];
    if (walked + segLen <= amount) {
      out.lineTo(pts[i].dx, pts[i].dy);
      walked += segLen;
    } else {
      final t = segLen > 0 ? (amount - walked) / segLen : 0.0;
      final p = Offset.lerp(pts[i - 1], pts[i], t.clamp(0.0, 1.0))!;
      out.lineTo(p.dx, p.dy);
      break;
    }
  }
  return out;
}

void _stroke(Canvas canvas, Path path, double height, double widthH,
    Color color) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(0.5, widthH * height)
    ..color = color
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  // Path coordinates are in height units; scale to pixels.
  canvas.save();
  canvas.scale(height, height);
  canvas.drawPath(path, paint);
  canvas.restore();
}

/// A 4-point sparkle (star sprite approximation) at [center] (pixels),
/// [sizePx] is the full width.
void _drawSparkle(Canvas canvas, Offset center, double sizePx, Color color) {
  final r = sizePx / 2;
  if (r <= 0.2) return;
  // Soft halo.
  final halo = Paint()
    ..color =
        color.withAlpha((color.a * 255.0 * 0.25).round().clamp(0, 255));
  canvas.drawCircle(center, r, halo);
  // 4-point star.
  final star = Path();
  const points = 8;
  for (var i = 0; i < points; i++) {
    final a = math.pi * i / 4 - math.pi / 2;
    final rad = i.isEven ? r : r * 0.28;
    final p = Offset(
      center.dx + math.cos(a) * rad,
      center.dy + math.sin(a) * rad,
    );
    if (i == 0) {
      star.moveTo(p.dx, p.dy);
    } else {
      star.lineTo(p.dx, p.dy);
    }
  }
  star.close();
  canvas.drawPath(
      star, Paint()..color = color);
  // Bright core.
  canvas.drawCircle(
      center,
      math.max(0.6, r * 0.22),
      Paint()..color = color.withAlpha(255));
}

// ---------------------------------------------------------------------------
// Builders: small helpers mirroring the TS `path` / `segment` / `node`.
// ---------------------------------------------------------------------------

LumiereLinePath _lp(
  List<Offset> points, {
  double width = 0.0016,
  double alpha = 0.55,
  double delay = 0,
  double span = 0.4,
  List<double>? dash,
}) =>
    LumiereLinePath(
      points: points,
      width: width,
      alpha: alpha,
      delay: delay,
      span: span,
      dash: dash,
    );

LumiereLinePath _seg(
  Offset a,
  Offset b, {
  double width = 0.0016,
  double alpha = 0.55,
  double delay = 0,
  double span = 0.4,
  List<double>? dash,
}) =>
    _lp([a, b], width: width, alpha: alpha, delay: delay, span: span, dash: dash);

LumiereLineNode _nd(Offset at,
        [double size = 0.018, double delay = 0.4, double phase = 0]) =>
    LumiereLineNode(at: at, size: size, delay: delay, twinklePhase: phase);

/// Ellipse/circle path points (optionally rotated). Mirrors diagrams.ts
/// ellipsePath (arcPoints(0,0,1) mapped through the ellipse + rotation).
List<Offset> lumiereEllipsePath(
  double cx,
  double cy,
  double rx,
  double ry, [
  double rotation = 0,
  double from = 0,
  double to = 2 * math.pi,
  int steps = 96,
]) {
  final cos = math.cos(rotation);
  final sin = math.sin(rotation);
  return lumiereArcPoints(Offset.zero, 1, from, to, steps)
      .map((p) => Offset(
            cx + p.dx * rx * cos - p.dy * ry * sin,
            cy + p.dx * rx * sin + p.dy * ry * cos,
          ))
      .toList();
}

LumiereLinePath _circle(
  double cx,
  double cy,
  double r, {
  double width = 0.0016,
  double alpha = 0.55,
  double delay = 0,
  double span = 0.4,
}) =>
    _lp(lumiereEllipsePath(cx, cy, r, r),
        width: width, alpha: alpha, delay: delay, span: span);

/// Radiating lines from r0 to r1 between [from]..[to] (diagrams.ts rays).
LumiereLineArtSpec _rays(
  double cx,
  double cy,
  double r0,
  double r1,
  int count, [
  double from = 0,
  double to = 2 * math.pi,
  double delay = 0,
  double span = 0.2,
  double alpha = 0.4,
]) {
  final full = (to - from) >= 2 * math.pi - 1e-6;
  return LumiereLineArtSpec(
    paths: List.generate(count, (i) {
      final a = from + (to - from) * (i + (full ? 0 : 0.5)) / count;
      return _seg(
        Offset(cx + math.cos(a) * r0, cy + math.sin(a) * r0),
        Offset(cx + math.cos(a) * r1, cy + math.sin(a) * r1),
        width: 0.001,
        alpha: alpha,
        delay: delay + (i / count) * 0.3,
        span: span,
      );
    }),
  );
}

LumiereLineArtSpec _concentric(
  double cx,
  double cy,
  List<double> radii, {
  double width = 0.0011,
  double alpha = 0.45,
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        for (var i = 0; i < radii.length; i++)
          _circle(cx, cy, radii[i],
              width: width, alpha: alpha, delay: delay + i * 0.06),
      ],
    );

// ---------------------------------------------------------------------------
// Recipes (recipes.ts + rigs/base.ts)
// ---------------------------------------------------------------------------

/// Protractor-like halo: lower half circle (outer + inner arcs), spokes,
/// and fine ticks on the outer arc. Center is the light source.
LumiereLineArtSpec lumiereProtractorHalo({
  required double cx,
  required double cy,
  required double radius,
  double delay = 0,
  double alpha = 0.5,
  double? spokeStep,
}) {
  const from = math.pi * 0.04;
  const to = math.pi * 0.96;
  final inner = radius * 0.62;
  final paths = <LumiereLinePath>[
    _lp(lumiereArcPoints(Offset(cx, cy), radius, to, from, 96),
        width: 0.0016, alpha: alpha, delay: delay, span: 0.45),
    _lp(lumiereArcPoints(Offset(cx, cy), inner, from, to, 72),
        width: 0.0013, alpha: alpha * 0.8, delay: delay + 0.08, span: 0.4),
    _lp(
        lumiereArcPoints(Offset(cx, cy), radius * 1.18, from + 0.1, to - 0.1,
            80),
        width: 0.0011,
        alpha: alpha * 0.45,
        delay: delay + 0.2,
        span: 0.4,
        dash: const [0.004, 0.009]),
  ];
  final step = spokeStep ?? math.pi / 12;
  final nodes = <LumiereLineNode>[];
  var index = 0;
  for (var a = math.pi / 2 - step * 5;
      a <= math.pi / 2 + step * 5 + 1e-6;
      a += step) {
    final long = index % 2 == 0;
    final r0 = inner * 0.2;
    final r1 = radius * (long ? 1.12 : 1.02);
    paths.add(_seg(
      Offset(cx + math.cos(a) * r0, cy + math.sin(a) * r0),
      Offset(cx + math.cos(a) * r1, cy + math.sin(a) * r1),
      width: long ? 0.0013 : 0.0009,
      alpha: alpha * (long ? 0.7 : 0.45),
      delay: delay + 0.12 + (a - math.pi / 2).abs() * 0.12,
      span: 0.3,
    ));
    if (long) {
      nodes.add(_nd(
          Offset(cx + math.cos(a) * radius, cy + math.sin(a) * radius),
          0.022,
          delay + 0.45,
          index * 1.7));
    }
    index += 1;
  }
  for (var a = from; a <= to; a += math.pi / 72) {
    paths.add(_seg(
      Offset(cx + math.cos(a) * radius, cy + math.sin(a) * radius),
      Offset(cx + math.cos(a) * radius * 0.975,
          cy + math.sin(a) * radius * 0.975),
      width: 0.0008,
      alpha: alpha * 0.4,
      delay: delay + 0.25 + (a - from) * 0.05,
      span: 0.15,
    ));
  }
  return LumiereLineArtSpec(paths: paths, nodes: nodes);
}

/// Viewfinder frame: big rectangle, bold corner marks, edge ticks, and two
/// vertical dashed guide lines.
LumiereLineArtSpec lumiereViewfinderFrame({
  required double aspect,
  required double left,
  required double top,
  required double right,
  required double bottom,
  double delay = 0,
  double alpha = 0.3,
}) {
  final l = left * aspect;
  final r = right * aspect;
  const corner = 0.03;
  final paths = <LumiereLinePath>[
    _lp([
      Offset(l, top),
      Offset(r, top),
      Offset(r, bottom),
      Offset(l, bottom),
      Offset(l, top),
    ], width: 0.0009, alpha: alpha * 0.55, delay: delay, span: 0.6),
  ];
  final corners = <List<Offset>>[
    [Offset(l, top + corner), Offset(l, top), Offset(l + corner, top)],
    [Offset(r - corner, top), Offset(r, top), Offset(r, top + corner)],
    [Offset(r, bottom - corner), Offset(r, bottom), Offset(r - corner, bottom)],
    [Offset(l + corner, bottom), Offset(l, bottom), Offset(l, bottom - corner)],
  ];
  for (var i = 0; i < corners.length; i++) {
    paths.add(_lp(corners[i],
        width: 0.0018, alpha: alpha, delay: delay + 0.1 + i * 0.05, span: 0.2));
  }
  const ticks = 12;
  for (var i = 1; i < ticks; i++) {
    final x = l + (r - l) * i / ticks;
    final y = top + (bottom - top) * i / ticks;
    final len = i % 3 == 0 ? 0.014 : 0.007;
    paths.add(_seg(Offset(x, top), Offset(x, top + len),
        width: 0.0008,
        alpha: alpha * 0.6,
        delay: delay + 0.3 + i * 0.01,
        span: 0.1));
    paths.add(_seg(Offset(x, bottom), Offset(x, bottom - len),
        width: 0.0008,
        alpha: alpha * 0.6,
        delay: delay + 0.3 + i * 0.01,
        span: 0.1));
    paths.add(_seg(Offset(l, y), Offset(l + len, y),
        width: 0.0008,
        alpha: alpha * 0.6,
        delay: delay + 0.3 + i * 0.01,
        span: 0.1));
    paths.add(_seg(Offset(r, y), Offset(r - len, y),
        width: 0.0008,
        alpha: alpha * 0.6,
        delay: delay + 0.3 + i * 0.01,
        span: 0.1));
  }
  final guideX = [l + (r - l) * 0.14, r - (r - l) * 0.14];
  for (var i = 0; i < guideX.length; i++) {
    paths.add(_seg(Offset(guideX[i], top + 0.06), Offset(guideX[i], bottom - 0.06),
        width: 0.001,
        alpha: alpha * 0.5,
        delay: delay + 0.35 + i * 0.05,
        span: 0.4,
        dash: const [0.003, 0.012]));
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Sprout: a stem rising from the bottom with two leaves (outline + midrib +
/// side veins) and twinkling tips.
LumiereLineArtSpec lumiereSprout({
  required double cx,
  required double baseY,
  required double size,
  double delay = 0,
  double alpha = 0.55,
  double open = 1,
}) {
  final paths = <LumiereLinePath>[
    _lp(
        lumiereCubicPoints(Offset(cx, 1.04), Offset(cx + 0.01, 0.94),
            Offset(cx - 0.008, baseY + 0.08), Offset(cx, baseY)),
        width: 0.0016,
        alpha: alpha,
        delay: delay,
        span: 0.3),
  ];
  final nodes = <LumiereLineNode>[];
  void leaf(int side, int index) {
    final lean = (0.2 + 0.2 * open) * math.pi;
    final d = Offset(math.sin(lean) * side, -math.cos(lean));
    final n = Offset(-d.dy, d.dx);
    final base = Offset(cx, baseY);
    final tip = Offset(base.dx + d.dx * size,
        base.dy + d.dy * size - size * 0.12);
    final bulge = size * 0.34;
    Offset at(double along, double across) => Offset(
          base.dx + d.dx * size * along + n.dx * across,
          base.dy + d.dy * size * along + n.dy * across - size * 0.12 * along * along,
        );
    final leafDelay = delay + 0.22 + index * 0.08;
    paths.add(_lp(
        lumiereCubicPoints(
            base, at(0.3, bulge), at(0.78, bulge * 0.9), tip, 48),
        width: 0.0026,
        alpha: alpha,
        delay: leafDelay,
        span: 0.35));
    paths.add(_lp(
        lumiereCubicPoints(
            base, at(0.3, -bulge * 0.95), at(0.8, -bulge * 0.6), tip, 48),
        width: 0.0026,
        alpha: alpha,
        delay: leafDelay + 0.04,
        span: 0.35));
    paths.add(_lp(
        lumiereCubicPoints(
            base, at(0.35, bulge * 0.08), at(0.7, bulge * 0.05), tip, 32),
        width: 0.0011,
        alpha: alpha * 0.7,
        delay: leafDelay + 0.12,
        span: 0.3));
    for (var v = 1; v <= 4; v++) {
      final f = v / 5.2;
      final start = at(f, bulge * 0.04);
      for (final s in [1, -1]) {
        final end = at(f + 0.14, s * bulge * (0.72 - f * 0.35));
        paths.add(_lp(
            lumiereCubicPoints(start, at(f + 0.04, s * bulge * 0.25),
                at(f + 0.1, s * bulge * 0.5), end, 16),
            width: 0.0008,
            alpha: alpha * 0.45,
            delay: leafDelay + 0.2 + v * 0.03,
            span: 0.18));
      }
    }
    nodes.add(_nd(tip, 0.03, leafDelay + 0.3, index * 2.1));
    nodes.add(_nd(at(0.45, bulge * 0.86), 0.014, leafDelay + 0.33,
        index * 2.1 + 1));
    nodes.add(_nd(at(0.6, -bulge * 0.8), 0.012, leafDelay + 0.36,
        index * 2.1 + 2));
  }

  leaf(-1, 0);
  leaf(1, 1);
  nodes.add(_nd(Offset(cx, baseY), 0.02, delay + 0.3, 0.5));
  return LumiereLineArtSpec(paths: paths, nodes: nodes);
}

/// Scattered twinkling sparks across a region.
LumiereLineArtSpec lumiereScatteredSparks({
  required double aspect,
  required int count,
  required double Function() random,
  double delay = 0,
  List<double> region = const [0.05, 0.08, 0.95, 0.92],
}) {
  final x0 = region[0];
  final y0 = region[1];
  final x1 = region[2];
  final y1 = region[3];
  return LumiereLineArtSpec(
    nodes: List.generate(
      count,
      (i) => _nd(
        Offset((x0 + (x1 - x0) * random()) * aspect,
            y0 + (y1 - y0) * random()),
        0.006 + random() * 0.012,
        delay + random() * 0.5,
        i * 2.399,
      ),
    ),
  );
}

/// Blinds window: frame + a row of horizontal slats.
LumiereLineArtSpec lumiereBlindsWindow({
  required double x,
  required double y,
  required double w,
  required double h,
  required int slats,
  double delay = 0,
  double alpha = 0.5,
}) {
  final paths = <LumiereLinePath>[
    _lp([
      Offset(x, y),
      Offset(x + w, y),
      Offset(x + w, y + h),
      Offset(x, y + h),
      Offset(x, y),
    ], width: 0.0018, alpha: alpha, delay: delay, span: 0.5),
  ];
  for (var i = 1; i < slats; i++) {
    final sy = y + h * i / slats;
    paths.add(_seg(Offset(x, sy), Offset(x + w, sy),
        width: 0.001,
        alpha: alpha * 0.6,
        delay: delay + 0.1 + i * 0.03,
        span: 0.2));
  }
  return LumiereLineArtSpec(
    paths: paths,
    nodes: [_nd(Offset(x + w, y + h), 0.018, delay + 0.4, 1)],
  );
}

/// Prism triangle: equilateral outline + a dashed altitude.
LumiereLineArtSpec lumierePrismTriangle({
  required double cx,
  required double cy,
  required double size,
  double delay = 0,
  double alpha = 0.7,
}) {
  final h = size * math.sqrt(3) / 2;
  final top = Offset(cx, cy - h * 2 / 3);
  final left = Offset(cx - size / 2, cy + h / 3);
  final right = Offset(cx + size / 2, cy + h / 3);
  return LumiereLineArtSpec(
    paths: [
      _lp([top, right, left, top],
          width: 0.0022, alpha: alpha, delay: delay, span: 0.5),
      _seg(top, Offset(cx, cy + h / 3),
          width: 0.0008,
          alpha: alpha * 0.4,
          delay: delay + 0.3,
          span: 0.3,
          dash: const [0.004, 0.008]),
    ],
    nodes: [
      for (var i = 0; i < 3; i++)
        _nd([top, left, right][i], 0.02, delay + 0.4 + i * 0.05, i * 1.3),
    ],
  );
}

/// Double-slit barrier: a horizontal line with two gaps.
LumiereLineArtSpec lumiereSlitBarrier({
  required double cx,
  required double y,
  required double width,
  required double gap,
  required double separation,
  double delay = 0,
  double alpha = 0.6,
}) {
  final a = cx - separation / 2;
  final b = cx + separation / 2;
  final segments = <List<double>>[
    [cx - width / 2, a - gap / 2],
    [a + gap / 2, b - gap / 2],
    [b + gap / 2, cx + width / 2],
  ];
  return LumiereLineArtSpec(
    paths: [
      for (var i = 0; i < segments.length; i++)
        _seg(Offset(segments[i][0], y), Offset(segments[i][1], y),
            width: 0.0026,
            alpha: alpha,
            delay: delay + i * 0.08,
            span: 0.3),
    ],
    nodes: [
      for (var i = 0; i < 2; i++)
        _nd(Offset([a, b][i], y), 0.022, delay + 0.35 + i * 0.05, i * 2),
    ],
  );
}

/// Default line art (rigs/base.ts standardArt): protractor halo +
/// viewfinder frame + scattered sparks.
LumiereLineArtSpec lumiereStandardArt({
  required double aspect,
  required double Function() random,
  double haloRadius = 0.3,
}) =>
    lumiereMergeSpecs([
      lumiereProtractorHalo(
          cx: aspect * 0.5, cy: 0.03, radius: haloRadius, alpha: 0.55),
      lumiereViewfinderFrame(
          aspect: aspect,
          left: 0.07,
          top: 0.21,
          right: 0.93,
          bottom: 0.8,
          delay: 0.1,
          alpha: 0.32),
      lumiereScatteredSparks(aspect: aspect, count: 16, random: random, delay: 0.3),
    ]);

/// Frame only + sparks (rigs/base.ts frameArt).
LumiereLineArtSpec lumiereFrameArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereViewfinderFrame(
          aspect: aspect,
          left: 0.07,
          top: 0.21,
          right: 0.93,
          bottom: 0.8,
          delay: 0.1,
          alpha: 0.28),
      lumiereScatteredSparks(aspect: aspect, count: 14, random: random, delay: 0.3),
    ]);

/// Lamp heads at the beam origins + sparks (rigs/stage.ts lampsArt).
/// [lamps] are (x, y, angle) in height units / radians.
LumiereLineArtSpec lumiereLampsArt({
  required double aspect,
  required double Function() random,
  required List<(double, double, double)> lamps,
}) =>
    lumiereMergeSpecs([
      for (var i = 0; i < lamps.length; i++)
        lumiereLampHead(
          lamps[i].$1,
          lamps[i].$2,
          lamps[i].$3,
          0.035,
          delay: i * 0.05,
        ),
      lumiereScatteredSparks(aspect: aspect, count: 10, random: random, delay: 0.3),
    ]);

// ---------------------------------------------------------------------------
// Diagrams (diagrams.ts) — windows
// ---------------------------------------------------------------------------

/// Cross window: frame + cross mullion.
LumiereLineArtSpec lumiereCrossWindow(
  double x,
  double y,
  double w,
  double h, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp([
          Offset(x, y),
          Offset(x + w, y),
          Offset(x + w, y + h),
          Offset(x, y + h),
          Offset(x, y),
        ], width: 0.002, alpha: 0.55, delay: delay),
        _seg(Offset(x + w / 2, y), Offset(x + w / 2, y + h),
            width: 0.0014, alpha: 0.45, delay: delay + 0.15),
        _seg(Offset(x, y + h / 2), Offset(x + w, y + h / 2),
            width: 0.0014, alpha: 0.45, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(x + w / 2, y + h / 2), 0.02, delay + 0.4)],
    );

/// Arch window: rectangular body + semicircular arch top.
LumiereLineArtSpec lumiereArchWindow(
  double x,
  double y,
  double w,
  double h, {
  double delay = 0,
}) {
  final r = w / 2;
  final top = y + r;
  return LumiereLineArtSpec(
    paths: [
      _lp([
        Offset(x, y + h),
        Offset(x, top),
        ...lumiereArcPoints(Offset(x + r, top), r, math.pi, 2 * math.pi, 40),
        Offset(x + w, y + h),
        Offset(x, y + h),
      ], width: 0.0018, alpha: 0.55, delay: delay),
      _seg(Offset(x + r, y), Offset(x + r, y + h),
          width: 0.001, alpha: 0.35, delay: delay + 0.2),
    ],
    nodes: [_nd(Offset(x + r, y + 0.01), 0.018, delay + 0.4)],
  );
}

/// Rose window: outer/inner rings, spokes and petals.
LumiereLineArtSpec lumiereRoseWindow(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    lumiereMergeSpecs([
      _concentric(cx, cy, [r, r * 0.62, r * 0.22],
          width: 0.0016, alpha: 0.55, delay: delay),
      _rays(cx, cy, r * 0.22, r, 12, 0, 2 * math.pi, delay + 0.2),
      LumiereLineArtSpec(
        paths: [
          for (var i = 0; i < 12; i++)
            _circle(
                cx + math.cos(i / 12 * 2 * math.pi) * r * 0.8,
                cy + math.sin(i / 12 * 2 * math.pi) * r * 0.8,
                r * 0.14,
                width: 0.0009,
                alpha: 0.35,
                delay: delay + 0.35 + i * 0.02),
        ],
        nodes: [_nd(Offset(cx, cy), 0.028, delay + 0.5)],
      ),
    ]);

/// Door slit: two door edges with a gap between them.
LumiereLineArtSpec lumiereDoorSlit(
  double cx,
  double top,
  double bottom,
  double gap, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(cx - gap / 2, top), Offset(cx - gap / 2, bottom),
            width: 0.0018, alpha: 0.55, delay: delay),
        _seg(Offset(cx + gap / 2, top), Offset(cx + gap / 2, bottom),
            width: 0.0018, alpha: 0.55, delay: delay + 0.05),
        _seg(Offset(cx - gap / 2 - 0.25, bottom),
            Offset(cx + gap / 2 + 0.25, bottom),
            width: 0.001, alpha: 0.35, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(cx, top + 0.02), 0.02, delay + 0.4)],
    );

/// Grid panel: frame + grid (or diagonal diamond grid).
LumiereLineArtSpec lumiereGridPanel(
  double x,
  double y,
  double w,
  double h,
  int cols,
  int rows, [
  bool diagonal = false,
  double delay = 0,
]) {
  final paths = <LumiereLinePath>[
    _lp([
      Offset(x, y),
      Offset(x + w, y),
      Offset(x + w, y + h),
      Offset(x, y + h),
      Offset(x, y),
    ], width: 0.0018, alpha: 0.5, delay: delay),
  ];
  if (diagonal) {
    final n = cols + rows;
    for (var i = 1; i < n; i++) {
      final t = i / n;
      paths.add(_seg(
          Offset(x + w * math.min(1, t * 2),
              y + h * math.max(0, t * 2 - 1)),
          Offset(x + w * math.max(0, t * 2 - 1),
              y + h * math.min(1, t * 2)),
          width: 0.0009,
          alpha: 0.32,
          delay: delay + 0.15,
          span: 0.25));
      paths.add(_seg(
          Offset(x + w * (1 - math.min(1, t * 2)),
              y + h * math.max(0, t * 2 - 1)),
          Offset(x + w * (1 - math.max(0, t * 2 - 1)),
              y + h * math.min(1, t * 2)),
          width: 0.0009,
          alpha: 0.32,
          delay: delay + 0.15,
          span: 0.25));
    }
  } else {
    for (var i = 1; i < cols; i++) {
      paths.add(_seg(Offset(x + w * i / cols, y),
          Offset(x + w * i / cols, y + h),
          width: 0.0009, alpha: 0.32, delay: delay + 0.15, span: 0.25));
    }
    for (var j = 1; j < rows; j++) {
      paths.add(_seg(Offset(x, y + h * j / rows),
          Offset(x + w, y + h * j / rows),
          width: 0.0009, alpha: 0.32, delay: delay + 0.15, span: 0.25));
    }
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Nave: a row of tall arch windows.
LumiereLineArtSpec lumiereTallWindows(
  double x0,
  double x1,
  double y,
  double h,
  int count, {
  double delay = 0,
}) =>
    lumiereMergeSpecs([
      for (var i = 0; i < count; i++)
        lumiereArchWindow(
          x0 + (x1 - x0) * (i + 0.5) / count - ((x1 - x0) / count) * 0.45 / 2,
          y,
          ((x1 - x0) / count) * 0.45,
          h,
          delay: delay + i * 0.07,
        ),
    ]);

// ---------------------------------------------------------------------------
// Diagrams — prisms
// ---------------------------------------------------------------------------

/// Shards: scattered small triangle chips.
LumiereLineArtSpec lumiereShards({
  required double aspect,
  required double Function() random,
  required int count,
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: List.generate(count, (i) {
        final cx = (0.1 + random() * 0.8) * aspect;
        final cy = 0.12 + random() * 0.76;
        final r = 0.025 + random() * 0.05;
        final a = random() * 2 * math.pi;
        final points = [0, 1, 2, 0]
            .map((k) => Offset(
                cx + math.cos(a + k * 2 * math.pi / 3) * r,
                cy +
                    math.sin(a + k * 2 * math.pi / 3) *
                        r *
                        (0.7 + random() * 0.6)))
            .toList();
        return _lp(points,
            width: 0.0014, alpha: 0.5, delay: delay + i * 0.04, span: 0.25);
      }),
    );

/// Emission spectrum lines: a row of vertical lines of varying height.
LumiereLineArtSpec lumiereSpectrumLines(
  double x0,
  double x1,
  double y,
  double h,
  double Function() random,
  int count, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[
    _seg(Offset(x0, y + h / 2), Offset(x1, y + h / 2),
        width: 0.001, alpha: 0.35, delay: delay),
  ];
  for (var i = 0; i < count; i++) {
    final x = x0 + (x1 - x0) * (0.05 + 0.9 * random());
    final k = 0.3 + random() * 0.7;
    paths.add(_seg(Offset(x, y + h / 2), Offset(x, y + h / 2 - h * k),
        width: 0.0012 + random() * 0.0012,
        alpha: 0.4 + k * 0.3,
        delay: delay + 0.1 + i * 0.03,
        span: 0.2));
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Cube beam splitter: square + diagonal splitting face.
LumiereLineArtSpec lumiereCubeSplitter(
  double cx,
  double cy,
  double size, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp([
          Offset(cx - size / 2, cy - size / 2),
          Offset(cx + size / 2, cy - size / 2),
          Offset(cx + size / 2, cy + size / 2),
          Offset(cx - size / 2, cy + size / 2),
          Offset(cx - size / 2, cy - size / 2),
        ], width: 0.002, alpha: 0.6, delay: delay),
        _seg(Offset(cx - size / 2, cy + size / 2),
            Offset(cx + size / 2, cy - size / 2),
            width: 0.0012, alpha: 0.45, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(cx, cy), 0.022, delay + 0.35)],
    );

/// Rainbow: two concentric arcs + a small circle.
LumiereLineArtSpec lumiereRainbowArcs(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp(lumiereArcPoints(Offset(cx, cy), r, math.pi * 1.08, math.pi * 1.92, 72),
            width: 0.0018, alpha: 0.5, delay: delay),
        _lp(
            lumiereArcPoints(
                Offset(cx, cy), r * 1.18, math.pi * 1.1, math.pi * 1.9, 72),
            width: 0.001,
            alpha: 0.3,
            delay: delay + 0.15,
            dash: const [0.006, 0.01]),
        _circle(cx, cy - r * 0.4, 0.03,
            width: 0.0012, alpha: 0.45, delay: delay + 0.3),
      ],
    );

// ---------------------------------------------------------------------------
// Diagrams — caustics
// ---------------------------------------------------------------------------

/// Glass cup: rim ellipse + body.
LumiereLineArtSpec lumiereGlassCup(
  double cx,
  double top,
  double w,
  double h, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp(lumiereEllipsePath(cx, top, w / 2, w * 0.12),
            width: 0.0016, alpha: 0.5, delay: delay),
        _lp([
          Offset(cx - w / 2, top),
          Offset(cx - w * 0.4, top + h),
          Offset(cx + w * 0.4, top + h),
          Offset(cx + w / 2, top),
        ], width: 0.0016, alpha: 0.5, delay: delay + 0.1),
        _lp(lumiereEllipsePath(cx, top + h, w * 0.4, w * 0.09, 0, 0, math.pi),
            width: 0.001, alpha: 0.35, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(cx - w * 0.3, top + h * 0.3), 0.016, delay + 0.35)],
    );

/// Ripples: flattened concentric ellipses.
LumiereLineArtSpec lumiereRipples(
  double cx,
  double cy,
  double r,
  int count, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        for (var i = 0; i < count; i++)
          _lp(
              lumiereEllipsePath(cx, cy, r * (i + 1) / count,
                  r * 0.3 * (i + 1) / count),
              width: 0.0012,
              alpha: 0.5 - i * 0.07,
              delay: delay + i * 0.08),
      ],
      nodes: [_nd(Offset(cx, cy), 0.02, delay + 0.3)],
    );

/// Waterline: a wavy horizontal line.
LumiereLineArtSpec lumiereWaterline(
  double aspect,
  double y,
  double amplitude,
  int waves, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp(
            List.generate(121, (i) {
              final x = i / 120 * aspect;
              return Offset(
                  x, y + math.sin(i / 120 * waves * 2 * math.pi) * amplitude);
            }),
            width: 0.0014,
            alpha: 0.45,
            delay: delay,
            span: 0.6),
      ],
    );

/// Magnifier: lens circle + handle.
LumiereLineArtSpec lumiereMagnifier(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _circle(cx, cy, r, width: 0.0022, alpha: 0.6, delay: delay),
        _circle(cx, cy, r * 0.9,
            width: 0.0009, alpha: 0.3, delay: delay + 0.1),
        _seg(Offset(cx + r * 0.7, cy + r * 0.7),
            Offset(cx + r * 1.6, cy + r * 1.6),
            width: 0.004, alpha: 0.5, delay: delay + 0.2),
      ],
    );

/// Crystal: hexagon + facet lines.
LumiereLineArtSpec lumiereCrystal(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) {
  final outer = List.generate(
      7,
      (i) => Offset(cx + math.cos(i * 2 * math.pi / 6) * r,
          cy + math.sin(i * 2 * math.pi / 6) * r * 1.3));
  return LumiereLineArtSpec(
    paths: [
      _lp(outer, width: 0.002, alpha: 0.55, delay: delay),
      for (var i = 0; i < 3; i++)
        _seg(outer[i], outer[i + 3],
            width: 0.0009, alpha: 0.3, delay: delay + 0.15 + i * 0.05),
    ],
    nodes: [
      for (var i = 0; i < 3; i++)
        _nd(outer[i * 2], 0.016, delay + 0.4, i.toDouble()),
    ],
  );
}

// ---------------------------------------------------------------------------
// Diagrams — optics
// ---------------------------------------------------------------------------

/// Lens: biconvex or biconcave outline + dashed optical axis.
LumiereLineArtSpec lumiereLens(
  double cx,
  double cy,
  double h,
  bool convex,
  double aspect, {
  double delay = 0,
}) {
  final bulge = h * 0.18;
  final top = Offset(cx, cy - h / 2);
  final bottom = Offset(cx, cy + h / 2);
  List<Offset> side(int sign) => lumiereCubicPoints(
        top,
        Offset(cx + sign * (convex ? bulge : -bulge * 0.2) + (convex ? 0 : sign * bulge * 0.6), cy - h / 4),
        Offset(cx + sign * (convex ? bulge : -bulge * 0.2) + (convex ? 0 : sign * bulge * 0.6), cy + h / 4),
        bottom,
        32,
      );
  final List<Offset> outline;
  if (convex) {
    outline = [...side(1), ...side(-1).reversed];
  } else {
    outline = [
      Offset(cx - bulge * 0.7, cy - h / 2),
      Offset(cx + bulge * 0.7, cy - h / 2),
      ...lumiereCubicPoints(
          Offset(cx + bulge * 0.7, cy - h / 2),
          Offset(cx + bulge * 0.1, cy - h / 4),
          Offset(cx + bulge * 0.1, cy + h / 4),
          Offset(cx + bulge * 0.7, cy + h / 2),
          24),
      Offset(cx - bulge * 0.7, cy + h / 2),
      ...lumiereCubicPoints(
          Offset(cx - bulge * 0.7, cy + h / 2),
          Offset(cx - bulge * 0.1, cy + h / 4),
          Offset(cx - bulge * 0.1, cy - h / 4),
          Offset(cx - bulge * 0.7, cy - h / 2),
          24),
    ];
  }
  return LumiereLineArtSpec(
    paths: [
      _lp(outline, width: 0.002, alpha: 0.6, delay: delay),
      _seg(Offset(aspect * 0.05, cy), Offset(aspect * 0.95, cy),
          width: 0.0009,
          alpha: 0.3,
          delay: delay + 0.1,
          span: 0.5,
          dash: const [0.008, 0.008]),
    ],
  );
}

/// A ray (polyline) with a sparkle at its end.
LumiereLineArtSpec lumiereRayPath(
  List<Offset> points, {
  double delay = 0,
  double span = 0.5,
}) =>
    LumiereLineArtSpec(
      paths: [_lp(points, width: 0.0014, alpha: 0.6, span: span, delay: delay)],
      nodes: [_nd(points.last, 0.016, delay + span, points.length.toDouble())],
    );

/// Focus mark: small cross + sparkle.
LumiereLineArtSpec lumiereFocusMark(
  double x,
  double y, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(x - 0.012, y), Offset(x + 0.012, y),
            width: 0.0012, alpha: 0.55, delay: delay),
        _seg(Offset(x, y - 0.012), Offset(x, y + 0.012),
            width: 0.0012, alpha: 0.55, delay: delay),
      ],
      nodes: [_nd(Offset(x, y), 0.024, delay + 0.3)],
    );

/// Plane mirror: thick line, back hatching, dashed normal and an angle arc.
LumiereLineArtSpec lumiereMirror(
  double cx,
  double cy,
  double length,
  double angle, {
  double delay = 0,
}) {
  final dx = math.cos(angle) * length / 2;
  final dy = math.sin(angle) * length / 2;
  final nx = -math.sin(angle);
  final ny = math.cos(angle);
  final paths = <LumiereLinePath>[
    _seg(Offset(cx - dx, cy - dy), Offset(cx + dx, cy + dy),
        width: 0.003, alpha: 0.6, delay: delay),
  ];
  for (var i = 0; i < 10; i++) {
    final t = -0.45 + i / 9 * 0.9;
    final bx = cx + dx * 2 * t;
    final by = cy + dy * 2 * t;
    paths.add(_seg(Offset(bx, by),
        Offset(bx + nx * 0.015 - dx * 0.04, by + ny * 0.015 - dy * 0.04),
        width: 0.0008,
        alpha: 0.3,
        delay: delay + 0.2 + i * 0.01,
        span: 0.1));
  }
  paths.add(_seg(Offset(cx, cy),
      Offset(cx - nx * length * 0.5, cy - ny * length * 0.5),
      width: 0.0009,
      alpha: 0.35,
      delay: delay + 0.25,
      dash: const [0.006, 0.006]));
  paths.add(_lp(
      lumiereArcPoints(Offset(cx, cy), length * 0.12,
          math.atan2(-ny, -nx) - 0.5, math.atan2(-ny, -nx) + 0.5, 20),
      width: 0.0009,
      alpha: 0.4,
      delay: delay + 0.35));
  return LumiereLineArtSpec(paths: paths);
}

/// Medium interface: a horizontal line with hatching below.
LumiereLineArtSpec lumiereInterfaceLine(
  double aspect,
  double y, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(aspect * 0.06, y), Offset(aspect * 0.94, y),
            width: 0.002, alpha: 0.55, delay: delay, span: 0.5),
        for (var i = 0; i < 24; i++)
          _seg(
              Offset(aspect * (0.08 + i / 23 * 0.84), y + 0.01),
              Offset(aspect * (0.08 + i / 23 * 0.84) - 0.02, y + 0.04),
              width: 0.0008,
              alpha: 0.22,
              delay: delay + 0.2 + i * 0.01,
              span: 0.1),
      ],
    );

/// Optical bench: a long ruler with ticks.
LumiereLineArtSpec lumiereRuler(
  double x0,
  double x1,
  double y,
  int ticks, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(x0, y), Offset(x1, y),
            width: 0.0016, alpha: 0.5, delay: delay, span: 0.5),
        for (var i = 0; i <= ticks; i++)
          _seg(
              Offset(x0 + (x1 - x0) * i / ticks, y),
              Offset(x0 + (x1 - x0) * i / ticks,
                  y + (i % 5 == 0 ? 0.02 : 0.01)),
              width: 0.0008,
              alpha: 0.4,
              delay: delay + 0.2 + i * 0.005,
              span: 0.08),
      ],
    );

/// Optical fiber: a curved double-line pipe.
LumiereLineArtSpec lumiereFiber(
  List<Offset> points,
  double thickness, {
  double delay = 0,
}) {
  final center = lumiereCubicPoints(points[0], points[1], points[2], points[3], 60);
  List<Offset> offset(int sign) => center.asMap().entries.map((e) {
        final i = e.key;
        final p = e.value;
        final p0 = center[math.max(0, i - 1)];
        final p1 = center[math.min(center.length - 1, i + 1)];
        final dx = p1.dx - p0.dx;
        final dy = p1.dy - p0.dy;
        final len = math.sqrt(dx * dx + dy * dy);
        final l = len == 0 ? 1.0 : len;
        return Offset(p.dx - dy / l * thickness * sign,
            p.dy + dx / l * thickness * sign);
      }).toList();
  return LumiereLineArtSpec(
    paths: [
      _lp(offset(1), width: 0.0014, alpha: 0.5, delay: delay, span: 0.6),
      _lp(offset(-1),
          width: 0.0014, alpha: 0.5, delay: delay + 0.05, span: 0.6),
    ],
    nodes: [_nd(center.last, 0.024, delay + 0.6)],
  );
}

/// Pinhole box: a box with a small hole and an inverted arrow image.
LumiereLineArtSpec lumierePinholeBox(
  double cx,
  double cy,
  double w,
  double h, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp([
          Offset(cx - w / 2, cy - h / 2),
          Offset(cx + w / 2, cy - h / 2),
          Offset(cx + w / 2, cy + h / 2),
          Offset(cx - w / 2, cy + h / 2),
          Offset(cx - w / 2, cy - h / 2),
        ], width: 0.0018, alpha: 0.5, delay: delay),
        _seg(Offset(cx - w / 2 - 0.25, cy - h * 0.35),
            Offset(cx - w / 2 - 0.25, cy + h * 0.35),
            width: 0.0016, alpha: 0.45, delay: delay + 0.1),
        _seg(Offset(cx + w / 2 - 0.02, cy + h * 0.28),
            Offset(cx + w / 2 - 0.02, cy - h * 0.28),
            width: 0.0014,
            alpha: 0.4,
            delay: delay + 0.3,
            dash: const [0.005, 0.005]),
        _seg(Offset(cx - w / 2 - 0.25, cy - h * 0.35),
            Offset(cx + w / 2 - 0.02, cy + h * 0.28),
            width: 0.0008, alpha: 0.3, delay: delay + 0.2),
        _seg(Offset(cx - w / 2 - 0.25, cy + h * 0.35),
            Offset(cx + w / 2 - 0.02, cy - h * 0.28),
            width: 0.0008, alpha: 0.3, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(cx - w / 2, cy), 0.02, delay + 0.3)],
    );

// ---------------------------------------------------------------------------
// Diagrams — interference
// ---------------------------------------------------------------------------

/// Newton rings: concentric circles with sqrt-spaced radii.
LumiereLineArtSpec lumiereRings(
  double cx,
  double cy,
  double r,
  int count, {
  double delay = 0,
}) =>
    _concentric(
        cx,
        cy,
        List.generate(count, (i) => r * math.sqrt((i + 1) / count)),
        delay: delay);

/// Grating: a horizontal line with dense slits.
LumiereLineArtSpec lumiereGrating(
  double cx,
  double y,
  double width,
  int slits, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(cx - width / 2, y), Offset(cx + width / 2, y),
            width: 0.0022, alpha: 0.55, delay: delay),
        for (var i = 0; i < slits; i++)
          _seg(
              Offset(cx - width * 0.3 + width * 0.6 * i / math.max(1, slits - 1),
                  y - 0.01),
              Offset(cx - width * 0.3 + width * 0.6 * i / math.max(1, slits - 1),
                  y + 0.01),
              width: 0.0008,
              alpha: 0.4,
              delay: delay + 0.15 + i * 0.01,
              span: 0.1),
      ],
    );

/// Two point sources with their wavefront rings.
LumiereLineArtSpec lumiereTwoSources(
  double cx,
  double cy,
  double separation,
  double r, {
  double delay = 0,
}) =>
    lumiereMergeSpecs([
      _concentric(cx - separation / 2, cy, [r * 0.25, r * 0.5, r * 0.75, r],
          alpha: 0.3, delay: delay),
      _concentric(cx + separation / 2, cy, [r * 0.25, r * 0.5, r * 0.75, r],
          alpha: 0.3, delay: delay + 0.1),
      LumiereLineArtSpec(nodes: [
        _nd(Offset(cx - separation / 2, cy), 0.024, 0.3),
        _nd(Offset(cx + separation / 2, cy), 0.024, 0.35, 1),
      ]),
    ]);

/// Moire: two sets of fine parallel lines, the second slightly rotated.
LumiereLineArtSpec lumiereMoire(
  double cx,
  double cy,
  double size,
  int count,
  double rotation, {
  double delay = 0,
}) {
  List<LumiereLinePath> set(double angle, double d) =>
      List.generate(count, (i) {
        final t = -0.5 + i / (count - 1);
        final ox = math.cos(angle + math.pi / 2) * t * size;
        final oy = math.sin(angle + math.pi / 2) * t * size;
        return _seg(
            Offset(cx + ox - math.cos(angle) * size / 2,
                cy + oy - math.sin(angle) * size / 2),
            Offset(cx + ox + math.cos(angle) * size / 2,
                cy + oy + math.sin(angle) * size / 2),
            width: 0.0008,
            alpha: 0.3,
            delay: d + i * 0.008,
            span: 0.15);
      });
  return LumiereLineArtSpec(
      paths: [...set(0, delay), ...set(rotation, delay + 0.2)]);
}

/// Standing wave: symmetric sine curves (nodes and antinodes).
LumiereLineArtSpec lumiereStandingWave(
  double x0,
  double x1,
  double y,
  double amplitude,
  int loops, {
  double delay = 0,
}) {
  const ks = [-1.0, -0.5, 0.5, 1.0];
  return LumiereLineArtSpec(
    paths: [
      for (var j = 0; j < ks.length; j++)
        _lp(
            List.generate(121, (i) {
              final t = i / 120;
              return Offset(x0 + (x1 - x0) * t,
                  y + math.sin(t * loops * math.pi) * amplitude * ks[j]);
            }),
            width: 0.0012,
            alpha: 0.35 + ks[j].abs() * 0.2,
            delay: delay + j * 0.06,
            span: 0.5),
    ],
    nodes: [
      for (var i = 0; i <= loops; i++)
        _nd(Offset(x0 + (x1 - x0) * i / loops, y), 0.014, delay + 0.5,
            i.toDouble()),
    ],
  );
}

/// Polarizers: two discs with parallel lines inside, the second rotated.
LumiereLineArtSpec lumierePolarizers(
  double cx,
  double cy,
  double r,
  double gap,
  double rotation, {
  double delay = 0,
}) {
  List<LumiereLinePath> disc(double x, double angle, double d) {
    final out = <LumiereLinePath>[
      _circle(x, cy, r, width: 0.0016, alpha: 0.5, delay: d),
    ];
    for (var i = 0; i < 7; i++) {
      final t = -0.75 + i / 6 * 1.5;
      final half = math.sqrt(math.max(0, 1 - t * t)) * r;
      final ox = -math.sin(angle) * t * r;
      final oy = math.cos(angle) * t * r;
      out.add(_seg(
          Offset(x + ox - math.cos(angle) * half,
              cy + oy - math.sin(angle) * half),
          Offset(x + ox + math.cos(angle) * half,
              cy + oy + math.sin(angle) * half),
          width: 0.0008,
          alpha: 0.3,
          delay: d + 0.15 + i * 0.02,
          span: 0.15));
    }
    return out;
  }

  return LumiereLineArtSpec(paths: [
    ...disc(cx - gap / 2, 0, delay),
    ...disc(cx + gap / 2, rotation, delay + 0.2),
  ]);
}

// ---------------------------------------------------------------------------
// Diagrams — botany
// ---------------------------------------------------------------------------

/// Big leaf: outline, midrib and side veins.
LumiereLineArtSpec lumiereBigLeaf(
  double cx,
  double cy,
  double length,
  double angle, {
  double delay = 0,
}) {
  final d = Offset(math.cos(angle), math.sin(angle));
  final n = Offset(-d.dy, d.dx);
  Offset at(double along, double across) => Offset(
      cx + d.dx * length * (along - 0.5) + n.dx * across,
      cy + d.dy * length * (along - 0.5) + n.dy * across);
  final bulge = length * 0.3;
  final paths = <LumiereLinePath>[
    _lp(lumiereCubicPoints(at(0, 0), at(0.3, bulge), at(0.75, bulge * 0.8),
        at(1, 0), 48),
        width: 0.002, alpha: 0.6, delay: delay, span: 0.4),
    _lp(lumiereCubicPoints(at(0, 0), at(0.3, -bulge), at(0.75, -bulge * 0.8),
        at(1, 0), 48),
        width: 0.002, alpha: 0.6, delay: delay + 0.05, span: 0.4),
    _lp([at(-0.12, 0), at(1, 0)],
        width: 0.0014, alpha: 0.5, delay: delay + 0.15, span: 0.4),
  ];
  for (var v = 1; v <= 6; v++) {
    final f = v / 7.5;
    for (final s in [1, -1]) {
      paths.add(_lp(
          lumiereCubicPoints(at(f, 0), at(f + 0.05, s * bulge * 0.3),
              at(f + 0.1, s * bulge * 0.55),
              at(f + 0.15, s * bulge * (0.8 - f * 0.35)), 16),
          width: 0.0009,
          alpha: 0.4,
          delay: delay + 0.25 + v * 0.05,
          span: 0.18));
    }
  }
  return LumiereLineArtSpec(
      paths: paths, nodes: [_nd(at(1, 0), 0.026, delay + 0.6)]);
}

/// Canopy: branches hanging from the top, recursively forked.
LumiereLineArtSpec lumiereCanopy({
  required double aspect,
  required double Function() random,
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[];
  void grow(double x, double y, double angle, double length, int depth,
      double d) {
    final x1 = x + math.cos(angle) * length;
    final y1 = y + math.sin(angle) * length;
    paths.add(_seg(Offset(x, y), Offset(x1, y1),
        width: 0.0008 + depth * 0.0005,
        alpha: 0.3 + depth * 0.08,
        delay: d,
        span: 0.2));
    if (depth <= 0) return;
    grow(x1, y1, angle - 0.35 - random() * 0.3, length * 0.72, depth - 1,
        d + 0.08);
    grow(x1, y1, angle + 0.35 + random() * 0.3, length * 0.72, depth - 1,
        d + 0.08);
  }

  for (var i = 0; i < 4; i++) {
    final fx = [0.08, 0.35, 0.65, 0.92][i];
    grow(fx * aspect, -0.02, math.pi / 2 + (random() - 0.5) * 0.6, 0.14, 4,
        delay + i * 0.05);
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Fern curl: logarithmic spiral + leaflets.
LumiereLineArtSpec lumiereFernCurl(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) {
  final spiral = List.generate(140, (i) {
    final t = i / 139;
    final a = t * 2 * math.pi * 2.2;
    final rr = r * math.exp(-t * 2.4);
    return Offset(cx + math.cos(a) * rr, cy + math.sin(a) * rr);
  });
  final stem = [Offset(cx + r, cy), Offset(cx + r, cy + r * 2.2)];
  final leaflets = <LumiereLinePath>[];
  for (var i = 0; i < 9; i++) {
    final p = spiral[(i / 9 * 90).floor()];
    leaflets.add(_circle(p.dx, p.dy, 0.008 + (1 - i / 9) * 0.01,
        width: 0.0008, alpha: 0.35, delay: delay + 0.4 + i * 0.03, span: 0.1));
  }
  return LumiereLineArtSpec(paths: [
    _lp(stem, width: 0.0016, alpha: 0.5, delay: delay),
    _lp(spiral, width: 0.0016, alpha: 0.55, delay: delay + 0.1, span: 0.5),
    ...leaflets,
  ]);
}

/// Seed: ellipse seed + downward roots.
LumiereLineArtSpec lumiereSeedRoots(
  double cx,
  double cy,
  double Function() random, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[
    _lp(lumiereEllipsePath(cx, cy, 0.025, 0.035, 0.3),
        width: 0.002, alpha: 0.6, delay: delay),
  ];
  for (var i = 0; i < 6; i++) {
    final spread = (i - 2.5) * 0.05;
    paths.add(_lp(
        lumiereCubicPoints(
            Offset(cx, cy + 0.03),
            Offset(cx + spread * 0.4, cy + 0.08),
            Offset(cx + spread, cy + 0.12),
            Offset(cx + spread * 1.4 + (random() - 0.5) * 0.04,
                cy + 0.2 + random() * 0.06),
            24),
        width: 0.0009,
        alpha: 0.4,
        delay: delay + 0.2 + i * 0.05,
        span: 0.35));
  }
  return LumiereLineArtSpec(
      paths: paths, nodes: [_nd(Offset(cx, cy - 0.04), 0.03, delay + 0.2)]);
}

/// Bloom: a ring of petals around a center.
LumiereLineArtSpec lumiereBloom(
  double cx,
  double cy,
  double r,
  int petals, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[];
  for (var i = 0; i < petals; i++) {
    final a = i / petals * 2 * math.pi;
    final d = Offset(math.cos(a), math.sin(a));
    final n = Offset(-d.dy, d.dx);
    final tip = Offset(cx + d.dx * r, cy + d.dy * r);
    final w = r * 0.35;
    paths.add(_lp([
      ...lumiereCubicPoints(
          Offset(cx, cy),
          Offset(cx + d.dx * r * 0.4 + n.dx * w,
              cy + d.dy * r * 0.4 + n.dy * w),
          Offset(cx + d.dx * r * 0.9 + n.dx * w * 0.6,
              cy + d.dy * r * 0.9 + n.dy * w * 0.6),
          tip,
          20),
      ...lumiereCubicPoints(
          tip,
          Offset(cx + d.dx * r * 0.9 - n.dx * w * 0.6,
              cy + d.dy * r * 0.9 - n.dy * w * 0.6),
          Offset(cx + d.dx * r * 0.4 - n.dx * w,
              cy + d.dy * r * 0.4 - n.dy * w),
          Offset(cx, cy),
          20),
    ], width: 0.0016, alpha: 0.5, delay: delay + i * 0.05, span: 0.3));
  }
  paths.add(_circle(cx, cy, r * 0.12,
      width: 0.0012, alpha: 0.5, delay: delay + 0.4));
  return LumiereLineArtSpec(
      paths: paths, nodes: [_nd(Offset(cx, cy), 0.03, delay + 0.5)]);
}

/// Vine: an upward-climbing sine with tendrils.
LumiereLineArtSpec lumiereVine(
  double x,
  double bottom,
  double top,
  double amplitude,
  int turns, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp(
            List.generate(161, (i) {
              final t = i / 160;
              return Offset(
                  x + math.sin(t * turns * 2 * math.pi) * amplitude * (1 - t * 0.4),
                  bottom + (top - bottom) * t);
            }),
            width: 0.0016,
            alpha: 0.55,
            delay: delay,
            span: 0.7),
        _seg(Offset(x, bottom), Offset(x, top),
            width: 0.0008,
            alpha: 0.25,
            delay: delay + 0.1,
            span: 0.5,
            dash: const [0.005, 0.008]),
      ],
      nodes: [_nd(Offset(x, top), 0.024, delay + 0.7)],
    );

/// Microscope field: a big circle with cells inside.
LumiereLineArtSpec lumiereCells(
  double cx,
  double cy,
  double r,
  double Function() random,
  int count, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[
    _circle(cx, cy, r, width: 0.0022, alpha: 0.5, delay: delay),
  ];
  for (var i = 0; i < count; i++) {
    final a = random() * 2 * math.pi;
    final d = math.sqrt(random()) * r * 0.8;
    paths.add(_lp(
        lumiereEllipsePath(cx + math.cos(a) * d, cy + math.sin(a) * d,
            0.012 + random() * 0.012, 0.008 + random() * 0.008, random() * math.pi),
        width: 0.0009,
        alpha: 0.4,
        delay: delay + 0.15 + i * 0.02,
        span: 0.15));
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Molecule: a benzene ring + bonds.
LumiereLineArtSpec lumiereMolecule(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) {
  final hex = List.generate(
      7,
      (i) => Offset(cx + math.cos(i * 2 * math.pi / 6 + math.pi / 6) * r,
          cy + math.sin(i * 2 * math.pi / 6 + math.pi / 6) * r));
  return LumiereLineArtSpec(
    paths: [
      _lp(hex, width: 0.0018, alpha: 0.55, delay: delay),
      _circle(cx, cy, r * 0.55,
          width: 0.001, alpha: 0.35, delay: delay + 0.2),
      for (var i = 0; i < 3; i++)
        _seg(hex[i * 2],
            Offset(hex[i * 2].dx + (hex[i * 2].dx - cx) * 0.8,
                hex[i * 2].dy + (hex[i * 2].dy - cy) * 0.8),
            width: 0.0012, alpha: 0.45, delay: delay + 0.3 + i * 0.05),
    ],
    nodes: [
      for (var i = 0; i < 3; i++)
        _nd(
            Offset(hex[i * 2].dx + (hex[i * 2].dx - cx) * 0.8,
                hex[i * 2].dy + (hex[i * 2].dy - cy) * 0.8),
            0.02,
            delay + 0.45,
            i.toDouble()),
    ],
  );
}

// ---------------------------------------------------------------------------
// Diagrams — astral
// ---------------------------------------------------------------------------

/// Orbits: tilted concentric ellipses with a planet on each.
LumiereLineArtSpec lumiereOrbits(
  double cx,
  double cy,
  List<double> radii,
  double tilt,
  double flatten,
  double Function() random, {
  double delay = 0,
}) {
  final nodes = <LumiereLineNode>[_nd(Offset(cx, cy), 0.04, delay + 0.2)];
  for (var i = 0; i < radii.length; i++) {
    final r = radii[i];
    final a = random() * 2 * math.pi;
    final p = lumiereEllipsePath(cx, cy, r, r * flatten, tilt, a, a, 1).first;
    nodes.add(_nd(p, 0.018 + random() * 0.012, delay + 0.5 + i * 0.05,
        i.toDouble()));
  }
  return LumiereLineArtSpec(
    paths: [
      for (var i = 0; i < radii.length; i++)
        _lp(lumiereEllipsePath(cx, cy, radii[i], radii[i] * flatten, tilt),
            width: 0.0012,
            alpha: 0.45,
            delay: delay + i * 0.07,
            span: 0.5),
    ],
    nodes: nodes,
  );
}

/// Star trails: arcs around a celestial pole.
LumiereLineArtSpec lumiereStarTrails(
  double cx,
  double cy,
  double Function() random,
  int count,
  double maxR, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: List.generate(count, (i) {
        final r = maxR * (0.1 + random() * 0.9);
        final a = random() * 2 * math.pi;
        final span = 0.4 + random() * 0.8;
        return _lp(lumiereArcPoints(Offset(cx, cy), r, a, a + span, 24),
            width: 0.0008 + random() * 0.0008,
            alpha: 0.25 + random() * 0.3,
            delay: delay + i / count * 0.4,
            span: 0.3);
      }),
      nodes: [_nd(Offset(cx, cy), 0.03, delay + 0.1)],
    );

/// Sextant: 60-degree arc, radii and a sight line.
LumiereLineArtSpec lumiereSextant(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    lumiereMergeSpecs([
      LumiereLineArtSpec(
        paths: [
          _lp(lumiereArcPoints(Offset(cx, cy), r, math.pi * 0.33, math.pi * 0.67, 48),
              width: 0.002, alpha: 0.6, delay: delay),
          _seg(Offset(cx, cy),
              Offset(cx + math.cos(math.pi * 0.33) * r,
                  cy + math.sin(math.pi * 0.33) * r),
              width: 0.0014, alpha: 0.5, delay: delay + 0.1),
          _seg(Offset(cx, cy),
              Offset(cx + math.cos(math.pi * 0.67) * r,
                  cy + math.sin(math.pi * 0.67) * r),
              width: 0.0014, alpha: 0.5, delay: delay + 0.12),
          _seg(Offset(cx, cy),
              Offset(cx + math.cos(math.pi * 0.45) * r * 1.1,
                  cy + math.sin(math.pi * 0.45) * r * 1.1),
              width: 0.001,
              alpha: 0.45,
              delay: delay + 0.3,
              dash: const [0.006, 0.006]),
          _seg(Offset(cx - r * 0.9, cy - r * 0.2),
              Offset(cx + r * 0.2, cy - r * 0.05),
              width: 0.0009,
              alpha: 0.35,
              delay: delay + 0.35,
              dash: const [0.004, 0.006]),
        ],
        nodes: [_nd(Offset(cx, cy), 0.022, delay + 0.3)],
      ),
      _rays(cx, cy, r * 0.94, r, 30, math.pi * 0.33, math.pi * 0.67,
          delay + 0.2, 0.2, 0.4),
    ]);

/// Constellation: stars sorted by x, connected by lines.
LumiereLineArtSpec lumiereConstellation({
  required double aspect,
  required double Function() random,
  required int count,
  required List<double> region,
  double delay = 0,
}) {
  final x0 = region[0];
  final y0 = region[1];
  final x1 = region[2];
  final y1 = region[3];
  final stars = List.generate(
      count,
      (_) => Offset((x0 + random() * (x1 - x0)) * aspect,
          y0 + random() * (y1 - y0)));
  stars.sort((a, b) => a.dx.compareTo(b.dx));
  return LumiereLineArtSpec(
    paths: [
      for (var i = 1; i < stars.length; i++)
        _seg(stars[i - 1], stars[i],
            width: 0.001, alpha: 0.4, delay: delay + 0.2 + (i - 1) * 0.06, span: 0.2),
    ],
    nodes: [
      for (var i = 0; i < stars.length; i++)
        _nd(stars[i], 0.018 + random() * 0.016, delay + i * 0.05,
            i.toDouble()),
    ],
  );
}

/// Corona: a disc + radiating filaments of varying length.
LumiereLineArtSpec lumiereCorona(
  double cx,
  double cy,
  double r,
  double Function() random, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[
    _circle(cx, cy, r, width: 0.0024, alpha: 0.65, delay: delay),
  ];
  for (var i = 0; i < 40; i++) {
    final a = i / 40 * 2 * math.pi + random() * 0.05;
    final len = r * (0.25 + random() * 0.9);
    paths.add(_seg(
        Offset(cx + math.cos(a) * r * 1.05, cy + math.sin(a) * r * 1.05),
        Offset(cx + math.cos(a) * (r + len), cy + math.sin(a) * (r + len)),
        width: 0.0008,
        alpha: 0.25 + random() * 0.3,
        delay: delay + 0.2 + i / 40 * 0.3,
        span: 0.15));
  }
  return LumiereLineArtSpec(
      paths: paths,
      nodes: [_nd(Offset(cx + r * 0.7, cy - r * 0.7), 0.03, delay + 0.5)]);
}

/// Crescent moon: two arcs.
LumiereLineArtSpec lumiereCrescent(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp(lumiereArcPoints(Offset(cx, cy), r, math.pi * 0.35, math.pi * 1.65, 60),
            width: 0.002, alpha: 0.6, delay: delay),
        _lp(
            lumiereArcPoints(Offset(cx + r * 0.45, cy), r * 0.85,
                math.pi * 0.58, math.pi * 1.42, 60),
            width: 0.0012,
            alpha: 0.4,
            delay: delay + 0.15),
      ],
    );

/// Armillary sphere: tilted rings + an axis.
LumiereLineArtSpec lumiereArmillary(
  double cx,
  double cy,
  double r, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _circle(cx, cy, r, width: 0.002, alpha: 0.55, delay: delay),
        _lp(lumiereEllipsePath(cx, cy, r, r * 0.3),
            width: 0.0014, alpha: 0.45, delay: delay + 0.1),
        _lp(lumiereEllipsePath(cx, cy, r, r * 0.3, 0.41),
            width: 0.0014, alpha: 0.45, delay: delay + 0.15),
        _lp(lumiereEllipsePath(cx, cy, r * 0.3, r),
            width: 0.0012, alpha: 0.4, delay: delay + 0.2),
        _seg(
            Offset(cx - math.sin(0.41) * r * 1.25, cy - math.cos(0.41) * r * 1.25),
            Offset(cx + math.sin(0.41) * r * 1.25, cy + math.cos(0.41) * r * 1.25),
            width: 0.0012,
            alpha: 0.45,
            delay: delay + 0.3),
      ],
      nodes: [_nd(Offset(cx, cy), 0.03, delay + 0.3)],
    );

/// Meteors: diagonal light trails with a sparkle at the head.
LumiereLineArtSpec lumiereMeteors({
  required double aspect,
  required double Function() random,
  required int count,
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[];
  final nodes = <LumiereLineNode>[];
  for (var i = 0; i < count; i++) {
    final x = (0.2 + random() * 0.8) * aspect;
    final y = random() * 0.5;
    final len = 0.12 + random() * 0.25;
    final head = Offset(x - len * 0.8, y + len * 0.6);
    paths.add(_seg(Offset(x, y), head,
        width: 0.0012 + random() * 0.001,
        alpha: 0.45,
        delay: delay + i * 0.08,
        span: 0.2));
    nodes.add(_nd(head, 0.02, delay + i * 0.08 + 0.2, i.toDouble()));
  }
  return LumiereLineArtSpec(paths: paths, nodes: nodes);
}

// ---------------------------------------------------------------------------
// Diagrams — stage + common
// ---------------------------------------------------------------------------

/// Lamp head: a small trapezoid shade pointing along the beam.
LumiereLineArtSpec lumiereLampHead(
  double x,
  double y,
  double angle,
  double size, {
  double delay = 0,
}) {
  final d = Offset(math.cos(angle), math.sin(angle));
  final n = Offset(-d.dy, d.dx);
  final back = Offset(x - d.dx * size, y - d.dy * size);
  final corners = <Offset>[
    Offset(back.dx + n.dx * size * 0.35, back.dy + n.dy * size * 0.35),
    Offset(x + n.dx * size * 0.6, y + n.dy * size * 0.6),
    Offset(x - n.dx * size * 0.6, y - n.dy * size * 0.6),
    Offset(back.dx - n.dx * size * 0.35, back.dy - n.dy * size * 0.35),
  ];
  return LumiereLineArtSpec(
    paths: [_lp([...corners, corners[0]], width: 0.0018, alpha: 0.55, span: 0.3, delay: delay)],
  );
}

/// Curtains: folded drapes on both sides.
LumiereLineArtSpec lumiereCurtains(
  double aspect,
  double gap, {
  double delay = 0,
}) {
  final paths = <LumiereLinePath>[];
  for (final side in [-1, 1]) {
    for (var i = 0; i < 6; i++) {
      final base = aspect / 2 + side * (gap / 2 + i * 0.05);
      paths.add(_lp(
          List.generate(41, (k) {
            final t = k / 40;
            return Offset(base + math.sin(t * 5 + i) * 0.008 * side,
                -0.02 + t * 1.04);
          }),
          width: 0.001 + (5 - i) * 0.0002,
          alpha: 0.2 + (5 - i) * 0.05,
          delay: delay + i * 0.05,
          span: 0.5));
    }
  }
  return LumiereLineArtSpec(paths: paths);
}

/// Projector: side body + two film reels.
LumiereLineArtSpec lumiereProjector(
  double x,
  double y,
  double size, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _lp([
          Offset(x - size, y - size * 0.3),
          Offset(x, y - size * 0.3),
          Offset(x, y + size * 0.3),
          Offset(x - size, y + size * 0.3),
          Offset(x - size, y - size * 0.3),
        ], width: 0.0018, alpha: 0.55, delay: delay),
        _circle(x - size * 0.75, y - size * 0.65, size * 0.33,
            width: 0.0014, alpha: 0.5, delay: delay + 0.1),
        _circle(x - size * 0.25, y - size * 0.65, size * 0.33,
            width: 0.0014, alpha: 0.5, delay: delay + 0.15),
        _lp([
          Offset(x, y - size * 0.12),
          Offset(x + size * 0.18, y - size * 0.18),
          Offset(x + size * 0.18, y + size * 0.18),
          Offset(x, y + size * 0.12),
        ], width: 0.0014, alpha: 0.5, delay: delay + 0.2),
      ],
      nodes: [_nd(Offset(x + size * 0.18, y), 0.024, delay + 0.3)],
    );

/// Horizon line with short ticks.
LumiereLineArtSpec lumiereHorizon(
  double aspect,
  double y, {
  double delay = 0,
}) =>
    LumiereLineArtSpec(
      paths: [
        _seg(Offset(0, y), Offset(aspect, y),
            width: 0.0014, alpha: 0.4, delay: delay, span: 0.6),
        for (var i = 0; i < 16; i++)
          _seg(Offset(aspect * (i + 0.5) / 16, y),
              Offset(aspect * (i + 0.5) / 16, y + 0.012),
              width: 0.0008,
              alpha: 0.3,
              delay: delay + 0.3 + i * 0.01,
              span: 0.08),
      ],
    );

// ---------------------------------------------------------------------------
// Family custom specs
//
// The blueprint defines lineArt per profile kind (rigs/*.ts, ~77 overrides).
// This port composes the same visual language per family from the same
// diagrams, so each family reads as its own kind of line art. Per-kind
// exact specs are a follow-up (the engine accepts any spec).
// ---------------------------------------------------------------------------

/// Lattice custom: windows of several kinds.
LumiereLineArtSpec lumiereLatticeCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereCrossWindow(aspect * 0.08, 0.24, aspect * 0.22, 0.34),
      lumiereArchWindow(aspect * 0.42, 0.22, aspect * 0.16, 0.4, delay: 0.1),
      lumiereRoseWindow(aspect * 0.78, 0.42, 0.16, delay: 0.2),
      lumiereGridPanel(aspect * 0.1, 0.68, aspect * 0.24, 0.2, 4, 3,
          false, 0.15),
      lumiereScatteredSparks(aspect: aspect, count: 8, random: random, delay: 0.3),
    ]);

/// Prism custom: triangle, crystal, rainbow and shards.
LumiereLineArtSpec lumierePrismCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumierePrismTriangle(cx: aspect * 0.5, cy: 0.42, size: 0.3),
      lumiereCrystal(aspect * 0.16, 0.3, 0.09, delay: 0.15),
      lumiereRainbowArcs(aspect * 0.84, 0.86, 0.2, delay: 0.2),
      lumiereShards(aspect: aspect, random: random, count: 6, delay: 0.25),
    ]);

/// Caustic custom: glass cup, ripples, waterline and magnifier.
LumiereLineArtSpec lumiereCausticCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereGlassCup(aspect * 0.22, 0.2, 0.22, 0.3),
      lumiereRipples(aspect * 0.72, 0.72, 0.22, 4, delay: 0.12),
      lumiereWaterline(aspect, 0.86, 0.012, 5, delay: 0.2),
      lumiereMagnifier(aspect * 0.78, 0.28, 0.08, delay: 0.25),
      lumiereScatteredSparks(aspect: aspect, count: 6, random: random, delay: 0.3),
    ]);

/// Optics custom: lens, mirror, focus marks and a ray path.
LumiereLineArtSpec lumiereOpticsCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereLens(aspect * 0.5, 0.42, 0.5, true, aspect),
      lumiereMirror(aspect * 0.16, 0.72, 0.2, -0.5, delay: 0.15),
      lumiereFocusMark(aspect * 0.82, 0.3, delay: 0.2),
      lumiereRayPath([
        Offset(aspect * 0.06, 0.2),
        Offset(aspect * 0.42, 0.42),
        Offset(aspect * 0.86, 0.24),
      ], delay: 0.25),
      lumiereInterfaceLine(aspect, 0.88, delay: 0.3),
    ]);

/// Wave custom: rings, grating, standing wave and two sources.
LumiereLineArtSpec lumiereWaveCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereRings(aspect * 0.5, 0.4, 0.22, 5),
      lumiereGrating(aspect * 0.5, 0.72, 0.5, 14, delay: 0.12),
      lumiereStandingWave(aspect * 0.14, aspect * 0.86, 0.86, 0.05, 4,
          delay: 0.2),
      lumiereTwoSources(aspect * 0.78, 0.24, 0.12, 0.1, delay: 0.25),
      lumiereScatteredSparks(aspect: aspect, count: 6, random: random, delay: 0.3),
    ]);

/// Botany custom: sprout, big leaf, bloom and vine.
LumiereLineArtSpec lumiereBotanyCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereSprout(cx: aspect * 0.2, baseY: 0.82, size: 0.24),
      lumiereBigLeaf(aspect * 0.72, 0.32, 0.3, -0.5, delay: 0.12),
      lumiereBloom(aspect * 0.82, 0.78, 0.09, 6, delay: 0.2),
      lumiereVine(aspect * 0.08, 0.95, 0.3, 0.03, 3, delay: 0.25),
      lumiereCanopy(aspect: aspect, random: random, delay: 0.3),
    ]);

/// Astral custom: orbits, constellation, corona and crescent.
LumiereLineArtSpec lumiereAstralCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereOrbits(aspect * 0.5, 0.42, [0.12, 0.2, 0.28], 0.35, 0.4, random),
      lumiereConstellation(
          aspect: aspect,
          random: random,
          count: 7,
          region: [0.08, 0.1, 0.92, 0.9],
          delay: 0.15),
      lumiereCorona(aspect * 0.82, 0.2, 0.07, random, delay: 0.25),
      lumiereCrescent(aspect * 0.16, 0.2, 0.08, delay: 0.3),
      lumiereStarTrails(aspect * 0.5, 0.5, random, 8, 0.3, delay: 0.3),
    ]);

/// Stage custom: curtains, projector and a lamp head.
LumiereLineArtSpec lumiereStageCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereCurtains(aspect, 0.5),
      lumiereProjector(aspect * 0.88, 0.82, 0.09, delay: 0.15),
      lumiereScatteredSparks(aspect: aspect, count: 10, random: random, delay: 0.3),
    ]);

/// Motes custom: horizon + sparks (the motes family is mostly particles).
LumiereLineArtSpec lumiereMotesCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereHorizon(aspect, 0.8),
      lumiereScatteredSparks(aspect: aspect, count: 18, random: random, delay: 0.2),
    ]);

/// Zenith custom: a second halo + frame + sparks (zenith-halo/twin/well).
LumiereLineArtSpec lumiereZenithCustomArt({
  required double aspect,
  required double Function() random,
}) =>
    lumiereMergeSpecs([
      lumiereProtractorHalo(
          cx: aspect * 0.5, cy: 0.03, radius: 0.3, alpha: 0.55),
      lumiereProtractorHalo(
          cx: aspect * 0.5,
          cy: 0.03,
          radius: 0.18,
          alpha: 0.4,
          delay: 0.15),
      lumiereViewfinderFrame(
          aspect: aspect,
          left: 0.07,
          top: 0.21,
          right: 0.93,
          bottom: 0.8,
          delay: 0.1,
          alpha: 0.3),
      lumiereScatteredSparks(aspect: aspect, count: 12, random: random, delay: 0.3),
    ]);

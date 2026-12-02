import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:panghu_music/features/folia/hanabi_collage.dart';
import 'package:panghu_music/features/folia/hanabi_particles.dart';

// Folia hanabi environment (6-layer parallax) + overlay four elements.
// Blueprint evidence (read-only):
//   hanabi/mg/ambient.ts:14-21,23-25,39-69,105-115,134-206,217-237,240-298
//   hanabi/overlay.ts:12-74
// No existing file is modified; the main session integrates these APIs.

const double _kHanabiTau = math.pi * 2;
const Color _kHanabiWhite = Color(0xFFFFFFFF);
const Color _kHanabiGold = Color(0xFFFFC760);
const Color _kHanabiSmokeTint = Color(0xFF9AA0B4);
const List<Color> _kPaletteSparkColors = <Color>[
  Color(0xFFFFB3D1),
  Color(0xFFB8F2E6),
  Color(0xFFFFF1A8),
];

double _clamp01(double v) {
  if (!v.isFinite || v <= 0) return 0;
  return v >= 1 ? 1 : v;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

int _imul32(int a, int b) =>
    (((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF);

int _fnv1a(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = _imul32(hash, 0x01000193);
  }
  return hash & 0xFFFFFFFF;
}

double Function() _mulberry32(int seed) {
  var state = seed & 0xFFFFFFFF;
  return () {
    state = (state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _imul32(state ^ (state >> 15), 1 | state);
    t = (t + _imul32(t ^ (t >> 7), 61 | t)) ^ t;
    return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0;
  };
}

double _hash01(int x, int seed) {
  var h = seed ^ _imul32(x + 0x9E3779B9, 0x85EBCA6B);
  h ^= h >> 16;
  h = _imul32(h, 0x7FEB352D);
  h ^= h >> 15;
  h = _imul32(h, 0x846CA68B);
  h ^= h >> 16;
  return (h & 0xFFFFFFFF) / 4294967296.0;
}

double _wrap(double value, double span) {
  final s = span <= 0 ? 1.0 : span;
  return ((value % s) + s) % s;
}

double _parallaxY(
  double y0,
  double rise,
  double parallax,
  double drift,
  double height,
  double margin,
) {
  return _wrap(y0 + rise * parallax + drift + margin, height + margin * 2) -
      margin;
}

Color _mixColor(Color a, Color b, double t) {
  final k = _clamp01(t);
  final ar = (a.r * 255).round();
  final ag = (a.g * 255).round();
  final ab = (a.b * 255).round();
  final br = (b.r * 255).round();
  final bg = (b.g * 255).round();
  final bb = (b.b * 255).round();
  return Color.fromARGB(
    255,
    _lerp(ar.toDouble(), br.toDouble(), k).round().clamp(0, 255),
    _lerp(ag.toDouble(), bg.toDouble(), k).round().clamp(0, 255),
    _lerp(ab.toDouble(), bb.toDouble(), k).round().clamp(0, 255),
  );
}

Color _sparkAt(List<Color> colors, int i) =>
    colors.isEmpty ? _kHanabiWhite : colors[i % colors.length];

/// One parallax dot or one spark of a distant burst, already resolved for the
/// requested frame. [layer] follows ambient.ts:14-21: 0 starsFar, 1 starsNear,
/// 2 smoke, 3 distant, 4 embers, 5 bokeh.
@immutable
class HanabiAmbientSpec {
  const HanabiAmbientSpec({
    required this.x,
    required this.y,
    required this.depth,
    required this.brightness,
    required this.phase,
    required this.color,
    required this.layer,
    required this.size,
    this.rotation = 0,
    this.distantFirework = false,
    this.burstIndex = 0,
    this.burstPreset,
  });

  final double x;
  final double y;
  final double depth;
  final double brightness;
  final double phase;
  final Color color;
  final int layer;
  final double size;
  final double rotation;
  final bool distantFirework;
  final int burstIndex;
  final HanabiBurstPreset? burstPreset;

  bool get isFront => layer == 4 || layer == 5;
}

const List<double> hanabiAmbientParallax = <double>[
  0.2, // starsFar   ambient.ts:16
  0.42, // starsNear  ambient.ts:15
  0.3, // smoke      ambient.ts:17
  0.55, // distant    ambient.ts:18
  1.25, // embers     ambient.ts:19
  1.45, // bokeh      ambient.ts:20
];

const List<HanabiBurstPreset> _distantKinds = <HanabiBurstPreset>[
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

/// Distant-burst schedule, closed-form per `ambient.ts:39-69` / `:217-237`.
@immutable
class HanabiDistantBurstSpec {
  const HanabiDistantBurstSpec({
    required this.at,
    required this.x,
    required this.y0,
    required this.preset,
    required this.count,
    required this.radius,
    required this.duration,
    required this.squash,
    required this.rotation,
    required this.colors,
    required this.trail,
    required this.twinkle,
  });

  final double at;
  final double x;
  final double y0;
  final HanabiBurstPreset preset;
  final int count;
  final double radius;
  final double duration;
  final double squash;
  final double rotation;
  final List<int> colors;
  final double trail;
  final double twinkle;
}

/// Public, deterministic distant-burst planner (ambient.ts:39-69).
HanabiDistantBurstSpec planHanabiDistantBurst({
  required int seed,
  required int index,
  required double rate,
  required double startTime,
  required double width,
  required double span,
}) {
  final salt = _fnv1a('$seed') % 9973;
  double h(int i) => _hash01(index * 17 + i, salt + 0x37);
  final colors = <int>[
    (h(10) * 5).floor(),
    (h(11) * 5).floor(),
    (h(12) * 5).floor(),
  ];
  return HanabiDistantBurstSpec(
    at: startTime + (index + 0.1 + h(1) * 0.8) / rate,
    x: width * (0.06 + h(3) * 0.88),
    y0: span * h(4),
    preset: _distantKinds[(h(2) * _distantKinds.length).floor() %
        _distantKinds.length],
    count: 26 + (h(5) * 20).floor(),
    radius: 0.045 + h(8) * 0.045,
    duration: 2.6 * (0.75 + h(9) * 0.25),
    squash: 0.35 + h(6) * 0.65,
    rotation: (h(7) - 0.5) * 0.8,
    colors: colors,
    trail: 0.3 + h(13) * 0.4,
    twinkle: h(14) * 0.6,
  );
}

HanabiBurstPlan _distantBurstPlan(
  HanabiDistantBurstSpec burst, {
  required int seed,
  required int index,
  required double unit,
  required double amount,
  required List<Color> palette,
}) {
  final spec = hanabiBurstCatalog[burst.preset]!;
  final colors = palette.isEmpty ? <Color>[_kHanabiWhite] : palette;
  Color pick(int i) {
    final idx = i.clamp(0, colors.length - 1);
    return colors[idx];
  }

  return planHanabiBurst(
    preset: burst.preset,
    seed: seed ^ _imul32(index + 1, 2654435761),
    center: Offset(burst.x, burst.y0),
    color: pick(burst.colors[0]),
    unit: unit,
    scale: burst.radius / spec.radius,
    amount: burst.count / spec.count,
    birth: burst.at,
  );
}

/// 6-layer parallax environment, resolved for one frame.
/// Back = stars/smoke/distant bursts; front = embers/bokeh (ambient.ts:105-115).
/// [rise] is the scene rise in pixels; [energy] selects burst rate 0.08/0.2/0.35.
List<HanabiAmbientSpec> planHanabiAmbient({
  required double tSec,
  required Size size,
  required int seed,
  required double density,
  required double energy,
  required List<Color> palette,
}) {
  if (size.width <= 0 || size.height <= 0) return <HanabiAmbientSpec>[];
  final d = density.isFinite ? density.clamp(0.0, 2.0) : 0.0;
  if (d <= 0) return <HanabiAmbientSpec>[];

  final unit = math.min(size.width, size.height);
  final rng = _mulberry32(_fnv1a('$seed:ambient'));
  final margin = unit * 0.36;
  final span = size.height + margin * 2;
  final rise = tSec * unit * 0.01;
  final colors = palette.isEmpty ? <Color>[_kHanabiWhite] : palette;
  final items = <HanabiAmbientSpec>[];

  // Stage 0: starsFar + starsNear (ambient.ts:134-150).
  final starCount = (110 * d).round();
  for (var i = 0; i < starCount; i++) {
    final bright = rng() < 0.08;
    final depth = rng();
    final parallax = _lerp(hanabiAmbientParallax[0],
        hanabiAmbientParallax[1], depth);
    final x = rng() * size.width;
    final y0 = rng() * span;
    final side = unit *
        (bright ? 0.012 + rng() * 0.01 : 0.002 + rng() * 0.004);
    final alpha = bright ? 0.7 : 0.2 + rng() * 0.55;
    final freq = 0.15 + rng() * 0.7;
    final phase = rng() * _kHanabiTau;
    final y = _parallaxY(y0, rise, parallax, 0, size.height, margin);
    final twinkle = 0.55 + 0.45 * math.sin(tSec * freq * _kHanabiTau + phase);
    final brightness = alpha * twinkle;
    if (brightness <= 0.004 || y < -side || y > size.height + side) continue;
    items.add(HanabiAmbientSpec(
      x: x,
      y: y,
      depth: depth,
      brightness: brightness,
      phase: phase,
      color: _mixColor(
        _kHanabiWhite,
        _sparkAt(colors, i),
        bright ? 0.4 : 0.25,
      ),
      layer: bright ? 1 : 0,
      size: side * (0.85 + 0.3 * twinkle),
    ));
  }

  // Stage 1: smoke (ambient.ts:163-175), cool grey tint, 0.8 crop already in size.
  final smokeCount = (5 * math.min(1.5, d)).round();
  for (var i = 0; i < smokeCount; i++) {
    final x0 = size.width * (0.1 + rng() * 0.8);
    final y0 = rng() * span;
    final side = unit * (0.6 + rng() * 0.5) * 0.8;
    final alpha = 0.035 + rng() * 0.035;
    final freq = 0.03 + rng() * 0.04;
    final phase = rng() * _kHanabiTau;
    final sway = unit * (0.05 + rng() * 0.08);
    final y = _parallaxY(
      y0,
      rise,
      hanabiAmbientParallax[2],
      -tSec * unit * 0.01,
      size.height,
      margin,
    );
    final x = x0 + math.sin(tSec * freq * _kHanabiTau + phase) * sway;
    final brightness = alpha;
    if (brightness <= 0.004 || y < -side || y > size.height + side) continue;
    items.add(HanabiAmbientSpec(
      x: x,
      y: y,
      depth: hanabiAmbientParallax[2],
      brightness: brightness,
      phase: phase,
      color: _mixColor(_sparkAt(colors, i), _kHanabiSmokeTint, 0.6),
      layer: 2,
      size: side * (1 + 0.1 * math.sin(tSec * 0.2 + phase)),
    ));
  }

  // Stage 2: embers (ambient.ts:176-189,261-267) — fade higher + quantized flicker.
  final emberCount = (40 * d).round();
  for (var i = 0; i < emberCount; i++) {
    final x0 = rng() * size.width;
    final y0 = rng() * span;
    final side = unit * (0.012 + rng() * 0.016);
    final alpha = 0.55 + rng() * 0.45;
    final parallax = hanabiAmbientParallax[4] + rng() * 0.1;
    final speed = unit * (0.05 + rng() * 0.12);
    final freq = 0.4 + rng() * 0.9;
    final phase = rng() * _kHanabiTau;
    final sway = unit * (0.008 + rng() * 0.02);
    final y = _parallaxY(
        y0, rise, parallax, -tSec * speed, size.height, margin);
    final flicker = _hash01((tSec * 14 + phase * 10).floor(),
            (phase * 1000).round()) <
        0.25
        ? 0.35
        : 1.0;
    final fade = 0.35 + 0.65 * _clamp01(y / size.height);
    final brightness = alpha * flicker * fade;
    if (brightness <= 0.004 || y < -side || y > size.height + side) continue;
    items.add(HanabiAmbientSpec(
      x: x0 + math.sin(tSec * freq * _kHanabiTau + phase) * sway,
      y: y,
      depth: parallax,
      brightness: brightness,
      phase: phase,
      color: _mixColor(_kHanabiGold, _sparkAt(colors, i), 0.3),
      layer: 4,
      size: side * (0.8 + 0.4 * flicker),
    ));
  }

  // Stage 3: bokeh (ambient.ts:190-202,269-272).
  final bokehCount = (6 * d).round();
  for (var i = 0; i < bokehCount; i++) {
    final x0 = rng() * size.width;
    final y0 = rng() * span;
    final side = unit * (0.08 + rng() * 0.1);
    final alpha = 0.06 + rng() * 0.08;
    final speed = unit * (0.01 + rng() * 0.02);
    final freq = 0.1 + rng() * 0.2;
    final phase = rng() * _kHanabiTau;
    final y = _parallaxY(
        y0,
        rise,
        hanabiAmbientParallax[5],
        -tSec * speed,
        size.height,
        margin);
    final brightness = alpha * (0.8 + 0.2 * math.sin(tSec * 0.5 + phase));
    if (brightness <= 0.004 || y < -side || y > size.height + side) continue;
    items.add(HanabiAmbientSpec(
      x: x0 + math.sin(tSec * freq * _kHanabiTau + phase) * unit * 0.02,
      y: y,
      depth: hanabiAmbientParallax[5],
      brightness: brightness,
      phase: phase,
      color: _sparkAt(colors, i + 2),
      layer: 5,
      size: side,
    ));
  }

  // Stage 4: real distant fireworks, planBurst at:39-69, drawn at :217-237.
  final rate = energy < 0.33 ? 0.08 : energy < 0.66 ? 0.2 : 0.35;
  final distantMax = (240 * math.min(1.5, d)).round();
  if (distantMax > 0) {
    final count = math.max(0, (tSec * rate).floor());
    final first = math.max(0, ((tSec - 2.6) * rate).floor() - 1);
    var used = 0;
    for (var k = first; k <= count && used < distantMax; k++) {
      final burst = planHanabiDistantBurst(
        seed: seed,
        index: k,
        rate: rate,
        startTime: 0,
        width: size.width,
        span: span,
      );
      if (tSec < burst.at || tSec > burst.at + burst.duration) continue;
      final plan = _distantBurstPlan(
        burst,
        seed: seed,
        index: k,
        unit: unit,
        amount: math.min(1.5, d),
        palette: colors,
      );
      final offsetY = _parallaxY(
        burst.y0,
        rise,
        hanabiAmbientParallax[3],
        0,
        size.height,
        margin,
      );
      final dy = offsetY - burst.y0;
      final ops = drawHanabiBursts(
        <HanabiBurstPlan>[plan],
        tSec: tSec,
        budget: distantMax - used,
        resolution: 1,
        detail: false,
      );
      for (final op in ops) {
        if (used >= distantMax) break;
        used++;
        final cx = op.rect.center.dx;
        final cy = op.rect.center.dy + dy;
        final side = math.max(op.rect.width, op.rect.height);
        if (op.alpha <= 0.004 || cy < -side || cy > size.height + side) {
          continue;
        }
        items.add(HanabiAmbientSpec(
          x: cx,
          y: cy,
          depth: hanabiAmbientParallax[3],
          brightness: op.alpha * 0.6,
          phase: op.rotation,
          color: op.tint,
          layer: 3,
          size: side,
          rotation: op.rotation,
          distantFirework: true,
          burstIndex: k,
          burstPreset: burst.preset,
        ));
      }
    }
  }

  return items;
}

void _drawAmbientItem(ui.Canvas canvas, HanabiAmbientSpec item) {
  if (item.brightness <= 0 || item.size <= 0) return;
  final paint = ui.Paint()
    ..color = item.color.withValues(alpha: item.brightness * item.color.a);
  if (item.distantFirework) {
    // Blueprint mg/ambient.ts:210-226 renders distant bursts as sprites
    // with the round dot/glow/star4/streak textures — never squares.
    // Previously this drew Rect.fromCircle (the circle's bounding square)
    // as a solid filled square, which read as hard gold/green squares and
    // diamonds (when rotated) all over the screen. Draw the blueprint's
    // dot instead: a round soft-edged dot (solid core fading to
    // transparent, same stops as mg/textures.ts drawDot). A circle is
    // rotation-invariant, so no save/rotate is needed.
    final r = item.size / 2;
    final center = ui.Offset(item.x, item.y);
    final base = item.color.withValues(alpha: item.brightness * item.color.a);
    final edge = math.max(0.0, 1 - 2 / math.max(1, r));
    final paint = ui.Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1,
        colors: <Color>[base, base, base.withValues(alpha: 0)],
        stops: <double>[0, edge, 1],
      ).createShader(ui.Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, paint);
    return;
  }
  if (item.layer == 0 || item.layer == 1) {
    canvas.drawCircle(ui.Offset(item.x, item.y), item.size / 2, paint);
  } else {
    canvas.drawOval(
      ui.Rect.fromCenter(
        center: ui.Offset(item.x, item.y),
        width: item.size,
        height: item.size * 0.6,
      ),
      paint,
    );
  }
}

/// Paint the back (stars/smoke/distant fireworks) or front (embers/bokeh)
/// render group; split matches ambient.ts:105-115.
void paintHanabiAmbient(
  ui.Canvas canvas,
  List<HanabiAmbientSpec> items, {
  required bool front,
}) {
  for (final item in items) {
    if (item.isFront != front) continue;
    _drawAmbientItem(canvas, item);
  }
}

/// Draw the four static overlay elements at `overlay.ts:23-70`.
/// Coordinates are derived from [size] and [unit] only; beat/credits have no
/// effect. Text uses the existing hanabi frame painter so glyph layout matches
/// the stage, while radii, alphas and weights follow the blueprint exactly.
void paintHanabiOverlay(
  ui.Canvas canvas,
  Size size, {
  required Color accent,
  required Color ink,
  required Color paper,
  required double unit,
}) {
  if (size.width <= 0 || size.height <= 0 || unit <= 0) return;
  final w = size.width;
  final h = size.height;
  final padX = math.max(w * 0.07, unit * 0.06);
  final padY = math.max(h * 0.08, unit * 0.06);
  final line = math.max(1.2, unit / 640);

  // Seal (overlay.ts:31-42): blocks[0]=accent, ring=ink, text=ink.
  final seal = unit * 0.024;
  final sealCenter = Offset(padX + seal, padY + seal);
  canvas.drawCircle(
    sealCenter,
    seal,
    ui.Paint()..color = accent.withValues(alpha: 0.85 * accent.a),
  );
  canvas.drawCircle(
    sealCenter,
    seal * 1.28,
    ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = line
      ..color = ink.withValues(alpha: 0.5 * ink.a),
  );
  _drawHanabiOverlayText(
    canvas,
    hanabiFrameSealText,
    sealCenter,
    TextStyle(
      color: ink,
      fontSize: seal * 0.66,
      fontWeight: ui.FontWeight.w700,
      letterSpacing: -seal * 0.04,
    ),
  );

  // Right vertical HANABI (overlay.ts:45-58): letters paper@0.55, stem@0.35.
  final letterSize = unit * 0.017;
  for (var i = 0; i < hanabiFrameVerticalText.length; i++) {
    _drawHanabiOverlayText(
      canvas,
      hanabiFrameVerticalText[i],
      Offset(w - padX, padY + letterSize * (0.6 + i * 1.5)),
      TextStyle(
        color: paper.withValues(alpha: 0.55 * paper.a),
        fontSize: letterSize,
        fontWeight: ui.FontWeight.w700,
      ),
    );
  }
  final stemTop = padY + letterSize * (0.6 + 6 * 1.5);
  canvas.drawLine(
    Offset(w - padX, stemTop),
    Offset(w - padX, stemTop + unit * 0.08),
    ui.Paint()
      ..strokeWidth = line
      ..color = paper.withValues(alpha: 0.35 * paper.a),
  );

  // Bottom-left three dots @0.85 + line @0.35 (overlay.ts:61-65).
  final dotY = h - padY;
  for (var i = 0; i < 3; i++) {
    final color = _kPaletteSparkColors[i];
    canvas.drawCircle(
      Offset(padX + i * unit * 0.018, dotY),
      unit * 0.0055,
      ui.Paint()..color = color.withValues(alpha: 0.85 * color.a),
    );
  }
  canvas.drawLine(
    Offset(padX + unit * 0.05, dotY),
    Offset(padX + unit * 0.16, dotY),
    ui.Paint()
      ..strokeWidth = line
      ..color = paper.withValues(alpha: 0.35 * paper.a),
  );

  // Bottom-right L bracket (overlay.ts:68-70): accent @0.6, width line*1.4.
  final arm = unit * 0.035;
  canvas.drawPath(
    Path()
      ..moveTo(w - padX - arm, dotY)
      ..lineTo(w - padX, dotY)
      ..lineTo(w - padX, dotY - arm),
    ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = line * 1.4
      ..color = accent.withValues(alpha: 0.6 * accent.a),
  );
}

void _drawHanabiOverlayText(
  ui.Canvas canvas,
  String text,
  Offset center,
  TextStyle style,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Blueprint: temperaPalette.ts:34-35 — fixed paper -> ink mix positions.
const List<double> temperaToneStops = <double>[0.12, 0.3, 0.52, 0.72];

/// Blueprint: temperaPalette.ts:142 — cover hue share in gradient mode.
const double temperaThemeHueMix = 0.32;

/// Blueprint: temperaPalette.ts:53 — minimum ink/paper luminance gap.
const int temperaMinInkContrast = 96;

/// One static composition primitive with BlockItem animation metadata.
///
/// Geometry (polygon / ellipse / holes) is in **pixel** coordinates obtained by
/// multiplying the normalized viewport fractions (0..1) by `size`; there is no
/// safe-area. `enterDX`/`enterDY` remain viewport fractions, `delayFraction`/
/// `spanFraction` are shares of the shot duration (never seconds), `driftPhase`
/// is a normalized phase (multiply by 2*pi when animating).
class TemperaGeoShape {
  const TemperaGeoShape({
    required this.polygon,
    required this.holes,
    required this.color,
    required this.hatch,
    required this.enterDX,
    required this.enterDY,
    required this.delayFraction,
    required this.spanFraction,
    required this.drift,
    required this.driftPhase,
    required this.grow,
    required this.tone,
    required this.hatchAngle,
    required this.hatchSpacing,
    required this.hatchWidth,
    this.ellipseCenter,
    this.ellipseRadiusX,
    this.ellipseRadiusY,
    this.decor = false,
  }) : assert(tone >= 0 && tone < 4, 'tone must index TEMPERA_TONE_STOPS');

  /// Empty when this primitive is an ellipse instead of a polygon.
  final List<Offset> polygon;
  final Offset? ellipseCenter;
  final double? ellipseRadiusX;
  final double? ellipseRadiusY;

  /// Real polygon point lists; the painter fills with EvenOdd / Path.difference
  /// and the lyric layout avoids these regions.
  final List<List<Offset>> holes;
  final Color color;
  final bool hatch;

  // BlockItem metadata (temperaBlocks.ts:42-55, 69-84).
  final double enterDX;
  final double enterDY;
  final double delayFraction;
  final double spanFraction;
  final double drift;
  final double driftPhase;
  final double grow;
  final int tone;

  // buildHatchSpec (temperaHatch.ts:32-41), in pixels.
  final double hatchAngle;
  final double hatchSpacing;
  final double hatchWidth;

  /// True for overlay marks suppressed by `showDecor: false`.
  final bool decor;
}

/// Result of one deterministic geometry build.
class TemperaGeoComposition {
  const TemperaGeoComposition({
    required this.shapes,
    required this.ink,
    required this.paper,
    required this.accent,
    required this.resolvedKind,
    required this.colorMode,
    required this.flowAngle,
    required this.size,
    required this.gradient,
  });

  final List<TemperaGeoShape> shapes;
  final Color ink;
  final Color paper;
  final Color accent;
  final String resolvedKind;
  final String colorMode;
  final double flowAngle;
  final Size size;

  /// Four ramp colors in gradient mode, empty otherwise.
  final List<Color> gradient;
}

// ---------------------------------------------------------------------------
// Deterministic hashing: local copies of the blueprint FNV-1a / imul / hash01
// (visualizerSeedHash.ts:7-24, tempera_stage.dart:149-169). No cross-import.
// ---------------------------------------------------------------------------

int _imul(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

int _fnv1a(String value) {
  var hash = 2166136261;
  for (var i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = _imul(hash, 16777619);
  }
  return hash & 0xFFFFFFFF;
}

int _mixVisualizerSeed(int seed, int salt) =>
    _imul((seed ^ salt) & 0xFFFFFFFF, 2654435761) & 0xFFFFFFFF;

double _hash01(int seed, int index, int salt) =>
    _mixVisualizerSeed((seed + _imul(index + 1, 97)) & 0xFFFFFFFF, salt) /
    4294967296.0;

// ---------------------------------------------------------------------------
// Color ladder (temperaPalette.ts:34-35, 37-119, 142-224).
// ---------------------------------------------------------------------------

// Color.r/g/b are Float32 and deprecated in newer Flutter; use the stable
// 8-bit ARGB integer representation instead (same as Color.toARGB32).
int _r(Color c) => (c.toARGB32() >> 16) & 0xFF;
int _g(Color c) => (c.toARGB32() >> 8) & 0xFF;
int _b(Color c) => c.toARGB32() & 0xFF;

double _luminance(Color c) =>
    _r(c) * 0.2126 + _g(c) * 0.7152 + _b(c) * 0.0722;

Color _rgb(int r, int g, int b) => Color.fromARGB(
      255,
      r.clamp(0, 255),
      g.clamp(0, 255),
      b.clamp(0, 255),
    );

Color _mix(Color a, Color b, double t) {
  final k = t < 0 ? 0.0 : t > 1 ? 1.0 : t;
  return _rgb(
    (_r(a) * (1 - k) + _r(b) * k).round(),
    (_g(a) * (1 - k) + _g(b) * k).round(),
    (_b(a) * (1 - k) + _b(b) * k).round(),
  );
}

Color _gray(Color c) {
  final g = _luminance(c).round();
  return _rgb(g, g, g);
}

Color _ensureInkContrast(Color paper, Color ink) {
  if ((_luminance(ink) - _luminance(paper)).abs() >= temperaMinInkContrast) {
    return ink;
  }
  final target = _luminance(paper) < 128
      ? const Color(0xFFF4F4F2)
      : const Color(0xFF141414);
  final tinted = _mix(target, ink, 0.14);
  return (_luminance(tinted) - _luminance(paper)).abs() >= temperaMinInkContrast
      ? tinted
      : target;
}

/// temperaPalette.ts:70-87 — tinted steps keep the neutral step's luminance.
Color _matchLuminance(Color color, Color target) {
  final wanted = _luminance(target);
  final current = _luminance(color);
  if (current <= 0.5) return target;
  final gain = wanted / current;
  final scaled = _rgb(
    (_r(color) * gain).round(),
    (_g(color) * gain).round(),
    (_b(color) * gain).round(),
  );
  if ((_luminance(scaled) - wanted).abs() > 1.5) return target;
  return scaled;
}

/// temperaPalette.ts:91-102 — tint A on steps 1/3, tint B on step 2, step 4 bare.
Color _toneLadder(Color paper, Color ink, int tone, Color? tintA, Color? tintB) {
  final base = _mix(paper, ink, temperaToneStops[tone]);
  final tint = switch (tone) {
    0 || 2 => tintA,
    1 => tintB,
    _ => null,
  };
  return tint == null ? base : _matchLuminance(_mix(base, tint, 0.3), base);
}

class _Palette {
  _Palette({
    required Color paper,
    required Color ink,
    required Color accent,
    required String mode,
  }) {
    if (mode == 'mono') {
      this.paper = _gray(paper);
      var monoInk = _gray(ink);
      // temperaPalette.ts:165-167 uses gray levels for the mono floor.
      if ((_luminance(monoInk) - _luminance(this.paper)).abs() <
          temperaMinInkContrast) {
        monoInk = _luminance(this.paper) < 128
            ? const Color(0xFFF2F2F2)
            : const Color(0xFF141414);
      }
      this.ink = monoInk;
      this.accent = _mix(this.paper, this.ink, 0.85);
      tintA = null;
      tintB = null;
      gradient = const <Color>[];
      return;
    }
    this.paper = paper;
    this.ink = _ensureInkContrast(paper, ink);
    this.accent = accent;
    if (mode == 'gradient') {
      // The accent plays the role of cover art; theme hue is the ink, mixed at
      // THEME_HUE_MIX. temperaPalette.ts:109-119, 144-146, 184-207.
      final hue = _mix(accent, this.ink, temperaThemeHueMix);
      gradient = List<Color>.generate(4, (i) {
        final rung = _mix(this.paper, this.ink, temperaToneStops[i]);
        return _matchLuminance(_mix(rung, hue, 0.78), rung);
      }, growable: false);
      tintA = null;
      tintB = null;
    } else {
      gradient = const <Color>[];
      tintA = accent;
      // No secondaryColor in this API: derive the tint B hue from accent + ink.
      tintB = _mix(accent, this.ink, 0.4);
    }
  }

  late final Color paper;
  late final Color ink;
  late final Color accent;
  late final Color? tintA;
  late final Color? tintB;
  late final List<Color> gradient;

  Color tone(int index) => gradient.isEmpty
      ? _toneLadder(paper, ink, index, tintA, tintB)
      : gradient[index];
}

// ---------------------------------------------------------------------------
// Kind registry (tempera/types.ts:13-151; temperaCompositions.ts:35-54).
// ---------------------------------------------------------------------------

const List<String> _splitKinds = <String>[
  'duo-split', 'quad-split', 'tri-column', 'thirds-stack', 'checker-quad',
  'corner-wedge', 'diagonal-halves', 'cross-axis', 'offset-halves',
  'stair-blocks', 'pillar-gap', 'corner-quad', 'sliver-stack',
];
const List<String> _bandKinds = <String>[
  'band-strip', 'horizon-band', 'deep-dive', 'tone-ramp', 'double-band',
  'tilt-band', 'edge-rails', 'gradient-wall', 'terrace',
];
const List<String> _frameKinds = <String>[
  'frame-window', 'double-frame', 'circle-window', 'ladder-frame',
  'corner-brackets', 'inset-box', 'bracket-pair', 'arch-window', 'grid-cells',
  'keyhole',
];
const List<String> _posterKinds = <String>[
  'poster-panel', 'diamond-stack', 'slash-poster', 'arrow-wedge', 'edge-bleed',
  'triangle-mass', 'ribbon-cross', 'half-disc', 'stacked-slabs', 'wedge-pair',
];
const List<String> _sparseKinds = <String>[
  'quiet-line', 'starfield-dots', 'ripple-lines', 'hair-grid', 'margin-rule',
  'dot-drift', 'arc-sweep', 'blank-page',
];
const List<String> _cinemaKinds = <String>[
  'cinema-scope', 'cinema-wide', 'cinema-academy', 'cinema-square',
  'cinema-portrait', 'cinema-tall', 'cinema-twin',
];
const List<String> _charmKinds = <String>[
  'bubble-drift', 'cloud-window', 'heart-burst', 'sparkle-field', 'petal-arc',
  'scallop-band', 'ribbon-loop', 'round-plate', 'halo-burst',
];
const List<String> _apertureKinds = <String>[
  'iris-hole', 'slot-rail', 'punch-row', 'film-gate', 'cross-vent',
  'louvre-slats', 'ring-eye', 'notch-stack', 'wedge-gap', 'dot-sieve',
];
const List<String> _signalKinds = <String>[
  'sight-mark', 'dial-scale', 'chevron-run', 'tally-column', 'grid-focus',
  'axis-caps', 'strobe-slats', 'offset-plate', 'radial-comb', 'bracket-target',
];
const List<String> _corridorKinds = <String>[
  'flow-channel', 'twin-channel', 'reed-run', 'taper-channel', 'chain-ports',
  'dash-channel', 'window-run', 'bridge-span', 'braid-channel', 'port-ladder',
];
const List<String> _monolithKinds = <String>[
  'apex-mass', 'ziggurat', 'slab-wall', 'cantilever', 'pylon-pair',
  'bunker-slit', 'plinth-stack', 'buttress-run', 'void-core', 'shear-block',
];
const List<String> _terrainKinds = <String>[
  'ridge-line', 'chasm', 'overhang', 'step-well', 'pier-row', 'revetment',
  'tower-crop', 'lintel', 'rubble-fan', 'gnomon',
];
const List<String> _monogatariKinds = <String>[
  'monogatari-card', 'monogatari-rule', 'monogatari-edge', 'monogatari-stack',
  'monogatari-flash',
];

const List<List<String>> _families = <List<String>>[
  _splitKinds, _bandKinds, _frameKinds, _posterKinds, _sparseKinds,
  _cinemaKinds, _charmKinds, _apertureKinds, _signalKinds, _corridorKinds,
  _monolithKinds, _terrainKinds, _monogatariKinds,
];

/// Family aliases used by the current Flutter shot model.
const Map<String, String> _familyAliases = <String, String>{
  'split': 'duo-split',
  'band': 'band-strip',
  'frame': 'frame-window',
  'poster': 'poster-panel',
  'sparse': 'quiet-line',
  'cinema': 'cinema-scope',
  'charm': 'bubble-drift',
  'aperture': 'iris-hole',
  'signal': 'sight-mark',
  'corridor': 'flow-channel',
  'monolith': 'apex-mass',
  'terrain': 'ridge-line',
  'monogatari': 'monogatari-card',
};

String _resolveKind(String kind) {
  for (final family in _families) {
    if (family.contains(kind)) return kind;
  }
  return _familyAliases[kind] ?? 'duo-split';
}

String _familyOf(String kind) {
  for (final family in _families) {
    if (family.contains(kind)) return family.first;
  }
  return _splitKinds.first;
}

const Map<String, double> _cinemaAspects = <String, double>{
  'cinema-scope': 2.39,
  'cinema-wide': 1.85,
  'cinema-academy': 1.33,
  'cinema-square': 1.0,
  'cinema-portrait': 0.75,
  'cinema-tall': 0.5625,
  'cinema-twin': 2.39,
};
const Map<String, double> _cinemaFills = <String, double>{
  'cinema-scope': 0.88,
  'cinema-wide': 0.84,
  'cinema-academy': 0.78,
  'cinema-square': 0.72,
  'cinema-portrait': 0.72,
  'cinema-tall': 0.72,
  'cinema-twin': 0.88,
};

// ---------------------------------------------------------------------------
// Normalized geometry helpers.
// ---------------------------------------------------------------------------

List<Offset> _rect(double x, double y, double w, double h) => <Offset>[
      Offset(x, y),
      Offset(x + w, y),
      Offset(x + w, y + h),
      Offset(x, y + h),
    ];

List<Offset> _diamond(double cx, double cy, double rx, double ry) => <Offset>[
      Offset(cx, cy - ry),
      Offset(cx + rx, cy),
      Offset(cx, cy + ry),
      Offset(cx - rx, cy),
    ];

/// Convex approximation of a circle (temperaHatch.ts:50-59).
List<Offset> _circle(double cx, double cy, double r, int segments) =>
    List<Offset>.generate(segments, (i) {
      final a = i / segments * math.pi * 2;
      return Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
    }, growable: false);

List<Offset> _band(double y, double h, double tilt) => <Offset>[
      Offset(0, y - tilt * 0.5),
      Offset(1, y + tilt * 0.5),
      Offset(1, y + h + tilt * 0.5),
      Offset(0, y + h - tilt * 0.5),
    ];

/// Axis-aligned rect rotated in *pixel* space so angles stay true for any
/// viewport aspect; returned in normalized fractions.
List<Offset> _rotRect(
  double cx,
  double cy,
  double w,
  double h,
  double angle,
  Size size,
) {
  final c = math.cos(angle);
  final s = math.sin(angle);
  final px = cx * size.width;
  final py = cy * size.height;
  final hw = w * size.width / 2;
  final hh = h * size.height / 2;
  return <Offset>[
    Offset(-hw, -hh),
    Offset(hw, -hh),
    Offset(hw, hh),
    Offset(-hw, hh),
  ].map((p) => Offset(
        (px + p.dx * c - p.dy * s) / size.width,
        (py + p.dx * s + p.dy * c) / size.height,
      )).toList(growable: false);
}

/// temperaCutout.ts:73-85 — pull the flow vector half way to the nearest
/// vertical axis so adjacent shots keep the same channel direction.
double _channelAngle(double angle) {
  final vertical = math.pi / 2;
  final target = (angle - vertical).abs() <= (angle + vertical).abs()
      ? vertical
      : -vertical;
  return angle + (target - angle) * 0.5;
}

class _HatchSpec {
  const _HatchSpec(this.angle, this.spacing, this.width);
  final double angle;
  final double spacing;
  final double width;
}

/// temperaHatch.ts:32-41 — exact angle/spacing/width table.
_HatchSpec _hatchSpec(int seed, int salt) {
  final angleIndex = math.min(3, (_hash01(seed, 1, salt) * 4).floor());
  const angles = <double>[
    -math.pi / 4,
    math.pi / 4,
    -math.pi / 3,
    math.pi / 6,
  ];
  final density = math.min(2, (_hash01(seed, 2, salt) * 3).floor());
  final spacing = const <double>[9, 13, 18][density];
  return _HatchSpec(
    angles[angleIndex],
    spacing,
    math.max(0.8, spacing * (0.16 + _hash01(seed, 3, salt) * 0.14)),
  );
}

class _RawShape {
  _RawShape({
    required this.polygon,
    required this.ellipseCenter,
    required this.ellipseRadiusX,
    required this.ellipseRadiusY,
    required this.holes,
    required this.color,
    required this.hatch,
    required this.hatchSpec,
    required this.enterDX,
    required this.enterDY,
    required this.delayFraction,
    required this.spanFraction,
    required this.drift,
    required this.driftPhase,
    required this.grow,
    required this.tone,
    required this.decor,
  });

  final List<Offset> polygon;
  final Offset? ellipseCenter;
  final double? ellipseRadiusX;
  final double? ellipseRadiusY;
  final List<List<Offset>> holes;
  final Color color;
  final bool hatch;
  final _HatchSpec hatchSpec;
  final double enterDX;
  final double enterDY;
  final double delayFraction;
  final double spanFraction;
  final double drift;
  final double driftPhase;
  final double grow;
  final int tone;
  final bool decor;

  TemperaGeoShape materialize(Size size) {
    Offset px(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
    return TemperaGeoShape(
      polygon: polygon.map(px).toList(growable: false),
      ellipseCenter: ellipseCenter == null ? null : px(ellipseCenter!),
      ellipseRadiusX: ellipseRadiusX == null
          ? null
          : ellipseRadiusX! * size.width,
      ellipseRadiusY: ellipseRadiusY == null
          ? null
          : ellipseRadiusY! * size.height,
      holes: holes
          .map((h) => h.map(px).toList(growable: false))
          .toList(growable: false),
      color: color,
      hatch: hatch,
      enterDX: enterDX,
      enterDY: enterDY,
      delayFraction: delayFraction,
      spanFraction: spanFraction,
      drift: drift,
      driftPhase: driftPhase,
      grow: grow,
      tone: tone,
      hatchAngle: hatchSpec.angle,
      hatchSpacing: hatchSpec.spacing,
      hatchWidth: hatchSpec.width,
      decor: decor,
    );
  }
}

class _GeoBuilder {
  _GeoBuilder({
    required this.seed,
    required this.flowAngle,
    required this.size,
    required this.palette,
  });

  final int seed;
  final double flowAngle;
  final Size size;
  final _Palette palette;
  final List<_RawShape> shapes = <_RawShape>[];

  void add({
    List<Offset> polygon = const <Offset>[],
    Offset? ellipseCenter,
    double? ellipseRadiusX,
    double? ellipseRadiusY,
    List<List<Offset>> holes = const <List<Offset>>[],
    required int tone,
    bool hatch = false,
    bool decor = false,
  }) {
    final i = shapes.length;
    shapes.add(_RawShape(
      polygon: polygon,
      ellipseCenter: ellipseCenter,
      ellipseRadiusX: ellipseRadiusX,
      ellipseRadiusY: ellipseRadiusY,
      holes: holes,
      color: palette.tone(tone),
      hatch: hatch,
      hatchSpec: _hatchSpec(seed, 200 + i),
      // All metadata is a fraction of viewport / shot, all inside 0..1.
      enterDX: _hash01(seed, i, 17) * 0.5,
      enterDY: _hash01(seed, i, 19) * 0.5,
      delayFraction: 0.04 + _hash01(seed, i, 23) * 0.24,
      spanFraction: 0.42 + _hash01(seed, i, 29) * 0.31,
      drift: 0.003 + _hash01(seed, i, 31) * 0.017,
      driftPhase: _hash01(seed, i, 37),
      grow: 0.02 + _hash01(seed, i, 41) * 0.10,
      tone: tone,
      decor: decor,
    ));
  }
}

// ---------------------------------------------------------------------------
// 13 independent family recipes. Every recipe produces >= 3 primitives and
// mixes convex polygons, ellipses, holes and several tone steps.
// ---------------------------------------------------------------------------

void _buildSplit(_GeoBuilder b, String kind) {
  final cutX = 0.42 + _hash01(b.seed, 1, 3) * 0.16;
  final cutY = 0.42 + _hash01(b.seed, 2, 3) * 0.16;
  if (kind == 'quad-split') {
    b.add(polygon: _rect(0, 0, cutX, cutY), tone: 0);
    b.add(polygon: _rect(cutX, 0, 1 - cutX, cutY), tone: 2, hatch: true);
    b.add(polygon: _rect(0, cutY, cutX, 1 - cutY), tone: 1);
    b.add(polygon: _rect(cutX, cutY, 1 - cutX, 1 - cutY), tone: 3, hatch: true);
    b.add(
      ellipseCenter: const Offset(0.5, 0.5),
      ellipseRadiusX: 0.07,
      ellipseRadiusY: 0.07,
      tone: 1,
      decor: true,
    );
    return;
  }
  if (kind == 'cross-axis') {
    b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
    b.add(polygon: _rect(0, cutY, 1, 0.12), tone: 3, hatch: true);
    b.add(polygon: _rect(cutX, 0, 0.10, 1), tone: 1);
    b.add(
      ellipseCenter: const Offset(0.5, 0.5),
      ellipseRadiusX: 0.07,
      ellipseRadiusY: 0.07,
      tone: 2,
      decor: true,
    );
    return;
  }
  final horizontal = _hash01(b.seed, 1, 3) <= 0.5;
  if (horizontal) {
    b.add(polygon: _rect(0, 0, 1, cutY), tone: 0);
    b.add(polygon: _rect(0, cutY, 1, 1 - cutY), tone: 2, hatch: true);
  } else {
    b.add(polygon: _rect(0, 0, cutX, 1), tone: 0);
    b.add(polygon: _rect(cutX, 0, 1 - cutX, 1), tone: 2, hatch: true);
  }
  b.add(polygon: _diamond(0.5, 0.5, 0.12, 0.16), tone: 3, decor: true);
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.07,
    ellipseRadiusY: 0.07,
    tone: 1,
    decor: true,
  );
}

void _buildBand(_GeoBuilder b, String kind) {
  final tilt = math.sin(b.flowAngle) * 0.08 +
      (_hash01(b.seed, 1, 61) - 0.5) * 0.04;
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  b.add(polygon: _band(0.14, 0.22, tilt), tone: 1, hatch: true);
  b.add(polygon: _band(0.44, 0.18, -tilt * 0.6), tone: 2);
  b.add(polygon: _band(0.70, 0.20, tilt * 0.8), tone: 3, hatch: true);
  b.add(
    ellipseCenter: Offset(0.76, 0.36 + tilt),
    ellipseRadiusX: 0.06,
    ellipseRadiusY: 0.045,
    tone: 2,
    decor: true,
  );
  b.add(polygon: _diamond(0.32, 0.32, 0.06, 0.09), tone: 0, decor: true);
}

void _buildFrame(_GeoBuilder b, String kind) {
  final inset = 0.13 + _hash01(b.seed, 1, 67) * 0.06;
  final round = kind == 'circle-window' || kind == 'arch-window';
  final window = round
      ? _circle(0.5, 0.5, 0.30, 28)
      : _rect(inset, inset * 0.8, 1 - 2 * inset, 1 - 1.6 * inset);
  b.add(polygon: _rect(0, 0, 1, 1), holes: <List<Offset>>[window], tone: 3);
  b.add(
    polygon: round
        ? _circle(0.5, 0.5, 0.25, 28)
        : _rect(inset + 0.05, inset * 0.8 + 0.05,
            1 - 2 * inset - 0.1, 1 - 1.6 * inset - 0.1),
    tone: 1,
    hatch: true,
  );
  b.add(polygon: _diamond(0.5, 0.5, 0.18, 0.24), tone: 2, decor: true);
  b.add(polygon: _diamond(0.5, 0.5, 0.10, 0.14), tone: 0, decor: true);
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.045,
    ellipseRadiusY: 0.045,
    tone: 1,
    decor: true,
  );
}

void _buildPoster(_GeoBuilder b, String kind) {
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  b.add(
    polygon: _rotRect(0.48, 0.52, 0.62, 0.78,
        b.flowAngle * 0.35 + 0.22, b.size),
    tone: 3,
    hatch: true,
  );
  b.add(polygon: _diamond(0.62, 0.42, 0.22, 0.30), tone: 1);
  b.add(polygon: _band(0.66, 0.10, 0.24), tone: 2, decor: true);
  b.add(
    ellipseCenter: const Offset(0.28, 0.26),
    ellipseRadiusX: 0.09,
    ellipseRadiusY: 0.09,
    tone: 2,
    decor: true,
  );
  b.add(polygon: _diamond(0.80, 0.74, 0.07, 0.11), tone: 0, decor: true);
}

void _buildSparse(_GeoBuilder b, String kind) {
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  b.add(polygon: _rect(0.12, 0.72, 0.76, 0.006), tone: 2, decor: true);
  for (var i = 0; i < 4; i++) {
    b.add(
      ellipseCenter: Offset(
        0.22 + i * 0.18,
        0.28 + (_hash01(b.seed, i, 71) - 0.5) * 0.10,
      ),
      ellipseRadiusX: 0.018 + _hash01(b.seed, i, 73) * 0.018,
      ellipseRadiusY: 0.018 + _hash01(b.seed, i, 79) * 0.018,
      tone: i.isEven ? 1 : 2,
      decor: true,
    );
  }
  b.add(polygon: _diamond(0.5, 0.46, 0.05, 0.07), tone: 3, decor: true);
}

void _buildCinema(_GeoBuilder b, String kind) {
  final aspect = _cinemaAspects[kind] ?? 2.39;
  final fill = (_cinemaFills[kind] ?? 0.88) +
      (_hash01(b.seed, 157, 163) - 0.5) * 0.06;
  final safeFill = fill.clamp(0.60, 0.94);
  final pxWidth = math.min(b.size.width * safeFill, b.size.height * safeFill * aspect);
  final w = (pxWidth / b.size.width).clamp(0.0, 1.0);
  final h = ((pxWidth / aspect) / b.size.height).clamp(0.0, 1.0);
  final x0 = (1 - w) / 2;
  final y0 = (1 - h) / 2;
  final x1 = x0 + w;
  final y1 = y0 + h;
  // Four convex mattes, matching temperaCinemaCompositions.ts:40-72.
  b.add(polygon: _rect(0, 0, 1, y0), tone: 3);
  b.add(polygon: _rect(0, y1, 1, 1 - y1), tone: 3);
  b.add(polygon: _rect(0, y0, x0, y1 - y0), tone: 3);
  b.add(polygon: _rect(x1, y0, 1 - x1, y1 - y0), tone: 3);
  b.add(polygon: _rect(x0, y0, w, h), tone: 1, hatch: true);
  b.add(
    ellipseCenter: Offset(0.5, y0 + h * 0.18),
    ellipseRadiusX: 0.05,
    ellipseRadiusY: 0.04,
    tone: 2,
    decor: true,
  );
}

void _buildCharm(_GeoBuilder b, String kind) {
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.30,
    ellipseRadiusY: 0.26,
    tone: 2,
  );
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.24,
    ellipseRadiusY: 0.20,
    tone: 1,
  );
  b.add(
    polygon: _circle(0.5, 0.5, 0.34, 28),
    holes: <List<Offset>>[_circle(0.5, 0.5, 0.31, 28)],
    tone: 3,
    decor: true,
  );
  b.add(
    ellipseCenter: const Offset(0.22, 0.24),
    ellipseRadiusX: 0.05,
    ellipseRadiusY: 0.05,
    tone: 1,
    decor: true,
  );
  b.add(
    ellipseCenter: const Offset(0.78, 0.76),
    ellipseRadiusX: 0.04,
    ellipseRadiusY: 0.04,
    tone: 3,
    decor: true,
  );
}

void _buildAperture(_GeoBuilder b, String kind) {
  final cx = 0.48 + _hash01(b.seed, 1, 89) * 0.08;
  final cy = 0.50;
  b.add(
    polygon: _rect(0, 0, 1, 1),
    holes: <List<Offset>>[_circle(cx, cy, 0.22, 28)],
    tone: 3,
  );
  b.add(
    polygon: _circle(cx, cy, 0.25, 28),
    holes: <List<Offset>>[_circle(cx, cy, 0.22, 28)],
    tone: 0,
    decor: true,
  );
  b.add(polygon: _rect(0.08, 0.12, 0.84, 0.06), tone: 1, hatch: true);
  b.add(polygon: _rect(0.08, 0.82, 0.84, 0.06), tone: 2, hatch: true);
  b.add(
    ellipseCenter: Offset(cx, cy),
    ellipseRadiusX: 0.06,
    ellipseRadiusY: 0.06,
    tone: 2,
    decor: true,
  );
  b.add(polygon: _diamond(0.16, 0.50, 0.04, 0.10), tone: 0, decor: true);
}

void _buildSignal(_GeoBuilder b, String kind) {
  final cx = 0.52;
  final cy = 0.50;
  b.add(
    polygon: _circle(cx, cy, 0.18, 8),
    holes: <List<Offset>>[_circle(cx, cy, 0.06, 16)],
    tone: 3,
  );
  b.add(
    polygon: _circle(cx, cy, 0.30, 24),
    holes: <List<Offset>>[_circle(cx, cy, 0.25, 24)],
    tone: 1,
  );
  for (var i = 0; i < 4; i++) {
    b.add(
      polygon: _rect(0.06 + i * 0.22, 0.10, 0.03, 0.09),
      tone: 2,
      decor: true,
    );
  }
  b.add(
    ellipseCenter: const Offset(0.52, 0.5),
    ellipseRadiusX: 0.045,
    ellipseRadiusY: 0.045,
    tone: 0,
    decor: true,
  );
  b.add(polygon: _diamond(0.10, 0.50, 0.04, 0.12), tone: 0, decor: true);
}

void _buildCorridor(_GeoBuilder b, String kind) {
  final angle = _channelAngle(b.flowAngle);
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  b.add(
    polygon: _rotRect(0.5, 0.5, 0.42, 1.7, angle, b.size),
    holes: <List<Offset>>[
      _rotRect(0.5, 0.5, 0.26, 1.5, angle, b.size),
    ],
    tone: 3,
  );
  b.add(
    polygon: _rotRect(0.5, 0.5, 0.26, 1.5, angle, b.size),
    tone: 1,
    hatch: true,
  );
  b.add(
    polygon: _rotRect(0.16, 0.5, 0.05, 1.6, angle, b.size),
    tone: 2,
    decor: true,
  );
  b.add(
    polygon: _rotRect(0.84, 0.5, 0.05, 1.6, angle, b.size),
    tone: 2,
    decor: true,
  );
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.045,
    ellipseRadiusY: 0.045,
    tone: 0,
    decor: true,
  );
}

void _buildMonolith(_GeoBuilder b, String kind) {
  final apexX = 0.46 + _hash01(b.seed, 1, 97) * 0.12;
  final mass = <Offset>[
    const Offset(0.04, 1),
    const Offset(0.18, 0.30),
    Offset(apexX, 0.06),
    const Offset(0.82, 0.26),
    const Offset(0.96, 1),
  ];
  if (kind == 'void-core' || kind == 'bunker-slit') {
    b.add(
      polygon: mass,
      holes: <List<Offset>>[_rect(0.38, 0.52, 0.24, 0.30)],
      tone: 3,
    );
  } else {
    b.add(polygon: mass, tone: 3);
  }
  b.add(polygon: _rect(0.12, 0.62, 0.76, 0.18), tone: 2, hatch: true,
      decor: true);
  b.add(polygon: _rect(0, 0.90, 1, 0.02), tone: 1, decor: true);
  b.add(polygon: _diamond(0.22, 0.18, 0.07, 0.05), tone: 0, decor: true);
  b.add(polygon: _diamond(apexX, 0.20, 0.06, 0.09), tone: 1, decor: true);
  b.add(
    ellipseCenter: const Offset(0.70, 0.74),
    ellipseRadiusX: 0.05,
    ellipseRadiusY: 0.05,
    tone: 0,
    decor: true,
  );
}

void _buildTerrain(_GeoBuilder b, String kind) {
  b.add(polygon: _rect(0, 0, 1, 1), tone: 0);
  final ridge = <Offset>[
    const Offset(0, 0.62),
    const Offset(0.24, 0.44),
    const Offset(0.52, 0.56),
    const Offset(0.78, 0.30),
    const Offset(1, 0.48),
    const Offset(1, 1),
    const Offset(0, 1),
  ];
  if (kind == 'step-well' || kind == 'chasm') {
    b.add(
      polygon: ridge,
      holes: <List<Offset>>[_rect(0.40, 0.68, 0.20, 0.30)],
      tone: 3,
    );
  } else {
    b.add(polygon: ridge, tone: 3);
  }
  b.add(polygon: _band(0.58, 0.08, 0.06), tone: 1, hatch: true);
  b.add(
    polygon: _rotRect(0.72, 0.36, 0.26, 0.10, -0.5, b.size),
    tone: 2,
    decor: true,
  );
  b.add(
    polygon: _rotRect(0.28, 0.40, 0.22, 0.09, 0.4, b.size),
    tone: 2,
    decor: true,
  );
  b.add(
    ellipseCenter: const Offset(0.18, 0.24),
    ellipseRadiusX: 0.06,
    ellipseRadiusY: 0.05,
    tone: 1,
    decor: true,
  );
  b.add(polygon: _diamond(0.52, 0.42, 0.05, 0.08), tone: 2, decor: true);
}

void _buildMonogatari(_GeoBuilder b, String kind) {
  final dark = _hash01(b.seed, 167, 173) > 0.5;
  b.add(polygon: _rect(0, 0, 1, 1), tone: dark ? 3 : 0);
  b.add(polygon: _rect(0.10, 0.50, 0.80, 0.008), tone: dark ? 0 : 2,
      decor: true);
  b.add(polygon: _diamond(0.22, 0.5, 0.02, 0.03), tone: dark ? 2 : 1,
      decor: true);
  b.add(polygon: _diamond(0.78, 0.5, 0.02, 0.03), tone: dark ? 2 : 1,
      decor: true);
  b.add(
    ellipseCenter: const Offset(0.5, 0.5),
    ellipseRadiusX: 0.015,
    ellipseRadiusY: 0.015,
    tone: dark ? 1 : 3,
    decor: true,
  );
}

/// Builds the static geometry for one tempera shot.
///
/// `kind` may be any of the 121 blueprint kinds (tempera/types.ts:13-151) or a
/// 13-family alias; anything else falls back to `duo-split`, mirroring
/// `resolveTemperaComposition` (temperaCompositions.ts:51-54).
TemperaGeoComposition buildTemperaGeoComposition({
  required String kind,
  required int seed,
  required Size size,
  required Color ink,
  required Color paper,
  required Color accent,
  required double flowAngle,
  String colorMode = 'duo',
  bool showBlocks = true,
  bool showDecor = true,
}) {
  final resolvedKind = _resolveKind(kind);
  final family = _familyOf(resolvedKind);
  final palette = _Palette(paper: paper, ink: ink, accent: accent, mode: colorMode);
  final builder = _GeoBuilder(
    seed: _fnv1a('$seed:$resolvedKind') ^ seed,
    flowAngle: flowAngle,
    size: size,
    palette: palette,
  );

  switch (family) {
    case 'duo-split':
      _buildSplit(builder, resolvedKind);
    case 'band-strip':
      _buildBand(builder, resolvedKind);
    case 'frame-window':
      _buildFrame(builder, resolvedKind);
    case 'poster-panel':
      _buildPoster(builder, resolvedKind);
    case 'quiet-line':
      _buildSparse(builder, resolvedKind);
    case 'cinema-scope':
      _buildCinema(builder, resolvedKind);
    case 'bubble-drift':
      _buildCharm(builder, resolvedKind);
    case 'iris-hole':
      _buildAperture(builder, resolvedKind);
    case 'sight-mark':
      _buildSignal(builder, resolvedKind);
    case 'flow-channel':
      _buildCorridor(builder, resolvedKind);
    case 'apex-mass':
      _buildMonolith(builder, resolvedKind);
    case 'ridge-line':
      _buildTerrain(builder, resolvedKind);
    case 'monogatari-card':
      _buildMonogatari(builder, resolvedKind);
    default:
      _buildSplit(builder, 'duo-split');
  }

  final shapes = builder.shapes
      .where((s) => (showBlocks || s.decor) && (showDecor || !s.decor))
      .map((s) => s.materialize(size))
      .toList(growable: false);

  return TemperaGeoComposition(
    shapes: shapes,
    ink: palette.ink,
    paper: palette.paper,
    accent: palette.accent,
    resolvedKind: resolvedKind,
    colorMode: colorMode,
    flowAngle: flowAngle,
    size: size,
    gradient: palette.gradient,
  );
}

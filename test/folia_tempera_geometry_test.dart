import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/tempera_geometry.dart';

const Size _size = Size(900, 1600);
const Color _ink = Color(0xFF17202A);
const Color _paper = Color(0xFFF3EFE6);
const Color _accent = Color(0xFFC2543C);

double _luminance(Color c) {
  final argb = c.toARGB32();
  return ((argb >> 16) & 0xFF) * 0.2126 +
      ((argb >> 8) & 0xFF) * 0.7152 +
      (argb & 0xFF) * 0.0722;
}

TemperaGeoComposition _build({
  required String kind,
  int seed = 20261130,
  String colorMode = 'duo',
  bool showBlocks = true,
  bool showDecor = true,
}) =>
    buildTemperaGeoComposition(
      kind: kind,
      seed: seed,
      size: _size,
      ink: _ink,
      paper: _paper,
      accent: _accent,
      flowAngle: math.pi / 2,
      colorMode: colorMode,
      showBlocks: showBlocks,
      showDecor: showDecor,
    );

String _fingerprint(TemperaGeoComposition c) {
  final buffer = StringBuffer()
    ..writeln(c.resolvedKind)
    ..writeln(c.colorMode)
    ..writeln(c.flowAngle.toStringAsFixed(12))
    ..writeln(c.ink.toARGB32())
    ..writeln(c.paper.toARGB32())
    ..writeln(c.accent.toARGB32())
    ..writeln(c.gradient.map((e) => e.toARGB32()).join(','));
  for (final s in c.shapes) {
    buffer
      ..write(s.polygon.map((p) => '${p.dx.toStringAsFixed(9)},${p.dy.toStringAsFixed(9)}').join(';'))
      ..write('|')
      ..write(s.ellipseCenter == null
          ? 'null'
          : '${s.ellipseCenter!.dx.toStringAsFixed(9)},${s.ellipseCenter!.dy.toStringAsFixed(9)}')
      ..write('|')
      ..write(s.ellipseRadiusX?.toStringAsFixed(9) ?? 'null')
      ..write('|')
      ..write(s.ellipseRadiusY?.toStringAsFixed(9) ?? 'null')
      ..write('|')
      ..write(s.holes
          .map((h) => h.map((p) => '${p.dx.toStringAsFixed(9)},${p.dy.toStringAsFixed(9)}').join(';'))
          .join('/'))
      ..writeln([
        s.color.toARGB32(),
        s.hatch,
        s.tone,
        s.hatchAngle.toStringAsFixed(12),
        s.hatchSpacing.toStringAsFixed(12),
        s.hatchWidth.toStringAsFixed(12),
        s.enterDX.toStringAsFixed(12),
        s.enterDY.toStringAsFixed(12),
        s.delayFraction.toStringAsFixed(12),
        s.spanFraction.toStringAsFixed(12),
        s.drift.toStringAsFixed(12),
        s.driftPhase.toStringAsFixed(12),
        s.grow.toStringAsFixed(12),
        s.decor,
      ].join(','));
  }
  return buffer.toString();
}

const List<String> _familyKinds = <String>[
  'duo-split',
  'horizon-band',
  'frame-window',
  'poster-panel',
  'starfield-dots',
  'cinema-scope',
  'bubble-drift',
  'iris-hole',
  'sight-mark',
  'flow-channel',
  'apex-mass',
  'ridge-line',
  'monogatari-card',
];

void main() {
  group('Tempera geometry', () {
    test('all 13 families produce distinct, recognizable recipes', () {
      final fingerprints = <String, String>{};
      for (final kind in _familyKinds) {
        final composition = _build(kind: kind);
        expect(composition.resolvedKind, kind);
        expect(composition.shapes.length, greaterThanOrEqualTo(2), reason: kind);
        final kinds = composition.shapes.map((s) => s.tone).toSet();
        expect(kinds.length, greaterThanOrEqualTo(2), reason: kind);
        final mixed = composition.shapes.any((s) => s.polygon.isNotEmpty) &&
            composition.shapes.any((s) => s.ellipseCenter != null);
        expect(mixed, isTrue, reason: '$kind should mix polygons and ellipses');
        fingerprints[kind] = _fingerprint(composition);
      }
      expect(fingerprints.values.toSet().length, greaterThanOrEqualTo(11));
    });

    test('unknown kinds alias to a family or fall back to duo-split', () {
      expect(_build(kind: 'definitely-not-a-kind').resolvedKind, 'duo-split');
      expect(_build(kind: 'split').resolvedKind, 'duo-split');
      expect(_build(kind: 'corridor').resolvedKind, 'flow-channel');
      const allKinds = <String>{
        'duo-split', 'quad-split', 'cross-axis', 'band-strip', 'horizon-band',
        'tone-ramp', 'frame-window', 'circle-window', 'poster-panel',
        'slash-poster', 'quiet-line', 'starfield-dots', 'cinema-scope',
        'cinema-tall', 'bubble-drift', 'iris-hole', 'sight-mark',
        'flow-channel', 'port-ladder', 'apex-mass', 'void-core', 'ridge-line',
        'step-well', 'monogatari-card', 'monogatari-flash',
      };
      for (final kind in allKinds) {
        expect(_build(kind: kind).shapes, isNotEmpty, reason: kind);
      }
    });

    test('same seed produces byte-identical geometry and metadata', () {
      for (final kind in _familyKinds) {
        final a = _build(kind: kind);
        final b = _build(kind: kind);
        expect(_fingerprint(a), _fingerprint(b), reason: kind);
      }
      final changed = _build(kind: 'duo-split', seed: 20261131);
      expect(_fingerprint(changed), isNot(_fingerprint(_build(kind: 'duo-split'))));
    });

    test('animation metadata stays in normalized 0..1 ranges', () {
      for (final kind in _familyKinds) {
        for (final s in _build(kind: kind).shapes) {
          expect(s.enterDX, greaterThanOrEqualTo(0));
          expect(s.enterDX, lessThan(1));
          expect(s.enterDY, greaterThanOrEqualTo(0));
          expect(s.enterDY, lessThan(1));
          expect(s.delayFraction, greaterThanOrEqualTo(0));
          expect(s.delayFraction, lessThan(1));
          expect(s.spanFraction, greaterThanOrEqualTo(0));
          expect(s.spanFraction, lessThan(1));
          expect(s.driftPhase, greaterThanOrEqualTo(0));
          expect(s.driftPhase, lessThan(1));
          expect(s.grow, greaterThanOrEqualTo(0));
          expect(s.grow, lessThan(1));
          expect(s.drift, greaterThanOrEqualTo(0));
          expect(s.delayFraction + s.spanFraction, lessThanOrEqualTo(1.05));
          expect(s.tone, greaterThanOrEqualTo(0));
          expect(s.tone, lessThanOrEqualTo(3));
        }
      }
    });

    test('geometry is pixel-scaled from viewport fractions', () {
      for (final s in _build(kind: 'frame-window').shapes) {
        for (final p in s.polygon) {
          expect(p.dx, lessThanOrEqualTo(_size.width + 1e-6));
          expect(p.dy, lessThanOrEqualTo(_size.height + 1e-6));
        }
        for (final hole in s.holes) {
          expect(hole.length, greaterThanOrEqualTo(3));
          for (final p in hole) {
            expect(p.dx, greaterThanOrEqualTo(0));
            expect(p.dy, greaterThanOrEqualTo(0));
          }
        }
      }
    });

    test('cutout families produce real polygon holes', () {
      final withHoles = <String>[];
      for (final kind in _familyKinds) {
        final composition = _build(kind: kind);
        if (composition.shapes.any((s) => s.holes.isNotEmpty)) {
          withHoles.add(kind);
        }
      }
      expect(withHoles.length, greaterThanOrEqualTo(3), reason: '$withHoles');
      final iris = _build(kind: 'iris-hole');
      final plate = iris.shapes.firstWhere((s) => s.holes.isNotEmpty);
      expect(plate.holes.length, 1);
      expect(plate.holes.single.length, greaterThanOrEqualTo(6));
      final polygon = plate.holes.single;
      // A convex hole has consistent winding; the lyric layout can use these
      // exact points to keep text clear of the cutout.
      var cross = 0.0;
      for (var i = 0; i < polygon.length; i++) {
        final a = polygon[i];
        final b = polygon[(i + 1) % polygon.length];
        final c = polygon[(i + 2) % polygon.length];
        final turn = (b.dx - a.dx) * (c.dy - b.dy) -
            (b.dy - a.dy) * (c.dx - b.dx);
        if (turn.abs() > 1e-6) {
          if (cross == 0) cross = turn;
          expect(turn.sign, cross.sign);
        }
      }
    });

    test('hatch spec follows the blueprint angle/spacing/width table', () {
      const angles = <double>[
        -math.pi / 4,
        math.pi / 4,
        -math.pi / 3,
        math.pi / 6,
      ];
      const spacings = <double>[9, 13, 18];
      var hatchCount = 0;
      for (final kind in _familyKinds) {
        for (final s in _build(kind: kind).shapes.where((s) => s.hatch)) {
          hatchCount++;
          expect(
            angles.map((a) => (a - s.hatchAngle).abs()).reduce(math.min),
            lessThan(1e-9),
          );
          expect(spacings, contains(s.hatchSpacing));
          // width = max(0.8, spacing * (0.16 + hash * 0.14)), hash in [0,1).
          expect(s.hatchWidth, greaterThanOrEqualTo(0.8));
          expect(s.hatchWidth,
              lessThanOrEqualTo(s.hatchSpacing * 0.30 + 1e-9));
        }
      }
      expect(hatchCount, greaterThan(0));
    });

    test('mono, duo and gradient modes all build with a tone ladder', () {
      for (final mode in <String>['mono', 'duo', 'gradient']) {
        final composition = _build(kind: 'quad-split', colorMode: mode);
        expect(composition.colorMode, mode);
        expect(composition.shapes.length, greaterThanOrEqualTo(2));
        final tones = composition.shapes.map((s) => s.tone).toSet().toList()
          ..sort();
        expect(tones.length, greaterThanOrEqualTo(2));
        for (final s in composition.shapes) {
          expect(s.color.toARGB32() >>> 24, 255);
        }
        if (mode == 'gradient') {
          expect(composition.gradient.length, 4);
        } else {
          expect(composition.gradient, isEmpty);
        }
      }
      final mono = _build(kind: 'quiet-line', colorMode: 'mono');
      for (final s in mono.shapes) {
        // Grayscale r=g=b at the 8-bit ARGB level (Color.r/g/b are Float32).
        final argb = s.color.toARGB32();
        final r = (argb >> 16) & 0xFF;
        final g = (argb >> 8) & 0xFF;
        final b = argb & 0xFF;
        expect(r, g);
        expect(g, b);
      }
    });

    test('showBlocks/showDecor toggles decorate-only primitives', () {
      final full = _build(kind: 'poster-panel');
      final noDecor = _build(kind: 'poster-panel', showDecor: false);
      final noBlocks = _build(kind: 'poster-panel', showBlocks: false);
      expect(noDecor.shapes.length, lessThan(full.shapes.length));
      expect(noBlocks.shapes.length, lessThan(full.shapes.length));
      expect(noBlocks.shapes, isNotEmpty);
    });

    test('luminance ladder order is preserved in duo mode', () {
      final composition = _build(kind: 'duo-split');
      final byTone = <int, Color>{};
      for (final s in composition.shapes) {
        byTone.putIfAbsent(s.tone, () => s.color);
      }
      final tones = byTone.keys.toList()..sort();
      // TEMPERA_TONE_STOPS rise from 0.12 to 0.72: paper -> ink keeps moving
      // away from paper, so each step's distance to paper must not shrink.
      final paperLuma = _luminance(composition.paper);
      for (var i = 1; i < tones.length; i++) {
        expect((_luminance(byTone[tones[i]]!) - paperLuma).abs(),
            greaterThanOrEqualTo(
                (_luminance(byTone[tones[i - 1]]!) - paperLuma).abs() - 1e-6));
      }
    });

    test('all 121 registered kinds resolve without throwing', () {
      final kinds = <String>{
        'duo-split', 'quad-split', 'tri-column', 'thirds-stack', 'checker-quad',
        'corner-wedge', 'diagonal-halves', 'cross-axis', 'offset-halves',
        'stair-blocks', 'pillar-gap', 'corner-quad', 'sliver-stack',
        'band-strip', 'horizon-band', 'deep-dive', 'tone-ramp', 'double-band',
        'tilt-band', 'edge-rails', 'gradient-wall', 'terrace', 'frame-window',
        'double-frame', 'circle-window', 'ladder-frame', 'corner-brackets',
        'inset-box', 'bracket-pair', 'arch-window', 'grid-cells', 'keyhole',
        'poster-panel', 'diamond-stack', 'slash-poster', 'arrow-wedge',
        'edge-bleed', 'triangle-mass', 'ribbon-cross', 'half-disc',
        'stacked-slabs', 'wedge-pair', 'quiet-line', 'starfield-dots',
        'ripple-lines', 'hair-grid', 'margin-rule', 'dot-drift', 'arc-sweep',
        'blank-page', 'cinema-scope', 'cinema-wide', 'cinema-academy',
        'cinema-square', 'cinema-portrait', 'cinema-tall', 'cinema-twin',
        'bubble-drift', 'cloud-window', 'heart-burst', 'sparkle-field',
        'petal-arc', 'scallop-band', 'ribbon-loop', 'round-plate', 'halo-burst',
        'iris-hole', 'slot-rail', 'punch-row', 'film-gate', 'cross-vent',
        'louvre-slats', 'ring-eye', 'notch-stack', 'wedge-gap', 'dot-sieve',
        'sight-mark', 'dial-scale', 'chevron-run', 'tally-column', 'grid-focus',
        'axis-caps', 'strobe-slats', 'offset-plate', 'radial-comb',
        'bracket-target', 'flow-channel', 'twin-channel', 'reed-run',
        'taper-channel', 'chain-ports', 'dash-channel', 'window-run',
        'bridge-span', 'braid-channel', 'port-ladder', 'apex-mass', 'ziggurat',
        'slab-wall', 'cantilever', 'pylon-pair', 'bunker-slit', 'plinth-stack',
        'buttress-run', 'void-core', 'shear-block', 'ridge-line', 'chasm',
        'overhang', 'step-well', 'pier-row', 'revetment', 'tower-crop',
        'lintel', 'rubble-fan', 'gnomon', 'monogatari-card', 'monogatari-rule',
        'monogatari-edge', 'monogatari-stack', 'monogatari-flash',
      };
      expect(kinds.length, 121, reason: 'tempera/types.ts:13-151');
      for (final kind in kinds) {
        final composition = _build(kind: kind);
        expect(composition.resolvedKind, kind, reason: kind);
        expect(composition.shapes, isNotEmpty, reason: kind);
      }
    });
  });
}

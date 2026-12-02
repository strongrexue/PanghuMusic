import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_catalog.dart';
import 'package:panghu_music/features/folia/hanabi_ornaments.dart';
import 'package:panghu_music/features/folia/hanabi_text_layout.dart';

const Size _size = Size(900, 1600);
const HanabiPalette _palette = HanabiPalette(
  paper: Color(0xff2b1f3d),
  ink: Color(0xffffffff),
  blocks: <Color>[Color(0xff1d2b7a), Color(0xffd62f74), Color(0xff5b3cc4)],
  sparks: <Color>[Color(0xffffd166), Color(0xffff6fa5), Color(0xff7bdff2)],
  accent: Color(0xffffd166),
  glow: Color(0xffffe3a3),
);
const double _tSec = 1.35;
const List<HanabiOrnamentSpecData> _specs = <HanabiOrnamentSpecData>[
  HanabiOrnamentSpecData(kind: 'rays', placement: 'behind', layer: 'back'),
  HanabiOrnamentSpecData(kind: 'brackets', placement: 'around', layer: 'back'),
  HanabiOrnamentSpecData(kind: 'sparkle', placement: 'glyphs', layer: 'front'),
];
const HanabiGlyphBounds _bounds = (cx: 0, cy: 0, hw: 0.3, hh: 0.1);
const List<HanabiGlyphSite> _glyphs = <HanabiGlyphSite>[
  (x: -0.2, y: 0, size: 0.08, sungAt: 0.5),
  (x: 0, y: 0, size: 0.08, sungAt: 1.0),
  (x: 0.2, y: 0, size: 0.08, sungAt: 1.5),
];

List<HanabiOrnament> _plan({
  int seed = 20261130,
  double tSec = _tSec,
  Size size = _size,
  double amount = 1,
  List<HanabiOrnamentSpecData> specs = _specs,
  double enterAt = 0,
  double exitAt = 5,
  double exitDuration = 0.5,
  HanabiGlyphBounds bounds = _bounds,
  List<HanabiGlyphSite> glyphs = _glyphs,
}) =>
    planHanabiOrnaments(
      seed: seed,
      tSec: tSec,
      size: size,
      amount: amount,
      palette: _palette,
      specs: specs,
      enterAt: enterAt,
      exitAt: exitAt,
      exitDuration: exitDuration,
      bounds: bounds,
      glyphs: glyphs,
      vertical: false,
    );

String _fingerprint(List<HanabiOrnament> items) {
  final buffer = StringBuffer();
  for (final item in items) {
    buffer
      ..write(item.kind)
      ..write('|')
      ..write(item.x.toStringAsFixed(9))
      ..write(',')
      ..write(item.y.toStringAsFixed(9))
      ..write('|')
      ..write(item.w.toStringAsFixed(9))
      ..write(',')
      ..write(item.h.toStringAsFixed(9))
      ..write('|')
      ..write(item.placement)
      ..write('|')
      ..write(item.layer)
      ..write('|')
      ..write(item.tSec.toStringAsFixed(9))
      ..write('|')
      ..write(item.exitX.toStringAsFixed(9))
      ..write('|')
      ..write(item.count)
      ..write('|')
      ..write(item.seed)
      ..write('|')
      ..write(item.size.toStringAsFixed(9))
      ..write('|')
      ..writeln(item.color.toARGB32().toRadixString(16));
  }
  return buffer.toString();
}

void _paint(List<HanabiOrnament> items) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  // 与实现文件头坐标系约定一致：原点在视口中心，1 unit = 视口短边。
  canvas.translate(_size.width / 2, _size.height / 2);
  final unit = _size.shortestSide;
  canvas.scale(unit, unit);
  paintHanabiOrnaments(canvas, items);
  recorder.endRecording();
}

void main() {
  group('hanabi ornaments plan', () {
    test('21 builders are all exposed', () {
      const expected = <String>[
        'ring',
        'spokes',
        'orbit',
        'brackets',
        'dashCircle',
        'squares',
        'rays',
        'stamp',
        'halftone',
        'zigzag',
        'wave',
        'underline',
        'dotsLine',
        'sparkle',
        'cross',
        'confetti',
        'petals',
        'shards',
        'streaks',
        'chevrons',
        'glints',
      ];
      expect(hanabiOrnamentKinds, unorderedEquals(expected));
    });

    test('per-shot planning only emits the profile specs', () {
      final items = _plan();
      // rays behind 1 件 + brackets around 1 件 + sparkle 跟随已唱的 2 个字。
      expect(items.length, 4);
      expect(items.map((item) => item.kind).toSet(), {'rays', 'brackets', 'sparkle'});
      for (final item in items) {
        expect(item.size, greaterThan(0));
        expect(item.tSec, greaterThanOrEqualTo(0));
        expect(item.exitX, inInclusiveRange(0, 1));
        // unit 空间（原点屏中心）：落点应在画面附近，不再是 0..1。
        expect(item.x.abs(), lessThan(2));
        expect(item.y.abs(), lessThan(2));
      }
      final rays = items.where((item) => item.kind == 'rays').toList();
      expect(rays.length, 1);
      expect(rays.single.placement, 'behind');
      expect(rays.single.layer, 'back');
      final sparkles = items.where((item) => item.kind == 'sparkle').toList();
      expect(sparkles.length, 2);
      expect(sparkles.every((item) => item.layer == 'front'), isTrue);
      expect(sparkles.every((item) => item.glyph >= 0), isTrue);
    });

    test('count follows kit.count(base, min)', () {
      // factor = amount × (0.35 + 0.9 × density) = 1 × 0.89。
      final items = _plan();
      final rays = items.singleWhere((item) => item.kind == 'rays');
      expect(rays.count, 11); // max(6, round(12 × 0.89))
      final sparkles = items.where((item) => item.kind == 'sparkle');
      expect(sparkles.map((item) => item.count).toSet(), {12}); // max(3, round(14 × 0.89))
      final brackets = items.singleWhere((item) => item.kind == 'brackets');
      expect(brackets.count, 4); // max(1, round(4 × 0.89))
    });

    test('lifecycle: before enter and after exit are empty', () {
      expect(_plan(tSec: 0.5, enterAt: 1, exitAt: 5), isEmpty);
      expect(_plan(tSec: 1.35, enterAt: 1, exitAt: 5), isNotEmpty);
      expect(_plan(tSec: 5.6, enterAt: 1, exitAt: 5), isEmpty);
      expect(_plan(tSec: 5.2, enterAt: 1, exitAt: 5), isNotEmpty,
          reason: 'exitDuration 0.5 内仍在退场');
    });

    test('oneShot rays hide after 1.2s', () {
      const raysGlyphs = <HanabiOrnamentSpecData>[
        HanabiOrnamentSpecData(kind: 'rays', placement: 'glyphs', layer: 'back'),
      ];
      expect(_plan(tSec: 1.0, specs: raysGlyphs), isNotEmpty);
      expect(_plan(tSec: 3.0, specs: raysGlyphs), isEmpty);
    });

    test('same seed is deterministic and different seed differs', () {
      final a = _plan(seed: 42, tSec: 1.25);
      final b = _plan(seed: 42, tSec: 1.25);
      final c = _plan(seed: 43, tSec: 1.25);
      expect(a, isNotEmpty);
      expect(b, a);
      expect(_fingerprint(a), _fingerprint(b));
      expect(_fingerprint(c), isNot(_fingerprint(a)));
    });

    test('amount=0, empty specs and zero size return empty', () {
      expect(_plan(amount: 0), isEmpty);
      expect(_plan(amount: -1), isEmpty);
      expect(_plan(specs: const <HanabiOrnamentSpecData>[]), isEmpty);
      expect(_plan(size: Size.zero), isEmpty);
    });

    test('planning is stable in portrait and landscape', () {
      for (final size in <Size>[_size, const Size(1600, 900)]) {
        final items = _plan(size: size);
        expect(items, isNotEmpty);
        expect(_fingerprint(items), _fingerprint(_plan(size: size)));
      }
    });
  });

  group('hanabi ornaments painter', () {
    test('all 21 kinds paint without throwing across times', () {
      for (final kind in hanabiOrnamentKinds) {
        for (final t in const <double>[-1, 0, 0.2, 1.35, 3, 10]) {
          final one = <HanabiOrnament>[
            HanabiOrnament(
              kind: kind,
              x: 0,
              y: 0,
              w: 0.2,
              h: 0.1,
              placement: 'behind',
              tSec: t,
              seed: 7,
              size: 0.09,
              color: const Color(0xffffd166),
            ),
          ];
          expect(() => _paint(one), returnsNormally, reason: '$kind tSec=$t');
        }
      }
      final items = _plan();
      expect(() => _paint(items), returnsNormally);
    });

    test('oneShot rays paint without throwing', () {
      for (final t in const <double>[0.2, 0.8, 1.5, 3]) {
        final one = <HanabiOrnament>[
          HanabiOrnament(
            kind: 'rays',
            x: 0,
            y: 0,
            w: 0.05,
            h: 0.05,
            placement: 'glyphs',
            tSec: t,
            seed: 7,
            size: 0.09,
            color: const Color(0xffffd166),
          ),
        ];
        expect(() => _paint(one), returnsNormally, reason: 'rays glyphs tSec=$t');
      }
    });

    test('empty item list paints without throwing', () {
      expect(() => _paint(const <HanabiOrnament>[]), returnsNormally);
    });
  });
}

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_ornaments.dart';

const Size _size = Size(900, 1600);
const List<Color> _palette = <Color>[
  Color(0xffffb547),
  Color(0xff4fc3f7),
  Color(0xfff06292),
  Color(0x66fff7f2),
];
const double _tSec = 1.35;

List<HanabiOrnament> _plan({
  int seed = 20261130,
  double tSec = _tSec,
  Size size = _size,
  double amount = 1,
  bool isChorus = true,
}) =>
    planHanabiOrnaments(
      seed: seed,
      tSec: tSec,
      size: size,
      amount: amount,
      palette: _palette,
      isChorus: isChorus,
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
      ..write(item.tSec.toStringAsFixed(9))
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
    test('21 builders are all exposed and generated, no unknown kinds', () {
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
      final items = _plan();
      final kinds = items.map((item) => item.kind).toSet();
      expect(kinds, expected.toSet());
      expect(items, isNotEmpty);
      for (final item in items) {
        expect(expected, contains(item.kind), reason: 'unknown kind ${item.kind}');
        expect(item.x, inInclusiveRange(0, 1));
        expect(item.y, inInclusiveRange(0, 1));
        expect(item.size, greaterThan(0));
        expect(_palette, contains(item.color));
      }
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

    test('amount=0 returns empty and isChorus changes item count', () {
      expect(_plan(amount: 0), isEmpty);
      expect(_plan(amount: -1), isEmpty);
      final chorus = _plan(isChorus: true);
      final verse = _plan(isChorus: false);
      expect(chorus.length, greaterThan(verse.length));
      expect(verse, isNotEmpty);
    });

    test('planning is stable in portrait and landscape', () {
      for (final size in <Size>[_size, const Size(1600, 900), Size.zero]) {
        final items = _plan(size: size);
        expect(items, isNotEmpty);
        expect(_fingerprint(items), _fingerprint(_plan(size: size)));
      }
    });
  });

  group('hanabi ornaments painter', () {
    test('all 21 kinds paint without throwing across times', () {
      final items = _plan();
      for (final t in const <double>[-1, 0, 0.2, 1.35, 3, 10]) {
        for (final item in items) {
          final one = <HanabiOrnament>[
            HanabiOrnament(
              kind: item.kind,
              x: item.x,
              y: item.y,
              tSec: t,
              seed: item.seed,
              size: item.size,
              color: item.color,
            ),
          ];
          expect(() => _paint(one), returnsNormally, reason: '${item.kind} tSec=$t');
        }
        expect(() => _paint(items), returnsNormally, reason: 'all items tSec=$t');
      }
    });

    test('empty palette and empty item list paint without throwing', () {
      expect(
        () => planHanabiOrnaments(
          seed: 1,
          tSec: 0,
          size: _size,
          amount: 1,
          palette: const <Color>[],
          isChorus: false,
        ),
        returnsNormally,
      );
      expect(() => _paint(const <HanabiOrnament>[]), returnsNormally);
    });
  });
}

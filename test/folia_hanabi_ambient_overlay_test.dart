import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' as flutter_test;
import 'package:test/test.dart';

import 'package:panghu_music/features/folia/hanabi_ambient_overlay.dart';
import 'package:panghu_music/features/folia/hanabi_particles.dart';

Matcher inClosedInterval(num lo, num hi) =>
    allOf(greaterThanOrEqualTo(lo), lessThanOrEqualTo(hi));

/// Distant bursts are time-gated; sweep frames so every layer gets a chance.
List<HanabiAmbientSpec> _itemsOverTime({
  required int seed,
  required double density,
  required double energy,
}) {
  final all = <HanabiAmbientSpec>[];
  for (var frame = 0; frame <= 60; frame++) {
    all.addAll(planHanabiAmbient(
      tSec: frame * 0.5,
      size: _size,
      seed: seed,
      density: density,
      energy: energy,
      palette: _palette,
    ));
  }
  return all;
}

const Size _size = Size(800, 600);
const List<Color> _palette = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFB8F2E6),
  Color(0xFFFFF1A8),
  Color(0xFFD7C4FF),
  Color(0xFFFFC9A8),
];

void main() {
  flutter_test.TestWidgetsFlutterBinding.ensureInitialized();
  group('planHanabiAmbient', () {
    test('six parallax layers are present at healthy density', () {
      final items = _itemsOverTime(seed: 42, density: 1.4, energy: 0.8);
      final layers = items.map((item) => item.layer).toSet();
      for (var layer = 0; layer < 6; layer++) {
        expect(layers.contains(layer), isTrue, reason: 'missing layer $layer');
      }
      expect(hanabiAmbientParallax, <double>[0.2, 0.42, 0.3, 0.55, 1.25, 1.45]);
      for (final item in items) {
        expect(item.x.isFinite, isTrue);
        expect(item.y.isFinite, isTrue);
        expect(item.brightness, inClosedInterval(0, 1));
      }
    });

    test('density=0 returns no items', () {
      final items = planHanabiAmbient(
        tSec: 1,
        size: _size,
        seed: 42,
        density: 0,
        energy: 0.8,
        palette: _palette,
      );
      expect(items, isEmpty);
    });

    test('front/back partition follows ambient.ts:105-115', () {
      final items = _itemsOverTime(seed: 7, density: 1.2, energy: 0.5);
      final back = items.where((item) => !item.isFront).toList();
      final front = items.where((item) => item.isFront).toList();
      expect(back + front, hasLength(items.length));
      expect(back.map((item) => item.layer).toSet(), <int>{0, 1, 2, 3});
      expect(front.map((item) => item.layer).toSet(), <int>{4, 5});
      expect(
        back.every((item) => item.layer != 4 && item.layer != 5),
        isTrue,
      );
      expect(front.every((item) => item.layer == 4 || item.layer == 5), isTrue);
    });

    test('embers fade higher and use quantized flicker', () {
      final items = planHanabiAmbient(
        tSec: 2.2,
        size: _size,
        seed: 11,
        density: 2,
        energy: 0.5,
        palette: _palette,
      );
      final embers = items.where((item) => item.layer == 4).toList();
      expect(embers, isNotEmpty);
      for (final ember in embers) {
        final fade = 0.35 + 0.65 * (ember.y / _size.height).clamp(0, 1);
        expect(fade, greaterThanOrEqualTo(0.35));
        expect(ember.brightness, lessThanOrEqualTo(fade + 1e-9));
      }
    });

    test('distant firework items use real burst presets', () {
      final items = _itemsOverTime(seed: 99, density: 1.5, energy: 0.8);
      final fireworks = items.where((item) => item.distantFirework).toList();
      expect(fireworks, isNotEmpty);
      expect(fireworks.every((item) => item.layer == 3), isTrue);
      expect(fireworks.every((item) => item.burstPreset != null), isTrue);
      expect(
        hanabiBurstCatalog.containsKey(fireworks.first.burstPreset),
        isTrue,
      );
    });
  });

  group('paintHanabiAmbient', () {
    test('paints both render groups without throwing', () {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final items = planHanabiAmbient(
        tSec: 1.5,
        size: _size,
        seed: 3,
        density: 1.2,
        energy: 0.8,
        palette: _palette,
      );
      expect(() => paintHanabiAmbient(canvas, items, front: false),
          returnsNormally);
      expect(
          () => paintHanabiAmbient(canvas, items, front: true), returnsNormally);
    });

    test('distant fireworks render as round soft dots, not squares',
        () async {
      // Blueprint mg/ambient.ts:210-226 renders distant bursts as sprites
      // with the round dot/glow/star4/streak textures. A square fills the
      // corners of its bounding box; a round dot leaves them empty. A
      // square rotated 45 degrees (a diamond) also leaves the corners
      // empty, so the rotated case is checked on the diagonals instead:
      // the diamond's edge sits at 0.707r on the diagonal while the
      // circle still reaches 0.85r there.
      // Previously _drawAmbientItem drew Rect.fromCircle (a solid square).
      const canvasSize = Size(300, 200);
      const radius = 20.0;
      final items = <HanabiAmbientSpec>[
        HanabiAmbientSpec(
          x: 60,
          y: 100,
          depth: hanabiAmbientParallax[3],
          brightness: 1,
          phase: 0,
          color: const Color(0xFFFFC760),
          layer: 3,
          size: radius * 2,
          rotation: 0, // axis-aligned: a square would fill the corners
          distantFirework: true,
        ),
        HanabiAmbientSpec(
          x: 200,
          y: 100,
          depth: hanabiAmbientParallax[3],
          brightness: 1,
          phase: 0,
          color: const Color(0xFFFFC760),
          layer: 3,
          size: radius * 2,
          rotation: math.pi / 4, // rotated: a square reads as a diamond
          distantFirework: true,
        ),
      ];
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height),
        ui.Paint()..color = const Color(0xFF000000),
      );
      paintHanabiAmbient(canvas, items, front: false);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        canvasSize.width.toInt(),
        canvasSize.height.toInt(),
      );
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!
          .buffer
          .asUint8List();
      int pixel(int x, int y) {
        final i = (y * canvasSize.width.toInt() + x) * 4;
        return bytes[i] + bytes[i + 1] + bytes[i + 2];
      }

      // Unrotated item (center 60,100): center is lit, corners of the
      // bounding square stay black for a round dot.
      expect(pixel(60, 100), greaterThan(100));
      expect(pixel(78, 118), lessThan(30));
      expect(pixel(42, 82), lessThan(30));
      expect(pixel(78, 82), lessThan(30));
      expect(pixel(42, 118), lessThan(30));
      // Rotated item (center 200,100): points on the diagonals at 0.85r
      // stay lit for a circle but fall outside a diamond (edge at 0.707r).
      expect(pixel(212, 112), greaterThan(30));
      expect(pixel(188, 88), greaterThan(30));
      expect(pixel(212, 88), greaterThan(30));
      expect(pixel(188, 112), greaterThan(30));
      image.dispose();
    });
  });

  group('paintHanabiOverlay', () {
    test('draws all four overlay elements without throwing', () {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      expect(
        () => paintHanabiOverlay(
          canvas,
          _size,
          accent: const Color(0xFFFFB547),
          ink: const Color(0xFF1C1917),
          paper: const Color(0xFFFFF7F2),
          unit: 600,
        ),
        returnsNormally,
      );
      expect(
        () => paintHanabiOverlay(
          canvas,
          ui.Size.zero,
          accent: const Color(0xFFFFB547),
          ink: const Color(0xFF1C1917),
          paper: const Color(0xFFFFF7F2),
          unit: 0,
        ),
        returnsNormally,
      );
    });
  });
}

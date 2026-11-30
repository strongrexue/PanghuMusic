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

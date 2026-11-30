import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:test/test.dart';

import 'package:panghu_music/features/folia/hanabi_bloom.dart';

void main() {
  group('hanabiBloomSoftKnee', () {
    test('continuous across the threshold', () {
      const threshold = 0.2;
      const knee = 0.25;
      const eps = 1e-6;
      final below = hanabiBloomSoftKnee(threshold - eps, threshold, knee);
      final at = hanabiBloomSoftKnee(threshold, threshold, knee);
      final above = hanabiBloomSoftKnee(threshold + eps, threshold, knee);

      expect((below - at).abs(), lessThan(1e-4));
      expect((above - at).abs(), lessThan(1e-4));
      expect(at, closeTo(0.3125, 1e-9)); // soft²/(4k)/br = .0625/.2
    });

    test('stays in 0..1 and rises above threshold', () {
      const threshold = 0.2;
      const knee = 0.25;
      for (final b in [0.0, 0.05, 0.19, 0.2, 0.5, 1.0, 2.0]) {
        final v = hanabiBloomSoftKnee(b, threshold, knee);
        expect(v, greaterThanOrEqualTo(0.0));
        expect(v, lessThanOrEqualTo(1.0));
      }
      expect(
        hanabiBloomSoftKnee(1.0, threshold, knee),
        greaterThan(hanabiBloomSoftKnee(threshold, threshold, knee)),
      );
      expect(
        hanabiBloomSoftKnee(0.19, threshold, knee),
        lessThan(hanabiBloomSoftKnee(threshold, threshold, knee)),
      );
    });
  });

  group('hanabiBloomTentWeights', () {
    test('eight taps sum to one', () {
      final weights = hanabiBloomTentWeights();
      expect(weights.length, 8);
      expect(
        weights.fold<double>(0.0, (sum, w) => sum + w),
        closeTo(1.0, 1e-12),
      );
    });

    test('matches the 1-2-1-2-2-2-1-2 tent pattern', () {
      final weights = hanabiBloomTentWeights();
      final raw = [1, 2, 1, 2, 1, 2, 1, 2];
      for (var i = 0; i < raw.length; i++) {
        expect(weights[i], closeTo(raw[i] / 12.0, 1e-12));
      }
    });
  });

  group('hanabiBloomCombine', () {
    test('preserves warm hue below peak', () {
      final result = hanabiBloomCombine(
        const Color(0xFF643214),
        const Color(0xFFC86428),
        1.0,
      );
      expect(result.r, greaterThan(result.g));
      expect(result.g, greaterThan(result.b));
      expect(result.b, lessThan(0.5));
    });

    test('peak clamp keeps hue instead of burning to white', () {
      final result = hanabiBloomCombine(
        const Color(0xFFFF8040),
        const Color(0xFFFFFFFF),
        1.0,
      );
      // Hard channel clipping would give (255,255,191); peak clamp stays warm.
      expect(result.g, lessThan(230));
      expect(result.b, lessThan(200));
      expect(result.r, greaterThan(result.g));
      expect(result.g, greaterThan(result.b));
    });
  });

  group('hanabiFlashCores', () {
    test('returns halo + smaller white core', () {
      final cores = hanabiFlashCores(
        center: const Offset(10, 20),
        size: 40,
        alpha: 1.0,
        tint: const Color(0xFFFFD070),
      );
      expect(cores.length, 2);
      expect(cores[0].isWhiteCore, isFalse);
      expect(cores[1].isWhiteCore, isTrue);
      expect(cores[0].color, const Color(0xFFFFD070));
      expect(cores[1].color, Colors.white);
      expect(cores[0].center, cores[1].center);
      expect(cores[1].size, lessThan(cores[0].size));
      expect(cores[0].size, closeTo(22.0, 1e-9));
      expect(cores[1].size, closeTo(14.0, 1e-9));
    });

    test('white core stays smaller at partial alpha', () {
      final cores = hanabiFlashCores(
        center: Offset.zero,
        size: 40,
        alpha: 0.25,
        tint: const Color(0xFFFFD070),
      );
      final k = 1.0 - math.sqrt(0.25);
      expect(cores[0].size, closeTo(40 * (0.55 + 0.6 * math.sqrt(k)), 1e-9));
      expect(cores[1].size, closeTo(40 * 0.35 * (1 - k * 0.6), 1e-9));
      expect(cores[1].size, lessThan(cores[0].size));
      expect(cores[0].alpha, closeTo(0.25 * 0.55, 1e-9));
    });
  });

  group('hanabiBloomStrengthV2', () {
    test('constant floor plus smoothed chorus weight', () {
      expect(
        hanabiBloomStrengthV2(
          baseGlow: 0.8,
          chorusBloom: 1.3,
          chorusWeight: 1.0,
        ),
        closeTo(1.53, 1e-12),
      );
      expect(
        hanabiBloomStrengthV2(
          baseGlow: 0.8,
          chorusBloom: 1.3,
          chorusWeight: 0.0,
        ),
        closeTo(0.36, 1e-12),
      );
    });
  });
}

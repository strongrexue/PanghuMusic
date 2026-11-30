import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/hanabi_effects.dart';
import 'package:panghu_music/features/folia/hanabi_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(int startMs, int endMs, String text) =>
    KaraokeLyricLine(startMs: startMs, endMs: endMs, text: text);

Matcher inClosedInterval(num lo, num hi) =>
    allOf(greaterThanOrEqualTo(lo), lessThanOrEqualTo(hi));

void main() {
  group('hanabiBloomStrength', () {
    test('defaults produce .36 constant + 1.17 chorus = 1.53', () {
      final full = hanabiBloomStrength(
        bloom: 0.8,
        chorusBloom: 1.3,
        weight: 1.0,
      );
      final none = hanabiBloomStrength(
        bloom: 0.8,
        chorusBloom: 1.3,
        weight: 0.0,
      );
      expect(full, closeTo(1.53, 1e-12));
      expect(none, closeTo(0.36, 1e-12));
    });

    test('clamps negative tunings and weight', () {
      expect(
        hanabiBloomStrength(bloom: -1, chorusBloom: 1.3, weight: 1),
        closeTo(1.17, 1e-12),
      );
      expect(
        hanabiBloomStrength(bloom: 0.8, chorusBloom: -2, weight: 1),
        closeTo(0.36, 1e-12),
      );
      expect(
        hanabiBloomStrength(bloom: 0.8, chorusBloom: 1.3, weight: 2),
        closeTo(1.53, 1e-12),
      );
    });
  });

  group('hanabiChorusWeightAt', () {
    test('ramp in is monotonic and reaches 1 at start + .3', () {
      final spans = <HanabiChorusSpan>[(start: 10, end: 20)];
      var previous = 0.0;
      for (final t in [9.5, 9.7, 9.9, 10.1, 10.3]) {
        final weight = hanabiChorusWeightAt(t, spans);
        expect(weight, greaterThanOrEqualTo(previous));
        previous = weight;
      }
      expect(previous, closeTo(1.0, 1e-12));
    });

    test('ramp out is monotonic and zero at end + .9', () {
      final spans = <HanabiChorusSpan>[(start: 10, end: 20)];
      var previous = 1.0;
      for (final t in [19.8, 20.0, 20.3, 20.6, 20.9]) {
        final weight = hanabiChorusWeightAt(t, spans);
        expect(weight, lessThanOrEqualTo(previous));
        previous = weight;
      }
      expect(previous, closeTo(0.0, 1e-12));
      expect(hanabiChorusWeightAt(15, spans), closeTo(1.0, 1e-12));
    });

    test('weight is zero outside the ramp window and with empty spans', () {
      final spans = <HanabiChorusSpan>[(start: 10, end: 20)];
      expect(hanabiChorusWeightAt(9.49, spans), closeTo(0.0, 1e-12));
      expect(hanabiChorusWeightAt(20.91, spans), closeTo(0.0, 1e-12));
      expect(hanabiChorusWeightAt(15, const <HanabiChorusSpan>[]), 0.0);
    });
  });

  group('resolveHanabiBeatShell', () {
    test('gain/strength<=0 returns null', () {
      expect(
        resolveHanabiBeatShell(
          tSec: 1,
          downbeat: false,
          gain: 0,
          strength: 1,
          seed: 42,
        ),
        isNull,
      );
      expect(
        resolveHanabiBeatShell(
          tSec: 1,
          downbeat: true,
          gain: 1,
          strength: 0,
          seed: 42,
        ),
        isNull,
      );
    });

    test('ordinary beat uses normal pool, size/count/radius and ranges', () {
      final shell = resolveHanabiBeatShell(
        tSec: 1.25,
        downbeat: false,
        gain: 0.5,
        strength: 1.0,
        seed: 42,
      )!;
      expect(
        shell.spec,
        isIn(<HanabiBurstPreset>[
          HanabiBurstPreset.botan,
          HanabiBurstPreset.senrin,
          HanabiBurstPreset.strobe,
          HanabiBurstPreset.star,
          HanabiBurstPreset.heart,
          HanabiBurstPreset.ring,
        ]),
      );
      expect(shell.size, closeTo(0.775, 1e-12));
      expect(shell.sparkCount, 28);
      expect(shell.radius, closeTo(0.09 * 0.775, 1e-12));
      expect(shell.durationSec, closeTo(1.1, 1e-12));
      expect(shell.trail, closeTo(0.25, 1e-12));
      expect(shell.sx, inClosedInterval(0.06, 0.94));
      expect(shell.sy, inClosedInterval(0.07, 0.43));
      expect(shell.launch.dy, closeTo(shell.sy, 1e-12));
      expect(shell.seed, 42);
      expect(shell.seedKey, contains(':beat:1250'));
      expect(shell.colorIndices, hasLength(3));
      for (final index in shell.colorIndices) {
        expect(index, inClosedInterval(0, 4));
      }
    });

    test('downbeat uses downbeat pool, stronger count and bottom launch', () {
      final shell = resolveHanabiBeatShell(
        tSec: 2.5,
        downbeat: true,
        gain: 1.0,
        strength: 2.0,
        seed: 42,
      )!;
      expect(
        shell.spec,
        isIn(<HanabiBurstPreset>[
          HanabiBurstPreset.kiku,
          HanabiBurstPreset.ring,
          HanabiBurstPreset.willowRing,
          HanabiBurstPreset.crossette,
          HanabiBurstPreset.palm,
        ]),
      );
      expect(shell.size, closeTo(1.3, 1e-12));
      expect(shell.sparkCount, 120);
      expect(shell.radius, closeTo(0.26, 1e-12));
      expect(shell.durationSec, closeTo(1.7, 1e-12));
      expect(shell.sx, inClosedInterval(0.2, 0.8));
      expect(shell.sy, inClosedInterval(0.12, 0.32));
      expect(shell.launch.dy, 1.0);
    });

    test('same seed and t reproduce the same shell', () {
      HanabiBeatShell build() => resolveHanabiBeatShell(
            tSec: 3.456,
            downbeat: false,
            gain: 0.8,
            strength: 1.2,
            seed: 2026,
          )!;
      final a = build();
      final b = build();
      expect(a.seedKey, b.seedKey);
      expect(a.spec, b.spec);
      expect(a.sx, closeTo(b.sx, 0));
      expect(a.sy, closeTo(b.sy, 0));
      expect(a.size, closeTo(b.size, 0));
      expect(a.sparkCount, b.sparkCount);
      expect(a.colorIndices, b.colorIndices);
    });
  });

  group('chorus spans', () {
    test('empty lyrics are safe', () {
      expect(resolveHanabiChorusSpans(const <KaraokeLyricLine>[]), isEmpty);
      expect(
        resolveHanabiChorusSpans([_line(1000, 2000, 'Verse')]),
        isEmpty,
      );
    });

    test('repeated lines merge when gap < 1.5s', () {
      final spans = resolveHanabiChorusSpans([
        _line(1000, 1900, 'Chorus'),
        _line(2200, 3100, 'Chorus'),
        _line(5000, 5900, 'Verse'),
        _line(8000, 8900, 'Chorus'),
      ]);
      expect(spans, hasLength(2));
      expect(spans[0].start, closeTo(1.0, 1e-12));
      expect(spans[0].end, closeTo(5.0, 1e-12));
      expect(spans[1].start, closeTo(8.0, 1e-12));
      expect(spans[1].end, closeTo(8.9, 1e-12));
    });

    test('mergeGapSec overrides the 1.5s threshold', () {
      final lines = [
        _line(1000, 1900, 'Chorus'),
        _line(2000, 2900, 'Interlude A'), // ends the first chorus span at 2.0s
        _line(4000, 4900, 'Chorus'), // gap = 4.0 - 2.0 = 2.0s
        _line(5000, 5900, 'Interlude B'),
      ];
      expect(resolveHanabiChorusSpans(lines), hasLength(2));
      expect(
        resolveHanabiChorusSpans(lines, mergeGapSec: 2.5),
        hasLength(1),
      );
    });
  });

  group('quality / pulse / bloom approximation', () {
    test('three quality profiles keep maxParticles strictly decreasing', () {
      final full = resolveHanabiQuality('full', 3.0);
      final balanced = resolveHanabiQuality('balanced', 2.0);
      final low = resolveHanabiQuality('low', 1.0);
      expect(full.glowScale, closeTo(1.0, 1e-12));
      expect(full.ambientScale, closeTo(1.0, 1e-12));
      expect(full.levelDrop, 0);
      expect(full.maxParticles, 450);
      expect(balanced.glowScale, closeTo(0.7, 1e-12));
      expect(balanced.ambientScale, closeTo(1.0, 1e-12));
      expect(balanced.levelDrop, 1);
      expect(balanced.maxParticles, 400);
      expect(low.glowScale, closeTo(0.5, 1e-12));
      expect(low.ambientScale, closeTo(0.6, 1e-12));
      expect(low.levelDrop, 2);
      expect(low.maxParticles, 350);
      expect(
        full.maxParticles > balanced.maxParticles &&
            balanced.maxParticles > low.maxParticles,
        isTrue,
      );
    });

    test('new pulse kickDeg=1.6 with legacy default still 6 degrees', () {
      expect(hanabiBeatPulseSpec.kickDeg, closeTo(1.6, 1e-12));
      final fresh = sampleHanabiBeatPulse(1, 0);
      final legacy = hanabiBeatPulse(1, 0);
      expect(fresh.scale, closeTo(1.035, 1e-12));
      expect(fresh.rotation, closeTo(1.6 * math.pi / 180, 1e-12));
      expect(legacy.rotation, closeTo(6 * math.pi / 180, 1e-12));
      expect(sampleHanabiBeatPulse(1, 1).scale, closeTo(1.08, 1e-12));
    });

    test('base dpr is clamped to 1..2', () {
      expect(hanabiBaseResolution(0), 1.0);
      expect(hanabiBaseResolution(0.5), 1.0);
      expect(hanabiBaseResolution(1.5), closeTo(1.5, 1e-12));
      expect(hanabiBaseResolution(4), 2.0);
    });

    test('color modes and bloom tints are exposed without importing C', () {
      expect(resolveHanabiColorMode('Vivid'), HanabiColorMode.vivid);
      expect(resolveHanabiColorMode(' theme '), HanabiColorMode.theme);
      expect(resolveHanabiColorMode('unknown'), HanabiColorMode.mixed);
      expect(hanabiFireworkBloomSpec.tint, const Color(0xFFFFF5E6));
      expect(hanabiScreenBloomSpec.tint, const Color(0xFFFFF2FA));
      expect(hanabiFireworkBloomSpec.padding, 48);
      expect(hanabiScreenBloomSpec.padding, 0);
      expect(hanabiFireworkBloomSpec.threshold, closeTo(0.2, 1e-12));
      expect(hanabiScreenBloomSpec.threshold, closeTo(0.5, 1e-12));
    });

    test('levelDrop drops blur layers and renormalizes weights', () {
      expect(hanabiBloomBlurLayerCount(0), 3);
      expect(hanabiBloomBlurLayerCount(1), 2);
      expect(hanabiBloomBlurLayerCount(2), 1);
      expect(
        hanabiBloomBlurSigmas(HanabiBloomLayer.firework),
        <double>[4, 10, 24],
      );
      final balanced = hanabiBloomBlurSigmas(
        HanabiBloomLayer.firework,
        glowScale: 0.7,
        levelDrop: 1,
      );
      expect(balanced, hasLength(2));
      expect(balanced[0], closeTo(2.8, 1e-12));
      expect(balanced[1], closeTo(7.0, 1e-12));
      final weights = hanabiBloomBlurWeights(
        HanabiBloomLayer.firework,
        levelDrop: 1,
      );
      expect(weights[0], closeTo(0.625, 1e-12));
      expect(weights[1], closeTo(0.375, 1e-12));
      expect(
        hanabiBloomBlurWeights(
          HanabiBloomLayer.firework,
          levelDrop: 2,
        ).single,
        closeTo(1.0, 1e-12),
      );
    });
  });
}

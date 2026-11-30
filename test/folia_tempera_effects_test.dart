import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/tempera_effects.dart';

FoliaEnvelopeSnapshot _levels({
  double bass = 1,
  double vocals = 1,
  double other = 1,
  double pad = 0.8,
  double vocalBody = 0.6,
  double kick = 0,
  double snare = 0,
  double hat = 0,
  double energy = 0,
}) {
  return FoliaEnvelopeSnapshot(
    drums: 0,
    bass: bass,
    vocals: vocals,
    other: other,
    energy: energy,
    kick: kick,
    snare: snare,
    hat: hat,
    vocalAir: 0,
    brightness: 0,
    vocalBody: vocalBody,
    pad: pad,
  );
}

void main() {
  group('sampleTemperaMusicMotion', () {
    test('per-pixel d: centre has no vignette and full glow, corner the reverse',
        () {
      final levels = _levels();
      final centre = sampleTemperaMusicMotion(
        uv: const Offset(0.5, 0.5),
        levels: levels,
        timeSec: 0,
      );
      final corner = sampleTemperaMusicMotion(
        uv: const Offset(1, 1),
        levels: levels,
        timeSec: 0,
      );

      expect(centre.vignette, 0);
      expect(corner.vignette, greaterThan(0.3));
      expect(centre.glow, closeTo(0.26, 1e-12));
      expect(corner.glow, 0);

      final off = sampleTemperaMusicMotion(
        uv: const Offset(1, 1),
        levels: levels,
        timeSec: 1,
        off: true,
      );
      expect(off.vignette + off.glow + off.lift + off.stripe, 0);
    });

    test('all four layer constants match blueprint :74/:79/:84/:90', () {
      // timeSec = 48/2.1 makes uv.y*96 - timeSec*2.1 = 0 -> band = 0.5.
      final centre = sampleTemperaMusicMotion(
        uv: const Offset(0.5, 0.5),
        levels: _levels(
          bass: 1,
          vocals: 1,
          other: 1,
          pad: 0.62,
          vocalBody: 0.5,
        ),
        timeSec: 48 / 2.1,
      );
      // energy = max(0.62, 0.5*0.9) = 0.62.
      expect(centre.vignette, 0);
      expect(centre.glow, closeTo(0.26, 1e-12));
      expect(centre.lift, closeTo((0.62 - 0.42) * 0.2, 1e-12));
      expect(centre.stripe, closeTo(0.5 * 0.055, 1e-12));
    });

    test('same levels, different uv: vignette/glow/stripe all change', () {
      final levels = _levels();
      final a = sampleTemperaMusicMotion(
        uv: const Offset(0.5, 0.5),
        levels: levels,
        timeSec: 0.3,
      );
      final b = sampleTemperaMusicMotion(
        uv: const Offset(0.9, 0.2),
        levels: levels,
        timeSec: 0.3,
      );
      expect(a.vignette, isNot(closeTo(b.vignette, 1e-6)));
      expect(a.glow, isNot(closeTo(b.glow, 1e-6)));
      expect(a.stripe, isNot(closeTo(b.stripe, 1e-6)));
    });

    test('energy comes from pad/vocalBody, not raw levels.energy', () {
      final sample = sampleTemperaMusicMotion(
        uv: const Offset(0.5, 0.5),
        levels: _levels(
          pad: 0.5,
          vocalBody: 0.8,
          energy: 1,
        ),
        timeSec: 0,
      );
      expect(sample.lift, closeTo((0.8 * 0.9 - 0.42) * 0.2, 1e-12));
      expect(sample.lift, isNot(closeTo((1 - 0.42) * 0.2, 1e-12)));
    });
  });

  group('temperaInkStamps', () {
    const size = Size(800, 600);
    const accent = Color(0xFF336699);

    test('hat is never a flash driver (blueprint :204)', () {
      final hatOnly = temperaInkStamps(
        timeSec: 0.01,
        levels: _levels(hat: 1, kick: 0, snare: 0),
        size: size,
        accent: accent,
      );
      final kickAndHat = temperaInkStamps(
        timeSec: 0.01,
        levels: _levels(hat: 1, kick: 1, snare: 0),
        size: size,
        accent: accent,
      );
      // Only the resting stain remains; no flash stamp is driven by the hat.
      expect(hatOnly.where((s) => s.alpha > 0.1), isEmpty);
      expect(kickAndHat.where((s) => s.alpha > 0.1).length, 1);
    });

    test('attack 0 -> 1, hold 1, fall exponential (blueprint :226-232)', () {
      final levels = _levels(kick: 1, snare: 0);
      // Flash alphas are above the resting stain (0.07), so filter by >0.1.
      double flashAlphaAt(double t) {
        final flashes = temperaInkStamps(
          timeSec: t,
          levels: levels,
          size: size,
          accent: accent,
        ).where((s) => s.alpha > 0.1).toList();
        if (flashes.isEmpty) return 0;
        return flashes.reduce((a, b) => a.alpha >= b.alpha ? a : b).alpha;
      }

      expect(flashAlphaAt(0), 0); // attack has not started
      expect(flashAlphaAt(0.0075), closeTo(0.5 * 0.28, 1e-6)); // mid-attack
      expect(flashAlphaAt(0.0149), closeTo(0.28 * 0.0149 / 0.015, 1e-6));
      expect(flashAlphaAt(0.1), closeTo(0.28, 1e-6)); // hold
      expect(flashAlphaAt(0.19),
          closeTo(0.28 * math.exp(-0.015 / 0.09), 1e-6)); // fall
      expect(flashAlphaAt(0.21),
          closeTo(0.28 * 0.01 / 0.015, 1e-6)); // next slot's attack

      final hold = temperaInkStamps(
        timeSec: 0.1,
        levels: levels,
        size: size,
        accent: accent,
      ).firstWhere((s) => s.alpha > 0.1);
      expect(hold.color, accent);
    });

    test('stain lifts during a flash, recovers at rest; off hides all (:448)', () {
      final hit = _levels(kick: 1);
      final resting = temperaInkStamps(
        timeSec: 0.19,
        levels: _levels(),
        size: size,
        accent: accent,
      ).first.alpha;
      final lifted = temperaInkStamps(
        timeSec: 0.1,
        levels: hit,
        size: size,
        accent: accent,
      ).first.alpha;
      expect(resting, closeTo(0.07, 1e-12));
      expect(lifted, closeTo(0.007, 1e-12));
      expect(
        temperaInkStamps(
          timeSec: 0.1,
          levels: hit,
          size: size,
          accent: accent,
          off: true,
        ),
        isEmpty,
      );
    });
  });

  group('pickTemperaTextColor', () {
    test('5-tap average smooths a single-pixel binary flip (:64-69)', () {
      const ink = Color(0xFF000000);
      const paper = Color(0xFFFFFFFF);
      var taps = 0;
      // Only the centre tap is white => luminance 0.4, still closer to ink;
      // a single-tap rule would flip to ink at this very pixel.
      Color backdrop(Offset p) {
        taps++;
        return p.dx == 0.5 && p.dy == 0.5
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000);
      }

      final color = pickTemperaTextColor(
        pixel: const Offset(0.5, 0.5),
        sampleBackdrop: backdrop,
        ink: ink,
        paper: paper,
      );
      expect(taps, 5);
      expect(color, paper);
    });

    test('premultiply undo uses alpha-normalised luminance (:52-59)', () {
      const ink = Color(0x00000000);
      const paper = Color(0xFFFFFFFF);
      Color backdrop(Offset _) => const Color(0x80FFFFFF); // half alpha white
      final color = pickTemperaTextColor(
        pixel: const Offset(0.5, 0.5),
        sampleBackdrop: backdrop,
        ink: ink,
        paper: paper,
      );
      // alpha 0.5 -> straight white -> lum 1 -> ink is further.
      expect(color, ink);
    });

    test('textInversion=false returns ink directly', () {
      final color = pickTemperaTextColor(
        pixel: const Offset(0.5, 0.5),
        sampleBackdrop: (_) => const Color(0xFFFFFFFF),
        ink: const Color(0xFF123456),
        paper: const Color(0xFFFEDCBA),
        textInversion: false,
      );
      expect(color, const Color(0xFF123456));
    });

    test('bias pushes the decision towards ink (:75)', () {
      // Backdrop luminance ~0.498: just on the paper side when bias=0;
      // a small positive bias must flip to ink.
      Color backdrop(Offset _) => const Color(0xFF7F7F7F);
      final withoutBias = pickTemperaTextColor(
        pixel: const Offset(0.5, 0.5),
        sampleBackdrop: backdrop,
        ink: const Color(0xFF000000),
        paper: const Color(0xFFFFFFFF),
      );
      final withBias = pickTemperaTextColor(
        pixel: const Offset(0.5, 0.5),
        sampleBackdrop: backdrop,
        ink: const Color(0xFF000000),
        paper: const Color(0xFFFFFFFF),
        bias: 0.05,
      );
      expect(withoutBias, const Color(0xFFFFFFFF));
      expect(withBias, const Color(0xFF000000));
    });
  });

  group('temperaCornerMarks', () {
    test('four segments, width 1.5 / alpha 0.5, hidden when disabled (:33-41)', () {
      final marks = temperaCornerMarks(
        size: const Size(800, 600),
        unusedColor: null,
        showCornerMarks: true,
      );
      expect(marks.length, 4);
      for (final mark in marks) {
        expect(mark.width, 1.5);
        expect(mark.alpha, 0.5);
        expect((mark.a - mark.b).distance, closeTo(14, 1e-12));
      }
      // Top-left L and bottom-right L (paddingY floor = 28 at height 600).
      expect(marks[0].a, const Offset(36, 42));
      expect(marks[0].b, const Offset(36, 28));
      expect(marks[1].a, const Offset(36, 28));
      expect(marks[1].b, const Offset(50, 28));
      expect(marks[2].a, const Offset(750, 572));
      expect(marks[2].b, const Offset(764, 572));
      expect(marks[3].a, const Offset(764, 572));
      expect(marks[3].b, const Offset(764, 558));

      expect(
        temperaCornerMarks(
          size: const Size(800, 600),
          unusedColor: null,
          showCornerMarks: false,
        ),
        isEmpty,
      );

      // Padding floor at a small size, and every arm stays axis-aligned.
      final small = temperaCornerMarks(
        size: const Size(200, 100),
        unusedColor: Colors.white,
        showCornerMarks: true,
      );
      expect(small.first.a.dx, 28);
      expect(small.first.a.dy, 42);
      for (final mark in small) {
        final delta = mark.a - mark.b;
        expect(delta.dx == 0 || delta.dy == 0, isTrue);
        expect(math.min(delta.dx.abs(), delta.dy.abs()), 0);
      }
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/tempera_transitions.dart';

void main() {
  const eps = 1e-9;

  group('tempera easing', () {
    test('bezier easings are exact at 0 and 1', () {
      for (final ease in <double Function(double)>[
        easeTemperaEnter,
        easeTemperaInOut,
        easeTemperaSoftBack,
      ]) {
        expect(ease(0), closeTo(0, eps));
        expect(ease(1), closeTo(1, eps));
      }
      // Out-of-range input is clamped like the blueprint's clamp01.
      expect(easeTemperaInOut(-2), closeTo(0, eps));
      expect(easeTemperaEnter(5), closeTo(1, eps));
    });

    test('bezier easings are monotonic on 0..1', () {
      // softBack is deliberately excluded: it overshoots ~1.07 then settles
      // back to 1, so it is not monotonic (temperaMotionEasing.ts:44-48).
      for (final ease in <double Function(double)>[
        easeTemperaEnter,
        easeTemperaInOut,
      ]) {
        var previous = ease(0);
        for (var i = 1; i <= 100; i += 1) {
          final current = ease(i / 100);
          expect(current, greaterThanOrEqualTo(previous - eps));
          previous = current;
        }
      }
    });

    test('soft back uses c = 1.42 with mild overshoot', () {
      expect(easeTemperaSoftBack(0.8), greaterThan(0.8));
      final u = 0.8 - 1;
      expect(
        easeTemperaSoftBack(0.8),
        closeTo(1 + 2.42 * u * u * u + 1.42 * u * u, eps),
      );
    });
  });

  group('temperaTransitionFrame', () {
    test('block-wipe at p=0/0.5/1 sweeps 0/1/2, scene stays opaque', () {
      final start = temperaTransitionFrame(
          kind: TemperaTransitionKind.blockWipe, p: 0);
      final mid = temperaTransitionFrame(
          kind: TemperaTransitionKind.blockWipe, p: 0.5);
      final end = temperaTransitionFrame(
          kind: TemperaTransitionKind.blockWipe, p: 1);
      expect(start.wipe, closeTo(0, eps));
      expect(mid.wipe, closeTo(1, eps));
      expect(end.wipe, closeTo(2, eps));
      for (final frame in <TemperaTransitionFrame>[start, mid, end]) {
        expect(frame.offsetX, closeTo(0, eps));
        expect(frame.offsetY, closeTo(0, eps));
        expect(frame.scale, closeTo(1, eps));
        expect(frame.blurSigma, closeTo(0, eps));
        expect(frame.exitAlpha, closeTo(1, eps));
        expect(frame.enterAlpha, closeTo(1, eps));
      }
    });

    test('block-wipe exit wipe stays in 0..1 and enter in 1..2', () {
      var previousExit = -1.0;
      var previousEnter = 1.0;
      for (var i = 0; i <= 50; i += 1) {
        final p = i / 100; // 0..0.5 exit
        final frame = temperaTransitionFrame(
            kind: TemperaTransitionKind.blockWipe, p: p);
        expect(frame.wipe, inInclusiveRange(0, 1));
        expect(frame.wipe, greaterThanOrEqualTo(previousExit));
        previousExit = frame.wipe;
      }
      for (var i = 50; i <= 100; i += 1) {
        final p = i / 100; // 0.5..1 enter
        final frame = temperaTransitionFrame(
            kind: TemperaTransitionKind.blockWipe, p: p);
        expect(frame.wipe, inInclusiveRange(1, 2));
        expect(frame.wipe, greaterThanOrEqualTo(previousEnter));
        previousEnter = frame.wipe;
      }
    });

    test('camera-pan offsets: exit positive, enter negative', () {
      final exit = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.25);
      final enter = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.75);
      final end = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 1);
      expect(exit.offsetX, greaterThan(0));
      expect(exit.offsetY, closeTo(0, eps));
      expect(enter.offsetX, lessThan(0));
      expect(enter.offsetY, closeTo(0, eps));
      expect(end.offsetX, closeTo(0, eps)); // arrived on the flow vector

      // Exact blueprint values at the two boundary frames.
      final exitEnd = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.5);
      expect(exitEnd.offsetX, closeTo(0.5, eps));
      expect(exitEnd.scale, closeTo(1.03, eps));
      final enterStart = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.5001);
      expect(enterStart.offsetX, closeTo(-0.5, 1e-3));
      expect(enterStart.scale, closeTo(1.03, 1e-3));
    });

    test('camera-pan alpha fade boundaries at linear 0.72/0.3', () {
      // Exit linear = p*2: alpha held until p=0.36, zero at p=0.5.
      final held = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.36);
      final gone = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.5);
      expect(held.exitAlpha, closeTo(1, eps));
      expect(gone.exitAlpha, closeTo(0, eps));
      // Enter linear = (p-0.5)*2: fades in by p=0.65, opaque afterwards.
      final starting = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.5);
      final arrived = temperaTransitionFrame(
          kind: TemperaTransitionKind.cameraPan, p: 0.65);
      expect(starting.enterAlpha, closeTo(0, eps));
      expect(arrived.enterAlpha, closeTo(1, eps));
    });

    test('shape-carry blur grows with away; drift/alpha at p=0/0.5/1', () {
      final blurred = <double>[];
      for (final p in <double>[0, 0.15, 0.3, 0.45, 0.5]) {
        blurred.add(temperaTransitionFrame(
                kind: TemperaTransitionKind.shapeCarry, p: p)
            .blurSigma);
      }
      for (var i = 1; i < blurred.length; i += 1) {
        expect(blurred[i], greaterThan(blurred[i - 1]));
      }
      expect(blurred.last, closeTo(6, eps)); // away = 1 at exit end

      for (final p in <double>[0.5, 0.65, 0.8, 0.95, 1]) {
        final frame = temperaTransitionFrame(
            kind: TemperaTransitionKind.shapeCarry, p: p);
        final away = p <= 0.5
            ? easeTemperaInOut(p * 2)
            : 1 - easeTemperaInOut((p - 0.5) * 2);
        expect(frame.blurSigma, closeTo(away * 6, eps));
        expect(frame.scale, closeTo(1 + away * 0.07, eps));
      }
      expect(
        temperaTransitionFrame(
                kind: TemperaTransitionKind.shapeCarry, p: 1)
            .blurSigma,
        closeTo(0, eps),
      );

      final start = temperaTransitionFrame(
          kind: TemperaTransitionKind.shapeCarry, p: 0);
      final mid = temperaTransitionFrame(
          kind: TemperaTransitionKind.shapeCarry, p: 0.5);
      final end = temperaTransitionFrame(
          kind: TemperaTransitionKind.shapeCarry, p: 1);
      expect(start.offsetX, closeTo(0, eps));
      expect(start.exitAlpha, closeTo(1, eps));
      expect(start.enterAlpha, closeTo(0, eps));
      expect(mid.offsetX, closeTo(0.09, eps)); // exit drift = eased*0.09
      expect(mid.exitAlpha, closeTo(0, eps)); // exit fully faded
      expect(mid.enterAlpha, closeTo(0, eps)); // enter not yet faded in
      expect(mid.blurSigma, closeTo(6, eps));
      expect(end.offsetX, closeTo(0, eps)); // enter drift = (eased-1)*0.09
      expect(end.exitAlpha, closeTo(0, eps));
      expect(end.enterAlpha, closeTo(1, eps));
      expect(end.scale, closeTo(1, eps));
    });
  });

  group('temperaCameraFrame', () {
    test('p=0 rests at zero offset/scale/rotation', () {
      final frame = temperaCameraFrame(p: 0, intensity: 1, revealDone: 1);
      expect(frame.offset.dx, closeTo(0, eps));
      expect(frame.offset.dy, closeTo(0, eps));
      expect(frame.scale, closeTo(0, eps));
      expect(frame.rotation, closeTo(0, eps));
    });

    test('revealDone=0 suppresses breathing entirely', () {
      for (final p in <double>[0, 0.1, 0.4, 0.7, 1, 1.5]) {
        final frame = temperaCameraFrame(p: p, intensity: 2, revealDone: 0);
        expect(frame.offset, equals(Offset.zero));
        expect(frame.scale, closeTo(0, eps));
        expect(frame.rotation, closeTo(0, eps));
      }
    });

    test('intensity=2 doubles every breathing amplitude', () {
      for (final p in <double>[0.1, 0.2, 0.35, 0.6, 0.9, 1.2]) {
        final base = temperaCameraFrame(p: p, intensity: 1, revealDone: 1);
        final doubled = temperaCameraFrame(p: p, intensity: 2, revealDone: 1);
        expect(doubled.offset.dx, closeTo(base.offset.dx * 2, eps));
        expect(doubled.offset.dy, closeTo(base.offset.dy * 2, eps));
        expect(doubled.scale, closeTo(base.scale * 2, eps));
        expect(doubled.rotation, closeTo(base.rotation * 2, eps));
      }
      expect(
        temperaCameraFrame(p: 0.4, intensity: 0, revealDone: 1).offset,
        equals(Offset.zero),
      );
    });
  });

  group('temperaShotHandoffSec', () {
    test('clamps to 0.4 minimum and 1.1 maximum', () {
      expect(temperaShotHandoffSec(0.4), closeTo(0.4, eps));
      expect(temperaShotHandoffSec(1), closeTo(0.4, eps));
      expect(temperaShotHandoffSec(1.5), closeTo(0.45, eps));
      expect(temperaShotHandoffSec(2), closeTo(0.6, eps));
      expect(temperaShotHandoffSec(3.6666), closeTo(1.09998, 1e-4));
      expect(temperaShotHandoffSec(11 / 3), closeTo(1.1, 1e-9));
      expect(temperaShotHandoffSec(60), closeTo(1.1, eps));
    });
  });
}

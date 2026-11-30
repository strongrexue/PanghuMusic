import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_particles.dart';

const Color _kColor = Color(0xff4fc3f7);

HanabiBurstPlan _plan(
  HanabiBurstPreset preset, {
  int seed = 1234,
  double amount = 1,
  double birth = 0,
  double delay = 0,
}) {
  return planHanabiBurst(
    preset: preset,
    seed: seed,
    center: const Offset(200, 150),
    color: _kColor,
    unit: 400,
    scale: 1,
    amount: amount,
    birth: birth,
    delay: delay,
  );
}

void main() {
  group('hanabi catalog and plan', () {
    test('14 presets all produce particles', () {
      for (final preset in HanabiBurstPreset.values) {
        final plan = _plan(preset);
        final total = plan.sparks.length + plan.starHeads.length;
        expect(total, greaterThan(0), reason: '$preset produced no particles');
      }
      expect(HanabiBurstPreset.values.length, 14);
      expect(hanabiBurstCatalog.length, 14);
    });

    test('catalog values match deep report table', () {
      const expected = <HanabiBurstPreset, List<double>>{
        HanabiBurstPreset.kiku: <double>[96, .30, 1.9, .65, .2],
        HanabiBurstPreset.botan: <double>[84, .26, 1.4, .10, .1],
        HanabiBurstPreset.yanagi: <double>[64, .30, 3.2, .90, .3],
        HanabiBurstPreset.kamuro: <double>[110, .36, 3.6, .95, .55],
        HanabiBurstPreset.senrin: <double>[72, .22, 1.7, .30, .45],
        HanabiBurstPreset.ring: <double>[60, .26, 1.4, .30, .1],
        HanabiBurstPreset.heart: <double>[60, .20, 1.6, .20, .2],
        HanabiBurstPreset.star: <double>[55, .20, 1.6, .20, .3],
        HanabiBurstPreset.palm: <double>[36, .32, 2.3, .80, .1],
        HanabiBurstPreset.crossette: <double>[40, .26, 1.9, .40, .2],
        HanabiBurstPreset.strobe: <double>[72, .28, 2.3, .15, 1.0],
        HanabiBurstPreset.hachi: <double>[50, .24, 1.6, .60, .5],
        HanabiBurstPreset.willowRing: <double>[100, .34, 2.8, .70, .3],
        HanabiBurstPreset.mine: <double>[84, .50, 1.8, .70, .3],
      };
      for (final entry in expected.entries) {
        final spec = hanabiBurstCatalog[entry.key]!;
        final v = entry.value;
        expect(spec.count, v[0].round(), reason: '${entry.key}.count');
        expect(spec.radius, closeTo(v[1], 1e-9), reason: '${entry.key}.radius');
        expect(spec.duration, closeTo(v[2], 1e-9), reason: '${entry.key}.duration');
        expect(spec.trail, closeTo(v[3], 1e-9), reason: '${entry.key}.trail');
        expect(spec.spread, closeTo(v[4], 1e-9), reason: '${entry.key}.spread');
      }
    });

    test('same seed is deterministic and different seed differs', () {
      final a = _plan(HanabiBurstPreset.kiku, seed: 42);
      final b = _plan(HanabiBurstPreset.kiku, seed: 42);
      final c = _plan(HanabiBurstPreset.kiku, seed: 43);
      expect(a.sparks.length, b.sparks.length);
      for (var i = 0; i < a.sparks.length; i++) {
        expect(a.sparks[i].vx, closeTo(b.sparks[i].vx, 1e-12));
        expect(a.sparks[i].phase, closeTo(b.sparks[i].phase, 1e-12));
        expect(a.sparks[i].endColor.toARGB32(), b.sparks[i].endColor.toARGB32());
      }
      expect(a.sparks.first.vx, isNot(closeTo(c.sparks.first.vx, 1e-6)));
    });

    test('rank is monotonic in golden-ratio sequence', () {
      final plan = _plan(HanabiBurstPreset.kiku);
      final gold = 0.6180339887498949;
      for (var i = 0; i < plan.sparks.length; i++) {
        expect(
          plan.sparks[i].rank,
          closeTo(((i + 1) * gold) % 1.0, 1e-12),
        );
      }
    });

    test('amount clamps 10..160 and scales base count', () {
      final low = _plan(HanabiBurstPreset.botan, amount: 0);
      expect(low.sparks.length + low.starHeads.length, 10);
      final big = _plan(HanabiBurstPreset.kamuro, amount: 5);
      expect(big.sparks.length + big.starHeads.length, 160);
      final half = _plan(HanabiBurstPreset.kiku, amount: 0.5);
      expect(half.sparks.length + half.starHeads.length, 48);
    });

    test('colors and textures are deterministic with seed', () {
      final a = _plan(HanabiBurstPreset.strobe, seed: 9);
      final b = _plan(HanabiBurstPreset.strobe, seed: 9);
      expect(a.sparks.map((s) => s.color.toARGB32()).toList(),
          b.sparks.map((s) => s.color.toARGB32()).toList());
      expect(a.sparks.map((s) => s.texture).toList(),
          b.sparks.map((s) => s.texture).toList());
      expect(HanabiTexture.values.length, 8);
    });

    test('hachi spiral radius and crossette split are closed-form', () {
      final hachi = _plan(HanabiBurstPreset.hachi).sparks.first;
      expect(hachi.spiral, greaterThan(0));
      double radiusAt(double tau) =>
          hachi.spiral * (1 - math.exp(-3 * tau));
      expect(radiusAt(0.1), lessThan(radiusAt(0.5)));
      expect(radiusAt(0.5), lessThan(radiusAt(2.0)));

      final crossette = _plan(HanabiBurstPreset.crossette);
      final parents = crossette.sparks.where((s) => s.split != null).toList();
      expect(parents.length, greaterThan(0));
      final p = parents.first;
      final split = p.split!;
      final e = math.exp(-p.drag * split);
      final f = (1 - e) / p.drag;
      final sx = p.vx * f;
      final sy = p.vy * f + p.fall * (split - f);
      final children = crossette.sparks.where((s) =>
          s.birth > p.birth && s.seed == p.seed && s.x0 == p.x0 + sx &&
          (s.y0 - (p.y0 + sy)).abs() < 1e-6).toList();
      expect(children.length, 4);
    });
  });

  group('draw and budget', () {
    test('t=0 and t=large closed-form boundaries yield no ops', () {
      final plan = _plan(HanabiBurstPreset.kiku, seed: 3);
      expect(
        drawHanabiBursts(<HanabiBurstPlan>[plan],
            tSec: 0, budget: 400, resolution: 1),
        isEmpty,
      );
      final all = <HanabiBurstPlan>[];
      for (final preset in HanabiBurstPreset.values) {
        all.add(_plan(preset, seed: 7));
      }
      expect(
        drawHanabiBursts(all,
            tSec: 100, budget: 400, resolution: 1),
        isEmpty,
      );
    });

    test('mid-flight produces ops and respects budget=400', () {
      final plans = <HanabiBurstPlan>[];
      for (final preset in HanabiBurstPreset.values) {
        plans.add(_plan(preset, seed: 11));
      }
      final ops = drawHanabiBursts(plans,
          tSec: 0.35, budget: 400, resolution: 1);
      expect(ops.isNotEmpty, true);
      expect(ops.length <= 400, isTrue);
      expect(ops.any((o) => o.additive), true);
      expect(ops.any((o) => !o.additive), true);
    });

    test('flash is emitted first and never thinned under tight budget', () {
      final plan = _plan(HanabiBurstPreset.kiku, seed: 5);
      final ops = drawHanabiBursts(<HanabiBurstPlan>[plan],
          tSec: 0.01, budget: 1, resolution: 1);
      expect(ops.length, 1);
      expect(ops.single.additive, true);
      expect(ops.single.texture, HanabiTexture.glow);
    });

    test('detail=false reduces trail segments', () {
      final plan = _plan(HanabiBurstPreset.yanagi, seed: 8);
      final full = drawHanabiBursts(<HanabiBurstPlan>[plan],
          tSec: 0.4, budget: 1400, resolution: 1, detail: true);
      final low = drawHanabiBursts(<HanabiBurstPlan>[plan],
          tSec: 0.4, budget: 1400, resolution: 1, detail: false);
      expect(low.length, lessThan(full.length));
    });

    test('empty plan list is safe', () {
      expect(
        drawHanabiBursts(<HanabiBurstPlan>[],
            tSec: 1, budget: 400, resolution: 1),
        isEmpty,
      );
      expect(
        drawHanabiBursts(<HanabiBurstPlan>[planHanabiBurst(
          preset: HanabiBurstPreset.kiku,
          seed: 1,
          center: Offset.zero,
          color: _kColor,
          unit: 100,
          scale: 1,
          amount: 0,
        )], tSec: 1, budget: 0, resolution: 1),
        isEmpty,
      );
    });
  });

  group('ambient and textures', () {
    test('ambient is deterministic and empty palette is safe', () {
      final size = Size(800, 600);
      final a = hanabiAmbientOps(
        tSec: 1.25,
        size: size,
        seed: 77,
        density: 1,
        energy: 0.5,
        palette: <Color>[_kColor, Colors.amber, Colors.pink],
      );
      final b = hanabiAmbientOps(
        tSec: 1.25,
        size: size,
        seed: 77,
        density: 1,
        energy: 0.5,
        palette: <Color>[_kColor, Colors.amber, Colors.pink],
      );
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].tint.toARGB32(), b[i].tint.toARGB32());
        expect(a[i].rect.left, closeTo(b[i].rect.left, 1e-12));
      }
      expect(
        hanabiAmbientOps(
          tSec: 1,
          size: size,
          seed: 1,
          density: 1,
          energy: 0.5,
          palette: <Color>[],
        ).isNotEmpty,
        true,
      );
    });

    test('ambient density scales particle count', () {
      final size = Size(800, 600);
      int count(double density) => hanabiAmbientOps(
            tSec: 2,
            size: size,
            seed: 3,
            density: density,
            energy: 0.5,
            palette: <Color>[_kColor],
          ).length;
      expect(count(2), greaterThan(count(1)));
      expect(count(1), greaterThan(count(0.5)));
      expect(count(0), 0);
    });

    test('energy tier changes distant firework count', () {
      final size = Size(1200, 800);
      int count(double energy) => hanabiAmbientOps(
            tSec: 12,
            size: size,
            seed: 21,
            density: 1,
            energy: energy,
            palette: <Color>[_kColor, Colors.amber, Colors.pink, Colors.teal, Colors.red],
          ).length;
      expect(count(0.9), greaterThan(count(0.1)));
    });

    test('all 8 texture kinds build or are skipped without GPU', () {
      for (final kind in HanabiTexture.values) {
        ui.Image? image;
        try {
          image = buildHanabiTexture(kind, 1);
        } on Object catch (_) {
          // headless flutter_test may have no raster surface; pixel assertions
          // are intentionally skipped per task.
          continue;
        }
        expect(image.width, greaterThan(0));
        expect(image.height, greaterThan(0));
        image.dispose();
      }
    });

    test('paintHanabiOps tolerates empty atlas and empty ops', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      expect(
        () => paintHanabiOps(canvas, <HanabiDrawOp>[], <ui.Image>[]),
        returnsNormally,
      );
      const op = HanabiDrawOp(
        texture: HanabiTexture.dot,
        rect: Rect.fromLTWH(0, 0, 10, 10),
        rotation: 0,
        alpha: 0.5,
        tint: _kColor,
        additive: false,
      );
      expect(
        () => paintHanabiOps(canvas, <HanabiDrawOp>[op], <ui.Image>[]),
        returnsNormally,
      );
      recorder.endRecording().dispose();
    });
  });
}

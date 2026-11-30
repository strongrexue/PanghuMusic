import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_collage.dart';

const Size _size = Size(900, 1600);
const Color _primary = Color(0xFF1C1917);
const Color _accent = Color(0xFFFFB547);
const Color _ink = Color(0xFF2B1F3D);
const Color _paper = Color(0xFFFFF7F2);

Map<String, int> _kindCounts(List<HanabiDecorItem> items) {
  final counts = <String, int>{};
  for (final item in items) {
    counts[item.kind] = (counts[item.kind] ?? 0) + 1;
  }
  return counts;
}

String _fingerprint(List<HanabiDecorItem> items) {
  final buffer = StringBuffer();
  for (final item in items) {
    buffer
      ..write(item.kind)
      ..write('|')
      ..write(item.text)
      ..write('|')
      ..write(item.layer.name)
      ..write('|')
      ..write(item.color.toARGB32().toRadixString(16))
      ..write('|')
      ..write(item.alpha.toStringAsFixed(8))
      ..write('|')
      ..write(item.angle.toStringAsFixed(8))
      ..write('|')
      ..write(item.rect.left.toStringAsFixed(8))
      ..write(',')
      ..write(item.rect.top.toStringAsFixed(8))
      ..write(',')
      ..write(item.rect.width.toStringAsFixed(8))
      ..write(',')
      ..write(item.rect.height.toStringAsFixed(8))
      ..write('|')
      ..write(item.at.toStringAsFixed(8))
      ..write('|')
      ..writeln(item.duration.toStringAsFixed(8));
  }
  return buffer.toString();
}

List<HanabiDecorItem> _plan(
  HanabiCollageRecipe recipe, {
  int seed = 20261130,
  Size size = _size,
  double amount = 1.0,
  double resolution = 1.0,
}) =>
    planHanabiCollage(
      recipe: recipe,
      seed: seed,
      size: size,
      amount: amount,
      resolution: resolution,
      primary: _primary,
      accent: _accent,
      ink: _ink,
      paper: _paper,
    );

HanabiCreditsSpec _credits({
  String title = '花火',
  String artist = 'ARTIST',
  String album = 'ALBUM',
  double elapsedSec = 0,
  int seed = 42,
  Size size = _size,
}) =>
    HanabiCreditsSpec(
      title: title,
      artist: artist,
      album: album,
      elapsedSec: elapsedSec,
      seed: seed,
      size: size,
      primary: _primary,
      accent: _accent,
      ink: _ink,
      paper: _paper,
    );

void main() {
  group('hanabi collage — 8 recipes', () {
    test('eight recipes produce distinct, non-empty decor', () {
      final fingerprints = <String>{};
      for (final recipe in HanabiCollageRecipe.values) {
        final items = _plan(recipe);
        expect(items, isNotEmpty, reason: '$recipe produced no decor');
        final fp = _fingerprint(items);
        expect(fingerprints.add(fp), isTrue, reason: 'duplicate layout for $recipe');
      }
      expect(fingerprints.length, HanabiCollageRecipe.values.length);
    });

    test('scrapbook: 2 patches, 2 tapes, stickers and label', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.scrapbook));
      expect(counts['patch'], 2);
      expect(counts['tape'], 2);
      expect(counts['sticker'], hanabiDecorCount(1.5, 1.0));
      expect(counts['label'], 1);
      expect(counts.values.fold(0, (a, b) => a + b), 2 + 2 + 2 + 1);
    });

    test('strips: film/cut/lace strips plus stickers', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.strips));
      expect(counts['strip'], 2);
      expect(counts['sparkle']! + counts['star']!, hanabiDecorCount(2, 1.0));
    });

    test('echo: two lanes, bubble and label', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.echo));
      expect(counts['echo'], 2);
      expect(counts['bubble'], 1);
      expect(counts['label'], 1);
    });

    test('window: window, title and stickers', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.window));
      expect(counts['window'], 1);
      expect(counts['windowTitle'], 1);
      expect(counts['sticker'], hanabiDecorCount(2, 1.0));
    });

    test('stickerbomb: min 2 stickers + bubble', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.stickerbomb));
      expect(counts['sticker'], hanabiDecorCount(4, 1.0, min: 2));
      expect(counts['bubble'], 1);
    });

    test('quiet: exactly one echo and one sparkle', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.quiet));
      expect(counts['echo'], 1);
      expect(counts['sparkle'], 1);
      expect(counts.length, 2);
    });

    test('bridge: film plus min 3 balloons', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.bridge));
      expect(counts['film'], 1);
      expect(counts['balloon'], hanabiDecorCount(7, 1.0, min: 3));
    });

    test('opening: headline, bar, label, 4 stickers, balloons', () {
      final counts = _kindCounts(_plan(HanabiCollageRecipe.opening));
      expect(counts['headline'], 1);
      expect(counts['bar'], 1);
      expect(counts['label'], 1);
      expect(counts['sticker'], 4);
      expect(counts['balloon'], hanabiDecorCount(5, 1.0, min: 2));
    });

    test('countOf matches blueprint at low/medium/high amount', () {
      expect(hanabiDecorCount(1.5, 0.5), 1);
      expect(hanabiDecorCount(2, 1.0), 2);
      expect(hanabiDecorCount(4, 1.5, min: 2), 6);
      expect(hanabiDecorCount(7, 2.0, min: 3), 14);
      expect(hanabiDecorCount(4, 0), 0);
      expect(hanabiDecorCount(4, -1), 0);
    });
  });

  group('hanabi collage — determinism and safety', () {
    test('same seed yields byte-identical decor; different seed changes it', () {
      final a = _plan(HanabiCollageRecipe.stickerbomb, seed: 20261130);
      final b = _plan(HanabiCollageRecipe.stickerbomb, seed: 20261130);
      final c = _plan(HanabiCollageRecipe.stickerbomb, seed: 20261131);
      expect(_fingerprint(a), _fingerprint(b));
      expect(_fingerprint(a), isNot(_fingerprint(c)));
    });

    test('amount=0 returns no decor for every recipe', () {
      for (final recipe in HanabiCollageRecipe.values) {
        expect(_plan(recipe, amount: 0), isEmpty, reason: '$recipe at amount 0');
        expect(_plan(recipe, amount: -0.5), isEmpty, reason: '$recipe negative');
      }
    });

    test('empty size is safe for planning, painting and credits', () {
      for (final recipe in HanabiCollageRecipe.values) {
        expect(_plan(recipe, size: Size.zero), isEmpty);
      }
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      expect(
        () => paintHanabiDecor(
          canvas,
          const <HanabiDecorItem>[],
          tSec: 0,
        ),
        returnsNormally,
      );
      expect(
        () => paintHanabiFrame(
          canvas,
          Size.zero,
          ink: _ink,
          accent: _accent,
          textOnly: false,
        ),
        returnsNormally,
      );
      expect(buildHanabiCredits(_credits(size: Size.zero)), isEmpty);
      recorder.endRecording();
    });

    test('decor painter is stateless and accepts tSec before/after/at/end', () {
      final items = _plan(HanabiCollageRecipe.scrapbook);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (final t in const <double>[-1, 0, 0.2, 1, 2, 3, 10]) {
        expect(
          () => paintHanabiDecor(canvas, items, tSec: t),
          returnsNormally,
          reason: 'tSec=$t',
        );
        expect(
          () => paintHanabiDecor(canvas, items, tSec: t),
          returnsNormally,
          reason: 'second pass tSec=$t',
        );
      }
      recorder.endRecording();
    });
  });

  group('hanabi collage — candy palette', () {
    test('CANDY / CANDY_INK / DEEP_CARD / ICON_INKS match blueprint', () {
      expect(
        hanabiCandyColors.map((c) => c.toARGB32()).toList(),
        <int>[
          0xFFFFB3D1,
          0xFFB8F2E6,
          0xFFFFF1A8,
          0xFFD7C4FF,
          0xFFFFC9A8,
          0xFFA8DCFF,
        ],
      );
      expect(hanabiCandyInk.toARGB32(), 0xFF2B1F3D);
      expect(hanabiDeepCard.toARGB32(), 0xFF1D1838);
      expect(
        hanabiIconInks.map((c) => c.toARGB32()).toList(),
        <int>[
          0xFFFF5FA2,
          0xFF3FB2FF,
          0xFFFFA31A,
          0xFF9B6BFF,
          0xFF2EC9A0,
        ],
      );
    });
  });

  group('hanabi collage — frame', () {
    test('frame exposes 4 distinct elements, textOnly suppresses them', () {
      expect(HanabiFrameElement.values, hasLength(4));
      expect(
        hanabiFrameElements(textOnly: false),
        HanabiFrameElement.values,
      );
      expect(hanabiFrameElements(textOnly: true), isEmpty);
      expect(hanabiFrameElementCount, 4);
      expect(hanabiFrameDotCount, 3);
      expect(hanabiFrameSealText, '花火');
      expect(hanabiFrameVerticalText, 'HANABI');
    });

    test('paintHanabiFrame renders all four elements without throwing', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      expect(
        () => paintHanabiFrame(
          canvas,
          _size,
          ink: _ink,
          accent: _accent,
          textOnly: false,
        ),
        returnsNormally,
      );
      expect(
        () => paintHanabiFrame(
          canvas,
          _size,
          ink: _ink,
          accent: _accent,
          textOnly: true,
        ),
        returnsNormally,
      );
      recorder.endRecording();
    });
  });

  group('hanabi collage — sky', () {
    test('sky gradient has exactly 4 stops [0,.45,.82,1]', () {
      final gradient = hanabiSkyGradient(_accent);
      expect(gradient.colors, hasLength(4));
      expect(gradient.stops, hanabiSkyStops);
      expect(gradient.stops, <double>[0, 0.45, 0.82, 1]);
      expect(gradient.begin, Alignment.topCenter);
      expect(gradient.end, Alignment.bottomCenter);
      expect(hanabiSkyLean, 0.3);
    });

    test('sky HSL leans 30% toward accent hue and ignores gray accents', () {
      final warm = hanabiSkyGradient(const Color(0xFFFF0000));
      final cool = hanabiSkyGradient(const Color(0xFF0000FF));
      expect(warm.colors.first.toARGB32(), isNot(cool.colors.first.toARGB32()));

      // s < 0.2 accents do not lean: any two neutral grays give the same sky.
      final grayA = hanabiSkyGradient(const Color(0xFF808080));
      final grayB = hanabiSkyGradient(const Color(0xFF3A3A3A));
      expect(
        grayA.colors.map((c) => c.toARGB32()).toList(),
        grayB.colors.map((c) => c.toARGB32()).toList(),
      );
    });
  });

  group('hanabi collage — credits', () {
    test('credits timeline constants match blueprint', () {
      expect(hanabiCreditsBloomAt, 1.1);
      expect(hanabiCreditsTitleStart, 1.45);
      expect(hanabiCreditsTitleStep, 0.12);
      expect(hanabiCreditsTitleSpan, 2.0);
      expect(hanabiCreditsLyricFadeSec, 1.2);
      expect(hanabiCreditsPosterDelay, 0.3);
      expect(hanabiCreditsPosterFadeSec, 0.8);
      expect(
        hanabiCreditsBurstTimes,
        <double>[1.1, 1.65, 1.9, 3.3],
      );
      expect(hanabiCreditsBalloonStart, 2.4);
      expect(hanabiCreditsBalloonStep, 0.9);
      expect(hanabiCreditsBalloonCount, 6);
    });

    test('buildHanabiCredits emits title glyphs, details, decor and balloons', () {
      final items = buildHanabiCredits(_credits());
      final counts = _kindCounts(items);
      expect(counts['headlineGlyph'], '花火'.runes.length);
      expect(counts['creditDetail'], 2); // artist + album
      expect(counts['film'], 1);
      expect(counts['strip'], 1); // lace strip
      expect(counts['icon'], 1);
      expect(counts['sticker'], 4);
      expect(counts['balloon'], hanabiCreditsBalloonCount);
      expect(items, isNotEmpty);
    });

    test('title glyph at times follow TITLE_START + k*STEP', () {
      final items = buildHanabiCredits(_credits(title: 'HANABI'));
      final glyphs = items.where((i) => i.kind == 'headlineGlyph').toList();
      for (var i = 0; i < glyphs.length; i++) {
        expect(
          glyphs[i].at,
          closeTo(hanabiCreditsTitleStart + i * hanabiCreditsTitleStep, 1e-9),
        );
      }
      expect(
        hanabiCreditsTitleDone('HANABI'),
        hanabiCreditsTitleStart + hanabiCreditsTitleStep * 6,
      );
    });

    test('balloon at times follow 2.4 + k*0.9', () {
      final items = buildHanabiCredits(_credits());
      final balloons = items.where((i) => i.kind == 'balloon').toList();
      for (var k = 0; k < balloons.length; k++) {
        expect(
          balloons[k].at,
          closeTo(hanabiCreditsBalloonStart + k * hanabiCreditsBalloonStep, 1e-9),
        );
      }
    });

    test('credits disabled for empty metadata', () {
      final spec = _credits(title: '', artist: '', album: '');
      expect(spec.enabled, isFalse);
      expect(buildHanabiCredits(spec), isEmpty);
    });

    test('credits is deterministic for the same seed', () {
      expect(
        _fingerprint(buildHanabiCredits(_credits(seed: 7))),
        _fingerprint(buildHanabiCredits(_credits(seed: 7))),
      );
    });
  });

  group('hanabi collage — blueprint fidelity', () {
    test('family recipe preference is weighted and de-duplicated', () {
      expect(
        chooseHanabiCollageRecipe('uchiage', false, null, 0),
        HanabiCollageRecipe.strips,
      );
      expect(
        chooseHanabiCollageRecipe('uchiage', false, null, 0.99),
        HanabiCollageRecipe.stickerbomb,
      );
      expect(
        chooseHanabiCollageRecipe(
          'uchiage',
          false,
          HanabiCollageRecipe.strips,
          0,
        ),
        HanabiCollageRecipe.scrapbook,
      );
      expect(
        chooseHanabiCollageRecipe('yanagi', true, null, 0),
        HanabiCollageRecipe.bridge,
      );
    });

    test('sticker material three passes and icon Path2D render', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (final shape in <String>[
        'heart', 'star', 'sparkle', 'flower', 'cloud', 'ribbon', 'cat',
      ]) {
        expect(
          () => paintHanabiStickerMaterial(
            canvas,
            shape: shape,
            side: hanabiStickerBasePx.toDouble(),
            color: hanabiCandyColors[0],
            label: 'LOVE',
          ),
          returnsNormally,
          reason: shape,
        );
      }
      expect(hanabiStickerBorderRatio, 0.13);
      expect(hanabiStickerShadowAlpha, 0.28);
      expect(hanabiStickerShadowX, 0.035);
      expect(hanabiStickerShadowY, 0.05);
      final items = buildHanabiCredits(_credits());
      final icon = items.firstWhere((item) => item.kind == 'icon');
      expect(
        () => paintHanabiDecor(canvas, <HanabiDecorItem>[icon], tSec: 1.3),
        returnsNormally,
      );
      recorder.endRecording();
    });

    test('strip holes are baked into a cached ui.Image', () async {
      final cache = HanabiStripTextureCache();
      final rect = Rect.fromLTWH(0, 0, 24, 240);
      expect(cache.peek('film', hanabiCandyColors[0], rect), isNull);
      final first = await cache.image('film', hanabiCandyColors[0], rect);
      final second = await cache.image('film', hanabiCandyColors[0], rect);
      expect(identical(first, second), isTrue);
      expect(first.width, 24);
      expect(first.height, 240);
      final lace = await cache.image('lace', hanabiCandyColors[3], rect);
      expect(identical(lace, first), isFalse);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      expect(
        () => _drawStripForTest(canvas, rect, first),
        returnsNormally,
      );
      recorder.endRecording();
    });

    test('unit collage always draws rising dots and vertical film rail', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      expect(hanabiDotAlpha, greaterThanOrEqualTo(0.05));
      expect(hanabiDotAlpha, lessThanOrEqualTo(0.08));
      expect(hanabiDotTilePx, 26);
      expect(hanabiRailAlpha, 0.92);
      for (final rise in <double>[0, 120, 400]) {
        expect(
          () => paintHanabiUnitCollage(
            canvas,
            _size,
            tSec: rise / 100,
            amount: 1,
            seed: 42,
            paper: _paper,
            rise: rise,
          ),
          returnsNormally,
        );
      }
      recorder.endRecording();
    });

    test('credits metadata overrides and frame timeline', () {
      final spec = _credits(title: 'songId', artist: '', album: '');
      final items = buildHanabiCredits(
        spec,
        title: '花火',
        artist: ' artist ',
        album: 'album',
      );
      final details = items
          .where((item) => item.kind == 'creditDetail')
          .map((item) => item.text)
          .toList();
      expect(details, <String>['ARTIST', 'album']);
      final artistItem = items.firstWhere(
        (item) => item.kind == 'creditDetail' && item.text == 'ARTIST',
      );
      final albumItem = items.firstWhere(
        (item) => item.kind == 'creditDetail' && item.text == 'album',
      );
      expect(artistItem.rect.center.dy, closeTo(_size.height * 0.66, 1e-9));
      expect(albumItem.rect.center.dy, closeTo(_size.height * 0.35, 1e-9));
      expect(
        items.where((item) => item.kind == 'headlineGlyph').length,
        '花火'.runes.length,
      );

      final before = resolveHanabiCreditsFrame(-0.1);
      expect(before.active, isFalse);
      expect(before.posterAlpha, 0);
      expect(before.lyricAlpha, 1);
      expect(before.lyricBlur, 0);
      final start = resolveHanabiCreditsFrame(0.3);
      expect(start.posterAlpha, closeTo(0, 1e-9));
      final done = resolveHanabiCreditsFrame(1.2);
      expect(done.posterAlpha, 1);
      expect(done.lyricAlpha, 0);
      expect(done.lyricBlur, hanabiCreditsLyricBlurMax);
      expect(hanabiCreditsTitleEnterAt, 1.0);
      expect(hanabiCreditsLoopAfterSec, 8.0);
      expect(hanabiCreditsLoopPeriodSec, 5.6);
      expect(hanabiCreditsLoopBaseSec, 2.4);
    });

    test('credits bursts, stickers, floaters and glyph sing timeline', () {
      final items = buildHanabiCredits(_credits());
      final bursts = items
          .where((item) => item.kind == 'fireworkBurst')
          .toList();
      expect(bursts.map((item) => item.at).toList(), hanabiCreditsBurstTimes);
      expect(
        bursts.map((item) => item.text).toList(),
        <String>['kamuro', 'senrin', 'senrin', 'willow-ring'],
      );
      expect(items.where((item) => item.kind == 'fireworkLaunch').length, 4);
      final strips = items.where((item) => item.kind == 'strip').toList();
      expect(strips.map((item) => item.text).toList(), <String>['lace']);
      expect(items.where((item) => item.kind == 'icon').length, 1);
      final stickers = items.where((item) => item.kind == 'sticker').toList();
      expect(stickers.length, 4);
      for (var k = 0; k < stickers.length; k++) {
        expect(
          stickers[k].at,
          closeTo(hanabiCreditsTitleStart + 0.5 + k * 0.12, 1e-9),
        );
      }
      final floaters = items.where((item) => item.kind == 'balloon').toList();
      expect(floaters.length, 6);
      final timings = hanabiCreditsGlyphTimings('HANABI');
      expect(timings.length, 6);
      for (var k = 0; k < timings.length; k++) {
        expect(
          timings[k].startSec,
          closeTo(hanabiCreditsTitleStart + k * hanabiCreditsTitleStep, 1e-9),
        );
        expect(
          timings[k].endSec,
          closeTo(
            hanabiCreditsTitleStart + (k + 1) * hanabiCreditsTitleStep,
            1e-9,
          ),
        );
      }
    });
  });
}

void _drawStripForTest(Canvas canvas, Rect rect, ui.Image image) {
  final paint = Paint();
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    rect,
    paint,
  );
}

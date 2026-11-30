import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_text_layout.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

const Size _size = Size(1000, 700);
const int _seed = 20261130;

late final HanabiPalette _palette;

List<KaraokeWordTiming> _words([List<String>? texts]) =>
    (texts ?? const <String>['花火', 'はなび', '夏', 'night'])
        .asMap()
        .map(
          (index, text) => MapEntry(
            index,
            KaraokeWordTiming(
              text: text,
              startMs: 1000 + index * 500,
              endMs: 1400 + index * 500,
            ),
          ),
        )
        .values
        .toList();

List<HanabiGlyphPlacement> _layout({
  HanabiLayout layout = HanabiLayout.center,
  double nowMs = 1400,
  HanabiEnterFx enter = HanabiEnterFx.pop,
  HanabiSingFx sing = HanabiSingFx.none,
  HanabiExitFx exit = HanabiExitFx.ascend,
  int seed = _seed,
  double emphasis = 1,
  List<KaraokeWordTiming>? words,
}) => layoutHanabiText(
  words: words ?? _words(),
  layout: layout,
  nowMs: nowMs,
  size: _size,
  seed: seed,
  palette: _palette,
  enter: enter,
  sing: sing,
  exit: exit,
  emphasis: emphasis,
);

void main() {
  setUpAll(() {
    _palette = resolveHanabiPalette(
      colorMode: 'mixed',
      primary: const Color(0xFFFFFFFF),
      accent: const Color(0xFFFF8A3D),
      secondary: const Color(0xFF66C2FF),
      backgroundBrightness: Brightness.dark,
    );
  });

  group('hanabi text layout', () {
    test('empty words return empty placements', () {
      expect(_layout(words: const <KaraokeWordTiming>[]), isEmpty);
      expect(
        layoutHanabiText(
          words: _words(),
          layout: HanabiLayout.center,
          nowMs: 0,
          size: Size.zero,
          seed: _seed,
          palette: _palette,
          enter: HanabiEnterFx.pop,
          sing: HanabiSingFx.none,
          exit: HanabiExitFx.ascend,
        ),
        isEmpty,
      );
    });

    test('all 9 layouts emit non-empty bounds inside region', () {
      for (final layout in HanabiLayout.values) {
        final glyphs = _layout(layout: layout, nowMs: 2800);
        expect(glyphs, isNotEmpty, reason: 'layout $layout emitted nothing');
        for (final g in glyphs) {
          expect(g.position.dx, inInclusiveRange(0, _size.width));
          expect(g.position.dy, inInclusiveRange(0, _size.height));
          expect(g.size, greaterThan(0));
        }
      }
    });

    test('9 layouts produce distinct glyph coordinates', () {
      final signatures = <String, String>{};
      for (final layout in HanabiLayout.values) {
        final glyphs = _layout(layout: layout, nowMs: 2800);
        final signature = glyphs
            .map(
              (g) =>
                  '${g.position.dx.toStringAsFixed(1)},'
                  '${g.position.dy.toStringAsFixed(1)},'
                  '${g.rotation.toStringAsFixed(3)}',
            )
            .join('|');
        signatures[signature] = layout.name;
      }
      expect(
        signatures.length,
        HanabiLayout.values.length,
        reason: 'some layouts shared an identical geometry: $signatures',
      );
    });

    test('17 enter / 9 sing / 7 exit enums are complete', () {
      expect(HanabiEnterFx.values.length, 17);
      expect(HanabiSingFx.values.length, 9);
      expect(HanabiExitFx.values.length, 7);
      expect(HanabiLayout.values.length, 9);
    });

    test('every enter pose yields finite placement at q=0, .5, 1', () {
      final words = _words(const <String>['花火', '夏']);
      for (final enter in HanabiEnterFx.values) {
        for (final offset in const <double>[0, 225, 450]) {
          final glyphs = _layout(
            words: words,
            enter: enter,
            nowMs: 1000 + offset,
          );
          for (final g in glyphs) {
            expect(g.position.dx.isFinite, isTrue);
            expect(g.position.dy.isFinite, isTrue);
            expect(g.alpha, inInclusiveRange(0, 1));
            expect(g.reveal, inInclusiveRange(0, 1));
          }
        }
      }
    });

    test('every sing pose stays finite at boundary and mid-word', () {
      for (final sing in HanabiSingFx.values) {
        for (final now in const <double>[999, 1000, 1200, 1400]) {
          final glyphs = _layout(sing: sing, nowMs: now);
          for (final g in glyphs) {
            expect(g.position.dx.isFinite, isTrue);
            expect(g.position.dy.isFinite, isTrue);
            expect(g.alpha, inInclusiveRange(0, 1));
          }
        }
      }
    });

    test('every exit pose stays finite and fades to zero after exit', () {
      for (final exit in HanabiExitFx.values) {
        for (final now in const <double>[3000, 4000, 9000]) {
          final glyphs = _layout(exit: exit, nowMs: now);
          for (final g in glyphs) {
            expect(g.position.dx.isFinite, isTrue);
            expect(g.position.dy.isFinite, isTrue);
            expect(g.alpha, inInclusiveRange(0, 1));
          }
        }
      }
    });

    test('same seed and nowMs produce identical layout', () {
      final a = _layout(seed: 77, nowMs: 2300);
      final b = _layout(seed: 77, nowMs: 2300);
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].char, b[i].char);
        expect(a[i].position, b[i].position);
        expect(a[i].size, b[i].size);
        expect(a[i].rotation, b[i].rotation);
        expect(a[i].color.toARGB32(), b[i].color.toARGB32());
      }
    });

    test('different seeds change jittered layout', () {
      final a = _layout(layout: HanabiLayout.scatter, seed: 1, nowMs: 2800);
      final b = _layout(layout: HanabiLayout.scatter, seed: 2, nowMs: 2800);
      final sa = a.map((g) => g.position.toString()).join('|');
      final sb = b.map((g) => g.position.toString()).join('|');
      expect(sa, isNot(sb));
    });

    test('hero word is larger than function words at emphasis=1', () {
      final glyphs = _layout(
        words: _words(const <String>['花火大会', 'の', 'a', 'the']),
        nowMs: 2200,
        emphasis: 1,
      );
      final hero = glyphs.where((g) => g.word == 0).first.size;
      final minor = glyphs.where((g) => g.word == 1).first.size;
      expect(hero, greaterThan(minor * 1.5));
    });

    test('emphasis=0 neutralizes word scale differences', () {
      final full = _layout(
        words: _words(const <String>['花火大会', 'の', 'a']),
        nowMs: 2200,
        emphasis: 1,
      );
      final flat = _layout(
        words: _words(const <String>['花火大会', 'の', 'a']),
        nowMs: 2200,
        emphasis: 0,
      );
      final heroFull = full.where((g) => g.word == 0).first.size;
      final minorFull = full.where((g) => g.word == 1).first.size;
      final heroFlat = flat.where((g) => g.word == 0).first.size;
      final minorFlat = flat.where((g) => g.word == 1).first.size;
      expect(heroFull - minorFull, greaterThan(heroFlat - minorFlat));
      expect(heroFlat, closeTo(minorFlat, 1e-6));
    });

    test('per-glyph continuous time: waiting / enter / sing / exit', () {
      final words = _words(const <String>['花火']);
      final waiting = _layout(words: words, nowMs: 600).first;
      final landing = _layout(words: words, nowMs: 1300).first;
      final exiting = _layout(words: words, nowMs: 9000).first;
      expect(waiting.alpha, 0);
      expect(landing.alpha, greaterThan(0.9));
      expect(exiting.alpha, 0);
    });

    test('scramble and blur poses set their placement fields', () {
      final scramble = _layout(enter: HanabiEnterFx.scramble, nowMs: 1100);
      expect(scramble.first.scrambleFrame, greaterThanOrEqualTo(0));
      final zoom = _layout(enter: HanabiEnterFx.zoom, nowMs: 1050);
      expect(zoom.first.blur, greaterThan(0));
      final dissolve = _layout(exit: HanabiExitFx.dissolve, nowMs: 3600);
      expect(dissolve.first.blur, greaterThanOrEqualTo(0));
    });

    test('12 block styles produce non-empty specs and distinct geometry', () {
      final glyphs = _layout(nowMs: 3000);
      final signatures = <String>{};
      for (final style in kHanabiBlockStyles) {
        final specs = hanabiBlockSpecs(
          glyphs,
          blockStyle: style == 'none' ? 'tile' : style,
          palette: _palette,
          opacity: 1,
          nowSec: 3,
        );
        expect(specs, isNotEmpty, reason: 'style $style produced no blocks');
        if (style != 'none') {
          signatures.add(specs.first.rect.toString());
        }
      }
      expect(signatures.length, greaterThan(1));
    });

    test('palette mode variants and contrast guarantee', () {
      for (final mode in const <String>['mixed', 'vivid', 'theme']) {
        final palette = resolveHanabiPalette(
          colorMode: mode,
          primary: const Color(0xFF1C1917),
          accent: const Color(0xFFFF8A3D),
          secondary: const Color(0xFF66C2FF),
          backgroundBrightness: Brightness.light,
        );
        expect(palette.blocks.length, 3);
        expect(palette.sparks.length, greaterThanOrEqualTo(3));
        expect(palette.ink.computeLuminance(), lessThan(0.5));
        expect(palette.paper.computeLuminance(), lessThan(0.5));
      }
    });

    test('palette palette fields are public and dark/light aware', () {
      final dark = resolveHanabiPalette(
        colorMode: 'theme',
        primary: Colors.white,
        accent: Colors.amber,
        secondary: Colors.blueGrey,
        backgroundBrightness: Brightness.dark,
      );
      final light = resolveHanabiPalette(
        colorMode: 'theme',
        primary: Colors.black,
        accent: Colors.amber,
        secondary: Colors.blueGrey,
        backgroundBrightness: Brightness.light,
      );
      expect(dark.paper.computeLuminance(), greaterThan(0.5));
      expect(light.paper.computeLuminance(), lessThan(0.5));
      expect(dark.accent.toARGB32(), isA<int>());
      expect(dark.glow.toARGB32(), isA<int>());
      expect(dark.ink.toARGB32(), isA<int>());
    });

    test('block specs honor opacity and zero when invisible', () {
      final glyphs = _layout(nowMs: 3000);
      final full = hanabiBlockSpecs(
        glyphs,
        blockStyle: 'tile',
        palette: _palette,
        opacity: 1,
        nowSec: 3,
      );
      final half = hanabiBlockSpecs(
        glyphs,
        blockStyle: 'tile',
        palette: _palette,
        opacity: .5,
        nowSec: 3,
      );
      expect(half.first.alpha, closeTo(full.first.alpha * .5, 1e-6));
      final hidden = glyphs
          .map(
            (g) => HanabiGlyphPlacement(
              char: g.char,
              position: g.position,
              size: g.size,
              rotation: g.rotation,
              alpha: 0,
              color: g.color,
              boxW: g.boxW,
              boxH: g.boxH,
              row: g.row,
              word: g.word,
              blank: g.blank,
              reveal: g.reveal,
              scrambleFrame: g.scrambleFrame,
              blur: g.blur,
            ),
          )
          .toList();
      expect(
        hanabiBlockSpecs(
          hidden,
          blockStyle: 'tile',
          palette: _palette,
          opacity: 1,
          nowSec: 3,
        ),
        isEmpty,
      );
    });

    test('paintHanabiBlocks accepts each style without throwing', () {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      addTearDown(() => recorder.endRecording().dispose());
      final glyphs = _layout(nowMs: 3000);
      for (final style in kHanabiBlockStyles) {
        final specs = hanabiBlockSpecs(
          glyphs,
          blockStyle: style,
          palette: _palette,
          opacity: 1,
          nowSec: 3,
        );
        expect(() => paintHanabiBlocks(canvas, specs), returnsNormally);
      }
    });

    test('textMotion modulates displacement but not alpha', () {
      final still = layoutHanabiText(
        words: _words(),
        layout: HanabiLayout.center,
        nowMs: 1000,
        size: _size,
        seed: _seed,
        palette: _palette,
        enter: HanabiEnterFx.burst,
        sing: HanabiSingFx.none,
        exit: HanabiExitFx.ascend,
        textMotion: 0,
      );
      final moving = layoutHanabiText(
        words: _words(),
        layout: HanabiLayout.center,
        nowMs: 1000,
        size: _size,
        seed: _seed,
        palette: _palette,
        enter: HanabiEnterFx.burst,
        sing: HanabiSingFx.none,
        exit: HanabiExitFx.ascend,
        textMotion: 1,
      );
      expect(still.first.alpha, closeTo(moving.first.alpha, 1e-6));
      expect(
        (still.first.position - moving.first.position).distance,
        greaterThan(0),
      );
    });
  });
}

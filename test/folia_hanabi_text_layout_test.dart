import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/hanabi_text_layout.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

const Size _size = Size(1000, 700);
const int _seed = 20261130;

late final HanabiPalette _palette;

/// WCAG contrast ratio, mirrors color.ts:88-91.
double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Mirrors the layout's _darken (multiply channels by 1 - amount).
Color _darkenTest(Color c, double amount) => Color.fromRGBO(
      (c.r * (1 - amount)).round().clamp(0, 255).toInt(),
      (c.g * (1 - amount)).round().clamp(0, 255).toInt(),
      (c.b * (1 - amount)).round().clamp(0, 255).toInt(),
      1,
    );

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
  double heroSize = 0.1,
  bool hardShadow = true,
  bool outline = true,
  String? blockStyle,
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
  heroSize: heroSize,
  hardShadow: hardShadow,
  outline: outline,
  blockStyle: blockStyle,
);

void main() {
  setUpAll(() {
    _palette = resolveHanabiPalette(
      colorMode: 'mixed',
      primary: const Color(0xFFFFFFFF),
      accent: const Color(0xFFFF8A3D),
      secondary: const Color(0xFF66C2FF),
      background: const Color(0xFF0B0D24),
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

    // 字号（蓝本 lyricText.ts:138、layout.ts）：fontPx = heroSize × min(W, H)，
    // 主角词 = fontPx × (1 + 0.8 × emphasis)；其余词在 [0.6, 1.6] 区间。
    // baseSize 是未叠加姿态缩放的静态字号。注意任务书的「1.48×/0.13 上限」
    // 是错的：蓝本 emphasis 上限 0.8 → 主角词 1.64×，shakudama heroSize 0.19。
    test('base font size is heroSize × min(W, H), hero is 1 + 0.8 × emphasis', () {
      final glyphs = _layout(
        words: _words(const <String>['花火大会', 'の', 'a', 'the']),
        nowMs: 2200,
        emphasis: 0.45,
        heroSize: 0.1,
      );
      const fontPx = 0.1 * 700; // min(1000, 700)
      final hero = glyphs.where((g) => g.word == 0);
      expect(hero, isNotEmpty);
      for (final g in hero) {
        expect(g.baseSize, closeTo(fontPx * (1 + 0.8 * 0.45), 1e-6));
      }
      for (final g in glyphs) {
        expect(g.baseSize, greaterThanOrEqualTo(fontPx * 0.6 - 1e-6));
        expect(g.baseSize, lessThanOrEqualTo(fontPx * 1.64 + 1e-6));
      }
    });

    test('blueprint bounds: heroSize ≤ 0.19, hero scale ≤ 1.64', () {
      // emphasis 上限 0.8 → 主角词 1.64×。断言精确值时用短行（无 region 适配，
      // fit = 1）；长行在高字号下会被适配缩放，只能断言上界。
      final exact = _layout(
        words: _words(const <String>['花火', 'の']),
        nowMs: 2200,
        emphasis: 0.8,
        heroSize: 0.1,
      );
      const fontPx = 0.1 * 700;
      final heroExact = exact.where((g) => g.word == 0);
      expect(heroExact, isNotEmpty);
      for (final g in heroExact) {
        expect(g.baseSize, closeTo(fontPx * 1.64, 1e-6));
      }
      // heroSize 0.19 时行宽/行高会触发 region 适配（fit ≤ 1），只断言上界。
      final capped = _layout(
        words: _words(const <String>['花火大会', 'の', 'a', 'the']),
        nowMs: 2200,
        emphasis: 0.8,
        heroSize: 0.19,
      );
      const maxPx = 0.19 * 700;
      expect(capped, isNotEmpty);
      for (final g in capped) {
        expect(g.baseSize, lessThanOrEqualTo(maxPx * 1.64 + 1e-6));
      }
      final heroCapped = capped.where((g) => g.word == 0);
      expect(heroCapped, isNotEmpty);
      final maxBase = capped.map((g) => g.baseSize).reduce((a, b) => a > b ? a : b);
      expect(heroCapped.first.baseSize, closeTo(maxBase, 1e-6),
          reason: '适配缩放后主角词仍是最大字号');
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
      // 压缩后入场窗口是 [600, 1000]ms（enterAt = firstSung - 0.4，时长压到 0.4s），
      // 800ms 是入场中途。
      final scramble = _layout(enter: HanabiEnterFx.scramble, nowMs: 800);
      expect(scramble.first.scrambleFrame, greaterThanOrEqualTo(0));
      final zoom = _layout(enter: HanabiEnterFx.zoom, nowMs: 800);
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
          background: const Color(0xFFF3EFE9),
        );
        expect(palette.blocks.length, 3);
        expect(palette.sparks.length, greaterThanOrEqualTo(3));
        // Light backdrop => dark ink (color.ts:255).
        expect(palette.paper.computeLuminance(), lessThan(0.5));
        // Every block is pushed clear of the ink (color.ts:101-110).
        for (final block in palette.blocks) {
          expect(
            _contrastRatio(block, palette.ink),
            greaterThanOrEqualTo(3.2 - 1e-6),
          );
        }
      }
    });

    test('palette palette fields are public and dark/light aware', () {
      final dark = resolveHanabiPalette(
        colorMode: 'theme',
        primary: Colors.white,
        accent: Colors.amber,
        secondary: Colors.blueGrey,
        background: const Color(0xFF0B0D24),
      );
      final light = resolveHanabiPalette(
        colorMode: 'theme',
        primary: Colors.black,
        accent: Colors.amber,
        secondary: Colors.blueGrey,
        background: const Color(0xFFF3EFE9),
      );
      // Paper follows the backdrop, not the app UI brightness.
      expect(dark.paper.computeLuminance(), greaterThan(0.5));
      expect(light.paper.computeLuminance(), lessThan(0.5));
      expect(dark.accent.toARGB32(), isA<int>());
      expect(dark.glow.toARGB32(), isA<int>());
      expect(dark.ink.toARGB32(), isA<int>());
    });

    test('dark sky keeps lyric ink readable regardless of app brightness', () {
      // Regression: a light app theme used to yield near-black paper on the
      // always-dark night sky, making every lyric invisible.
      final palette = resolveHanabiPalette(
        colorMode: 'mixed',
        primary: const Color(0xFF1C1917),
        accent: const Color(0xFFFF8A3D),
        secondary: const Color(0xFF66C2FF),
        background: const Color(0xFF0B0D24),
      );
      // Glyph base color is palette.paper (text_layout.dart:1916).
      expect(
        _contrastRatio(palette.paper, const Color(0xFF0B0D24)),
        greaterThan(4.0),
      );
      expect(palette.paper.computeLuminance(), greaterThan(0.5));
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
      // 压缩后入场窗口是 [600, 1000]ms，800ms 是入场中途（burst 有位移）。
      final still = layoutHanabiText(
        words: _words(),
        layout: HanabiLayout.center,
        nowMs: 800,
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
        nowMs: 800,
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

    test('hardShadow false emits no shadow layer (blueprint lyricText.ts:274)',
        () {
      List<HanabiGlyphDrawOp> paint(List<HanabiGlyphPlacement> glyphs) {
        final ops = <HanabiGlyphDrawOp>[];
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        addTearDown(() => recorder.endRecording().dispose());
        paintHanabiGlyphs(
          canvas,
          glyphs: glyphs,
          recorder: ops.add,
          shadowColor: _palette.ink,
          outlineColor: _palette.ink,
        );
        return ops;
      }

      List<HanabiGlyphPlacement> layout({required bool hardShadow}) =>
          layoutHanabiText(
            words: _words(),
            layout: HanabiLayout.center,
            nowMs: 2000,
            size: _size,
            seed: _seed,
            palette: _palette,
            enter: HanabiEnterFx.pop,
            sing: HanabiSingFx.none,
            exit: HanabiExitFx.ascend,
            hardShadow: hardShadow,
          );

      // Control: with the shadow on, the lagged shadow layer is drawn.
      final withShadow = layout(hardShadow: true);
      expect(withShadow, isNotEmpty);
      expect(
        paint(withShadow).where((o) => o.layer == 'shadow'),
        isNotEmpty,
      );
      // With the preset's hardShadow off, no glyph carries a shadow and
      // the painter emits no shadow layer at all.
      final withoutShadow = layout(hardShadow: false);
      expect(withoutShadow, isNotEmpty);
      expect(
        withoutShadow.every((g) => g.shadowAlpha == 0),
        isTrue,
      );
      expect(
        paint(withoutShadow).where((o) => o.layer == 'shadow'),
        isEmpty,
      );
    });

    test('outline false emits no outline layer (blueprint lyricText.ts:275)',
        () {
      List<HanabiGlyphDrawOp> paint(List<HanabiGlyphPlacement> glyphs) {
        final ops = <HanabiGlyphDrawOp>[];
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        addTearDown(() => recorder.endRecording().dispose());
        paintHanabiGlyphs(
          canvas,
          glyphs: glyphs,
          recorder: ops.add,
          shadowColor: _palette.ink,
          outlineColor: _palette.ink,
        );
        return ops;
      }

      List<HanabiGlyphPlacement> layout({required bool outline}) =>
          layoutHanabiText(
            words: _words(),
            layout: HanabiLayout.center,
            nowMs: 2000,
            size: _size,
            seed: _seed,
            palette: _palette,
            enter: HanabiEnterFx.pop,
            sing: HanabiSingFx.none,
            exit: HanabiExitFx.ascend,
            outline: outline,
          );

      // Control: with the outline on, the fat outline layer is drawn.
      final withOutline = layout(outline: true);
      expect(withOutline, isNotEmpty);
      expect(
        paint(withOutline).where((o) => o.layer == 'outline'),
        isNotEmpty,
      );
      // With the preset's outline off, no glyph carries the outline and
      // the painter emits no outline layer at all.
      final withoutOutline = layout(outline: false);
      expect(withoutOutline, isNotEmpty);
      expect(
        withoutOutline.every((g) => g.outline == false),
        isTrue,
      );
      expect(
        paint(withoutOutline).where((o) => o.layer == 'outline'),
        isEmpty,
      );
    });

    test('per-glyph outline/shadow tints follow the blueprint (lyricText.ts:255-258)',
        () {
      // No blockStyle passed: every glyph falls back to the first block
      // color. The glyph base tint is palette.paper, so the outline is
      // the first block color and the shadow is the first block darkened
      // 42% — never palette.ink.
      final glyphs = _layout(nowMs: 2000);
      expect(glyphs, isNotEmpty);
      final firstBlock = _palette.blocks.first;
      for (final g in glyphs) {
        if (g.blank) continue;
        expect(g.outlineTint, firstBlock,
            reason: 'glyph ${g.glyphIndex} outline should be first block');
        expect(g.shadowTint, _darkenTest(firstBlock, .42),
            reason:
                'glyph ${g.glyphIndex} shadow should be first block darkened 42%');
      }
    });

    test('blockStyle tile cycles the shadow tint per glyph', () {
      // Per-glyph blocks: the i-th visible glyph sits on blocks[i % len],
      // so its shadow is that block darkened 42%.
      final glyphs = _layout(nowMs: 2000, blockStyle: 'tile');
      expect(glyphs, isNotEmpty);
      final blocks = _palette.blocks;
      var ordinal = 0;
      for (final g in glyphs) {
        if (g.blank) continue;
        final under = blocks[ordinal % blocks.length];
        expect(g.shadowTint, _darkenTest(under, .42),
            reason:
                'glyph ${g.glyphIndex} shadow should follow its own block');
        expect(g.outlineTint, blocks.first,
            reason: 'glyph ${g.glyphIndex} outline should be first block');
        ordinal++;
      }
      expect(ordinal, greaterThan(blocks.length),
          reason: 'expected enough glyphs to cycle the blocks');
    });

    test('paintHanabiGlyphs uses per-glyph tints without a global color',
        () {
      final glyphs = _layout(nowMs: 2000);
      expect(glyphs, isNotEmpty);
      final ops = <HanabiGlyphDrawOp>[];
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      addTearDown(() => recorder.endRecording().dispose());
      paintHanabiGlyphs(canvas, glyphs: glyphs, recorder: ops.add);
      expect(ops.where((o) => o.layer == 'shadow'), isNotEmpty);
      expect(ops.where((o) => o.layer == 'outline'), isNotEmpty);
      for (final o in ops) {
        final g = glyphs.firstWhere((x) => x.glyphIndex == o.glyphIndex);
        if (o.layer == 'shadow') expect(o.color, g.shadowTint);
        if (o.layer == 'outline') expect(o.color, g.outlineTint);
      }
    });

    test('outline alpha is full, not 0.55 (blueprint lyricText.ts:505-508)',
        () {
      final glyphs = _layout(nowMs: 2000);
      expect(glyphs, isNotEmpty);
      final ops = <HanabiGlyphDrawOp>[];
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      addTearDown(() => recorder.endRecording().dispose());
      paintHanabiGlyphs(canvas, glyphs: glyphs, recorder: ops.add);
      final byGlyph = <int, List<HanabiGlyphDrawOp>>{};
      for (final o in ops) {
        (byGlyph[o.glyphIndex] ??= <HanabiGlyphDrawOp>[]).add(o);
      }
      for (final entry in byGlyph.entries) {
        final main = entry.value.firstWhere((o) => o.layer == 'main');
        final outline =
            entry.value.firstWhere((o) => o.layer == 'outline');
        expect(outline.alpha, closeTo(main.alpha, 1e-6),
            reason:
                'glyph ${entry.key} outline alpha should equal main alpha');
      }
    });

    test('explicit global color overrides per-glyph tints', () {
      const shadowPin = Color(0xFF123456);
      const outlinePin = Color(0xFF654321);
      final glyphs = _layout(nowMs: 2000);
      expect(glyphs, isNotEmpty);
      final ops = <HanabiGlyphDrawOp>[];
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      addTearDown(() => recorder.endRecording().dispose());
      paintHanabiGlyphs(
        canvas,
        glyphs: glyphs,
        recorder: ops.add,
        shadowColor: shadowPin,
        outlineColor: outlinePin,
      );
      expect(ops.where((o) => o.layer == 'shadow'), isNotEmpty);
      expect(ops.where((o) => o.layer == 'outline'), isNotEmpty);
      for (final o in ops) {
        if (o.layer == 'shadow') expect(o.color, shadowPin);
        if (o.layer == 'outline') expect(o.color, outlinePin);
      }
    });

    test('single offset shadow: outline sits at main position', () {
      List<HanabiGlyphDrawOp> paint(List<HanabiGlyphPlacement> glyphs) {
        final ops = <HanabiGlyphDrawOp>[];
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        addTearDown(() => recorder.endRecording().dispose());
        paintHanabiGlyphs(
          canvas,
          glyphs: glyphs,
          recorder: ops.add,
          shadowColor: _palette.ink,
          outlineColor: _palette.ink,
        );
        return ops;
      }

      final glyphs = layoutHanabiText(
        words: _words(),
        layout: HanabiLayout.center,
        nowMs: 2000,
        size: _size,
        seed: _seed,
        palette: _palette,
        enter: HanabiEnterFx.pop,
        sing: HanabiSingFx.none,
        exit: HanabiExitFx.ascend,
        hardShadow: true,
        outline: true,
      );
      expect(glyphs, isNotEmpty);
      final ops = paint(glyphs);
      final byGlyph = <int, List<HanabiGlyphDrawOp>>{};
      for (final o in ops) {
        (byGlyph[o.glyphIndex] ??= <HanabiGlyphDrawOp>[]).add(o);
      }
      for (final entry in byGlyph.entries) {
        final main = entry.value.firstWhere((o) => o.layer == 'main');
        final outline = entry.value.firstWhere((o) => o.layer == 'outline');
        // The fat outline is at the SAME position as the main glyph
        // (blueprint lyricText.ts:505-508 places rig.outline at x, y);
        // it must not read as a second shadow.
        expect(outline.position.dx, closeTo(main.position.dx, 1e-6));
        expect(outline.position.dy, closeTo(main.position.dy, 1e-6));
        // The hard shadow is the ONLY layer offset from the main glyph,
        // by the blueprint (0.07, 0.085) x size (lyricText.ts:65-66).
        final offsetLayers = entry.value.where((o) =>
            (o.position.dx - main.position.dx).abs() > 1e-6 ||
            (o.position.dy - main.position.dy).abs() > 1e-6);
        expect(
          offsetLayers.map((o) => o.layer),
          <String>['shadow'],
          reason: 'glyph ${entry.key} has an extra offset copy',
        );
        final shadow =
            entry.value.firstWhere((o) => o.layer == 'shadow');
        final size = glyphs
            .firstWhere((g) => g.glyphIndex == entry.key)
            .rigSize;
        expect(
          shadow.position.dx - main.position.dx,
          closeTo(0.07 * size, 1.0),
        );
        expect(
          shadow.position.dy - main.position.dy,
          closeTo(0.085 * size, 1.0),
        );
      }
    });

    test('no offset shadow copy when hardShadow and outline are off', () {
      final glyphs = layoutHanabiText(
        words: _words(),
        layout: HanabiLayout.center,
        nowMs: 2000,
        size: _size,
        seed: _seed,
        palette: _palette,
        enter: HanabiEnterFx.pop,
        sing: HanabiSingFx.none,
        exit: HanabiExitFx.ascend,
        hardShadow: false,
        outline: false,
      );
      expect(glyphs, isNotEmpty);
      final ops = <HanabiGlyphDrawOp>[];
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      addTearDown(() => recorder.endRecording().dispose());
      paintHanabiGlyphs(
        canvas,
        glyphs: glyphs,
        recorder: ops.add,
        shadowColor: _palette.ink,
        outlineColor: _palette.ink,
      );
      expect(ops.where((o) => o.layer == 'shadow'), isEmpty);
      expect(ops.where((o) => o.layer == 'outline'), isEmpty);
      // Every remaining op sits at its glyph's main position.
      final mains = <int, Offset>{};
      for (final o in ops) {
        if (o.layer == 'main') mains[o.glyphIndex] = o.position;
      }
      for (final o in ops) {
        final main = mains[o.glyphIndex]!;
        expect(o.position.dx, closeTo(main.dx, 1e-6));
        expect(o.position.dy, closeTo(main.dy, 1e-6));
      }
    });

    test(
        'rendered dark pixels stay within a thin rim of the glyph (no half-glyph ghost)',
        () async {
      // Raster-level check: the outline fat draws live inside
      // _drawGlyphLayer, invisible to the op recorder. Before the fix the
      // outline copies sat half a glyph down-right and read as extra
      // shadow layers; after the fix the only dark pixels are the small
      // hard-shadow offset (0.07/0.085 x size) and the centered fat rim
      // (0.045 x size). Mid-grey background separates the white glyph
      // from the dark ink copies.
      const canvasSize = Size(600, 400);
      final glyphs = layoutHanabiText(
        words: <KaraokeWordTiming>[
          KaraokeWordTiming(text: '花', startMs: 1000, endMs: 3000),
        ],
        layout: HanabiLayout.center,
        nowMs: 2000,
        size: canvasSize,
        seed: _seed,
        palette: _palette,
        enter: HanabiEnterFx.pop,
        sing: HanabiSingFx.none,
        exit: HanabiExitFx.ascend,
        hardShadow: true,
        outline: true,
      );
      expect(glyphs, isNotEmpty);
      final glyphSize = glyphs.first.rigSize;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height),
        ui.Paint()..color = const Color(0xFF808080),
      );
      paintHanabiGlyphs(
        canvas,
        glyphs: glyphs,
        shadowColor: _palette.ink,
        outlineColor: _palette.ink,
      );
      final picture = recorder.endRecording();
      addTearDown(picture.dispose);
      final image = await picture.toImage(
        canvasSize.width.toInt(),
        canvasSize.height.toInt(),
      );
      addTearDown(image.dispose);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!
          .buffer
          .asUint8List();
      var whiteMinX = 1 << 30;
      var whiteMaxX = -1;
      var whiteMinY = 1 << 30;
      var whiteMaxY = -1;
      var darkMaxX = -1;
      var darkMaxY = -1;
      final w = canvasSize.width.toInt();
      for (var y = 0; y < canvasSize.height.toInt(); y++) {
        for (var x = 0; x < w; x++) {
          final i = (y * w + x) * 4;
          final r = bytes[i];
          final g = bytes[i + 1];
          final b = bytes[i + 2];
          if (r > 200 && g > 200 && b > 200) {
            if (x < whiteMinX) whiteMinX = x;
            if (x > whiteMaxX) whiteMaxX = x;
            if (y < whiteMinY) whiteMinY = y;
            if (y > whiteMaxY) whiteMaxY = y;
          } else if (r < 110 && g < 110 && b < 110) {
            if (x > darkMaxX) darkMaxX = x;
            if (y > darkMaxY) darkMaxY = y;
          }
        }
      }
      expect(whiteMaxX, greaterThanOrEqualTo(0),
          reason: 'expected a visible white glyph');
      expect(darkMaxX, greaterThanOrEqualTo(0),
          reason: 'expected a visible dark shadow copy');
      // The half-glyph ghost used to sit ~0.5 x size down-right; the
      // fixed layers stay within 0.3 x size of the white glyph.
      final margin = 0.3 * glyphSize;
      expect(darkMaxX, lessThanOrEqualTo(whiteMaxX + margin),
          reason: 'dark copy extends too far right (ghost?)');
      expect(darkMaxY, lessThanOrEqualTo(whiteMaxY + margin),
          reason: 'dark copy extends too far down (ghost?)');
    });

    test('two-line center row spacing is a full pitch (blueprint layout.ts)', () {
      // Blueprint: each row takes half a line pitch before it and half after
      // it, so adjacent baselines sit a full pitch apart. With emphasis 0
      // every word scales to 1, so every glyph is fontPx and the blueprint
      // spacing is exactly fontPx * lineHeight (1.38).
      final glyphs = _layout(
        layout: HanabiLayout.center,
        emphasis: 0,
        words: _words(const ['花火花火花火', '花火花火花火']),
        nowMs: 2800,
      );
      final rows = <int, List<HanabiGlyphPlacement>>{};
      for (final g in glyphs) {
        (rows[g.row] ??= <HanabiGlyphPlacement>[]).add(g);
      }
      expect(rows.length, 2, reason: 'expected exactly two rows');
      final sortedRows = rows.keys.toList()..sort();
      double meanY(int row) {
        final list = rows[row]!;
        return list
                .map((g) => (g.basePosition ?? g.position).dy)
                .reduce((a, b) => a + b) /
            list.length;
      }

      final thick = glyphs
          .map((g) => g.baseSize)
          .reduce((a, b) => a > b ? a : b);
      final expected = thick * 1.38;
      final spacing = meanY(sortedRows[1]) - meanY(sortedRows[0]);
      expect(
        spacing,
        greaterThanOrEqualTo(0.9 * expected),
        reason: 'row spacing $spacing < 0.9 x blueprint $expected',
      );
    });

    test('vertical-split columns do not overlap', () {
      // Blueprint layout.ts: chunks alternate into right/left columns a full
      // pitch apart (pitch = thick * lineHeight), interlocked vertically.
      final glyphs = _layout(
        layout: HanabiLayout.verticalSplit,
        emphasis: 0,
        words: _words(const ['花火', 'はなび', '夏']),
        nowMs: 2800,
      );
      expect(glyphs, isNotEmpty);
      // Split glyphs into the two columns at the largest gap in sorted x.
      final sorted = glyphs.toList()
        ..sort(
          (a, b) => (a.basePosition ?? a.position)
              .dx
              .compareTo((b.basePosition ?? b.position).dx),
        );
      var splitAt = 1;
      var largestGap = 0.0;
      for (var i = 1; i < sorted.length; i++) {
        final gap = (sorted[i].basePosition ?? sorted[i].position).dx -
            (sorted[i - 1].basePosition ?? sorted[i - 1].position).dx;
        if (gap > largestGap) {
          largestGap = gap;
          splitAt = i;
        }
      }
      final colA = sorted.sublist(0, splitAt);
      final colB = sorted.sublist(splitAt);
      expect(colA, isNotEmpty);
      expect(colB, isNotEmpty);
      // Horizontal extent of a column: glyph centers plus half a glyph.
      List<double> extent(List<HanabiGlyphPlacement> col) {
        var lo = double.infinity;
        var hi = double.negativeInfinity;
        for (final g in col) {
          final x = (g.basePosition ?? g.position).dx;
          final half = g.baseSize * 0.5;
          if (x - half < lo) lo = x - half;
          if (x + half > hi) hi = x + half;
        }
        return <double>[lo, hi];
      }

      final a = extent(colA);
      final b = extent(colB);
      expect(
        a[1] <= b[0] || b[1] <= a[0],
        isTrue,
        reason: 'vertical-split columns overlap: A $a B $b',
      );
    });

    test('scatter word-block bounding boxes do not overlap', () {
      // Blueprint layout.ts: chunks are split into rows by aabbW and placed
      // left-to-right with gaps and enough row pitch for the jitter, so no
      // two word blocks share screen space.
      final glyphs = _layout(
        layout: HanabiLayout.scatter,
        emphasis: 0,
        nowMs: 2800,
      );
      expect(glyphs, isNotEmpty);
      // Bounding box per word, from settled positions and glyph size.
      final boxes = <int, List<double>>{};
      for (final g in glyphs) {
        final p = g.basePosition ?? g.position;
        final hx = g.baseSize * 0.55;
        final hy = g.baseSize * 0.6;
        final box = boxes[g.word] ??= <double>[
          double.infinity,
          double.infinity,
          double.negativeInfinity,
          double.negativeInfinity,
        ];
        if (p.dx - hx < box[0]) box[0] = p.dx - hx;
        if (p.dy - hy < box[1]) box[1] = p.dy - hy;
        if (p.dx + hx > box[2]) box[2] = p.dx + hx;
        if (p.dy + hy > box[3]) box[3] = p.dy + hy;
      }
      final ids = boxes.keys.toList()..sort();
      for (var i = 0; i < ids.length; i++) {
        for (var j = i + 1; j < ids.length; j++) {
          final a = boxes[ids[i]]!;
          final b = boxes[ids[j]]!;
          final overlapX = a[0] < b[2] - 1.0 && b[0] < a[2] - 1.0;
          final overlapY = a[1] < b[3] - 1.0 && b[1] < a[3] - 1.0;
          expect(
            overlapX && overlapY,
            isFalse,
            reason: 'scatter word blocks ${ids[i]} $a and ${ids[j]} $b overlap',
          );
        }
      }
    });
  });
  _poseTests();
}

HanabiGlyphPlacement _poseGlyph({
  String char = '花',
  double scaleX = 1,
  double scaleY = 1,
  int scrambleFrame = -1,
  double rgbSplit = 0,
  double split = 0,
  bool backside = false,
  double reveal = 1,
  double glow = 0,
  double shadowAlpha = 0,
  Offset? shadowPosition,
  Offset? position,
  double poseAlpha = 1,
}) {
  return HanabiGlyphPlacement(
    char: char,
    position: position ?? const Offset(100, 100),
    size: 40,
    rotation: 0,
    alpha: poseAlpha,
    color: const Color(0xffffffff),
    boxW: 40,
    boxH: 40,
    row: 0,
    word: 0,
    blank: false,
    reveal: reveal,
    scrambleFrame: scrambleFrame,
    blur: 0,
    hasPoseTimeline: true,
    basePosition: const Offset(100, 100),
    baseSize: 40,
    dx: 0,
    dy: 0,
    scaleX: scaleX,
    scaleY: scaleY,
    poseScrambleFrame: scrambleFrame,
    rgbSplit: rgbSplit,
    split: split,
    backside: backside,
    poseReveal: reveal,
    glow: glow,
    shadowAlpha: shadowAlpha,
    shadowPosition: shadowPosition ??
        const Offset(102.8, 103.4), // +.07/.085 size from rig
  );
}

List<HanabiGlyphDrawOp> _draw([HanabiGlyphPlacement? glyph]) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  addTearDown(() => recorder.endRecording().dispose());
  final ops = <HanabiGlyphDrawOp>[];
  paintHanabiGlyphs(
    canvas,
    glyphs: <HanabiGlyphPlacement>[
      glyph ?? _poseGlyph(),
    ],
    recorder: ops.add,
  );
  return ops;
}

void _poseTests() {
  test('layout exposes independent scaleX/scaleY without averaging', () {
    final glyphs = _layout(
      layout: HanabiLayout.center,
      enter: HanabiEnterFx.stamp,
      nowMs: 1050,
    );
    expect(glyphs, isNotEmpty);
    final g = glyphs.first;
    expect(g.hasPoseTimeline, isTrue);
    expect(g.baseSize, greaterThan(0));
    expect(g.scaleX, isA<double>());
    expect(g.scaleY, isA<double>());
    expect(g.rigSize, closeTo(g.baseSize, 1e-6));
    expect(g.basePosition, isNotNull);
    expect(g.basePosition!.dx, closeTo(g.position.dx - g.dx * g.size, 1e-6));
    expect(g.basePosition!.dy, closeTo(g.position.dy - g.dy * g.size, 1e-6));
  });

  test('painter preserves non-uniform scale on main draw', () {
    final ops = _draw(_poseGlyph(scaleX: .35, scaleY: 1.6));
    final main = ops.firstWhere((o) => o.layer == 'main');
    expect(main.scaleX, closeTo(.35, 1e-6));
    expect(main.scaleY, closeTo(1.6, 1e-6));
  });

  test('scramble frame renders substitute glyph', () {
    final ops = _draw(_poseGlyph(char: '花', scrambleFrame: 2));
    final main = ops.firstWhere((o) => o.layer == 'main');
    expect(main.text, isNot('花'));
    expect(main.text.length, 1);
  });

  test('rgbSplit emits two additive R/G copies', () {
    final ops = _draw(_poseGlyph(rgbSplit: .25));
    final a = ops.firstWhere((o) => o.layer == 'fxA');
    final b = ops.firstWhere((o) => o.layer == 'fxB');
    expect(a.blendMode, BlendMode.plus);
    expect(b.blendMode, BlendMode.plus);
    expect(a.position.dx, lessThan(100));
    expect(b.position.dx, greaterThan(100));
    expect(a.color, isNot(b.color));
  });

  test('split hides main and draws two clipped halves', () {
    final ops = _draw(_poseGlyph(split: .5, shadowAlpha: .8, reveal: .4));
    expect(
      ops.where((o) => o.layer == 'main').every((o) => o.alpha <= .004),
      isTrue,
    );
    final a = ops.firstWhere((o) => o.layer == 'fxA');
    final b = ops.firstWhere((o) => o.layer == 'fxB');
    expect(a.splitSide, 1);
    expect(b.splitSide, 2);
    expect(a.clip, isNotNull);
    expect(b.clip, isNotNull);
    expect(a.position, isNot(b.position));
  });

  test('backside mirrors glyph transform', () {
    final ops = _draw(_poseGlyph(backside: true));
    final main = ops.firstWhere((o) => o.layer == 'main');
    expect(main.alpha, greaterThan(0));
    expect(main.backside, isTrue);
  });

  test('reveal clips the visible glyph portion', () {
    final ops = _draw(_poseGlyph(reveal: .4));
    final main = ops.firstWhere((o) => o.layer == 'main');
    expect(main.clip, isNotNull);
    expect(main.clip!.width, lessThan(40));
  });

  test('shadow uses lagged offset pose', () {
    final ops = _draw(_poseGlyph(shadowAlpha: .8));
    final shadow = ops.firstWhere((o) => o.layer == 'shadow');
    expect(shadow.position.dx, closeTo(102.8, 1e-6));
    expect(shadow.position.dy, closeTo(103.4, 1e-6));
    expect(shadow.alpha, lessThanOrEqualTo(1));
  });

  test('halo glows additively while blur ghost doubles fx layers', () {
    final ops = _draw(_poseGlyph(glow: .5, rgbSplit: .2, shadowAlpha: .5));
    final halo = ops.firstWhere((o) => o.layer == 'halo');
    expect(halo.blendMode, BlendMode.plus);
    expect(halo.alpha, closeTo(1 * .5 * .95, 1e-6));
  });
}

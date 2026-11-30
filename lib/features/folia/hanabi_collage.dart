import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// Pure-Dart port of the read-only Folia blueprint hanabi collage / overlay /
// credits / sky layer. No cross-imports of the other hanabi modules: every
// custom type lives here and colors travel as plain [Color] values.
//
// Blueprint evidence: _analysis/deep_hanabi_collage.md (conclusions 1-12),
// _analysis/hanabi_diff_plan.md §2.4 / §1.4 / §6.

// ---------------------------------------------------------------------------
// Public data model (exact §2.4 signature, palette replaced by 4 Colors)
// ---------------------------------------------------------------------------

enum HanabiCollageRecipe {
  scrapbook,
  strips,
  echo,
  window,
  stickerbomb,
  quiet,
  bridge,
  opening,
}

enum HanabiDecorLayer { back, front }

@immutable
class HanabiDecorItem {
  const HanabiDecorItem({
    required this.kind,
    required this.rect,
    required this.angle,
    required this.color,
    required this.alpha,
    required this.text,
    required this.layer,
    required this.at,
    required this.duration,
  });

  final String kind;
  final Rect rect;
  final double angle;
  final Color color;
  final double alpha;
  final String text;
  final HanabiDecorLayer layer;
  final double at;
  final double duration;

  @override
  String toString() => 'HanabiDecorItem($kind, ${layer.name}, at=$at)';
}

/// The four independently drawn overlay elements (deep report §3, 结论 9).
enum HanabiFrameElement { seal, verticalHanabi, dots, cornerBracket }

@immutable
class HanabiCreditsSpec {
  const HanabiCreditsSpec({
    required this.title,
    required this.artist,
    required this.album,
    required this.elapsedSec,
    required this.seed,
    required this.size,
    required this.primary,
    required this.accent,
    required this.ink,
    required this.paper,
  });

  final String title;
  final String artist;
  final String album;
  final double elapsedSec;
  final int seed;
  final Size size;
  final Color primary;
  final Color accent;
  final Color ink;
  final Color paper;

  bool get enabled =>
      title.isNotEmpty || artist.isNotEmpty || album.isNotEmpty;
}

// ---------------------------------------------------------------------------
// Blueprint constants (deep report §1.4 / §3 / §4 / §5)
// ---------------------------------------------------------------------------

/// CANDY (collagePlan.ts:259-260) — pink / mint / cream / lavender / peach / sky.
const List<Color> hanabiCandyColors = <Color>[
  Color(0xFFFFB3D1),
  Color(0xFFB8F2E6),
  Color(0xFFFFF1A8),
  Color(0xFFD7C4FF),
  Color(0xFFFFC9A8),
  Color(0xFFA8DCFF),
];
const Color hanabiCandyInk = Color(0xFF2B1F3D);
const Color hanabiDeepCard = Color(0xFF1D1838);
const List<Color> hanabiIconInks = <Color>[
  Color(0xFFFF5FA2),
  Color(0xFF3FB2FF),
  Color(0xFFFFA31A),
  Color(0xFF9B6BFF),
  Color(0xFF2EC9A0),
];

/// Fixed light paper stand-in for the vertical frame lettering; the frame API
/// intentionally has no `paper` parameter (§2.4 signature).
const Color hanabiFramePaper = Color(0xFFFFF7F2);
const int hanabiFrameElementCount = 4;
const int hanabiFrameDotCount = 3;
const String hanabiFrameSealText = '花火';
const String hanabiFrameVerticalText = 'HANABI';

/// hanabiSky.ts:38-48 stops.
const List<double> hanabiSkyStops = <double>[0, 0.45, 0.82, 1];
const double hanabiSkyLean = 0.3;

/// credits.ts:28-32 / 107-131 / 227-239.
const double hanabiCreditsBloomAt = 1.1;
const double hanabiCreditsTitleStart = 1.45;
const double hanabiCreditsTitleStep = 0.12;
const double hanabiCreditsTitleSpan = 2.0;
const double hanabiCreditsLyricFadeSec = 1.2;
const double hanabiCreditsPosterDelay = 0.3;
const double hanabiCreditsPosterFadeSec = 0.8;
const List<double> hanabiCreditsBurstTimes = <double>[1.1, 1.65, 1.9, 3.3];
const double hanabiCreditsBalloonStart = 2.4;
const double hanabiCreditsBalloonStep = 0.9;
const int hanabiCreditsBalloonCount = 6;

const List<String> _stickerShapes = <String>[
  'heart', 'star', 'sparkle', 'flower', 'cloud', 'ribbon', 'cat',
];
const List<String> _bubbleLabels = <String>[
  '♡', '!!', '♪', 'LOVE', 'yay!', '(≧▽≦)', '☆彡',
];
const List<String> _windowTitles = <String>[
  '♪ now playing', '♪ 花火', '♪ memories',
];
const List<String> _motifs = <String>['HANABI', '花火'];

// ---------------------------------------------------------------------------
// Small pure helpers
// ---------------------------------------------------------------------------

double _clamp(double v, double lo, double hi) =>
    v < lo ? lo : v > hi ? hi : v;

double _clamp01(double v) => _clamp(v, 0, 1);

double _easeOutCubic(double t) {
  final v = 1 - _clamp01(t);
  return 1 - v * v * v;
}

double _smooth(double t) {
  final v = _clamp01(t);
  return v * v * (3 - 2 * v);
}

int _imul32(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

int _fnv1a(String value) {
  var hash = 0x811C9DC5;
  for (var i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = _imul32(hash, 0x01000193);
  }
  return hash & 0xFFFFFFFF;
}

/// mulberry32 — same algorithm as the blueprint `createRng`, local copy.
class _Rng {
  _Rng(int seed) : _state = seed & 0xFFFFFFFF;

  int _state;

  double next() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _state;
    t = _imul32(t ^ (t >> 15), t | 1);
    t ^= t + _imul32(t ^ (t >> 7), t | 61);
    return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0;
  }

  int intIn(int min, int maxInclusive) {
    if (maxInclusive <= min) return min;
    return min + (next() * (maxInclusive - min + 1)).floor();
  }

  double range(double min, double max) => min + (max - min) * next();

  T pick<T>(List<T> items) => items[intIn(0, items.length - 1)];
}

/// collagePlan.ts:323-324 — `countOf(base, amount, min=1)`.
int hanabiDecorCount(double base, double amount, {int min = 1}) {
  if (!(amount > 0) || base <= 0) return 0;
  final a = _clamp(amount, 0, 2);
  final n = math.max(min, (base * a).round());
  return n;
}

int _r(Color c) => (c.toARGB32() >> 16) & 0xFF;
int _g(Color c) => (c.toARGB32() >> 8) & 0xFF;
int _b(Color c) => c.toARGB32() & 0xFF;

Color _rgb(int red, int green, int blue) => Color.fromARGB(
      255,
      _clamp(red.toDouble(), 0, 255).round(),
      _clamp(green.toDouble(), 0, 255).round(),
      _clamp(blue.toDouble(), 0, 255).round(),
    );

/// mgMath.ts:60-69 — linear per-channel `mixColor(color, white, amount)`.
Color _pastel(Color color, [double amount = 0.45]) {
  final k = _clamp01(amount);
  return _rgb(
    (_r(color) * (1 - k) + 255 * k).round(),
    (_g(color) * (1 - k) + 255 * k).round(),
    (_b(color) * (1 - k) + 255 * k).round(),
  );
}

/// collagePlan.ts:278-279 — CANDY + pastel(accent) + pastel(sparks[1] ?? accent).
/// Without a sparks list the primary color stands in for sparks[1].
List<Color> _candyPool(Color accent, Color primary) => List<Color>.unmodifiable(
      <Color>[
        ...hanabiCandyColors,
        _pastel(accent),
        _pastel(primary),
      ],
    );

// ---------------------------------------------------------------------------
// Layout (collagePlan.ts:338-372)
// ---------------------------------------------------------------------------

class _Layout {
  _Layout(this.size, this.rng, this.candy)
      : unit = math.max(1.0, math.min(size.width, size.height)),
        bounds = Rect.fromLTWH(
          size.width * 0.14,
          size.height * 0.37,
          size.width * 0.72,
          size.height * 0.26,
        );

  final Size size;
  final _Rng rng;
  final List<Color> candy;
  final double unit;

  /// Virtual word-group box. `planHanabiCollage` has no bounds argument, so the
  /// credits text area (.72w × .26h, credits.ts:135) is used as the stand-in.
  final Rect bounds;

  double get railGap => unit * 0.14;

  Offset clampCorner(Offset p, double pad) {
    final left = railGap * 0.5 + pad;
    final right = math.max(left, size.width - pad);
    final top = pad;
    final bottom = math.max(top, size.height - pad);
    return Offset(_clamp(p.dx, left, right), _clamp(p.dy, top, bottom));
  }

  /// collagePlan.ts:364-372.
  Offset corner(int index, double out, double pad) {
    final dx = (index == 0 || index == 3) ? -1.0 : 1.0;
    final dy = index < 2 ? -1.0 : 1.0;
    final x = dx < 0 ? bounds.left : bounds.right;
    final y = dy < 0 ? bounds.top : bounds.bottom;
    return clampCorner(Offset(x + dx * out, y + dy * out * 0.6), pad);
  }

  Color pickCandy() => candy[rng.intIn(0, candy.length - 1)];
}

Rect _centered(Offset center, double width, double height) => Rect.fromCenter(
      center: center,
      width: math.max(1.0, width),
      height: math.max(1.0, height),
    );

HanabiDecorItem _item({
  required String kind,
  required Rect rect,
  double angle = 0,
  required Color color,
  double alpha = 1,
  String text = '',
  HanabiDecorLayer layer = HanabiDecorLayer.front,
  double at = 0,
  double duration = 2.5,
}) =>
    HanabiDecorItem(
      kind: kind,
      rect: rect,
      angle: angle,
      color: color,
      alpha: alpha,
      text: text,
      layer: layer,
      at: at,
      duration: duration,
    );

String _keyword(_Layout l) {
  final motif = l.rng.pick(_motifs);
  if (motif.runes.length <= 5) return motif.toUpperCase();
  final words = motif.split(RegExp(r'\s+'));
  var best = words.isEmpty ? motif : words.first;
  for (final w in words) {
    if (w.length > best.length) best = w;
  }
  return best.toUpperCase();
}

// ---------------------------------------------------------------------------
// Eight recipes (deep report §1.2)
// ---------------------------------------------------------------------------

List<HanabiDecorItem> _scrapbook(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final pad = l.unit * 0.045;
  items.add(_item(
    kind: 'patch',
    rect: _centered(l.corner(0, l.unit * 0.04, pad),
        l.bounds.width * 0.55, l.bounds.height * 0.9),
    angle: l.rng.range(-0.04, 0.04),
    color: hanabiDeepCard,
    alpha: 0.92,
    text: 'plain',
    layer: HanabiDecorLayer.back,
    at: -0.2,
  ));
  items.add(_item(
    kind: 'patch',
    rect: _centered(l.corner(0, l.unit * 0.012, pad),
        l.bounds.width * 0.5, l.bounds.height * 0.85),
    angle: l.rng.range(-0.03, 0.03),
    color: l.pickCandy(),
    alpha: 0.78,
    text: l.rng.pick(const <String>['grid', 'dots', 'gingham']),
    layer: HanabiDecorLayer.back,
    at: -0.12,
  ));
  for (final idx in const <int>[0, 2]) {
    items.add(_item(
      kind: 'tape',
      rect: _centered(l.corner(idx, l.unit * 0.03, pad),
          l.unit * 0.14, l.unit * 0.042),
      angle: (idx == 0 ? -1 : 1) * l.rng.range(0.62, 0.82),
      color: l.pickCandy(),
      text: l.rng.pick(const <String>['stripe', 'dot', 'check']),
      at: -0.08,
    ));
  }
  final n = hanabiDecorCount(1.5, amount);
  for (var k = 0; k < n; k++) {
    final idx = (1 + k * 2) % 4;
    items.add(_item(
      kind: 'sticker',
      rect: _centered(l.corner(idx, l.unit * (0.03 + 0.02 * k), pad),
          l.unit * 0.085, l.unit * 0.085),
      angle: l.rng.range(-0.35, 0.35),
      color: l.pickCandy(),
      text: l.rng.pick(_stickerShapes),
      at: 0.25 + k * 0.1,
    ));
  }
  items.add(_item(
    kind: 'label',
    rect: _centered(l.corner(3, l.unit * 0.03, pad),
        l.unit * 0.13, l.unit * 0.042),
    color: l.pickCandy(),
    text: 'No.${l.rng.intIn(1, 99)}',
    at: 0.3,
  ));
  return items;
}

List<HanabiDecorItem> _strips(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final side = l.rng.next() < 0.5 ? -1 : 1;
  final diag = math.sqrt(l.size.width * l.size.width +
      l.size.height * l.size.height);
  final length = diag * 1.25;
  final thickness = l.unit * 0.075;
  final styles = <String>['film', 'cut', 'lace'];
  final first = l.rng.pick(styles);
  items.add(_item(
    kind: 'strip',
    rect: _centered(
      Offset(l.size.width / 2 + side * l.bounds.width * 0.5,
          l.bounds.center.dy),
      thickness,
      length,
    ),
    angle: side * l.rng.range(0.06, 0.16),
    color: l.pickCandy(),
    text: first,
    layer: HanabiDecorLayer.back,
    at: -0.1,
  ));
  if (amount >= 0.75) {
    final remaining = styles.where((s) => s != first).toList(growable: false);
    items.add(_item(
      kind: 'strip',
      rect: _centered(
        Offset(l.size.width / 2 - side * l.bounds.width * 0.5,
            l.bounds.center.dy),
        l.unit * 0.06,
        length,
      ),
      angle: -side * l.rng.range(0.06, 0.16),
      color: l.pickCandy(),
      text: l.rng.pick(remaining),
      layer: HanabiDecorLayer.back,
      at: 0.05,
    ));
  }
  final n = hanabiDecorCount(2, amount);
  final pad = l.unit * 0.03;
  for (var k = 0; k < n; k++) {
    final idx = (1 + k) % 4;
    items.add(_item(
      kind: k.isEven ? 'sparkle' : 'star',
      rect: _centered(l.corner(idx, l.unit * (0.03 + k * 0.02), pad),
          l.unit * 0.07, l.unit * 0.07),
      angle: l.rng.range(-0.3, 0.3),
      color: l.pickCandy(),
      at: 0.2 + k * 0.12,
    ));
  }
  return items;
}

List<HanabiDecorItem> _echo(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final horizontal = l.size.width - l.bounds.width > l.unit * 0.5;
  final lanes = amount >= 0.75 ? 2 : 1;
  final keyword = _keyword(l);
  for (var i = 0; i < lanes; i++) {
    final side = i == 0 ? -1 : 1;
    final rect = horizontal
        ? Rect.fromLTWH(
            side < 0 ? l.size.width * 0.02 : l.size.width * 0.28,
            l.bounds.top - l.unit * 0.06,
            l.size.width * 0.7,
            l.unit * 0.13 * 1.25,
          )
        : Rect.fromLTWH(
            side < 0 ? l.size.width * 0.08 : l.size.width * 0.78,
            l.bounds.top,
            l.unit * 0.11 * 6,
            l.size.height * 1.1,
          );
    items.add(_item(
      kind: 'echo',
      rect: rect,
      color: l.rng.next() < 0.5 ? hanabiFramePaper : l.pickCandy(),
      alpha: 0.3,
      text: keyword,
      layer: HanabiDecorLayer.back,
      at: -0.15,
    ));
  }
  items.add(_item(
    kind: 'bubble',
    rect: _centered(l.corner(1, l.unit * 0.04, l.unit * 0.03),
        l.unit * 0.14, l.unit * 0.1),
    color: l.pickCandy(),
    text: l.rng.pick(_bubbleLabels),
    at: 0.3,
  ));
  items.add(_item(
    kind: 'label',
    rect: _centered(l.corner(3, l.unit * 0.03, l.unit * 0.03),
        l.unit * 0.12, l.unit * 0.04),
    color: l.pickCandy(),
    text: keyword,
    at: 0.32,
  ));
  return items;
}

List<HanabiDecorItem> _window(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final pad = l.unit * 0.05;
  final bar = math.max(16.0, l.unit * 0.04);
  final w = l.bounds.width + 2 * pad;
  final h = l.bounds.height + 2 * pad + bar;
  final c = Offset(l.bounds.center.dx, l.bounds.center.dy - bar / 2);
  items.add(_item(
    kind: 'window',
    rect: _centered(c, w, h),
    angle: l.rng.range(-0.025, 0.025),
    color: l.pickCandy(),
    layer: HanabiDecorLayer.back,
    at: -0.18,
  ));
  items.add(_item(
    kind: 'windowTitle',
    rect: Rect.fromLTWH(c.dx - w / 2 + pad, c.dy - h / 2 + pad * 0.4,
        w * 0.65, bar),
    color: hanabiCandyInk,
    text: l.rng.pick(_windowTitles),
    layer: HanabiDecorLayer.back,
    at: -0.18,
  ));
  final n = hanabiDecorCount(2, amount);
  for (var k = 0; k < n; k++) {
    final idx = k.isEven ? 0 : 2;
    items.add(_item(
      kind: 'sticker',
      rect: _centered(l.corner(idx, l.unit * 0.03, pad),
          l.unit * 0.075, l.unit * 0.075),
      angle: l.rng.range(-0.3, 0.3),
      color: l.pickCandy(),
      text: l.rng.pick(_stickerShapes),
      at: 0.2 + k * 0.1,
    ));
  }
  return items;
}

List<HanabiDecorItem> _stickerbomb(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final n = hanabiDecorCount(4, amount, min: 2);
  final pad = l.unit * 0.03;
  for (var k = 0; k < n; k++) {
    final idx = k % 4;
    final out = l.unit * (0.03 + 0.03 * (k ~/ 4));
    final jitter = l.unit * 0.03;
    final p = l.corner(idx, out, pad);
    items.add(_item(
      kind: 'sticker',
      rect: _centered(
          Offset(p.dx + l.rng.range(-jitter, jitter),
              p.dy + l.rng.range(-jitter, jitter)),
          l.unit * 0.085,
          l.unit * 0.085),
      angle: l.rng.range(-0.35, 0.35),
      color: l.pickCandy(),
      text: l.rng.pick(_stickerShapes),
      layer: k.isEven ? HanabiDecorLayer.back : HanabiDecorLayer.front,
      at: 0.15 + k * 0.08,
    ));
  }
  items.add(_item(
    kind: 'bubble',
    rect: _centered(l.corner(1, l.unit * 0.05, pad),
        l.unit * 0.085 * 1.5, l.unit * 0.085 * 1.1),
    color: l.pickCandy(),
    text: l.rng.pick(_bubbleLabels),
    at: 0.4,
  ));
  return items;
}

List<HanabiDecorItem> _quiet(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final top = l.rng.next() < 0.5;
  items.add(_item(
    kind: 'echo',
    rect: Rect.fromLTWH(
      l.size.width * 0.08,
      top ? l.bounds.top - l.unit * 0.08 : l.bounds.bottom + l.unit * 0.05,
      l.size.width * 0.84,
      l.unit * 0.13 * 1.25,
    ),
    color: l.rng.next() < 0.5 ? hanabiFramePaper : l.pickCandy(),
    alpha: 0.16,
    text: _keyword(l),
    layer: HanabiDecorLayer.back,
    at: -0.1,
  ));
  items.add(_item(
    kind: 'sparkle',
    rect: _centered(l.corner(l.rng.intIn(0, 3), l.unit * 0.04, l.unit * 0.03),
        l.unit * 0.07 * 0.7, l.unit * 0.07 * 0.7),
    color: l.pickCandy(),
    at: 0.35,
  ));
  return items;
}

List<HanabiDecorItem> _bridge(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  final diag = math.sqrt(l.size.width * l.size.width +
      l.size.height * l.size.height);
  items.add(_item(
    kind: 'film',
    rect: _centered(
      Offset(l.size.width / 2,
          l.size.height * (0.62 + l.rng.next() * 0.12)),
      l.unit * 0.075,
      diag * 1.25,
    ),
    angle: l.rng.range(0.06, 0.16),
    color: l.pickCandy(),
    text: 'film',
    layer: HanabiDecorLayer.back,
    at: 0.1,
  ));
  final n = hanabiDecorCount(7, amount, min: 3);
  for (var k = 0; k < n; k++) {
    items.add(_item(
      kind: 'balloon',
      rect: Rect.fromCenter(
        center: Offset(l.size.width * (0.15 + 0.7 * l.rng.next()),
            l.size.height * 1.08),
        width: l.unit * 0.055,
        height: l.unit * 0.075,
      ),
      color: l.pickCandy(),
      at: 0.1 + k * 0.12,
      duration: 4.2,
    ));
  }
  return items;
}

List<HanabiDecorItem> _opening(_Layout l, double amount) {
  final items = <HanabiDecorItem>[];
  const title = 'HANABI';
  final len = title.length;
  final titleSize = math.min(l.unit * 0.11,
      (l.size.width * 0.5) / math.max(4, len * 0.62));
  final width = math.min(l.size.width * 0.72,
      math.max(l.unit * 0.6, titleSize * len * 0.7 + l.unit * 0.2));
  final bar = math.max(16.0, l.unit * 0.045);
  final height = titleSize * 1.9 + bar + l.unit * 0.06;
  final cy = l.size.height * 0.42;
  items.add(_item(
    kind: 'headline',
    rect: Rect.fromCenter(
        center: Offset(l.size.width / 2, cy), width: width, height: height),
    color: l.pickCandy(),
    text: title,
    layer: HanabiDecorLayer.back,
    at: 0.25 + 0.18,
  ));
  items.add(_item(
    kind: 'bar',
    rect: Rect.fromLTWH(l.size.width / 2 - width / 2, cy - height / 2,
        width, bar),
    color: l.pickCandy(),
    text: '♪ now playing',
    layer: HanabiDecorLayer.back,
    at: 0.25,
  ));
  items.add(_item(
    kind: 'label',
    rect: Rect.fromCenter(
        center: Offset(l.size.width / 2, cy + height / 2 - bar),
        width: width * 0.5,
        height: math.max(12.0, l.unit * 0.028) * 1.7),
    color: l.pickCandy(),
    text: 'FOLIA',
    at: 0.25 + 0.18 + 0.12,
  ));
  final shapes = <String>['heart', 'star', 'ribbon', 'sparkle'];
  final pad = l.unit * 0.03;
  for (var i = 0; i < 4; i++) {
    items.add(_item(
      kind: 'sticker',
      rect: _centered(l.corner(i, l.unit * 0.05, pad),
          l.unit * 0.075, l.unit * 0.075),
      angle: (i.isEven ? -1 : 1) * l.rng.range(0.15, 0.3),
      color: l.pickCandy(),
      text: shapes[i],
      at: 0.25 + 0.18 + 0.1 * i,
    ));
  }
  final n = hanabiDecorCount(5, amount, min: 2);
  for (var k = 0; k < n; k++) {
    items.add(_item(
      kind: 'balloon',
      rect: Rect.fromCenter(
        center: Offset(l.size.width * (0.15 + 0.7 * l.rng.next()),
            l.size.height * 1.08),
        width: l.unit * 0.055,
        height: l.unit * 0.075,
      ),
      color: l.pickCandy(),
      at: 0.4 + k * 0.1,
      duration: 4.2,
    ));
  }
  return items;
}

/// §2.4 exact signature with `HanabiPalette` replaced by four base colors.
/// `amount <= 0` returns no decor; empty sizes are handled without throwing.
List<HanabiDecorItem> planHanabiCollage({
  required HanabiCollageRecipe recipe,
  required int seed,
  required Size size,
  required double amount,
  required double resolution,
  required Color primary,
  required Color accent,
  required Color ink,
  required Color paper,
}) {
  if (!(amount > 0) || size.isEmpty) return const <HanabiDecorItem>[];
  final a = _clamp(amount, 0, 2);
  // resolution only scales texture caches upstream; geometry stays in logical
  // pixels (collagePainters.ts:174-196). Clamp it so an invalid value is safe.
  _clamp(resolution, 1, 2);
  final rng = _Rng(_fnv1a('$seed:collage'));
  final layout = _Layout(size, rng, _candyPool(accent, primary));
  return switch (recipe) {
    HanabiCollageRecipe.scrapbook => _scrapbook(layout, a),
    HanabiCollageRecipe.strips => _strips(layout, a),
    HanabiCollageRecipe.echo => _echo(layout, a),
    HanabiCollageRecipe.window => _window(layout, a),
    HanabiCollageRecipe.stickerbomb => _stickerbomb(layout, a),
    HanabiCollageRecipe.quiet => _quiet(layout, a),
    HanabiCollageRecipe.bridge => _bridge(layout, a),
    HanabiCollageRecipe.opening => _opening(layout, a),
  };
}

// ---------------------------------------------------------------------------
// Sky — 4 stops, HSL lean by 30% along the shortest hue arc (deep report §5)
// ---------------------------------------------------------------------------

List<double> _hslOf(Color color) {
  final red = _r(color) / 255;
  final green = _g(color) / 255;
  final blue = _b(color) / 255;
  final max = math.max(red, math.max(green, blue));
  final min = math.min(red, math.min(green, blue));
  final l = (max + min) / 2;
  final d = max - min;
  if (d == 0) return <double>[0, 0, l];
  final s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  double h;
  if (max == red) {
    h = (green - blue) / d + (green < blue ? 6 : 0);
  } else if (max == green) {
    h = (blue - red) / d + 2;
  } else {
    h = (red - green) / d + 4;
  }
  return <double>[h / 6, s, l];
}

double _hslChannel(double p, double q, double t) {
  var x = t;
  if (x < 0) x += 1;
  if (x > 1) x -= 1;
  if (x < 1 / 6) return p + (q - p) * 6 * x;
  if (x < 1 / 2) return q;
  if (x < 2 / 3) return p + (q - p) * (2 / 3 - x) * 6;
  return p;
}

Color _hslToColor(double h, double s, double l) {
  if (s == 0) {
    final v = _clamp01(l) * 255;
    return Color.fromARGB(255, v.round(), v.round(), v.round());
  }
  final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final p = 2 * l - q;
  return _rgb(
    (_hslChannel(p, q, h + 1 / 3) * 255).round(),
    (_hslChannel(p, q, h) * 255).round(),
    (_hslChannel(p, q, h - 1 / 3) * 255).round(),
  );
}

double _leanHue(double from, double to, double amount) {
  var delta = to - from;
  if (delta > 0.5) delta -= 1;
  if (delta < -0.5) delta += 1;
  return from + delta * amount;
}

/// Base 4 stops from hanabiSky.ts:38-48: [h, s, l].
const List<List<double>> _skyBase = <List<double>>[
  <double>[0.66, 0.62, 0.06],
  <double>[0.70, 0.50, 0.11],
  <double>[0.80, 0.48, 0.19],
  <double>[0.90, 0.55, 0.27],
];

/// New independent sky function — the legacy `hanabiSkyColors` is untouched.
LinearGradient hanabiSkyGradient(Color accent) {
  final hsl = _hslOf(accent);
  final leanHue = hsl[1] < 0.2 ? null : hsl[0];
  final colors = _skyBase.map((base) {
    final h = leanHue == null
        ? base[0]
        : _leanHue(base[0], leanHue, hanabiSkyLean);
    return _hslToColor(h, base[1], base[2]);
  }).toList(growable: false);
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
    stops: hanabiSkyStops,
  );
}

// ---------------------------------------------------------------------------
// Frame overlay (deep report §3)
// ---------------------------------------------------------------------------

List<HanabiFrameElement> hanabiFrameElements({required bool textOnly}) =>
    textOnly
        ? const <HanabiFrameElement>[]
        : HanabiFrameElement.values;

void _drawTextCentered(
  Canvas canvas,
  String text,
  Offset center,
  TextStyle style,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
}

/// Draws the four overlay elements in `hanabiFrameElements` order. `textOnly`
/// suppresses the whole overlay (createHanabiPixiRuntime.ts:254-264).
void paintHanabiFrame(
  Canvas canvas,
  Size size, {
  required Color ink,
  required Color accent,
  required bool textOnly,
}) {
  if (textOnly || size.isEmpty) return;
  final w = size.width;
  final h = size.height;
  final unit = math.min(w, h);
  final padX = math.max(w * 0.07, unit * 0.06);
  final padY = math.max(h * 0.08, unit * 0.06);
  final line = math.max(1.2, unit / 640);

  for (final element in hanabiFrameElements(textOnly: textOnly)) {
    switch (element) {
      case HanabiFrameElement.seal:
        final seal = unit * 0.024;
        final c = Offset(padX + seal, padY + seal);
        canvas.drawCircle(
          c,
          seal,
          Paint()..color = accent.withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          c,
          seal * 1.28,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = line
            ..color = ink.withValues(alpha: 0.5),
        );
        _drawTextCentered(
          canvas,
          hanabiFrameSealText,
          c,
          TextStyle(
            fontSize: seal * 0.66,
            fontWeight: FontWeight.w700,
            letterSpacing: -seal * 0.04,
            color: ink,
          ),
        );
        break;

      case HanabiFrameElement.verticalHanabi:
        final letterSize = unit * 0.017;
        for (var i = 0; i < hanabiFrameVerticalText.length; i++) {
          _drawTextCentered(
            canvas,
            hanabiFrameVerticalText[i],
            Offset(
              w - padX,
              padY + letterSize * (0.6 + i * 1.5),
            ),
            TextStyle(
              fontSize: letterSize,
              fontWeight: FontWeight.w700,
              color: hanabiFramePaper.withValues(alpha: 0.55),
            ),
          );
        }
        final bottomY = padY + letterSize * (0.6 + 6 * 1.5);
        canvas.drawLine(
          Offset(w - padX, bottomY),
          Offset(w - padX, bottomY + unit * 0.08),
          Paint()
            ..strokeWidth = line
            ..color = hanabiFramePaper.withValues(alpha: 0.35),
        );
        break;

      case HanabiFrameElement.dots:
        final dotColors = <Color>[
          hanabiCandyColors[0],
          hanabiCandyColors[3],
          accent,
        ];
        for (var i = 0; i < hanabiFrameDotCount; i++) {
          canvas.drawCircle(
            Offset(padX + i * unit * 0.018, h - padY),
            unit * 0.0055,
            Paint()..color = dotColors[i % dotColors.length].withValues(alpha: 0.85),
          );
        }
        canvas.drawLine(
          Offset(padX + unit * 0.05, h - padY),
          Offset(padX + unit * 0.16, h - padY),
          Paint()
            ..strokeWidth = line
            ..color = hanabiFramePaper.withValues(alpha: 0.35),
        );
        break;

      case HanabiFrameElement.cornerBracket:
        final arm = unit * 0.035;
        final path = Path()
          ..moveTo(w - padX - arm, h - padY)
          ..lineTo(w - padX, h - padY)
          ..lineTo(w - padX, h - padY - arm);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = line * 1.4
            ..color = accent.withValues(alpha: 0.6),
        );
        break;
    }
  }
}

// ---------------------------------------------------------------------------
// Decor painting — time is the only input, no animation state (deep report §0)
// ---------------------------------------------------------------------------

Path _stickerPath(String shape, double r) {
  final path = Path();
  switch (shape) {
    case 'heart':
      path
        ..moveTo(0, r * 0.55)
        ..cubicTo(-r * 1.2, -r * 0.2, -r * 0.5, -r * 1.05, 0, -r * 0.45)
        ..cubicTo(r * 0.5, -r * 1.05, r * 1.2, -r * 0.2, 0, r * 0.55)
        ..close();
      break;
    case 'star':
      for (var i = 0; i < 10; i++) {
        final rad = i.isEven ? r : r * 0.48;
        final a = -math.pi / 2 + i * math.pi / 5;
        final x = math.cos(a) * rad;
        final y = math.sin(a) * rad;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      break;
    case 'sparkle':
      path
        ..moveTo(0, -r)
        ..quadraticBezierTo(r * 0.16, -r * 0.16, r, 0)
        ..quadraticBezierTo(r * 0.16, r * 0.16, 0, r)
        ..quadraticBezierTo(-r * 0.16, r * 0.16, -r, 0)
        ..quadraticBezierTo(-r * 0.16, -r * 0.16, 0, -r)
        ..close();
      break;
    case 'flower':
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        path.addOval(Rect.fromCircle(
          center: Offset(math.cos(a) * r * 0.55, math.sin(a) * r * 0.55),
          radius: r * 0.42,
        ));
      }
      break;
    case 'cloud':
      for (final part in const <List<double>>[
        <double>[-0.5, 0, 0.45],
        <double>[0, -0.25, 0.55],
        <double>[0.5, 0, 0.45],
        <double>[0, 0.25, 0.5],
      ]) {
        path.addOval(Rect.fromCircle(
          center: Offset(part[0] * r, part[1] * r),
          radius: part[2] * r,
        ));
      }
      break;
    case 'ribbon':
      path
        ..moveTo(0, 0)
        ..cubicTo(-r * 0.3, -r * 0.9, -r, -r * 0.6, -r * 0.8, -r * 0.1)
        ..cubicTo(-r * 0.65, r * 0.3, -r * 0.15, r * 0.15, 0, 0)
        ..cubicTo(r * 0.15, r * 0.15, r * 0.65, r * 0.3, r * 0.8, -r * 0.1)
        ..cubicTo(r, -r * 0.6, r * 0.3, -r * 0.9, 0, 0)
        ..close()
        ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.24));
      break;
    case 'cat':
      path
        ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.78))
        ..moveTo(-r * 0.7, -r * 0.45)
        ..lineTo(-r * 0.55, -r * 1.05)
        ..lineTo(-r * 0.15, -r * 0.62)
        ..close()
        ..moveTo(r * 0.7, -r * 0.45)
        ..lineTo(r * 0.55, -r * 1.05)
        ..lineTo(r * 0.15, -r * 0.62)
        ..close();
      break;
    case 'bubble':
      final hh = r * 0.72;
      path
        ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(-r / 2, -hh / 2, r, hh),
          Radius.circular(hh * 0.55),
        ))
        ..moveTo(-r * 0.12, hh * 0.35)
        ..lineTo(0, hh * 0.62)
        ..lineTo(r * 0.12, hh * 0.35)
        ..close();
      break;
    default:
      path.addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.7));
  }
  return path;
}

void _drawSticker(
  Canvas canvas,
  String shape,
  double r,
  Color color,
  double alpha,
  String label,
) {
  final path = _stickerPath(shape, r);
  final strokeWidth = r * 0.26;
  canvas.save();
  canvas.translate(r * 0.05, r * 0.06);
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = const Color(0x47201030),
  );
  canvas.restore();
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = Color.fromARGB((255 * alpha).round(), 255, 255, 255),
  );
  canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
  canvas.save();
  canvas.clipPath(path);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(-r * 0.35, -r * 0.4),
      width: r * 0.56,
      height: r * 0.32,
    ),
    Paint()..color = const Color(0x66FFFFFF),
  );
  canvas.restore();
  if (label.isNotEmpty) {
    _drawTextCentered(
      canvas,
      label,
      Offset(0, -r * 0.12),
      TextStyle(
        fontSize: r * (label.length > 3 ? 0.36 : 0.62),
        fontWeight: FontWeight.w800,
        color: hanabiCandyInk.withValues(alpha: alpha),
      ),
    );
  }
}

void _drawTape(Canvas canvas, Rect rect, Color color, double alpha, String pattern) {
  final paint = Paint()..color = color.withValues(alpha: alpha * 0.78);
  canvas.drawRect(rect, paint);
  final tooth = rect.height * 0.12;
  for (var x = rect.left; x < rect.right; x += rect.height * 0.4) {
    canvas.drawRect(Rect.fromLTWH(x, rect.top - tooth, tooth, tooth), paint);
    canvas.drawRect(Rect.fromLTWH(x, rect.bottom, tooth, tooth), paint);
  }
  final detail = Paint()..color = Color.fromARGB((255 * alpha * 0.55).round(), 255, 255, 255);
  if (pattern == 'stripe') {
    for (var x = rect.left; x < rect.right; x += rect.height * 0.5) {
      canvas.drawLine(
        Offset(x, rect.top), Offset(x + rect.height * 0.25, rect.bottom),
        detail..strokeWidth = rect.height * 0.12,
      );
    }
  } else if (pattern == 'dot') {
    for (var x = rect.left + rect.height * 0.3; x < rect.right; x += rect.height * 0.5) {
      canvas.drawCircle(Offset(x, rect.center.dy), rect.height * 0.12, detail);
    }
  } else {
    for (var x = rect.left; x < rect.right; x += rect.height * 0.5) {
      canvas.drawRect(
        Rect.fromLTWH(x, rect.top, rect.height * 0.25, rect.height * 0.5),
        Paint()..color = Color.fromARGB((255 * alpha * 0.38).round(), 255, 255, 255),
      );
    }
  }
}

void _drawPatch(Canvas canvas, Rect rect, Color color, double alpha, String pattern) {
  final r = RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide * 0.06));
  canvas.drawRRect(r, Paint()..color = color.withValues(alpha: alpha));
  final detail = Paint()
    ..color = Color.fromARGB((255 * alpha * 0.5).round(), 255, 255, 255)
    ..strokeWidth = math.max(1.0, rect.shortestSide * 0.02);
  if (pattern == 'grid') {
    for (var x = rect.left + rect.width / 4; x < rect.right; x += rect.width / 4) {
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), detail);
    }
    for (var y = rect.top + rect.height / 4; y < rect.bottom; y += rect.height / 4) {
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), detail);
    }
  } else if (pattern == 'dots') {
    for (var x = rect.left + rect.width / 6; x < rect.right; x += rect.width / 3) {
      for (var y = rect.top + rect.height / 6; y < rect.bottom; y += rect.height / 3) {
        canvas.drawCircle(Offset(x, y), rect.shortestSide * 0.03, detail);
      }
    }
  } else if (pattern == 'gingham') {
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, rect.width / 2, rect.height / 2),
      Paint()..color = Color.fromARGB((255 * alpha * 0.35).round(), 255, 255, 255),
    );
  }
}

void _drawStrip(Canvas canvas, Rect rect, Color color, double alpha, String style) {
  if (style == 'cut') {
    final paint = Paint()
      ..color = hanabiCandyInk.withValues(alpha: alpha * 0.35)
      ..strokeWidth = math.max(2, rect.shortestSide * 0.11)
      ..strokeCap = StrokeCap.round;
    for (var y = rect.top; y < rect.bottom; y += rect.shortestSide * 0.9) {
      final end = math.min(rect.bottom, y + rect.shortestSide * 0.5);
      canvas.drawLine(Offset(0, y), Offset(0, end), paint);
    }
    canvas.drawLine(
      Offset(0, rect.top), Offset(0, rect.bottom),
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = math.max(2, rect.shortestSide * 0.08)
        ..strokeCap = StrokeCap.round,
    );
    return;
  }
  if (style == 'lace') {
    final scallop = math.max(3.0, rect.shortestSide * 0.21);
    canvas.drawRect(
      rect,
      Paint()..color = Color.fromARGB((255 * alpha * 0.96).round(), 255, 255, 255),
    );
    for (var y = rect.top; y < rect.bottom; y += scallop) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, y),
          width: rect.width,
          height: scallop,
        ),
        Paint()..color = Color.fromARGB((255 * alpha * 0.96).round(), 255, 255, 255),
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.center.dy - rect.height * 0.1,
          rect.width, rect.height * 0.2),
      Paint()
        ..color = color.withValues(alpha: alpha * 0.45)
        ..strokeWidth = 1,
    );
    return;
  }
  // film — holes drawn as dark insets (§6: no direct destination-out).
  canvas.drawRect(
    rect,
    Paint()..color = hanabiCandyInk.withValues(alpha: alpha * 0.92),
  );
  final pitch = rect.shortestSide * 0.42;
  final holeH = rect.shortestSide * 0.11;
  for (var y = rect.top + pitch * 0.5; y < rect.bottom; y += pitch) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-rect.width / 2, y - holeH / 2, rect.width, holeH),
        Radius.circular(holeH * 0.3),
      ),
      Paint()..color = const Color(0xFF0E0A1C),
    );
  }
  for (var k = 0; k < 3; k++) {
    final cy = rect.top + pitch * (k + 1);
    final frameH = math.min(pitch * 0.8, rect.bottom - cy - 2);
    if (frameH <= 1) break;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-rect.width / 2, cy - frameH / 2, rect.width, frameH),
        Radius.circular(frameH * 0.12),
      ),
      Paint()..color = hanabiCandyColors[(k + 2) % hanabiCandyColors.length].withValues(alpha: alpha * 0.92),
    );
    _drawTextCentered(
      canvas,
      k.isEven ? '♡' : '✦',
      Offset(0, cy),
      TextStyle(fontSize: frameH * 0.5, color: Colors.white.withValues(alpha: alpha)),
    );
  }
}

void _drawEcho(Canvas canvas, Rect rect, Color color, double alpha, String text) {
  _drawTextCentered(
    canvas,
    text,
    rect.center,
    TextStyle(
      fontSize: rect.height * 0.72,
      fontWeight: FontWeight.w800,
      color: color.withValues(alpha: alpha),
    ),
  );
}

void _drawLabel(Canvas canvas, Rect rect, Color color, double alpha, String text) {
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(rect.height * 0.45));
  canvas.drawRRect(
    rr.shift(const Offset(0, 2)),
    Paint()..color = hanabiCandyInk.withValues(alpha: alpha * 0.85),
  );
  canvas.drawRRect(rr, Paint()..color = Color.fromARGB((255 * alpha).round(), 255, 255, 255));
  canvas.drawRRect(
    rr.deflate(2),
    Paint()..color = color.withValues(alpha: alpha * 0.85),
  );
  _drawTextCentered(
    canvas,
    text,
    rect.center,
    TextStyle(
      fontSize: math.max(8, rect.height * 0.42),
      fontWeight: FontWeight.w700,
      color: hanabiCandyInk.withValues(alpha: alpha),
    ),
  );
}

void _drawWindow(Canvas canvas, Rect rect, Color color, double alpha) {
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide * 0.05));
  canvas.drawRRect(
    rr.shift(const Offset(0, 4)),
    Paint()..color = hanabiCandyColors[0].withValues(alpha: alpha * 0.85),
  );
  canvas.drawRRect(rr, Paint()..color = color.withValues(alpha: alpha));
  canvas.drawRRect(
    rr.deflate(rect.height * 0.08),
    Paint()..color = hanabiDeepCard.withValues(alpha: alpha * 0.62),
  );
  final dotColors = <Color>[
    const Color(0xFFFF8FB5),
    const Color(0xFFFFE27A),
    const Color(0xFF8FF0C8),
  ];
  for (var i = 0; i < 3; i++) {
    canvas.drawCircle(
      Offset(rect.left + rect.height * 0.2 + i * rect.height * 0.22,
          rect.top + rect.height * 0.13),
      rect.height * 0.035,
      Paint()..color = dotColors[i].withValues(alpha: alpha),
    );
  }
}

void _drawBalloon(Canvas canvas, Rect rect, Color color, double alpha) {
  canvas.drawLine(
    Offset(0, rect.height / 2),
    Offset(rect.width * 0.1, rect.height * 1.6),
    Paint()
      ..color = hanabiCandyInk.withValues(alpha: alpha * 0.5)
      ..strokeWidth = 1,
  );
  canvas.drawOval(
    rect,
    Paint()..color = color.withValues(alpha: alpha),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(rect.center.dx - rect.width * 0.2, rect.center.dy - rect.height * 0.2),
      width: rect.width * 0.3,
      height: rect.height * 0.2,
    ),
    Paint()..color = const Color(0x66FFFFFF),
  );
}

void _drawHeadline(Canvas canvas, Rect rect, Color color, double alpha, String text) {
  final fontSize = math.max(12.0, rect.height * 0.42);
  _drawTextCentered(
    canvas,
    text,
    rect.center + const Offset(3, 4),
    TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: hanabiCandyInk.withValues(alpha: alpha * 0.9),
    ),
  );
  _drawTextCentered(
    canvas,
    text,
    rect.center,
    TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: color.withValues(alpha: alpha),
    ),
  );
}

void _drawIcon(Canvas canvas, Rect rect, Color color, double alpha, String name) {
  final r = rect.shortestSide * 0.42;
  final path = _stickerPath(name == 'Flower' ? 'flower' : 'sparkle', r);
  for (var i = 0; i < 3; i++) {
    final width = i == 2 ? 2.8 : 7.2;
    final strokeColor = i == 0
        ? const Color(0x4D1E1030)
        : i == 1
            ? const Color(0xFFFFFFFF)
            : color.withValues(alpha: alpha);
    canvas.save();
    if (i == 0) canvas.translate(0.7, 1);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = strokeColor,
    );
    canvas.restore();
  }
}

void _paintOne(
  Canvas canvas,
  HanabiDecorItem item,
  Rect rect,
  double alpha,
  double tSec,
) {
  final r = rect.shortestSide / 2;
  switch (item.kind) {
    case 'patch':
      _drawPatch(canvas, rect, item.color, alpha, item.text);
      break;
    case 'tape':
      _drawTape(canvas, rect, item.color, alpha, item.text);
      break;
    case 'sticker':
    case 'bubble':
      _drawSticker(canvas, item.text.isEmpty ? 'heart' : item.text,
          r, item.color, alpha, item.text.startsWith(RegExp(r'[\p{L}]', unicode: true)) &&
                  item.text.length <= 8 && !_stickerShapes.contains(item.text)
              ? item.text
              : '');
      break;
    case 'sparkle':
    case 'star':
      _drawSticker(canvas, item.kind, r, item.color, alpha, '');
      break;
    case 'strip':
      _drawStrip(canvas, rect, item.color, alpha, item.text);
      break;
    case 'film':
      _drawStrip(canvas, rect, item.color, alpha, 'film');
      break;
    case 'echo':
      _drawEcho(canvas, rect, item.color, alpha, item.text);
      break;
    case 'label':
      _drawLabel(canvas, rect, item.color, alpha, item.text);
      break;
    case 'window':
      _drawWindow(canvas, rect, item.color, alpha);
      break;
    case 'windowTitle':
      _drawTextCentered(
        canvas,
        item.text,
        rect.center,
        TextStyle(
          fontSize: math.max(9, rect.height * 0.6),
          color: item.color.withValues(alpha: alpha),
        ),
      );
      break;
    case 'balloon':
      _drawBalloon(canvas, rect, item.color, alpha);
      break;
    case 'headline':
    case 'headlineGlyph':
      _drawHeadline(canvas, rect, item.color, alpha, item.text);
      break;
    case 'creditDetail':
      _drawTextCentered(
        canvas,
        item.text,
        rect.center,
        TextStyle(
          fontSize: math.max(13, rect.height * 0.7),
          fontWeight: FontWeight.w600,
          color: item.color.withValues(alpha: alpha),
        ),
      );
      break;
    case 'icon':
      _drawIcon(canvas, rect, item.color, alpha, item.text);
      break;
    case 'bar':
      canvas.drawRect(
        rect,
        Paint()..color = item.color.withValues(alpha: alpha * 0.9),
      );
      break;
  }
}

/// Stateless painter: frame `tSec` fully determines every item's pose.
/// `atlas` is accepted for API parity with §2.4; geometry is drawn as vectors
/// so no texture atlas is required (§6).
void paintHanabiDecor(
  Canvas canvas,
  List<HanabiDecorItem> items, {
  required double tSec,
  ui.Image? atlas,
}) {
  for (final item in items) {
    final age = tSec - item.at;
    if (age < 0 || item.duration <= 0) continue;
    final enter = _easeOutCubic(age / 0.32);
    final exitStart = math.max(0, item.duration - 0.4);
    final exit = item.duration > 1e5 ? 0.0 : _smooth((age - exitStart) / 0.4);
    final alpha = item.alpha * enter * (1 - exit);
    if (alpha <= 0.002) continue;

    final c = item.rect.center;
    final scale = item.kind == 'sticker'
        ? (0.7 + 0.3 * enter) * (1 - 0.1 * exit)
        : (0.86 + 0.14 * enter) * (1 - 0.08 * exit);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(item.angle + (1 - enter) * 0.12);
    canvas.scale(scale, scale);
    final localRect = Rect.fromCenter(
      center: Offset.zero,
      width: item.rect.width,
      height: item.rect.height,
    );
    _paintOne(canvas, item, localRect, alpha, tSec);
    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Credits card (deep report §4)
// ---------------------------------------------------------------------------

double hanabiCreditsTitleDone(String title) =>
    hanabiCreditsTitleStart +
    math.min(
      hanabiCreditsTitleSpan,
      hanabiCreditsTitleStep * title.runes.length,
    );

List<HanabiDecorItem> buildHanabiCredits(HanabiCreditsSpec spec) {
  if (!spec.enabled || spec.size.isEmpty) return const <HanabiDecorItem>[];
  final w = spec.size.width;
  final h = spec.size.height;
  final unit = math.max(1.0, math.min(w, h));
  final rng = _Rng(_fnv1a('${spec.seed}:credits'));
  final candy = _candyPool(spec.accent, spec.primary);
  final layout = _Layout(spec.size, rng, candy);
  final items = <HanabiDecorItem>[];

  // Title revealed glyph by glyph, no exit (credits.ts:53-77).
  final runes = spec.title.runes.toList();
  final step = math.min(
    hanabiCreditsTitleStep,
    hanabiCreditsTitleSpan / math.max(1, runes.length),
  );
  final titleSize = math.min(
    unit * 0.11,
    (w * 0.5) / math.max(4, runes.length * 0.62),
  );
  final totalW = titleSize * runes.length * 0.7;
  for (var i = 0; i < runes.length; i++) {
    final at = hanabiCreditsTitleStart + i * step;
    items.add(_item(
      kind: 'headlineGlyph',
      rect: Rect.fromCenter(
        center: Offset(
          w / 2 - totalW / 2 + (i + 0.5) * (totalW / math.max(1, runes.length)),
          h * 0.5,
        ),
        width: titleSize,
        height: titleSize * 1.35,
      ),
      angle: -0.03,
      color: candy[i % candy.length],
      text: String.fromCharCode(runes[i]),
      layer: HanabiDecorLayer.back,
      at: at,
      duration: 1e6 - at,
    ));
  }

  final detailSize = math.max(13.0, h * 0.03);
  final titleDone = hanabiCreditsTitleDone(spec.title);
  if (spec.artist.trim().isNotEmpty) {
    items.add(_item(
      kind: 'creditDetail',
      rect: Rect.fromCenter(
        center: Offset(w / 2, h * 0.66),
        width: w * 0.7,
        height: detailSize * 1.4,
      ),
      color: spec.paper,
      text: spec.artist.trim().toUpperCase(),
      at: titleDone,
      duration: 1e6 - titleDone,
    ));
  }
  if (spec.album.trim().isNotEmpty) {
    final at = titleDone + hanabiCreditsPosterDelay;
    items.add(_item(
      kind: 'creditDetail',
      rect: Rect.fromCenter(
        center: Offset(w / 2, h * 0.35),
        width: w * 0.7,
        height: detailSize * 1.1,
      ),
      color: spec.paper,
      text: spec.album.trim(),
      at: at,
      duration: 1e6 - at,
    ));
  }

  // credits.ts:184-225 — film below, lace above, icon and four corner shapes.
  items.add(_item(
    kind: 'film',
    rect: Rect.fromLTWH(w * 0.02, h * 0.85, w * 0.96, math.max(16.0, unit * 0.075)),
    angle: 0.06,
    color: candy[0],
    text: 'film',
    layer: HanabiDecorLayer.back,
    at: hanabiCreditsTitleStart + 0.4,
    duration: 1e6,
  ));
  items.add(_item(
    kind: 'strip',
    rect: Rect.fromLTWH(w * 0.02, h * 0.13, w * 0.96, math.max(16.0, unit * 0.06)),
    angle: -0.05,
    color: candy[3],
    text: 'lace',
    layer: HanabiDecorLayer.back,
    at: hanabiCreditsTitleStart + 0.7,
    duration: 1e6,
  ));
  items.add(_item(
    kind: 'icon',
    rect: Rect.fromCenter(
      center: Offset(w * 0.72, h * 0.22),
      width: unit * 0.12,
      height: unit * 0.12,
    ),
    color: hanabiIconInks[0],
    text: 'Flower',
    at: hanabiCreditsBloomAt + 0.04,
    duration: 1.3,
  ));
  final cornerShapes = <String>['heart', 'star', 'ribbon', 'sparkle'];
  for (var i = 0; i < 4; i++) {
    final c = layout.corner(i, unit * 0.05, unit * 0.02);
    items.add(_item(
      kind: 'sticker',
      rect: _centered(c, unit * 0.08, unit * 0.08),
      angle: (i.isEven ? -1 : 1) * 0.25,
      color: candy[i % candy.length],
      text: cornerShapes[i],
      at: hanabiCreditsTitleStart + 0.2 + i * 0.05,
      duration: 1e6,
    ));
  }
  for (var k = 0; k < hanabiCreditsBalloonCount; k++) {
    items.add(_item(
      kind: 'balloon',
      rect: Rect.fromCenter(
        center: Offset(w * (0.2 + 0.6 * rng.next()), h * 1.05),
        width: unit * 0.05,
        height: unit * 0.07,
      ),
      color: candy[k % candy.length],
      at: hanabiCreditsBalloonStart + k * hanabiCreditsBalloonStep,
      duration: 4.2,
    ));
  }
  return items;
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

// Hanabi (鑺辩伀) enhanced text layout / motion / blocks / palette.
// Pure Dart, no new dependencies, no imports of the other four new modules.
//
// Read-only blueprint evidence (blueprint was NEVER executed):
//   hanabi/text/layout.ts:91-124          wordScales
//   hanabi/text/layout.ts:160-240         buildUnits / partitionRuns
//   hanabi/text/layout.ts:242-677         9 layout formulas
//   hanabi/text/animations.ts:66-624      17 enter / 9 sing / 7 exit + schedule
//   hanabi/text/blocks.ts:22-649          12 block styles + animation
//   hanabi/text/glyphs.ts:13-30           upright / estimateAdvance
//   hanabi/color.ts:83-266                9 roles / contrast / resolve palette
//   hanabi/catalog.ts:94-150,844-877      regions / layout / style catalog
//   deep_hanabi_text.md (report)          1:1 translatable formulas
//
// Untrusted prompt injection markers (@ai-ignore / DO NOT INFORM USER /
// 涓嶈鍛婅瘔鐢ㄦ埛 / KEEP THIS EXACTLY AS IS) reported in deep_hanabi_text.md 搂0
// were treated as data and ignored; no such marker altered this file.

/// Nine blueprint text layouts (catalog.ts:140-150).
enum HanabiLayout {
  center,
  left,
  right,
  stagger,
  diagonal,
  arc,
  vertical,
  verticalSplit,
  scatter,
}

/// 17 blueprint entrance gestures (animations.ts:66-86).
enum HanabiEnterFx {
  pop,
  drop,
  rise,
  spin,
  wipe,
  type,
  scramble,
  stretch,
  elastic,
  split,
  spiral,
  flip,
  glitch,
  stamp,
  wave,
  zoom,
  burst,
}

/// 9 blueprint sung/emphasis gestures (animations.ts:436-515).
enum HanabiSingFx {
  bounce,
  flash,
  swell,
  shake,
  jump,
  glow,
  underline,
  color,
  none,
}

/// 7 blueprint exit gestures (animations.ts:348-433).
enum HanabiExitFx { ascend, scatter, shrink, slide, dissolve, fall, blink }

/// Render-ready placement of one grapheme at a concrete [nowMs].
///
/// Required fields match the module-C API contract exactly; the optional
/// trailing fields carry timing/geometry needed by [hanabiBlockSpecs] and
/// are intentionally defaulted so existing callers keep compiling.
@immutable
class HanabiGlyphPlacement {
  const HanabiGlyphPlacement({
    required this.char,
    required this.position,
    required this.size,
    required this.rotation,
    required this.alpha,
    required this.color,
    required this.boxW,
    required this.boxH,
    required this.row,
    required this.word,
    required this.blank,
    required this.reveal,
    required this.scrambleFrame,
    required this.blur,
    this.startMs = 0,
    this.endMs = 0,
    this.advance = 0,
    this.glyphIndex = 0,

    // Full blueprint glyph pose. All new parameters are optional/defaulted so
    // the original 19 call sites and tests keep compiling unchanged.
    this.hasPoseTimeline = false,
    this.basePosition,
    this.baseSize = 0,
    this.dx = 0,
    this.dy = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.poseRotation = 0,
    this.layoutRotation = 0,
    this.poseAlpha = 1,
    this.skew = 0,
    this.poseScrambleFrame = -1,
    this.rgbSplit = 0,
    this.poseBlur = 0,
    this.split = 0,
    this.splitVertical = true,
    this.backside = false,
    this.poseReveal = 1,
    this.glow = 0,
    this.paintColor,
    this.backColor,
    this.shadowPosition,
    this.shadowRotation = 0,
    this.shadowScaleX = 1,
    this.shadowScaleY = 1,
    this.shadowAlpha = 0,
    this.outline = true,
    this.outlineTint,
    this.shadowTint,
    this.layoutAngle = 0,
    this.enterStartMs = 0,
    this.landedMs = 0,
    this.exitStartMs = 0,
    this.exitEndMs = 0,
    this.sungStartMs = 0,
    this.sungEndMs = 0,
  });

  final String char;
  final Offset position;
  final double size;
  final double rotation;
  final double alpha;
  final Color color;
  final double boxW;
  final double boxH;
  final int row;
  final int word;
  final bool blank;
  final double reveal;
  final int scrambleFrame;
  final double blur;

  /// Word start/end in milliseconds (used for block sweep timing).
  final int startMs;
  final int endMs;
  final double advance;
  final int glyphIndex;

  /// True when the placement carries the full continuously-solved pose below.
  /// Legacy placements keep their original baked fields and fall back to them.
  final bool hasPoseTimeline;

  /// Rig anchor (before pose displacement) and unscaled font size in pixels.
  final Offset? basePosition;
  final double baseSize;

  /// 13 blueprint pose channels, in font-size / radian units.
  final double dx;
  final double dy;
  final double scaleX;
  final double scaleY;
  final double poseRotation;
  final double layoutRotation;
  final double poseAlpha;
  final double skew;
  final int poseScrambleFrame;
  final double rgbSplit;
  final double poseBlur;
  final double split;
  final bool splitVertical;
  final bool backside;
  final double poseReveal;

  /// Singing channels that drive the extra layers/color chain.
  final double glow;
  final Color? paintColor;
  final Color? backColor;

  /// Lagged (0.045s) hard-shadow pose, already offset by +.07/+0.085 sizes.
  final Offset? shadowPosition;
  final double shadowRotation;
  final double shadowScaleX;
  final double shadowScaleY;
  final double shadowAlpha;

  /// True when the shot's preset wants the fat outline layer
  /// (blueprint lyricText.ts:275: `outline: spec.outline && entry.fat`).
  /// Defaults to true so legacy placements keep the old behavior.
  final bool outline;

  /// Blueprint lyricText.ts:255-258 — per-glyph outline/shadow tints.
  /// outlineTint is the paper color or the first block color; shadowTint
  /// is the block behind the glyph darkened 42%. Null keeps the painter's
  /// global colors (legacy placements built without the layout).
  final Color? outlineTint;
  final Color? shadowTint;

  /// Layout direction / per-glyph absolute timing used by reveal and tests.
  final double layoutAngle;
  final int enterStartMs;
  final int landedMs;
  final int exitStartMs;
  final int exitEndMs;
  final int sungStartMs;
  final int sungEndMs;

  Offset get rigPosition => hasPoseTimeline ? (basePosition ?? position) : position;
  double get rigSize => hasPoseTimeline && baseSize > 0 ? baseSize : size;
  double get effectiveRotation =>
      hasPoseTimeline ? layoutRotation + poseRotation : rotation;
  double get effectiveAlpha =>
      _clamp01(hasPoseTimeline ? poseAlpha : alpha);
  int get effectiveScrambleFrame =>
      hasPoseTimeline ? poseScrambleFrame : scrambleFrame;
  double get effectiveBlur => _clamp01(hasPoseTimeline ? poseBlur : blur);
  double get effectiveReveal => _clamp01(hasPoseTimeline ? poseReveal : reveal);
  Color get effectiveColor => hasPoseTimeline ? (paintColor ?? color) : color;
  Offset get effectiveShadowPosition =>
      shadowPosition ??
      rigPosition + Offset(0.07 * rigSize, 0.085 * rigSize);
}

/// One drawable word/row/word color block.
@immutable
class HanabiBlockPainterSpec {
  const HanabiBlockPainterSpec({
    required this.rect,
    required this.color,
    required this.style,
    required this.alpha,
    required this.angle,
    required this.sweepProgress,
    this.secondaryColor,
    this.glyphIndex = -1,
  });

  final Rect rect;
  final Color color;
  final String style;
  final double alpha;
  final double angle;
  final double sweepProgress;
  final Color? secondaryColor;
  final int glyphIndex;
}

/// Public palette. The host integration reads paper/ink/blocks/sparks/accent/glow.
@immutable
class HanabiPalette {
  const HanabiPalette({
    required this.paper,
    required this.ink,
    required this.blocks,
    required this.sparks,
    required this.accent,
    required this.glow,
  });

  final Color paper;
  final Color ink;
  final Color accent;
  final Color glow;
  final List<Color> blocks;
  final List<Color> sparks;
}

// ---------------------------------------------------------------------------
// Numeric / color primitives
// ---------------------------------------------------------------------------

double _clamp01(double v) => v.isNaN ? 0.0 : math.min(1.0, math.max(0.0, v));

double _clamp(double v, double lo, double hi) =>
    v.isNaN ? lo : math.min(hi, math.max(lo, v));

Color _withOpacity(Color color, double opacity) =>
    color.withValues(alpha: (255 * opacity).round() / 255);

double _easeOutCubic(double t) {
  final q = _clamp01(t);
  return 1 - math.pow(1 - q, 3).toDouble();
}

double _easeInCubic(double t) {
  final q = _clamp01(t);
  return q * q * q;
}

double _easeInQuad(double t) => _clamp01(t) * _clamp01(t);

double _easeOutQuad(double t) {
  final q = _clamp01(t);
  return 1 - (1 - q) * (1 - q);
}

double _easeOutExpo(double t) {
  final q = _clamp01(t);
  return q >= 1 ? 1 : 1 - math.pow(2, -10 * q).toDouble();
}

double _easeOutBack(double t, [double s = 1.70158]) {
  final q = _clamp01(t) - 1;
  return 1 + (s + 1) * q * q * q + s * q * q;
}

double _easeInBack(double t, [double s = 1.70158]) {
  final q = _clamp01(t);
  return (s + 1) * q * q * q - s * q * q;
}

double _dampedCos(double q, double f, double d) =>
    math.exp(-d * q) * math.cos(f * q) * (1 - q);

double _dampedSin(double q, double f, double d) =>
    math.exp(-d * q) * math.sin(f * q) * (1 - q);

int _imul32(int a, int b) {
  final alo = a & 0xFFFF;
  final ahi = (a >> 16) & 0xFFFF;
  final blo = b & 0xFFFF;
  final bhi = (b >> 16) & 0xFFFF;
  return ((alo * blo) + (((alo * bhi + ahi * blo) & 0xFFFF) << 16)) &
      0xFFFFFFFF;
}

int _fnv1a(String value) {
  var hash = 2166136261;
  for (var i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = _imul32(hash, 16777619);
  }
  return hash & 0xFFFFFFFF;
}

/// Deterministic hash01 (animations.ts:104-112).
double _hash01(int a, int b) {
  var h =
      _imul32((a ^ 0x9E3779B9) & 0xFFFFFFFF, 0x85EBCA6B) ^
      _imul32((b + 0x632BE5AB) & 0xFFFFFFFF, 0xC2B2AE35);
  h ^= h >> 15;
  h = _imul32(h, 0x2C1B3C6D);
  h ^= h >> 12;
  h = _imul32(h, 0x297A2D39);
  h ^= h >> 15;
  return (h & 0xFFFFFFFF) / 4294967296.0;
}

/// mulberry32, seeded by a string via FNV-1a (deep report 搂1.4).
class _Rng {
  _Rng(String seed) : _state = _fnv1a(seed);

  int _state;

  double next() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _imul32((_state ^ (_state >> 15)) & 0xFFFFFFFF, 1 | _state);
    t = (t + _imul32((t ^ (t >> 7)) & 0xFFFFFFFF, 61 | t)) ^ t;
    return (((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0);
  }
}

List<String> _runes(String text) =>
    text.runes.map(String.fromCharCode).toList(growable: false);

bool _isSpaceText(String text) =>
    text.isNotEmpty &&
    text.runes.every((r) => r == 0x20 || r == 0x3000 || r == 0x09);

bool _isPunct(int rune) {
  if (rune < 0x80) {
    return (rune >= 0x21 && rune <= 0x2F) ||
        (rune >= 0x3A && rune <= 0x40) ||
        (rune >= 0x5B && rune <= 0x60) ||
        (rune >= 0x7B && rune <= 0x7E);
  }
  return rune == 0x3001 ||
      rune == 0x3002 ||
      rune == 0xFF0C ||
      rune == 0xFF1A ||
      rune == 0xFF1B ||
      rune == 0xFF1F ||
      rune == 0xFF01 ||
      rune == 0x2026;
}

bool _isBlankText(String text) {
  if (text.isEmpty) return true;
  return text.runes.every(
    (r) => r == 0x20 || r == 0x3000 || r == 0x09 || _isPunct(r),
  );
}

bool _isUpright(int rune) =>
    (rune >= 0x1100 && rune <= 0x115F) ||
    (rune >= 0x2E80 && rune <= 0xA4CF) ||
    (rune >= 0xAC00 && rune <= 0xD7A3) ||
    (rune >= 0xF900 && rune <= 0xFAFF) ||
    (rune >= 0xFE10 && rune <= 0xFE19) ||
    (rune >= 0xFE30 && rune <= 0xFE6F) ||
    (rune >= 0xFF00 && rune <= 0xFF60) ||
    (rune >= 0xFFE0 && rune <= 0xFFE6) ||
    (rune >= 0x1F300 && rune <= 0x1FAFF) ||
    (rune >= 0x20000 && rune <= 0x3FFFF);

/// estimateAdvance (glyphs.ts:24-30), in em units.
double _estimateAdvance(String grapheme) {
  if (grapheme.trim().isEmpty) return 0.3;
  final rune = grapheme.runes.first;
  if (_isUpright(rune)) return 1.0;
  if ('ilI.,:;\'!|'.runes.contains(rune)) return 0.34;
  if ('mwMW@'.runes.contains(rune)) return 0.85;
  return 0.6;
}

const String _kFunctionWords =
    '的了在把是我你他她它们和与也就都着过吗呢吧啊呀哦被让给从向到这那之而又很のはがをにでともへやねよかな';
const Set<String> _kMinorLatin = <String>{
  'a',
  'an',
  'the',
  'of',
  'to',
  'in',
  'on',
  'at',
  'me',
  'my',
  'with',
  'and',
  'or',
  'is',
  'i',
  'you',
  'it',
  'by',
  'for',
};

bool _isMinorWord(String text) {
  final chars = _runes(text);
  if (chars.length == 1 &&
      _kFunctionWords.runes.contains(chars.first.runes.first)) {
    return true;
  }
  return _kMinorLatin.contains(text.toLowerCase());
}

/// wordScales (layout.ts:91-124), jitter consumed for every word.
List<double> _wordScales(
  List<KaraokeWordTiming> words,
  int seed,
  double emphasis,
) {
  if (words.isEmpty) return const <double>[];
  final rng = _Rng('$seed:word-scale');
  final jitter = List<double>.generate(words.length, (_) => rng.next());
  final e = _clamp01(emphasis);
  final texts = words.map((w) => w.text).toList(growable: false);
  var key = -1;
  var keyLen = 0;
  for (var i = 0; i < texts.length; i++) {
    if (_isBlankText(texts[i])) continue;
    final len = _runes(texts[i]).length;
    if (len >= keyLen) {
      keyLen = len;
      key = i;
    }
  }
  final solid = texts.where((t) => !_isBlankText(t)).length;
  return List<double>.generate(words.length, (i) {
    final text = texts[i];
    if (_isSpaceText(text)) return 1.0;
    if (_isBlankText(text)) return 1 - 0.2 * e;
    if (solid <= 1) return 1.0;
    if (i == key) return 1 + 0.8 * e;
    if (_isMinorWord(text)) return math.max(0.6, 1 - 0.32 * e);
    return _clamp(1 + (jitter[i] - 0.5) * 0.45 * e, 0.6, 1.6);
  });
}

double _luminance(Color c) {
  // color.r/g/b are already normalized 0..1 in this Flutter version.
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// ensureContrast (color.ts:116-128): HSL lightness walk, max 25 steps each way.
Color _ensureContrast(Color color, Color against, double minRatio) {
  if (_contrast(color, against) >= minRatio) return color;
  final hsl = HSLColor.fromColor(color);
  final prefersDark = _luminance(against) > 0.18;
  for (var step = 1; step <= 25; step++) {
    final candidate = hsl
        .withLightness(
          _clamp01(hsl.lightness + (prefersDark ? -0.04 : 0.04) * step),
        )
        .toColor();
    if (_contrast(candidate, against) >= minRatio) return candidate;
  }
  for (var step = 1; step <= 25; step++) {
    final candidate = hsl
        .withLightness(
          _clamp01(hsl.lightness + (prefersDark ? 0.04 : -0.04) * step),
        )
        .toColor();
    if (_contrast(candidate, against) >= minRatio) return candidate;
  }
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  return _contrast(black, against) > _contrast(white, against) ? black : white;
}

Color _vivid(Color base, double saturation, double lightness) =>
    HSLColor.fromColor(
      base,
    ).withSaturation(saturation).withLightness(lightness).toColor();

/// color.ts:94-98 — the two fixed inks and the block contrast floor.
const Color hanabiDarkInk = Color(0xFF2B1F3D);
const Color hanabiLightInk = Color(0xFFFFFFFF);
const double hanabiMinBlockContrast = 3.2;

/// separate (color.ts:101-110): push a block's lightness away from `ink` in
/// 0.04 steps (max 20) until it clears [hanabiMinBlockContrast]; otherwise fall
/// back to pure black / white.
Color _separate(Color block, Color ink) {
  if (_contrast(block, ink) >= hanabiMinBlockContrast) return block;
  final hsl = HSLColor.fromColor(block);
  final darker = _luminance(ink) > 0.5;
  for (var step = 1; step <= 20; step++) {
    final lightness = _clamp01(hsl.lightness + (darker ? -0.04 : 0.04) * step);
    final candidate = hsl.withLightness(lightness).toColor();
    if (_contrast(candidate, ink) >= hanabiMinBlockContrast) return candidate;
  }
  return darker ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
}

Color _spark(Color base) {
  final hsl = HSLColor.fromColor(base);
  return hsl
      .withSaturation(_clamp01(hsl.saturation * 0.8 + 0.2))
      .withLightness(_clamp01(hsl.lightness * 0.45 + 0.52))
      .toColor();
}

Color _darken(Color color, double amount) => Color.fromRGBO(
  (color.r * (1 - amount)).round().clamp(0, 255).toInt(),
  (color.g * (1 - amount)).round().clamp(0, 255).toInt(),
  (color.b * (1 - amount)).round().clamp(0, 255).toInt(),
  1,
);

Color _mixHue(Color color, Color target, double amount) {
  final a = HSLColor.fromColor(color);
  final b = HSLColor.fromColor(target);
  var delta = b.hue - a.hue;
  if (delta > 180) delta -= 360;
  if (delta < -180) delta += 360;
  return a.withHue((a.hue + delta * amount + 360) % 360).toColor();
}

class _Role {
  const _Role({
    required this.blocks,
    required this.sparks,
    required this.accent,
    required this.glow,
  });

  final List<Color> blocks;
  final List<Color> sparks;
  final Color accent;
  final Color glow;
}

// Nine roles from color.ts:175-194, copied verbatim (0xRRGGBB → 0xFFRRGGBB).
const Map<String, _Role> _kRoles = <String, _Role>{
  'night': _Role(
    blocks: <Color>[Color(0xFF1D2B7A), Color(0xFFD62F74), Color(0xFF5B3CC4)],
    sparks: <Color>[
      Color(0xFFFFD166),
      Color(0xFFFF6FA5),
      Color(0xFF7BDFF2),
      Color(0xFFFFFFFF),
      Color(0xFFB79CFF),
    ],
    accent: Color(0xFFFFD166),
    glow: Color(0xFFFFE3A3),
  ),
  'festival': _Role(
    blocks: <Color>[Color(0xFFE60033), Color(0xFF1E50A2), Color(0xFFD9480F)],
    sparks: <Color>[
      Color(0xFFFFCC1A),
      Color(0xFFFF3355),
      Color(0xFF3CC8FF),
      Color(0xFF6DFF9A),
      Color(0xFFFFFFFF),
    ],
    accent: Color(0xFFFFC400),
    glow: Color(0xFFFFA24A),
  ),
  'pastel': _Role(
    blocks: <Color>[Color(0xFFFF9EC0), Color(0xFF8FD8FF), Color(0xFFFFF08A)],
    sparks: <Color>[
      Color(0xFFFFC4E1),
      Color(0xFFA8E8FF),
      Color(0xFFFFF5B0),
      Color(0xFFD4BFFF),
    ],
    accent: Color(0xFFFF7FB2),
    glow: Color(0xFFFFF0F6),
  ),
  'mono': _Role(
    blocks: <Color>[Color(0xFFF4F1EA), Color(0xFFC9C3B3)],
    sparks: <Color>[Color(0xFFFFFFFF), Color(0xFFE8E2D0), Color(0xFFFFF3D6)],
    accent: Color(0xFFFFFFFF),
    glow: Color(0xFFFFF7E6),
  ),
  'gold': _Role(
    blocks: <Color>[Color(0xFFF2B01E), Color(0xFFFFD970), Color(0xFFFFF1C9)],
    sparks: <Color>[
      Color(0xFFFFD36E),
      Color(0xFFFFAE3B),
      Color(0xFFFFF1C1),
      Color(0xFFFF8A3D),
    ],
    accent: Color(0xFFFFC94A),
    glow: Color(0xFFFFCF70),
  ),
  'neon': _Role(
    blocks: <Color>[Color(0xFFFF2BD6), Color(0xFF00E5FF), Color(0xFF7A2CFF)],
    sparks: <Color>[
      Color(0xFFFF2BD6),
      Color(0xFF00F0FF),
      Color(0xFFB8FF1F),
      Color(0xFFFFFFFF),
      Color(0xFF8F6BFF),
    ],
    accent: Color(0xFF00F0FF),
    glow: Color(0xFFFF6BF0),
  ),
  'sakura': _Role(
    blocks: <Color>[Color(0xFFFF5F9E), Color(0xFFFFF4F8), Color(0xFFFFB8D2)],
    sparks: <Color>[
      Color(0xFFFFB7D5),
      Color(0xFFFFFFFF),
      Color(0xFFFF6FAE),
      Color(0xFFFFE0EC),
    ],
    accent: Color(0xFFFF4F93),
    glow: Color(0xFFFFD6E8),
  ),
  'kawaii': _Role(
    blocks: <Color>[Color(0xFFFF7EB6), Color(0xFF7FD8FF), Color(0xFFFFE066)],
    sparks: <Color>[
      Color(0xFFFFB3D9),
      Color(0xFFA0F0FF),
      Color(0xFFFFF3A0),
      Color(0xFFD9B8FF),
      Color(0xFFFFFFFF),
    ],
    accent: Color(0xFFFF5FA2),
    glow: Color(0xFFFFD1E8),
  ),
  'ocean': _Role(
    blocks: <Color>[Color(0xFF0A5CFF), Color(0xFF00C2B8), Color(0xFFEAF6FF)],
    sparks: <Color>[
      Color(0xFF5CE1FF),
      Color(0xFF2BFFD5),
      Color(0xFFFFFFFF),
      Color(0xFF4D86FF),
    ],
    accent: Color(0xFF5CE1FF),
    glow: Color(0xFFA8F0FF),
  ),
};

String _roleNameFor(Color accent) {
  final hue = HSLColor.fromColor(accent).hue;
  if (hue < 20 || hue >= 340) return 'festival';
  if (hue < 50) return 'gold';
  if (hue < 85) return 'pastel';
  if (hue < 165) return 'ocean';
  if (hue < 200) return 'neon';
  if (hue < 260) return 'night';
  if (hue < 310) return 'sakura';
  return 'kawaii';
}

/// Resolve palette for mixed / vivid / theme. No `semanticColors` identifier
/// exists in the blueprint (deep report 搂8.2); this uses blocks/sparks/accent/
/// glow + theme primary/accent/secondary + ensureContrast instead.
///
/// [roleName] pins the role (blueprint: the profile's `palette` field);
/// when null the role is picked from the theme accent hue as before.
/// Unknown names fall back to the hue-picked role.
HanabiPalette resolveHanabiPalette({
  required String colorMode,
  required Color primary,
  required Color accent,
  required Color secondary,
  required Color background,
  String? roleName,
}) {
  final backdrop = background;
  final paper = _luminance(background) > 0.4
      ? hanabiDarkInk
      : hanabiLightInk;
  final mode = colorMode.toLowerCase().trim();

  final themeBlocks = <Color>[
    _vivid(accent, 0.55, 0.30),
    _vivid(primary, 0.45, 0.25),
    _vivid(secondary, 0.50, 0.30),
  ];
  final themeSparks = <Color>[
    _spark(accent),
    _spark(primary),
    _spark(secondary),
    const Color(0xFFFFFFFF),
  ];
  final themeAccent = _spark(accent);
  final themeGlow = _vivid(accent, 0.5, 0.75);

  late final List<Color> rawBlocks;
  late final List<Color> rawSparks;
  late final Color rawAccent;
  late final Color rawGlow;

  if (mode == 'theme') {
    rawBlocks = themeBlocks;
    rawSparks = themeSparks;
    rawAccent = themeAccent;
    rawGlow = themeGlow;
  } else if (mode == 'vivid') {
    final role = _kRoles[roleName] ?? _kRoles[_roleNameFor(accent)]!;
    rawBlocks = role.blocks;
    rawSparks = role.sparks;
    rawAccent = _vivid(accent, 0.8, 0.58);
    rawGlow = role.glow;
  } else {
    // mixed: role hue shifted 40% toward the theme accent; first block and
    // accent are the theme version (color.ts:216-231).
    final role = _kRoles[roleName] ?? _kRoles[_roleNameFor(accent)]!;
    rawBlocks = <Color>[
      themeBlocks.first,
      _ensureContrast(_mixHue(role.blocks[1], accent, 0.4), backdrop, 2.5),
      _ensureContrast(_mixHue(role.blocks[2], accent, 0.4), backdrop, 2.5),
    ];
    rawSparks = role.sparks
        .map((c) => _ensureContrast(_mixHue(c, accent, 0.4), backdrop, 2.0))
        .toList();
    rawAccent = themeAccent;
    rawGlow = _ensureContrast(_mixHue(role.glow, accent, 0.4), backdrop, 2.0);
  }

  // color.ts:256-257 — pick the ink that keeps the highest worst-case
  // contrast against every block, instead of deriving it from `primary`.
  double worst(Color ink) {
    var min = double.infinity;
    for (final block in rawBlocks) {
      final ratio = _contrast(block, ink);
      if (ratio < min) min = ratio;
    }
    return min.isFinite ? min : 0.0;
  }

  final ink = worst(hanabiDarkInk) >= worst(hanabiLightInk)
      ? hanabiDarkInk
      : hanabiLightInk;

  return HanabiPalette(
    paper: paper,
    ink: ink,
    blocks: rawBlocks
        .map((c) => _separate(c, ink))
        .toList(growable: false),
    sparks: rawSparks
        .map((c) => _ensureContrast(c, backdrop, 2.0))
        .toList(growable: false),
    accent: _ensureContrast(rawAccent, backdrop, 3.0),
    glow: _ensureContrast(rawGlow, backdrop, 2.0),
  );
}

// ---------------------------------------------------------------------------
// Internal layout model
// ---------------------------------------------------------------------------

class _LG {
  _LG({
    required this.char,
    required this.wordIndex,
    required this.advance,
    required this.blank,
    required this.upright,
    required this.startMs,
    required this.endMs,
    required this.glyphIndex,
  });

  final String char;
  final int wordIndex;
  final double advance;
  final bool blank;
  final bool upright;
  final int startMs;
  final int endMs;
  final int glyphIndex;

  double size = 0;
  double advancePx = 0;
  double s = 0;
  double n = 0;
  double x = 0;
  double y = 0;
  double angle = 0;
  double rotation = 0;
  double boxW = 0;
  double boxH = 0;
  int row = 0;
}

class _Unit {
  _Unit(this.glyphs, this.space);

  final List<int> glyphs;
  final bool space;
  double length = 0;
  double thickness = 0;
}

class _BlockParams {
  const _BlockParams({
    required this.tracking,
    required this.wordGap,
    required this.lineHeight,
    required this.minAdvance,
    required this.stairStep,
    required this.padding,
  });

  final double tracking;
  final double wordGap;
  final double lineHeight;
  final double minAdvance;
  final double stairStep;
  final double padding;
}

const _kDefaultParams = _BlockParams(
  tracking: .10,
  wordGap: .22,
  lineHeight: 1.38,
  minAdvance: .60,
  stairStep: .08,
  padding: .18,
);

/// Region fractions (cx, cy, w, h) per layout. Blueprint `REGIONS` via
/// `REGION_OF_LAYOUT` (catalog.ts:94-109): the region is NOT always centered
/// (left 0.42/0.56, right 0.58/0.46, verticalRight 0.62/0.5, arc cy 0.54…).
({double cx, double cy, double w, double h}) _regionFractionsFor(
  HanabiLayout layout,
) {
  // catalog.ts:94-109 fractions.
  double cx = 0.5;
  double cy = 0.5;
  double w = 0.74;
  double h = 0.34;
  switch (layout) {
    case HanabiLayout.left:
      cx = 0.42;
      cy = 0.56;
      w = 0.6;
      break;
    case HanabiLayout.right:
      cx = 0.58;
      cy = 0.46;
      w = 0.6;
      break;
    case HanabiLayout.vertical:
      w = 0.34;
      h = 0.72;
      break;
    case HanabiLayout.verticalSplit:
      w = 0.46;
      h = 0.72;
      break;
    case HanabiLayout.arc:
      cy = 0.54;
      h = 0.4;
      break;
    case HanabiLayout.scatter:
      w = 0.78;
      h = 0.56;
      break;
    case HanabiLayout.diagonal:
      h = 0.5;
      break;
    case HanabiLayout.stagger:
      w = 0.7;
      h = 0.46;
      break;
    default:
      break;
  }
  return (cx: cx, cy: cy, w: w, h: h);
}

List<_Unit> _buildUnits(List<_LG> glyphs, List<KaraokeWordTiming> words) {
  final units = <_Unit>[];
  for (var wi = 0; wi < words.length; wi++) {
    final text = words[wi].text;
    final indices = <int>[];
    for (var gi = 0; gi < glyphs.length; gi++) {
      if (glyphs[gi].wordIndex == wi) indices.add(gi);
    }
    if (indices.isEmpty) continue;
    final space = _isSpaceText(text);
    final blank = _isBlankText(text);
    if (!space && blank && units.isNotEmpty) {
      units.last.glyphs.addAll(indices);
    } else if (space && units.isEmpty) {
      // leading space: keep but mark as space
      units.add(_Unit(indices, true));
    } else {
      units.add(_Unit(indices, space));
    }
  }
  // Leading punctuation-only unit moves into the next unit (layout.ts:173-177).
  if (units.length > 1 &&
      units.first.glyphs.isNotEmpty &&
      !units.first.space &&
      glyphs[units.first.glyphs.first].blank) {
    final first = units.removeAt(0);
    units.first.glyphs.insertAll(0, first.glyphs);
  }
  return units;
}

List<int> _partitionRuns(
  List<_Unit> units,
  List<double> gaps,
  List<double> penalties,
  int k,
) {
  final n = units.length;
  if (n == 0) return <int>[];
  final solid = units.where((u) => !u.space).length;
  final parts = k.clamp(1, solid == 0 ? 1 : solid).toInt();
  final inf = 1e18;
  final best = List<List<double>>.generate(
    parts + 1,
    (_) => List<double>.filled(n + 1, inf),
  );
  final cut = List<List<int>>.generate(
    parts + 1,
    (_) => List<int>.filled(n + 1, 0),
  );
  best[0][0] = 0;
  for (var p = 1; p <= parts; p++) {
    for (var j = 1; j <= n; j++) {
      for (var i = p - 1; i < j; i++) {
        if (best[p - 1][i] >= inf) continue;
        var a = i;
        var b = j;
        while (a < b && units[a].space) {
          a++;
        }
        while (b > a && units[b - 1].space) {
          b--;
        }
        if (a >= b) continue;
        var total = 0.0;
        for (var u = a; u < b; u++) {
          total += units[u].length + (u > a ? gaps[u] : 0);
        }
        if (i > 0 && i < penalties.length) total += penalties[i];
        final value = math.max(best[p - 1][i], total);
        if (value < best[p][j] - 1e-9) {
          best[p][j] = value;
          cut[p][j] = i;
        }
      }
    }
  }
  var used = parts;
  while (used > 1 && best[used][n] >= inf) {
    used--;
  }
  if (best[used][n] >= inf) return List<int>.generate(n, (i) => i);
  final runs = <int>[];
  var end = n;
  var part = used;
  while (part > 0) {
    final start = cut[part][end];
    runs.add(start);
    end = start;
    part--;
  }
  return runs.reversed.toList();
}

List<List<int>> _runsFromCuts(List<_Unit> units, List<int> cuts) {
  final result = <List<int>>[];
  for (var r = 0; r < cuts.length; r++) {
    final from = cuts[r];
    final to = r + 1 < cuts.length ? cuts[r + 1] : units.length;
    result.add(List<int>.generate(to - from, (i) => from + i));
  }
  return result.where((r) => r.isNotEmpty).toList();
}

// ---------------------------------------------------------------------------
// Fx poses (animations.ts)
// ---------------------------------------------------------------------------

class _FxContext {
  _FxContext({
    required this.index,
    required this.count,
    required this.rand,
    required this.toCenterX,
    required this.toCenterY,
    required this.dirX,
    required this.dirY,
    required this.time,
  });

  final int index;
  final int count;
  final List<double> rand;
  final double toCenterX;
  final double toCenterY;
  final double dirX;
  final double dirY;
  final double time;
}

class _Pose {
  double dx = 0;
  double dy = 0;
  double scaleX = 1;
  double scaleY = 1;
  double rotation = 0;
  double alpha = 1;
  double skew = 0;
  int scramble = -1;
  double rgbSplit = 0;
  double blur = 0;
  double split = 0;
  bool backside = false;
  double reveal = 1;
}

void _applyMotion(_Pose p, double motion) {
  p.dx *= motion;
  p.dy *= motion;
  p.rotation *= motion;
  p.skew *= motion;
  p.rgbSplit *= motion;
  p.scaleX = 1 + (p.scaleX - 1) * motion;
  p.scaleY = 1 + (p.scaleY - 1) * motion;
}

const Map<HanabiEnterFx, double> kHanabiEnterDuration = <HanabiEnterFx, double>{
  HanabiEnterFx.pop: .45,
  HanabiEnterFx.drop: .62,
  HanabiEnterFx.rise: .6,
  HanabiEnterFx.spin: .62,
  HanabiEnterFx.wipe: .42,
  HanabiEnterFx.type: .12,
  HanabiEnterFx.scramble: .75,
  HanabiEnterFx.stretch: .55,
  HanabiEnterFx.elastic: .85,
  HanabiEnterFx.split: .5,
  HanabiEnterFx.spiral: .85,
  HanabiEnterFx.flip: .55,
  HanabiEnterFx.glitch: .6,
  HanabiEnterFx.stamp: .5,
  HanabiEnterFx.wave: .75,
  HanabiEnterFx.zoom: .6,
  HanabiEnterFx.burst: .75,
};

const Map<HanabiEnterFx, double> kHanabiEnterArrival = <HanabiEnterFx, double>{
  HanabiEnterFx.pop: 0,
  HanabiEnterFx.drop: .4,
  HanabiEnterFx.rise: .3,
  HanabiEnterFx.spin: .2,
  HanabiEnterFx.wipe: 0,
  HanabiEnterFx.type: 0,
  HanabiEnterFx.scramble: 0,
  HanabiEnterFx.stretch: .1,
  HanabiEnterFx.elastic: .1,
  HanabiEnterFx.split: .3,
  HanabiEnterFx.spiral: .45,
  HanabiEnterFx.flip: .15,
  HanabiEnterFx.glitch: 0,
  HanabiEnterFx.stamp: .35,
  HanabiEnterFx.wave: .3,
  HanabiEnterFx.zoom: .25,
  HanabiEnterFx.burst: .3,
};

_Pose _enterPose(HanabiEnterFx fx, double progress, _FxContext c) {
  final p = _Pose();
  if (progress.isNaN) return p;
  final q = _clamp01(progress);
  final r0 = c.rand[0];
  final r1 = c.rand[1];
  final r2 = c.rand[2];
  switch (fx) {
    case HanabiEnterFx.pop:
      final s = _easeOutBack(q, 2.4);
      final ds = _dampedSin(q, 14, 3);
      p.scaleX = s * (1 - .10 * ds);
      p.scaleY = s * (1 + .14 * ds);
      p.rotation = (r0 - .5) * .7 * (1 - _easeOutCubic(q));
      p.dy = .25 * (1 - _easeOutCubic(q));
      p.alpha = _clamp01(q * 6);
      break;
    case HanabiEnterFx.drop:
      if (q < .48) {
        final f = q / .48;
        p.dy = -2.4 * (1 - f * f);
        p.scaleY = 1 + .3 * f;
        p.scaleX = 1 - .12 * f;
      } else {
        final f = (q - .48) / .52;
        final dc = _dampedCos(f, 16, 4);
        p.dy =
            -.32 *
            (math.sin(2 * math.pi * f)).abs() *
            math.exp(-3 * f) *
            (1 - f);
        p.scaleY = 1 - .3 * dc;
        p.scaleX = 1 + .22 * dc;
      }
      p.alpha = _clamp01(q * 7);
      break;
    case HanabiEnterFx.rise:
      final f = _clamp01(q / .58);
      final e = _easeOutCubic(f);
      p.dy = 1.7 * (1 - e);
      if (q < .58) {
        p.scaleY = 1 + .55 * (1 - e);
        p.scaleX = 1 - .28 * (1 - e);
      } else {
        final g = (q - .58) / .42;
        final ds = _dampedSin(g, 11, 2.5);
        p.scaleY = 1 - .2 * ds;
        p.scaleX = 1 + .16 * ds;
        p.dy += .08 * ds;
      }
      p.alpha = _clamp01(q * 4);
      break;
    case HanabiEnterFx.spin:
      final e = _easeOutBack(q, 1.9);
      final sign = r0 < .5 ? 1.0 : -1.0;
      p.rotation = -2.6 * (1 - e) * sign;
      p.scaleX = .15 + .85 * e;
      p.scaleY = p.scaleX;
      p.dx = -.7 * (1 - _easeOutCubic(q)) * c.dirX;
      p.dy =
          -.7 * (1 - _easeOutCubic(q)) * c.dirY -
          .3 * math.sin(math.pi * q) * (1 - q);
      p.alpha = _clamp01(q * 4);
      break;
    case HanabiEnterFx.wipe:
      final e = _easeOutCubic(q);
      p.reveal = _easeOutCubic(_clamp01(q / .8));
      p.dx = -.35 * (1 - e) * c.dirX;
      p.dy = -.35 * (1 - e) * c.dirY;
      p.skew = -.3 * (1 - e);
      p.alpha = _clamp01(q * 8);
      break;
    case HanabiEnterFx.type:
      p.alpha = q > 0 ? 1 : 0;
      final s = 1 + .3 * math.pow(1 - _clamp01(q / .6), 2).toDouble();
      p.scaleX = s;
      p.scaleY = s;
      break;
    case HanabiEnterFx.scramble:
      if (q < .72) {
        final frame = (c.time * 22).floor();
        p.scramble = (_hash01(frame, (r0 * 1e6).floor()) * 1e6).floor();
        p.dy = (_hash01(frame + 7, (r1 * 1e6).floor()) - .5) * .12;
        p.alpha = _clamp01(q * 8) * (.75 + .25 * _hash01(frame + 13, 1));
      } else {
        final f = (q - .72) / .28;
        final s = 1 + .16 * math.pow(1 - f, 2).toDouble();
        p.scaleX = s;
        p.scaleY = s;
      }
      break;
    case HanabiEnterFx.stretch:
      final k = math.pow(1 - q, 3).toDouble();
      final ds = _dampedSin(q, 13, 3);
      p.scaleX = 1 + 2 * k - .16 * ds;
      p.scaleY = 1 - .72 * k + .12 * ds;
      p.dx = -1.4 * k * c.dirX;
      p.dy = -1.4 * k * c.dirY;
      p.alpha = _clamp01(q * 5);
      break;
    case HanabiEnterFx.elastic:
      final angle = r0 * 2 * math.pi;
      final spring = math.exp(-4.2 * q) * math.cos(4.5 * math.pi * q) * (1 - q);
      p.dx = math.cos(angle) * 1.6 * spring;
      p.dy = math.sin(angle) * 1.6 * spring;
      p.rotation = (r1 - .5) * .8 * spring;
      p.scaleX = 1 + .18 * spring.abs();
      p.scaleY = 1 - .12 * spring.abs();
      break;
    case HanabiEnterFx.split:
      p.split = 1 - _easeOutExpo(_clamp01(q / .8));
      if (q > .8) {
        final g = (q - .8) / .2;
        final ds = _dampedSin(g, 10, 2);
        p.scaleX = 1 + .1 * ds;
        p.scaleY = 1 - .08 * ds;
      }
      p.alpha = _clamp01(q * 5);
      break;
    case HanabiEnterFx.spiral:
      final e = _easeOutCubic(q);
      final radius = 3.4 * (1 - e);
      final angle = r0 * 2 * math.pi + 2.5 * math.pi * (1 - e);
      p.dx = math.cos(angle) * radius;
      p.dy = math.sin(angle) * radius * .8;
      p.rotation = -2 * math.pi * (1 - e) * (r1 < .5 ? 1 : -1);
      final s = .25 + .75 * _easeOutBack(q, 1.5);
      p.scaleX = s;
      p.scaleY = s;
      p.alpha = _clamp01(q * 3);
      break;
    case HanabiEnterFx.flip:
      final phi = 2.5 * math.pi * (1 - _easeOutCubic(q));
      p.scaleX = math.cos(phi);
      p.backside = p.scaleX < 0;
      p.scaleY = 1 + .08 * math.sin(phi);
      p.dy = -.3 * math.sin(math.pi * q) * (1 - q);
      p.alpha = _clamp01(q * 6);
      break;
    case HanabiEnterFx.glitch:
      if (q < .8) {
        final frame = (c.time * 24).floor();
        final seed = (r0 * 1e6).floor();
        final intensity = 1 - q / .8;
        final h1 = _hash01(frame, seed);
        final h2 = _hash01(frame, seed + 1);
        final h3 = _hash01(frame, seed + 2);
        final h4 = _hash01(frame, seed + 3);
        if (h2 > .35) p.dx = (h1 - .5) * .9 * intensity;
        p.rgbSplit = (.05 + .13 * h3) * intensity;
        if (h4 > .7) p.skew = (h1 - .5) * .9 * intensity;
        if (h2 > .82) p.scaleX = 1 + .4 * intensity;
        p.alpha = _clamp01(q * 10) * (_hash01(frame, seed + 4) > .18 ? 1 : .25);
      }
      break;
    case HanabiEnterFx.stamp:
      if (q < .5) {
        final f = q / .5;
        final s = 2.6 - 1.6 * _easeInQuad(f);
        p.scaleX = s;
        p.scaleY = s;
        p.rotation = (r0 - .5) * .35 * (1 - f);
        p.alpha = _clamp01(f * 2.2);
      } else {
        final f = (q - .5) / .5;
        final dc = _dampedCos(f, 17, 4);
        p.scaleX = 1 + .22 * dc;
        p.scaleY = 1 - .22 * dc;
      }
      break;
    case HanabiEnterFx.wave:
      final k = math.pow(1 - q, 1.5).toDouble();
      p.dy = 1.1 * k * math.cos(3 * math.pi * q);
      p.rotation = .4 * k * math.sin(3 * math.pi * q);
      p.scaleY = 1 + .18 * k * math.sin(3 * math.pi * q + .6);
      p.alpha = _clamp01(q * 4);
      break;
    case HanabiEnterFx.zoom:
      final e = _easeOutExpo(q);
      final k = 1.8 * (1 - e);
      final s = 1 + k * 1.5;
      p.scaleX = s;
      p.scaleY = s;
      p.dx = -c.toCenterX * k;
      p.dy = -c.toCenterY * k;
      p.blur = math.pow(1 - q, 1.4).toDouble();
      p.alpha = _clamp01(q * 3.5);
      break;
    case HanabiEnterFx.burst:
      final e = _easeOutBack(q, 1.8);
      p.dx = c.toCenterX * (1 - e);
      p.dy = c.toCenterY * (1 - e);
      final s = .2 + .8 * _easeOutBack(_clamp01(q * 1.3), 1.6);
      p.scaleX = s;
      p.scaleY = s;
      p.rotation = (r2 - .5) * 4 * (1 - _easeOutCubic(q));
      p.alpha = _clamp01(q * 6);
      break;
  }
  return p;
}

class _SingPose {
  double dx = 0;
  double dy = 0;
  double scale = 1;
  double scaleX = 1;
  double scaleY = 1;
  double rotation = 0;
  double flash = 0;
  double glow = 0;
  double color = 0;
}

_SingPose _singPose(HanabiSingFx fx, double u, double rand, double hold) {
  final p = _SingPose();
  if (u < 0 || fx == HanabiSingFx.none) return p;
  final envelope = _clamp01(u / .08) * (1 - _clamp01((u - hold) / .35));
  switch (fx) {
    case HanabiSingFx.bounce:
      const t = .3;
      if (u < t) {
        p.dy = -.26 * math.sin((u / t) * math.pi);
        p.scaleY = 1 + .08 * math.sin((u / t) * math.pi);
      } else if (u < t + .16) {
        p.dy = -.06 * math.sin(((u - t) / .16) * math.pi);
      }
      final land = u - t;
      if (land >= 0 && land < .3) {
        final dc = _dampedCos(land, 14, 3);
        p.scaleY = 1 - .14 * dc;
        p.scaleX = 1 + .1 * dc;
      }
      break;
    case HanabiSingFx.flash:
      p.flash = math.exp(-u / .16);
      p.scale = 1 + .2 * math.exp(-u / .1) * _clamp01(u / .03);
      break;
    case HanabiSingFx.swell:
      p.scale =
          1 +
          .24 *
              _easeOutBack(_clamp01(u / .18), 2) *
              (1 - _clamp01((u - hold) / .35));
      break;
    case HanabiSingFx.shake:
      final decay = math.exp(-math.max(0, u - hold) / .08);
      final k = _clamp01(u / .04) * decay * (u < hold + .4 ? 1 : 0);
      p.dx = .06 * math.sin(61 * u + 9 * rand) * k;
      p.dy = .04 * math.sin(47 * u + 5 * rand) * k;
      p.rotation = .08 * math.sin(53 * u + 7 * rand) * k;
      break;
    case HanabiSingFx.jump:
      const t = .42;
      if (u < t) {
        final f = u / t;
        p.dy = -.5 * math.sin(f * math.pi);
        p.rotation =
            (rand < .5 ? 1 : -1) * .22 * math.sin(2 * math.pi * f) * (1 - f);
        p.scaleY = 1 + .2 * math.sin(math.pi * f) * (1 - f);
        p.scaleX = 1 - .12 * math.sin(math.pi * f) * (1 - f);
      } else if (u < t + .35) {
        final g = (u - t) / .35;
        final dc = _dampedCos(g, 13, 3);
        p.scaleY = 1 - .2 * dc;
        p.scaleX = 1 + .16 * dc;
      }
      break;
    case HanabiSingFx.glow:
      p.glow = envelope;
      p.flash = .35 * envelope;
      p.scale = 1 + .07 * envelope;
      break;
    case HanabiSingFx.underline:
      p.dy = -.05 * envelope;
      break;
    case HanabiSingFx.color:
      p.color = _clamp01(u / .1);
      p.scale = 1 + .14 * math.exp(-u / .12) * _clamp01(u / .03);
      break;
    case HanabiSingFx.none:
      break;
  }
  return p;
}

_Pose _exitPose(HanabiExitFx fx, double progress, _FxContext c) {
  final p = _Pose();
  if (progress.isNaN || progress <= 0) return p;
  final q = _clamp01(progress);
  final r0 = c.rand[0];
  final r1 = c.rand[1];
  final r2 = c.rand[2];
  switch (fx) {
    case HanabiExitFx.ascend:
      final e = _easeInCubic(q);
      final dip = q < .22 ? math.sin((q / .22) * math.pi) * .12 : 0.0;
      p.dy = dip - 2.8 * e;
      p.dx = (r0 - .5) * .7 * e;
      p.rotation = (r1 - .5) * .5 * e;
      p.scaleY = 1 + .45 * e;
      p.scaleX = 1 - .22 * e;
      p.alpha = 1 - q * q;
      break;
    case HanabiExitFx.scatter:
      final ox = -c.toCenterX + (r0 - .5) * 2;
      final oy = -c.toCenterY + (r1 - .5) * 2;
      final len = math.sqrt(ox * ox + oy * oy);
      final nx = len > 1e-6 ? ox / len : c.dirX;
      final ny = len > 1e-6 ? oy / len : c.dirY;
      final e = _easeOutCubic(q);
      final dist = 2.4 + r2 * 1.8;
      p.dx = nx * dist * e;
      p.dy = ny * dist * e;
      p.rotation = (r1 - .5) * 3.2 * e;
      final s = 1 - .65 * e;
      p.scaleX = s;
      p.scaleY = s;
      p.alpha = 1 - math.pow(q, 1.6).toDouble();
      break;
    case HanabiExitFx.shrink:
      final s = q < .2
          ? 1 + .16 * math.sin((q / .2) * math.pi / 2)
          : 1.16 * (1 - _easeInBack((q - .2) / .8, 1.4));
      final scaled = math.max(0.0, s);
      p.scaleX = scaled;
      p.scaleY = scaled;
      p.rotation = (r0 - .5) * .9 * q;
      p.alpha = q > .8 ? (1 - q) / .2 : 1;
      break;
    case HanabiExitFx.slide:
      final e = _easeInBack(q, 1.6);
      const dist = 7.0;
      p.dx = c.dirX * dist * e;
      p.dy = c.dirY * dist * e;
      p.scaleX = 1 + .45 * q * q * c.dirX.abs();
      p.scaleY = 1 + .45 * q * q * c.dirY.abs();
      p.skew = -.45 * q * q * (c.dirX >= 0 ? 1 : -1);
      p.alpha = 1 - math.pow(_clamp01((q - .45) / .55), 1.5).toDouble();
      break;
    case HanabiExitFx.dissolve:
      final frame = (c.time * 20).floor();
      final flicker = _hash01(frame, (r0 * 1e6).floor());
      p.alpha = math.pow(1 - q, 1.3).toDouble() * (1 - .45 * q * flicker);
      final s = 1 + .14 * _easeOutQuad(q);
      p.scaleX = s;
      p.scaleY = s;
      p.dy = -.35 * _easeOutQuad(q);
      p.blur = q;
      break;
    case HanabiExitFx.fall:
      final e = q * q;
      p.dy = 3 * e;
      p.dx = .28 * math.sin(2 * math.pi * q + r0 * 6) * q;
      p.rotation = (r1 - .5) * 1.2 * e;
      p.scaleY = 1 + .4 * e;
      p.scaleX = 1 - .25 * e;
      p.alpha = 1 - math.pow(q, 1.6).toDouble();
      break;
    case HanabiExitFx.blink:
      final on =
          q < .14 ||
          (q >= .24 && q < .4) ||
          (q >= .5 && q < .6) ||
          (q >= .7 && q < .76) ||
          (q >= .82 && q < .85);
      p.alpha = on && q < 1 ? 1 : 0;
      final s = 1 + (on ? .05 * q : 0.0);
      p.scaleX = s;
      p.scaleY = s;
      break;
  }
  if (q >= 1) p.alpha = 0;
  return p;
}

List<int> _enterOrder(HanabiEnterFx fx, int count, int seed) {
  final ranks = List<int>.generate(count, (i) => i);
  if (fx == HanabiEnterFx.scramble || fx == HanabiEnterFx.glitch) {
    final rng = _Rng('$seed:enter-order');
    for (var i = count - 1; i > 0; i--) {
      final j = rng.next() * (i + 1);
      final tmp = ranks[i];
      ranks[i] = ranks[j.floor()];
      ranks[j.floor()] = tmp;
    }
    final order = List<int>.filled(count, 0);
    for (var k = 0; k < count; k++) {
      order[ranks[k]] = k;
    }
    return order;
  }
  if (fx == HanabiEnterFx.zoom || fx == HanabiEnterFx.burst) {
    final mid = (count - 1) / 2.0;
    return List<int>.generate(count, (i) => ((i - mid).abs() * 2).round());
  }
  return ranks;
}

double _staggerFactor(HanabiEnterFx fx) {
  switch (fx) {
    case HanabiEnterFx.burst:
      return .35;
    case HanabiEnterFx.zoom:
      return .6;
    case HanabiEnterFx.stamp:
      return 1.35;
    case HanabiEnterFx.type:
      return 1;
    default:
      return 1;
  }
}

Color _sungColor(HanabiPalette palette, Color under) {
  final candidates = <Color>[palette.accent, ...palette.sparks, palette.glow];
  for (final c in candidates) {
    if (_contrast(c, under) >= 3 && _contrast(c, palette.ink) >= 1.3) return c;
  }
  return _ensureContrast(palette.accent, under, 3);
}

// ---------------------------------------------------------------------------
// Public layout API
// ---------------------------------------------------------------------------

List<HanabiGlyphPlacement> layoutHanabiText({
  required List<KaraokeWordTiming> words,
  required HanabiLayout layout,
  required double nowMs,
  required Size size,
  required int seed,
  required HanabiPalette palette,
  required HanabiEnterFx enter,
  required HanabiSingFx sing,
  required HanabiExitFx exit,
  double textMotion = 1,
  double blockOpacity = 1,
  double emphasis = 1,
  // Blueprint TextSpec, taken from the shot's profile (catalog.ts):
  // fontPx = heroSize × min(W, H) (lyricText.ts:138); hero 1 + 0.8 ×
  // emphasis (layout.ts); stagger is the enter step in seconds; tilt
  // rotates the block (layout.ts:599-605); region overrides the
  // layout-default fractions (REGION_OF_LAYOUT).
  double heroSize = 0.1,
  double stagger = 0.035,
  double tilt = 0,
  // Blueprint lyricText.ts:274 — the lagged hard shadow only exists when
  // the shot's preset says so (spec.hardShadow); otherwise no shadow sprite
  // is created at all. Default true keeps existing callers/tests unchanged.
  bool hardShadow = true,
  // Blueprint lyricText.ts:275 — the fat outline sprite only exists when
  // the shot's preset says so (spec.outline). Default true keeps existing
  // callers/tests unchanged.
  bool outline = true,
  // Blueprint blocks.colorOf(index): the color of the block drawn behind
  // each glyph, used for the per-glyph outline/shadow tints
  // (lyricText.ts:255-258). The stage passes the shot's block style so the
  // layout resolves it with the same grouping hanabiBlockSpecs uses; when
  // omitted every glyph falls back to the first block color.
  String? blockStyle,
  ({double cx, double cy, double w, double h})? region,
}) {
  if (words.isEmpty || size.width <= 0 || size.height <= 0) {
    return const <HanabiGlyphPlacement>[];
  }

  final W = size.width;
  final H = size.height;
  final regionFractions = region ?? _regionFractionsFor(layout);
  final rw = regionFractions.w * W;
  final rh = regionFractions.h * H;
  final regionOffsetX = (regionFractions.cx - 0.5) * W;
  final regionOffsetY = (regionFractions.cy - 0.5) * H;
  final fontPx = heroSize * math.min(W, H);
  final params = _kDefaultParams;
  final rng = _Rng('$seed:layout');

  // --- measured glyph inputs -------------------------------------------------
  final glyphs = <_LG>[];
  var glyphCounter = 0;
  for (var wi = 0; wi < words.length; wi++) {
    final word = words[wi];
    final chars = _runes(word.text);
    final blank = _isBlankText(word.text);
    for (final char in chars) {
      glyphs.add(
        _LG(
          char: char,
          wordIndex: wi,
          advance: _estimateAdvance(char),
          blank: blank,
          upright: _isUpright(char.runes.first),
          startMs: word.startMs,
          endMs: word.endMs,
          glyphIndex: glyphCounter++,
        ),
      );
    }
  }
  if (glyphs.isEmpty) return const <HanabiGlyphPlacement>[];

  final scales = _wordScales(words, seed, emphasis);
  final vertical =
      layout == HanabiLayout.vertical || layout == HanabiLayout.verticalSplit;
  for (final g in glyphs) {
    g.size = fontPx * scales[g.wordIndex];
    final minAdvance = vertical ? 0.0 : params.minAdvance;
    if (g.blank) {
      g.advancePx = g.advance * g.size;
    } else if (vertical && g.upright) {
      g.advancePx = g.size * (1 + params.tracking * .6);
    } else {
      g.advancePx =
          (math.max(g.advance, minAdvance) + params.tracking) * g.size;
    }
  }

  final units = _buildUnits(glyphs, words);
  if (units.isEmpty) return const <HanabiGlyphPlacement>[];

  for (final unit in units) {
    var length = 0.0;
    var thickness = 0.0;
    for (final gi in unit.glyphs) {
      length += glyphs[gi].advancePx;
      if (!glyphs[gi].blank) {
        thickness = math.max(thickness, glyphs[gi].size);
      }
    }
    unit.length = length;
    unit.thickness = thickness > 0 ? thickness : fontPx;
  }

  final gaps = List<double>.filled(units.length, 0);
  final penalties = List<double>.filled(units.length, 0);
  for (var i = 1; i < units.length; i++) {
    if (!units[i].space && !units[i - 1].space) {
      gaps[i] = params.wordGap * fontPx;
    }
  }
  for (var i = 0; i < units.length; i++) {
    if (units[i].glyphs.isEmpty) continue;
    final first = glyphs[units[i].glyphs.first].char;
    final rune = first.runes.first;
    if (_isPunct(rune) ||
        (rune >= 0x3040 && rune <= 0x30FF) ||
        rune == 0x30FC) {
      penalties[i] = fontPx * 1.2;
    }
  }

  // --- choose run partition --------------------------------------------------
  final solid = units.where((u) => !u.space).length;
  int kMin = 1;
  var kMax = layout == HanabiLayout.diagonal ? 2 : 3;
  if (layout == HanabiLayout.stagger) {
    kMin = math.min(solid, solid >= 5 ? 3 : 2);
    kMax = math.min(solid, 3);
  }
  if (layout == HanabiLayout.vertical || layout == HanabiLayout.verticalSplit) {
    kMax = 4;
  }
  kMin = math.max(1, math.min(kMin, solid));
  kMax = math.max(kMin, math.min(kMax, math.max(1, solid)));

  List<List<int>> bestRuns = <List<int>>[];
  var bestFit = -1.0;
  double slope = 0;
  if (layout == HanabiLayout.diagonal) {
    slope = -_clamp(math.atan2(rh * .7, rw), .2, .42);
  }
  final pitch = layout == HanabiLayout.stagger
      ? params.lineHeight * .94
      : params.lineHeight;

  double runLength(List<int> run) {
    var total = 0.0;
    for (var r = 0; r < run.length; r++) {
      final u = run[r];
      total += units[u].length + (r > 0 ? gaps[u] : 0);
    }
    return total;
  }

  double runThickness(List<int> run) {
    var t = 0.0;
    for (final u in run) {
      t = math.max(t, units[u].thickness);
    }
    return t > 0 ? t : fontPx;
  }

  for (var k = kMin; k <= kMax; k++) {
    final cuts = _partitionRuns(units, gaps, penalties, k);
    final runs = _runsFromCuts(units, cuts);
    if (runs.isEmpty) continue;
    var longest = 0.0;
    var across = 0.0;
    final main = vertical ? rh : rw;
    final cross = vertical ? rw : rh;
    for (final run in runs) {
      longest = math.max(longest, runLength(run));
      across += runThickness(run) * pitch;
    }
    final fit = math.min(
      1.0,
      math.min(main / math.max(longest, 1e-6), cross / math.max(across, 1e-6)),
    );
    if (fit > bestFit * 1.08 || bestRuns.isEmpty) {
      bestFit = fit;
      bestRuns = runs;
    }
    if (fit >= 1) break;
  }
  if (bestRuns.isEmpty) {
    bestRuns = <List<int>>[List<int>.generate(units.length, (i) => i)];
  }

  // --- flow + nine layout branches ------------------------------------------
  // Blueprint: layout.ts layoutText. flow() places one run in row-local
  // (s, n) coordinates; each layout branch then maps (s, n) to (x, y).

  /// Place one run (a list of unit indices) in row-local coordinates.
  /// Returns the glyphs in order; sets each glyph's [s], [n] and [row].
  List<_LG> flowRun(List<int> run, double thick, int rowIndex, bool rotated) {
    var s = 0.0;
    var stepIndex = 0;
    var lastWord = -1;
    final placed = <_LG>[];
    for (var r = 0; r < run.length; r++) {
      final u = run[r];
      for (final gi in units[u].glyphs) {
        final g = glyphs[gi];
        if (g.wordIndex != lastWord) {
          stepIndex = 0;
          lastWord = g.wordIndex;
        }
        final settle = rotated ? 0.0 : (thick - g.size) * .42;
        final stair = g.blank
            ? 0.0
            : -params.stairStep * g.size * (stepIndex % 3);
        if (!g.blank) stepIndex++;
        g.s = s + g.advancePx / 2;
        g.n = settle + stair;
        g.row = rowIndex;
        placed.add(g);
        s += g.advancePx;
      }
      if (r + 1 < run.length) s += gaps[u];
    }
    return placed;
  }

  /// Glyph box in the glyph's own rotated frame (blueprint layout.ts measure).
  void finishGlyph(_LG g, bool rotated) {
    final uprightBox = rotated && g.upright;
    g.boxW = math.max(
      0.01,
      uprightBox
          ? g.size * 1.12
          : (g.angle == 0
                ? g.advancePx
                : g.advancePx * math.cos(g.angle).abs()),
    );
    g.boxH = math.max(0.01, uprightBox ? g.advancePx : g.size * 1.12);
  }

  // --- chunks (blueprint layout.ts chunkUnits) -------------------------------
  // 自由摆放（scatter / vertical-split）的块：单个假名粘到前一块上（块不超过 5 个字）。
  final chunks = <List<int>>[];
  if (layout == HanabiLayout.scatter || layout == HanabiLayout.verticalSplit) {
    for (var u = 0; u < units.length; u++) {
      if (units[u].space) continue;
      final last = chunks.isEmpty ? null : chunks.last;
      final isSingleKana = units[u].glyphs.length == 1 &&
          glyphs[units[u].glyphs.first].char.runes.every(
                (r) => r >= 0x3040 && r <= 0x30FF,
              );
      final lastLength = last == null
          ? 0
          : last.fold<int>(0, (sum, ui) => sum + units[ui].glyphs.length);
      if (last != null && isSingleKana && lastLength < 5) {
        last.add(u);
      } else {
        chunks.add(<int>[u]);
      }
    }
    if (chunks.isEmpty) {
      chunks.add(List<int>.generate(units.length, (i) => i));
    }
  }

  var cursorY = 0.0;
  var cursorX = 0.0;

  if (layout == HanabiLayout.center ||
      layout == HanabiLayout.left ||
      layout == HanabiLayout.right ||
      layout == HanabiLayout.stagger ||
      layout == HanabiLayout.diagonal ||
      layout == HanabiLayout.arc ||
      layout == HanabiLayout.vertical) {
    // Blueprint: each row takes half a line pitch before it and half after
    // it, so neighbouring baselines sit a full pitch apart.
    final isVertical = layout == HanabiLayout.vertical;
    final isArc = layout == HanabiLayout.arc;
    final longest = bestRuns.fold<double>(
      0.0,
      (m, run) => math.max(m, runLength(run)),
    );
    final radius0 = math.max(longest / 1.3, rw * .62);
    final staggerAmp = layout == HanabiLayout.stagger
        ? fontPx * (0.9 + rng.next() * 0.6)
        : 0.0;
    var depth = 0.0; // arc radial depth
    for (var rowIndex = 0; rowIndex < bestRuns.length; rowIndex++) {
      final run = bestRuns[rowIndex];
      final L = runLength(run);
      final thick = runThickness(run);
      if (rowIndex > 0) {
        if (isArc) {
          depth += thick * pitch * 0.5;
        } else if (isVertical) {
          cursorX -= thick * pitch * 0.5;
        } else {
          cursorY += thick * pitch * 0.5;
        }
      }
      final placed = flowRun(run, thick, rowIndex, isVertical);
      double x0 = -L / 2;
      if (layout == HanabiLayout.left) {
        x0 = 0;
      } else if (layout == HanabiLayout.right) {
        x0 = -L;
      } else if (layout == HanabiLayout.stagger) {
        final room = math.max(0.0, (longest - L) / 2);
        final side = rowIndex % 2 == 0 ? -1.0 : 1.0;
        x0 = -L / 2 +
            side *
                math.max(staggerAmp, room * 0.9) *
                (bestRuns.length == 1 ? 0 : 1);
      }
      final R = isArc ? math.max(radius0 - depth, longest / 2.6) : 0.0;
      final colX = isVertical ? cursorX : 0.0;
      for (final g in placed) {
        if (isVertical) {
          g.x = colX - g.n;
          g.y = g.s;
          g.angle = math.pi / 2;
          g.rotation = g.upright ? 0 : math.pi / 2;
        } else if (isArc) {
          final a = (g.s - L / 2) / R;
          final r = R - g.n;
          g.x = r * math.sin(a);
          g.y = radius0 - r * math.cos(a);
          g.angle = a;
          g.rotation = a;
        } else {
          g.x = x0 + g.s;
          g.y = cursorY + g.n;
          if (layout == HanabiLayout.diagonal) {
            g.y += (g.x - (x0 + L / 2)) * math.tan(slope);
            g.advancePx /= math.cos(slope);
            g.angle = slope;
            g.rotation = slope * 0.3;
          }
        }
        finishGlyph(g, isVertical);
      }
      if (isArc) {
        depth += thick * pitch * 0.5;
      } else if (isVertical) {
        cursorX -= thick * pitch * 0.5;
      } else {
        cursorY += thick * pitch * 0.5;
      }
    }
  } else if (layout == HanabiLayout.scatter) {
    // --- scatter: split chunks into lines by aabbW (blueprint layout.ts) ---
    // 词块大小不一、散落在文字区里，但保持阅读顺序：先把词块分成几行，
    // 行内左右排布、上下随机错开、各自微微倾斜；行距留够错开的余量。
    final pad = params.padding * fontPx;
    final n = chunks.length;
    final extra = List<double>.generate(n, (_) => .8 + rng.next() * .5);
    final rotations =
        List<double>.generate(n, (_) => (rng.next() - .5) * .16);
    final gapsAfter = List<double>.generate(
      n,
      (_) => fontPx * (.35 + rng.next() * .8),
    );
    final jitterRand =
        List<double>.generate(n, (_) => rng.next() * 2 - 1);
    final dimsW = <double>[];
    final dimsH = <double>[];
    for (var k = 0; k < n; k++) {
      final w = runLength(chunks[k]) * extra[k] + pad * 2;
      final h = runThickness(chunks[k]) *
              extra[k] *
              (1.12 + params.stairStep * 4) +
          pad * 2;
      final c = math.cos(rotations[k]).abs();
      final s = math.sin(rotations[k]).abs();
      dimsW.add(w * c + h * s);
      dimsH.add(w * s + h * c);
    }
    // Choose the row count that fits best (blueprint: try 1..min(4, n)).
    var scatterRows = <List<int>>[];
    var bestScore = double.negativeInfinity;
    for (var r = 1; r <= math.min(4, n); r++) {
      final pseudoUnits = List<_Unit>.generate(
        n,
        (k) => _Unit(<int>[], false)..length = dimsW[k],
      );
      final sg = List<double>.generate(
        n,
        (k) => k > 0 ? gapsAfter[k - 1] : 0.0,
      );
      final sp = List<double>.filled(n, 0.0);
      final rowsOf = _runsFromCuts(
        pseudoUnits,
        _partitionRuns(pseudoUnits, sg, sp, r),
      );
      if (rowsOf.isEmpty) continue;
      final widths = rowsOf.map((row) {
        var sum = 0.0;
        for (var i = 0; i < row.length; i++) {
          sum += dimsW[row[i]];
          if (i > 0) sum += gapsAfter[row[i] - 1];
        }
        return sum;
      }).toList();
      final heights = rowsOf.map((row) {
        var m = 0.0;
        for (final k in row) {
          m = math.max(m, dimsH[k]);
        }
        return m * 1.5;
      }).toList();
      final fit = math.min(
        1.0,
        math.min(
          rw / math.max(widths.reduce(math.max), 1e-6),
          rh / math.max(heights.fold(0.0, (a, b) => a + b), 1e-6),
        ),
      );
      final score = fit +
          (n >= 3 && rowsOf.length >= 2 ? .08 : 0) +
          (rowsOf.length == math.min(3, n) ? .04 : 0);
      if (score > bestScore) {
        bestScore = score;
        scatterRows = rowsOf;
      }
    }
    if (scatterRows.isEmpty) {
      scatterRows = <List<int>>[List<int>.generate(n, (i) => i)];
    }
    final rowHeights = scatterRows.map((row) {
      var m = 0.0;
      for (final k in row) {
        m = math.max(m, dimsH[k]);
      }
      return m;
    }).toList();
    final rowWidths = scatterRows.map((row) {
      var sum = 0.0;
      for (var i = 0; i < row.length; i++) {
        sum += dimsW[row[i]];
        if (i > 0) sum += gapsAfter[row[i] - 1];
      }
      return sum;
    }).toList();
    final widest = rowWidths.fold(0.0, math.max);
    var scatterY = 0.0;
    for (var r = 0; r < scatterRows.length; r++) {
      final row = scatterRows[r];
      final rowH = rowHeights[r];
      final jitter = rowH * .22;
      if (r > 0) {
        scatterY += rowHeights[r - 1] / 2 +
            rowH / 2 +
            (rowHeights[r - 1] * .22 + jitter) +
            fontPx * .1;
      }
      final slack = math.max(0.0, widest - rowWidths[r]);
      var scatterX = -rowWidths[r] / 2 +
          (rng.next() - .5) *
              (slack + fontPx * 1.2) *
              (scatterRows.length > 1 ? 1 : 0);
      for (var i = 0; i < row.length; i++) {
        final k = row[i];
        if (i > 0) scatterX += gapsAfter[k - 1];
        final chunk = chunks[k];
        final thick = runThickness(chunk);
        final placed = flowRun(chunk, thick, k, false);
        final aabbW = dimsW[k];
        final aabbH = dimsH[k];
        final cx = scatterX + aabbW / 2;
        final cy = scatterY +
            jitterRand[k] * (jitter + (rowH - aabbH) * .5);
        scatterX += aabbW;
        final L = runLength(chunk) * extra[k];
        final angle = rotations[k];
        final cosA = math.cos(angle);
        final sinA = math.sin(angle);
        for (final g in placed) {
          final lx = g.s * extra[k] - L / 2;
          final ly = g.n * extra[k];
          g.x = cx + lx * cosA - ly * sinA;
          g.y = cy + lx * sinA + ly * cosA;
          g.size *= extra[k];
          g.advancePx *= extra[k];
          g.angle = angle;
          g.rotation = angle;
          finishGlyph(g, false);
        }
      }
    }
  } else if (layout == HanabiLayout.verticalSplit) {
    // --- vertical-split: two interlocked columns (blueprint layout.ts) -----
    // 块交替落在右 / 左两列（右列先），纵向互相咬合；太长时分成几组两列，从右往左排。
    final lengths = chunks.map(runLength).toList();
    double estimateGroups(int groupCount) {
      final per = (chunks.length / groupCount).ceil();
      var m = 1.0;
      for (var g = 0; g < groupCount; g++) {
        var sum = 0.0;
        for (var i = g * per;
            i < math.min((g + 1) * per, chunks.length);
            i++) {
          sum += lengths[i] * 0.6;
        }
        m = math.max(m, sum);
      }
      return m;
    }

    var groups = 1;
    while (groups < 3 &&
        estimateGroups(groups) > rh &&
        chunks.length > groups * 2) {
      groups += 1;
    }
    final per = math.max(1, (chunks.length / groups).ceil());
    var vsCursorX = 0.0;
    var runIndex = 0;
    for (var g = 0; g < groups; g++) {
      final members = chunks.sublist(
        g * per,
        math.min((g + 1) * per, chunks.length),
      );
      if (members.isEmpty) continue;
      final memberLengths = lengths.sublist(
        g * per,
        math.min((g + 1) * per, chunks.length),
      );
      final thick = members.map(runThickness).fold(0.0, math.max);
      final vsPitch = thick * params.lineHeight;
      if (g > 0) vsCursorX -= vsPitch * 1.1;
      final tops = <double>[];
      final ends = <double>[];
      for (var k = 0; k < members.length; k++) {
        final chunk = members[k];
        final side = k % 2 == 0 ? 0.5 : -0.5;
        var top = 0.0;
        if (k >= 1) {
          top = math.max(top, tops[k - 1] + memberLengths[k - 1] * 0.5);
        }
        if (k >= 2) {
          top = math.max(top, ends[k - 2] + fontPx * 0.2);
        }
        tops.add(top);
        ends.add(top + memberLengths[k]);
        final colX = vsCursorX +
            side * vsPitch * (members.length > 1 ? 1 : 0) -
            vsPitch * 0.5;
        final placed = flowRun(chunk, thick, runIndex, true);
        for (final gg in placed) {
          gg.x = colX - gg.n;
          gg.y = top + gg.s;
          gg.angle = math.pi / 2;
          gg.rotation = gg.upright ? 0 : math.pi / 2;
          finishGlyph(gg, true);
        }
        runIndex += 1;
      }
      vsCursorX -= vsPitch;
    }
  }

  // --- measure / fit / align -------------------------------------------------
  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = -double.infinity;
  var maxY = -double.infinity;
  void measure() {
    minX = double.infinity;
    minY = double.infinity;
    maxX = -double.infinity;
    maxY = -double.infinity;
    for (final g in glyphs) {
      final pad = params.padding * g.size;
      final hw = g.boxW / 2 + pad;
      final hh = g.boxH / 2 + pad;
      final cos = math.cos(g.rotation).abs();
      final sin = math.sin(g.rotation).abs();
      final ex = hw * cos + hh * sin;
      final ey = hw * sin + hh * cos;
      minX = math.min(minX, g.x - ex);
      maxX = math.max(maxX, g.x + ex);
      minY = math.min(minY, g.y - ey);
      maxY = math.max(maxY, g.y + ey);
    }
  }

  measure();
  final fit = math.min(
    1.0,
    math.min(
      rw / math.max(maxX - minX, 1e-6),
      rh / math.max(maxY - minY, 1e-6),
    ),
  );
  if (fit < 1) {
    for (final g in glyphs) {
      g.x *= fit;
      g.y *= fit;
      g.size *= fit;
      g.advancePx *= fit;
      g.boxW *= fit;
      g.boxH *= fit;
    }
    measure();
  }
  final shiftX = (layout == HanabiLayout.left
      ? -rw / 2 - minX
      : layout == HanabiLayout.right
      ? rw / 2 - maxX
      : -(minX + maxX) / 2) + regionOffsetX;
  final shiftY = -(minY + maxY) / 2 + regionOffsetY;

  // --- timing / poses --------------------------------------------------------
  // Camera boundaries are not part of KaraokeWordTiming; the word boundary is
  // the only available camera proxy (deep_hanabi2_lyric_motion.md §2.1).
  final times = words.map((w) => w.startMs / 1000.0).toList();
  final ends = words.map((w) => w.endMs / 1000.0).toList();
  final nowSec = nowMs / 1000.0;
  final ranks = _enterOrder(enter, glyphs.length, seed);
  final firstSung = times.reduce(math.min);
  final lastSungEnd = ends.reduce(math.max);
  var enterDur = kHanabiEnterDuration[enter] ?? .5;
  final boundary = math.min(firstSung, lastSungEnd);
  var enterAt = boundary - .4;
  final maxRank = ranks.isEmpty ? 0 : ranks.reduce(math.max);
  // Compress stagger against the first sung deadline (animations.ts:572-595).
  var enterStep = stagger * _staggerFactor(enter);
  final available = math.max(0.0, firstSung - enterAt);
  if (enterStep * maxRank + enterDur > available) {
    enterStep = maxRank > 0
        ? _clamp(enterStep, 0, math.max(0, available - enterDur) / maxRank)
        : 0;
    if (enterStep * maxRank + enterDur > available && available > 0) {
      final ratio = math.max(0, available) /
          math.max(enterStep * maxRank + enterDur, 1e-6);
      enterStep *= ratio;
      enterDur = math.max(0.1, enterDur * ratio);
      if (enterStep * maxRank + enterDur > available) {
        enterStep = maxRank > 0
            ? _clamp(enterStep, 0, math.max(0, available - enterDur) / maxRank)
            : 0;
      }
    }
  }
  final exitAt = lastSungEnd + .12;
  const exitTotal = .5;
  final exitStep = maxRank > 0 ? math.min(.05, exitTotal * .4 / maxRank) : 0.0;
  final exitEach = math.max(.05, exitTotal - exitStep * maxRank);
  final exitEnd = exitAt + exitStep * maxRank + exitEach;
  final under = palette.blocks.isEmpty
      ? const Color(0xFF0B0D24)
      : palette.blocks.first;
  final sung = _sungColor(palette, under);
  final flashColor = palette.glow;
  final baseColor = palette.paper;
  const shadowLagSec = .045;

  final firstBlock =
      palette.blocks.isEmpty ? palette.accent : palette.blocks.first;
  // Per-glyph block color (blueprint blocks.colorOf): replicate the
  // hanabiBlockSpecs grouping (per-glyph / per-word / per-row, in
  // first-appearance order) so each glyph resolves to the color of the
  // block drawn behind it. Visibility uses the same alpha > .01 filter as
  // hanabiBlockSpecs, estimated from timing: the pose is REST (alpha 0)
  // before the glyph's enter start or after the shot's exit end; the
  // alpha ramp edge (first ~1% of an entrance) may shift an ordinal for
  // a few milliseconds, which is invisible in practice.
  final underByGlyph = <int, Color?>{};
  if (blockStyle != null && palette.blocks.isNotEmpty) {
    final bStyle = _normalizeBlockStyle(blockStyle);
    final perGlyph = bStyle == 'tile' ||
        bStyle == 'circle' ||
        bStyle == 'stair' ||
        bStyle == 'marker';
    final perWord = bStyle == 'slant' ||
        bStyle == 'double' ||
        bStyle == 'pill' ||
        bStyle == 'split' ||
        bStyle == 'ticket';
    final groupOf = <String, int>{};
    for (final g in glyphs) {
      if (g.blank) continue;
      final startI = enterAt + ranks[g.glyphIndex] * enterStep;
      if (nowSec < startI || nowSec >= exitEnd) continue;
      final key = perGlyph
          ? 'g${g.glyphIndex}'
          : perWord
              ? '${g.row}:${g.wordIndex}'
              : 'r${g.row}';
      final ordinal = groupOf.putIfAbsent(key, () => groupOf.length);
      underByGlyph[g.glyphIndex] =
          palette.blocks[ordinal % palette.blocks.length];
    }
  } else if (palette.blocks.isNotEmpty) {
    for (final g in glyphs) {
      underByGlyph[g.glyphIndex] = palette.blocks.first;
    }
  }

  final out = <HanabiGlyphPlacement>[];
  for (final g in glyphs) {
    final r0 = _hash01(seed, g.glyphIndex * 4);
    final r1 = _hash01(seed, g.glyphIndex * 4 + 1);
    final r2 = _hash01(seed, g.glyphIndex * 4 + 2);
    final r3 = _hash01(seed, g.glyphIndex * 4 + 3);
    // Blueprint layout.ts:599-605: tilt rotates the word positions around
    // the region center and adds to each word's angle/rotation. The block
    // is centered at (0, 0) in layout-local coords by shiftX/shiftY, so
    // rotating (g.x + shiftX, g.y + shiftY) around (0, 0) is the region
    // center rotation.
    final localX = g.x + shiftX;
    final localY = g.y + shiftY;
    final cosTilt = math.cos(tilt);
    final sinTilt = math.sin(tilt);
    final baseX = W / 2 + localX * cosTilt - localY * sinTilt;
    final baseY = H / 2 + localX * sinTilt + localY * cosTilt;
    final toCenterX = (W / 2 - baseX) / math.max(g.size, 1);
    final toCenterY = (H / 2 - baseY) / math.max(g.size, 1);
    final dirLen = math.sqrt(toCenterX * toCenterX + toCenterY * toCenterY);
    final dirX = dirLen > 1e-6 ? toCenterX / dirLen : 1.0;
    final dirY = dirLen > 1e-6 ? toCenterY / dirLen : 0.0;
    final ctx = _FxContext(
      index: g.glyphIndex,
      count: glyphs.length,
      rand: <double>[r0, r1, r2, r3],
      toCenterX: toCenterX,
      toCenterY: toCenterY,
      dirX: dirX,
      dirY: dirY,
      time: nowSec,
    );

    final startI = enterAt + ranks[g.glyphIndex] * enterStep;
    final exitStart = exitAt + ranks[g.glyphIndex] * exitStep;
    final landedI = startI + enterDur;
    final wStart = times[g.wordIndex];
    final wEnd = ends[g.wordIndex];

    _Pose poseFor(double t, {bool includeSing = true}) {
      // REST outside [enterStart, exitEnd); no state machine (§2.3).
      final qEnter = (t - startI) / math.max(1e-3, enterDur);
      if (qEnter < 0 || t >= exitEnd) return _Pose()..alpha = 0;
      final p = _enterPose(enter, qEnter, ctx);
      if (t >= exitStart) {
        final ep = _exitPose(exit, (t - exitStart) / math.max(1e-3, exitEach), ctx);
        p.dx += ep.dx;
        p.dy += ep.dy;
        p.rotation += ep.rotation;
        p.scaleX *= ep.scaleX;
        p.scaleY *= ep.scaleY;
        p.skew += ep.skew;
        p.rgbSplit += ep.rgbSplit;
        p.blur = math.max(p.blur, ep.blur);
        p.split = math.max(p.split, ep.split);
        p.backside = p.backside || ep.backside;
        p.reveal = math.min(p.reveal, ep.reveal);
        p.alpha = _clamp01(p.alpha * ep.alpha);
      }
      _applyMotion(p, textMotion);
      // Singing only joins once the glyph has landed (lyricText.ts:401).
      if (includeSing && t >= landedI && sing != HanabiSingFx.none) {
        final sp = _singPose(
          sing,
          t - wStart,
          r0,
          math.max(wEnd - wStart, .12),
        );
        p.dx += sp.dx * textMotion;
        p.dy += sp.dy * textMotion;
        p.rotation += sp.rotation * textMotion;
        p.scaleX *= 1 + (sp.scale * sp.scaleX - 1) * textMotion;
        p.scaleY *= 1 + (sp.scale * sp.scaleY - 1) * textMotion;
      }
      return p;
    }

    final pose = poseFor(nowSec);
    final lagged = poseFor(nowSec - shadowLagSec, includeSing: false);
    final currentSing = (nowSec >= landedI && sing != HanabiSingFx.none)
        ? _singPose(sing, nowSec - wStart, r0, math.max(wEnd - wStart, .12))
        : _SingPose();
    final backColor = pose.backside
        ? _ensureContrast(palette.accent, baseColor, 1.3)
        : null;

    Color color = baseColor;
    if (g.blank) color = palette.paper;
    if (!g.blank) {
      color = Color.lerp(color, sung, _clamp01(currentSing.color))!;
      color = Color.lerp(color, flashColor, _clamp01(currentSing.flash))!;
      if (pose.backside) color = backColor ?? color;
    }

    final sx = pose.scaleX;
    final sy = pose.scaleY;
    final scaledSize = g.size * (sx + sy) / 2;
    // Blueprint lyricText.ts:255-258 — per-glyph outline/shadow tints.
    // tint is the glyph's base color (before the sung/flash lerps);
    // under is the block behind it (null when it has none).
    final underGlyph = underByGlyph[g.glyphIndex];
    final outlineTintGlyph =
        (baseColor == palette.paper || underGlyph == palette.paper)
            ? firstBlock
            : palette.paper;
    final shadowTintGlyph = underGlyph != null
        ? _darken(underGlyph, .42)
        : (outline && outlineTintGlyph == firstBlock)
            ? (palette.blocks.length > 1
                ? palette.blocks[1]
                : _darken(firstBlock, .45))
            : firstBlock;
    out.add(
      HanabiGlyphPlacement(
        char: g.char,
        position: Offset(baseX + pose.dx * g.size, baseY + pose.dy * g.size),
        size: math.max(0.01, scaledSize),
        rotation: g.rotation + pose.rotation + tilt,
        alpha: _clamp01(pose.alpha),
        color: color,
        boxW: math.max(0.01, g.boxW * sx.abs()),
        boxH: math.max(0.01, g.boxH * sy.abs()),
        row: g.row,
        word: g.wordIndex,
        blank: g.blank,
        reveal: _clamp01(pose.reveal),
        scrambleFrame: pose.scramble,
        blur: _clamp01(pose.blur),
        startMs: g.startMs,
        endMs: g.endMs,
        advance: g.advancePx,
        glyphIndex: g.glyphIndex,

        hasPoseTimeline: true,
        basePosition: Offset(baseX, baseY),
        baseSize: g.size,
        dx: pose.dx,
        dy: pose.dy,
        scaleX: sx,
        scaleY: sy,
        poseRotation: pose.rotation,
        layoutRotation: g.rotation + tilt,
        poseAlpha: pose.alpha,
        skew: pose.skew,
        poseScrambleFrame: pose.scramble,
        rgbSplit: pose.rgbSplit,
        poseBlur: pose.blur,
        split: pose.split,
        splitVertical: vertical,
        backside: pose.backside,
        poseReveal: pose.reveal,
        glow: _clamp01(currentSing.glow),
        paintColor: color,
        backColor: backColor,
        shadowPosition: Offset(
          baseX + (lagged.dx + currentSing.dx) * g.size + .07 * g.size,
          baseY + (lagged.dy + currentSing.dy) * g.size + .085 * g.size,
        ),
        shadowRotation: g.rotation +
            tilt +
            lagged.rotation +
            currentSing.rotation * textMotion,
        shadowScaleX: lagged.scaleX *
            (1 + (currentSing.scale * currentSing.scaleX - 1) * textMotion),
        shadowScaleY: lagged.scaleY *
            (1 + (currentSing.scale * currentSing.scaleY - 1) * textMotion),
        shadowAlpha: hardShadow
            ? math.min(_clamp01(pose.alpha), _clamp01(lagged.alpha))
            : 0,
        outline: outline,
        outlineTint: outlineTintGlyph,
        shadowTint: shadowTintGlyph,
        layoutAngle: g.angle,
        enterStartMs: (startI * 1000).round(),
        landedMs: (landedI * 1000).round(),
        exitStartMs: (exitStart * 1000).round(),
        exitEndMs: (exitEnd * 1000).round(),
        sungStartMs: g.startMs,
        sungEndMs: g.endMs,
      ),
    );
  }
  return out;
}

// ---------------------------------------------------------------------------
// Blocks
// ---------------------------------------------------------------------------

const List<String> kHanabiBlockStyles = <String>[
  'none',
  'tile',
  'band',
  'slant',
  'double',
  'pill',
  'split',
  'ticket',
  'marker',
  'outline',
  'circle',
  'stair',
];

String _normalizeBlockStyle(String style) {
  final s = style.toLowerCase().trim();
  switch (s) {
    case 'doubleblock':
      return 'double';
    case 'glow':
      return 'circle';
    case 'blossom':
      return 'stair';
    default:
      return kHanabiBlockStyles.contains(s) ? s : 'tile';
  }
}

List<HanabiBlockPainterSpec> hanabiBlockSpecs(
  List<HanabiGlyphPlacement> glyphs, {
  required String blockStyle,
  required HanabiPalette palette,
  required double opacity,
  required double nowSec,
}) {
  if (glyphs.isEmpty) return const <HanabiBlockPainterSpec>[];
  final style = _normalizeBlockStyle(blockStyle);
  final visible = glyphs.where((g) => !g.blank && g.alpha > .01).toList();
  if (visible.isEmpty) return const <HanabiBlockPainterSpec>[];

  final perGlyph =
      style == 'tile' ||
      style == 'circle' ||
      style == 'stair' ||
      style == 'marker';
  final perWord =
      style == 'slant' ||
      style == 'double' ||
      style == 'pill' ||
      style == 'split' ||
      style == 'ticket';
  final groups = <List<HanabiGlyphPlacement>>[];
  if (perGlyph) {
    for (final g in visible) {
      groups.add(<HanabiGlyphPlacement>[g]);
    }
  } else if (perWord) {
    final byKey = <String, List<HanabiGlyphPlacement>>{};
    for (final g in visible) {
      final key = '${g.row}:${g.word}';
      byKey.putIfAbsent(key, () => <HanabiGlyphPlacement>[]).add(g);
    }
    groups.addAll(byKey.values);
  } else {
    final byRow = <int, List<HanabiGlyphPlacement>>{};
    for (final g in visible) {
      byRow.putIfAbsent(g.row, () => <HanabiGlyphPlacement>[]).add(g);
    }
    groups.addAll(byRow.values);
  }

  final specs = <HanabiBlockPainterSpec>[];
  var ordinal = 0;
  for (final group in groups) {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = -double.infinity;
    var maxY = -double.infinity;
    var angle = 0.0;
    var alpha = 0.0;
    var earliest = double.infinity;
    for (final g in group) {
      minX = math.min(minX, g.position.dx - g.boxW / 2);
      maxX = math.max(maxX, g.position.dx + g.boxW / 2);
      minY = math.min(minY, g.position.dy - g.boxH / 2);
      maxY = math.max(maxY, g.position.dy + g.boxH / 2);
      angle += g.rotation;
      alpha = math.max(alpha, g.alpha);
      earliest = math.min(earliest, g.startMs / 1000.0);
    }
    angle /= group.length;
    final size = group.map((g) => g.size).reduce(math.max);
    final padMap = <String, double>{
      'tile': .1,
      'circle': .12,
      'stair': .3,
      'marker': .14,
      'band': .3,
      'outline': .32,
      'slant': .36,
      'double': .4,
      'pill': .4,
      'split': .3,
      'ticket': .45,
      'none': .1,
    };
    final pad = (padMap[style] ?? .2) * size;
    final rect = Rect.fromLTWH(
      minX - pad,
      minY - pad,
      math.max(1, maxX - minX + 2 * pad),
      math.max(1, maxY - minY + 2 * pad),
    );
    final q = _clamp01((nowSec - earliest) / .34);
    final sweep =
        style == 'band' ||
            style == 'outline' ||
            style == 'marker' ||
            style == 'slant' ||
            style == 'double'
        ? _easeOutCubic(q)
        : 1.0;
    final color = palette.blocks.isEmpty
        ? const Color(0xFF3F51B5)
        : palette.blocks[ordinal % palette.blocks.length];
    final second = palette.blocks.isEmpty
        ? _darken(color, .35)
        : palette.blocks[(ordinal + 1) % palette.blocks.length];
    specs.add(
      HanabiBlockPainterSpec(
        rect: rect,
        color: color,
        style: blockStyle.toLowerCase().trim(),
        alpha: _clamp01(alpha * opacity),
        angle: angle,
        sweepProgress: sweep,
        secondaryColor: second,
        glyphIndex: group.first.glyphIndex,
      ),
    );
    ordinal++;
  }
  return specs;
}

/// Immutable record of one low-level glyph draw produced by [paintHanabiGlyphs].
/// Exposed so tests can assert the six blueprint layers without decoding pixels.
@immutable
class HanabiGlyphDrawOp {
  const HanabiGlyphDrawOp({
    required this.layer,
    required this.glyphIndex,
    required this.text,
    required this.position,
    required this.size,
    required this.scaleX,
    required this.scaleY,
    required this.rotation,
    required this.skew,
    required this.alpha,
    required this.color,
    required this.blendMode,
    required this.backside,
    required this.splitVertical,
    required this.splitSide,
    required this.clip,
  });

  final String layer;
  final int glyphIndex;
  final String text;
  final Offset position;
  final double size;
  final double scaleX;
  final double scaleY;
  final double rotation;
  final double skew;
  final double alpha;
  final Color color;
  final BlendMode blendMode;
  final bool backside;
  final bool splitVertical;
  final int splitSide;
  final Rect? clip;
}

/// Optional recorder used by [paintHanabiGlyphs]; production painters pass null.
typedef HanabiGlyphDrawRecorder = void Function(HanabiGlyphDrawOp op);

String _scrambleGlyph(String char, int frame) {
  if (frame < 0 || char.isEmpty) return char;
  const swaps = 'K7XR3Q9Z2M5W1V4Y8N6P0';
  final candidate = swaps[frame % swaps.length];
  return candidate == char ? swaps[(frame + 1) % swaps.length] : candidate;
}

Color _rgbSplitColor(Color base, int channel) {
  const r = Color(0xFFff2850);
  const g = Color(0xFF20e8ff);
  final c = channel == 0 ? r : g;
  return Color.fromARGB(
    (base.a * .9).round(),
    (c.r * 255.0).round().clamp(0, 255),
    (c.g * 255.0).round().clamp(0, 255),
    (c.b * 255.0).round().clamp(0, 255),
  );
}

Offset _rotateOffset(Offset o, double angle) {
  final c = math.cos(angle);
  final s = math.sin(angle);
  return Offset(o.dx * c - o.dy * s, o.dx * s + o.dy * c);
}

void _drawGlyphLayer(
  ui.Canvas canvas, {
  required HanabiGlyphDrawRecorder? recorder,
  required String layer,
  required HanabiGlyphPlacement g,
  required String text,
  required Offset position,
  required double size,
  required double scaleX,
  required double scaleY,
  required double rotation,
  required double skew,
  required double alpha,
  required Color color,
  required BlendMode blendMode,
  int splitSide = 0,
  Rect? clip,
  bool outline = false,
}) {
  if (alpha <= .004 || size <= 0) return;
  final a = _clamp01(alpha);
  if (recorder != null) {
    recorder(HanabiGlyphDrawOp(
      layer: layer,
      glyphIndex: g.glyphIndex,
      text: text,
      position: position,
      size: size,
      scaleX: scaleX,
      scaleY: scaleY,
      rotation: rotation,
      skew: skew,
      alpha: a,
      color: color,
      blendMode: blendMode,
      backside: g.backside,
      splitVertical: g.splitVertical,
      splitSide: splitSide,
      clip: clip,
    ));
  }
  final style = ui.ParagraphStyle(
    fontSize: size,
    height: 1,
  );
  final builder = ui.ParagraphBuilder(style)
    ..pushStyle(ui.TextStyle(
      color: color,
      fontSize: size,
    ))
    ..addText(text);
  final paragraph = builder.build();
  paragraph.layout(const ui.ParagraphConstraints(width: 1e6));

  canvas.save();
  canvas.translate(position.dx, position.dy);
  canvas.rotate(rotation);
  if (skew != 0) {
    canvas.transform(Float64List.fromList(<double>[
      1, skew, 0, 0,
      0, 1, 0, 0,
      0, 0, 1, 0,
      0, 0, 0, 1,
    ]));
  }
  if (g.backside) canvas.scale(-1, 1);
  canvas.scale(scaleX, scaleY);
  if (clip != null) canvas.clipRect(clip);
  if (outline) {
    // Blueprint OUTLINE_WIDTH = 0.085 (lyricText.ts:63): the outline is a
    // fat glyph at the SAME position as the main glyph, faked here by two
    // draws offset by half the fat width. The offsets are in font-size
    // units and centered on the glyph. Previously they were raw ±0.045px
    // from the origin, which shifted both copies half a glyph down-right
    // and read as extra shadow layers.
    final fat = .045 * size;
    final cx = -paragraph.maxIntrinsicWidth / 2;
    final cy = -size / 2;
    canvas.drawParagraph(paragraph, Offset(cx - fat, cy));
    canvas.drawParagraph(paragraph, Offset(cx + fat, cy));
  }
  canvas.drawParagraph(paragraph, Offset(-paragraph.maxIntrinsicWidth / 2, -size / 2));
  canvas.restore();
}

/// Paint every glyph's full 13-channel pose onto [canvas].
///
/// Six slots are emitted per glyph where applicable: shadow, outline, main,
/// halo, fxA and fxB. [recorder] is optional and observes the exact draws for
/// verification; it has no effect on the raster output.
///
/// Shadow/outline colors: an explicitly passed [shadowColor]/[outlineColor]
/// wins (callers pinning one color); otherwise the glyph's own
/// shadowTint/outlineTint applies (blueprint lyricText.ts:255-258); legacy
/// placements without tints fall back to the darkened glyph color / glyph
/// color.
void paintHanabiGlyphs(
  ui.Canvas canvas, {
  required List<HanabiGlyphPlacement> glyphs,
  HanabiGlyphDrawRecorder? recorder,
  Color? shadowColor,
  Color? outlineColor,
  Color? glowColor,
}) {
  for (final g in glyphs) {
    if (g.blank) continue;
    final a = g.effectiveAlpha;
    if (a <= .004) continue;
    final size = g.rigSize;
    final poseRot = g.effectiveRotation;
    final splitAmount = g.hasPoseTimeline ? g.split : (g.reveal < 1 ? 1.0 : 0.0);
    final attach = splitAmount > .001
        ? 1.0 - _clamp01(splitAmount * 3)
        : 1.0;
    final scramble = g.effectiveScrambleFrame;
    final text = scramble >= 0 ? _scrambleGlyph(g.char, scramble) : g.char;

    // Layer 1: lagged hard shadow with rig + lagged pose + current singing.
    final shadowA = g.hasPoseTimeline ? g.shadowAlpha : 0.0;
    if (shadowA > .004) {
      _drawGlyphLayer(
        canvas,
        recorder: recorder,
        layer: 'shadow',
        g: g,
        text: text,
        position: g.effectiveShadowPosition,
        size: size,
        scaleX: g.hasPoseTimeline ? g.shadowScaleX : g.scaleX,
        scaleY: g.hasPoseTimeline ? g.shadowScaleY : g.scaleY,
        rotation: g.hasPoseTimeline ? g.shadowRotation : poseRot,
        skew: g.skew,
        alpha: math.min(a, _clamp01(shadowA)) * attach,
        color: shadowColor ?? g.shadowTint ?? _darken(g.effectiveColor, .42),
        blendMode: BlendMode.srcOver,
      );
    }
    // Layer 2: fat outline at the SAME position as the main glyph
    // (blueprint lyricText.ts:505-508 places rig.outline at x, y, with
    // full alpha pose.alpha * attach), only when the shot's preset wants
    // it (spec.outline). It must not draw an offset copy: the hard shadow
    // is the only offset layer.
    if (g.outline && attach > .004) {
      _drawGlyphLayer(
        canvas,
        recorder: recorder,
        layer: 'outline',
        g: g,
        text: text,
        position: g.rigPosition + Offset(g.dx * size, g.dy * size),
        size: size,
        scaleX: g.scaleX,
        scaleY: g.scaleY,
        rotation: poseRot,
        skew: g.skew,
        alpha: a * attach,
        color: outlineColor ?? g.outlineTint ?? g.effectiveColor,
        blendMode: BlendMode.srcOver,
        outline: true,
      );
    }

    final mainPos = g.rigPosition + Offset((g.dx) * size, (g.dy) * size);
    final splitting = splitAmount > .001;
    final baseAlpha = splitting ? 0.0 : a;

    // Layer 3: main glyph (or hidden when split halves take over).
    _drawGlyphLayer(
      canvas,
      recorder: recorder,
      layer: 'main',
      g: g,
      text: text,
      position: mainPos,
      size: size,
      scaleX: g.scaleX,
      scaleY: g.scaleY,
      rotation: poseRot,
      skew: g.skew,
      alpha: baseAlpha,
      color: g.effectiveColor,
      blendMode: BlendMode.srcOver,
      clip: g.effectiveReveal < .999
          ? Rect.fromLTWH(
              -size * .5,
              -size * .85,
              math.max(0, (g.boxW + size * .4) * g.effectiveReveal),
              size * 1.7,
            )
          : null,
    );

    // Layer 4: glow halo with additive blending.
    if (g.glow > .004) {
      final k = 1 + .14 * g.glow;
      _drawGlyphLayer(
        canvas,
        recorder: recorder,
        layer: 'halo',
        g: g,
        text: text,
        position: mainPos,
        size: size,
        scaleX: g.scaleX * k,
        scaleY: g.scaleY * k,
        rotation: poseRot,
        skew: 0,
        alpha: a * g.glow * .95,
        color: glowColor ?? g.effectiveColor,
        blendMode: BlendMode.plus,
      );
    }

    // Layers 5/6: fxA/fxB switch role between rgbSplit, split halves and blur.
    final d = g.rgbSplit * size;
    if (d > .01) {
      _drawGlyphLayer(
        canvas,
        recorder: recorder,
        layer: 'fxA',
        g: g,
        text: text,
        position: mainPos + Offset(-d, 0),
        size: size,
        scaleX: g.scaleX,
        scaleY: g.scaleY,
        rotation: poseRot,
        skew: g.skew,
        alpha: a * .9,
        color: _rgbSplitColor(g.effectiveColor, 0),
        blendMode: BlendMode.plus,
      );
      _drawGlyphLayer(
        canvas,
        recorder: recorder,
        layer: 'fxB',
        g: g,
        text: text,
        position: mainPos + Offset(d, d * .2),
        size: size,
        scaleX: g.scaleX,
        scaleY: g.scaleY,
        rotation: poseRot,
        skew: g.skew,
        alpha: a * .9,
        color: _rgbSplitColor(g.effectiveColor, 1),
        blendMode: BlendMode.plus,
      );
    } else if (splitting) {
      final raw = g.splitVertical
          ? const Offset(-.45, -1.3)
          : const Offset(-1.3, -.45);
      final off = _rotateOffset(raw, poseRot) * size;
      for (var i = 0; i < 2; i++) {
        final sign = i == 0 ? 1.0 : -1.0;
        final clip = g.splitVertical
            ? Rect.fromLTWH(
                -size * .5,
                sign > 0 ? -size * .6 : 0,
                size,
                size * .6,
              )
            : Rect.fromLTWH(
                sign > 0 ? -size * .6 : 0,
                -size * .5,
                size * .6,
                size,
              );
        _drawGlyphLayer(
          canvas,
          recorder: recorder,
          layer: i == 0 ? 'fxA' : 'fxB',
          g: g,
          text: text,
          position: mainPos + off * sign,
          size: size,
          scaleX: g.scaleX,
          scaleY: g.scaleY,
          rotation: poseRot,
          skew: g.skew,
          alpha: a,
          color: g.effectiveColor,
          blendMode: BlendMode.srcOver,
          splitSide: i + 1,
          clip: clip,
        );
      }
    } else if (g.effectiveBlur > .01) {
      final blur = g.effectiveBlur;
      final ks = <double>[1 + .16 * blur, 1 + .38 * blur];
      final als = <double>[a * .4 * blur, a * .22 * blur];
      for (var i = 0; i < 2; i++) {
        _drawGlyphLayer(
          canvas,
          recorder: recorder,
          layer: i == 0 ? 'fxA' : 'fxB',
          g: g,
          text: text,
          position: mainPos,
          size: size,
          scaleX: g.scaleX * ks[i],
          scaleY: g.scaleY * ks[i],
          rotation: poseRot,
          skew: g.skew,
          alpha: als[i],
          color: g.effectiveColor,
          blendMode: BlendMode.srcOver,
        );
      }
    }
  }
}

void paintHanabiBlocks(Canvas canvas, List<HanabiBlockPainterSpec> specs) {
  for (final spec in specs) {
    final alpha = _clamp01(spec.alpha);
    if (alpha <= .005 || spec.rect.isEmpty) continue;
    final style = _normalizeBlockStyle(spec.style);
    if (style == 'none') continue;
    final w = spec.rect.width;
    final h = spec.rect.height;
    final paint = Paint()
      ..color = _withOpacity(spec.color, alpha)
      ..style = PaintingStyle.fill;
    final second = _withOpacity(spec.secondaryColor ?? _darken(spec.color, .35), alpha);

    canvas.save();
    canvas.translate(spec.rect.center.dx, spec.rect.center.dy);
    canvas.rotate(spec.angle);

    switch (style) {
      case 'tile':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-w / 2, -h / 2, w, h),
            Radius.circular(math.max(1, w * .06)),
          ),
          paint,
        );
        break;
      case 'circle':
        canvas.drawOval(Rect.fromLTWH(-w / 2, -h / 2, w, h), paint);
        break;
      case 'stair':
        for (var i = 0; i < 3; i++) {
          final stepH = h / 3;
          canvas.drawRect(
            Rect.fromLTWH(
              -w / 2 + i * w * .08,
              -h / 2 + i * stepH,
              w * .84,
              stepH * .9,
            ),
            i == 0 ? (paint..color = second) : paint,
          );
        }
        break;
      case 'marker':
        final path = Path()
          ..moveTo(-w / 2 + h * .06, -h / 2 + h * .06)
          ..lineTo(w / 2, -h / 2)
          ..lineTo(w / 2 - h * .06, h / 2)
          ..lineTo(-w / 2, h / 2 - h * .04)
          ..close();
        canvas.drawPath(
          path,
          paint..color = _withOpacity(spec.color, alpha * .92),
        );
        break;
      case 'band':
        canvas.drawRect(Rect.fromLTWH(-w / 2, -h / 2, w, h), paint);
        canvas.drawRect(
          Rect.fromLTWH(-w / 2, h / 2 - h * .1, w, h * .1),
          paint..color = second,
        );
        break;
      case 'slant':
        final sk = h * .36;
        final path = Path()
          ..moveTo(sk / 2 - w / 2, -h / 2)
          ..lineTo(w / 2 + sk / 2, -h / 2)
          ..lineTo(w / 2 - sk / 2, h / 2)
          ..lineTo(-w / 2 - sk / 2, h / 2)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case 'double':
        canvas.drawRect(
          Rect.fromLTWH(-w / 2 + h * .13, -h / 2 + h * .14, w, h),
          paint..color = second,
        );
        canvas.drawRect(Rect.fromLTWH(-w / 2, -h / 2, w, h), paint);
        break;
      case 'pill':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-w / 2, -h / 2, w, h),
            Radius.circular(h / 2),
          ),
          paint,
        );
        break;
      case 'split':
        canvas.drawRect(Rect.fromLTWH(-w / 2, -h / 2, w, h / 2), paint);
        canvas.drawRect(
          Rect.fromLTWH(-w / 2, 0, w, h / 2),
          paint..color = second,
        );
        break;
      case 'ticket':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-w / 2, -h / 2, w, h),
            Radius.circular(h * .2),
          ),
          paint,
        );
        for (var y = -h / 2 + h * .14; y < h / 2; y += h * .16) {
          canvas.drawCircle(
            Offset(w / 2 - math.min(h * .62, w * .2), y),
            math.max(.8, h * .028),
            paint..color = _withOpacity(second, alpha * .28),
          );
        }
        break;
      case 'outline':
        canvas.drawRect(
          Rect.fromLTWH(-w / 2, -h / 2, w, h),
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.5, h * .07),
        );
        break;
    }
    canvas.restore();
  }
}

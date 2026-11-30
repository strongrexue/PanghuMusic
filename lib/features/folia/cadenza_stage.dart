import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'folia_syllable_timing.dart';
import 'folia_word_colors.dart';
import 'sonnet_tuning.dart';

// 心象 (cadenza) —ported from the read-only Folia blueprint
//   src/components/visualizer/cadenza/entry.tsx            (order 40, label ui.visualizerCadenze)
//   src/components/visualizer/cadenza/cadenzaEnvelopes.ts  (three states / exponential envelopes)
//   src/components/visualizer/cadenza/cadenzaPlacements.ts (emphasis, bucket collision, spiral search)
//   src/components/visualizer/cadenza/VisualizerCadenza.tsx (RAF motion / smoothing / beat drive)
//   src/i18n/locales/zh-CN.ts:2436                          (心象)
// The blueprint's DOM text-shadow glow becomes TextStyle.shadows with a FIXED
// blurRadius (audio energy never scales the radius —A-group re-raster fix,
// classic_stage.dart:208-226). No images or assets are used: pure text + paint.

/// Blueprint CadenzaTuning (src/types.ts:500-517). Kept here —never touches
/// sonnet_tuning.dart (the main session owns that file's drawer wiring).
@immutable
class CadenzaTuning {
  const CadenzaTuning({
    this.fontScale = 1.12,
    this.widthRatio = 0.72,
    this.motionAmount = 1.0,
    this.glowIntensity = 1.0,
    this.haloBreathStrength = 1.0,
    this.scatterDriftStrength = 1.0,
  });

  /// src/types.ts:502 —multiplied by the global lyricsFontScale (entry.tsx:21).
  final double fontScale;
  /// src/types.ts:503 —wrap width ratio.
  final double widthRatio;
  /// src/types.ts:504 —local motion amount.
  final double motionAmount;
  /// src/types.ts:505 —glow multiplier.
  final double glowIntensity;
  /// entry.tsx:31 / effectTracks.ts —cadenzaHaloBreath (LYRICS .78/.22).
  final double haloBreathStrength;
  /// entry.tsx:37 / effectTracks.ts —cadenzaScatterDrift (LYRICS .72/.28).
  final double scatterDriftStrength;

  static const CadenzaTuning defaults = CadenzaTuning();

  CadenzaTuning copyWith({
    double? fontScale,
    double? widthRatio,
    double? motionAmount,
    double? glowIntensity,
    double? haloBreathStrength,
    double? scatterDriftStrength,
  }) =>
      CadenzaTuning(
        fontScale: fontScale ?? this.fontScale,
        widthRatio: widthRatio ?? this.widthRatio,
        motionAmount: motionAmount ?? this.motionAmount,
        glowIntensity: glowIntensity ?? this.glowIntensity,
        haloBreathStrength: haloBreathStrength ?? this.haloBreathStrength,
        scatterDriftStrength: scatterDriftStrength ?? this.scatterDriftStrength,
      );
}

// ---------------------------------------------------------------------------
// Pure math (blueprint cadenzaEnvelopes.ts:22-33)
// ---------------------------------------------------------------------------

double _clamp(double value, double min, double max) =>
    value < min ? min : value > max ? max : value;

double cadenzaMix(double from, double to, double amount) =>
    from + (to - from) * amount;

double _easeOutCubic(double value) {
  final v = _clamp(value, 0, 1);
  return 1 - math.pow(1 - v, 3).toDouble();
}

double _easeInOutQuad(double value) {
  final v = _clamp(value, 0, 1);
  return v < 0.5
      ? 2 * v * v
      : 1 - math.pow(-2 * v + 2, 2).toDouble() / 2;
}

/// Blueprint ACTIVE_PULSE_FREQUENCY = 10 (cadenzaEnvelopes.ts:31).
const double cadenzaPulseFrequency = 10;

bool cadenzaIsCjk(String text) =>
    RegExp(r'[\u4e00-\u9fa5\u3040-\u30ff\uac00-\ud7af]').hasMatch(text);

/// Minimal grapheme count without a `characters` package dependency
/// (mirrors folia_syllable_timing.dart:98-126 —CJK is one cluster per rune).
int cadenzaGraphemeCount(String text) => math.max(1, text.runes.length);

/// Exponential smoothing toward [target]. Blueprint uses rates 11 (transform),
/// 14 (visual) and 16 (glow) with amount `1 - exp(-rate*dt)`
/// (VisualizerCadenza.tsx:377-400).
double cadenzaSmooth(double current, double target, double dt, double rate) =>
    cadenzaMix(current, target, 1 - math.exp(-rate * dt));

/// Blueprint VisualizerCadenza.tsx:226-230 random(offset) =
/// frac(sin(wordSeed + offset) * 10000). Exposed for deterministic geometry.
double cadenzaSeededRandom(double seed, double offset) {
  final x = math.sin(seed + offset) * 10000;
  return x - x.floor();
}

/// sqrt(a*a+b*b) —this SDK's dart:math has no top-level hypot.
double _hypot(double a, double b) => math.sqrt(a * a + b * b);

// ---------------------------------------------------------------------------
// Word / line envelopes (blueprint cadenzaEnvelopes.ts)
// ---------------------------------------------------------------------------

enum CadenzaWordStatus { waiting, active, passed }

/// Blueprint getWordStatus (:35-52). [timeMs], [startMs], [endMs] in ms.
CadenzaWordStatus cadenzaWordStatus(
  double timeMs,
  double startMs,
  double endMs, {
  String wordRevealMode = 'normal',
  double? lineRenderEndMs,
}) {
  final lookahead = wordRevealMode == 'fast'
      ? 45.0
      : wordRevealMode == 'instant'
          ? 0.0
          : 180.0;
  final activeEnd = wordRevealMode == 'instant'
      ? (lineRenderEndMs ?? endMs)
      : endMs;
  if (timeMs >= startMs - lookahead && timeMs <= activeEnd) {
    return CadenzaWordStatus.active;
  }
  if (timeMs > activeEnd) return CadenzaWordStatus.passed;
  return CadenzaWordStatus.waiting;
}

/// Blueprint getWordProgress (:54-62).
double cadenzaWordProgress(
  double timeMs,
  double startMs,
  double endMs, {
  String wordRevealMode = 'normal',
}) {
  if (wordRevealMode == 'instant') return timeMs < startMs ? 0 : 1;
  final minDuration = wordRevealMode == 'fast' ? 45.0 : 10.0;
  final duration = math.max(endMs - startMs, minDuration);
  return _clamp((timeMs - startMs) / duration, 0, 1);
}

double _keyframedGlow(double progress) {
  if (progress <= 0 || progress >= 1) return 0;
  if (progress < 0.3) return _easeOutCubic(progress / 0.3);
  return 1 - _clamp((progress - 0.3) / 0.7, 0, 1);
}

/// Blueprint getClassicGlowEnvelope (:76-134).
double cadenzaGlowEnvelope(
  double timeMs,
  double startMs,
  double endMs, {
  String wordRevealMode = 'normal',
  double? lineRenderEndMs,
}) {
  if (wordRevealMode == 'instant') {
    final activeEnd = lineRenderEndMs ?? endMs;
    if (timeMs < startMs || timeMs > activeEnd) return 0;
    return _keyframedGlow(_clamp((timeMs - startMs) / 67.0, 0, 1));
  }
  if (wordRevealMode == 'fast') {
    final duration = math.max(endMs - startMs, 45.0);
    if (timeMs < startMs) return 0;
    if (timeMs <= endMs) {
      final progress = _clamp((timeMs - startMs) / duration, 0, 1);
      if (progress < 0.14) return _easeOutCubic(progress / 0.14);
      if (progress < 0.82) return 1;
      return cadenzaMix(1, 0.92, (progress - 0.82) / 0.18);
    }
    final fade = _clamp((timeMs - endMs) / 140.0, 0, 1);
    return math.pow(1 - fade, 2).toDouble();
  }
  final duration = math.max(endMs - startMs, 100.0);
  if (timeMs < startMs) return 0;
  if (timeMs <= endMs) {
    final progress = _clamp((timeMs - startMs) / duration, 0, 1);
    if (progress < 0.18) return _easeOutCubic(progress / 0.18);
    if (progress < 0.9) return 1;
    return cadenzaMix(1, 0.9, (progress - 0.9) / 0.1);
  }
  final fade = _clamp((timeMs - endMs) / 900.0, 0, 1);
  return 0.9 * math.pow(1 - fade, 2).toDouble();
}

/// Blueprint getClassicBodyMix (:160-179).
double cadenzaBodyMix(
  double timeMs,
  double startMs,
  double endMs, {
  String wordRevealMode = 'normal',
  double? lineRenderEndMs,
}) {
  if (wordRevealMode == 'instant') {
    if (timeMs < startMs) return 0;
    return timeMs <= (lineRenderEndMs ?? endMs) ? 1 : 0;
  }
  if (timeMs < startMs) return 0;
  if (timeMs <= endMs) {
    return cadenzaWordProgress(
      timeMs,
      startMs,
      endMs,
      wordRevealMode: wordRevealMode,
    );
  }
  final fade = _clamp(
    (timeMs - endMs) / (wordRevealMode == 'fast' ? 120.0 : 800.0),
    0,
    1,
  );
  return 1 - fade;
}

/// Blueprint getClassicPassedDrift (:249-255).
double cadenzaPassedDrift(double timeMs, double endMs) {
  if (timeMs <= endMs) return 0;
  return _easeInOutQuad(_clamp((timeMs - endMs) / 5000.0, 0, 1));
}

/// Blueprint transition timing (renderHints.ts:48-72), ms.
({double enterMs, double exitMs, double passHoldMs}) cadenzaLineTransition(
  double rawDurationMs,
  String lineTransitionMode,
  String wordRevealMode,
) {
  if (lineTransitionMode == 'none') {
    return (enterMs: 0, exitMs: 0, passHoldMs: 0);
  }
  if (lineTransitionMode == 'fast') {
    return (
      enterMs: _clamp(rawDurationMs * 0.45, 45, 60),
      exitMs: _clamp(rawDurationMs * 0.22, 30, 40),
      passHoldMs: wordRevealMode == 'instant' ? 0 : 30,
    );
  }
  return (
    enterMs: math.min(420, math.max(220, math.max(rawDurationMs, 120) * 0.34)),
    exitMs: math.min(320, math.max(180, math.max(rawDurationMs, 120) * 0.18)),
    passHoldMs: wordRevealMode == 'instant' ? 0 : 60,
  );
}

/// Blueprint getClassicLineEnvelope (:181-247), all ms.
({double opacity, double scale, double blur}) cadenzaLineEnvelope({
  required double timeMs,
  required double lineStartMs,
  required double lineEndMs,
  required double renderEndMs,
  required double lastWordEndMs,
  String lineTransitionMode = 'normal',
  String wordRevealMode = 'normal',
}) {
  if (lineTransitionMode == 'none') {
    return (opacity: 1, scale: 1, blur: 0);
  }
  final transition = cadenzaLineTransition(
    lineEndMs - lineStartMs,
    lineTransitionMode,
    wordRevealMode,
  );
  final passStart = math.max(lastWordEndMs, lineStartMs) + transition.passHoldMs;

  if (lineTransitionMode == 'fast') {
    final exitStart = math.max(
      lineStartMs + transition.enterMs + 10,
      math.max(passStart, renderEndMs - transition.exitMs),
    );
    final enter = _easeOutCubic(
      (timeMs - lineStartMs) / math.max(transition.enterMs, 1),
    );
    var opacity = cadenzaMix(0.65, 1, enter);
    var scale = cadenzaMix(0.97, 1, enter);
    var blur = cadenzaMix(4, 0, enter);
    final exit = _easeOutCubic((timeMs - exitStart) / math.max(transition.exitMs, 1));
    if (exit > 0) {
      opacity = cadenzaMix(opacity, 0, exit);
      scale = cadenzaMix(scale, 1.03, exit);
      blur = math.max(blur, cadenzaMix(0, 6, exit));
    }
    return (
      opacity: _clamp(opacity, 0, 1),
      scale: scale,
      blur: blur,
    );
  }

  final preEnter = math.min(100.0, transition.enterMs * 0.35);
  final enter = _easeOutCubic(
    (timeMs - (lineStartMs - preEnter)) /
        math.max(transition.enterMs + preEnter, 1),
  );
  var opacity = cadenzaMix(0, 1, enter);
  var scale = cadenzaMix(0.9, 1, enter);
  var blur = cadenzaMix(10, 0, enter);
  final exitStart = math.max(passStart, renderEndMs - transition.exitMs);
  final exit = _easeOutCubic((timeMs - exitStart) / math.max(transition.exitMs, 1));
  if (exit > 0) {
    opacity *= 1 - exit;
    scale = cadenzaMix(scale, 1.1, exit);
    blur = math.max(blur, cadenzaMix(0, 20, exit));
  }
  return (opacity: _clamp(opacity, 0, 1), scale: scale, blur: blur);
}

// ---------------------------------------------------------------------------
// Beat drive (blueprint entry.tsx:29-42, VisualizerCadenza.tsx:306-313,529-541)
// ---------------------------------------------------------------------------

/// LYRICS beat mix for haloBreath (vocalBody .78 / vocalAir .22) and
/// scatterDrift (vocalBody .72 / vocalAir .28) (effectTracks.ts:52-53,83-89).
({double haloBreath, double scatterDrift}) cadenzaBeatTracks(
  FoliaEnvelopeSnapshot snapshot,
) =>
    (
      haloBreath: _clamp(snapshot.vocalBody * 0.78 + snapshot.vocalAir * 0.22, 0, 1),
      scatterDrift: _clamp(snapshot.vocalBody * 0.72 + snapshot.vocalAir * 0.28, 0, 1),
    );

/// Blueprint :533-539 —cadenzaGlow = min(1, .8 + min(1,vocal*1.6)*.2*halo
/// + min(1,energy*1.5)*.18*scatter).
double cadenzaBeatGlow(
  double haloTrack,
  double scatterTrack, {
  double haloStrength = 1,
  double scatterStrength = 1,
}) =>
    math.min(
      1,
      0.8 +
          math.min(1, haloTrack * 1.6) * 0.2 * haloStrength +
          math.min(1, scatterTrack * 1.5) * 0.18 * scatterStrength,
    );

/// Blueprint :540-541 —1 + min(1,scatter*1.5)*.075*strength.
double cadenzaBeatScale(
  double scatterTrack, {
  double scatterStrength = 1,
}) =>
    1 + math.min(1, scatterTrack * 1.5) * 0.075 * scatterStrength;

/// Blueprint mixColors (colorMix.ts:102-111): linear RGB mix, amount clamped.
Color cadenzaMixColors(Color from, Color to, double amount) {
  final t = _clamp(amount, 0, 1);
  return Color.lerp(from, to, t) ?? from;
}

/// Three-layer text shadow (buildDomTextShadow :280-291). The blur radius is
/// derived from a STATIC font size, never from audio energy, so the shadow
// stays stable and the glyph is not re-rasterized every frame (A-group fix).
List<Shadow> cadenzaGlowShadows({
  required Color color,
  required double fontSize,
  required double intensity,
}) {
  final glow = _clamp(intensity, 0, 1.6);
  if (glow <= 0.01) return const <Shadow>[];
  final blur = math.max(12.0, fontSize * 0.24).roundToDouble();
  return <Shadow>[
    Shadow(
      color: color.withValues(alpha: math.min(0.98, glow)),
      blurRadius: blur,
    ),
    Shadow(
      color: color.withValues(alpha: math.min(0.92, glow * 0.92)),
      blurRadius: blur,
    ),
    Shadow(
      color: color.withValues(alpha: math.min(0.35, glow * 0.26)),
      blurRadius: blur,
    ),
  ];
}

// ---------------------------------------------------------------------------
// Geometry (blueprint cadenzaPlacements.ts) —pure, unit-testable
// ---------------------------------------------------------------------------

/// One pretext fragment, simplified to a karaoke word with approximate width.
@immutable
class CadenzaFragment {
  const CadenzaFragment({
    required this.wordIndex,
    required this.text,
    required this.startX,
    required this.endX,
    required this.color,
    required this.wordGraphemeCount,
    this.isPrimaryFragment = true,
    this.isSplitAcrossLines = false,
  });

  final int wordIndex;
  final String text;
  final double startX;
  final double endX;
  final Color color;
  final int wordGraphemeCount;
  final bool isPrimaryFragment;
  final bool isSplitAcrossLines;
}

/// One wrapped layout line: content width (not wrap-box width, see :171-176).
@immutable
class CadenzaLineInput {
  const CadenzaLineInput({
    required this.contentWidth,
    required this.fragments,
  });

  final double contentWidth;
  final List<CadenzaFragment> fragments;
}

/// A resolved placement (blueprint WordPlacement :42-65).
@immutable
class CadenzaPlacement {
  const CadenzaPlacement({
    required this.id,
    required this.wordIndex,
    required this.text,
    required this.color,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.scale,
    required this.passedRotate,
    required this.passedDriftX,
    required this.passedDriftY,
    required this.emphasis,
    this.startMs = 0,
    this.endMs = 0,
    required this.wordGraphemeCount,
    this.collisionWidth = 0,
    this.collisionHeight = 0,
    this.padding = 0,
  });

  final String id;
  final int wordIndex;
  final String text;
  final Color color;
  final double x;
  final double y;
  final double width;
  final double height;
  final double scale;
  final double passedRotate;
  final double passedDriftX;
  final double passedDriftY;
  final double emphasis;
  final int startMs;
  final int endMs;
  final int wordGraphemeCount;
  final double collisionWidth;
  final double collisionHeight;
  final double padding;

  /// Collision rect actually deconflicted by the spiral search — identical to
  /// the rect registered with the spatial bucket grid (cadenzaPlacements.ts
  /// :307-313). Uses collisionWidth/collisionHeight, not the base glyph box.
  Rect collisionRect([double? extraPadding]) {
    final pad = (extraPadding ?? 0) + padding;
    final cw = collisionWidth > 0 ? collisionWidth : width * scale;
    final ch = collisionHeight > 0 ? collisionHeight : height;
    return Rect.fromLTRB(
      x - pad,
      y - ch - pad,
      x + cw + pad,
      y + pad,
    );
  }
}

/// Blueprint buildEmphasisMap (:9-53). Score = semanticWeight +
/// centerBias*0.18; hero emphasis = 1.46 * (1 + clamp(score-.48,0,.52)).
Map<int, double> cadenzaEmphasisMap(
  List<CadenzaLineInput> lines, {
  bool isInterlude = false,
}) {
  final emphasis = <int, double>{};
  if (isInterlude) return emphasis;
  final primaries = lines.expand((l) => l.fragments).where(
        (f) => f.isPrimaryFragment && f.text.trim().isNotEmpty,
      );
  final candidates = primaries
      .where((f) => !f.isSplitAcrossLines)
      .map((f) {
        final semantic = cadenzaIsCjk(f.text)
            ? 0.18
            : math.min(f.wordGraphemeCount * 0.08, 0.36);
        final centerBias = 1 -
            (f.wordIndex - (primaries.length - 1) / 2).abs() /
                math.max(primaries.length, 1);
        return (fragment: f, score: semantic + centerBias * 0.18);
      })
      .toList()
    ..sort((a, b) => b.score.compareTo(a.score));
  if (candidates.isEmpty) return emphasis;
  final hero = candidates.first;
  final boost = 1 + _clamp(hero.score - 0.48, 0, 0.52);
  emphasis[hero.fragment.wordIndex] = 1.46 * boost;
  return emphasis;
}

/// Spatial bucket collision grid (cadenzaPlacements.ts:94-158): bucket height
/// = lineHeight*0.9, stamp de-dup, overlapArea accumulation.
class _CadenzaCollisionGrid {
  _CadenzaCollisionGrid(this._bandSize);

  final double _bandSize;
  final List<Rect> _rects = <Rect>[];
  final Map<int, List<int>> _bands = <int, List<int>>{};
  final List<int> _marks = <int>[];
  int _stamp = 0;

  int _band(double value) => (value / _bandSize).floor();

  void register(Rect rect) {
    final index = _rects.length;
    _rects.add(rect);
    _marks.add(0);
    for (var band = _band(rect.top); band <= _band(rect.bottom); band++) {
      _bands.putIfAbsent(band, () => <int>[]).add(index);
    }
  }

  ({bool intersects, double overlapArea}) evaluate(
    double left,
    double top,
    double right,
    double bottom,
  ) {
    if (_rects.isEmpty) return (intersects: false, overlapArea: 0);
    _stamp++;
    final stamp = _stamp;
    var intersects = false;
    var area = 0.0;
    for (var band = _band(top); band <= _band(bottom); band++) {
      final bucket = _bands[band];
      if (bucket == null) continue;
      for (final rectIndex in bucket) {
        if (_marks[rectIndex] == stamp) continue;
        _marks[rectIndex] = stamp;
        final rect = _rects[rectIndex];
        final w = math.max(0, math.min(right, rect.right) - math.max(left, rect.left));
        final h = math.max(0, math.min(bottom, rect.bottom) - math.max(top, rect.top));
        if (w <= 0 || h <= 0) continue;
        intersects = true;
        area += w * h;
      }
    }
    return (intersects: intersects, overlapArea: area);
  }
}

/// Blueprint buildWordPlacements (:55-389). Deterministic for the same inputs.
List<CadenzaPlacement> buildCadenzaPlacements({
  required List<CadenzaLineInput> lines,
  required double fontPx,
  required double lineHeight,
  required double maxWidth,
  required String animationIntensity,
  required double seed,
  required int lineStartMs,
  bool isInterlude = false,
  double? viewportWidth,
}) {
  final totalHeight = math.max(lines.length, 1) * lineHeight;
  final baseMargin = animationIntensity == 'calm' ? 4.0 : 6.0;
  final baseScale = animationIntensity == 'chaotic'
      ? 1.02
      : animationIntensity == 'calm'
          ? 1.0
          : 1.01;
  final emphasisMap = cadenzaEmphasisMap(lines, isInterlude: isInterlude);
  final heroWordIndex = emphasisMap.isEmpty
      ? null
      : emphasisMap.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

  final collisionBandSize = math.max(24.0, (lineHeight * 0.9).roundToDouble());
  final grid = _CadenzaCollisionGrid(collisionBandSize);

  // Plan pass (:170-208). Sort emphasised words first so the hero claims the
  // centre before the rest scatter around it.
  final plans = <Map<String, dynamic>>[];
  for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
    final line = lines[lineIndex];
    final lineLeft = -line.contentWidth / 2;
    final baselineY = -totalHeight / 2 + fontPx + lineIndex * lineHeight;
    for (var fragmentIndex = 0;
        fragmentIndex < line.fragments.length;
        fragmentIndex++) {
      final fragment = line.fragments[fragmentIndex];
      final emphasis = emphasisMap[fragment.wordIndex] ?? 1.0;
      final width = math.max(fragment.endX - fragment.startX, fontPx * 0.18);
      final scale = emphasis > 1 ? baseScale * emphasis : baseScale;
      final height = fontPx * scale * 0.95;
      plans.add(<String, dynamic>{
        'fragment': fragment,
        'lineIndex': lineIndex,
        'fragmentIndex': fragmentIndex,
        'emphasis': emphasis,
        'width': width,
        'height': height,
        'scale': scale,
        'collisionWidth': width * scale * (emphasis > 1 ? 1.48 : 1.26),
        'collisionHeight': height * (emphasis > 1 ? 1.36 : 1.24),
        'padding': baseMargin + (emphasis > 1 ? 10 : 2),
        'baseX': lineLeft + fragment.startX,
        'baseY': baselineY,
      });
    }
  }
  plans.sort((a, b) {
    final delta = (b['emphasis'] as double) - (a['emphasis'] as double);
    if (delta.abs() > 0.001) return delta.compareTo(0);
    final la = a['lineIndex'] as int;
    final lb = b['lineIndex'] as int;
    if (la != lb) return la.compareTo(lb);
    return (a['fragment'] as CadenzaFragment).startX
        .compareTo((b['fragment'] as CadenzaFragment).startX);
  });

  // Hero metrics (:215-222).
  Map<String, dynamic>? heroPlan;
  for (final plan in plans) {
    final fragment = plan['fragment'] as CadenzaFragment;
    if (fragment.wordIndex == heroWordIndex) {
      heroPlan = plan;
      break;
    }
  }
  double? heroCenterX;
  double? heroCenterY;
  double? heroWidth;
  if (heroPlan != null) {
    heroCenterX = (heroPlan['width'] as double) * (heroPlan['scale'] as double) / 2;
    heroCenterY = -(heroPlan['height'] as double) * 0.46;
    heroWidth = (heroPlan['width'] as double) * (heroPlan['scale'] as double);
  }

  final frameHalf = math.max(viewportWidth ?? maxWidth, maxWidth) / 2;
  final horizontalMin = -frameHalf + 14;
  final horizontalMax = frameHalf - 14;
  final verticalMin = -math.max(totalHeight * 0.9, lineHeight * 1.6);
  final verticalMax = math.max(totalHeight * 0.9, lineHeight * 1.45);

  final placements = <CadenzaPlacement>[];
  for (var planIndex = 0; planIndex < plans.length; planIndex++) {
    final plan = plans[planIndex];
    final fragment = plan['fragment'] as CadenzaFragment;
    final lineIndex = plan['lineIndex'] as int;
    final fragmentIndex = plan['fragmentIndex'] as int;
    final emphasis = plan['emphasis'] as double;
    final width = plan['width'] as double;
    final height = plan['height'] as double;
    final scale = plan['scale'] as double;
    final collisionWidth = plan['collisionWidth'] as double;
    final collisionHeight = plan['collisionHeight'] as double;
    final padding = plan['padding'] as double;

    // :226-230 —wordSeed folds wordIndex/lineIndex/fragmentIndex.
    final wordSeed = seed +
        fragment.wordIndex * 17 +
        lineIndex * 31 +
        fragmentIndex * 13;
    double random(double offset) => cadenzaSeededRandom(wordSeed, offset);
    final passedRotate = (random(3) - 0.5) *
        (animationIntensity == 'chaotic' ? 20 : 12);
    final step = math.max(10, (fontPx * 0.14).roundToDouble());
    final maxRadius = emphasis > 1
        ? math.max(20, lineHeight * 0.5)
        : math.max(math.max(lineHeight * 2.2, collisionWidth * 0.75), 56);
    var preferredX = emphasis > 1 ? -width / 2 : plan['baseX'] as double;
    var preferredY = emphasis > 1 ? 0.0 : plan['baseY'] as double;

    // Hero avoidance (:242-261).
    if (!isInterlude && emphasis <= 1 && heroCenterX != null) {
      var dx = preferredX + width / 2 - heroCenterX;
      var dy = preferredY - height * 0.46 - heroCenterY!;
      var distance = _hypot(dx, dy);
      if (distance < 1) {
        dx = preferredX >= 0 ? 1 : -1;
        dy = lineIndex % 2 == 0 ? -0.65 : 0.65;
        distance = _hypot(dx, dy);
      }
      final minSeparation = heroWidth! * 0.34 + width * 0.52 + padding * 2;
      if (distance < minSeparation) {
        final unit = math.max(distance, 1);
        final push = minSeparation - distance;
        preferredX += dx / unit * push;
        preferredY += dy / unit * push * 0.92;
      }
    }

    // Spiral search (:281-339).
    var chosenX = preferredX;
    var chosenY = preferredY;
    var found = false;
    var bestScore = double.infinity;
    var bestX = preferredX;
    var bestY = preferredY;
    final baseAngle = heroCenterX != null && emphasis <= 1
        ? math.atan2(preferredY, preferredX + width / 2)
        : 0.0;
    for (var radius = 0.0; radius <= maxRadius && !found; radius += step) {
      final sampleCount = radius == 0
          ? 1
          : emphasis > 1
              ? 8
              : math.max(12, (2 * math.pi * radius / math.max(step * 1.1, 10)).round());
      for (var sample = 0; sample < sampleCount; sample++) {
        double ddx;
        double ddy;
        if (radius == 0) {
          ddx = 0;
          ddy = 0;
        } else {
          final angle = baseAngle + sample / sampleCount * 2 * math.pi;
          ddx = math.cos(angle) * radius;
          ddy = math.sin(angle) * radius * (emphasis > 1 ? 0.8 : 0.92);
        }
        final left = preferredX + ddx - padding;
        final top = preferredY + ddy - collisionHeight - padding;
        final right = left + collisionWidth + padding * 2;
        final bottom = top + collisionHeight + padding * 2;
        final within = left >= horizontalMin &&
            right <= horizontalMax &&
            top >= verticalMin &&
            bottom <= verticalMax;
        if (!within) continue;
        final collision = grid.evaluate(left, top, right, bottom);
        final travel = _hypot(ddx, ddy);
        final score = collision.overlapArea * 2.2 + travel;
        if (score < bestScore) {
          bestScore = score;
          bestX = preferredX + ddx;
          bestY = preferredY + ddy;
        }
        if (!collision.intersects) {
          chosenX = preferredX + ddx;
          chosenY = preferredY + ddy;
          grid.register(Rect.fromLTRB(left, top, right, bottom));
          found = true;
          break;
        }
      }
    }
    if (!found) {
      chosenX = bestX;
      chosenY = bestY;
    }
    // :344 —clamp in bounds even when forced to overlap.
    chosenX = _clamp(chosenX, horizontalMin, math.max(horizontalMin, horizontalMax - width * scale));
    if (!found) {
      grid.register(Rect.fromLTRB(
        chosenX - padding,
        chosenY - collisionHeight - padding,
        chosenX + collisionWidth + padding,
        chosenY + padding,
      ));
    }

    // Passed outward drift (:347-360).
    final outwardX = chosenX + width / 2;
    final outwardY = chosenY - height * 0.46;
    final len = math.max(_hypot(outwardX, outwardY), 1);
    final driftAmount = isInterlude
        ? 3 + random(6) * 3
        : emphasis > 1
            ? 4 + random(6) * 4
            : animationIntensity == 'chaotic'
                ? 8 + random(6) * 9
                : 5 + random(6) * 6;
    final driftX = outwardX / len * driftAmount + (random(7) - 0.5) * 2.4;
    final driftY = outwardY / len * driftAmount * 0.72 + (random(8) - 0.5) * 2;

    placements.add(CadenzaPlacement(
      id: '${fragment.text}-${fragment.wordIndex}-$lineIndex-$fragmentIndex',
      wordIndex: fragment.wordIndex,
      text: fragment.text,
      color: fragment.color,
      x: chosenX,
      y: chosenY,
      width: width,
      height: height,
      scale: scale,
      passedRotate: passedRotate,
      passedDriftX: driftX,
      passedDriftY: driftY,
      emphasis: emphasis,
      startMs: lineStartMs,
      endMs: lineStartMs,
      wordGraphemeCount: fragment.wordGraphemeCount,
      collisionWidth: collisionWidth,
      collisionHeight: collisionHeight,
      padding: padding,
    ));
  }
  return placements;
}

/// Blueprint chooseFontPx (cadenzaPreparedState.ts:12-19) + fontScale (:33).
double cadenzaChooseFontPx(
  double viewportWidth,
  int graphemeCount,
  int wordCount, {
  double fontScale = 1.12,
}) {
  final widthBase = _clamp(viewportWidth * 0.086, 34, 94);
  final lengthPenalty = graphemeCount > 12
      ? math.min((graphemeCount - 12) * 1.8, 34)
      : 0.0;
  final densityPenalty =
      wordCount > 7 ? math.min((wordCount - 7) * 1.5, 18) : 0.0;
  return _clamp(
    (widthBase - lengthPenalty - densityPenalty) * fontScale,
    24,
    132,
  );
}

// ---------------------------------------------------------------------------
// Font injection (mirrors still_stage.dart:157-188 —private there, copied)
// ---------------------------------------------------------------------------

String _cadenzaFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first;
}

/// Custom family first, then style family, player stack, user fallbacks —
/// de-duplicated, order preserved (still_stage.dart:165-185).
List<String> cadenzaFontFamilies(
  String style,
  String? customFamily,
  List<String> extraFallbacks,
) {
  final families = <String>[];
  void add(String? family) {
    if (family == null || family.isEmpty) return;
    if (!families.contains(family)) families.add(family);
  }

  add(customFamily);
  add(_cadenzaFontFamilyForStyle(style));
  for (final family in kPlayerFontFallback) {
    add(family);
  }
  for (final family in extraFallbacks) {
    add(family);
  }
  return families;
}

/// Apply the lyrics font settings to a base style; returns the family list so
/// tests can assert the injection took effect.
TextStyle cadenzaApplyLyricsFont(
  TextStyle base,
  FoliaLyricsFontSettings font, {
  required List<String> families,
}) {
  Color? resolved;
  if (base.color != null) {
    resolved = font.lyricsOpacity >= 1
        ? base.color
        : base.color!.withValues(alpha: base.color!.a * font.lyricsOpacity);
  }
  return base.copyWith(
    fontSize: base.fontSize == null ? null : base.fontSize! * font.fontScale,
    fontFamily: families.first,
    fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
    fontWeight: font.fontWeight == null
        ? base.fontWeight
        : FontWeight(font.fontWeight!),
    color: resolved,
  );
}

// ---------------------------------------------------------------------------
// Style entry (API contract for the host registration)
// ---------------------------------------------------------------------------

FoliaStageStyle cadenzaStageStyle() => FoliaStageStyle(
      id: 'cadenza',
      label: '心象',
      builder: (context, stage) => CadenzaStageWidget(stage: stage),
    );

// ---------------------------------------------------------------------------
// Runtime word state
// ---------------------------------------------------------------------------

@immutable
class _AnimatedWord {
  const _AnimatedWord({
    this.x = 0,
    this.y = 0,
    this.rotation = 0,
    this.scale = 0.5,
    this.bodyAlpha = 0,
    this.glowAlpha = 0,
    this.activeMix = 0,
  });

  final double x;
  final double y;
  final double rotation;
  final double scale;
  final double bodyAlpha;
  final double glowAlpha;
  final double activeMix;
}

/// Cached geometry for one line —segmentation, poses, word/colour styling.
/// Only time-dependent motion is recomputed each frame (mirrors
/// classic_stage.dart:514-518 _layoutCache).
@immutable
class _CadenzaLayout {
  const _CadenzaLayout({
    required this.placements,
    required this.fontPx,
    required this.lineHeight,
    required this.maxWidth,
  });

  final List<CadenzaPlacement> placements;
  final double fontPx;
  final double lineHeight;
  final double maxWidth;
}

class CadenzaStageWidget extends StatefulWidget {
  const CadenzaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<CadenzaStageWidget> createState() => _CadenzaStageWidgetState();
}

class _CadenzaStageWidgetState extends State<CadenzaStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestFrame;

  final Map<String, _CadenzaLayout> _layoutCache = <String, _CadenzaLayout>{};
  final Map<String, _AnimatedWord> _animated = <String, _AnimatedWord>{};
  DateTime? _lastTick;

  // Frozen clock so pause never drifts forward on the wall clock
  // (mirrors classic_stage.dart:551-582; stage.playingNow() freezes the anchor).
  int _anchorMs = 0;
  int _lastRawMs = -1;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestFrame = frame;
    });
  }

  @override
  void didUpdateWidget(covariant CadenzaStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.lyricsFont != widget.stage.lyricsFont ||
        oldWidget.stage.bGroupTunings != widget.stage.bGroupTunings) {
      _layoutCache.clear();
      _animated.clear();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    super.dispose();
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return raw;
  }

  String _layoutKey(KaraokeLyricLine line, int index) =>
      '$index|${line.startMs}|${line.endMs}|${line.text}|${line.words.length}|'
      '${widget.stage.lyricsFont.fontScale}|${widget.stage.lyricsFont.fontStyle}|'
      '${widget.stage.lyricsFont.customFontFamily}|'
      '${widget.stage.lyricsFont.fallbackFamilies.join(',')}';

  _CadenzaLayout _layoutFor(
    KaraokeLyricLine line,
    int index,
    double width,
    double height,
    CadenzaTuning tuning,
  ) {
    final key = _layoutKey(line, index);
    final cached = _layoutCache[key];
    if (cached != null) return cached;

    final words = line.words.isEmpty
        ? <KaraokeWordTiming>[
            KaraokeWordTiming(
              text: line.text,
              startMs: line.startMs,
              endMs: line.endMs,
            ),
          ]
        : line.words;
    final graphemeCount = words.fold<int>(
      0,
      (sum, w) => sum + cadenzaGraphemeCount(w.text),
    );
    final fontPx = cadenzaChooseFontPx(
      width,
      graphemeCount,
      words.length,
      fontScale: widget.stage.lyricsFont.fontScale * tuning.fontScale,
    );
    final lineHeight = (fontPx * (cadenzaIsCjk(line.text) ? 1.22 : 1.1)).roundToDouble();
    final wrapCompression = graphemeCount > 12
        ? _clamp(0.92 - (graphemeCount - 12) * 0.018, 0.62, 0.92)
        : 0.92;
    final maxWidth = _clamp(
      math.min(width * tuning.widthRatio * wrapCompression, 820),
      math.min(220, math.max(width - 48, 120)),
      math.max(width - 48, 120),
    );

    // Approximate pretext layout: convert each word to a fragment and wrap by
    // accumulated content width (blueprint getPartialSegmentWidth/widthBetween).
    final theme = widget.stage.theme;
    final cjkUnit = fontPx;
    final latinUnit = fontPx * 0.56;
    double charWidth(String text) {
      var total = 0.0;
      for (final rune in text.runes) {
        total += foliaIsCjkRune(rune) ? cjkUnit : latinUnit;
      }
      return total;
    }

    final lineInputs = <CadenzaLineInput>[];
    var currentFragments = <CadenzaFragment>[];
    var currentWidth = 0.0;
    var wordIndex = 0;
    for (final word in words) {
      final charCount = cadenzaGraphemeCount(word.text);
      final charW = charWidth(word.text);
      if (currentFragments.isNotEmpty && currentWidth + charW > maxWidth) {
        lineInputs.add(CadenzaLineInput(
          contentWidth: currentWidth,
          fragments: List<CadenzaFragment>.from(currentFragments),
        ));
        currentFragments = <CadenzaFragment>[];
        currentWidth = 0;
      }
      currentFragments.add(CadenzaFragment(
        wordIndex: wordIndex++,
        text: word.text,
        startX: currentWidth,
        endX: currentWidth + charW,
        color: resolveFoliaWordColor(word.text, theme.wordColors, theme.accent),
        wordGraphemeCount: charCount,
      ));
      currentWidth += charW;
    }
    if (currentFragments.isNotEmpty) {
      lineInputs.add(CadenzaLineInput(
        contentWidth: currentWidth,
        fragments: currentFragments,
      ));
    }
    if (lineInputs.isEmpty) {
      lineInputs.add(const CadenzaLineInput(contentWidth: 0, fragments: []));
    }

    // Thread word start/end through the placements (blueprint WordRange timing).
    final placements = buildCadenzaPlacements(
      lines: lineInputs,
      fontPx: fontPx,
      lineHeight: lineHeight,
      maxWidth: maxWidth,
      animationIntensity: 'normal',
      seed: (line.startMs * 997.1).abs(),
      lineStartMs: line.startMs,
      isInterlude: line.text.trim() == '......',
      viewportWidth: width,
    );
    final withTiming = <CadenzaPlacement>[];
    // Placements come back sorted by emphasis (hero first), so pair each one
    // with its timing by wordIndex — never by list index.
    for (final p in placements) {
      final wi = p.wordIndex;
      final w = wi >= 0 && wi < words.length ? words[wi] : null;
      withTiming.add(CadenzaPlacement(
        id: p.id,
        wordIndex: p.wordIndex,
        text: p.text,
        color: p.color,
        x: p.x,
        y: p.y,
        width: p.width,
        height: p.height,
        scale: p.scale,
        passedRotate: p.passedRotate,
        passedDriftX: p.passedDriftX,
        passedDriftY: p.passedDriftY,
        emphasis: p.emphasis,
        startMs: w?.startMs ?? p.startMs,
        endMs: w?.endMs ?? p.endMs,
        wordGraphemeCount: p.wordGraphemeCount,
        collisionWidth: p.collisionWidth,
        collisionHeight: p.collisionHeight,
        padding: p.padding,
      ));
    }

    final result = _CadenzaLayout(
      placements: withTiming,
      fontPx: fontPx,
      lineHeight: lineHeight,
      maxWidth: maxWidth,
    );
    _layoutCache[key] = result;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs().toDouble();
    final now = DateTime.now();
    final dt = _lastTick == null
        ? 1 / 60
        : _clamp(now.difference(_lastTick!).inMicroseconds / 1e6, 1 / 240, 0.05);
    _lastTick = now;

    final size = MediaQuery.sizeOf(context);
    final width = math.max(size.width.floor(), 1).toDouble();
    final height = math.max(size.height.floor(), 1).toDouble();
    final lyrics = widget.stage.lyrics;
    if (lyrics.isEmpty) return const SizedBox.expand();

    final index = lyrics.activeIndex(Duration(milliseconds: nowMs.toInt()));
    if (index < 0 || index >= lyrics.lines.length) return const SizedBox.expand();
    final line = lyrics.lines[index];

    final tuning = _tuning();
    final layout = _layoutFor(line, index, width, height, tuning);
    final placements = layout.placements;
    if (placements.isEmpty) return const SizedBox.expand();

    // Envelopes / beat (VisualizerCadenza.tsx:292-313,529-541).
    final envelope = widget.stage.envelopeSource?.sampleAt(
          Duration(milliseconds: nowMs.toInt()),
        ) ??
        _approxEnvelope();
    final tracks = cadenzaBeatTracks(envelope);
    final motionEnergy = tracks.scatterDrift *
        tuning.motionAmount *
        0.18; // no global musicSway in stage context; keep the 0.18 floor
    final t = nowMs / 1000;
    final verticalLift = math.sin(t * 2.3) * (3 + motionEnergy * 8);
    final focusY = height * 0.42 + verticalLift;
    final lineEnvelope = cadenzaLineEnvelope(
      timeMs: nowMs,
      lineStartMs: line.startMs.toDouble(),
      lineEndMs: line.endMs.toDouble(),
      renderEndMs: line.endMs.toDouble(),
      lastWordEndMs: line.words.isEmpty
          ? line.endMs.toDouble()
          : line.words.last.endMs.toDouble(),
    );
    final beatGlow = cadenzaBeatGlow(
      tracks.haloBreath,
      tracks.scatterDrift,
      haloStrength: tuning.haloBreathStrength,
      scatterStrength: tuning.scatterDriftStrength,
    );
    final beatScale = cadenzaBeatScale(
      tracks.scatterDrift,
      scatterStrength: tuning.scatterDriftStrength,
    );
    final blurScale = 1 + tracks.scatterDrift * 0.22; // :444 (fixed radius)

    final families = cadenzaFontFamilies(
      widget.stage.lyricsFont.fontStyle,
      widget.stage.lyricsFont.customFontFamily,
      widget.stage.lyricsFont.fallbackFamilies,
    );
    final ripplePaint = <RippleSpec>[];
    final wordLayers = <Widget>[];

    for (var i = 0; i < placements.length; i++) {
      final p = placements[i];
      final status = cadenzaWordStatus(nowMs, p.startMs.toDouble(), p.endMs.toDouble());
      final progress = cadenzaWordProgress(nowMs, p.startMs.toDouble(), p.endMs.toDouble());
      final passedAlpha = 0.82;
      final pulse = status == CadenzaWordStatus.active
          ? 1 +
              math.sin(t * cadenzaPulseFrequency + p.startMs / 1000 * 5) *
                  0.04 *
                  tuning.motionAmount
          : 1;
      final driftProgress = cadenzaPassedDrift(nowMs, p.endMs.toDouble());
      final targetScale = status == CadenzaWordStatus.waiting
          ? math.max(p.scale * 0.5, 0.5)
          : status == CadenzaWordStatus.active
              ? p.scale * 1.3 * pulse
              : p.scale;
      final targetRotation = status == CadenzaWordStatus.waiting
          ? 20.0
          : status == CadenzaWordStatus.passed
              ? p.passedRotate * driftProgress
              : 0.0;
      final localFloatX = math.sin(t * 1.2 + i * 0.6) * motionEnergy * 4;
      final localFloatY = math.cos(t * 1.5 + i * 0.4) * motionEnergy * 2.5;
      final driftX = status == CadenzaWordStatus.passed ? p.passedDriftX * driftProgress : 0.0;
      final driftY = status == CadenzaWordStatus.passed ? p.passedDriftY * driftProgress : 0.0;
      final targetX = width / 2 + p.x + localFloatX + driftX;
      final targetY = focusY + p.y + localFloatY + driftY;
      final targetBodyAlpha = status == CadenzaWordStatus.waiting
          ? 0.0
          : status == CadenzaWordStatus.active
              ? 1.0
              : passedAlpha;
      final targetGlow = cadenzaGlowEnvelope(
        nowMs,
        p.startMs.toDouble(),
        p.endMs.toDouble(),
      );
      final targetMix = cadenzaBodyMix(nowMs, p.startMs.toDouble(), p.endMs.toDouble());

      final prev = _animated[p.id] ??
          _AnimatedWord(
            x: targetX,
            y: targetY,
            rotation: 20,
            scale: math.max(p.scale * 0.5, 0.5),
          );
      final next = _AnimatedWord(
        x: cadenzaSmooth(prev.x, targetX, dt, 11),
        y: cadenzaSmooth(prev.y, targetY, dt, 11),
        rotation: cadenzaSmooth(prev.rotation, targetRotation, dt, 11),
        scale: cadenzaSmooth(prev.scale, targetScale, dt, 11),
        bodyAlpha: cadenzaSmooth(prev.bodyAlpha, targetBodyAlpha, dt, 14),
        glowAlpha: cadenzaSmooth(prev.glowAlpha, targetGlow, dt, 16),
        activeMix: cadenzaSmooth(prev.activeMix, targetMix, dt, 14),
      );
      _animated[p.id] = next;

      if (targetBodyAlpha <= 0.01) continue; // waiting words are not painted

      final textColor = cadenzaMixColors(
        widget.stage.theme.primary,
        p.color,
        next.activeMix,
      );
      final glowIntensity =
          _clamp(next.glowAlpha, 0, 1) * math.max(tuning.glowIntensity, 0);
      final style = cadenzaApplyLyricsFont(
        TextStyle(
          fontSize: layout.fontPx,
          fontWeight: FontWeight.w700,
          color: textColor.withValues(alpha: _clamp(next.bodyAlpha, 0, 1)),
          shadows: cadenzaGlowShadows(
            color: p.color,
            fontSize: layout.fontPx,
            intensity: glowIntensity * beatGlow,
          ),
        ),
        widget.stage.lyricsFont,
        families: families,
      );
      wordLayers.add(
        Positioned(
          left: next.x - p.width / 2,
          top: next.y - layout.fontPx,
          child: Transform.rotate(
            angle: next.rotation * math.pi / 180,
            child: Transform.scale(
              scale: next.scale / math.max(p.scale, 0.001),
              alignment: Alignment.center,
              child: Text(p.text, style: style),
            ),
          ),
        ),
      );

      // Chorus ripple (VisualizerCadenza.tsx:413-427): no isChorus in the
      // stage context, so the hero word (emphasis > 1) stands in for it.
      if (status == CadenzaWordStatus.active && p.emphasis > 1 && progress < 1) {
        ripplePaint.add(RippleSpec(
          center: Offset(
            next.x,
            next.y - layout.fontPx * 0.42,
          ),
          radius: math.max(p.width * next.scale, layout.fontPx) *
              (0.55 + progress * 0.45) *
              blurScale,
          color: p.color.withValues(alpha: 0.45 * (1 - progress) * next.bodyAlpha),
        ));
      }
    }

    return SizedBox.expand(
      child: Transform.scale(
        scale: beatScale * lineEnvelope.scale,
        alignment: const Alignment(0, -0.16), // transformOrigin 50% 42%
        child: Opacity(
          opacity: _clamp(lineEnvelope.opacity * beatGlow, 0, 1),
          child: Stack(
            children: <Widget>[
              if (ripplePaint.isNotEmpty)
                CustomPaint(
                  painter: _CadenzaRipplePainter(ripplePaint),
                  size: Size.infinite,
                ),
              ...wordLayers,
            ],
          ),
        ),
      ),
    );
  }

  CadenzaTuning _tuning() {
    final t = widget.stage.bGroupTunings;
    return CadenzaTuning(
      fontScale: t.d('cadenza', 'fontScale', 1.12),
      widthRatio: t.d('cadenza', 'widthRatio', 0.72),
      motionAmount: t.d('cadenza', 'motionAmount', 1.0),
      glowIntensity: t.d('cadenza', 'glowIntensity', 1.0),
      haloBreathStrength: t.d('cadenza', 'haloBreathStrength', 1.0),
      scatterDriftStrength: t.d('cadenza', 'scatterDriftStrength', 1.0),
    );
  }

  FoliaEnvelopeSnapshot _approxEnvelope() {
    final bands = _latestFrame?.bands;
    if (bands == null) return FoliaEnvelopeSnapshot.zero;
    return approximateEnvelopes(bands);
  }
}

@immutable
class RippleSpec {
  const RippleSpec({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;
}

class _CadenzaRipplePainter extends CustomPainter {
  const _CadenzaRipplePainter(this.ripples);

  final List<RippleSpec> ripples;

  @override
  void paint(Canvas canvas, Size size) {
    for (final ripple in ripples) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ripple.color;
      canvas.drawCircle(ripple.center, ripple.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_CadenzaRipplePainter old) => true;
}

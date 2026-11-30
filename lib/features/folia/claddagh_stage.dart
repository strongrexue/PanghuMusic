import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_syllable_timing.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'folia_word_colors.dart';
import '../player/lyric_parser.dart';

// ---------------------------------------------------------------------------
// Claddagh（回环）stage — 1:1 port of the Folia blueprint's claddagh visualizer.
//
// Blueprint (read-only reference, D:\projects\folia-sonnet-research):
//   src/components/visualizer/claddagh/
//     CladdaghRingLine.tsx  — ellipse projection, depth, focus, scale/blur/tilt, colour mix (:326-476)
//     claddaghTimeline.ts   — adjustCladdaghTimeline (:31-96), fractional index (:103-149)
//     claddaghLayout.ts     — normalizeReadableAngle (:24-29), measured spacing (:62-89)
//     VisualizerCladdagh.tsx— axis spring (:73-130), ring tilt / bead hop (:265-278)
//     tuning.ts             — CladdaghTuning defaults
//     entry.tsx             — id/order 80, label 回环 (zh-CN.ts:2442)
//
// Flutter approximations (documented, see report §6):
//   - @chenglou/pretext canvas measurement → TextPainter, cached per line (no per-frame layout).
//   - framer-motion spring / MotionValue → closed-form dt spring (cheap, deterministic, testable).
//   - musicVocals / musicSway / ringTilt / beadHop → derived from FoliaEnvelopeSnapshot.
//   - mixColors / colorWithAlpha → Color.lerp + withValues(alpha:) private equivalents.
//
// Performance red line: per-line static geometry is cached in [_RingLineGeometry]
// (keyed by line text + timing + viewport + font scale); the per-frame paint
// only recomputes time-dependent scalars (D, F, opacity, scale, colour). Blur
// radius is a fixed function of D/F — never multiplied by audio energy.
// ---------------------------------------------------------------------------

/// Blueprint tuning.ts defaults (RingLine.tsx:432-434 / layout.ts:8-13).
/// Lives inside this file on purpose — never touch sonnet_tuning.dart.
@immutable
class CladdaghTuning {
  const CladdaghTuning({
    this.focusScaleRatio = 0.65,
    this.radiusScale = 1.0,
    // Blueprint default is 45deg. Lowered to 30deg for short landscape
    // phones: with the full Rx=560 kept, 45deg pushed the tilted ellipse's
    // top/bottom glyphs off a 720p screen (claddagh_upcoming_bounds_probe.md
    // numeric scan: rx=560/tilt=30 has zero overflow even at vocal=1).
    this.ellipseTiltDeg = 30.0,
    this.showAxisLine = true,
    this.letterSpacingOffset = 0.0,
    this.positionX = 0.0,
    this.positionY = 0.0,
    this.showTranslation = false,
    this.translationScale = 1.0,
    this.translationLetterSpacingOffset = 0.0,
  });

  static const CladdaghTuning defaults = CladdaghTuning();

  final double focusScaleRatio;
  final double radiusScale;
  final double ellipseTiltDeg;
  final bool showAxisLine;
  final double letterSpacingOffset;
  final double positionX;
  final double positionY;
  final bool showTranslation;
  final double translationScale;
  final double translationLetterSpacingOffset;

  CladdaghTuning copyWith({
    double? focusScaleRatio,
    double? radiusScale,
    double? ellipseTiltDeg,
    bool? showAxisLine,
    double? letterSpacingOffset,
    double? positionX,
    double? positionY,
    bool? showTranslation,
    double? translationScale,
    double? translationLetterSpacingOffset,
  }) {
    return CladdaghTuning(
      focusScaleRatio: focusScaleRatio ?? this.focusScaleRatio,
      radiusScale: radiusScale ?? this.radiusScale,
      ellipseTiltDeg: ellipseTiltDeg ?? this.ellipseTiltDeg,
      showAxisLine: showAxisLine ?? this.showAxisLine,
      letterSpacingOffset: letterSpacingOffset ?? this.letterSpacingOffset,
      positionX: positionX ?? this.positionX,
      positionY: positionY ?? this.positionY,
      showTranslation: showTranslation ?? this.showTranslation,
      translationScale: translationScale ?? this.translationScale,
      translationLetterSpacingOffset:
          translationLetterSpacingOffset ?? this.translationLetterSpacingOffset,
    );
  }
}

/// Entry point. label 回环 (zh-CN.ts:2442), id claddagh (visualizerModes.ts:19),
/// registry order 80 (entry.tsx:30). Wiring into folia_stageRegistry is handled
/// by the main session — this function only exposes the contract.
FoliaStageStyle claddaghStageStyle() => FoliaStageStyle(
      id: 'claddagh',
      label: '回环',
      builder: (context, stage) => CladdaghStageWidget(stage: stage),
    );

// ---- private colour helpers (Flutter has no colorMix.mixColors) -------------

/// Mirrors colorMix.mixColors(from, to, ratio, alpha): linear RGB lerp then
/// override alpha. [ratio] is clamped to 0..1.
Color _mixColors(Color from, Color to, double ratio, [double? alpha]) {
  final r = ratio.clamp(0.0, 1.0).toDouble();
  final mixed = Color.lerp(from, to, r) ?? from;
  final a = alpha ?? mixed.a;
  return a >= 1 ? mixed : mixed.withValues(alpha: a.clamp(0.0, 1.0).toDouble());
}

/// Mirrors colorWithAlpha(color, alpha).
Color _colorWithAlpha(Color color, double alpha) =>
    alpha >= 1 ? color : color.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble());

/// Font-family injection, mirroring still_stage.dart:157-185. Made public and
/// pure so the font-injection behaviour is directly unit-testable. Order is
/// custom → style → kPlayerFontFallback → extraFallbacks, de-duplicated.
List<String> claddaghFontFamilies(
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
  if (style == 'serif') {
    add('Noto Serif CJK SC');
  } else if (style == 'mono') {
    add('monospace');
  } else {
    add(kPlayerFontFallback.first);
  }
  for (final family in kPlayerFontFallback) {
    add(family);
  }
  for (final family in extraFallbacks) {
    add(family);
  }
  return families;
}

// ---- pure geometry / timing helpers (unit-testable) ------------------------

/// claddaghLayout.ts:24-29 — fold an angle into [-90, 90] so glyphs stay
/// readable instead of appearing upside-down.
double normalizeCladdaghReadableAngle(double degrees) {
  var d = degrees;
  while (d > 90) {
    d -= 180;
  }
  while (d < -90) {
    d += 180;
  }
  return d;
}

// Quantised style objects shared across frames/painters. A-group lesson:
// re-creating Shadow/MaskFilter with a continuously varying radius every frame
// forces glyph re-rasterisation and stutter; these buckets are all ints.
final Map<int, MaskFilter> _claddaghBlurFilters = {};
final Map<(int, int, int), List<Shadow>> _claddaghGlowShadows = {};

List<Shadow> _claddaghShadowsFor(Color color, int radius, int alphaBucket) {
  final key = (color.toARGB32(), radius, alphaBucket);
  return _claddaghGlowShadows.putIfAbsent(key, () {
    final alpha = (alphaBucket / 10).clamp(0.0, 1.0);
    // RingLine.tsx:498-505 non-chorus: a single drop-shadow at radius*0.5.
    // CSS drop-shadow blur radius == gaussian sigma (unlike text-shadow's 2σ),
    // so TextStyle.shadows (text-shadow semantics) needs radius/2 as sigma.
    return [
      Shadow(
        color: color.withValues(alpha: alpha),
        blurRadius: radius / 2.0,
        offset: Offset.zero,
      ),
    ];
  });
}

double _clamp(double v, double min, double max) =>
    v < min ? min : (v > max ? max : v);

bool _isCladdaghCjk(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) ||
    (rune >= 0x3040 && rune <= 0x30FF) ||
    (rune >= 0xAC00 && rune <= 0xD7AF);

/// claddaghLayout.ts:17-21 — fallback glyph width when the text engine cannot
/// measure a grapheme.
@visibleForTesting
double claddaghFallbackGraphemeWidth(String char, double fontPx) {
  if (char.isEmpty) return 0;
  if (char.trim().isEmpty) return fontPx * 0.36;
  if (char.runes.every(_isCladdaghCjk)) return fontPx;
  return fontPx * 0.62;
}

/// claddaghLayout.ts:42-60 — prefix-measured grapheme centres. [measurePrefix]
/// receives the joined prefix (laid out with letterSpacing=0.04em) and returns
/// its width; the helper adds the 0.18em base tracking plus the tuning offset
/// and keeps the offsets monotonic, exactly like the blueprint.
@visibleForTesting
List<double> claddaghGraphemeOffsets({
  required List<String> glyphs,
  required double fontPx,
  required double letterSpacingOffsetPx,
  required double Function(String prefix) measurePrefix,
}) {
  const baseTrackingEm = 0.18;
  final offsets = <double>[0];
  var previous = 0.0;
  var fallbackWidth = 0.0;
  for (var count = 1; count <= glyphs.length; count++) {
    fallbackWidth += claddaghFallbackGraphemeWidth(glyphs[count - 1], fontPx);
    final measured = measurePrefix(glyphs.sublist(0, count).join());
    final width = measured.isFinite && measured > 0 ? measured : fallbackWidth;
    final gaps = math.max(0, count - 1);
    final tracked = width +
        gaps * fontPx * baseTrackingEm +
        gaps * letterSpacingOffsetPx;
    previous = math.max(previous, tracked);
    offsets.add(previous);
  }
  return offsets;
}

/// claddaghLayout.ts:62-77 — safe radius, total arc span and the global
/// compression factor shared by every glyph's position and scale.
@visibleForTesting
({double totalSpan, double scaleFactor}) claddaghArcScaling({
  required double totalWidth,
  required double radiusPx,
  required double fontPx,
}) {
  const maxArcSpan = 4.25;
  final safeRadius = math.max(radiusPx, math.max(fontPx * 2, 1));
  final totalSpan = totalWidth / safeRadius;
  final scaleFactor =
      totalSpan > maxArcSpan ? maxArcSpan / totalSpan : 1.0;
  return (totalSpan: totalSpan, scaleFactor: scaleFactor);
}

/// RingLine.tsx:432 — the layout compression factor multiplies every glyph's
/// scale, not just its angle.
@visibleForTesting
double claddaghGlyphScale({
  required double depth,
  required double focus,
  required double focusScaleRatio,
  required double lengthScaleFactor,
  required double layoutScaleFactor,
}) {
  return (0.22 + 0.98 * math.pow(depth, 1.5)) *
      (1 + focusScaleRatio * focus) *
      lengthScaleFactor *
      layoutScaleFactor;
}

/// A completed line must vanish before it sweeps into the ellipse's back
/// vertex, where the upcoming line sits. The blueprint's linear pastFade
/// (RingLine.tsx:402-405) still leaves 0.08-0.30 opacity mid-transition,
/// which visibly overlaps the incoming line on short screens. A 7th-power
/// curve keeps the first frame intact then drops below 0.02 by lineDiff 0.35.
@visibleForTesting
double claddaghPastFade(double lineDiffFromCenter) {
  final pastFade = 1 - lineDiffFromCenter;
  return pastFade > 0 ? math.pow(pastFade, 7).toDouble() : 0.0;
}

/// Pure clock-anchor advance, extracted so the background-resume bug can be
/// regression-tested without a live Ticker. Returns the full next anchor state.
/// A large wall-clock gap between position observations means the app was
/// suspended; the next raw reading is trusted outright. A backward jump that
/// never confirms with a second advancing frame is a real seek and is accepted
/// after a timeout, so a stale anchor can never be extrapolated across the
/// whole suspension gap (which used to freeze the ring at the song's end and
/// blank every lyric).
@visibleForTesting
({int lastRawMs, int? lastObservedRawWallMs, int anchorMs, int anchorWallMs,
  int? pendingBackwardRawMs, int? pendingBackwardSinceWallMs})
    claddaghAdvanceClock({
  required int raw,
  required int wall,
  required int lastRawMs,
  required int? lastObservedRawWallMs,
  required int anchorMs,
  required int anchorWallMs,
  required int? pendingBackwardRawMs,
  required int? pendingBackwardSinceWallMs,
}) {
  const maxBackwardJumpMs = 1500;
  const backgroundClockToleranceMs = 1500;

  ({int anchorMs, int anchorWallMs, int? pendingBackwardRawMs,
    int? pendingBackwardSinceWallMs}) reanchor(int am, int aw) =>
    (
      anchorMs: am,
      anchorWallMs: aw,
      pendingBackwardRawMs: null,
      pendingBackwardSinceWallMs: null,
    );

  var state = (
    lastRawMs: lastRawMs,
    lastObservedRawWallMs: lastObservedRawWallMs,
    anchorMs: anchorMs,
    anchorWallMs: anchorWallMs,
    pendingBackwardRawMs: pendingBackwardRawMs,
    pendingBackwardSinceWallMs: pendingBackwardSinceWallMs,
  );
  // Timeout must be checked on EVERY tick, even when raw is frozen — a
  // suspended stream leaves raw stuck at the pending value indefinitely.
  if (pendingBackwardRawMs != null &&
      pendingBackwardSinceWallMs != null &&
      wall - pendingBackwardSinceWallMs > backgroundClockToleranceMs) {
    state = (
      lastRawMs: raw,
      lastObservedRawWallMs: wall,
      anchorMs: raw,
      anchorWallMs: wall,
      pendingBackwardRawMs: null,
      pendingBackwardSinceWallMs: null,
    );
    return state;
  }
  if (raw != lastRawMs) {
    final observationGapMs = wall - (lastObservedRawWallMs ?? wall);
    final backwardJump = state.anchorMs - raw;
    final re = reanchor(raw, wall);
    if (observationGapMs > backgroundClockToleranceMs) {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: re.anchorMs,
        anchorWallMs: re.anchorWallMs,
        pendingBackwardRawMs: re.pendingBackwardRawMs,
        pendingBackwardSinceWallMs: re.pendingBackwardSinceWallMs,
      );
    } else if (backwardJump <= maxBackwardJumpMs) {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: re.anchorMs,
        anchorWallMs: re.anchorWallMs,
        pendingBackwardRawMs: re.pendingBackwardRawMs,
        pendingBackwardSinceWallMs: re.pendingBackwardSinceWallMs,
      );
    } else if (state.pendingBackwardRawMs == null) {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: state.anchorMs,
        anchorWallMs: state.anchorWallMs,
        pendingBackwardRawMs: raw,
        pendingBackwardSinceWallMs: wall,
      );
    } else if (raw >= state.pendingBackwardRawMs! &&
        raw - state.pendingBackwardRawMs! <= maxBackwardJumpMs) {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: re.anchorMs,
        anchorWallMs: re.anchorWallMs,
        pendingBackwardRawMs: re.pendingBackwardRawMs,
        pendingBackwardSinceWallMs: re.pendingBackwardSinceWallMs,
      );
    } else if (raw > state.anchorMs) {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: re.anchorMs,
        anchorWallMs: re.anchorWallMs,
        pendingBackwardRawMs: re.pendingBackwardRawMs,
        pendingBackwardSinceWallMs: re.pendingBackwardSinceWallMs,
      );
    } else {
      state = (
        lastRawMs: raw,
        lastObservedRawWallMs: wall,
        anchorMs: state.anchorMs,
        anchorWallMs: state.anchorWallMs,
        pendingBackwardRawMs: raw,
        pendingBackwardSinceWallMs: state.pendingBackwardSinceWallMs,
      );
    }
  }
  return state;
}

/// claddaghTimeline.ts:17-24 — CJK = 1.0, half-width = 0.5.
double claddaghVisualLength(String text) {
  if (text.isEmpty) return 0;
  var score = 0.0;
  for (final rune in text.runes) {
    score += _isCladdaghCjk(rune) ? 1.0 : 0.5;
  }
  return score;
}

/// A grapheme with its own time window — the Dart twin of a TS timeline item
/// `{ startMs, endMs }` plus the glyph it renders.
@immutable
class CladdaghGlyph {
  const CladdaghGlyph({
    required this.char,
    required this.startMs,
    required this.endMs,
  });

  final String char;
  final int startMs;
  final int endMs;

  @override
  String toString() =>
      'CladdaghGlyph($char, $startMs–$endMs)';
}

/// claddaghTimeline.ts:31-96 — PORT REQUIRED by the task.
///
/// Give zero-duration gap glyphs 60ms each, borrowing from the previous and
/// next glyph while preserving a 40ms minimum for each neighbour. The gap is
/// then divided evenly among its glyphs. Returns a new list; input untouched.
///
///时间以毫秒表达；蓝本的 0.06s / 0.04s 对应这里的 60ms / 40ms。
List<CladdaghGlyph> adjustCladdaghTimeline(
  List<CladdaghGlyph> timeline, {
  required int lineStartMs,
  required int lineEndMs,
}) {
  if (timeline.isEmpty) return List<CladdaghGlyph>.from(timeline);

  final adjusted = timeline
      .map((g) => CladdaghGlyph(
            char: g.char,
            startMs: g.startMs,
            endMs: g.endMs,
          ))
      .toList();
  final n = adjusted.length;
  var i = 0;

  while (i < n) {
    if (adjusted[i].startMs == adjusted[i].endMs) {
      var j = i;
      while (j < n && adjusted[j].startMs == adjusted[j].endMs) {
        j++;
      }
      final gapCount = j - i;
      var gapStart = i > 0 ? adjusted[i - 1].endMs : lineStartMs;
      var gapEnd = j < n ? adjusted[j].startMs : lineEndMs;

      const minNeededPerGlyphMs = 60;
      final minNeeded = gapCount * minNeededPerGlyphMs;
      var duration = gapEnd - gapStart;

      if (duration < minNeeded) {
        final deficit = minNeeded - duration;
        if (i > 0 && j < n) {
          final half = deficit / 2;
          final prevDuration = adjusted[i - 1].endMs - adjusted[i - 1].startMs;
          final prevSteal = math.min(half, math.max(0, prevDuration - 40));
          final nextDuration = adjusted[j].endMs - adjusted[j].startMs;
          final nextSteal =
              math.min(deficit - prevSteal, math.max(0, nextDuration - 40));
          gapStart -= prevSteal.round();
          gapEnd += nextSteal.round();
          adjusted[i - 1] = CladdaghGlyph(
            char: adjusted[i - 1].char,
            startMs: adjusted[i - 1].startMs,
            endMs: gapStart,
          );
          adjusted[j] = CladdaghGlyph(
            char: adjusted[j].char,
            startMs: gapEnd,
            endMs: adjusted[j].endMs,
          );
        } else if (i > 0) {
          final prevDuration = adjusted[i - 1].endMs - adjusted[i - 1].startMs;
          final prevSteal = math.min(deficit, math.max(0, prevDuration - 40));
          gapStart -= prevSteal.round();
          adjusted[i - 1] = CladdaghGlyph(
            char: adjusted[i - 1].char,
            startMs: adjusted[i - 1].startMs,
            endMs: gapStart,
          );
        } else if (j < n) {
          final nextDuration = adjusted[j].endMs - adjusted[j].startMs;
          final nextSteal = math.min(deficit, math.max(0, nextDuration - 40));
          gapEnd += nextSteal.round();
          adjusted[j] = CladdaghGlyph(
            char: adjusted[j].char,
            startMs: gapEnd,
            endMs: adjusted[j].endMs,
          );
        }
        duration = gapEnd - gapStart;
      }

      final gapUnit = duration > 0 ? duration / gapCount : 0.0;
      for (var k = i; k < j; k++) {
        final idxInGap = k - i;
        adjusted[k] = CladdaghGlyph(
          char: adjusted[k].char,
          startMs: (gapStart + gapUnit * idxInGap).round(),
          endMs: (gapStart + gapUnit * (idxInGap + 1)).round(),
        );
      }
      i = j;
    } else {
      i++;
    }
  }
  return adjusted;
}

/// claddaghTimeline.ts:103-149 — fractional index between glyph timestamps
/// (used to derive the continuous orbit offset from absolute playback time).
double claddaghFractionalIndex(
  List<CladdaghGlyph> timeline,
  int nowMs, {
  int? renderEndMs,
}) {
  if (timeline.isEmpty) return 0;
  if (timeline.length == 1) {
    final item = timeline[0];
    final targetEnd = renderEndMs ?? item.endMs;
    final dur = math.max(200, targetEnd - item.startMs);
    if (nowMs <= item.startMs) return 0;
    return (nowMs - item.startMs) / dur;
  }
  if (nowMs <= timeline[0].startMs) return 0;

  final lastIdx = timeline.length - 1;
  if (nowMs >= timeline[lastIdx].startMs) {
    final last = timeline[lastIdx];
    if (renderEndMs != null && renderEndMs > last.startMs) {
      final progress =
          _clamp((nowMs - last.startMs) / (renderEndMs - last.startMs), 0, 1);
      return lastIdx + progress * 2.0;
    }
    final prev = timeline[lastIdx - 1];
    final itemDur = last.endMs - last.startMs;
    final gapDur = last.startMs - prev.startMs;
    final stepDur = itemDur > 0 ? itemDur : (gapDur > 0 ? gapDur : 500);
    final progress = (nowMs - last.startMs) / stepDur;
    return lastIdx + math.min(progress, 1.8);
  }

  for (var idx = 0; idx < timeline.length - 1; idx++) {
    final tStart = timeline[idx].startMs;
    final tEnd = timeline[idx + 1].startMs;
    if (nowMs >= tStart && nowMs < tEnd) {
      if (tEnd == tStart) return idx.toDouble();
      return idx + (nowMs - tStart) / (tEnd - tStart);
    }
  }
  return (timeline.length - 1).toDouble();
}

// claddaghLayout.ts:13 / RingLine.tsx:259-304 — the next line enters 340ms
// early, and a line keeps drifting through the instrumental gap until then.
const int _nextLineEntryLeadMs = 340;
// claddaghLayout.ts:11-12 — how far a trailing line trails the active one.
const double _backFollowRatio = 0.28;
const double _backOrbitFollowRatio = 0.52;

/// RingLine.tsx:288-301 — a line drifts on until the next line's entry lead,
/// or 10s past its own end when it is the last line.
@visibleForTesting
int claddaghLineRenderEndMs({required int lineEndMs, int? nextLineStartMs}) =>
    math.max(
      lineEndMs,
      nextLineStartMs != null
          ? nextLineStartMs - _nextLineEntryLeadMs
          : lineEndMs + 10000,
    );

/// claddaghUpcomingEntryProgress — the next line fades in over the entry lead.
@visibleForTesting
double claddaghUpcomingEntryProgress({
  required int nowMs,
  required int lineStartMs,
}) =>
    _clamp(
      (nowMs - (lineStartMs - _nextLineEntryLeadMs)) / _nextLineEntryLeadMs,
      0,
      1,
    );

/// RingLine.tsx:264-285 — long lines overlap the incoming one, so the incoming
/// line is faded and shrunk as the ring turns onto it.
@visibleForTesting
({double fade, double scale}) claddaghOverlapFactors({
  required bool isUpcomingLine,
  required double centerVisualLength,
  required double targetVisualLength,
  required double lineDiffFromCenter,
}) {
  if (!isUpcomingLine || centerVisualLength <= 10) {
    return (fade: 1.0, scale: 1.0);
  }
  final fadeStrength = _clamp((centerVisualLength - 10) / 8, 0, 1);
  final targetStrength = _clamp((targetVisualLength - 5) / 5, 0.4, 1);
  final combinedStrength = fadeStrength * targetStrength;
  final targetMinOpacity = 1.0 - combinedStrength;
  final targetMinScale = 1.0 - combinedStrength * 0.25;
  final transitionProgress = _clamp((lineDiffFromCenter - 0.4) / 0.5, 0, 1);
  return (
    fade: 1.0 - (1.0 - targetMinOpacity) * transitionProgress,
    scale: 1.0 - (1.0 - targetMinScale) * transitionProgress,
  );
}

/// RingLine.tsx:306-324 — past lines keep their own offset; the active line and
/// everything ahead of it also follow the active line's offset.
@visibleForTesting
double claddaghLineWordOffset({
  required int lineIndex,
  required int centerIndex,
  required double lineDiffFromCenter,
  required double ownWordOffset,
  required double activeWordOffset,
  required double activeBackOrbitFollow,
}) {
  if (lineIndex < centerIndex) return ownWordOffset;
  final backFollowFactor =
      lineIndex > centerIndex ? 1.0 : _clamp(lineDiffFromCenter, 0, 1);
  return ownWordOffset +
      (activeWordOffset * _backFollowRatio + activeBackOrbitFollow) *
          backFollowFactor;
}

// claddaghTimeline.ts:154-191. Geometry stays cached; these helpers only
// interpolate its timestamps and angles at the current playback time.
double _claddaghWordOffset(
  _RingLineGeometry geo,
  int nowMs,
  int renderEndMs,
) {
  if (geo.spacingInfo.isEmpty) return 0;
  final fractional = claddaghFractionalIndex(
    geo.glyphs,
    nowMs,
    renderEndMs: renderEndMs,
  );
  final lastIdx = geo.spacingInfo.length - 1;
  if (fractional <= lastIdx) {
    final intPart = math.min(fractional.floor(), lastIdx);
    final fracPart = fractional - intPart;
    final angleA = geo.spacingInfo[intPart].nominalAngle;
    final angleB = geo.spacingInfo[math.min(intPart + 1, lastIdx)].nominalAngle;
    return angleA + (angleB - angleA) * fracPart;
  }
  final lastAngle = geo.spacingInfo[lastIdx].nominalAngle;
  final prevAngle = geo.spacingInfo[math.max(0, lastIdx - 1)].nominalAngle;
  return lastAngle + (lastAngle - prevAngle) * (fractional - lastIdx);
}

double _claddaghPlaybackProgress(
  _RingLineGeometry geo,
  int nowMs,
  int renderEndMs,
) {
  if (geo.spacingInfo.isEmpty) return 0;
  final fractional = claddaghFractionalIndex(
    geo.glyphs,
    nowMs,
    renderEndMs: renderEndMs,
  );
  return _clamp(fractional / math.max(1, geo.spacingInfo.length - 1), 0, 1);
}

/// RingLine.tsx:433 / :437 — CSS `blur(Npx)` uses N as the gaussian sigma and
/// drops the filter entirely below 0.2px. Quantise to whole pixels so the
/// MaskFilter object can be cached instead of recreated every frame.
@visibleForTesting
int claddaghBlurSigma(double blur) => blur < 0.2 ? 0 : blur.round();

/// RingLine.tsx:452-493 (non-chorus path — FoliaTheme carries no per-line
/// isChorus, so the chorus branch is never reached). Returns the glow's
/// blur radius in px and the shadow alpha bucket (0..10); both quantised so
/// TextStyle.shadows can be cached. 0 radius means "no glow".
@visibleForTesting
({int radius, int alphaBucket}) claddaghGlowFor({
  required double focus,
  required double charProgress,
}) {
  final baseGlow = 24.0 * math.pow(focus, 2.0);
  final flashPop = (charProgress > 0 && charProgress < 0.4)
      ? math.pow(1 - charProgress / 0.4, 2) * 0.65
      : 0.0;
  final radius = baseGlow * (1 + flashPop);
  final fade = _clamp((radius - 0.5) / 2, 0, 1);
  if (radius <= 0.5 || fade <= 0.01) return (radius: 0, alphaBucket: 0);
  return (
    radius: radius.round(),
    alphaBucket: (fade * 10).round().clamp(1, 10),
  );
}

/// A single glyph's projected frame. All time-dependent values live here; the
/// static glyph measurement lives in [_RingGlyphGeom].
@immutable
class CladdaghGlyphFrame {
  const CladdaghGlyphFrame({
    required this.char,
    required this.dx,
    required this.dy,
    required this.scale,
    required this.blur,
    required this.tiltDeg,
    required this.opacity,
    required this.color,
    required this.depth,
    required this.focus,
    required this.charProgress,
    this.glowRadius = 0,
    this.glowAlphaBucket = 0,
    this.blurSigma = 0,
  });

  final String char;
  final double dx;
  final double dy;
  final double scale;
  final double blur;
  final double tiltDeg;
  final double opacity;
  final Color color;
  final double depth;
  final double focus;
  final double charProgress;

  /// Quantised glow / depth-of-field values consumed by the painter. Kept as
  /// ints so Shadow/MaskFilter objects are reused across frames (see A-group
  /// perf lesson: a per-frame varying blurRadius forces glyph re-rasterisation).
  final int glowRadius;
  final int glowAlphaBucket;
  final int blurSigma;

  /// Ellipse projection in unrotated local coordinates — exposed for tests.
  /// Mirrors RingLine.tsx:347-357 (rawX = sin(thetaCurve) * Rx * spacingFactor,
  /// rawY = cos(thetaCurve) * Rx * 0.09).
  static (double rawX, double rawY, double depth) project({
    required double thetaCurve,
    required double rx,
    double stagger = 0,
  }) {
    final localCos = math.cos(thetaCurve);
    final depth = (localCos + 1) / 2;
    final spacingFactor = 0.35 + 0.65 * math.pow(depth, 1.2);
    final rawX = math.sin(thetaCurve) * rx * spacingFactor;
    final rawY = localCos * (rx * 0.09) + stagger;
    return (rawX, rawY, depth);
  }

  /// Focus factor F = activeLineFactor * (1 - distRatio)^1.8
  /// (RingLine.tsx:387-389).
  static double focusWeight({
    required double deltaDist,
    required double rx,
    double activeLineFactor = 1.0,
  }) {
    if (activeLineFactor <= 0) return 0;
    final maxVisibleDist = rx * 0.48;
    final distRatio = maxVisibleDist <= 0
        ? 1.0
        : _clamp(deltaDist.abs() / maxVisibleDist, 0, 1);
    return activeLineFactor * math.pow(1 - distRatio, 1.8);
  }
}

/// Static, cached measurement of one glyph on the ring: its angular slot and
/// fallback width. Computed once per (line, viewport, font); never per frame.
@immutable
class _RingGlyphGeom {
  const _RingGlyphGeom({
    required this.nominalAngle,
    required this.centerPx,
    required this.widthPx,
    required this.isWordLike,
  });

  final double nominalAngle;
  final double centerPx;
  final double widthPx;
  final bool isWordLike;
}

/// All static geometry for one rendered line. Time-free by construction.
@immutable
class _RingLineGeometry {
  const _RingLineGeometry({
    required this.glyphs,
    required this.spacingInfo,
    required this.fontPx,
    required this.rx,
    required this.ry,
    required this.totalSpan,
    required this.scaleFactor,
    required this.visualLength,
    required this.letterSpacingOffset,
  });

  final List<CladdaghGlyph> glyphs;
  final List<_RingGlyphGeom> spacingInfo;
  final double fontPx;
  final double rx;
  final double ry;
  final double totalSpan;
  final double scaleFactor;
  final double visualLength;
  final double letterSpacingOffset;
}

/// A dt-driven spring, used instead of framer-motion's useSpring. The line
/// transition uses the blueprint's stiffness 55 / damping 14 / mass 0.9
/// (VisualizerCladdagh.tsx:231-236); the other springs retain mass 1.
class _Spring {
  _Spring(
    this.value, {
    required this.stiffness,
    required this.damping,
    this.mass = 1.0,
  });

  double value;
  double velocity = 0;
  final double stiffness;
  final double damping;
  final double mass;

  void step(double target, double dt) {
    // Semi-implicit Euler, stable for the ~16ms tick used by the stage.
    final h = dt.clamp(0.0, 0.05).toDouble();
    final accel =
        (-stiffness * (value - target) - damping * velocity) / mass;
    velocity += accel * h;
    value += velocity * h;
    if ((value - target).abs() < 0.0005 && velocity.abs() < 0.0005) {
      value = target;
      velocity = 0;
    }
  }
}

// ===========================================================================
// Widget
// ===========================================================================

class CladdaghStageWidget extends StatefulWidget {
  const CladdaghStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<CladdaghStageWidget> createState() => _CladdaghStageState();
}

class _CladdaghStageState extends State<CladdaghStageWidget>
    with SingleTickerProviderStateMixin {
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestAnalysis;

  // Static per-line geometry cache. A small bounded map keeps all rendered
  // lines resident; the old single slot rebuilt the other three every frame.
  static const int _geometryCacheLimit = 16;
  final _geometryCache = <String, _RingLineGeometry>{};

  // Springs for the axis line (blueprint VisualizerCladdagh.tsx:73-80).
  final _Spring _bassSpring = _Spring(0, stiffness: 150, damping: 25);
  final _Spring _vocalSpring = _Spring(0, stiffness: 120, damping: 24);

  // Smoothly integrated line offset (blueprint lineOffset spring: stiffness 55,
  // damping 14, mass 0.9 — VisualizerCladdagh.tsx:231-236).
  late final _Spring _lineOffsetSpring;
  late int _lastLineIndex;

  // Clock anchor: absolute position from stage.positionNow(), frozen on pause
  // (same approach as partita/sonnet stages, keeps seeks exact). Advance
  // policy lives in the pure claddaghAdvanceClock() helper above.
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;
  int? _pendingBackwardSinceWallMs;
  int? _lastObservedRawWallMs;

  late final Ticker _ticker;
  Duration? _lastTickElapsed;

  @override
  void initState() {
    super.initState();
    _analysisSub = widget.stage.analysis.listen((frame) {
      if (!mounted) return;
      setState(() => _latestAnalysis = frame);
    });
    _lastLineIndex = widget.stage.lyrics.activeIndex(
      Duration(milliseconds: _nowMs()),
    );
    _lineOffsetSpring = _Spring(
      _lastLineIndex * math.pi,
      stiffness: 55,
      damping: 14,
      mass: 0.9,
    );
    // Ticker stays active like sonnet/classic/fume: tying it to playingNow()
    // left it stopped after a background resume with no parent rebuild.
    _ticker = createTicker(_onTick);
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    // Use the Ticker's own elapsed, which does not advance while the engine
    // is muted in the background — a wall-clock delta would inject the whole
    // suspension gap into the springs on the first resumed frame.
    final dt = _lastTickElapsed == null
        ? 0.016
        : (elapsed - _lastTickElapsed!).inMicroseconds / 1e6;
    _lastTickElapsed = elapsed;
    final bands = _latestAnalysis?.bands ?? const AudioBands.zero();
    _bassSpring.step(bands.bass, dt);
    _vocalSpring.step(bands.vocal, dt);
    final activeIndex = widget.stage.lyrics.activeIndex(
      Duration(milliseconds: _nowMs()),
    );
    final targetOffset = activeIndex * math.pi;
    if ((activeIndex - _lastLineIndex).abs() > 1) {
      _lineOffsetSpring
        ..value = targetOffset
        ..velocity = 0;
    } else {
      _lineOffsetSpring.step(targetOffset, dt);
    }
    _lastLineIndex = activeIndex;
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant CladdaghStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.analysis != widget.stage.analysis) {
      _analysisSub?.cancel();
      _analysisSub = widget.stage.analysis.listen((frame) {
        if (!mounted) return;
        setState(() => _latestAnalysis = frame);
      });
    }
    if (oldWidget.stage.bGroupTunings != widget.stage.bGroupTunings) {
      _geometryCache.clear();
    }
    // Ticker is intentionally always active (see initState); playback state
    // only affects the clock extrapolation in _nowMs().
  }

  int _nowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    final wall = DateTime.now().millisecondsSinceEpoch;
    final next = claddaghAdvanceClock(
      raw: raw,
      wall: wall,
      lastRawMs: _lastRawMs,
      lastObservedRawWallMs: _lastObservedRawWallMs,
      anchorMs: _anchorMs,
      anchorWallMs: _anchorWallMs,
      pendingBackwardRawMs: _pendingBackwardRawMs,
      pendingBackwardSinceWallMs: _pendingBackwardSinceWallMs,
    );
    _lastRawMs = next.lastRawMs;
    _lastObservedRawWallMs = next.lastObservedRawWallMs;
    _anchorMs = next.anchorMs;
    _anchorWallMs = next.anchorWallMs;
    _pendingBackwardRawMs = next.pendingBackwardRawMs;
    _pendingBackwardSinceWallMs = next.pendingBackwardSinceWallMs;
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs + (wall - _anchorWallMs);
  }

  @override
  void dispose() {
    _analysisSub?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  double get _fontScale => widget.stage.lyricsFont.fontScale;

  /// Build/reuse the static geometry for the active line.
  _RingLineGeometry _geometryFor(
    KaraokeLyricLine line,
    Size size,
    double rx,
  ) {
    final fontPx = 72.0 * _fontScale;
    final letterSpacingOffset =
        widget.stage.bGroupTunings.d('claddagh', 'letterSpacingOffset', 0.0);
    final key = '${line.startMs}|${line.endMs}|${line.text}|'
        '${size.width.round()}x${size.height.round()}|'
        '${fontPx.toStringAsFixed(1)}|${rx.toStringAsFixed(1)}|'
        '${letterSpacingOffset.toStringAsFixed(1)}';
    final cached = _geometryCache[key];
    if (cached != null) return cached;

    // Build one glyph per grapheme with its time window (approximate syllables
    // then apply the required zero-duration adjustment, mirroring blueprint's
    // grapheme timeline + adjustCladdaghTimeline).
    final syllables = line.hasWordTiming
        ? syllablesForWords(line.words)
        : <FoliaSyllable>[
            ...syllablesForWord(line.text, line.startMs, line.endMs),
          ];
    var timeline = syllables
        .map((s) => CladdaghGlyph(
              char: s.text,
              startMs: s.startMs,
              endMs: s.endMs,
            ))
        .toList();
    timeline = adjustCladdaghTimeline(
      timeline,
      lineStartMs: line.startMs,
      lineEndMs: line.endMs,
    );
    if (timeline.isEmpty) {
      timeline = [
        CladdaghGlyph(
          char: line.text,
          startMs: line.startMs,
          endMs: math.max(line.startMs + 1, line.endMs),
        ),
      ];
    }

    // claddaghLayout.ts:31-89 — measure each whole prefix (0.04em tracking),
    // add base tracking + tuning offset, then cap the total arc span at 4.25.
    final textStyle = _applyLyricsFont(
      TextStyle(fontSize: fontPx, letterSpacing: fontPx * 0.04),
    );
    final glyphChars = timeline.map((g) => g.char).toList(growable: false);
    final offsets = claddaghGraphemeOffsets(
      glyphs: glyphChars,
      fontPx: fontPx,
      letterSpacingOffsetPx: letterSpacingOffset,
      measurePrefix: (prefix) => _measureWidth(prefix, textStyle),
    );
    final scaling = claddaghArcScaling(
      totalWidth: offsets.last,
      radiusPx: rx,
      fontPx: fontPx,
    );
    final totalSpan = scaling.totalSpan;
    final scaleFactor = scaling.scaleFactor;
    final safeRadius = math.max(rx, math.max(fontPx * 2, 1.0));

    final spacingInfo = <_RingGlyphGeom>[];
    for (var idx = 0; idx < timeline.length; idx++) {
      final centerPx =
          ((offsets[idx] + offsets[idx + 1]) / 2) * 1.0; // spacingScale = 1
      final startAngle = centerPx / safeRadius;
      spacingInfo.add(_RingGlyphGeom(
        nominalAngle: (startAngle - totalSpan / 2) * scaleFactor,
        centerPx: centerPx,
        widthPx: offsets[idx + 1] - offsets[idx],
        isWordLike: timeline[idx].char.trim().isNotEmpty,
      ));
    }

    final result = _RingLineGeometry(
      glyphs: timeline,
      spacingInfo: spacingInfo,
      fontPx: fontPx,
      rx: rx,
      ry: rx * 0.707,
      totalSpan: totalSpan,
      scaleFactor: scaleFactor,
      visualLength: claddaghVisualLength(line.text),
      letterSpacingOffset: letterSpacingOffset,
    );
    if (_geometryCache.length >= _geometryCacheLimit) {
      _geometryCache.remove(_geometryCache.keys.first);
    }
    _geometryCache[key] = result;
    return result;
  }

  double _measureWidth(String text, TextStyle style) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  // ---- font helpers (mirror still_stage.dart:157-188) -----------------------

  TextStyle _applyLyricsFont(TextStyle base) {
    final font = widget.stage.lyricsFont;
    final families = claddaghFontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    return base.copyWith(
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: font.fontWeight == null
          ? base.fontWeight
          : FontWeight(font.fontWeight!),
    );
  }

  /// Ring frame for one line at a given playback time. Static geometry comes
  /// from cache; only time-dependent scalars are computed here.
  List<CladdaghGlyphFrame> _framesForLine({
    required _RingLineGeometry geo,
    required int lineIndex,
    required int centerIndex,
    required int nowMs,
    required double lineOffset,
    required bool isChorus,
    required double vocalPower,
    required int lineStartMs,
    required int lineEndMs,
    required int? nextLineStartMs,
    required double activeWordOffset,
    required double activeBackOrbitFollow,
    required double centerVisualLength,
  }) {
    final t = widget.stage.bGroupTunings;
    final theme = widget.stage.theme;
    final fontPx = geo.fontPx;

    // RingLine.tsx:240-256 — per-glyph scale reads the separated VOCAL bus,
    // not the full mix. Flutter uses the vocalBody/vocalAir envelope.
    final scaleFactor = math.min(1 + vocalPower * 0.25, 1.25);
    final rx = geo.rx * scaleFactor;

    final thetaRot = -(t.d('claddagh', 'ellipseTiltDeg', 30.0) * math.pi) / 180;
    final cosTheta = math.cos(thetaRot);
    final sinTheta = math.sin(thetaRot);

    // RingLine.tsx:262 — measured on the spring's continuous angle, not on the
    // integer line index, so a line fades while the ring is still turning.
    final lineDiffFromCenter =
        (lineOffset - lineIndex * math.pi).abs() / math.pi;
    final activeLineFactor = math.max(0, 1 - lineDiffFromCenter);

    // RingLine.tsx:259-261 — the next line fades in over the 340ms lead.
    final isUpcomingLine = lineIndex > centerIndex;
    final upcomingEntryProgress = isUpcomingLine
        ? claddaghUpcomingEntryProgress(
            nowMs: nowMs,
            lineStartMs: lineStartMs,
          )
        : 0.0;

    // RingLine.tsx:264-285 — overlap mitigation from the two lines' visual
    // lengths, ramped in by the transition progress.
    final overlap = claddaghOverlapFactors(
      isUpcomingLine: isUpcomingLine,
      centerVisualLength: centerVisualLength,
      targetVisualLength: geo.visualLength,
      lineDiffFromCenter: lineDiffFromCenter,
    );
    final lengthFadeFactor = overlap.fade;
    final lengthScaleFactor = overlap.scale;

    // RingLine.tsx:297-324 — past lines keep their own offset; the active line
    // and every line ahead of it follow the active line's offset so the incoming
    // line rotates in together with the current one.
    final ownWordOffset = _claddaghWordOffset(
      geo,
      nowMs,
      claddaghLineRenderEndMs(
        lineEndMs: lineEndMs,
        nextLineStartMs: nextLineStartMs,
      ),
    );
    final wordOffset = claddaghLineWordOffset(
      lineIndex: lineIndex,
      centerIndex: centerIndex,
      ownWordOffset: ownWordOffset,
      activeWordOffset: activeWordOffset,
      lineDiffFromCenter: lineDiffFromCenter,
      activeBackOrbitFollow: activeBackOrbitFollow,
    );

    final lineWindowFade = _clamp(2 - lineDiffFromCenter, 0, 1);
    final frames = <CladdaghGlyphFrame>[];

    for (var i = 0; i < geo.glyphs.length; i++) {
      final glyph = geo.glyphs[i];
      final nominalAngle = geo.spacingInfo[i].nominalAngle;

      // RingLine.tsx:337-349 — adjacent lines 180° apart; depth D. R_ref and
      // R_major are both the vocal-scaled radius (:326-327).
      final theta = lineIndex * math.pi + nominalAngle;
      final psi = theta - lineOffset - wordOffset;
      final deltaDist = psi * rx;
      final thetaCurve = deltaDist / rx;

      final localCos = math.cos(thetaCurve);
      final depth = (localCos + 1) / 2;
      final spacingFactor = 0.35 + 0.65 * math.pow(depth, 1.2);

      final rawX = math.sin(thetaCurve) * rx * spacingFactor;
      var rawY = localCos * (rx * 0.09);
      if (isChorus) {
        // Alternating vertical stagger (RingLine.tsx:358-362).
        final stagger = fontPx * (0.06 + vocalPower * 0.12);
        rawY += (i.isEven ? 1 : -1) * stagger;
      }

      final x = rawX * cosTheta - rawY * sinTheta;
      final y = rawX * sinTheta + rawY * cosTheta;

      final tangentX = math.cos(thetaCurve) * rx;
      final tangentY = -math.sin(thetaCurve) * (rx * 0.09);
      final rotTangentX = tangentX * cosTheta - tangentY * sinTheta;
      final rotTangentY = tangentX * sinTheta + tangentY * cosTheta;
      final tangentAngle = normalizeCladdaghReadableAngle(
          math.atan2(rotTangentY, rotTangentX) * 180 / math.pi);

      final focus = CladdaghGlyphFrame.focusWeight(
        deltaDist: deltaDist,
        rx: rx,
        activeLineFactor: activeLineFactor.toDouble(),
      );

      // RingLine.tsx:394-423 — opacity from depth + focus, windows, boundaries.
      final distanceOpacity = 0.68 + 0.32 * math.pow(depth, 1.9);
      var finalOpacity = (0.35 +
              0.65 * math.pow(depth, 1.5) * (0.35 + 0.65 * focus)) *
          distanceOpacity;
      finalOpacity *= lineWindowFade;
      if (lineIndex < centerIndex) {
        finalOpacity *= claddaghPastFade(lineDiffFromCenter);
      }
      finalOpacity *= lengthFadeFactor;
      if (isUpcomingLine) {
        finalOpacity *= 0.18 + 0.82 * upcomingEntryProgress;
      }
      var boundaryFade = 1.0;
      if (lineDiffFromCenter > 0.02) {
        final progress = _clamp((lineDiffFromCenter - 0.3) / 0.6, 0, 1);
        final cosThreshold = 1.0 - 1.2 * progress;
        if (localCos > cosThreshold) {
          boundaryFade = _clamp(1.0 - (localCos - cosThreshold) / 0.15, 0, 1);
        }
      }
      finalOpacity *= boundaryFade;
      // RingLine.tsx:425-430 — no opacity floor: glyphs faded behind the ring
      // by boundaryFade stay hidden so incoming/outgoing lines cross cleanly.
      finalOpacity = _clamp(finalOpacity, 0, 1);

      // RingLine.tsx:432-434 — scale / blur / tilt. Blur is a fixed function
      // of D and F ONLY (never multiplied by audio energy). The layout
      // scaleFactor caps long lines so glyphs cannot pile into one row.
      final scale = claddaghGlyphScale(
        depth: depth,
        focus: focus,
        focusScaleRatio: t.d('claddagh', 'focusScaleRatio', 0.65),
        lengthScaleFactor: lengthScaleFactor,
        layoutScaleFactor: geo.scaleFactor,
      );
      final blur = 8.0 * (1 - depth) * (1 - 0.5 * focus);
      final tilt = _clamp(tangentAngle * (0.4 + 0.6 * depth), -38, 38);

      // RingLine.tsx:441-476 — charProgress with hard-cut colour mix.
      double charProgress = 0;
      if (nowMs >= glyph.endMs) {
        charProgress = 1;
      } else if (nowMs > glyph.startMs) {
        final dur = glyph.endMs - glyph.startMs;
        charProgress = dur > 0 ? (nowMs - glyph.startMs) / dur : 1;
      }
      final highlight = resolveFoliaWordColor(
        glyph.char,
        theme.wordColors,
        theme.accent,
      );
      final baseColor = theme.primary;
      Color color;
      if (charProgress >= 1) {
        color = highlight;
      } else if (charProgress > 0) {
        final progressFactor = math.min(1, charProgress * 15.0);
        color = _mixColors(
          baseColor,
          highlight,
          progressFactor.toDouble(),
          (0.55 + 0.45 * progressFactor).toDouble(),
        );
      } else {
        color = _colorWithAlpha(baseColor, 0.55);
      }

      final glow = claddaghGlowFor(focus: focus, charProgress: charProgress);
      frames.add(CladdaghGlyphFrame(
        char: glyph.char,
        dx: x,
        dy: y,
        scale: scale,
        blur: blur,
        tiltDeg: tilt,
        opacity: finalOpacity,
        color: color,
        depth: depth,
        focus: focus,
        charProgress: charProgress,
        glowRadius: glow.radius,
        glowAlphaBucket: glow.alphaBucket,
        blurSigma: claddaghBlurSigma(blur),
      ));
    }
    return frames;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final t = widget.stage.bGroupTunings;
        return CustomPaint(
          painter: _CladdaghPainter(
            stage: widget.stage,
            size: size,
            nowMs: _nowMs(),
            bass: math.max(0, math.min(1, _bassSpring.value)),
            vocal: math.max(0, math.min(1, _vocalSpring.value)),
            lineOffset: _lineOffsetSpring.value,
            geometryFor: _geometryFor,
            framesForLine: _framesForLine,
            positionX: t.d('claddagh', 'positionX', 0.0),
            positionY: t.d('claddagh', 'positionY', 0.0),
            radiusScale: t.d('claddagh', 'radiusScale', 1.0),
            showAxisLine: t.b('claddagh', 'showAxisLine', true),
            axisTiltDeg: 90 - t.d('claddagh', 'ellipseTiltDeg', 30.0),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

// ===========================================================================
// Painter — draws the axis line and all glyphs for the 4 rendered lines.
// ===========================================================================

class _CladdaghPainter extends CustomPainter {
  _CladdaghPainter({
    required this.stage,
    required this.size,
    required this.nowMs,
    required this.bass,
    required this.vocal,
    required this.lineOffset,
    required this.geometryFor,
    required this.framesForLine,
    required this.positionX,
    required this.positionY,
    required this.radiusScale,
    required this.showAxisLine,
    required this.axisTiltDeg,
  });

  final FoliaStageContext stage;
  final Size size;
  final int nowMs;
  final double bass;
  final double vocal;
  final double lineOffset;
  final double positionX;
  final double positionY;
  final double radiusScale;
  final bool showAxisLine;
  final double axisTiltDeg;
  final _RingLineGeometry Function(KaraokeLyricLine, Size, double) geometryFor;
  final List<CladdaghGlyphFrame> Function({
    required _RingLineGeometry geo,
    required int lineIndex,
    required int centerIndex,
    required int nowMs,
    required double lineOffset,
    required bool isChorus,
    required double vocalPower,
    required int lineStartMs,
    required int lineEndMs,
    required int? nextLineStartMs,
    required double activeWordOffset,
    required double activeBackOrbitFollow,
    required double centerVisualLength,
  }) framesForLine;

  @override
  void paint(Canvas canvas, Size size) {
    final lyrics = stage.lyrics;
    if (lyrics.isEmpty || size.width <= 0 || size.height <= 0) return;

    final theme = stage.theme;
    final center = Offset(
      size.width / 2 + positionX,
      size.height / 2 + positionY,
    );

    // VisualizerCladdagh.tsx:187-188 — Rx = min(width*0.44, 560)*radiusScale.
    // Short-screen overflow is handled by the 30deg ellipse tilt instead of
    // shrinking Rx, so the ring keeps its full size on landscape phones.
    final rx = math.min(size.width * 0.44, 560) * radiusScale;

    final activeIndex = lyrics.activeIndex(Duration(milliseconds: nowMs));
    final isChorus = false; // FoliaTheme carries no isChorus per line.

    // Axis line (VisualizerCladdagh.tsx:53,100-131): 300×4 gradient line,
    // normal tilt = 90 - ellipseTiltDeg, colour pulses with max(bass, vocal).
    if (showAxisLine) {
      _paintAxis(canvas, center, theme);
    }

    // Envelope-derived vocal power (blueprint musicVocals → vocalBody/Air).
    final env = stage.envelopeSource?.sampleAt(Duration(milliseconds: nowMs)) ??
        FoliaEnvelopeSnapshot.zero;
    final vocalPower = math.max(0.0, math.min(1.0, env.vocalBody * 0.5 + env.vocalAir * 0.5));

    // Render center-1 .. center+2 (VisualizerCladdagh.tsx:243-255).
    final renderStart = math.max(0, activeIndex - 1);
    final renderEnd = math.min(lyrics.lines.length - 1, activeIndex + 2);

    // Measure the active line once per frame: every rendered line needs its
    // word offset and orbit follow, and re-deriving it per line would repeat
    // the fractional-index work 4×.
    final activeLine = lyrics.lines[activeIndex];
    final activeGeo = geometryFor(activeLine, size, rx);
    final activeNextStart = activeIndex + 1 < lyrics.lines.length
        ? lyrics.lines[activeIndex + 1].startMs
        : null;
    final activeRenderEnd = claddaghLineRenderEndMs(
      lineEndMs: activeLine.endMs,
      nextLineStartMs: activeNextStart,
    );
    final activeWordOffset = _claddaghWordOffset(
      activeGeo,
      nowMs,
      activeRenderEnd,
    );
    final activeLineProgress = _claddaghPlaybackProgress(
      activeGeo,
      nowMs,
      activeRenderEnd,
    );
    final activeBackOrbitFollow = math.pi *
        _backOrbitFollowRatio *
        (1 - math.pow(1 - activeLineProgress, 1.35));

    // Depth sort: back glyphs (smaller D) first, front glyphs last.
    final all = <(double depth, CladdaghGlyphFrame frame, int index)>[];
    for (var lineIndex = renderStart; lineIndex <= renderEnd; lineIndex++) {
      final line = lyrics.lines[lineIndex];
      final geo = geometryFor(line, size, rx);
      final nextStart = lineIndex + 1 < lyrics.lines.length
          ? lyrics.lines[lineIndex + 1].startMs
          : null;
      final frames = framesForLine(
        geo: geo,
        lineIndex: lineIndex,
        centerIndex: activeIndex,
        nowMs: nowMs,
        lineOffset: lineOffset,
        isChorus: isChorus,
        vocalPower: vocalPower,
        lineStartMs: line.startMs,
        lineEndMs: line.endMs,
        nextLineStartMs: nextStart,
        activeWordOffset: activeWordOffset,
        activeBackOrbitFollow: activeBackOrbitFollow,
        centerVisualLength: activeGeo.visualLength,
      );
      for (final frame in frames) {
        all.add((frame.depth, frame, lineIndex));
      }
    }
    all.sort((a, b) => a.$1.compareTo(b.$1));

    // Paint glyphs. TextPainter is reused per glyph (layout is cached by the
    // geometry pass; here we only paint with the already-decided style).
    var lastStyleKey = '';
    TextPainter? painter;
    for (final entry in all) {
      final frame = entry.$2;
      if (frame.opacity <= 0 || frame.char.isEmpty) continue;
      final font = stage.lyricsFont;
      // Quantised keys only — never a per-frame-varying double — so TextPainter
      // and Shadow/MaskFilter objects are reused across frames.
      final styleKey = '${frame.color.toARGB32()}|${frame.glowRadius}|'
          '${frame.glowAlphaBucket}|${frame.blurSigma}|${frame.scale.toStringAsFixed(2)}';
      if (painter == null || styleKey != lastStyleKey) {
        painter?.dispose();
        final fontSize = 72.0 * font.fontScale * frame.scale;
        final families = claddaghFontFamilies(
          font.fontStyle,
          font.customFontFamily,
          font.fallbackFamilies,
        );
        final shadows = frame.glowRadius > 0 && frame.glowAlphaBucket > 0
            ? _claddaghShadowsFor(frame.color, frame.glowRadius, frame.glowAlphaBucket)
            : null;
        painter = TextPainter(
          text: TextSpan(
            text: frame.char,
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: families.first,
              fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
              fontWeight: _fontWeightForPaint(),
              color: frame.color,
              shadows: shadows,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        );
        lastStyleKey = styleKey;
      }
      painter.layout();

      final position = center + Offset(frame.dx, frame.dy);
      final sigma = frame.blurSigma;
      // Generous bounds: glyphs are rotated up to 38°, so use the diagonal as
      // the layer size; sigma*8 covers ~3σ on each side with margin.
      final extent = math.max(painter.width, painter.height) * 1.6 + sigma * 8.0;
      final rect = Rect.fromCircle(center: position, radius: extent / 2);
      canvas.save();
      if (sigma > 0) {
        // Depth-of-field: RingLine.tsx:437 `blur(Npx)` with N == sigma.
        // saveLayer is scoped to the glyph bounds + padding, not the whole canvas.
        final filter = _claddaghBlurFilters.putIfAbsent(
          sigma,
          () => MaskFilter.blur(BlurStyle.normal, sigma.toDouble()),
        );
        canvas.saveLayer(rect, Paint()..maskFilter = filter);
      }
      canvas.translate(position.dx, position.dy);
      canvas.rotate(frame.tiltDeg * math.pi / 180);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      if (sigma > 0) canvas.restore();
      canvas.restore();
    }
    painter?.dispose();
  }

  FontWeight? _fontWeightForPaint() {
    final w = stage.lyricsFont.fontWeight;
    return w == null ? null : FontWeight(w);
  }

  void _paintAxis(Canvas canvas, Offset center, FoliaTheme theme) {
    final centerNormalTiltDeg = axisTiltDeg;
    final fromColor = theme.primary;
    var toColor = theme.accent;
    if (toColor == fromColor) toColor = theme.secondaryColor;
    if (toColor == fromColor) toColor = Colors.white;

    final colorPower = math.max(bass, vocal);
    final colorDelta = math.max(0, colorPower - 0.02);
    final colorRatio = math.min(1.0, colorDelta / 0.58);
    final mixed = _mixColors(fromColor, toColor, colorRatio, 0.2 + 0.75 * colorRatio);

    final bassSq = bass * bass;
    final scaleX = 1.0 + bassSq * 1.5;
    final scaleY = 1.0 + bassSq * 0.5;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(centerNormalTiltDeg * math.pi / 180);
    // 300×4 line with transparent endpoints: paint a 300px segment with an
    // alpha gradient (20%–80% solid), scaled by bass².
    const lineLength = 300.0;
    const lineHeight = 4.0;
    final rect = Rect.fromLTWH(
      -lineLength / 2,
      -lineHeight / 2,
      lineLength,
      lineHeight,
    );
    final gradient = LinearGradient(
      colors: [
        Colors.transparent,
        mixed.withValues(alpha: mixed.a),
        mixed.withValues(alpha: mixed.a),
        Colors.transparent,
      ],
      stops: const [0, 0.2, 0.8, 1],
    );
    canvas.scale(scaleX, scaleY);
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CladdaghPainter oldDelegate) =>
      oldDelegate.nowMs != nowMs ||
      oldDelegate.bass != bass ||
      oldDelegate.vocal != vocal ||
      oldDelegate.lineOffset != lineOffset ||
      oldDelegate.size != size ||
      oldDelegate.positionX != positionX ||
      oldDelegate.positionY != positionY ||
      oldDelegate.radiusScale != radiusScale ||
      oldDelegate.showAxisLine != showAxisLine ||
      oldDelegate.axisTiltDeg != axisTiltDeg ||
      oldDelegate.stage.theme != stage.theme ||
      oldDelegate.stage.lyricsFont != stage.lyricsFont ||
      oldDelegate.stage.bGroupTunings != stage.bGroupTunings;
}

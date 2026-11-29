import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';

/// Blueprint glowWordVariants.ts:8 — an active word reaches this times its
/// pose scale; glowWordOverlap.ts reserves room for exactly this peak.
const double _glowWordActiveScale = 1.4;
/// Blueprint glowWordOverlap.ts:14 — the passed slow turn is sampled at this
/// many steps, because its widest point can lie between its two end angles.
const int _passedTurnSamples = 8;
/// Blueprint glowWordOverlap.ts:11 — glyphs fill one em of the line box.
const double _glyphHeightEm = 1.0;

/// A word as the blueprint's glowWordOverlap.ts:79-84 sees it: measured box
/// width, transform pose and x offset, all in the same px unit. Public so the
/// overlap math can be unit-tested directly (test/folia_classic_test.dart).
@immutable
class ClassicGlowWordPlacement {
  const ClassicGlowWordPlacement({
    required this.width,
    required this.scale,
    required this.rotate,
    required this.passedRotate,
    required this.dx,
  });

  final double width;
  final double scale;
  final double rotate;
  final double passedRotate;
  final double dx;
}

/// Blueprint glowWordOverlap.ts:51-59 `reachAt`: half-extents of a rotated,
/// scaled word box. Never negative (abs of sin/cos).
({double halfWidth, double halfHeight}) classicGlowReachAt(
  double width,
  double glyphHeight,
  double scale,
  double rotateDeg,
) {
  final radians = rotateDeg * math.pi / 180;
  final cos = math.cos(radians).abs();
  final sin = math.sin(radians).abs();
  return (
    halfWidth: scale * (width * cos + glyphHeight * sin) / 2,
    halfHeight: scale * (glyphHeight * cos + width * sin) / 2,
  );
}

/// Blueprint glowWordOverlap.ts:66-77 `getGlowWordReach`: the widest a word is
/// drawn while visible — active (pose.scale * 1.4 at its rotate) and passed
/// (pose.scale, sampled across its slow turn). Width and fontSize are in the
/// same unit; the result is in that unit too.
({double halfWidth, double halfHeight}) classicGlowWordReach(
  ClassicGlowWordPlacement placement,
  double fontSize,
) {
  final glyphHeight = fontSize * _glyphHeightEm;
  final active = classicGlowReachAt(
    placement.width,
    glyphHeight,
    placement.scale * _glowWordActiveScale,
    placement.rotate,
  );
  var halfWidth = active.halfWidth;
  var halfHeight = active.halfHeight;
  for (var step = 0; step <= _passedTurnSamples; step++) {
    final passed = classicGlowReachAt(
      placement.width,
      glyphHeight,
      placement.scale,
      placement.rotate + placement.passedRotate * step / _passedTurnSamples,
    );
    if (passed.halfWidth > halfWidth) halfWidth = passed.halfWidth;
    if (passed.halfHeight > halfHeight) halfHeight = passed.halfHeight;
  }
  return (halfWidth: halfWidth, halfHeight: halfHeight);
}

/// Blueprint glowWordOverlap.ts:96-109 `getGlowWordPairGap`: how much space two
/// neighbouring layout boxes need so their drawings only just do not meet.
/// LTR only (classic is an LTR `Row`); a positive x moves a drawing toward the
/// next word, so `first.dx - second.dx` is the toward-each-other term.
double classicGlowWordPairGap(
  ClassicGlowWordPlacement first,
  ClassicGlowWordPlacement second,
  double fontSize,
) {
  final firstReach = classicGlowWordReach(first, fontSize);
  final secondReach = classicGlowWordReach(second, fontSize);
  final towardEachOther = first.dx - second.dx;
  return (firstReach.halfWidth - first.width / 2) +
      (secondReach.halfWidth - second.width / 2) +
      towardEachOther;
}

/// Canvas.measureText replacement (blueprint glowWordOverlap.ts:21-34, same
/// shape as partita_stage.dart:255-263): measure one word at the rendering
/// style so the reserved gap matches the actually drawn advance.
double measureClassicWordWidth(String text, TextStyle style) {
  if (text.isEmpty) return 0;
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  return painter.width;
}

/// Per-word geometry that never changes within a line: text, timing, the
/// seeded pose and the measured advance. Computed once per (line, fontSize)
/// and reused every frame so build() only evaluates cheap per-frame motion.
class _ClassicWordLayout {
  const _ClassicWordLayout({
    required this.text,
    required this.startMs,
    required this.endMs,
    required this.rotate,
    required this.passedRotate,
    required this.scale,
    required this.dx,
    required this.dy,
    required this.width,
  });

  final String text;
  final int startMs;
  final int endMs;
  final double rotate;
  final double passedRotate;
  final double scale;
  final double dx;
  final double dy;
  final double width;

  ClassicGlowWordPlacement get placement => ClassicGlowWordPlacement(
        width: width,
        scale: scale,
        rotate: rotate,
        passedRotate: passedRotate,
        dx: dx,
      );
}

class _ClassicLayout {
  const _ClassicLayout({
    required this.words,
    required this.fontFamilies,
    required this.glyphFont,
  });

  final List<_ClassicWordLayout> words;
  final List<String> fontFamilies;
  /// The font size the words are actually painted at (after lyricsFont scale),
  /// used as the single px unit for reach / gap math.
  final double glyphFont;
}

/// Classic（流光）stage — the blueprint's default visualizer mode
/// (src/types/visualizerModes.ts DEFAULT_VISUALIZER_MODE='classic').
///
/// Ported from src/components/visualizer/classic/Visualizer.tsx and the
/// shared GlowWord.tsx / wordGlow.ts. One centred line, words light up
/// one by one with three states:
///   waiting — opacity 0, scale 0.5, blurred
///   active  — opacity 1, scale 1.4, sharp, active colour + a glow that
///             ramps 0 -> 1 -> 0 across the word's window
///   passed  — opacity 0.82, base colour
/// The word becomes active 0.15s before its start (lookahead) and stays
/// active until its end. Motion is a pure function of the playback
/// clock, so seeks and pauses stay exact.
class ClassicStageWidget extends StatefulWidget {
  const ClassicStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<ClassicStageWidget> createState() => _ClassicStageState();
}

class _ClassicStageState extends State<ClassicStageWidget>
    with SingleTickerProviderStateMixin {
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestAnalysis;

  late final Ticker _ticker;

  // Clock anchor: playback time + wall time, frozen while paused.
  static const int _maxBackwardJumpMs = 1500;
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;

  // Classic tuning now comes from stage.classicTuning (see sonnet_tuning.dart:
  // ClassicTuning), read every frame so drawer edits take effect immediately:
  //   enableWordRotation, breathingFloatMultiplier, useLegacyLayout,
  //   wordSpacing, avoidOverlap.
  // Legacy fixed gap '0.8rem' (blueprint Visualizer.tsx:292, rem = 16).
  static const double _legacyGapPx = 12.8;

  // Glow radii by render profile: normal [20, 40] (wordGlow.ts:61-67).
  static const double _wordLookaheadMs = 150;

  // Layout cache: word segmentation, seeded poses and font styles are
  // pure geometry that stays constant across frames of the same line.
  // Mirrors sonnet_stage.dart:_layoutCache so build() only evaluates
  // per-frame motion instead of re-splitting/re-measuring the line.
  final Map<String, _ClassicLayout> _layoutCache = {};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestAnalysis = frame;
    });
  }

  @override
  void didUpdateWidget(covariant ClassicStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Segmentation, seeded poses and font families are baked into the
    // layout cache — drop it when their inputs change (sonnet_stage.dart:470).
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.lyricsFont != widget.stage.lyricsFont ||
        oldWidget.stage.classicTuning != widget.stage.classicTuning) {
      _layoutCache.clear();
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
    final wall = DateTime.now().millisecondsSinceEpoch;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      final backwardJump = _anchorMs - raw;
      if (backwardJump <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (_pendingBackwardRawMs == null) {
        _pendingBackwardRawMs = raw;
      } else if (raw >= _pendingBackwardRawMs! &&
          raw - _pendingBackwardRawMs! <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (raw > _anchorMs) {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      } else if (raw < _anchorMs - _maxBackwardJumpMs) {
        _pendingBackwardRawMs = raw;
      } else {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      }
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs + (wall - _anchorWallMs);
  }

  // Blueprint Visualizer.tsx:266 `random`: frac(sin(seed + offset)*10000).
  // [seed] is the line start (ms), [offset] folds the word index and role.
  static double _seededRandom(double seed, double offset) {
    final x = math.sin(seed + offset) * 10000;
    return x - x.floor();
  }

  // Font helpers copied from sonnet_stage.dart (private, not importable).
  String _fontFamilyForStyle(String style) {
    if (style == 'serif') return 'Noto Serif CJK SC';
    if (style == 'mono') return 'monospace';
    return kPlayerFontFallback.first;
  }

  List<String> _fontFamilies(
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
    add(_fontFamilyForStyle(style));
    for (final family in kPlayerFontFallback) {
      add(family);
    }
    for (final family in extraFallbacks) {
      add(family);
    }
    return families;
  }

  TextStyle _applyLyricsFont(TextStyle base, List<String> families) {
    final font = widget.stage.lyricsFont;
    final baseColor = base.color;
    return base.copyWith(
      fontSize: base.fontSize == null ? null : base.fontSize! * font.fontScale,
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: font.fontWeight == null
          ? base.fontWeight
          : FontWeight(font.fontWeight!),
      color: baseColor?.withValues(
        alpha: baseColor.a * font.lyricsOpacity,
      ),
    );
  }

  /// Returns the cached geometry for a line. Keyed by the line's timing
  /// plus the font scale (fontSize), so a seek to a different line or a
  /// font change recomputes once, then every frame reuses it.
  _ClassicLayout _layoutFor(KaraokeLyricLine line, double fontSize) {
    final font = widget.stage.lyricsFont;
    final key = '${line.startMs}-${line.endMs}-${fontSize.round()}';
    final cached = _layoutCache[key];
    if (cached != null) return cached;

    final families = _fontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    // Seed and pose follow blueprint Visualizer.tsx:266-269: each word gets
    // its own keyframe-ish offsets derived from sin(seed + i + offset)*1e4,
    // not just line.startMs. `enableRotation` still honours ClassicTuning.
    final seed = line.startMs.toDouble();
    final words = sonnetWordsForLine(line, limitMs: line.endMs);
    final enableRotation = widget.stage.classicTuning.enableWordRotation;
    // Blueprint Visualizer.tsx:235-236 (default mode is neither calm nor
    // chaotic): baseSpread 20px, baseRotate 5deg.
    const baseSpread = 20.0;
    const baseRotate = 5.0;
    // Measured at the rendering style, so the reserved glow reach matches
    // the actually drawn advance rather than a font-size guess.
    final measureStyle = _applyLyricsFont(
      TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
      families,
    );

    final layouts = <_ClassicWordLayout>[];
    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final rotate = enableRotation
          ? (_seededRandom(seed, i + 3) - 0.5) * 2 * baseRotate
          : 0.0;
      // Blueprint Visualizer.tsx:268-269 passedRotate: ±22.5deg. The passed
      // glow turn samples across this whole range (getGlowWordReach).
      final passedRotate = enableRotation
          ? (_seededRandom(seed, i + 8) - 0.5) * 45
          : 0.0;
      // Blueprint Visualizer.tsx:269 offset.x = (rand(1)-0.5)*baseSpread*2,
      // offset.y uses rand(2).
      final dx = (_seededRandom(seed, i + 1) - 0.5) * 2 * baseSpread;
      final dy = (_seededRandom(seed, i + 2) - 0.5) * 2 * baseSpread;
      // Blueprint Visualizer.tsx:267 default-mode scale: 1.1 + rand(4)*0.2.
      final scale = 1.1 + _seededRandom(seed, i + 4) * 0.2;
      layouts.add(_ClassicWordLayout(
        text: word.text,
        startMs: word.startMs,
        endMs: word.endMs,
        rotate: rotate,
        passedRotate: passedRotate,
        scale: scale,
        dx: dx,
        dy: dy,
        width: measureClassicWordWidth(word.text, measureStyle),
      ));
    }
    final layout = _ClassicLayout(
      words: layouts,
      fontFamilies: families,
      glyphFont: fontSize,
    );
    _layoutCache[key] = layout;
    return layout;
  }

  /// The word's three-state animation, mirroring GlowWord.tsx + wordGlow.ts.
  /// [poseScale] is the word's seeded resting scale (blueprint pose.scale,
  /// 1.1..1.3); the active peak is poseScale * 1.4, which is exactly the
  /// scale [classicGlowWordReach] reserves room for.
  ({double opacity, double scale, double glowAlpha, bool isActive}) _wordFrame(
    int nowMs,
    int startMs,
    int endMs,
    double poseScale,
  ) {
    final activeStart = startMs - _wordLookaheadMs.toInt();
    if (nowMs >= activeStart && nowMs <= endMs) {
      final span = math.max(1, endMs - activeStart);
      final progress = ((nowMs - activeStart) / span).clamp(0.0, 1.0);
      // Glow ramps 0 -> 1 -> 0 across the active window.
      final glowAlpha = math.sin(progress * math.pi);
      // Smoothly grow into (and shrink out of) the peak poseScale*1.4 so
      // the jump can't overlap a neighbour and read as stacked text.
      final scale = poseScale * (1.0 + 0.4 * math.sin(progress * math.pi));
      return (opacity: 1.0, scale: scale, glowAlpha: glowAlpha, isActive: true);
    }
    if (nowMs > endMs) {
      // Passed words rest at their pose scale (blueprint glowWordVariants).
      return (opacity: 0.82, scale: poseScale, glowAlpha: 0.0, isActive: false);
    }
    return (opacity: 0.0, scale: 0.5, glowAlpha: 0.0, isActive: false);
  }

  /// Horizontal gap before [word], i.e. marginRight of [prev] (blueprint
  /// Visualizer.tsx:292-331). Both words are already mounted layouts, so the
  /// measured advance and seeded pose are cached — no TextPainter in build.
  double _wordGapPx(
    _ClassicWordLayout prev,
    _ClassicWordLayout word,
    double fontSize,
  ) {
    final tuning = widget.stage.classicTuning;
    if (tuning.useLegacyLayout) return _legacyGapPx;

    final multiplier = tuning.wordSpacing;
    final gap = 0.05 * fontSize;
    // Visualizer.tsx:311-316: scale overflow of both words + relative x
    // offset, widened by the spacing slider.
    final overflowPrev = prev.width * (prev.scale * _glowWordActiveScale - 1) / 2;
    final overflowWord = word.width * (word.scale * _glowWordActiveScale - 1) / 2;
    final xOffsetDiff = prev.dx - word.dx;
    final calculated =
        (overflowPrev + overflowWord + xOffsetDiff + gap) * multiplier;
    // Visualizer.tsx:317: default-mode floor (0.12rem) so a slider pulled
    // left can never close the gap below a readable minimum.
    final minMargin = 0.12 * fontSize * multiplier;
    var margin = math.max(minMargin, calculated);

    // Visualizer.tsx:320-324: with avoidOverlap, also reserve the true
    // drawn reach (rotation + passed slow turn sampled across 8 steps).
    if (tuning.avoidOverlap) {
      margin = math.max(
        margin,
        classicGlowWordPairGap(prev.placement, word.placement, fontSize) +
            gap,
      );
    }
    return margin;
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    final lyrics = widget.stage.lyrics;
    if (lyrics.lines.isEmpty) return const SizedBox.shrink();

    final theme = widget.stage.theme.resolveForBrightness(
      Theme.of(context).brightness,
    );
    final lineIndex = lyrics.activeIndex(Duration(milliseconds: nowMs));
    final line = lyrics.lines[lineIndex];
    if (line.text.isEmpty) return const SizedBox.shrink();

    final baseColor = theme.primary;
    final analysis = _latestAnalysis;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 800.0;
        // clamp(2.25rem, 6vw, 4.5rem) with rem = 16, scaled by lyricsFontScale.
        final fontScale = widget.stage.lyricsFont.fontScale;
        final minFont = 2.25 * 16 * fontScale;
        final maxFont = 4.5 * 16 * fontScale;
        final prefFont = 6 * width / 100 * fontScale;
        final fontSize = prefFont.clamp(minFont, maxFont);

        // Segmentation, seeded poses and font families are cached per line;
        // every frame below only computes cheap time-based motion.
        final layout = _layoutFor(line, fontSize);
        final words = layout.words;
        if (words.isEmpty) return const SizedBox.shrink();
        final fontFamilies = layout.fontFamilies;
        // Reach / gap math uses the same px unit the glyphs are painted at.
        final glyphFont = layout.glyphFont;

        // Whole-line breathing float: y [0, -d, 0, d*0.45, 0], 7s loop.
        // multiplier <= 0 disables breathing (blueprint Visualizer.tsx:360).
        final breathMul = widget.stage.classicTuning.breathingFloatMultiplier;
        final d = 14.0 * breathMul;
        final phase = ((nowMs % 7000) / 7000).toDouble();
        final floatY = breathMul <= 0 ? 0.0 : _breathingOffset(phase, d);

        // Audio-driven glow: beat/vocal brighten the halo alpha only. The
        // blur radius stays fixed so the glyph is never re-rasterized per
        // frame (blueprint wordGlow.ts:68-95: the text-shadow string is set
        // once and opacity carries the ramp).
        final audioEnergy = analysis == null
            ? 0.0
            : math.min(1.0, analysis.beatImpact * 1.25) * 0.24 +
                math.min(1.0, analysis.bands.vocal * 1.6) * 0.2;

        final children = <Widget>[];
        _ClassicWordLayout? prevMounted;
        for (var i = 0; i < words.length; i++) {
          final word = words[i];
          final frame = _wordFrame(
            nowMs,
            word.startMs,
            word.endMs,
            word.scale,
          );
          // A waiting word is fully transparent (opacity 0); do not
          // mount it so it can't be hit-tested or found.
          if (frame.opacity <= 0) continue;
          // Blueprint glowWordVariants.ts:29/42: active sits at its base
          // rotate; passed words settle into rotate + passedRotate (slow
          // turn). classicGlowWordReach sampled this whole range already.
          final drawRotate = frame.isActive
              ? word.rotate
              : word.rotate + word.passedRotate;
          if (prevMounted != null) {
            children.add(SizedBox(
              width: _wordGapPx(prevMounted, word, glyphFont),
            ));
          }
          prevMounted = word;
          final activeColor = resolveFoliaWordColor(
            word.text,
            theme.wordColors,
            theme.accent,
          );
          final color = frame.isActive ? activeColor : baseColor;

          // Single, tightly-scoped glow — two large blur shadows used to
          // smear neighbouring words into a stacked blob (sonnet_stage.dart:1987
          // uses one sonnetGlowBlur shadow). blur scales with the font size.
          final List<Shadow>? shadows = frame.glowAlpha > 0
              ? [
                  Shadow(
                    color: activeColor.withValues(
                      alpha: math.min(1.0, frame.glowAlpha * (0.28 + audioEnergy)),
                    ),
                    // Fixed radius (blueprint wordGlow.ts:61-64, 68-95):
                    // only the alpha follows the pulse, never the blur, so
                    // the shadow string is stable and the glyph is not
                    // re-rasterized every frame.
                    blurRadius: math.max(12, fontSize * 0.18),
                  ),
                ]
              : null;

          final styled = _applyLyricsFont(
            TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
              shadows: shadows,
            ),
            fontFamilies,
          );

          children.add(Opacity(
            key: ValueKey(word.startMs),
            opacity: frame.opacity,
            child: Transform.translate(
              offset: Offset(word.dx, word.dy),
              child: Transform.rotate(
                angle: drawRotate * math.pi / 180,
                child: Transform.scale(
                  scale: frame.scale,
                  child: Text(word.text, style: styled),
                ),
              ),
            ),
          ));
        }

        return Center(
          child: Transform.translate(
            offset: Offset(0, floatY),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: children,
            ),
          ),
        );
      },
    );
  }

  static double _breathingOffset(double phase, double d) {
    // Keyframes at t = 0, .25, .5, .75, 1 -> 0, -d, 0, d*0.45, 0.
    if (phase < 0.25) return -d * (phase / 0.25);
    if (phase < 0.5) return -d * (1 - (phase - 0.25) / 0.25);
    if (phase < 0.75) return d * 0.45 * ((phase - 0.5) / 0.25);
    return d * 0.45 * (1 - (phase - 0.75) / 0.25);
  }
}

/// Registers the classic stage style with the Folia registry.
FoliaStageStyle classicStageStyle() => FoliaStageStyle(
      id: 'classic',
      label: '流光',
      builder: (c, s) => ClassicStageWidget(stage: s),
    );

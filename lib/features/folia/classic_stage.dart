import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';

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

  // Blueprint classic tuning defaults (types.ts:483-498 / tuning.ts).
  static const bool _enableWordRotation = true;
  static const double _breathingFloatMultiplier = 1;
  static const double _wordSpacing = 0.7;

  // Glow radii by render profile: normal [20, 40] (wordGlow.ts:61-67).
  static const double _glowInner = 20;
  static const double _glowOuter = 40;
  static const double _wordLookaheadMs = 150;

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

  // Blueprint seededRandom(seed, offset): sin(seed*1000 + offset)*10000, frac.
  static double _seededRandom(int seed, double offset) {
    final x = math.sin(seed * 1000 + offset) * 10000;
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

  TextStyle _applyLyricsFont(TextStyle base) {
    final font = widget.stage.lyricsFont;
    final families = _fontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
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

  /// The word's three-state animation, mirroring GlowWord.tsx + wordGlow.ts.
  /// Returns (opacity, scale, glowAlpha, isActive).
  ({double opacity, double scale, double glowAlpha, bool isActive}) _wordFrame(
    int nowMs,
    int startMs,
    int endMs,
  ) {
    final activeStart = startMs - _wordLookaheadMs.toInt();
    if (nowMs >= activeStart && nowMs <= endMs) {
      final span = math.max(1, endMs - activeStart);
      final progress = ((nowMs - activeStart) / span).clamp(0.0, 1.0);
      // Glow ramps 0 -> 1 -> 0 across the active window.
      final glowAlpha = math.sin(progress * math.pi);
      return (opacity: 1.0, scale: 1.4, glowAlpha: glowAlpha, isActive: true);
    }
    if (nowMs > endMs) {
      return (opacity: 0.82, scale: 1.0, glowAlpha: 0.0, isActive: false);
    }
    return (opacity: 0.0, scale: 0.5, glowAlpha: 0.0, isActive: false);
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

    final words = sonnetWordsForLine(line, limitMs: line.endMs);
    if (words.isEmpty) return const SizedBox.shrink();

    final seed = line.startMs;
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

        // Whole-line breathing float: y [0, -d, 0, d*0.45, 0], 7s loop.
        final d = 14.0 * _breathingFloatMultiplier;
        final phase = ((nowMs % 7000) / 7000).toDouble();
        final floatY = _breathingOffset(phase, d);

        // Audio-driven glow: beat/vocal brighten the halo scale/opacity.
        final audioEnergy = analysis == null
            ? 0.0
            : math.min(1.0, analysis.beatImpact * 1.25) * 0.24 +
                math.min(1.0, analysis.bands.vocal * 1.6) * 0.2;
        final glowScale = 1.0 + audioEnergy;

        final children = <Widget>[];
        for (var i = 0; i < words.length; i++) {
          final word = words[i];
          final frame = _wordFrame(nowMs, word.startMs, word.endMs);
          // A waiting word is fully transparent (opacity 0); do not
          // mount it so it can't be hit-tested or found.
          if (frame.opacity <= 0) continue;
          if (children.isNotEmpty) {
            children.add(SizedBox(width: fontSize * 0.05 * _wordSpacing));
          }
          final activeColor = resolveFoliaWordColor(
            word.text,
            theme.wordColors,
            theme.accent,
          );
          final color = frame.isActive ? activeColor : baseColor;

          // Deterministic pose (seed = line start time).
          final rotate = _enableWordRotation
              ? (_seededRandom(seed, i * 2.3 + 1) - 0.5) * 10
              : 0.0;
          final dx = (_seededRandom(seed, i * 3.1 + 2) - 0.5) * 40;
          final dy = (_seededRandom(seed, i * 4.7 + 3) - 0.5) * 40;

          final shadows = <Shadow>[];
          if (frame.glowAlpha > 0) {
            final glowA = math.min(1.0, frame.glowAlpha * (0.28 + audioEnergy));
            shadows.add(Shadow(
              color: activeColor.withValues(alpha: glowA),
              blurRadius: _glowInner * glowScale,
            ));
            shadows.add(Shadow(
              color: activeColor.withValues(alpha: glowA * 0.8),
              blurRadius: _glowOuter * glowScale,
            ));
          }

          final styled = _applyLyricsFont(TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: color,
            shadows: shadows.isEmpty ? null : shadows,
          ));

          children.add(Opacity(
            opacity: frame.opacity,
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.rotate(
                angle: rotate * math.pi / 180,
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

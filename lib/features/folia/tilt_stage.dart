import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';
import 'sonnet_tuning.dart';

/// Tilt（倾诉）stage, ported from the Folia blueprint
/// (src/components/visualizer/tilt/VisualizerTilt.tsx).
///
/// The current line is split into 1–4 segments; at most one segment
/// is rendered tilted (italic, w300, offset), the rest stay level.
/// Every character pulses with a sin(progress·π) scale and the whole
/// line leans from the audio envelopes (sway on low-mid, reveal on
/// vocal). All motion is a pure function of the playback clock, so
/// seeks/pauses are exact.

const List<double> _kLineThresholds = <double>[0.45, 1.05, 1.7];

const double _kCharRefLength = 20;
const double _kLogOffset = 4;

class TiltStageWidget extends StatefulWidget {
  const TiltStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<TiltStageWidget> createState() => _TiltStageState();
}

class _TiltStageState extends State<TiltStageWidget>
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

  int _lineCount(String text, int seed) {
    final charCount = text.runes.length;
    if (charCount == 0) return 1;
    final normalized =
        math.log(charCount + _kLogOffset) / math.log(_kCharRefLength + _kLogOffset);
    final jitter = _seededRandom(seed, 1) * 0.6 + 0.7;
    final score = normalized * jitter * widget.stage.tiltTuning.splitProbability;
    for (var i = 0; i < _kLineThresholds.length; i++) {
      if (score < _kLineThresholds[i]) return i + 1;
    }
    return 4;
  }

  // Splits ordered words into [count] roughly equal contiguous segments.
  static List<List<SonnetWord>> _splitWords(List<SonnetWord> words, int count) {
    if (words.isEmpty) return const [];
    final n = math.min(count, words.length);
    final base = words.length ~/ n;
    final extra = words.length % n;
    final result = <List<SonnetWord>>[];
    var from = 0;
    for (var i = 0; i < n; i++) {
      final size = base + (i < extra ? 1 : 0);
      result.add(words.sublist(from, from + size));
      from += size;
    }
    return result;
  }

  // At most one segment per line is tilted (blueprint finalTiltIndex).
  int _tiltIndex(int seed, int segmentCount) {
    if (segmentCount == 0) return -1;
    final candidates = <int>[];
    for (var i = 0; i < segmentCount; i++) {
      if (_seededRandom(seed, 100.0 + i) <
          widget.stage.tiltTuning.tiltStyleProbability) {
        candidates.add(i);
      }
    }
    if (candidates.isEmpty) return -1;
    return candidates[(_seededRandom(seed, 200) * candidates.length).floor()];
  }

  // Blueprint getColors(): normal/tilt ink per colorScheme. Keyword colours
  // from _charColor still take priority over whatever base is chosen here.
  ({Color normal, Color tilt}) _tiltColors(FoliaTheme theme) {
    final accent = theme.accent;
    final primary = theme.primary;
    switch (widget.stage.tiltTuning.colorScheme) {
      case TiltColorScheme.swap:
        // Blueprint swap: normal = accentColor || primaryColor, tilt = primary.
        // Our theme always has an accent, so normal = accent, tilt = primary.
        return (normal: accent, tilt: primary);
      case TiltColorScheme.primaryAll:
        return (normal: primary, tilt: primary);
      case TiltColorScheme.accentAll:
      case TiltColorScheme.defaultScheme:
        // Blueprint default and accentAll share the same accent ink
        // (accentColor || primaryColor); we carry an accent, so both are accent.
        return (normal: accent, tilt: accent);
    }
  }

  // Blueprint getCharPulseIntensity: sin(progress·π) over the char window.
  static double _pulseIntensity(int nowMs, int startMs, int endMs) {
    if (nowMs < startMs) return 0;
    final duration = (endMs - startMs).clamp(200, 900).toDouble();
    final elapsed = nowMs - startMs;
    if (elapsed <= duration) {
      return math.sin((elapsed / duration) * math.pi);
    }
    final after = elapsed - duration;
    final ramp = duration * 1.2;
    if (after >= ramp) return 0;
    return 0.25 * (1 - after / ramp);
  }

  static double _brightness(Color color) =>
      0.299 * color.r + 0.587 * color.g + 0.114 * color.b;

  Color _charColor(String char, Color base, FoliaTheme theme) {
    final resolved = resolveFoliaWordColor(
      char,
      theme.wordColors,
      base,
    );
    if (_brightness(resolved) > 0.9) {
      // Washed-out (near-white) keyword: fall back to the accent ink
      // so the character stays legible on light themes.
      return theme.accent;
    }
    return resolved;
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

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    final lyrics = widget.stage.lyrics;
    if (lyrics.lines.isEmpty) return const SizedBox.shrink();

    final theme = widget.stage.theme.resolveForBrightness(
      Theme.of(context).brightness,
    );
    final tiltColors = _tiltColors(theme);
    final lineIndex = lyrics.activeIndex(Duration(milliseconds: nowMs));
    final line = lyrics.lines[lineIndex];

    final words = sonnetWordsForLine(line, limitMs: line.endMs);
    if (words.isEmpty) return const SizedBox.shrink();

    final seed = widget.stage.songId.hashCode ^ line.startMs;
    final segmentCount = _lineCount(line.text, seed);
    final segments = _splitWords(words, segmentCount);
    final tiltIndex = _tiltIndex(seed, segments.length);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 800.0;
        final baseFont = math.min(width * 0.06875, 90.0).clamp(50.0, 90.0);

        // Whole-line lean from the audio envelopes.
        final analysis = _latestAnalysis;
        final swayLevel = analysis == null
            ? 0.0
            : (analysis.bands.lowMid + analysis.bands.mid) * 0.5 +
                analysis.beatImpact * 0.3;
        final revealLevel = analysis == null ? 0.0 : analysis.bands.vocal;
        final leanDegrees =
            math.min(1.0, swayLevel * 1.6) * 2.1 +
            math.min(1.0, revealLevel * 1.5) * 2.0 *
                (0.12 + math.min(1.0, swayLevel) * 0.88);
        final angle = leanDegrees * math.pi / 180;

        final segmentsWidgets = <Widget>[];
        for (var si = 0; si < segments.length; si++) {
          final isTilt = si == tiltIndex;
          final segment = segments[si];
          final segmentFont = baseFont * (isTilt ? 0.96 : 1.0);
          final children = <Widget>[];
          for (var ci = 0; ci < segment.length; ci++) {
            final word = segment[ci];
            // Hidden until the character's window approaches.
            if (nowMs < word.startMs - 250) continue;
            final pulse = _pulseIntensity(nowMs, word.startMs, word.endMs);
            final scale = 1 + pulse * (isTilt ? 0.18 : 0.15);
            final yOffset = isTilt && ci.isEven ? segmentFont / 6 : 0.0;
            final charText = word.text;
            // Base ink comes from colorScheme (blueprint getColors). Keyword
            // colours, when a theme supplies them, still win via _charColor.
            final color = isTilt ? tiltColors.tilt : tiltColors.normal;
            final styled = _applyLyricsFont(
              TextStyle(
                fontSize: segmentFont,
                color: _charColor(charText, color, theme),
                fontWeight: isTilt ? FontWeight.w300 : FontWeight.w400,
                fontStyle: isTilt ? FontStyle.italic : FontStyle.normal,
                letterSpacing: segmentFont * (isTilt ? 0.15 : 0.08),
              ),
            );
            children.add(
              Transform.translate(
                offset: Offset(0, yOffset),
                child: Transform.scale(scale: scale, child: Text(charText, style: styled)),
              ),
            );
          }
          if (children.isEmpty) continue;
          segmentsWidgets.add(
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: children,
            ),
          );
        }

        if (segmentsWidgets.isEmpty) return const SizedBox.shrink();

        return Center(
          child: Transform.rotate(
            angle: angle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: segmentsWidgets,
            ),
          ),
        );
      },
    );
  }
}

/// Registers the tilt stage style with the Folia registry.
FoliaStageStyle tiltStageStyle() => FoliaStageStyle(
      id: 'tilt',
      label: '倾诉',
      builder: (c, s) => TiltStageWidget(stage: s),
    );

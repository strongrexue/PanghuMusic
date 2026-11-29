import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';

/// Partita（云阶）stage — the blueprint's "staircase" lyric visualizer
/// (src/types/visualizerModes.ts:30, entry.tsx:14, zh-CN.ts:2437 "云阶").
///
/// Ported from src/components/visualizer/partita/VisualizerPartita.tsx and
/// partitaLayout.ts. The active line is split into uneven chunks, each chunk
/// is a staggered row (even rows left, odd rows right) with a deterministic
/// vertical bias, rotation and scale. Words light up with the same three
/// states as classic (waiting / active / passed), with a per-word glow.
///
/// Blueprint inputs that have no Flutter counterpart are noted inline:
///   - theme.animationIntensity drives the chaotic jitter/rotation; FoliaTheme
///     has no such field, so [_chaotic] defaults to true to preserve the
///     style's signature stagger (the blueprint default theme is normal, but
///    云阶's whole point is the手写乐谱 feel).
///   - canvas.measureText is replaced by TextPainter in [_measureWidth].
class PartitaStageWidget extends StatefulWidget {
  const PartitaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<PartitaStageWidget> createState() => _PartitaStageState();
}

class _PartitaStageState extends State<PartitaStageWidget>
    with SingleTickerProviderStateMixin {
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestAnalysis;

  late final Ticker _ticker;

  // Clock anchor: playback time + wall time, frozen while paused (same as
  // classic_stage.dart / sonnet_stage.dart).
  static const int _maxBackwardJumpMs = 1500;
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;

  // PartitaTuning defaults (blueprint types.ts:519-534 / partitaLayout.ts).
  static const double _staggerMin = 20;
  static const double _staggerMax = 100;
  static const bool _showGuideLines = true;
  // blueprint theme.animationIntensity; FoliaTheme has no such field.
  static const bool _chaotic = true;

  static const double _rowHeight = 100;
  static const double _wordLookaheadMs = 150;
  static const int _breathingPeriodMs = 7000;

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

  /// Blueprint seededRandom(seed, offset): sin(seed*1000 + offset)*10000, frac.
  static double _seededRandom(int seed, double offset) {
    final x = math.sin(seed * 1000 + offset) * 10000;
    return x - x.floor();
  }

  // ---- font helpers (mirror classic_stage.dart / still_stage.dart) ----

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
      color: baseColor?.withValues(alpha: baseColor.a * font.lyricsOpacity),
    );
  }

  /// canvas.measureText replacement (blueprint partitaTextWidth.ts):
  /// measure one chunk's text at the rendering font size.
  double _measureWidth(String text, TextStyle style) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  /// Uneven chunk split (blueprint partitaLayout.ts splitIntoChunks):
  /// distribute [words] into [rowCount] rows with jittered, non-equal lengths.
  List<List<SonnetWord>> _splitIntoChunks(
    List<SonnetWord> words,
    int rowCount,
    double Function(double) rand,
  ) {
    // A row per word at most — the height-derived row count may exceed the
    // number of words on a short line (blueprint splits by available height).
    final effectiveRows = math.min(rowCount, words.length);
    final chunks = <List<SonnetWord>>[];
    var remaining = words.length;
    var remainingChunks = effectiveRows;
    var index = 0;

    for (var c = 0; c < effectiveRows; c++) {
      if (remaining <= 0) break;
      final isLast = c == effectiveRows - 1;
      final avg = remaining / remainingChunks;
      int length;
      if (isLast) {
        length = remaining;
      } else {
        final max = (avg * 1.5).ceil();
        final jitter = (rand(c * 3.7 + 5) - 0.5) * avg;
        length = math.max(1, math.min(max, (avg + jitter).round()));
        // Leave at least one word for each of the remaining chunks.
        length = math.max(1, math.min(length, remaining - (remainingChunks - 1)));
      }
      length = math.min(length, remaining);
      chunks.add(words.sublist(index, index + length));
      index += length;
      remaining -= length;
      remainingChunks--;
    }
    return chunks.where((chunk) => chunk.isNotEmpty).toList();
  }

  /// Three-state word animation, mirroring classic's GlowWord timing:
  /// waiting (opacity 0), active (opacity 1, scale 1.4, glow 0→1→0),
  /// passed (opacity 0.82, base colour).
  ({double opacity, double scale, double glowAlpha, bool isActive}) _wordFrame(
    int nowMs,
    int startMs,
    int endMs,
  ) {
    final activeStart = startMs - _wordLookaheadMs.toInt();
    if (nowMs >= activeStart && nowMs <= endMs) {
      final span = math.max(1, endMs - activeStart);
      final progress = ((nowMs - activeStart) / span).clamp(0.0, 1.0);
      final glowAlpha = math.sin(progress * math.pi);
      return (opacity: 1.0, scale: 1.4, glowAlpha: glowAlpha, isActive: true);
    }
    if (nowMs > endMs) {
      return (opacity: 0.82, scale: 1.0, glowAlpha: 0.0, isActive: false);
    }
    return (opacity: 0.0, scale: 0.5, glowAlpha: 0.0, isActive: false);
  }

  static double _breathingOffset(double phase, double d) {
    if (phase < 0.25) return -d * (phase / 0.25);
    if (phase < 0.5) return -d * (1 - (phase - 0.25) / 0.25);
    if (phase < 0.75) return d * 0.45 * ((phase - 0.5) / 0.25);
    return d * 0.45 * (1 - (phase - 0.75) / 0.75);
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 1200.0;
        final height = constraints.maxHeight.isFinite ? constraints.maxHeight : 800.0;

        // clamp(2.5rem, 5.5vw, 4.5rem) × lyricsFontScale (rem = 16px).
        final fontScale = widget.stage.lyricsFont.fontScale;
        final fontPx = math.max(40.0, math.min(width * 0.055, 72.0)) * fontScale;

        final seed = line.startMs;
        double rand(double offset) => _seededRandom(seed, offset);

        // Height decides the row count; >40 graphemes shrink globally (legacy).
        final availableHeight = height * 0.65;
        final rowCount = math.max(1, (availableHeight / _rowHeight).floor());
        final chunks = _splitIntoChunks(words, rowCount, rand);

        final phase = (nowMs % _breathingPeriodMs) / _breathingPeriodMs;
        final floatY = _breathingOffset(phase, 12.0);

        final audioEnergy = _latestAnalysis == null
            ? 0.0
            : math.min(1.0, _latestAnalysis!.beatImpact * 1.25) * 0.24;

        final halfViewport = width / 2 - 4;
        final rows = <Widget>[];

        for (var r = 0; r < chunks.length; r++) {
          final chunk = chunks[r];
          if (chunk.isEmpty) continue;

          final chunkText = chunk.map((w) => w.text).join();
          final graphemeCount =
              chunkText.replaceAll(RegExp(r'\s+'), '').runes.length;
          final rowBias = r - (chunks.length - 1) / 2;
          final isLeft = r % 2 == 0;

          final staggerMagnitude =
              _staggerMin + rand(r * 7.13 + 1) * (_staggerMax - _staggerMin);
          var scale =
              (_chaotic ? 1.0 + math.min(graphemeCount * 0.01, 0.05) : 1.0) *
                  (0.8 + rand(r * 7.13 + 2) * 0.9);

          // TextPainter-based width guard: on narrow screens, shrink the
          // stagger so the chunk stays inside the viewport.
          final measured = _measureWidth(
            chunkText,
            _applyLyricsFont(TextStyle(
              fontSize: fontPx,
              fontWeight: FontWeight.w700,
            )),
          );
          final halfRow = measured / 2 + 24;
          var staggerX = staggerMagnitude * (isLeft ? -1.0 : 1.0);
          final cap = halfViewport - halfRow * scale - 12;
          if (cap < staggerX.abs()) {
            staggerX = math.max(0.0, cap) * (isLeft ? -1.0 : 1.0);
          }

          final rotate = _chaotic ? (isLeft ? -3.0 : 3.0) : 0.0;
          final y = rowBias * 2.5;

          final wordWidgets = <Widget>[];
          for (var i = 0; i < chunk.length; i++) {
            final word = chunk[i];
            final frame = _wordFrame(nowMs, word.startMs, word.endMs);
            // Waiting words are fully transparent — don't mount them.
            if (frame.opacity <= 0) continue;
            if (wordWidgets.isNotEmpty) {
              wordWidgets.add(SizedBox(width: fontPx * 0.08));
            }

            final activeColor = resolveFoliaWordColor(
              word.text,
              theme.wordColors,
              theme.accent,
            );
            final color = frame.isActive ? activeColor : theme.primary;

            final jitterSeed = word.startMs + i * 7.13;
            final jx = (_seededRandom(jitterSeed.toInt(), 1) - 0.5) *
                (_chaotic ? 30 : 12);
            final jy = (_seededRandom(jitterSeed.toInt(), 2) - 0.5) *
                (_chaotic ? 30 : 12);

            final shadows = <Shadow>[];
            if (frame.glowAlpha > 0) {
              final glowA = math.min(1.0, frame.glowAlpha * (0.3 + audioEnergy));
              shadows.add(Shadow(
                color: activeColor.withValues(alpha: glowA),
                blurRadius: fontPx * 0.3,
              ));
              shadows.add(Shadow(
                color: activeColor.withValues(alpha: glowA * 0.7),
                blurRadius: fontPx * 0.6,
              ));
            }

            final styled = _applyLyricsFont(TextStyle(
              fontSize: fontPx,
              fontWeight: FontWeight.w700,
              color: color,
              shadows: shadows.isEmpty ? null : shadows,
            ));

            wordWidgets.add(Opacity(
              opacity: frame.opacity,
              child: Transform.translate(
                offset: Offset(jx, jy),
                child: Text(word.text, style: styled),
              ),
            ));
          }

          rows.add(Transform.translate(
            key: ValueKey<String>('partita-stagger-$r'),
            offset: Offset(staggerX, y),
            child: Transform.rotate(
              key: ValueKey<String>('partita-row-$r'),
              angle: rotate * math.pi / 180,
              child: Transform.scale(
                scale: scale,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: wordWidgets,
                ),
              ),
            ),
          ));

          if (_showGuideLines && r < chunks.length - 1) {
            rows.add(const SizedBox(height: 6));
          }
        }

        return Center(
          child: Transform.translate(
            offset: Offset(0, floatY),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: rows,
            ),
          ),
        );
      },
    );
  }
}

/// Registers the partita stage style with the Folia registry.
FoliaStageStyle partitaStageStyle() => FoliaStageStyle(
      id: 'partita',
      label: '云阶',
      builder: (context, stage) => PartitaStageWidget(stage: stage),
    );

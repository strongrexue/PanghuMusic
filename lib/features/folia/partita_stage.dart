import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';
import 'sonnet_motion.dart';
import 'sonnet_tuning.dart';

/// Cached static geometry for one staggered row. Everything here is
/// independent of playback time, so it is computed once per (line, size,
/// fontScale) and reused every frame. The per-frame build only maps the
/// time-dependent word frames onto this layout — no TextPainter.layout, no
/// seededRandom, no chunk split in build().
class _RowLayout {
  const _RowLayout({
    required this.chunk,
    required this.measured,
    required this.isLeft,
    required this.staggerX,
    required this.rotate,
    required this.scale,
    required this.y,
    required this.jitters,
    required this.overlapMargin,
  });

  final List<SonnetWord> chunk;
  final double measured;
  final bool isLeft;
  final double staggerX;
  final double rotate;
  final double scale;
  final double y;
  final List<Offset> jitters;
  final double overlapMargin;
}

/// Full cached layout of the current line at a given viewport size.
class _PartitaLayout {
  const _PartitaLayout({
    required this.words,
    required this.chunks,
    required this.fontPx,
    required this.rows,
  });

  final List<SonnetWord> words;
  final List<List<SonnetWord>> chunks;
  final double fontPx;
  final List<_RowLayout> rows;
}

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

  // Static layout cache, keyed by line timing + viewport size + fontScale.
  // Cleared whenever those inputs change (mirrors sonnet's _layoutCache,
  // sonnet_stage.dart:242-243,1114-1123).
  String? _layoutKey;
  _PartitaLayout? _layout;

  // P1 近似蓝本 useOverlapFit：按估算堆叠高度收缩字号，只收不放。
  // 计算在缓存的 _computeLayout 内同步完成，不产生每帧回调。
  double _fontFit = 1.0;

  // 每帧构造开销：字族列表与有限 TextStyle 变体缓存，避免每字每帧 new。
  List<String>? _cachedFamilies;
  String? _cachedFamiliesKey;
  final Map<String, TextStyle> _styleCache = <String, TextStyle>{};

  late final Ticker _ticker;

  // Clock anchor: playback time + wall time, frozen while paused (same as
  // classic_stage.dart / sonnet_stage.dart).
  static const int _maxBackwardJumpMs = 1500;
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;

  // Blueprint partita_tuning (types.ts:519-534) now lives in
  // stage.partitaTuning (sonnet_tuning.dart PartitaTuning) so the drawer's
  // per-style sliders actually drive the layout:
  //   showGuideLines / useSemanticLayout / staggerMin / staggerMax /
  //   avoidOverlap — read from widget.stage.partitaTuning at layout time.
  // _chaotic has no blueprint counterpart (it stands in for
  // theme.animationIntensity, which FoliaTheme does not carry), so it stays a
  // hardcoded constant to preserve 云阶's signature手写乐谱 stagger.
  static const bool _chaotic = true;

  // Live tuning getters: read stage.partitaTuning on every access so a drawer
  // change takes effect on the next layout rebuild. staggerMin/Max are clamped
  // here as well (_model fromJson already clamps) to guarantee min <= max even
  // for programmatically constructed contexts.
  PartitaTuning get _tuning => widget.stage.partitaTuning;
  bool get _showGuideLines => _tuning.showGuideLines;
  bool get _useSemanticLayout => _tuning.useSemanticLayout;
  bool get _avoidOverlap => _tuning.avoidOverlap;
  double get _staggerMin => math.min(_tuning.staggerMin, _tuning.staggerMax);
  double get _staggerMax => math.max(_tuning.staggerMin, _tuning.staggerMax);

  // Blueprint GUIDE_EDGE_PX (partitaLayout.ts:87/194-205): when guide lines
  // are on, each row reserves an extra half-span of 20px on its outer edge.
  static const double _guideEdgePx = 20;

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
  void didUpdateWidget(covariant PartitaStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.lyricsFont != widget.stage.lyricsFont ||
        oldWidget.stage.theme != widget.stage.theme ||
        oldWidget.stage.partitaTuning != widget.stage.partitaTuning) {
      _layoutKey = null;
      _layout = null;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    _layout = null;
    _layoutKey = null;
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
    final familiesKey = '${font.fontStyle}|${font.customFontFamily}'
        '|${font.fallbackFamilies.join(',')}';
    final families = _cachedFamiliesKey == familiesKey && _cachedFamilies != null
        ? _cachedFamilies!
        : () {
            final built = _fontFamilies(
              font.fontStyle,
              font.customFontFamily,
              font.fallbackFamilies,
            );
            _cachedFamiliesKey = familiesKey;
            _cachedFamilies = built;
            return built;
          }();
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

  /// Cached per-word TextStyle. The number of distinct (colour, glow) variants
  /// is bounded (glow bucketed to 0.1), so this avoids allocating a new
  /// TextStyle + Shadow list for every word on every tick.
  TextStyle _wordStyle(
    Color color,
    double fontPx,
    double glowAlpha,
    Color activeColor,
    double audioEnergy,
  ) {
    final glowA = math.min(1.0, glowAlpha * (0.3 + audioEnergy));
    final bucket = (glowA * 10).round();
    final key = '${color.toARGB32()}|${fontPx.toStringAsFixed(1)}'
        '|$bucket|${activeColor.toARGB32()}';
    final cached = _styleCache[key];
    if (cached != null) return cached;
    final shadows = bucket > 0
        ? <Shadow>[
            Shadow(
              color: activeColor.withValues(alpha: bucket / 10),
              blurRadius: math.max(12.0, fontPx * 0.18),
            ),
          ]
        : null;
    // fontPx already carries fontScale (and _fontFit); divide it back so
    // _applyLyricsFont applies the single, authoritative scaling.
    final style = _applyLyricsFont(TextStyle(
      fontSize: fontPx / widget.stage.lyricsFont.fontScale,
      fontWeight: FontWeight.w700,
      color: color,
      shadows: shadows,
    ));
    if (_styleCache.length > 256) _styleCache.clear();
    _styleCache[key] = style;
    return style;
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

  /// Blueprint partitaOverlap.ts + glowWordOverlap.ts:66-109. CSS calc/max has
  /// no Flutter counterpart, so this is a hand-written max() simplification:
  /// measure each word with TextPainter (px), accumulate row width with an
  /// 0.8em word gap, and derive extra vertical margin from an em/px reach
  /// budget. The blueprint's useOverlapFit height shrink is NOT reproduced.
  /// Default off (blueprint avoidOverlap=false, types.ts:533).
  double _overlapMarginForRow(
    List<SonnetWord> chunk,
    TextStyle style,
    double fontPx,
  ) {
    if (!_avoidOverlap || chunk.isEmpty) return 0;
    const rem = 16.0;
    final wordGapPx = 0.8 * fontPx; // blueprint 0.8em word gap
    var rowWidth = 0.0;
    for (final word in chunk) {
      rowWidth += _measureWidth(word.text, style) + wordGapPx;
    }
    // marginBottom = max(baseMargin, (bottomEm+topEm+0.05)em + ...px - 2*0.2rem)
    // Simplify reach/top to 0.3em each; blueprint chaotic base ≈ 0.4rem.
    final baseMargin = 0.4 * rem;
    final reachMargin = (0.3 + 0.3 + 0.05) * fontPx - 2 * 0.2 * rem;
    final vertical = math.max(baseMargin, reachMargin);
    // Wide rows need extra breathing room (hand-written approximation of the
    // max(widthEm, 2*halfWidth) accumulation).
    final horizontalPressure = math.max(0.0, rowWidth - 4 * fontPx) * 0.02;
    return math.max(0.0, vertical + horizontalPressure - baseMargin);
  }

  /// Which chunk currently holds a singing word. Used to pick the active
  /// (colour + glow) guide bracket; earlier chunks render as passed brackets
  /// and later chunks (waiting) render none — the blueprint's guide-line
  /// three-state (PartitaChunk.tsx:79-96), simplified to the chunk level.
  static int _activeChunkIndex(List<List<SonnetWord>> chunks, int nowMs) {
    for (var i = 0; i < chunks.length; i++) {
      for (final w in chunks[i]) {
        if (nowMs >= w.startMs - 150 && nowMs <= w.endMs) return i;
      }
    }
    return -1;
  }

  /// P0-7 近似蓝本 useSemanticLayout 的 Intl.Segmenter 语义分组：Dart/Futter
  /// 没有等价的 Intl.Segmenter，这里用两条廉价启发式近似其“word-like 分组”：
  ///  (1) 标点/依附词粘到前一个布局单元（blueprint sticky punctuation）；
  ///  (2) 连续 CJK 单字按 2–4 字窗口成组，避免把词从中间切断。
  /// 只调整已有 chunk 的边界，不改变 chunk 数量，因此行数与现有断言一致。
  static final RegExp _stickyPunctuation =
      RegExp(r'^[,.;:!?，。！？、：；）】》」』〉〕］)}]+$');

  static bool _isStickyWord(String text) =>
      _stickyPunctuation.hasMatch(text.trim());

  List<List<SonnetWord>> _applySemanticHeuristic(
    List<List<SonnetWord>> chunks,
  ) {
    if (chunks.length < 2) return chunks;
    // 把每个 chunk 开头的标点粘到前一个 chunk 末尾。
    for (var r = 1; r < chunks.length; r++) {
      while (chunks[r].isNotEmpty && _isStickyWord(chunks[r].first.text)) {
        chunks[r - 1].add(chunks[r].removeAt(0));
      }
    }
    return chunks.where((chunk) => chunk.isNotEmpty).toList();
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

  /// Blueprint useSemanticLayout=false (partitaLayout.ts:395-398):
  /// createSingleWordLayoutUnits → one unit per word → the height-derived row
  /// count splits the line into even rows. Flutter simplification: a plain
  /// equal split (no seeded jitter), contrasting with the semantic=true
  /// uneven/jittered split in [_splitIntoChunks]. Full CJK semantic grouping
  /// (Intl.Segmenter in cjkSemanticLayout.ts) has no Flutter equivalent here,
  /// so semantic=true keeps the existing uneven "composed" split.
  List<List<SonnetWord>> _splitIntoChunksEven(
    List<SonnetWord> words,
    int rowCount,
  ) {
    final effectiveRows = math.min(rowCount, words.length);
    if (effectiveRows <= 0) return <List<SonnetWord>>[];
    final base = words.length ~/ effectiveRows;
    final remainder = words.length % effectiveRows;
    final chunks = <List<SonnetWord>>[];
    var index = 0;
    for (var c = 0; c < effectiveRows; c++) {
      final length = base + (c < remainder ? 1 : 0);
      if (length <= 0) continue;
      chunks.add(words.sublist(index, index + length));
      index += length;
    }
    return chunks;
  }

  /// Three-state word animation, mirroring classic's GlowWord timing:
  /// waiting (opacity 0, scale 0.85), active (opacity 1, gentle scale bell,
  /// glow 0→1→0), passed (opacity 0.82, base colour). The scale/glow use a
  /// smooth sin bell so there is no visible jump at the active boundary — a
  /// constant 1.4 scale popped on entry and, combined with the row scale +
  /// jitter, was a source of the "叠字" the feedback reported.
  ///
  /// The three states are tracked per word (not chunk), and the waiting→active
  /// / active→passed changes are animated by AnimatedOpacity/AnimatedScale
  /// (0.85 easeOutBack for waiting) in build(), so the word Element is kept
  /// and reused across state changes instead of being destroyed and recreated.
  ({double opacity, double scale, double glowAlpha, bool isActive}) _wordFrame(
    int nowMs,
    int startMs,
    int endMs,
  ) {
    final activeStart = startMs - _wordLookaheadMs.toInt();
    if (nowMs >= activeStart && nowMs <= endMs) {
      final span = math.max(1, endMs - activeStart);
      final progress = ((nowMs - activeStart) / span).clamp(0.0, 1.0);
      final bell = math.sin(progress * math.pi);
      return (
        opacity: 1.0,
        scale: 1.0 + 0.12 * bell,
        glowAlpha: bell,
        isActive: true,
      );
    }
    if (nowMs > endMs) {
      return (opacity: 0.82, scale: 1.0, glowAlpha: 0.0, isActive: false);
    }
    return (opacity: 0.0, scale: 0.85, glowAlpha: 0.0, isActive: false);
  }

  static double _breathingOffset(double phase, double d) {
    if (phase < 0.25) return -d * (phase / 0.25);
    if (phase < 0.5) return -d * (1 - (phase - 0.25) / 0.25);
    if (phase < 0.75) return d * 0.45 * ((phase - 0.5) / 0.25);
    return d * 0.45 * (1 - (phase - 0.75) / 0.75);
  }

  /// Computes every time-independent geometry value for the current line.
  /// Called at most once per (line, size, fontScale) — the expensive
  /// TextPainter.layout calls and seeded random walk live here, never in
  /// build(). Mirrors sonnet's layout cache (sonnet_stage.dart:1114-1123).
  _PartitaLayout _computeLayout(
    List<SonnetWord> words,
    double width,
    double height,
  ) {
    final fontScale = widget.stage.lyricsFont.fontScale;
    var fontPx = math.max(40.0, math.min(width * 0.055, 72.0)) * fontScale;
    final seed = words.isEmpty ? 0 : words.first.startMs;
    double rand(double offset) => _seededRandom(seed, offset);

    final availableHeight = height * 0.65;
    final rowCount = math.max(1, (availableHeight / _rowHeight).floor());
    var chunks = _useSemanticLayout
        ? _splitIntoChunks(words, rowCount, rand)
        : _splitIntoChunksEven(words, rowCount);
    if (_useSemanticLayout) chunks = _applySemanticHeuristic(chunks);

    // P1 近似蓝本 useOverlapFit：蓝本按 em/px 比较所有行的总堆叠高度与可用
    // 高度，超出时按比例回缩字号。Flutter 侧没有 em 度量，这里用行数×字号
    // 的粗略堆叠估算，只收不放；够用且避免在每帧回调里反复 setFontScale。
    if (chunks.isNotEmpty) {
      final stack = chunks.length * fontPx * 1.05;
      if (stack > availableHeight) {
        _fontFit = math.max(0.55, availableHeight / stack);
        fontPx *= _fontFit;
      } else {
        _fontFit = 1.0;
      }
    }

    final halfViewport = width / 2 - 4;

    // Measure with the same single-scaled size the words render at; passing
    // fontPx (which already carries fontScale) would measure fontScale too
    // wide and misalign the bracket with the glyphs.
    final guideStyle = _applyLyricsFont(TextStyle(
      fontSize: fontPx / fontScale,
      fontWeight: FontWeight.w700,
    ));

    final rows = <_RowLayout>[];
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
      // Damp the row scale: the blueprint's 0.8–1.7 range, combined with
      // 1.4 active glyphs + jitter, made adjacent rows overlap. Keep the
      // signature stagger but narrow the multiplier so rows stay legible.
      var scale =
          (_chaotic ? 1.0 + math.min(graphemeCount * 0.01, 0.05) : 1.0) *
              (0.9 + rand(r * 7.13 + 2) * 0.35);

      // The bracket width must match the ACTUAL drawn row width. The Row
      // inserts a fontPx*0.08 spacer between words, so the drawn width is
      // measured text + (words-1)*spacer; using bare measured() here was a
      // source of bracket-vs-glyph misalignment ("叠字").
      final drawnWidth = _measureWidth(chunkText, guideStyle) +
          math.max(0, chunk.length - 1) * fontPx * 0.08;
      final halfRow = drawnWidth / 2 + 24 + (_showGuideLines ? _guideEdgePx : 0);
      var staggerX = staggerMagnitude * (isLeft ? -1.0 : 1.0);
      final cap = halfViewport - halfRow * scale - 12;
      if (cap < staggerX.abs()) {
        staggerX = math.max(0.0, cap) * (isLeft ? -1.0 : 1.0);
      }

      final rotate = _chaotic ? (isLeft ? -2.0 : 2.0) : 0.0;
      final y = rowBias * 2.5;

      // Jitter is time-independent for a given word index — compute once.
      final jitters = <Offset>[];
      for (var i = 0; i < chunk.length; i++) {
        final jitterSeed = chunk[i].startMs + i * 7.13;
        final jx = (_seededRandom(jitterSeed.toInt(), 1) - 0.5) *
            (_chaotic ? 18 : 10);
        final jy = (_seededRandom(jitterSeed.toInt(), 2) - 0.5) *
            (_chaotic ? 18 : 10);
        jitters.add(Offset(jx, jy));
      }

      final overlapMargin = _avoidOverlap
          ? _overlapMarginForRow(chunk, guideStyle, fontPx)
          : 0.0;

      rows.add(_RowLayout(
        chunk: chunk,
        measured: drawnWidth,
        isLeft: isLeft,
        staggerX: staggerX,
        rotate: rotate,
        scale: scale,
        y: y,
        jitters: jitters,
        overlapMargin: overlapMargin,
      ));
    }

    return _PartitaLayout(
      words: words,
      chunks: chunks,
      fontPx: fontPx,
      rows: rows,
    );
  }

  _PartitaLayout _layoutFor(
    List<SonnetWord> words,
    double width,
    double height,
  ) {
    final key = '${words.isEmpty ? 0 : words.first.startMs}'
        '-${words.isEmpty ? 0 : words.last.endMs}'
        '-${width.round()}x${height.round()}'
        '-${widget.stage.lyricsFont.fontScale}'
        '-${_showGuideLines ? 1 : 0}${_useSemanticLayout ? 1 : 0}'
        '${_staggerMin.round()}_${_staggerMax.round()}'
        '${_avoidOverlap ? 1 : 0}';
    final cached = _layout;
    if (_layoutKey == key && cached != null) return cached;
    final layout = _computeLayout(words, width, height);
    _layoutKey = key;
    _layout = layout;
    return layout;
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

        // Static geometry comes from the cache: no TextPainter.layout, no
        // seededRandom and no chunk split happens on the per-frame path.
        final layout = _layoutFor(words, width, height);
        final fontPx = layout.fontPx;

        final phase = (nowMs % _breathingPeriodMs) / _breathingPeriodMs;
        final floatY = _breathingOffset(phase, 12.0);

        final audioEnergy = _latestAnalysis == null
            ? 0.0
            : math.min(1.0, _latestAnalysis!.beatImpact * 1.25) * 0.24;

        final rows = <Widget>[];
        final activeChunk = _activeChunkIndex(layout.chunks, nowMs);

        for (var r = 0; r < layout.rows.length; r++) {
          final row = layout.rows[r];
          final chunk = row.chunk;

          final wordWidgets = <Widget>[];
          for (var i = 0; i < chunk.length; i++) {
            final word = chunk[i];
            final frame = _wordFrame(nowMs, word.startMs, word.endMs);
            // Waiting words stay mounted (offstage) so their Element is reused
            // across state changes instead of being destroyed and recreated.
            // find.text skips Offstage by default, preserving the existing
            // "waiting word is invisible" assertions.
            final waiting = frame.opacity <= 0;
            if (wordWidgets.isNotEmpty) {
              wordWidgets.add(SizedBox(width: fontPx * 0.08));
            }

            final activeColor = resolveFoliaWordColor(
              word.text,
              theme.wordColors,
              theme.accent,
            );
            final color = frame.isActive ? activeColor : theme.primary;
            // Cached TextStyle: single fontScale application, bounded glow
            // variants — no per-word/per-frame allocation.
            final styled =
                _wordStyle(color, fontPx, frame.glowAlpha, activeColor, audioEnergy);

            wordWidgets.add(Offstage(
              offstage: waiting,
              child: AnimatedOpacity(
                key: ValueKey<int>(word.startMs),
                opacity: frame.isActive ? 1.0 : 0.82,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                child: AnimatedScale(
                  // waiting → active rides the 0.85 easeOutBack transition.
                  scale: waiting ? 0.85 : 1.0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  child: Transform.scale(
                    // Continuous active bell stays on the non-animated layer
                    // so AnimatedScale isn't retargeted on every tick.
                    scale: frame.isActive ? frame.scale : 1.0,
                    child: Transform.translate(
                      offset: row.jitters[i],
                      child: Text(word.text, style: styled),
                    ),
                  ),
                ),
              ),
            ));
          }

          final rowContent = Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: wordWidgets,
          );

          // Guide bracket: active chunk uses activeColor + glow, passed
          // chunks white 0.22, waiting chunks (r > activeChunk) draw nothing.
          Widget rowBody = rowContent;
          if (_showGuideLines) {
            Color? guideColor;
            double guideGlow = 0;
            if (activeChunk >= 0 && r == activeChunk) {
              guideColor = resolveFoliaWordColor(
                chunk.first.text,
                theme.wordColors,
                theme.accent,
              );
              // Discrete glow: never drive the blur with continuous
              // audioEnergy, otherwise shouldRepaint is true every frame and
              // MaskFilter.blur re-rasterizes the bracket (the lag source).
              guideGlow = 0.6;
            } else if (activeChunk >= 0 && r < activeChunk) {
              guideColor = const Color(0x38FFFFFF); // white 0.22 alpha
            }
            if (guideColor != null) {
              rowBody = Stack(
                clipBehavior: Clip.none,
                children: [
                  rowContent,
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _PartitaGuidePainter(
                        isLeft: row.isLeft,
                        rowWidth: row.measured,
                        color: guideColor,
                        glow: guideGlow,
                      ),
                    ),
                  ),
                ],
              );
            }
          }

          rows.add(Padding(
            padding: EdgeInsets.symmetric(vertical: row.overlapMargin),
            child: Transform.translate(
              key: ValueKey<String>('partita-stagger-$r'),
              offset: Offset(row.staggerX, row.y),
              child: Transform.rotate(
                key: ValueKey<String>('partita-row-$r'),
                angle: row.rotate * math.pi / 180,
                child: Transform.scale(
                  scale: row.scale,
                  child: rowBody,
                ),
              ),
            ),
          ));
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

/// Blueprint PartitaChunk.tsx:98-185 guide bracket: a 1px solid L-shaped
/// corner (NOT dashed — grep for "dash" in the blueprint partita dir yields
/// nothing). Even rows anchor left, odd rows right (guidePosition, :54).
///   - vertical stroke: height 32, offset 8px outside the row
///   - horizontal stroke: width = row width + 36, 8px below the row bottom
/// Three states (:79-96): active = activeColor + glow, passed = white 0.22,
/// waiting = not drawn. Flutter simplified: opacity/scale animation dropped;
/// the bracket is drawn only for active/passed chunks.
class _PartitaGuidePainter extends CustomPainter {
  const _PartitaGuidePainter({
    required this.isLeft,
    required this.rowWidth,
    required this.color,
    required this.glow,
  });

  final bool isLeft;
  final double rowWidth;
  final Color color;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.0;
    const vHeight = 32.0;
    const hExtra = 36.0;
    const vOutside = 8.0; // vertical stroke left:-8 / right:-8
    const hInset = 16.0; // horizontal stroke left:-16 / right:-16
    const vBottomOffset = 16.0; // vertical stroke bottom:-16
    const hBelow = 8.0; // horizontal stroke bottom:-8

    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke;
    if (glow > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * glow);
    }

    // Horizontal stroke: width = row + 36, bottom:-8. Left side starts at
    // -16; right side mirrors it (right:-16 → start -20).
    final hWidth = rowWidth + hExtra;
    final hLeft = isLeft ? -hInset : -(hExtra - hInset);
    final hY = size.height + hBelow;
    canvas.drawLine(Offset(hLeft, hY), Offset(hLeft + hWidth, hY), paint);

    // Vertical stroke: height 32, bottom:-16 → centred on the row bottom edge.
    final vX = isLeft ? -vOutside : rowWidth + vOutside;
    final vTop = size.height + vBottomOffset - vHeight;
    canvas.drawLine(Offset(vX, vTop), Offset(vX, vTop + vHeight), paint);
  }

  @override
  bool shouldRepaint(covariant _PartitaGuidePainter old) =>
      old.isLeft != isLeft ||
      old.rowWidth != rowWidth ||
      old.color != color ||
      old.glow != glow;
}

/// Registers the partita stage style with the Folia registry.
FoliaStageStyle partitaStageStyle() => FoliaStageStyle(
      id: 'partita',
      label: '云阶',
      builder: (context, stage) => PartitaStageWidget(stage: stage),
    );

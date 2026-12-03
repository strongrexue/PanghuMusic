import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';
import 'prompt/prompt_tokenizer.dart';

/// Folia「提示词」(prompt) 舞台样式。
///
/// 蓝本只读核对（src/components/visualizer/prompt/）：
///   entry.tsx:15-33          order=11, usesWordSegmentation=true，不声明智能动感。
///   promptProgram.ts         compilePromptBoxes：一句一个框；有逐词时间按字符区间映射，
///                            无则按字数均摊；框结束 = max(行尾, 末词 end, start+600ms)。
///   promptSegments.ts        中文按 673 条词典最长匹配（Dart 侧见 prompt/prompt_tokenizer.dart）。
///   promptBox.ts             墨底圆角窗 + 四角刻线 + › + ⏎ 键帽 + 逐词下划线/方括号/token id。
///   createPromptPixiRuntime.ts 镜头四步（进场推近 easeOutExpo → 横移居中 → 句尾 easeInOutCubic
///                            拉回 → 淡出）、逐词 reveal 0.09s、残影 life 0.85s、光标闪烁。
///
/// Pixi/WebGL 只是蓝本的实现手段，这里用 Text/Transform/CustomPaint/TextStyle.shadows
/// 全替代：视觉等价、无 shader、无外部素材、无网络。

/// 注册「提示词」样式：id 'prompt'，显示名「提示词」（zh-CN.ts:2448）。
FoliaStageStyle promptStageStyle() => FoliaStageStyle(
  id: 'prompt',
  label: '提示词',
  builder: (context, stage) => PromptStageWidget(stage: stage),
);

// ---- 蓝本调色板（promptBox.ts:30-37）----
const Color _kInk = Color(0xFF0A0A0B);
const Color _kBone = Color(0xFFEEE9DF);
const Color _kSignal = Color(0xFFFF4D12);
const String _kMonoFamily = 'monospace';

const double _kWordRevealS = 0.09;
const double _kFocusRatio = 0.78;
const double _kMinVisibleRatio = 0.6;
const double _kGhostLifeS = 0.85;

// ---- 节目单编译（promptProgram.ts 直译）----

class _WordPlan {
  const _WordPlan(this.text, this.startMs, this.endMs, this.charStart, this.charEnd);
  final String text;
  final int startMs;
  final int endMs;
  final int charStart;
  final int charEnd;
}

class _BoxPlan {
  const _BoxPlan(this.id, this.startMs, this.endMs, this.words, this.vocabSeed);
  final String id;
  final int startMs;
  final int endMs;
  final List<_WordPlan> words;
  final int vocabSeed;
}

class _WordSegment {
  const _WordSegment(this.text, this.start, this.end);
  final String text;
  final int start;
  final int end;
}

class _CharSpan {
  const _CharSpan(this.start, this.end, this.startMs, this.endMs);
  final int start;
  final int end;
  final int startMs;
  final int endMs;
}

/// 蓝本 hashString（promptProgram.ts:31-38）：仅把种子摊成稳定数。
int _hashString(String value) {
  int hash = 2166136261;
  for (int i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash & 0xFFFFFFFF;
}

/// 中文最长匹配分词 + 还原字符区间（segmentPromptChinese 的段顺序拼接即原文）。
List<_WordSegment> _splitWords(String full) {
  final out = <_WordSegment>[];
  if (full.isEmpty) return out;
  var cursor = 0;
  for (final seg in segmentPromptChinese(full)) {
    var start = full.indexOf(seg, cursor);
    if (start < 0) start = math.min(cursor, full.length);
    final end = math.min(full.length, start + seg.length);
    if (seg.trim().isNotEmpty) out.add(_WordSegment(seg, start, end));
    cursor = end;
  }
  return out;
}

/// line.words 对到整行字符区间（promptProgram.ts:58-96 wordCharSpans）。
List<_CharSpan> _wordCharSpans(KaraokeLyricLine line, String full) {
  final spans = <_CharSpan>[];
  void push(int s, int e, int st, int et) {
    if (e <= s) return;
    spans.add(_CharSpan(s, e, st, et));
  }

  final spoken = line.words.where((w) => w.text.isNotEmpty).toList();
  if (spoken.isEmpty) return spans;

  var carried = spoken.first.startMs;
  var cursor = 0;
  for (final word in spoken) {
    var start = full.indexOf(word.text, cursor);
    if (start < 0) start = math.min(cursor, full.length);
    final end = math.min(full.length, start + word.text.length);
    push(cursor, start, carried, carried); // 词间空隙（英文空格）继承上词结束
    push(start, end, word.startMs, word.endMs);
    carried = word.endMs;
    cursor = end;
  }
  push(cursor, full.length, carried, carried);
  return spans;
}

int _timeAt(List<_CharSpan> spans, int offset, int fallback) {
  for (final span in spans) {
    if (offset < span.start || offset >= span.end) continue;
    final width = span.end - span.start;
    final ratio = width > 0 ? (offset - span.start) / width : 0.0;
    return (span.startMs + (span.endMs - span.startMs) * ratio).round();
  }
  return fallback;
}

/// 一句的词与时间窗（promptProgram.ts:156-183 promptWordsFor）。
List<_WordPlan> _promptWordsFor(KaraokeLyricLine line) {
  final full = line.text;
  final parts = _splitWords(full);
  if (parts.isEmpty) return const <_WordPlan>[];

  final spans = _wordCharSpans(line, full);
  if (spans.isNotEmpty) {
    final firstStart = spans.first.startMs;
    final lastEnd = spans.last.endMs;
    return parts.map((part) {
      final start = _timeAt(spans, part.start, firstStart);
      final end = math.max(start, _timeAt(spans, part.end, lastEnd));
      return _WordPlan(part.text, start, end, part.start, part.end);
    }).toList();
  }

  // 无逐词时间：按字数均摊这一句自己的时间窗。
  final start = line.startMs;
  final sung = math.max(line.endMs, start + 500);
  final total = parts.fold<int>(0, (sum, p) => sum + p.text.length) == 0
      ? 1
      : parts.fold<int>(0, (sum, p) => sum + p.text.length);
  var cursor = start;
  final out = <_WordPlan>[];
  for (final part in parts) {
    final span = ((sung - start) * (part.text.length / total)).round();
    out.add(_WordPlan(part.text, cursor, cursor + span, part.start, part.end));
    cursor += span;
  }
  return out;
}

/// 歌词 → 节目单（promptProgram.ts:192-217 compilePromptBoxes）。同 seed 每次同结果。
List<_BoxPlan> _compileProgram(KaraokeLyrics lyrics, String songId) {
  final plans = <_BoxPlan>[];
  for (var i = 0; i < lyrics.lines.length; i++) {
    final line = lyrics.lines[i];
    final words = _promptWordsFor(line);
    if (words.isEmpty) continue;
    final start = line.startMs;
    final end = math.max(
      math.max(line.endMs, words.last.endMs),
      start + 600,
    );
    plans.add(_BoxPlan(
      line.text.isNotEmpty ? 'prompt-$i-$start' : 'prompt-line-$i',
      start,
      end,
      words,
      _hashString('$songId:vocab:${(start / 1000).toStringAsFixed(2)}'),
    ));
  }
  plans.sort((a, b) => a.startMs.compareTo(b.startMs));
  return plans;
}

// ---- 字体（照搬 sonnet_stage.dart:104-136 / :1941-1958）----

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

FontWeight? _fontWeight(int? weight) => weight == null ? null : FontWeight(weight);

// ---- 缓动 / 工具（createPromptPixiRuntime.ts:52-63）----

double _clamp01(double v) => v.clamp(0.0, 1.0).toDouble();

double _progress(int nowMs, int startMs, int endMs) {
  if (endMs <= startMs) return nowMs >= endMs ? 1 : 0;
  return _clamp01((nowMs - startMs) / (endMs - startMs));
}

/// 按节奏把词下标分组：prev.end 与 next.start 相差 <= [gapMs]（换气余量）
/// 视为「同节奏」并成一条连续划线；有节奏断点才断开。供绘制与测试共用。
const int promptRhythmGapMs = 60;

List<List<int>> groupPromptWordsByRhythm(
  List<int> starts,
  List<int> ends, [
  int gapMs = promptRhythmGapMs,
]) {
  final groups = <List<int>>[];
  for (var i = 0; i < starts.length; i++) {
    if (groups.isEmpty ||
        (starts[i] - ends[groups.last.last]).abs() > gapMs) {
      groups.add(<int>[i]);
    } else {
      groups.last.add(i);
    }
  }
  return groups;
}

double _easeOutExpo(double v) => v >= 1 ? 1 : 1 - math.pow(2, -10 * v).toDouble();
double _easeInCubic(double v) => v * v * v;
double _easeInOutCubic(double v) => v <= 0
    ? 0
    : v >= 1
        ? 1
        : v < 0.5
            ? 4 * v * v * v
            : 1 - math.pow(-2 * v + 2, 3) / 2;

double _zoomCap(double width) => width >= 1000 ? 1.35 : width >= 640 ? 1.5 : 2;

double _luminance(Color c) =>
    0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;

/// 蓝本 themeColor（createPromptPixiRuntime.ts:70-88）：主题色太暗就往骨白提。
Color _liftColor(Color color, Color fallback, double minLum) {
  Color base = color;
  double lum = _luminance(base);
  if (!lum.isFinite) {
    base = fallback;
    lum = _luminance(base);
  }
  if (lum >= minLum) return base;
  final lift = (minLum + 0.08 - lum) / math.max(1e-4, 1 - lum);
  Color lerpTo(Color channelTarget) => Color.fromARGB(
        255,
        ((base.r + (channelTarget.r - base.r) * lift) * 255).round(),
        ((base.g + (channelTarget.g - base.g) * lift) * 255).round(),
        ((base.b + (channelTarget.b - base.b) * lift) * 255).round(),
      );
  return lerpTo(_kBone);
}

// ---- 布局（promptBox.ts:124-181 + createPromptPixiRuntime.ts:286-306）----

class _LaidToken {
  const _LaidToken(this.left, this.width);
  final double left;
  final double width;
}

class _BoxLayout {
  _BoxLayout({
    required this.fontPx,
    required this.windowWidth,
    required this.windowHeight,
    required this.radius,
    required this.contentLeft,
    required this.textCenterY,
    required this.underlineY,
    required this.hair,
    required this.idFont,
    required this.laid,
    required this.contentWidth,
    required this.contentSpan,
  });

  final double fontPx;
  final double windowWidth;
  final double windowHeight;
  final double radius;
  final double contentLeft;
  final double textCenterY;
  final double underlineY;
  final double hair;
  final double idFont;
  final List<_LaidToken> laid;
  final double contentWidth;
  final double contentSpan;
}

double _measureText(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  return painter.width;
}

_BoxLayout _layout(
  _BoxPlan plan,
  double width,
  double height,
  double fontScale,
  TextStyle Function(double size) measureStyle,
) {
  final reference = math.min(width, math.max(240.0, height) * 1.25);
  final baseFont = (reference * 0.072 * fontScale.clamp(0.4, 2.4))
      .clamp(16.0, 60.0)
      .toDouble();
  final maxWidth = (width * 0.86).clamp(200.0, 900.0).toDouble();

  final padLeft = (baseFont * 1.35).round().toDouble();
  final padRight = (baseFont * 1.1).round().toDouble();
  final available = math.max(120.0, maxWidth - padLeft - padRight);
  final gapBase = baseFont * 0.3;

  var natural = math.max(0, plan.words.length - 1) * gapBase;
  final widths = <double>[];
  for (final word in plan.words) {
    final w = _measureText(word.text, measureStyle(baseFont));
    widths.add(w);
    natural += w;
  }
  final shrink = natural > available
      ? (available / natural).clamp(0.4, 1.0).toDouble()
      : 1.0;
  final fontPx = baseFont * shrink;
  final gap = fontPx * 0.3;

  final laid = <_LaidToken>[];
  var cursor = 0.0;
  for (var i = 0; i < widths.length; i++) {
    laid.add(_LaidToken(cursor, widths[i] * shrink));
    cursor += widths[i] * shrink + gap;
  }
  final contentWidth = math.max(
    1.0,
    cursor - (plan.words.isNotEmpty ? gap : 0),
  );
  final windowWidth = math.min(maxWidth, contentWidth + padLeft + padRight);

  final underlineY = fontPx * 0.72;
  final windowHeight = fontPx * 2.35;
  final radius = math.max(8.0, fontPx * 0.3);
  final textCenterY = windowHeight / 2 - fontPx * 0.28;

  return _BoxLayout(
    fontPx: fontPx,
    windowWidth: windowWidth,
    windowHeight: windowHeight,
    radius: radius,
    contentLeft: padLeft,
    textCenterY: textCenterY,
    underlineY: underlineY,
    hair: math.max(1.5, fontPx * 0.045),
    idFont: math.max(8.0, (fontPx * 0.2).round().toDouble()),
    laid: laid,
    contentWidth: contentWidth,
    contentSpan: available,
  );
}

// ---- 相机（createPromptPixiRuntime.ts:460-471 / :553-631）----

class _Camera {
  _Camera(this.zoom, this.offsetX, this.offsetY, this.alpha);
  final double zoom;
  final double offsetX;
  final double offsetY;
  final double alpha;
}

_Camera _cameraFor(
  _BoxPlan plan,
  _BoxLayout layout,
  int nowMs,
  double width,
  double height,
  // 正在唱的位置（像素）：词在内容区的 x 偏移，用于横移焦点。
  double caretX,
  // 最近一个已开唱词的 startMs（时间），只用于 punch。
  int lastStartMs,
) {
  final span = math.max(0.2, (plan.endMs - plan.startMs) / 1000);
  final enterDur = (span * 0.2).clamp(0.26, 0.5);
  final exitDur = (span * 0.2).clamp(0.24, 0.42);
  final exitStartMs = plan.endMs - (exitDur * 1000).round();
  final enter = _easeOutExpo(
    _progress(nowMs, plan.startMs, plan.startMs + (enterDur * 1000).round()),
  );
  final exit = _easeInCubic(_progress(nowMs, exitStartMs, plan.endMs));
  final fadeIn = _clamp01(_progress(
    nowMs,
    plan.startMs,
    plan.startMs + (enterDur * 1000 * 0.7).round(),
  ));
  final alpha = fadeIn *
      (1 -
          _clamp01(_progress(
            nowMs,
            exitStartMs + (exitDur * 1000 * 0.32).round(),
            plan.endMs,
          )));

  // zoomFor
  final want = (layout.contentWidth * _kFocusRatio).clamp(
    layout.contentSpan * _kMinVisibleRatio,
    layout.contentSpan,
  );
  final byWidth = width / math.max(1.0, want);
  final byHeight = math.max(240.0, height) * 0.92 /
      math.max(1.0, layout.windowHeight);
  final zoomIn = math.min(byWidth, byHeight).clamp(1.0, _zoomCap(width));
  // zoomOutFor
  final zoomOut =
      (layout.contentSpan / math.max(1.0, layout.contentWidth)).clamp(0.5, 1.0);

  final punch = math.max(0.0, 1 - (nowMs - lastStartMs) / 200).clamp(0.0, 1.0);
  final pullDur = (span * 0.25).clamp(0.4, 0.8);
  final pullStartMs = math.max(
    plan.startMs + (enterDur * 1000).round(),
    exitStartMs - (pullDur * 1000).round(),
  );
  final pull = _easeInOutCubic(_progress(
    nowMs,
    pullStartMs,
    math.max(pullStartMs + 10, exitStartMs),
  ));
  final near = (1 + (zoomIn - 1) * enter) * (1 + punch * 0.02);
  final zoom = (near + (zoomOut - near) * pull).clamp(0.1, 10.0);

  // 横移：把「正在唱的位置」挪到画面正中，夹在窗边缘内。
  // 焦点是像素位置，相对窗中心：蓝本 promptBox.ts:177 的 contentLeft
  // 是相对窗中心的（left = -windowWidth / 2），createPromptPixiRuntime.ts:620-621
  // 夹的是 card.contentLeft + caretX；Dart 侧 contentLeft 是相对窗左沿的，
  // 所以要减 windowWidth / 2 换算到窗中心。之前这里错把毫秒时间戳
  // （lastStartMs）当像素用，焦点恒等于 maxFocus，框一直被推到最左、
  // 唱到的词被推出屏外，看起来就是歌词不出现。
  final half = math.max(1.0, width) / (2 * math.max(1e-3, zoom));
  final minFocus = -layout.windowWidth / 2 + half;
  final maxFocus = layout.windowWidth / 2 - half;
  final focusPx = maxFocus > minFocus
      ? (layout.contentLeft + caretX - layout.windowWidth / 2)
          .clamp(minFocus, maxFocus)
      : 0.0;
  final rawPan = -focusPx * zoom * (1 - pull);

  final offsetX = width / 2 + rawPan;
  final offsetY = height / 2 +
      (1 - enter) * height * 0.03 -
      exit * height * 0.04;
  return _Camera(zoom, offsetX, offsetY, alpha);
}

// ============================================================================
// Widget
// ============================================================================

class PromptStageWidget extends StatefulWidget {
  const PromptStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<PromptStageWidget> createState() => _PromptStageWidgetState();
}

class _PromptStageWidgetState extends State<PromptStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late List<_BoxPlan> _program;

  int _lastRawMs = -1;
  int _anchorMs = 0;
  int _anchorWallMs = 0;

  @override
  void initState() {
    super.initState();
    _program = _recompile(widget.stage);
    _ticker = createTicker(_onTick);
    // Ticker 始终运行（与 sonnet/classic/tilt/still/claddagh 一致），不跟
    // playingNow() 走：暂停时 _nowMs() 用锚点冻结时间，画面不动；
    // 只在 playing 时启动会在切歌时漏启动——歌词比音频先到，舞台在
    // playing=false 时 remount，之后 playing 变 true 也不会再有人
    // 启动它（playing 不在舞台页的 vm 里），舞台就冻在空白上。
    _ticker.start();
  }

  @override
  void didUpdateWidget(covariant PromptStageWidget old) {
    super.didUpdateWidget(old);
    final newProgram = _recompile(widget.stage);
    if (!_sameProgram(newProgram)) _program = newProgram;
  }

  List<_BoxPlan> _recompile(FoliaStageContext stage) =>
      _compileProgram(stage.lyrics, stage.songId);

  bool _sameProgram(List<_BoxPlan> other) {
    if (identical(other, _program)) return true;
    if (other.length != _program.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i].startMs != _program[i].startMs ||
          other[i].endMs != _program[i].endMs ||
          other[i].vocabSeed != _program[i].vocabSeed) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (mounted) setState(() {});
  }

  /// 时间：暂停时冻结在最后一帧（参考 sonnet_stage.dart:688-743 的冻结思路）。
  int _nowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    final wall = DateTime.now().millisecondsSinceEpoch;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
      _anchorWallMs = wall;
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs + (wall - _anchorWallMs);
  }

  int _activeIndex(int nowMs) {
    var index = 0;
    for (var i = 0; i < _program.length; i++) {
      if (_program[i].startMs <= nowMs) index = i;
    }
    return index;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_program.isEmpty) return const SizedBox.expand();
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final nowMs = _nowMs();
        final active = _activeIndex(nowMs);
        final indices = <int>[];
        if (active > 0) indices.add(active - 1); // 上一句演退场
        indices.add(active);

        final children = <Widget>[];
        for (final index in indices) {
          final box = _buildBox(_program[index], size, nowMs);
          if (box != null) children.add(box);
        }
        return SizedBox.expand(child: Stack(children: children));
      },
    );
  }

  Widget? _buildBox(_BoxPlan plan, Size size, int nowMs) {
    final font = widget.stage.lyricsFont;
    final families = _fontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    TextStyle measureStyle(double px) => TextStyle(
          fontSize: px,
          fontFamily: families.first,
          fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
          fontWeight: _fontWeight(font.fontWeight) ?? FontWeight.w600,
        );

    final layout = _layout(plan, size.width, size.height, font.fontScale, measureStyle);

    // 光标位置：已落下的词里最靠右那个；正在唱的词内按进度走。
    var caretX = 0.0;
    var lastStartMs = plan.startMs;
    for (var i = 0; i < plan.words.length; i++) {
      final word = plan.words[i];
      if (word.startMs > nowMs) continue;
      final typed = _progress(nowMs, word.startMs, word.endMs);
      caretX = layout.laid[i].left + layout.laid[i].width * typed;
      lastStartMs = math.max(lastStartMs, word.startMs);
    }
    final camera = _cameraFor(
      plan,
      layout,
      nowMs,
      size.width,
      size.height,
      // 焦点是像素位置（caretX），punch 用的是时间（lastStartMs）——
      // 蓝本里这是两个量（createPromptPixiRuntime.ts:563-568 caretX 是
      // token.left + width * progress，lastStart 是词 startTime），
      // 不能只传一个。
      caretX,
      lastStartMs,
    );
    if (camera.alpha <= 0.004) return null;

    final theme = widget.stage.theme;
    final textColor = _liftColor(theme.primary, _kBone, 0.62);
    final accent = _liftColor(theme.accent, _kSignal, 0.4);
    final baseStyle = TextStyle(
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: _fontWeight(font.fontWeight) ?? FontWeight.w600,
      fontSize: layout.fontPx,
      color: textColor.withValues(alpha: font.lyricsOpacity),
      shadows: <Shadow>[
        Shadow(
          color: textColor.withValues(alpha: 0.35 * font.lyricsOpacity),
          blurRadius: math.max(6.0, layout.fontPx * 0.055),
        ),
      ],
    );

    // 正文层（装饰 + 逐词 + token id）裁在窗里，残影层不裁——蓝本
    // promptBox.ts：contentLayer（textLayer + decoLayer）被 mask 裁在
    // 窗里，ghostLayer 单独挂在 root 上、不进裁剪。超长行缩到 0.4 仍
    // 装不下时，词不再溢出墨底框外。
    final contentChildren = <Widget>[];
    final ghostChildren = <Widget>[];
    contentChildren.add(Positioned.fill(
      child: CustomPaint(
        painter: _PromptDecorationPainter(
          layout: layout,
          nowMs: nowMs,
          words: plan.words,
          caretX: caretX,
          textColor: textColor,
          accent: accent,
        ),
      ),
    ));

    // 逐词：唱到才落下；高亮色每帧按 wordColors 现算（支持晚到数据）。
    for (var i = 0; i < plan.words.length; i++) {
      final word = plan.words[i];
      final appear = _clamp01((nowMs - word.startMs) / (_kWordRevealS * 1000));
      if (appear <= 0) continue;
      final marked = resolveFoliaWordColor(
        word.text,
        theme.wordColors,
        accent,
      );
      final rawColor = nowMs >= word.startMs ? marked : textColor;
      final color = rawColor.withValues(alpha: rawColor.a * font.lyricsOpacity);
      final top = layout.textCenterY -
          layout.fontPx * 0.5 +
          (1 - appear) * layout.fontPx * 0.14;
      contentChildren.add(Positioned(
        left: layout.contentLeft + layout.laid[i].left,
        top: top,
        child: Opacity(
          opacity: appear,
          child: Text(word.text, style: baseStyle.copyWith(color: color)),
        ),
      ));

      // token id（每词底下那串数字，蓝本 promptBox.ts:292-296）。
      final idLeft = layout.contentLeft + layout.laid[i].left +
          layout.laid[i].width / 2;
      final typed = _progress(nowMs, word.startMs, word.endMs);
      final settled = 1 - 0.4 * _progress(nowMs, word.endMs, word.endMs + 1800);
      contentChildren.add(Positioned(
        left: idLeft,
        top: layout.textCenterY + layout.underlineY + layout.hair * 2.6,
        child: Opacity(
          opacity: (0.28 + 0.42 * typed) * settled * font.lyricsOpacity,
          child: Transform.translate(
            offset: const Offset(-16, 0),
            child: SizedBox(
              width: 32,
              child: Text(
                '${promptTokenId(word.text)}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kMonoFamily,
                  fontSize: layout.idFont,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ));
    }

    // 残影：唱完一词往斜上飘、淡出，life 0.85s（createPromptPixiRuntime.ts:400-449）。
    for (var i = 0; i < plan.words.length; i++) {
      final word = plan.words[i];
      final age = (nowMs - word.endMs) / 1000;
      if (age < 0 || age > _kGhostLifeS) continue;
      final progress = _clamp01(age / _kGhostLifeS);
      final dir = ((plan.vocabSeed >> ((i % 8) * 3)) & 1) == 0 ? -1.0 : 1.0;
      final startX = layout.laid[i].left.clamp(0.0, layout.contentSpan);
      final vx = dir * (18 + (i % 3) * 14);
      final vy = -(58 + (i % 4) * 12);
      ghostChildren.add(Positioned(
        left: layout.contentLeft + startX + vx * age,
        top: layout.textCenterY + vy * age * (1 - 0.35 * progress),
        child: Opacity(
          opacity: 0.7 * (1 - progress) * (1 - progress) * font.lyricsOpacity,
          child: Text(
            word.text,
            style: baseStyle.copyWith(color: accent, shadows: const <Shadow>[]),
          ),
        ),
      ));
    }

    return Opacity(
      opacity: camera.alpha,
      child: Transform.translate(
        offset: Offset(
          camera.offsetX - layout.windowWidth / 2,
          camera.offsetY - layout.windowHeight / 2,
        ),
        child: Transform.scale(
          scale: camera.zoom,
          alignment: Alignment.center,
          child: SizedBox(
            width: layout.windowWidth,
            height: layout.windowHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(layout.radius),
                    child: Stack(children: contentChildren),
                  ),
                ),
                ...ghostChildren,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 输入框装饰：墨底圆角窗 + 四角刻线 + › + ⏎ 键帽 + 逐词下划线/方括号 + 光标
// ============================================================================

class _PromptDecorationPainter extends CustomPainter {
  _PromptDecorationPainter({
    required this.layout,
    required this.nowMs,
    required this.words,
    required this.caretX,
    required this.textColor,
    required this.accent,
  });

  final _BoxLayout layout;
  final int nowMs;
  final List<_WordPlan> words;
  final double caretX;
  final Color textColor;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = layout.windowWidth;
    final h = layout.windowHeight;
    final r = layout.radius;
    final plate = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(r),
    );

    // 墨底半透明圆角窗 + 细描边（promptBox.ts:183-188）。
    canvas.drawRRect(
      plate,
      Paint()..color = _kInk.withValues(alpha: 0.46),
    );
    canvas.drawRRect(
      plate,
      Paint()
        ..color = textColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // 四角定位刻线（promptBox.ts:190-198）。
    final tick = math.max(6.0, layout.fontPx * 0.22);
    final cornerPaint = Paint()
      ..color = textColor.withValues(alpha: 0.5)
      ..strokeWidth = math.max(1.0, layout.fontPx * 0.025);
    for (final c in <Offset>[Offset.zero, Offset(w, 0), Offset(0, h), Offset(w, h)]) {
      final sx = c.dx == 0 ? 1.0 : -1.0;
      final sy = c.dy == 0 ? 1.0 : -1.0;
      canvas.drawLine(
        Offset(c.dx + sx * 4, c.dy),
        Offset(c.dx + sx * (4 + tick), c.dy),
        cornerPaint,
      );
      canvas.drawLine(
        Offset(c.dx, c.dy + sy * 4),
        Offset(c.dx, c.dy + sy * (4 + tick)),
        cornerPaint,
      );
    }

    // › 提示符（promptBox.ts:200-207）。
    final chevron = math.max(1.4, layout.fontPx * 0.035);
    final chevronSize = layout.fontPx * 0.34;
    final chevronX = layout.contentLeft * 0.46;
    final cy = layout.textCenterY;
    final chevronPaint = Paint()
      ..color = textColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = chevron;
    canvas.drawLine(
      Offset(chevronX, cy - chevronSize * 0.46),
      Offset(chevronX + chevronSize * 0.5, cy),
      chevronPaint,
    );
    canvas.drawLine(
      Offset(chevronX + chevronSize * 0.5, cy),
      Offset(chevronX, cy + chevronSize * 0.46),
      chevronPaint,
    );

    // ⏎ 键帽（promptBox.ts:209-232）。
    final keySize = math.max(9.0, layout.fontPx * 0.4);
    final keyX = w - keySize - layout.fontPx * 0.28;
    final keyY = layout.textCenterY;
    final armed = nowMs >= words.last.startMs + 100 ? 1.0 : 0.0;
    final keyAlpha = (0.4 +
            0.6 * armed * (0.6 + 0.4 * math.cos(nowMs / 1000 * math.pi * 4)))
        .clamp(0.0, 1.0);
    final keyPaint = Paint()
      ..color = textColor.withValues(alpha: 0.35 * keyAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, layout.fontPx * 0.022);
    canvas.drawRect(
      Rect.fromLTWH(keyX - keySize, keyY - keySize, keySize * 2, keySize * 2),
      keyPaint,
    );
    final arrowPaint = Paint()
      ..color = textColor.withValues(alpha: 0.7 * keyAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, layout.fontPx * 0.025);
    final ax = keyX + keySize * 0.42;
    final ay = keyY - keySize * 0.42;
    canvas.drawLine(Offset(ax, ay), Offset(ax, ay + keySize * 0.34), arrowPaint);
    canvas.drawLine(
      Offset(ax, ay + keySize * 0.34),
      Offset(ax - keySize * 0.78, ay + keySize * 0.34),
      arrowPaint,
    );

    // 逐词下划线 / 卡拉 OK 填充 / 方括号（promptBox.ts:264-325）。
    // 同节奏（时间首尾相接）的相邻词并成一条连续划线：底与填充都连成一条，
    // 只在节奏断点才断开画方括号——「同节奏的字划线在一起」。
    final hair = layout.hair;
    final trackY = layout.textCenterY + layout.underlineY;
    final tickH = layout.fontPx * 0.13;

    // 节奏分组：prev.end 与 next.start 相差 <=60ms（换气余量）视为连续。
    final groups = groupPromptWordsByRhythm(
      words.map((w) => w.startMs).toList(),
      words.map((w) => w.endMs).toList(),
    );

    for (final group in groups) {
      final first = group.first;
      final last = group.last;
      final groupStartMs = words[first].startMs;
      final groupEndMs = words[last].endMs;
      final left = layout.contentLeft + layout.laid[first].left;
      final right =
          layout.contentLeft + layout.laid[last].left + layout.laid[last].width;
      final totalWidth = right - left;
      // 填充终点逐词推进：每个词按它自己的 start/end 节奏走，时长长的段填得久；
      // 同节奏（已并入同组）的词首尾相接，填充连成一条不断的线。
      final gap = layout.fontPx * 0.3;
      var fillRight = left;
      for (final wi in group) {
        final word = words[wi];
        final laid = layout.laid[wi];
        final wLeft = layout.contentLeft + laid.left;
        final wTyped = _progress(nowMs, word.startMs, word.endMs);
        if (wTyped <= 0) break; // 后面的词还没开始，填充到此为止
        fillRight = wLeft + laid.width * wTyped;
        if (wTyped < 1) break; // 正在唱的词内，停在填充位置
        // 唱完的词：把与下一词的间隙也填上，保持连续
        if (wi != last) fillRight = wLeft + laid.width + gap;
      }
      final age = nowMs - groupStartMs;
      final flash = age >= 0 && age < 200 ? 1 - age / 200 : 0.0;
      final settled =
          1 - 0.4 * _progress(nowMs, groupEndMs, groupEndMs + 1800);

      canvas.drawRect(
        Rect.fromLTWH(left, trackY, totalWidth, hair),
        Paint()
          ..color = textColor.withValues(alpha: 0.3 * (0.7 + 0.3 * flash) * settled),
      );
      if (fillRight > left) {
        canvas.drawRect(
          Rect.fromLTWH(left, trackY, math.max(0.001, fillRight - left), hair),
          Paint()
            ..color = accent.withValues(alpha: (0.85 + 0.15 * flash) * settled),
        );
      }
      // 方括号只在节奏断点（组首尾）画，组内不再逐词打断。
      final bracketPaint = Paint()
        ..color = (flash > 0.2
                ? accent
                : textColor.withValues(alpha: 0.42))
            .withValues(alpha: (0.5 + 0.5 * flash) * settled)
        ..strokeWidth = hair;
      canvas.drawLine(
        Offset(left - hair * 1.2, trackY - tickH),
        Offset(left - hair * 1.2, trackY + hair),
        bracketPaint,
      );
      canvas.drawLine(
        Offset(right, trackY - tickH),
        Offset(right, trackY + hair),
        bracketPaint,
      );
    }

    // 光标：唱到哪儿跟到哪儿；句尾之后先亮半秒再闪（createPromptPixiRuntime.ts:665-668）。
    final lastStart = words.isEmpty ? 0 : words.last.startMs;
    final blink = (nowMs - lastStart) < 500 || (nowMs / 1000).floor() % 2 == 1;
    final caretPaint = Paint()
      ..color = accent.withValues(alpha: blink ? 1 : 0.12);
    canvas.drawRect(
      Rect.fromLTWH(
        layout.contentLeft + caretX + layout.fontPx * 0.06,
        layout.textCenterY - layout.fontPx * 0.39,
        math.max(2, layout.fontPx * 0.045),
        layout.fontPx * 0.78,
      ),
      caretPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PromptDecorationPainter old) =>
      old.nowMs != nowMs ||
      old.caretX != caretX ||
      old.layout.fontPx != layout.fontPx ||
      old.layout.windowWidth != layout.windowWidth;
}

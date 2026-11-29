import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_theme.dart';
import 'sonnet_tuning.dart';

/// 字体样式 → Flutter 实际可用的字体家族名。蓝本 web 的 Inter/Georgia 栈
/// 在 Flutter 上不可用，按本机可用字体映射：sans 取播放器备用栈首项，
/// serif 用思源宋体，mono 用系统等宽族名。
String _foliaFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first; // sans
}

/// 组合字体家族：自定义族优先，再依次接内置族、播放器备用栈、用户备用栈，
/// 去重且保持顺序（TextStyle.fontFamily 只能取一个，其余进 fontFamilyFallback）。
List<String> _foliaFontFamilies(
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
  add(_foliaFontFamilyForStyle(style));
  for (final family in kPlayerFontFallback) {
    add(family);
  }
  for (final family in extraFallbacks) {
    add(family);
  }
  return families;
}

/// 字重 int（100–900，10 的倍数）→ Flutter FontWeight。
FontWeight? _foliaFontWeight(int? weight) =>
    weight == null ? null : FontWeight(weight);

/// 字幕行入场淡入：挂载后下一帧从 0 渐变到 1，0.24s easeOut（蓝本 0.24s）。
class _FoliaSubtitleFadeIn extends StatefulWidget {
  const _FoliaSubtitleFadeIn({required this.child});

  final Widget child;

  @override
  State<_FoliaSubtitleFadeIn> createState() => _FoliaSubtitleFadeInState();
}

class _FoliaSubtitleFadeInState extends State<_FoliaSubtitleFadeIn> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _visible ? 1 : 0,
    duration: const Duration(milliseconds: 240),
    curve: Curves.easeOut,
    child: widget.child,
  );
}

class _FoliaSubtitleRowSpec {
  const _FoliaSubtitleRowSpec({
    required this.text,
    required this.startMs,
    required this.upcoming,
  });

  final String text;
  final int startMs;
  final bool upcoming;
}

/// 底部字幕层：当前行副字幕 + 后续行，淡入淡出 0.24s，后续行降级 +
/// 可选 1px 模糊，常驻文字阴影，无背景块（用户明确要求）。
///
/// 对齐蓝本 `src/components/visualizer/VisualizerSubtitleOverlay.tsx:34-108`：
/// 该层作为 stage 之上的兄弟层挂载，**不进相机 transform、也不受转场
/// 模糊/后处理影响**。调用方应把它挂在 stage 之上的 Stack 里，且用
/// [IgnorePointer] 包住以让点击穿透到底下的 stage。
///
/// 时钟直接读 [positionNow]（播放器的 `playerController.position`）：
/// pause 时自然冻结，seek 时跟着跳——本组件不自起时钟累加。
class FoliaSubtitleOverlay extends StatefulWidget {
  const FoliaSubtitleOverlay({
    super.key,
    required this.lyrics,
    required this.theme,
    required this.settings,
    required this.lyricsFont,
    required this.positionNow,
  });

  final KaraokeLyrics lyrics;
  final FoliaTheme theme;
  final FoliaSubtitleSettings settings;
  final FoliaLyricsFontSettings lyricsFont;

  /// 当前播放位置。直接读播放器控制器即可：暂停时自然冻结、seek 时跟随。
  final Duration Function() positionNow;

  @override
  State<FoliaSubtitleOverlay> createState() => _FoliaSubtitleOverlayState();
}

class _FoliaSubtitleOverlayState extends State<FoliaSubtitleOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  // 仅在「当前行 index 或可见行数」变化时重建子树，避免每帧 setState。
  int _lastIdx = -2;
  int _lastRowCount = -1;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => _tick());
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final nowMs = widget.positionNow().inMilliseconds;
    final lyrics = widget.lyrics;
    final idx = lyrics.lines.isEmpty
        ? -1
        : lyrics.activeIndex(Duration(milliseconds: nowMs));
    final rowCount = _rowSpecs(nowMs).length;
    if (idx != _lastIdx || rowCount != _lastRowCount) {
      _lastIdx = idx;
      _lastRowCount = rowCount;
      setState(() {});
    }
  }

  /// 按当前行 + 配置模式构造字幕行。
  /// mode 只控制副字幕轨内容：translation / romanization / both / none。
  /// 蓝本 subtitleOverlayLayoutFromContentMode(none) = 'current+next'，
  /// 故 none 时底部字幕层显示当前行原文 + 下一句预览（不显示翻译/罗马音轨）。
  /// 后续行取下一 (subtitleOverlayRows-1) 行的同类文本。
  List<_FoliaSubtitleRowSpec> _rowSpecs(int nowMs) {
    final lyrics = widget.lyrics;
    if (lyrics.lines.isEmpty) return const <_FoliaSubtitleRowSpec>[];
    final mode = widget.settings.subtitleContentMode;
    // 第一句尚未开始时（如 seek 到前奏）不显示字幕，跟大字节奏一致。
    if (nowMs < lyrics.lines.first.startMs) {
      return const <_FoliaSubtitleRowSpec>[];
    }
    final idx = lyrics.activeIndex(Duration(milliseconds: nowMs));
    if (idx < 0 || idx >= lyrics.lines.length) {
      return const <_FoliaSubtitleRowSpec>[];
    }

    String textFor(KaraokeLyricLine line) {
      final translation = line.translation?.trim() ?? '';
      final roman = line.roman?.trim() ?? '';
      switch (mode) {
        case 'translation':
          return translation;
        case 'romanization':
          return roman;
        case 'both':
          if (roman.isNotEmpty && translation.isNotEmpty) {
            return '$roman\n$translation';
          }
          return roman.isNotEmpty ? roman : translation;
        case 'none':
        default:
          // 蓝本 none → current+next：当前行（及下句预览）显示歌词原文。
          return line.text.trim();
      }
    }

    final rows = <_FoliaSubtitleRowSpec>[];
    final current = lyrics.lines[idx];
    final currentText = textFor(current);
    if (currentText.isNotEmpty) {
      rows.add(
        _FoliaSubtitleRowSpec(
          text: currentText,
          startMs: current.startMs,
          upcoming: false,
        ),
      );
    }
    final extra = (widget.settings.subtitleOverlayRows - 1).clamp(0, 2);
    for (var i = 1; i <= extra; i++) {
      final nextIdx = idx + i;
      if (nextIdx >= lyrics.lines.length) break;
      final next = lyrics.lines[nextIdx];
      final nextText = textFor(next);
      if (nextText.isEmpty) continue;
      rows.add(
        _FoliaSubtitleRowSpec(
          text: nextText,
          startMs: next.startMs,
          upcoming: true,
        ),
      );
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    if (settings.hidePlayerTranslationSubtitle) {
      return const SizedBox.shrink();
    }
    final nowMs = widget.positionNow().inMilliseconds;
    final rows = _rowSpecs(nowMs);
    if (rows.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return _buildOverlay(size, rows);
      },
    );
  }

  Widget _buildOverlay(Size size, List<_FoliaSubtitleRowSpec> rows) {
    final settings = widget.settings;
    final theme = widget.theme;
    final inherits = settings.subtitleFontInheritsLyrics;
    final lyricsFont = widget.lyricsFont;
    final families = inherits
        ? _foliaFontFamilies(
          lyricsFont.fontStyle,
          lyricsFont.customFontFamily,
          lyricsFont.fallbackFamilies,
        )
        : _foliaFontFamilies(
          settings.subtitleFontStyle,
          settings.subtitleFontFamily,
          settings.subtitleFontFallbackFamilies,
        );
    final scale = inherits ? lyricsFont.fontScale : settings.subtitleFontScale;
    final baseWeight = inherits
        ? lyricsFont.fontWeight
        : settings.subtitleFontWeight;
    final baseFontSize = (size.shortestSide * 0.034).clamp(14.0, 44.0);
    final shadow = <Shadow>[
      Shadow(
        offset: const Offset(0, 1),
        blurRadius: 2,
        color: theme.background.withValues(alpha: 0.24),
      ),
    ];

    final children = <Widget>[];
    for (final row in rows) {
      final rowOpacity =
          settings.subtitleOverlayOpacity * (row.upcoming ? 0.82 : 1.0);
      final style = TextStyle(
        fontSize: baseFontSize * scale * (row.upcoming ? 0.88 : 1.0),
        fontWeight:
            row.upcoming
                ? FontWeight.w400
                : (baseWeight == null
                    ? FontWeight.w400
                    : _foliaFontWeight(baseWeight)),
        color: theme.primary.withValues(alpha: rowOpacity),
        fontFamily: families.first,
        fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
        shadows: shadow,
        height: 1.2,
      );
      Widget text = Text(
        row.text,
        key: ValueKey('${row.startMs}_${row.text}'),
        textAlign: TextAlign.center,
        style: style,
      );
      if (row.upcoming && settings.subtitleUpcomingLyricsBlur) {
        text = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 1, sigmaY: 1),
          child: text,
        );
      }
      children.add(_FoliaSubtitleFadeIn(child: text));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: math.max(12.0, size.height * 0.06),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: children,
          ),
        ),
      ],
    );
  }
}

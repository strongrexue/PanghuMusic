import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_stage_registry.dart';

/// Still (静止) stage style: three static lyric lines — previous / current
/// / next — vertically centered, with no animation of any kind.
///
/// Ported from the Folia blueprint
/// (src/components/visualizer/still/VisualizerStill.tsx:46-92):
///   - [offset -1, 0, 1] rows, gap-8 (32px), px-12 pb-16;
///   - current lyric 2.5rem (40px) / weight 700 / opacity 1,
///     others 3xl (30px) / weight 600 / opacity 0.3;
///   - translation 2xl (24px) / 0.8 / weight 500 when current,
///     xl (20px) / 0.3 / weight 400 otherwise, mt-3 / mt-2;
///   - lyric colour = theme.primaryColor, translation = theme.secondaryColor;
///   - reads line.translation directly, ignoring subtitleContentMode.
///
/// The blueprint's own radial vignette (VisualizerStill.tsx:47) is NOT drawn
/// here: the folia stage page already paints one global vignette through
/// folia_common_background.dart, so a second one would double-darken.
FoliaStageStyle stillStageStyle() => FoliaStageStyle(
  id: 'still',
  label: '静止',
  builder: (context, stage) => StillStageWidget(stage: stage),
);

class StillStageWidget extends StatefulWidget {
  const StillStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<StillStageWidget> createState() => _StillStageState();
}

class _StillStageState extends State<StillStageWidget>
    with SingleTickerProviderStateMixin {
  // The stage page never rebuilds on position ticks (its vm select
  // carries lyrics/track only), so a stateless still froze on the line
  // active at build time. Every other lyric style drives itself with a
  // per-frame ticker (e.g. classic/tilt); still does the same so its
  // three rows follow playback. The tree is three Text rows, so the
  // rebuild is trivial.
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lyrics = widget.stage.lyrics;
    if (lyrics.isEmpty) return const SizedBox.expand();

    final active = lyrics.activeIndex(widget.stage.positionNow());
    final rows = <Widget>[];
    for (final offset in const [-1, 0, 1]) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 32)); // gap-8
      final index = active + offset;
      if (index < 0 || index >= lyrics.lines.length) {
        rows.add(const SizedBox(height: 80)); // blueprint h-20 empty slot
        continue;
      }
      rows.add(_line(lyrics.lines[index], offset == 0));
    }

    return SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.only(left: 48, right: 48, bottom: 64),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: rows,
          ),
        ),
      ),
    );
  }

  Widget _line(KaraokeLyricLine line, bool isCurrent) {
    final theme = widget.stage.theme;
    final children = <Widget>[];

    final text = line.text.trim();
    if (text.isNotEmpty) {
      final size = isCurrent ? 40.0 : 30.0;
      final base = TextStyle(
        fontSize: size,
        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
        color: _withAlpha(theme.primary, isCurrent ? 1.0 : 0.3),
        letterSpacing: size * 0.02,
        height: isCurrent ? 1.25 : null, // leading-tight
        shadows: const <Shadow>[
          Shadow(offset: Offset(0, 3), blurRadius: 6, color: Color(0x33000000)),
        ],
      );
      children.add(
        Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _applyLyricsFont(base),
        ),
      );
    }

    final translation = line.translation?.trim();
    if (translation != null && translation.isNotEmpty) {
      final size = isCurrent ? 24.0 : 20.0;
      final base = TextStyle(
        fontSize: size,
        fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400,
        color: _withAlpha(theme.secondaryColor, isCurrent ? 0.8 : 0.3),
        letterSpacing: size * 0.025,
        shadows: const <Shadow>[
          Shadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x33000000)),
        ],
      );
      children.add(SizedBox(height: isCurrent ? 12 : 8)); // mt-3 / mt-2
      children.add(
        Text(
          translation,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _applyLyricsFont(base),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  Color _withAlpha(Color color, double opacity) =>
      opacity >= 1 ? color : color.withValues(alpha: color.a * opacity);

  /// Same font injection as sonnet_stage.dart:1941-1959 — custom family
  /// first, style-based family next, player + user fallbacks after; scale
  /// and user weight override the blueprint defaults; lyricsOpacity rides
  /// on the colour alpha.
  TextStyle _applyLyricsFont(TextStyle base) {
    final font = widget.stage.lyricsFont;
    final families = _foliaFontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    return base.copyWith(
      fontSize: base.fontSize == null ? null : base.fontSize! * font.fontScale,
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight:
          font.fontWeight == null
              ? base.fontWeight
              : _foliaFontWeight(font.fontWeight),
      color:
          base.color == null
              ? null
              : _withAlpha(base.color!, font.lyricsOpacity),
    );
  }
}

/// Web Inter/Georgia/mono stacks are unavailable on Flutter; map the three
/// style buckets to fonts actually present on device (mirrors
/// sonnet_stage.dart:104-108).
String _foliaFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first; // sans
}

/// Custom family first, then the style family, player stack, user fallbacks —
/// de-duplicated, order preserved (mirrors sonnet_stage.dart:112-132).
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

FontWeight? _foliaFontWeight(int? weight) =>
    weight == null ? null : FontWeight(weight);

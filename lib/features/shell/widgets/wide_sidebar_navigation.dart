import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/glyph.dart';
import 'package:prism_ui/icons/icons.dart' as prism_glyph;
import 'package:prism_ui/icons/prism_glyphs.dart' as prism_glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../../core/ui/cover_image_source.dart';
import '../../../core/ui/music_action_glyphs.dart';
import '../../../theme/app_motion.dart';
import '../../player/player_controller.dart';
import '../../player/widgets/spinning_cover_art.dart';
import '../player_transition.dart';
import '../shell_navigation.dart';
import 'toolbar_metrics.dart';

/// Wide-screen sidebar width (mock Option A).
const double kWideSidebarWidth = 240;

/// Sidebar styling follows the Prism dock, not a custom look: capsule rows
/// (999px radius) whose selected one is a capsule indicator with primary
/// text/icons and the rest fully transparent, and a capsule mini player.
/// Glass follows the system switch (`LiquidGlassScope`): when on, the rail
/// and the capsules are live `LiquidGlass` panes, so frosted/clear and the
/// clarity/transmission/reflection sliders follow the user's `GlassConfig`;
/// when off, the same shapes fall back to solid theme surfaces. Colors
/// always come from the theme, never hardcoded values.

/// Left navigation rail for wide screens (window width >= expanded, 780).
/// Mirrors the bottom dock's four real entries one-to-one — Home, Discovery,
/// Songs, Settings — with the same routes and the same selected-tab mapping;
/// Leaderboards, Playlists and Downloads stay inside Discovery and Songs.
/// Phones keep [FloatingCapsuleBottomNavigation]; this rail is only mounted
/// by [AppShell] on wide screens and never hides on scroll.
class WideSidebarNavigation extends ConsumerWidget {
  const WideSidebarNavigation({
    super.key,
    required this.location,
    required this.routeLocation,
    required this.showPlayer,
  });

  final String location;
  final String routeLocation;
  final bool showPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = switch (toolbarIndexFor(location)) {
      4 => 0, // 首页
      0 => 1, // 发现
      1 => 2, // 歌曲
      _ => 3, // 设置
    };
    const routes = ['/home', '/', '/songs', '/settings'];
    final scheme = Theme.of(context).colorScheme;
    final useGlass = prism.LiquidGlassScope.of(context);
    return SizedBox(
      key: const ValueKey('wide-sidebar-navigation'),
      width: kWideSidebarWidth,
      child: Stack(
        children: [
          // Background layer only: a live glass pane when the system glass
          // switch is on (its style passes through the scope's
          // styleTransform, so frosted/clear follows the user's GlassConfig),
          // solid theme surface when off. The scrolling nav list and the
          // ticking mini player sit above it, not inside it.
          Positioned.fill(
            child: useGlass
                ? prism.LiquidGlass(
                    style: prism.LiquidGlassStyle.menu(
                      prism.Theme.of(context).colorScheme,
                    ),
                    borderRadius: BorderRadius.zero,
                    child: const SizedBox.expand(),
                  )
                : ColoredBox(color: scheme.surfaceContainer),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 1,
              child: ColoredBox(color: scheme.outlineVariant),
            ),
          ),
          SafeArea(
            top: true,
            bottom: true,
            left: false,
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '胖虎音乐',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'PANGHU MUSIC',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                // The nav list scrolls when the rail is short (e.g. a phone in
                // landscape); the hint and the mini player below stay pinned so
                // the mini player is never clipped off the bottom.
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          _SidebarNavItem(
                            glyph: prism_glyphs.AppGlyphs.homeFilled,
                            label: '首页',
                            selected: selectedIndex == 0,
                            onTap: () => navigateToShellTab(
                              context,
                              ref,
                              location,
                              routeLocation,
                              routes[0],
                            ),
                          ),
                          _SidebarNavItem(
                            glyph: prism_glyphs.AppGlyphs.dashboard,
                            label: '发现',
                            selected: selectedIndex == 1,
                            onTap: () => navigateToShellTab(
                              context,
                              ref,
                              location,
                              routeLocation,
                              routes[1],
                            ),
                          ),
                          _SidebarNavItem(
                            glyph: MusicActionGlyphs.musicLibrary,
                            label: '歌曲',
                            selected: selectedIndex == 2,
                            onTap: () => navigateToShellTab(
                              context,
                              ref,
                              location,
                              routeLocation,
                              routes[2],
                            ),
                          ),
                          _SidebarNavItem(
                            glyph: prism_glyphs.AppGlyphs.settings,
                            label: '设置',
                            selected: selectedIndex == 3,
                            onTap: () => navigateToShellTab(
                              context,
                              ref,
                              location,
                              routeLocation,
                              routes[3],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text(
                    '排行榜 / 我的歌单 / 下载仍在发现、歌曲内',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11.5,
                      height: 1.6,
                    ),
                  ),
                ),
                if (showPlayer)
                  _SidebarMiniPlayer(routeLocation: routeLocation),
                const SizedBox(height: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.glyph,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Glyph glyph;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final useGlass = prism.LiquidGlassScope.of(context);
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    final row = Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          prism_glyph.GlyphIcon(glyph, size: 21, color: color),
          const SizedBox(width: 14),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
    // Selected: one capsule indicator aligned to the row (44px, 999px
    // radius) — live glass when the system switch is on, solid
    // primaryContainer when off. Unselected: fully transparent, no fill.
    final Widget indicator = selected
        ? (useGlass
              ? prism.LiquidGlass(
                  style: prism.LiquidGlassStyle.pill(
                    prism.Theme.of(context).colorScheme,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  child: row,
                )
              : Container(
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: row,
                ))
        : row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: indicator,
      ),
    );
  }
}

// Swipe-to-skip feedback, same values as the portrait floating bar: the
// finger scrubs the card contents sideways with resistance; a committed
// swipe slides them out and the next track in.
const double _swipeDragResistance = 0.55;
const double _swipeMaxDrag = 44;
const double _swipeBlockedMaxDrag = 14;
const double _swipeExitExtent = 72;
const double _swipeCommitOffset = 48 * _swipeDragResistance;
const double _swipeFlingOffset = 12 * _swipeDragResistance;
const Duration _swipeExitDuration = Duration(milliseconds: 130);

/// Mini player pinned to the sidebar bottom: a glass capsule (999px radius)
/// with a circular cover, title/artist, a 34px round play button and a 3px
/// progress bar. The cover stays wrapped in [PlayerCoverAnchor] so the
/// shared-cover flight still has its mini destination now that the bottom
/// mini player is gone on wide screens. Position ticks only rebuild the
/// progress bar, not the rail. The row swipes sideways to skip tracks (same
/// swipe-to-skip as the portrait floating bar: left for next, right for
/// previous); the progress bar below it drags to seek. The capsule shell
/// stays put while the contents slide inside it (ToolbarCapsule pattern),
/// so progress ticks don't re-capture the glass; glass follows the system
/// switch and falls back to a solid theme surface when off.
class _SidebarMiniPlayer extends ConsumerStatefulWidget {
  const _SidebarMiniPlayer({required this.routeLocation});

  final String routeLocation;

  @override
  ConsumerState<_SidebarMiniPlayer> createState() => _SidebarMiniPlayerState();
}

class _SidebarMiniPlayerState extends ConsumerState<_SidebarMiniPlayer>
    with SingleTickerProviderStateMixin {
  // Horizontal offset of the card contents in logical pixels.
  late final AnimationController _shift = AnimationController.unbounded(
    vsync: this,
  );
  VoidCallback? _pendingSkip;

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  bool _canSwitchToward(PlayerState state, double direction) {
    if (!state.hasTrack || state.loading) return false;
    return direction < 0 ? state.canPlayNext : state.canPlayPrevious;
  }

  void _startHorizontalDrag(DragStartDetails details) {
    _shift.stop();
    // A new swipe during the exit animation still honours the earlier swipe.
    _pendingSkip?.call();
  }

  void _updateHorizontalDrag(DragUpdateDetails details) {
    final dx = details.delta.dx;
    final target = _shift.value + dx * _swipeDragResistance;
    final limit = _canSwitchToward(ref.read(playerControllerProvider), target)
        ? _swipeMaxDrag
        : _swipeBlockedMaxDrag;
    _shift.value = target.clamp(-limit, limit).toDouble();
  }

  void _cancelHorizontalDrag() {
    _settle(0);
  }

  void _finishHorizontalDrag(DragEndDetails details) {
    final offset = _shift.value;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final fling =
        offset.abs() >= _swipeFlingOffset &&
        velocity.abs() >= 450 &&
        velocity.sign == offset.sign;
    final direction = fling ? velocity : offset;
    final commit = offset.abs() >= _swipeCommitOffset || fling;
    if (!commit ||
        !_canSwitchToward(ref.read(playerControllerProvider), direction)) {
      _settle(velocity * _swipeDragResistance);
      return;
    }
    _runSwitch(direction < 0 ? -1 : 1);
  }

  void _settle(double velocity) {
    _shift.animateWith(
      SpringSimulation(AppMotion.standardSpring, _shift.value, 0, velocity),
    );
  }

  void _runSwitch(int sign) {
    final controller = ref.read(playerControllerProvider.notifier);
    void skip() {
      _pendingSkip = null;
      unawaited(sign < 0 ? controller.playNext() : controller.playPrevious());
    }

    if (MediaQuery.disableAnimationsOf(context)) {
      _shift.value = 0;
      skip();
      return;
    }
    _pendingSkip = skip;
    // TickerFuture never completes when stopped, so an interrupted exit simply
    // leaves the skip to _startHorizontalDrag.
    _shift
        .animateTo(
          sign * _swipeExitExtent,
          duration: _swipeExitDuration,
          curve: AppMotion.emphasizedAccelerate,
        )
        .whenComplete(() {
          if (!mounted || !identical(_pendingSkip, skip)) return;
          skip();
          // The incoming track enters from the opposite side.
          _shift.value = -sign * _swipeExitExtent;
          _shift.animateTo(
            0,
            duration: AppMotion.medium,
            curve: AppMotion.emphasizedDecelerate,
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(
      playerControllerProvider.select(
        (s) => (
          track: s.track,
          playing: s.playing,
          loading: s.loading,
          buffering: s.buffering,
          ended: s.processingState == PlayerProcessingState.completed,
        ),
      ),
    );
    final controller = ref.read(playerControllerProvider.notifier);
    final track = vm.track;
    final canControl = track != null && !vm.loading;
    final scheme = Theme.of(context).colorScheme;
    final useGlass = prism.LiquidGlassScope.of(context);
    final prismColors = prism.Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('wide-sidebar-mini-player'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Stack(
        children: [
          // Static capsule shell: live glass when the system switch is on
          // (frosted/clear follows the user's GlassConfig through the
          // scope's styleTransform), solid theme surface when off. The
          // sliding contents float above it, so progress ticks and swipes
          // never re-capture the glass.
          Positioned.fill(
            child: useGlass
                ? prism.LiquidGlass(
                    style: prism.LiquidGlassStyle.pill(prismColors),
                    borderRadius: BorderRadius.circular(999),
                    shadows: prism.dockShadows(prismColors),
                    child: const SizedBox.expand(),
                  )
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.shadow.withValues(
                            alpha: scheme.brightness == Brightness.light
                                ? 0.08
                                : 0.18,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
          ),
          // Keep the sliding contents inside the capsule's rounded ends.
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: AnimatedBuilder(
                animation: _shift,
                builder: (context, child) {
                  final progress = (_shift.value.abs() / _swipeExitExtent)
                      .clamp(0.0, 1.0)
                      .toDouble();
                  return Opacity(
                    opacity: 1 - Curves.easeIn.transform(progress) * 0.9,
                    child: Transform.translate(
                      offset: Offset(_shift.value, 0),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: _startHorizontalDrag,
                      onHorizontalDragUpdate: _updateHorizontalDrag,
                      onHorizontalDragEnd: _finishHorizontalDrag,
                      onHorizontalDragCancel: _cancelHorizontalDrag,
                      child: Row(
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => openPlayer(
                              context,
                              returnLocation: widget.routeLocation,
                            ),
                            child: PlayerCoverAnchor(
                              expanded: false,
                              child: SizedBox.square(
                                dimension: 46,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: track == null
                                      ? ColoredBox(
                                          color: scheme.surfaceContainerHighest,
                                          child: Center(
                                            child: Icon(
                                              Icons.album_rounded,
                                              size: 20,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        )
                                      : PlayerArtworkImage(
                                          url: CoverImageSource.normalizeUrl(
                                            track.coverUrl,
                                            size: CoverImageSource
                                                .playerCoverSize,
                                          ),
                                          bytes: track.coverBytes,
                                          placeholder: ColoredBox(
                                            color:
                                                scheme.surfaceContainerHighest,
                                            child: Center(
                                              child: Icon(
                                                Icons.album_rounded,
                                                size: 20,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => openPlayer(
                                context,
                                returnLocation: widget.routeLocation,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    track?.title ?? '暂无播放',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: scheme.onSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                  ),
                                  if (track != null) ...[
                                    const SizedBox(height: 1),
                                    Text(
                                      track.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                        fontSize: 12,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          _SidebarPlayButton(
                            playing: vm.playing,
                            showSpinner: vm.loading || vm.buffering,
                            ended: vm.ended,
                            canControl: canControl,
                            onToggle: vm.ended
                                ? controller.replay
                                : controller.toggle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _SidebarProgressBar(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarPlayButton extends StatelessWidget {
  const _SidebarPlayButton({
    required this.playing,
    required this.showSpinner,
    required this.ended,
    required this.canControl,
    required this.onToggle,
  });

  final bool playing;
  final bool showSpinner;
  final bool ended;
  final bool canControl;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Widget icon;
    if (showSpinner) {
      icon = SizedBox.square(
        dimension: 15,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: scheme.onPrimary,
        ),
      );
    } else {
      icon = Icon(
        ended
            ? Icons.replay_rounded
            : playing
            ? Icons.pause_rounded
            : Icons.play_arrow_rounded,
        size: 18,
        color: scheme.onPrimary,
      );
    }
    return IconButton(
      tooltip: ended
          ? '重播'
          : playing
          ? '暂停'
          : '播放',
      onPressed: canControl ? onToggle : null,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
      style: IconButton.styleFrom(
        backgroundColor: scheme.primary,
        disabledBackgroundColor: scheme.primary.withValues(alpha: 0.4),
        shape: const CircleBorder(),
        minimumSize: const Size.square(34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: icon,
    );
  }
}

/// The 3px progress bar under the mini player, tap- and drag-to-seek: the
/// bar fills to the finger's position while scrubbing and seeks there on
/// release. The bar itself stays 3px; the 20px hit strip only makes it
/// tappable. No track or a zero duration disables seeking.
class _SidebarProgressBar extends ConsumerStatefulWidget {
  const _SidebarProgressBar();

  @override
  ConsumerState<_SidebarProgressBar> createState() =>
      _SidebarProgressBarState();
}

class _SidebarProgressBarState extends ConsumerState<_SidebarProgressBar> {
  bool _scrubbing = false;
  double _scrubFraction = 0;

  bool _canSeek() {
    final state = ref.read(playerControllerProvider);
    return state.track != null && state.duration.inMilliseconds > 0;
  }

  double _fractionFor(double dx) {
    final width = context.size?.width ?? 0;
    if (width <= 0) return 0;
    return (dx / width).clamp(0.0, 1.0).toDouble();
  }

  void _seekToFraction(double fraction) {
    final totalMs = ref.read(playerControllerProvider).duration.inMilliseconds;
    if (totalMs <= 0) return;
    final target = Duration(milliseconds: (fraction * totalMs).round());
    unawaited(ref.read(playerControllerProvider.notifier).seek(target));
  }

  void _onTapDown(TapDownDetails details) {
    if (!_canSeek()) return;
    setState(() {
      _scrubbing = true;
      _scrubFraction = _fractionFor(details.localPosition.dx);
    });
  }

  void _onTapUp(TapUpDetails details) {
    if (!_scrubbing) return;
    final fraction = _scrubFraction;
    setState(() => _scrubbing = false);
    _seekToFraction(fraction);
  }

  void _onTapCancel() {
    if (_scrubbing) setState(() => _scrubbing = false);
  }

  void _onDragStart(DragStartDetails details) {
    if (!_canSeek()) return;
    setState(() {
      _scrubbing = true;
      _scrubFraction = _fractionFor(details.localPosition.dx);
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_scrubbing) return;
    setState(() => _scrubFraction = _fractionFor(details.localPosition.dx));
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_scrubbing) return;
    final fraction = _scrubFraction;
    setState(() => _scrubbing = false);
    _seekToFraction(fraction);
  }

  void _onDragCancel() {
    if (_scrubbing) setState(() => _scrubbing = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(
      playerControllerProvider.select((s) {
        final total = s.duration.inMilliseconds;
        if (total <= 0) return 0.0;
        return (s.position.inMilliseconds / total).clamp(0.0, 1.0).toDouble();
      }),
    );
    final shown = _scrubbing ? _scrubFraction : progress;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: _onDragCancel,
      child: SizedBox(
        height: 20,
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: shown,
              minHeight: 3,
              backgroundColor: scheme.onSurface.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}

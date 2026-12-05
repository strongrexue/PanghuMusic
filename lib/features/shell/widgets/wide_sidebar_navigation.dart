import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/glyph.dart';
import 'package:prism_ui/icons/icons.dart' as prism_glyph;
import 'package:prism_ui/icons/prism_glyphs.dart' as prism_glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../../core/storage/settings_store.dart';
import '../../../core/ui/music_action_glyphs.dart';
import '../../../theme/app_motion.dart';
import '../../player/lyric_parser.dart';
import '../../player/player_controller.dart';
import '../../player/widgets/lyric_sweep_line.dart';
import '../../player/widgets/spinning_cover_art.dart';
import 'mini_player_data_source.dart';
import '../player_transition.dart';
import '../shell_navigation.dart' as shell_nav;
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
                            onTap: () => shell_nav.navigateToShellTab(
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
                            onTap: () => shell_nav.navigateToShellTab(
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
                            onTap: () => shell_nav.navigateToShellTab(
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
                            onTap: () => shell_nav.navigateToShellTab(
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

/// Portrait mini bar size, ported as-is: 40px filled-tonal play button.
const double _kSidebarPlayButtonSize = 40;

/// 桌面歌词窗口的基准宽：胶囊内容按 640 宽排版，窗口实际宽按比例等比缩放。
const double kDesktopLyricsBaseWidth = 640;

/// 大号胶囊（桌面歌词）的几何常量：锁定态歌词行放宽到整窗内容宽时，
/// 左移量 = 封面槽 + 封面后的间距，目标宽 = 基准宽 − 两侧内边距。
const double _kLargeCoverSlotSize = 64;
const double _kLargeCoverGap = 16;
const double _kLargeCapsulePadding = 20;

/// Mini player pinned to the sidebar bottom. Thin wrapper around
/// [MiniPlayerCapsule] projecting `playerControllerProvider` through
/// [_RiverpodMiniPlayerDataSource]. The desktop lyrics window does not
/// use this widget; it uses [MiniPlayerCapsule] directly.
class _SidebarMiniPlayer extends ConsumerStatefulWidget {
  const _SidebarMiniPlayer({required this.routeLocation});

  final String routeLocation;

  @override
  ConsumerState<_SidebarMiniPlayer> createState() => _SidebarMiniPlayerState();
}

class _SidebarMiniPlayerState extends ConsumerState<_SidebarMiniPlayer> {
  late final _RiverpodMiniPlayerDataSource _riverpodSource;

  @override
  void initState() {
    super.initState();
    _riverpodSource = _RiverpodMiniPlayerDataSource(
      ref,
      routeLocation: widget.routeLocation,
    );
  }

  @override
  void dispose() {
    _riverpodSource.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The player open/close transition collapses into this capsule:
    // hook the same surface anchor the portrait floating bar uses, so
    // the return animation lands on the sidebar mini player instead of
    // the portrait fallback rect. Only one of the two bars is ever in
    // the tree (isWide is mutually exclusive), so the shared GlobalKey
    // never collides. The key sits on the capsule itself, not the
    // margin Container — the captured rect is the capsule's visible
    // bounds, margins excluded.
    final transition = PlayerTransitionScope.maybeOf(context);
    return Container(
      key: const ValueKey('wide-sidebar-mini-player'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: RepaintBoundary(
        key: transition?.surfaceKey,
        child: MiniPlayerCapsule(source: _riverpodSource),
      ),
    );
  }
}

/// 侧栏迷你播放器的 Riverpod 数据源：把 playerControllerProvider 投影成
/// [MiniPlayerSnapshot]。select 只取当前行对象（同一行内 position 高频
/// 更新时行对象引用不变，快照相等，迷你条不重建）；position 单独一路
/// listenable，供逐字染色 / 进度边框 / 扫掠用锚点。
class _RiverpodMiniPlayerDataSource implements MiniPlayerDataSource {
  _RiverpodMiniPlayerDataSource(this._ref, {required this.routeLocation}) {
    _snapshotSubscription = _ref.listenManual(
      playerControllerProvider.select((s) {
        final lyricIndex = s.lyricLoading || s.lyrics.isEmpty
            ? -1
            : s.lyrics.activeIndex(s.position);
        return MiniPlayerSnapshot(
          track: s.track,
          playing: s.playing,
          loading: s.loading,
          buffering: s.buffering,
          ended: s.processingState == PlayerProcessingState.completed,
          lyricLine: lyricIndex >= 0 ? s.lyrics.lines[lyricIndex] : null,
          canPlayNext: s.canPlayNext,
          canPlayPrevious: s.canPlayPrevious,
          durationMs: s.duration.inMilliseconds,
        );
      }),
      (_, next) {
        _snapshot.value = next;
        _playing.value = next.playing;
        _buffering.value = next.buffering;
      },
      fireImmediately: true,
    );
    _positionSubscription = _ref.listenManual(
      playerControllerProvider.select((s) => s.position.inMilliseconds),
      (_, next) => _positionMs.value = next,
      fireImmediately: true,
    );
  }

  final WidgetRef _ref;
  final String routeLocation;

  final _snapshot = ValueNotifier<MiniPlayerSnapshot>(
    const MiniPlayerSnapshot(),
  );
  final _positionMs = ValueNotifier<int>(0);
  final _playing = ValueNotifier<bool>(false);
  final _buffering = ValueNotifier<bool>(false);
  late final ProviderSubscription<MiniPlayerSnapshot> _snapshotSubscription;
  late final ProviderSubscription<int> _positionSubscription;

  @override
  ValueListenable<MiniPlayerSnapshot> get snapshotListenable => _snapshot;

  @override
  ValueListenable<int> get positionMsListenable => _positionMs;

  @override
  ValueListenable<bool> get playingListenable => _playing;

  @override
  ValueListenable<bool> get bufferingListenable => _buffering;

  void dispose() {
    _snapshotSubscription.close();
    _positionSubscription.close();
    _snapshot.dispose();
    _positionMs.dispose();
    _playing.dispose();
    _buffering.dispose();
  }

  @override
  void togglePlay() {
    unawaited(_ref.read(playerControllerProvider.notifier).toggle());
  }

  @override
  void replay() {
    unawaited(_ref.read(playerControllerProvider.notifier).replay());
  }

  @override
  void playNext() {
    unawaited(_ref.read(playerControllerProvider.notifier).playNext());
  }

  @override
  void playPrevious() {
    unawaited(_ref.read(playerControllerProvider.notifier).playPrevious());
  }

  @override
  void openPlayer(BuildContext context) {
    shell_nav.openPlayer(context, returnLocation: routeLocation);
  }
}

/// 迷你播放器胶囊：侧栏与桌面歌词窗口共用的同一份 UI — 旋转封面、歌名、
/// 当前歌词行（逐字扫掠）、播放键、胶囊外圈进度、左右滑切歌。
///
/// [large] 是桌面歌词的大号尺寸（封面 64、歌名 16、歌手 12、歌词行 22、
/// 播放键 46、胶囊 padding 14/20）；false 是侧栏尺寸。
/// [locked] 是桌面歌词的锁定态：只剩歌词行，其余元素用 Visibility 藏起来
/// （占位保留、不回流、不移位），卡片背景透明、无边框无阴影；歌词字号
/// 30，宽度放到整窗内容宽（左沿贴卡片左内边、右沿贴卡片右内边），上沿不
/// 动；长行靠 FittedBox scaleDown 整行塞下。
/// [useChannelCover] 为 true 时封面用通道推来的播放 / 方封面状态
/// （歌词窗口没有 playerControllerProvider，见 SpinningCoverArt 的
/// playingOverride / squareOverride）。
class MiniPlayerCapsule extends ConsumerStatefulWidget {
  const MiniPlayerCapsule({
    super.key,
    required this.source,
    this.large = false,
    this.locked = false,
    this.showLockButton = false,
    this.onLockToggle,
    this.useChannelCover = false,
  });

  final MiniPlayerDataSource source;
  final bool large;
  final bool locked;
  final bool showLockButton;
  final VoidCallback? onLockToggle;
  final bool useChannelCover;

  @override
  ConsumerState<MiniPlayerCapsule> createState() => _MiniPlayerCapsuleState();
}

class _MiniPlayerCapsuleState extends ConsumerState<MiniPlayerCapsule>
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

  bool _canSwitchToward(double direction) {
    final snapshot = widget.source.snapshotListenable.value;
    if (snapshot.track == null || snapshot.loading) return false;
    return direction < 0 ? snapshot.canPlayNext : snapshot.canPlayPrevious;
  }

  void _startHorizontalDrag(DragStartDetails details) {
    _shift.stop();
    // A new swipe during the exit animation still honours the earlier swipe.
    _pendingSkip?.call();
  }

  void _updateHorizontalDrag(DragUpdateDetails details) {
    final dx = details.delta.dx;
    final target = _shift.value + dx * _swipeDragResistance;
    final limit = _canSwitchToward(target)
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
    if (!commit || !_canSwitchToward(direction)) {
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
    void skip() {
      _pendingSkip = null;
      if (sign < 0) {
        widget.source.playNext();
      } else {
        widget.source.playPrevious();
      }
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
    final large = widget.large;
    final locked = widget.locked;
    final scheme = Theme.of(context).colorScheme;
    final useGlass = prism.LiquidGlassScope.of(context);
    final prismColors = prism.Theme.of(context).colorScheme;
    final square = ref.watch(
      settingsProvider.select((settings) => settings.squareAlbumCoverEnabled),
    );
    final coverSlotSize = large ? _kLargeCoverSlotSize : 40.0;
    final coverSize = coverSlotSize * (square ? 0.82 : 1.0);
    final playSize = large ? 46.0 : _kSidebarPlayButtonSize;
    final contentPadding = large
        ? const EdgeInsets.fromLTRB(
            _kLargeCapsulePadding,
            14,
            _kLargeCapsulePadding,
            14,
          )
        : const EdgeInsets.fromLTRB(12, 10, 12, 10);
    return Stack(
      children: [
        // Static capsule shell: live glass when the system switch is on
        // (frosted/clear follows the user's GlassConfig through the
        // scope's styleTransform), solid theme surface when off. The
        // sliding contents float above it, so progress ticks and swipes
        // never re-capture the glass. Locked: transparent, no border,
        // no shadow — the lyric line floats on the desktop as plain text.
        Positioned.fill(
          child: locked
              ? const SizedBox.shrink()
              : useGlass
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
        // Progress border around the whole capsule, portrait
        // ToolbarCapsule style: only this overlay watches position, so
        // playback ticks repaint just the border — never the glass pane
        // (it is a sibling, not a child of the LiquidGlass) and never
        // the sliding contents above it. Locked: no progress display.
        if (!locked)
          Positioned.fill(
            child: ValueListenableBuilder<MiniPlayerSnapshot>(
              valueListenable: widget.source.snapshotListenable,
              builder: (context, snapshot, _) => _SidebarProgressBorder(
                color: scheme.primary.withValues(
                  alpha: scheme.brightness == Brightness.light ? 0.72 : 0.86,
                ),
                positionMsListenable: widget.source.positionMsListenable,
                durationMs: snapshot.durationMs,
              ),
            ),
          ),
        // Keep the sliding contents inside the capsule's rounded ends.
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: contentPadding,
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
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: _startHorizontalDrag,
                onHorizontalDragUpdate: _updateHorizontalDrag,
                onHorizontalDragEnd: _finishHorizontalDrag,
                onHorizontalDragCancel: _cancelHorizontalDrag,
                child: ValueListenableBuilder<MiniPlayerSnapshot>(
                  valueListenable: widget.source.snapshotListenable,
                  builder: (context, snapshot, _) {
                    final track = snapshot.track;
                    final canControl = track != null && !snapshot.loading;
                    return Row(
                      children: [
                        Visibility(
                          visible: !locked,
                          maintainSize: true,
                          maintainState: true,
                          maintainAnimation: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => widget.source.openPlayer(context),
                            child: SizedBox.square(
                              dimension: coverSlotSize,
                              child: Center(
                                // Measure the artwork itself as the flight
                                // endpoint; the outer slot only preserves
                                // the text's alignment.
                                child: PlayerCoverAnchor(
                                  expanded: false,
                                  child: SizedBox.square(
                                    dimension: coverSize,
                                    child: track == null
                                        ? _SidebarIdleCover(
                                            scheme: scheme,
                                            size: coverSize,
                                          )
                                        : SpinningCoverArt(
                                            track: track,
                                            size: coverSize,
                                            playingOverride:
                                                widget.useChannelCover
                                                ? snapshot.playing
                                                : null,
                                            squareOverride:
                                                widget.useChannelCover
                                                ? square
                                                : null,
                                            placeholder: ColoredBox(
                                              color: scheme
                                                  .surfaceContainerHighest,
                                              child: Center(
                                                child: Icon(
                                                  Icons.album_rounded,
                                                  size: large ? 28 : 20,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: large ? _kLargeCoverGap : 10),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => widget.source.openPlayer(context),
                            child: _SidebarTrackLabels(
                              track: track,
                              scheme: scheme,
                              lyricLine: snapshot.lyricLine,
                              source: widget.source,
                              large: large,
                              locked: locked,
                            ),
                          ),
                        ),
                        Visibility(
                          visible: !locked,
                          maintainSize: true,
                          maintainState: true,
                          maintainAnimation: true,
                          child: _SidebarPlayButton(
                            playing: snapshot.playing,
                            showSpinner: snapshot.loading || snapshot.buffering,
                            ended: snapshot.ended,
                            canControl: canControl,
                            size: playSize,
                            onToggle: snapshot.ended
                                ? widget.source.replay
                                : widget.source.togglePlay,
                          ),
                        ),
                        if (widget.showLockButton) ...[
                          const SizedBox(width: 6),
                          Visibility(
                            visible: !locked,
                            maintainSize: true,
                            maintainState: true,
                            maintainAnimation: true,
                            child: _SidebarLockButton(
                              onTap: widget.onLockToggle,
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 桌面歌词窗口里的锁按钮：请主窗口切换锁定（主窗口是锁定状态的唯一来源）。
class _SidebarLockButton extends StatelessWidget {
  const _SidebarLockButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 34,
      child: IconButton(
        tooltip: '锁定桌面歌词',
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        style: IconButton.styleFrom(
          side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.22)),
          shape: const CircleBorder(),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(Icons.lock_open_rounded, size: 18, color: scheme.onSurface),
      ),
    );
  }
}

/// Progress border around the whole mini-player capsule, portrait
/// ToolbarCapsule style: a stroke along the capsule's rounded-rect path,
/// starting at the top edge and running clockwise, in primary. Only this
/// overlay watches position (via [positionMsListenable], never the player
/// provider directly), so playback ticks repaint just the border, never
/// the glass pane or the sliding contents. Paused, the border holds at
/// the current progress.
class _SidebarProgressBorder extends StatelessWidget {
  const _SidebarProgressBorder({
    required this.color,
    required this.positionMsListenable,
    required this.durationMs,
  });

  final Color color;

  /// Current position in milliseconds (local interpolation in the lyrics
  /// window, provider position in the sidebar).
  final ValueListenable<int> positionMsListenable;

  /// Total duration in milliseconds; 0 means unknown (border hidden).
  final int durationMs;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: positionMsListenable,
      builder: (context, positionMs, _) {
        final playbackProgress = durationMs <= 0
            ? 0.0
            : (positionMs / durationMs).clamp(0.0, 1.0).toDouble();
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: playbackProgress),
          duration: AppMotion.short,
          curve: AppMotion.emphasized,
          builder: (context, progress, _) => CustomPaint(
            painter: _SidebarProgressBorderPainter(
              progress: progress,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

class _SidebarProgressBorderPainter extends CustomPainter {
  const _SidebarProgressBorderPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    if (clamped <= 0 || size.isEmpty) return;

    final inset = toolbarProgressStrokeWidth / 2;
    final rect =
        Offset(inset, inset) &
        Size(
          size.width - toolbarProgressStrokeWidth,
          size.height - toolbarProgressStrokeWidth,
        );
    final radius = Radius.circular(rect.height / 2);
    final path = Path()
      ..moveTo(rect.left + rect.height / 2, rect.top)
      ..lineTo(rect.right - rect.height / 2, rect.top)
      ..arcToPoint(
        Offset(rect.right - rect.height / 2, rect.bottom),
        radius: radius,
      )
      ..lineTo(rect.left + rect.height / 2, rect.bottom)
      ..arcToPoint(
        Offset(rect.left + rect.height / 2, rect.top),
        radius: radius,
      )
      ..close();
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = toolbarProgressStrokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * clamped), paint);
      break;
    }
  }

  @override
  bool shouldRepaint(covariant _SidebarProgressBorderPainter oldDelegate) =>
      progress != oldDelegate.progress || color != oldDelegate.color;
}

class _SidebarPlayButton extends StatelessWidget {
  const _SidebarPlayButton({
    required this.playing,
    required this.showSpinner,
    required this.ended,
    required this.canControl,
    required this.onToggle,
    this.size = _kSidebarPlayButtonSize,
  });

  final bool playing;
  final bool showSpinner;
  final bool ended;
  final bool canControl;
  final VoidCallback onToggle;

  /// Button diameter: 40 in the sidebar, 46 in the large lyrics capsule.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.onPrimaryContainer.withValues(
      alpha: canControl ? 1 : 0.35,
    );
    final Widget glyph;
    if (showSpinner) {
      glyph = SizedBox.square(
        key: const ValueKey('sidebar-play:spinner'),
        dimension: size * 0.4,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
      );
    } else {
      final icon = ended
          ? Icons.replay_rounded
          : playing
          ? Icons.pause_rounded
          : Icons.play_arrow_rounded;
      glyph = Icon(
        icon,
        key: ValueKey('sidebar-play:${icon.codePoint}'),
        size: size * 0.65,
        color: color,
      );
    }
    return IconButton.filledTonal(
      tooltip: ended
          ? '重播'
          : playing
          ? '暂停'
          : '播放',
      onPressed: canControl ? onToggle : null,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: size, height: size),
      style: IconButton.styleFrom(
        backgroundColor: scheme.primaryContainer,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.05),
        shape: const CircleBorder(),
        minimumSize: Size.square(size),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.medium,
        switchInCurve: AppMotion.emphasizedDecelerate,
        switchOutCurve: AppMotion.emphasizedAccelerate,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
              child: child,
            ),
          );
        },
        child: glyph,
      ),
    );
  }
}

/// Title + subtitle in the portrait mini bar's style: the subtitle
/// prefers the current lyric line (per-word karaoke coloring, or a sweep
/// when the line has no word timings) and falls back to the artist when
/// there is no lyric line at all (switch off / loading / no valid line).
/// Always at most two lines, so the capsule height is fixed.
///
/// [locked] is the desktop-lyrics locked state: the title is hidden but
/// keeps its height (so the lyric line's top edge stays put), the lyric
/// slot grows to the full content width (left edge on the capsule's left
/// inner edge, right edge on the right inner edge) via [OverflowBox] +
/// translate — the same lyric widget, only re-anchored — and long lines
/// shrink to fit with [FittedBox] instead of truncating.
class _SidebarTrackLabels extends StatelessWidget {
  const _SidebarTrackLabels({
    required this.track,
    required this.scheme,
    required this.lyricLine,
    required this.source,
    required this.large,
    required this.locked,
  });

  final PlayerTrack? track;
  final ColorScheme scheme;
  final KaraokeLyricLine? lyricLine;
  final MiniPlayerDataSource source;
  final bool large;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final track = this.track;
    final titleSize = large ? 16.0 : 14.0;
    final lyricSize = large ? 22.0 : 11.5;
    final artistSize = large ? 12.0 : 11.5;
    if (track == null) {
      return Text(
        '暂无播放',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
          fontSize: locked ? 30 : titleSize,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    final artist = track.artist.trim();
    final lyricLine = this.lyricLine;
    final lyricFontSize = locked ? 30.0 : lyricSize;
    final Widget lyricSlot;
    if (lyricLine != null) {
      lyricSlot = _SidebarMiniKaraokeText(
        line: lyricLine,
        base: scheme.onSurfaceVariant,
        accent: scheme.primary,
        fontSize: lyricFontSize,
        source: source,
      );
    } else if (artist.isNotEmpty) {
      lyricSlot = Text(
        artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: scheme.onSurfaceVariant,
          fontSize: locked ? lyricFontSize : artistSize,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      );
    } else {
      lyricSlot = const SizedBox.shrink();
    }
    // Large capsule (desktop lyrics): long lines shrink to fit the slot
    // instead of truncating — FittedBox lays its child out unconstrained,
    // so a long single line reports its natural width and scales down.
    // Locked: the slot also breaks out of the text column to the full
    // content width (600 = 640 base − 2×20 padding), shifted left past
    // the hidden cover slot + gap; the title above keeps its height, so
    // the lyric line's top edge does not move.
    Widget slot = lyricSlot;
    if (large) {
      slot = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: slot,
      );
    }
    if (locked) {
      slot = OverflowBox(
        minWidth: kDesktopLyricsBaseWidth - 2 * _kLargeCapsulePadding,
        maxWidth: kDesktopLyricsBaseWidth - 2 * _kLargeCapsulePadding,
        alignment: Alignment.centerLeft,
        child: Transform.translate(
          offset: const Offset(-(_kLargeCoverSlotSize + _kLargeCoverGap), 0),
          child: slot,
        ),
      );
    }
    final hasSubtitle = lyricLine != null || artist.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: !locked,
          maintainSize: true,
          maintainState: true,
          maintainAnimation: true,
          child: Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: titleSize,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ),
        if (hasSubtitle) ...[SizedBox(height: large ? 6 : 1), slot],
      ],
    );
  }
}

/// Mini-player karaoke lyric, driven by the capsule's [MiniPlayerDataSource]
/// instead of the player provider, so only this line rebuilds on playback
/// ticks, not the whole mini player.
/// - Lines with per-word timings: sung words use the accent color, unsung
///   words keep the base color (`sung = positionMs >= word.endMs`).
/// - Lines without word timings: [LyricSweepLine] (the KTV / lyrics-page
///   anchor-interpolation sweep) over the same anchor position.
class _SidebarMiniKaraokeText extends StatelessWidget {
  const _SidebarMiniKaraokeText({
    required this.line,
    required this.base,
    required this.accent,
    required this.fontSize,
    required this.source,
  });

  final KaraokeLyricLine line;
  final Color base;
  final Color accent;
  final double fontSize;
  final MiniPlayerDataSource source;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );
    if (line.words.isEmpty) {
      // No word timings: sweep the whole line. endMs is the line's own
      // end (the next line's start, which the mini-lyrics panel uses as
      // the sweep limit, is not carried in the snapshot).
      return LyricSweepLine(
        line: line,
        endMs: line.endMs,
        anchorMs: source.positionMsListenable,
        playing: source.playingListenable,
        buffering: source.bufferingListenable,
        accent: accent,
        style: style.copyWith(color: base),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return ValueListenableBuilder<int>(
      valueListenable: source.positionMsListenable,
      builder: (context, positionMs, _) {
        final spans = <TextSpan>[];
        for (final word in line.words) {
          final sung = positionMs >= word.endMs;
          spans.add(
            TextSpan(
              text: word.text,
              style: style.copyWith(color: sung ? accent : base),
            ),
          );
        }
        return RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            children: spans,
            style: style.copyWith(color: base),
          ),
        );
      },
    );
  }
}

class _SidebarIdleCover extends ConsumerWidget {
  const _SidebarIdleCover({required this.scheme, required this.size});

  final ColorScheme scheme;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final square = ref.watch(
      settingsProvider.select((settings) => settings.squareAlbumCoverEnabled),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square
            ? BorderRadius.circular(size * kSquareCoverRadiusFactor)
            : null,
        color: scheme.surfaceContainerHighest,
      ),
      child: Center(
        child: Icon(
          Icons.album_rounded,
          size: 20,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/glyph.dart';
import 'package:prism_ui/icons/icons.dart' as prism_glyph;
import 'package:prism_ui/icons/prism_glyphs.dart' as prism_glyphs;

import '../../../core/ui/cover_image_source.dart';
import '../../../core/ui/music_action_glyphs.dart';
import '../../player/player_controller.dart';
import '../../player/widgets/spinning_cover_art.dart';
import '../player_transition.dart';
import '../shell_navigation.dart';
import 'toolbar_metrics.dart';

/// Wide-screen sidebar width (mock Option A).
const double kWideSidebarWidth = 240;

/// Sidebar colors come from the theme, not a hardcoded green: the rail uses
/// [ColorScheme.surfaceContainer] (one depth step above the content
/// [ColorScheme.surface], so it reads as a rail by depth in light and dark
/// mode), labels use onSurface/onSurfaceVariant, and the selected row and the
/// play button use the seed-derived primary roles.

/// Left navigation rail for wide screens (window width >= expanded, 840).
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
    return Container(
      key: const ValueKey('wide-sidebar-navigation'),
      width: kWideSidebarWidth,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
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
            Padding(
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
            const Spacer(),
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
    final color =
        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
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
        ),
      ),
    );
  }
}

/// Mini player pinned to the sidebar bottom (mock Option A): 46px cover,
/// title/artist, a 34px round play button and a 3px progress bar. The cover
/// stays wrapped in [PlayerCoverAnchor] so the shared-cover flight still has
/// its mini destination now that the bottom mini player is gone on wide
/// screens. Position ticks only rebuild the progress bar, not the rail.
class _SidebarMiniPlayer extends ConsumerWidget {
  const _SidebarMiniPlayer({required this.routeLocation});

  final String routeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    return Container(
      key: const ValueKey('wide-sidebar-mini-player'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    openPlayer(context, returnLocation: routeLocation),
                child: PlayerCoverAnchor(
                  expanded: false,
                  child: SizedBox.square(
                    dimension: 46,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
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
                                size: CoverImageSource.playerCoverSize,
                              ),
                              bytes: track.coverBytes,
                              placeholder: ColoredBox(
                                color: scheme.surfaceContainerHighest,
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
                  onTap: () =>
                      openPlayer(context, returnLocation: routeLocation),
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
                onToggle: vm.ended ? controller.replay : controller.toggle,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _SidebarProgressBar(),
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

class _SidebarProgressBar extends ConsumerWidget {
  const _SidebarProgressBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(
      playerControllerProvider.select((s) {
        final total = s.duration.inMilliseconds;
        if (total <= 0) return 0.0;
        return (s.position.inMilliseconds / total).clamp(0.0, 1.0).toDouble();
      }),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 3,
        backgroundColor: scheme.onSurface.withValues(alpha: 0.15),
        valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
      ),
    );
  }
}

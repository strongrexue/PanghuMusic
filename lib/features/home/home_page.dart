import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/app_refresh_indicator.dart';
import '../../core/ui/app_toast.dart';
import '../../theme/app_motion.dart';
import '../downloads/download_history_store.dart';
import '../player/player_controller.dart';
import '../shell/shell_bottom_area.dart';
import '../shell/widgets/scrolling_page_header.dart';
import '../songs/liked_songs_store.dart';
import 'home_feed.dart';
import 'recent_plays_store.dart';
import 'widgets/home_playlist_rail.dart';
import 'widgets/home_quick_actions.dart';
import 'widgets/home_search_capsule.dart';
import 'widgets/home_track_rail.dart';

/// Landing tab: what to continue, the shortcuts into the library and the two
/// recommendation shelves. Public content stays on 发现.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _subtitles = <String>[
    '接着上次的播放，或者从这里开始',
    '今天想听点什么？',
    '为你挑了几首，先听听看',
    '换个角度，发现新的声音',
    '心情不错的话，来点节奏',
    '挑一首，让今天有点不一样',
    '老歌新听，也别有味道',
    '戴上耳机，世界安静一点',
  ];

  final _random = Random();
  int _subtitleIndex = 0;

  @override
  void initState() {
    super.initState();
    _subtitleIndex = _random.nextInt(_subtitles.length);
  }

  void _shuffleSubtitle() {
    if (_subtitles.length < 2) return;
    var next = _random.nextInt(_subtitles.length);
    if (next == _subtitleIndex) next = (next + 1) % _subtitles.length;
    _subtitleIndex = next;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = ShellBottomArea.contentPadding(context, 156);
    return LayoutBuilder(
      builder: (context, constraints) {
        final shelfCount = homeShelfCountForWidth(constraints.maxWidth);
        // Wide screens center the content at ~1080px instead of stretching
        // the shelves edge to edge; phones keep the 16px side margin.
        final hPad = max(16.0, (constraints.maxWidth - 1080) / 2);
        return AppRefreshIndicator(
          onRefresh: () async {
            // Drop the pool caches first so the refresh fetches fresh
            // data instead of re-drawing from the pool.
            await clearHomePoolCaches(ref, shelfCount);
            ref.invalidate(dailyPicksProvider(shelfCount));
            ref.invalidate(radarPicksProvider(shelfCount));
            ref.invalidate(newSongsProvider(shelfCount));
            ref.invalidate(featuredPlaylistsHomeProvider(shelfCount));
            ref.invalidate(topPlayedProvider(shelfCount));
            setState(_shuffleSubtitle);
            await Future.wait([
              ref
                  .read(dailyPicksProvider(shelfCount).future)
                  .then((_) {}, onError: (_) {}),
              ref
                  .read(radarPicksProvider(shelfCount).future)
                  .then((_) {}, onError: (_) {}),
              ref
                  .read(newSongsProvider(shelfCount).future)
                  .then((_) {}, onError: (_) {}),
              ref
                  .read(featuredPlaylistsHomeProvider(shelfCount).future)
                  .then((_) {}, onError: (_) {}),
              ref
                  .read(topPlayedProvider(shelfCount).future)
                  .then((_) {}, onError: (_) {}),
            ]);
          },
          child: CustomScrollView(
            key: const PageStorageKey('home-scroll'),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              const SliverToBoxAdapter(child: ScrollHeaderSpacer()),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPad, 12, hPad, padding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      _greeting(DateTime.now()),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitles[_subtitleIndex],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const HomeSearchCapsule(),
                    const SizedBox(height: 18),
                    const HomeQuickActions(),
                    const SizedBox(height: 20),
                    _DailyPicksSection(shelfCount: shelfCount),
                    _RadarSection(shelfCount: shelfCount),
                    _NewSongsSection(shelfCount: shelfCount),
                    _FeaturedPlaylistsSection(shelfCount: shelfCount),
                    _TopPlayedSection(shelfCount: shelfCount),
                    const _RecentPlaysSection(),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 6) return '夜深了';
    if (hour < 12) return '早上好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }
}

/// One header action: a small text button on the right of the title.
typedef _SectionAction = ({String label, VoidCallback onTap});

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.actions = const []});

  final String title;
  final List<_SectionAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final action in actions)
            TextButton(
              onPressed: action.onTap,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(action.label, style: const TextStyle(fontSize: 12.5)),
            ),
        ],
      ),
    );
  }
}

class _DailyPicksSection extends ConsumerWidget {
  const _DailyPicksSection({required this.shelfCount});

  final int shelfCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picks = ref.watch(dailyPicksProvider(shelfCount));
    return picks.when(
      skipLoadingOnReload: true,
      loading: () => const _ShelfLoading(title: '每日推荐'),
      error: (_, _) => const SizedBox.shrink(),
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            key: const ValueKey('home-daily-picks'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: '每日推荐',
                actions: [
                  (
                    label: '换一批',
                    onTap: () => ref
                        .read(dailyRefreshNonceProvider.notifier)
                        .state++,
                  ),
                  (label: '播放全部', onTap: () => _play(ref, entries, 0)),
                ],
              ),
              HomeTrackRail(
                entries: entries,
                onPlay: (index) => _play(ref, entries, index),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RadarSection extends ConsumerStatefulWidget {
  const _RadarSection({required this.shelfCount});

  final int shelfCount;

  @override
  ConsumerState<_RadarSection> createState() => _RadarSectionState();
}

class _RadarSectionState extends ConsumerState<_RadarSection> {
  var _loadingMore = false;

  @override
  Widget build(BuildContext context) {
    final radar = ref.watch(radarPicksProvider(widget.shelfCount));
    return radar.when(
      skipLoadingOnReload: true,
      loading: () => const _ShelfLoading(title: '衍生雷达'),
      error: (_, _) => const SizedBox.shrink(),
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        final notifier = ref.read(
          radarPicksProvider(widget.shelfCount).notifier,
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            key: const ValueKey('home-radar'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: '衍生雷达',
                actions: [
                  (label: '换一批', onTap: notifier.refreshSeeds),
                  (label: '播放全部', onTap: () => _play(ref, entries, 0)),
                  (
                    label: '存为歌单',
                    onTap: () => _saveRadarAsPlaylist(notifier),
                  ),
                ],
              ),
              HomeTrackRail(
                entries: entries,
                onPlay: (index) => _play(ref, entries, index),
                onDislike: (index) => _dislikeRadarSong(notifier, entries[index]),
                onLoadMore: () => _loadMoreRadar(notifier),
                loadMoreLoading: _loadingMore,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _dislikeRadarSong(
    RadarNotifier notifier,
    DownloadHistoryEntry entry,
  ) async {
    await notifier.dislike(entry);
    if (!mounted) return;
    showAppToast(context, '已跳过「${entry.name}」', type: AppToastType.info);
  }

  Future<void> _loadMoreRadar(RadarNotifier notifier) async {
    setState(() => _loadingMore = true);
    try {
      final added = await notifier.loadMore();
      if (!mounted) return;
      showAppToast(
        context,
        added > 0 ? '雷达已补充 $added 首推荐' : '当前种子暂无更多不重复推荐',
        type: added > 0 ? AppToastType.success : AppToastType.info,
      );
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _saveRadarAsPlaylist(RadarNotifier notifier) async {
    final result = await notifier.saveAsPlaylist();
    if (!mounted) return;
    if (result == null) {
      showAppToast(context, '雷达暂无可保存的歌曲', type: AppToastType.info);
      return;
    }
    showAppToast(
      context,
      '已存为歌单「${result.name}」，共 ${result.added} 首',
      type: AppToastType.success,
    );
  }
}

class _NewSongsSection extends ConsumerWidget {
  const _NewSongsSection({required this.shelfCount});

  final int shelfCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(newSongsProvider(shelfCount));
    return songs.when(
      skipLoadingOnReload: true,
      loading: () => const _ShelfLoading(title: '新歌速递'),
      error: (_, _) => const SizedBox.shrink(),
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            key: const ValueKey('home-new-songs'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: '新歌速递',
                actions: [
                  (
                    label: '换一批',
                    onTap: () => ref
                        .read(newSongsRefreshNonceProvider.notifier)
                        .state++,
                  ),
                ],
              ),
              HomeTrackRail(
                entries: entries,
                onPlay: (index) => _play(ref, entries, index),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeaturedPlaylistsSection extends ConsumerWidget {
  const _FeaturedPlaylistsSection({required this.shelfCount});

  final int shelfCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(featuredPlaylistsHomeProvider(shelfCount));
    return lists.when(
      skipLoadingOnReload: true,
      loading: () => const _ShelfLoading(title: '精选歌单'),
      error: (_, _) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            key: const ValueKey('home-featured-playlists'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: '精选歌单',
                actions: [
                  (
                    label: '换一批',
                    onTap: () => ref
                        .read(featuredPlaylistsRefreshNonceProvider.notifier)
                        .state++,
                  ),
                ],
              ),
              HomePlaylistRail(
                playlists: items,
                onTap: (index) {
                  final summary = items[index];
                  context.push(
                    '/discover/playlists/${summary.source.code}/${summary.id}',
                    extra: summary,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopPlayedSection extends ConsumerWidget {
  const _TopPlayedSection({required this.shelfCount});

  final int shelfCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picks = ref.watch(topPlayedProvider(shelfCount));
    return picks.when(
      skipLoadingOnReload: true,
      loading: () => const _ShelfLoading(title: '百听不厌'),
      error: (_, _) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) {
          // Empty is not an error: keep the shelf visible with a hint,
          // the way 最近播放 does, so the user can tell "no data yet"
          // apart from a broken shelf. Errors still hide the shelf.
          final theme = Theme.of(context);
          return Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Column(
              key: const ValueKey('home-top-played'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeader(title: '百听不厌'),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '多听几首歌，播满 30 秒的歌会按播放次数出现在这里',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final entries = [for (final pick in items) pick.entry];
        final counts = {
          for (final pick in items) songIdentityKey(pick.entry): pick.playCount,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            key: const ValueKey('home-top-played'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: '百听不厌',
                actions: [
                  (
                    label: '换一批',
                    onTap: () => ref
                        .read(topPlayedRefreshNonceProvider.notifier)
                        .state++,
                  ),
                ],
              ),
              HomeTrackRail(
                entries: entries,
                onPlay: (index) => _play(ref, entries, index),
                subtitleFor: (entry) {
                  final singer = entry.singer.trim();
                  final count = counts[songIdentityKey(entry)] ?? 0;
                  return singer.isEmpty ? '$count次' : '$singer · $count次';
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentPlaysSection extends ConsumerWidget {
  const _RecentPlaysSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(recentPlaysProvider);
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('home-recent-plays'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: '最近播放'),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '播放过的歌曲会出现在这里',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          HomeTrackRail(
            entries: entries,
            onPlay: (index) => _play(ref, entries, index),
          ),
      ],
    );
  }
}

class _ShelfLoading extends StatelessWidget {
  const _ShelfLoading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: title),
          SizedBox(
            height: 128,
            child: Row(
              children: [
                for (var index = 0; index < 3; index++) ...[
                  if (index > 0) const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedOpacity(
                      opacity: 0.55,
                      duration: AppMotion.medium,
                      child: Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _play(WidgetRef ref, List<DownloadHistoryEntry> queue, int index) {
  if (queue.isEmpty) return;
  final safeIndex = index.clamp(0, queue.length - 1);
  ref
      .read(playerControllerProvider.notifier)
      .playFromHistoryQueue(queue[safeIndex], queue);
}

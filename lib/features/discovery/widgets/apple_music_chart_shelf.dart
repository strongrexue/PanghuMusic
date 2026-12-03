import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/playlist_summary.dart';
import '../../../core/ui/container_transform.dart';
import '../../../core/ui/widgets/spring_artwork_hero.dart';
import '../../shell/shell_bottom_area.dart';
import '../discovery_controller.dart';
import 'discovery_helpers.dart';
import 'discovery_playlist_cover.dart';
import 'discovery_prism_surface.dart';

/// Apple Music 官方排行榜（most-played）：专辑 / 歌单 / 歌曲各一组横向卡片。
/// 榜单数据始终来自公开 amp-api charts，与当前播放服务（卡密）无关。
class AppleMusicChartShelf extends ConsumerWidget {
  const AppleMusicChartShelf({super.key});

  static const _sections = <(String, String)>[
    ('playlists', '热门歌单'),
    ('albums', '热门专辑'),
    ('songs', '热门歌曲'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final charts = ref.watch(appleMusicChartsProvider);
    void retryCharts() => ref.invalidate(appleMusicChartsProvider);
    return charts.when(
      loading: () => const _ShelfLoading(),
      error: (_, _) => _ShelfError(onRetry: retryCharts),
      data: (groups) {
        final sections = [
          for (final (type, title) in _sections)
            if (groups[type]?.isNotEmpty ?? false)
              (title, groups[type]!),
        ];
        if (sections.isEmpty) {
          return _ShelfEmpty(onRetry: retryCharts);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, section) in sections.indexed) ...[
              if (index > 0) const SizedBox(height: 22),
              _ChartRow(title: section.$1, items: section.$2),
            ],
          ],
        );
      },
    );
  }
}

class _ShelfLoading extends StatelessWidget {
  const _ShelfLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 28),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _ShelfError extends StatelessWidget {
  const _ShelfError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _ShelfStatus(
    message: 'Apple Music 排行榜加载失败',
    onRetry: onRetry,
  );
}

class _ShelfEmpty extends StatelessWidget {
  const _ShelfEmpty({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _ShelfStatus(
    message: '暂无 Apple Music 排行榜',
    onRetry: onRetry,
  );
}

class _ShelfStatus extends StatelessWidget {
  const _ShelfStatus({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Column(
      children: [
        Text(message, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        IconButton.filledTonal(
          tooltip: '重新加载',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
  );
}

class _ChartRow extends StatelessWidget {
  const _ChartRow({required this.title, required this.items});

  final String title;
  final List<PlaylistSummary> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 154,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final visible = math.min(
                (constraints.maxWidth / 156).floor().clamp(2, 8),
                items.length,
              );
              final gap = 10.0;
              final width =
                  (constraints.maxWidth - gap * (visible - 1)) / visible;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => SizedBox(width: gap),
                itemBuilder: (context, index) => SizedBox(
                  width: width,
                  child: _ChartCard(
                    item: items[index],
                    rank: index + 1,
                    displayWidth: width,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.item,
    required this.rank,
    required this.displayWidth,
  });

  final PlaylistSummary item;
  final int rank;
  final double displayWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(16));
    final path = item.id.startsWith('pl.')
        ? discoveryPlaylistDetailPath(item)
        : '/discover/albums/${item.source.code}/${item.id}';
    return DiscoveryPrismSurface(
      borderRadius: radius,
      shadows: [
        BoxShadow(
          color: scheme.shadow.withValues(alpha: 0.10),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: InkWell(
          onTap: () => context.push(
            path,
            extra: ContainerTransformExtra(
              item,
              origin: ContainerTransformOrigin.capture(
                context,
                borderRadius: radius,
                color: scheme.surfaceContainer,
                revealPadding: ShellBottomArea.revealPaddingOf(context),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SpringArtworkHero(
                      tag: onlinePlaylistArtworkHeroTag(item.source, item.id),
                      child: HeroArtworkShape(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: DiscoveryPlaylistCover(
                          url: item.coverUrl,
                          size: 36,
                          displayWidth: displayWidth,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.scrim.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$rank',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 5, 7, 7),
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

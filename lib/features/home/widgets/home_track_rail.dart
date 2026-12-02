import 'package:flutter/material.dart';

import '../../../core/models/enums.dart';
import '../../../core/ui/cover_image_source.dart';
import '../../downloads/download_history_store.dart';
import '../../playlists/widgets/playlist_artwork.dart';
import 'source_badge.dart';

const double _railCoverSize = 128;
const double _railHeight = 208;

/// Horizontal shelf of songs used by 每日推荐 / 衍生雷达 / 最近播放.
class HomeTrackRail extends StatelessWidget {
  const HomeTrackRail({
    super.key,
    required this.entries,
    required this.onPlay,
    this.subtitleFor,
    this.onDislike,
    this.onLoadMore,
    this.loadMoreLoading = false,
  });

  final List<DownloadHistoryEntry> entries;
  final ValueChanged<int> onPlay;

  /// Overrides the card subtitle (e.g. 百听不厌 shows 「歌手 · N次」).
  final String Function(DownloadHistoryEntry entry)? subtitleFor;

  /// When set, each card gets a small × on its cover (radar dislike).
  /// Tapping it calls [onDislike] instead of playing the song.
  final ValueChanged<int>? onDislike;

  /// When set, a quiet "加载更多" card is appended at the end of the rail
  /// (same width / height / corner radius as the covers). Tapping it
  /// calls [onLoadMore]; [loadMoreLoading] shows the loading state.
  final VoidCallback? onLoadMore;
  final bool loadMoreLoading;

  @override
  Widget build(BuildContext context) {
    final itemCount = entries.length + (onLoadMore == null ? 0 : 1);
    return SizedBox(
      height: _railHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index >= entries.length) {
            return _LoadMoreCard(
              loadedCount: entries.length,
              loading: loadMoreLoading,
              onTap: onLoadMore!,
            );
          }
          return HomeTrackCard(
            entry: entries[index],
            onTap: () => onPlay(index),
            subtitle: subtitleFor?.call(entries[index]),
            onDislike: onDislike == null ? null : () => onDislike!(index),
          );
        },
      ),
    );
  }
}

/// The end card of a rail: same size and corner radius as the covers,
/// a quiet surface instead of a loud button. Shows the loaded count so
/// the user can see how far the shelf has grown.
class _LoadMoreCard extends StatelessWidget {
  const _LoadMoreCard({
    required this.loadedCount,
    required this.loading,
    required this.onTap,
  });

  final int loadedCount;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The rail is 208 tall (cover + title + subtitle); the end card must
    // stay a 128x128 block like the covers, not stretch to the full row
    // height. Align loosens the row's cross-axis constraint and pins the
    // block to the top, next to the covers.
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: _railCoverSize,
        height: _railCoverSize,
        child: InkWell(
          onTap: loading ? null : onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  loading
                      ? Icons.hourglass_top_rounded
                      : Icons.add_rounded,
                  size: 26,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  loading ? '加载中...' : '加载更多',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '已加载 $loadedCount 首',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeTrackCard extends StatelessWidget {
  const HomeTrackCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.subtitle,
    this.onDislike,
  });

  final DownloadHistoryEntry entry;
  final VoidCallback onTap;
  final String? subtitle;
  final VoidCallback? onDislike;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: _railCoverSize,
      height: _railCoverSize,
      color: scheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.music_note_rounded,
        color: scheme.onSecondaryContainer,
        size: 30,
      ),
    );
    final cover = Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: PlaylistTrackArtwork(
            localPath: entry.savedPath,
            picUrl: CoverImageSource.normalizeUrl(
              entry.picUrl,
              size: (_railCoverSize * 3).round(),
            ),
            size: _railCoverSize,
            radius: 18,
            placeholder: placeholder,
          ),
        ),
        // LX-style platform chip at the cover's top-left (opposite the
        // radar ×, which sits top-right). Inside the InkWell, so tapping
        // the chip still plays the song like tapping the cover.
        Positioned(
          top: 6,
          left: 6,
          child: SourceBadge(
            source: MusicSource.fromCode(entry.sourceCode),
          ),
        ),
      ],
    );
    return SizedBox(
      width: _railCoverSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cover,
                const SizedBox(height: 8),
                Text(
                  entry.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle ?? _subtitle(entry),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // The × sits above the InkWell (not inside it), so tapping it
          // never also triggers playback.
          if (onDislike != null)
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDislike,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _subtitle(DownloadHistoryEntry entry) {
    final quality = entry.qualityCode.trim();
    final source = MusicSource.fromCode(entry.sourceCode);
    final label = entry.singer.trim();
    if (label.isNotEmpty) return label;
    if (quality.isNotEmpty) return quality.toUpperCase();
    return source.label;
  }
}

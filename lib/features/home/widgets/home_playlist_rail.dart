import 'package:flutter/material.dart';

import '../../../core/models/playlist_summary.dart';
import '../../../core/ui/cover_image_source.dart';
import '../../playlists/widgets/playlist_artwork.dart';
import 'source_badge.dart';

const double _playlistCoverSize = 160;
const double _playlistRailHeight = 224;

/// Horizontal shelf of featured playlists used by 精选歌单 (lx's playlist
/// cards: cover + name + author). Deliberately bigger than the 128 song
/// cards so a playlist reads as a list to open, not a song to play.
class HomePlaylistRail extends StatelessWidget {
  const HomePlaylistRail({
    super.key,
    required this.playlists,
    required this.onTap,
  });

  final List<PlaylistSummary> playlists;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _playlistRailHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: playlists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => HomePlaylistCard(
          summary: playlists[index],
          onTap: () => onTap(index),
        ),
      ),
    );
  }
}

class HomePlaylistCard extends StatelessWidget {
  const HomePlaylistCard({super.key, required this.summary, required this.onTap});

  final PlaylistSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: _playlistCoverSize,
      height: _playlistCoverSize,
      color: scheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.queue_music_rounded,
        color: scheme.onSecondaryContainer,
        size: 34,
      ),
    );
    final coverUrl = summary.coverUrl?.trim();
    return SizedBox(
      width: _playlistCoverSize,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: PlaylistTrackArtwork(
                    localPath: null,
                    picUrl: coverUrl == null || coverUrl.isEmpty
                        ? null
                        : CoverImageSource.normalizeUrl(
                            coverUrl,
                            size: (_playlistCoverSize * 3).round(),
                          ),
                    size: _playlistCoverSize,
                    radius: 18,
                    placeholder: placeholder,
                  ),
                ),
                // LX-style platform chip at the cover's top-left.
                Positioned(
                  top: 6,
                  left: 6,
                  child: SourceBadge(source: summary.source),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summary.name,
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
              _subtitle(summary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(PlaylistSummary summary) {
    final creator = summary.creator?.trim() ?? '';
    if (creator.isNotEmpty) return creator;
    return summary.source.label;
  }
}

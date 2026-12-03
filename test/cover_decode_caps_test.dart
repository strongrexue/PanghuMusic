import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/discovery/widgets/discovery_playlist_cover.dart';
import 'package:panghu_music/features/discovery/widgets/leaderboard_artwork.dart';

void main() {
  testWidgets('leaderboard artwork decodes at ~2x its cell size, not 640px',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 260,
            height: 260,
            child: LeaderboardArtwork(
              name: '热歌榜',
              index: 0,
              coverUrl: 'https://example.com/cover.jpg',
            ),
          ),
        ),
      ),
    );
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 520);
    expect(image.memCacheHeight, 520);
  });

  testWidgets('discovery playlist cover decodes at ~2x its card size',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 160,
            height: 160,
            child: DiscoveryPlaylistCover(
              url: 'https://example.com/cover.jpg',
              size: 160,
              displayWidth: 160,
            ),
          ),
        ),
      ),
    );
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 480);
    expect(image.memCacheHeight, 480);
  });
}

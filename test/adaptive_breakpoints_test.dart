import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/ui/app_breakpoints.dart';
import 'package:panghu_music/features/discovery/leaderboards_page.dart';
import 'package:panghu_music/features/discovery/widgets/leaderboard_spotlight.dart';
import 'package:panghu_music/features/discovery/widgets/masonry_playlist_grid.dart';
import 'package:panghu_music/features/home/home_feed.dart';
import 'package:panghu_music/features/songs/songs_page.dart';

void main() {
  group('AppBreakpoints', () {
    test('medium starts at 600', () {
      expect(AppBreakpoints.isMedium(599), isFalse);
      expect(AppBreakpoints.isMedium(600), isTrue);
    });

    test('expanded starts at 780', () {
      expect(AppBreakpoints.isExpanded(779), isFalse);
      expect(AppBreakpoints.isExpanded(780), isTrue);
    });

    test('ultra starts at 1200', () {
      expect(AppBreakpoints.isUltra(1199), isFalse);
      expect(AppBreakpoints.isUltra(1200), isTrue);
    });
  });

  group('home shelf count', () {
    test('12 below expanded, 36 at expanded', () {
      expect(homeShelfCountForWidth(390), 12);
      expect(homeShelfCountForWidth(779), 12);
      expect(homeShelfCountForWidth(780), 36);
      expect(homeShelfCountForWidth(1920), 36);
    });

    test('pool cache keys are bucketed by source set and count', () {
      // The daily and new-songs pools are count-free (boards are fetched
      // at a fixed 20 tracks), so phone and expanded share one pool; the
      // key changes when the enabled source set changes.
      expect(homeDailyPoolCacheKey([MusicSource.kw]), 'home_daily_pool_kw_v2');
      expect(
        homeDailyPoolCacheKey([MusicSource.wy, MusicSource.tx]),
        isNot(homeDailyPoolCacheKey([MusicSource.wy])),
      );
      // Radar pool keys carry the pool size (count*3); the last-resort
      // fallback keeps its own count-bucketed key.
      expect(
        homeRadarPoolKey([MusicSource.kw, MusicSource.tx], 36),
        'home_radar_pool_kw-tx_c36',
      );
      expect(
        homeRadarPoolKey([MusicSource.kw, MusicSource.tx], 108),
        isNot(homeRadarPoolKey([MusicSource.kw, MusicSource.tx], 36)),
      );
      expect(
        homeRadarLastKey([MusicSource.kw, MusicSource.tx], 12),
        'home_radar_last_kw-tx_c12',
      );
      expect(
        homeRadarLastKey([MusicSource.kw, MusicSource.tx], 36),
        'home_radar_last_kw-tx_c36',
      );
      // The multi-source new-songs pool key is one key for the merged
      // buckets, and it changes when the enabled source set changes.
      expect(
        homeNewSongsPoolCacheKey([MusicSource.wy, MusicSource.tx]),
        'home_new_songs_pool_wy-tx_v2',
      );
      expect(
        homeNewSongsPoolCacheKey([MusicSource.wy]),
        isNot(homeNewSongsPoolCacheKey([MusicSource.wy, MusicSource.tx])),
      );
      // Featured buckets are fetched with limit=count, so the key keeps
      // the count.
      expect(
        homeFeaturedCacheKey([MusicSource.kw], 12),
        'home_featured_kw_c12',
      );
      expect(
        homeFeaturedCacheKey([MusicSource.kw], 36),
        'home_featured_kw_c36',
      );
    });
  });

  group('masonry column count', () {
    test('two columns below 500, three at 500, four at 720', () {
      expect(masonryColumnCount(390), 2);
      expect(masonryColumnCount(699), 3);
      expect(masonryColumnCount(700), 3);
      expect(masonryColumnCount(779), 4);
    });

    test('expanded uses the 240 target width formula clamped to 2..10', () {
      expect(masonryColumnCount(780), 3);
      expect(masonryColumnCount(960), 4);
      expect(masonryColumnCount(1200), 5);
      expect(masonryColumnCount(2400), 10);
      expect(masonryColumnCount(4000), 10);
    });
  });

  group('leaderboard grid column count', () {
    test('legacy tiers below expanded', () {
      expect(leaderboardGridColumnCount(390), 2);
      expect(leaderboardGridColumnCount(499), 2);
      expect(leaderboardGridColumnCount(500), 3);
      expect(leaderboardGridColumnCount(719), 3);
      expect(leaderboardGridColumnCount(720), 4);
      expect(leaderboardGridColumnCount(779), 4);
    });

    test('expanded uses the 260 target width formula clamped to 2..10', () {
      expect(leaderboardGridColumnCount(780), 3);
      expect(leaderboardGridColumnCount(1040), 4);
      expect(leaderboardGridColumnCount(1560), 6);
      expect(leaderboardGridColumnCount(2600), 10);
      expect(leaderboardGridColumnCount(4000), 10);
    });
  });

  group('leaderboard spotlight', () {
    test('expanded at 780 with six cards, compact keeps four', () {
      expect(leaderboardSpotlightExpanded(779), isFalse);
      expect(leaderboardSpotlightExpanded(780), isTrue);
      expect(leaderboardSpotlightMaxCards(390), 4);
      expect(leaderboardSpotlightMaxCards(779), 4);
      expect(leaderboardSpotlightMaxCards(780), 6);
    });
  });

  group('songs playlist grid column count', () {
    test('240 target width formula clamped to 2..10', () {
      expect(songsPlaylistGridColumnCount(240), 2);
      expect(songsPlaylistGridColumnCount(480), 2);
      expect(songsPlaylistGridColumnCount(720), 3);
      expect(songsPlaylistGridColumnCount(780), 3);
      expect(songsPlaylistGridColumnCount(1200), 5);
      expect(songsPlaylistGridColumnCount(4000), 10);
    });
  });
}

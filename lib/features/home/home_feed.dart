import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/music_api.dart';
import '../../core/models/enums.dart';
import '../../core/models/music_info.dart';
import '../../core/models/online_collection_kind.dart';
import '../../core/models/playlist_summary.dart';
import '../../core/models/search_category.dart';
import '../../core/sdk/catalog_sdk.dart';
import '../../core/storage/settings_store.dart';
import '../../core/ui/app_breakpoints.dart';
import '../downloads/download_history_store.dart';
import '../player/player_controller.dart';
import '../playlists/playlist_models.dart';
import '../playlists/playlist_store.dart';
import '../songs/liked_songs_store.dart';
import '../stats/models/stats_models.dart';
import '../stats/services/stats_service.dart';
import 'home_feed_logic.dart';
import 'recent_plays_store.dart';

/// 首页货架条数按内容可用宽度决定：Expanded 起 36 首，其余 12 首，全平台一致。
int homeShelfCountForWidth(double width) =>
    AppBreakpoints.isExpanded(width) ? 36 : 12;

/// Day number used to rotate the daily mix; the shelf only changes at midnight.
int homeDayIndex(DateTime now) =>
    DateTime(now.year, now.month, now.day).difference(DateTime(2024)).inDays;

/// 缓存键按条数分桶：窗口跨断点时不会读到另一档的缓存。
String homeDailyCacheKey(MusicSource source, int count) =>
    'home_daily_picks_${source.code}_v2_c$count';

String homeRadarCacheKey(MusicSource source, String fingerprint, int count) =>
    'home_radar_${source.code}_${fingerprint}_c$count';

String homeRadarLastKey(MusicSource source, int count) =>
    'home_radar_last_${source.code}_c$count';

/// Persisted radar exclusion list: song identity keys the user skipped with
/// the card × (lx's DislikeManager). Never recommended again.
const String radarDislikedStorageKey = 'home_radar_disliked_v1';
const int _radarDislikedCap = 200;

List<String> _readDislikedKeys(SharedPreferences prefs) {
  final raw = prefs.getString(radarDislikedStorageKey);
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return [for (final key in decoded) if (key is String) key];
    }
  } catch (_) {
    // A corrupt exclusion list just starts empty.
  }
  return const [];
}

/// Bumps to re-draw radar seeds (换一批). The radar rebuilds on the new
/// nonce; the draw is deterministic per nonce, so the fingerprint cache
/// still applies when the pool is unchanged.
final radarRefreshNonceProvider = StateProvider<int>((ref) => 0);

/// The home shelves use the first enabled source in the user's discovery
/// order instead of following whatever source the discovery tab last had
/// selected, so browsing around never reshuffles the home page.
MusicSource _homeFeedSource(Ref ref) {
  final settings = ref.watch(settingsProvider);
  for (final source in settings.discoverySourceOrder) {
    if (source != MusicSource.all &&
        settings.enabledSearchSources.contains(source)) {
      return source;
    }
  }
  return kDefaultDiscoverySourceOrder.first;
}

DownloadHistoryEntry? _entryFor(MusicInfo music, String queueId) {
  final entry = PlaylistTrack.fromMusicInfo(
    music,
  ).toQueueEntry(playlistId: queueId);
  if (entry == null) return null;
  return entry;
}

List<DownloadHistoryEntry> _entriesFor(List<MusicInfo> tracks, String queueId) {
  final seen = <String>{};
  final entries = <DownloadHistoryEntry>[];
  for (final track in tracks) {
    final entry = _entryFor(track, queueId);
    if (entry == null) continue;
    if (!seen.add(songIdentityKey(entry))) continue;
    entries.add(entry);
  }
  return entries;
}

List<DownloadHistoryEntry> _decodeEntries(Object? rows) {
  if (rows is! List) return const [];
  return [
    for (final row in rows)
      if (row is Map)
        DownloadHistoryEntry.fromJson(Map<String, dynamic>.from(row)),
  ];
}

/// 「每日推荐」：每天从当前音源的多个榜单混采，再按本地口味（喜欢+最近播放的
/// 歌手权重）重排，剔除已经喜欢/听过的歌；结果按天缓存。
final dailyPicksProvider = FutureProvider.autoDispose
    .family<List<DownloadHistoryEntry>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final source = _homeFeedSource(ref);
      final prefs = ref.watch(sharedPreferencesProvider);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      final day = homeDayIndex(DateTime.now());
      final cacheKey = homeDailyCacheKey(source, count);

      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is Map && decoded['day'] == day) {
            final entries = _decodeEntries(decoded['entries']);
            if (entries.isNotEmpty) {
              return List<DownloadHistoryEntry>.unmodifiable(entries);
            }
          }
        } catch (_) {
          // A stale or corrupt cache just falls through to the network.
        }
      }

      final boards = await api.getLeaderboards(source);
      if (boards.isEmpty) return const [];
      // Rotate the starting board by day so the mix drifts over the week,
      // but always draw from several boards instead of a single chart.
      final start = day % boards.length;
      final rotated = [
        for (var index = 0; index < boards.length; index++)
          boards[(start + index) % boards.length],
      ];
      final seen = <String>{
        for (final entry in [...liked, ...recent]) songIdentityKey(entry),
      };
      final pool = <DailyCandidate>[];
      var fetchedBoards = 0;
      for (final board in rotated) {
        if (fetchedBoards >= 6) break;
        fetchedBoards++;
        try {
          final detail = await api.getLeaderboard(
            source: source,
            boardId: board.boardId,
            maxTracks: 20,
          );
          final entries = _entriesFor(detail.tracks, 'home-daily');
          for (var index = 0; index < entries.length; index++) {
            final entry = entries[index];
            if (!seen.add(songIdentityKey(entry))) continue;
            pool.add(
              DailyCandidate(
                entry: entry,
                boardKey: board.key,
                rank: index,
                boardSize: entries.length,
              ),
            );
          }
        } catch (_) {
          // Skipping a broken board keeps the mix alive with the others.
        }
      }
      if (pool.isEmpty) return const [];
      final weights = buildArtistWeights(recent: recent, liked: liked);
      final picks = selectDailyPicks(
        pool: pool,
        weights: weights,
        count: count,
      );
      if (picks.isEmpty) return const [];
      // A clearly partial result (some boards failed) is shown but not
      // locked into the day cache, so the next visit can retry for a full one.
      if (picks.length * 2 >= count) {
        await prefs.setString(
          cacheKey,
          jsonEncode({
            'day': day,
            'entries': [for (final entry in picks) entry.toJson()],
          }),
        );
      }
      return List<DownloadHistoryEntry>.unmodifiable(picks);
    });

/// 「衍生雷达」：lx's radar, adapted — seeds are the playing song + random
/// liked + random recent (max 5), three engines run in parallel and their
/// buckets are quota-interleaved (lx's `recommendFromSeeds`). lx's QQ
/// similar / YTM / Deezer engines have no counterpart in our SDKs, so the
/// engines are the fallback trio: main-singer search, same album, keyword
/// search. Everything runs on-device; there is no server.
final radarPicksProvider = AsyncNotifierProvider.autoDispose.family<
  RadarNotifier,
  List<DownloadHistoryEntry>,
  int
>(RadarNotifier.new);

class RadarNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<DownloadHistoryEntry>, int> {
  @override
  Future<List<DownloadHistoryEntry>> build(int count) async {
    final api = ref.watch(musicApiProvider);
    final source = _homeFeedSource(ref);
    final prefs = ref.watch(sharedPreferencesProvider);
    final liked = ref.watch(likedSongsProvider);
    final recent = ref.watch(recentPlaysProvider);
    final nonce = ref.watch(radarRefreshNonceProvider);
    final current = ref.watch(
      playerControllerProvider.select((state) {
        final index = state.queueIndex;
        final queue = state.queue;
        if (index < 0 || index >= queue.length) return null;
        return queue[index];
      }),
    );
    final dislikedKeys = _readDislikedKeys(prefs);
    final lastKey = homeRadarLastKey(source, count);

    List<DownloadHistoryEntry> lastResort() {
      final raw = prefs.getString(lastKey);
      if (raw == null || raw.isEmpty) return const [];
      try {
        final entries = _decodeEntries(jsonDecode(raw));
        if (entries.isNotEmpty) {
          return List<DownloadHistoryEntry>.unmodifiable(entries);
        }
      } catch (_) {
        // A corrupt fallback cache is the same as no cache.
      }
      return const [];
    }

    final seeds = pickRadarSeeds(
      current: current,
      liked: liked,
      recent: recent,
      nonce: nonce,
    );
    var effectiveSeeds = seeds;
    if (effectiveSeeds.isEmpty) {
      // No signal at all (brand-new user): fall back to the hot chart's
      // top song as the seed, mirroring lx's overview-songs fallback and
      // the old 猜你喜欢 hot-chart fallback.
      try {
        final boards = await api.getLeaderboards(source);
        if (boards.isNotEmpty) {
          final hot = boards.firstWhere(
            (board) =>
                board.name.contains('热歌') || board.name.contains('热门'),
            orElse: () => boards.first,
          );
          final detail = await api.getLeaderboard(
            source: source,
            boardId: hot.boardId,
            maxTracks: 1,
          );
          final entries = _entriesFor(detail.tracks, 'home-radar');
          if (entries.isNotEmpty) effectiveSeeds = [entries.first];
        }
      } catch (_) {
        // No seed, no radar; the shelf hides.
      }
    }
    if (effectiveSeeds.isEmpty) return lastResort();

    final seedKeys = [
      for (final seed in effectiveSeeds) radarSongKeyForEntry(seed),
    ];
    final fingerprint = radarFingerprint(seedKeys, dislikedKeys);
    final cacheKey = homeRadarCacheKey(source, fingerprint, count);
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      try {
        final entries = _decodeEntries(jsonDecode(cached));
        if (entries.isNotEmpty) {
          return List<DownloadHistoryEntry>.unmodifiable(entries);
        }
      } catch (_) {
        // A corrupt cache just falls through to a fresh computation.
      }
    }

    try {
      final excludedIdentityKeys = <String>{
        for (final entry in [...liked, ...recent]) songIdentityKey(entry),
        ...dislikedKeys,
      };
      final excludedSongKeys = <String>{
        ...seedKeys,
        for (final entry in [...liked, ...recent])
          radarSongKeyForEntry(entry),
      };
      final picks = await _generateRadar(
        api: api,
        source: source,
        seeds: effectiveSeeds,
        excludedIdentityKeys: excludedIdentityKeys,
        excludedSongKeys: excludedSongKeys,
        count: count,
      );
      if (picks.isEmpty) return lastResort();
      final result = picks.take(count).toList(growable: false);
      final encoded = jsonEncode([
        for (final entry in result) entry.toJson(),
      ]);
      await prefs.setString(cacheKey, encoded);
      await prefs.setString(lastKey, encoded);
      return List<DownloadHistoryEntry>.unmodifiable(result);
    } catch (_) {
      return lastResort();
    }
  }

  /// 换一批: re-draw the seeds and regenerate.
  Future<void> refreshSeeds() async {
    ref.read(radarRefreshNonceProvider.notifier).state++;
  }

  /// 不喜欢/跳过: persist the exclusion and drop the card at once, like
  /// lx's `dislikeRadarSong` (immediate splice + DislikeManager).
  Future<void> dislike(DownloadHistoryEntry entry) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final key = songIdentityKey(entry);
    final keys = [..._readDislikedKeys(prefs), key];
    final trimmed = keys.length > _radarDislikedCap
        ? keys.sublist(keys.length - _radarDislikedCap)
        : keys;
    await prefs.setString(radarDislikedStorageKey, jsonEncode(trimmed));
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data([
      for (final item in current)
        if (songIdentityKey(item) != key) item,
    ]);
  }

  /// 继续加载更多推荐: lx's `loadMoreRadar` — 4 random songs from the
  /// current results become the new seeds, 18 more are requested and only
  /// the not-yet-shown ones are appended. Returns how many were added.
  Future<int> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return 0;
    final api = ref.read(musicApiProvider);
    final source = _homeFeedSource(ref);
    final liked = ref.read(likedSongsProvider);
    final recent = ref.read(recentPlaysProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final dislikedKeys = _readDislikedKeys(prefs);
    final pool = [...current]..shuffle(math.Random());
    final seeds = pool.take(4).toList(growable: false);
    if (seeds.isEmpty) return 0;
    final shownSongKeys = <String>{
      for (final entry in current) radarSongKeyForEntry(entry),
    };
    final excludedIdentityKeys = <String>{
      for (final entry in [...current, ...liked, ...recent])
        songIdentityKey(entry),
      ...dislikedKeys,
    };
    final excludedSongKeys = <String>{
      ...shownSongKeys,
      for (final entry in [...liked, ...recent])
        radarSongKeyForEntry(entry),
    };
    try {
      final fresh = await _generateRadar(
        api: api,
        source: source,
        seeds: seeds,
        excludedIdentityKeys: excludedIdentityKeys,
        excludedSongKeys: excludedSongKeys,
        count: 18,
      );
      final appended = <DownloadHistoryEntry>[];
      for (final entry in fresh) {
        if (appended.length >= 18) break;
        if (!shownSongKeys.add(radarSongKeyForEntry(entry))) continue;
        appended.add(entry);
      }
      if (appended.isEmpty) return 0;
      state = AsyncValue.data([...current, ...appended]);
      return appended.length;
    } catch (_) {
      return 0;
    }
  }

  /// 存为歌单: creates a dated local playlist from the current radar
  /// results. Returns the playlist name and how many tracks were saved.
  Future<({String name, int added})?> saveAsPlaylist() async {
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return null;
    final musics = [
      for (final entry in current) entry.musicInfo,
    ].whereType<MusicInfo>().toList(growable: false);
    if (musics.isEmpty) return null;
    final now = DateTime.now();
    final store = ref.read(localPlaylistsProvider.notifier);
    final playlist = await store.create(
      '衍生雷达 · ${now.month}月${now.day}日',
    );
    final added = await store.addMusics(playlist.id, musics);
    return (name: playlist.name, added: added);
  }
}

/// Runs the three radar engines in parallel (lx's `recommendFromSeeds`
/// fan-out) and quota-interleaves their buckets, then dedupes by song key
/// and drops everything in the exclusion sets.
Future<List<DownloadHistoryEntry>> _generateRadar({
  required MusicApi api,
  required MusicSource source,
  required List<DownloadHistoryEntry> seeds,
  required Set<String> excludedIdentityKeys,
  required Set<String> excludedSongKeys,
  required int count,
}) async {
  if (seeds.isEmpty || count <= 0) return const [];
  // Engine 1 — main-singer search (lx's wy/kw/kg artist engines): the
  // first 3 seeds' lead singers, 4 tracks each, bucket capped at 12.
  final artists = <String>[];
  for (final seed in seeds) {
    final names = splitArtistNames(seed.singer);
    if (names.isEmpty) continue;
    if (!artists.contains(names.first)) artists.add(names.first);
    if (artists.length >= 3) break;
  }
  final singerBucket = () async {
    if (artists.isEmpty) return const <DownloadHistoryEntry>[];
    final perArtist = await Future.wait(
      artists.map((artist) => _loadArtistTracks(api, source, artist)),
    );
    return interleaveBuckets([
      for (final tracks in perArtist) tracks.take(4).toList(),
    ]).take(12).toList(growable: false);
  }();
  // Engine 2 — same album: 4 tracks per seed album, bucket capped at 8.
  final albumBucket = () async {
    final perSeed = await Future.wait(
      seeds.take(3).map((seed) => _loadAlbumTracks(api, source, seed)),
    );
    return interleaveBuckets([
      for (final tracks in perSeed) tracks.take(4).toList(),
    ]).take(8).toList(growable: false);
  }();
  // Engine 3 — keyword search: 4 tracks per seed, bucket capped at 8.
  final keywordBucket = () async {
    final perSeed = await Future.wait(
      seeds.map((seed) => _loadKeywordTracks(api, source, seed)),
    );
    return interleaveBuckets([
      for (final tracks in perSeed) tracks.take(4).toList(),
    ]).take(8).toList(growable: false);
  }();
  final buckets = await Future.wait([
    singerBucket,
    albumBucket,
    keywordBucket,
  ]);
  final merged = <DownloadHistoryEntry>[];
  final seenSongKeys = <String>{...excludedSongKeys};
  final seenIdentityKeys = <String>{...excludedIdentityKeys};
  for (final entry in interleaveBuckets(buckets)) {
    if (merged.length >= count) break;
    if (!seenIdentityKeys.add(songIdentityKey(entry))) continue;
    if (!seenSongKeys.add(radarSongKeyForEntry(entry))) continue;
    merged.add(entry);
  }
  return merged;
}

/// Engine 1: the seed's main singer's songs — prefer the source's artist
/// catalogue (exact name match), otherwise keyword search plus the
/// singer-field hard filter. (Carried over from the old 猜你喜欢 loader.)
Future<List<DownloadHistoryEntry>> _loadArtistTracks(
  MusicApi api,
  MusicSource source,
  String artist,
) async {
  var tracks = const <MusicInfo>[];
  if (CatalogSdk.supports(source, SearchCategory.artists)) {
    try {
      final response = await api.searchContent(
        keyword: artist,
        source: source,
        category: SearchCategory.artists,
        limit: 8,
      );
      final items = response.catalog[SearchCategory.artists] ?? const [];
      for (final item in items) {
        if (item.summary.name.trim() != artist) continue;
        final detail = await api.getCollection(
          source: source,
          id: item.summary.id,
          kind: OnlineCollectionKind.artist,
          maxTracks: 30,
        );
        if (detail.tracks.isNotEmpty) tracks = detail.tracks;
        break;
      }
    } catch (_) {
      // Fall through to keyword search.
    }
  }
  if (tracks.isEmpty) {
    try {
      final response = await api.searchMusic(
        keyword: artist,
        source: source,
        limit: 30,
      );
      tracks = response.list;
    } catch (_) {
      tracks = const [];
    }
  }
  return _entriesFor(filterArtistTracks(tracks, artist), 'home-radar');
}

/// Engine 2: the other tracks of the seed's album — album search by exact
/// name, then the album's track list.
Future<List<DownloadHistoryEntry>> _loadAlbumTracks(
  MusicApi api,
  MusicSource source,
  DownloadHistoryEntry seed,
) async {
  final albumName = (seed.musicInfo?.albumName ?? seed.albumName).trim();
  if (albumName.isEmpty) return const [];
  try {
    final response = await api.searchContent(
      keyword: albumName,
      source: source,
      category: SearchCategory.albums,
      limit: 8,
    );
    final items = response.catalog[SearchCategory.albums] ?? const [];
    for (final item in items) {
      if (item.summary.name.trim() != albumName) continue;
      final detail = await api.getCollection(
        source: source,
        id: item.summary.id,
        kind: OnlineCollectionKind.album,
        maxTracks: 30,
      );
      if (detail.tracks.isNotEmpty) {
        return _entriesFor(detail.tracks, 'home-radar');
      }
    }
  } catch (_) {
    // No album match; the other engines still run.
  }
  return const [];
}

/// Engine 3: keyword song search for the seed (name + lead singer),
/// dropping obvious non-original versions.
Future<List<DownloadHistoryEntry>> _loadKeywordTracks(
  MusicApi api,
  MusicSource source,
  DownloadHistoryEntry seed,
) async {
  final names = splitArtistNames(seed.singer);
  final lead = names.isEmpty ? '' : names.first;
  final keyword = lead.isEmpty ? seed.name : '${seed.name} $lead';
  try {
    final response = await api.searchMusic(
      keyword: keyword,
      source: source,
      limit: 10,
    );
    final tracks = [
      for (final track in response.list)
        if (!hasNonOriginalMarker(track.name)) track,
    ];
    return _entriesFor(tracks, 'home-radar');
  } catch (_) {
    return const [];
  }
}

/// 「新歌速递」：lx's new-songs job, single-source for P0 — each new-song
/// chart is one bucket, buckets are fetched in parallel and interleaved
/// round-robin, deduped by song name + lead singer (lx's `dedupeSongs`),
/// then sliced to the shelf. When P1 adds multi-source, each
/// (source, board) becomes one more bucket in the same interleave.
final newSongsProvider = FutureProvider.autoDispose
    .family<List<DownloadHistoryEntry>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final source = _homeFeedSource(ref);
      final prefs = ref.watch(sharedPreferencesProvider);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      final day = homeDayIndex(DateTime.now());
      final cacheKey = 'home_new_songs_${source.code}_v2_c$count';

      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is Map && decoded['day'] == day) {
            final entries = _decodeEntries(decoded['entries']);
            if (entries.isNotEmpty) {
              return List<DownloadHistoryEntry>.unmodifiable(entries);
            }
          }
        } catch (_) {
          // A stale or corrupt cache just falls through to the network.
        }
      }

      final boards = await api.getLeaderboards(source);
      if (boards.isEmpty) return const [];
      var picked = [
        for (final board in boards) if (board.name.contains('新歌')) board,
      ];
      if (picked.isEmpty) {
        // Sources without a 新歌 chart still get a fresh shelf from their
        // rising / hot charts.
        picked = [
          for (final board in boards)
            if (board.name.contains('飙升') || board.name.contains('热歌'))
              board,
        ];
      }
      if (picked.isEmpty) return const [];
      final buckets = await Future.wait(
        picked.take(4).map((board) async {
          try {
            final detail = await api.getLeaderboard(
              source: source,
              boardId: board.boardId,
              maxTracks: 20,
            );
            return _entriesFor(detail.tracks, 'home-new-songs');
          } catch (_) {
            return const <DownloadHistoryEntry>[];
          }
        }),
      );
      final seenIdentityKeys = <String>{
        for (final entry in [...liked, ...recent]) songIdentityKey(entry),
      };
      final seenSongKeys = <String>{};
      final merged = <DownloadHistoryEntry>[];
      for (final entry in interleaveBuckets(buckets)) {
        if (merged.length >= count) break;
        if (!seenIdentityKeys.add(songIdentityKey(entry))) continue;
        if (!seenSongKeys.add(radarSongKeyForEntry(entry))) continue;
        merged.add(entry);
      }
      if (merged.isEmpty) return const [];
      // A clearly partial result (some boards failed) is shown but not
      // locked into the day cache, so the next visit can retry for a full one.
      if (merged.length * 2 >= count) {
        await prefs.setString(
          cacheKey,
          jsonEncode({
            'day': day,
            'entries': [for (final entry in merged) entry.toJson()],
          }),
        );
      }
      return List<DownloadHistoryEntry>.unmodifiable(merged);
    });

/// 「精选歌单」：lx's featured-playlists job, single-source for P0 —
///
/// the source's recommended playlists, fetched once per home visit
/// (pull-to-refresh re-fetches). P1's multi-source version interleaves one
/// bucket per source the same way lx does, sliced to 36.
final featuredPlaylistsHomeProvider = FutureProvider.autoDispose
    .family<List<PlaylistSummary>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final source = _homeFeedSource(ref);
      try {
        final lists = await api.featuredPlaylists(
          source: source,
          page: 1,
          limit: count,
        );
        return List<PlaylistSummary>.unmodifiable(lists);
      } catch (_) {
        return const [];
      }
    });

/// One 百听不厌 row: the playable entry plus its play count for the
/// subtitle (e.g. 「王菲 · 128次」).
class TopPlayedPick {
  const TopPlayedPick({required this.entry, required this.playCount});

  final DownloadHistoryEntry entry;
  final int playCount;
}

/// 「百听不厌」：lx's 汽水专栏 splits 我喜欢 / 最近播放 into two views;
/// here the same split is playCount vs recency — the stats library's
/// `fetchTopSongs`, resolved to playable entries. Local lookup first
/// (by the stats song id), then a parallel keyword search for the rest.
final topPlayedProvider = FutureProvider.autoDispose
    .family<List<TopPlayedPick>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final source = _homeFeedSource(ref);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      try {
        final service = StatsService.instance;
        final results = await Future.wait([
          service.fetchTopSongs(limit: count),
          service.fetchSongMetadata(),
        ]);
        final stats = results[0] as List<SongListeningStat>;
        final metadata = results[1] as Map<String, StatsSong>;
        final byStatsId = <String, DownloadHistoryEntry>{};
        for (final entry in [...recent, ...liked]) {
          byStatsId.putIfAbsent(
            statsSongIdForEntry(entry),
            () => entry,
          );
        }
        final resolved = <String, DownloadHistoryEntry>{};
        final missing = <SongListeningStat>[];
        for (final stat in stats) {
          final song = metadata[stat.songId];
          if (song == null || song.title.trim().isEmpty) continue;
          final entry = byStatsId[stat.songId];
          if (entry != null) {
            resolved[stat.songId] = entry;
          } else {
            missing.add(stat);
          }
        }
        if (missing.isNotEmpty) {
          final found = await Future.wait(
            missing.map((stat) async {
              final song = metadata[stat.songId]!;
              try {
                final response = await api.searchMusic(
                  keyword: '${song.title} ${song.artist}'.trim(),
                  source: source,
                  limit: 5,
                );
                final wanted = song.title.trim().toLowerCase();
                for (final track in response.list) {
                  final name = track.name.trim().toLowerCase();
                  if (name.contains(wanted) || wanted.contains(name)) {
                    final entry = _entryFor(track, 'home-top-played');
                    if (entry != null) return (stat.songId, entry);
                  }
                }
                if (response.list.isNotEmpty) {
                  final entry = _entryFor(
                    response.list.first,
                    'home-top-played',
                  );
                  if (entry != null) return (stat.songId, entry);
                }
              } catch (_) {
                // This song just stays out of the shelf.
              }
              return null;
            }),
          );
          for (final hit in found) {
            if (hit != null) resolved[hit.$1] = hit.$2;
          }
        }
        final picks = <TopPlayedPick>[];
        final seenSongKeys = <String>{};
        for (final stat in stats) {
          final entry = resolved[stat.songId];
          if (entry == null) continue;
          if (!seenSongKeys.add(radarSongKeyForEntry(entry))) continue;
          picks.add(TopPlayedPick(entry: entry, playCount: stat.playCount));
          if (picks.length >= count) break;
        }
        return List<TopPlayedPick>.unmodifiable(picks);
      } catch (_) {
        return const [];
      }
    });

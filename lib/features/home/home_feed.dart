import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/music_api.dart';
import '../../core/models/enums.dart';
import '../../core/models/leaderboard_info.dart';
import '../../core/models/music_info.dart';
import '../../core/models/online_collection_kind.dart';
import '../../core/models/playlist_info.dart';
import '../../core/models/playlist_summary.dart';
import '../../core/models/search_category.dart';
import '../../core/models/search_response.dart';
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

/// Daily-picks candidate pool cache key: one key for the day's merged
/// pool (all boards, all sources, deduped across platforms but NOT yet
/// filtered by liked/recent — that filter runs at draw time, so a song
/// liked or played after the pool was built still drops out of the next
/// draw). The pool does not depend on the shelf count, so phone and
/// expanded share it. 换一批 draws another slice from this pool instead of
/// re-hitting the network.
String homeDailyPoolCacheKey(List<MusicSource> sources) =>
    'home_daily_pool_${sources.map((source) => source.code).join('-')}_v2';

/// Radar candidate pool cache key: the pool is generated once and reused
/// for 换一批 (another slice) and 加载更多 (the next chunk). The key
/// deliberately carries no seed fingerprint and no nonce: the pool is
/// taste-based (liked + recent), and re-seeding on every shuffle tap and
/// every song change used to invalidate the cache and force a full
/// regeneration (3 engines x every source) before the shelf could show
/// anything. The pool itself is timestamped (6h TTL, same as before).
String homeRadarPoolKey(List<MusicSource> sources, int poolCount) =>
    'home_radar_pool_${sources.map((source) => source.code).join('-')}_c$poolCount';

String homeRadarLastKey(List<MusicSource> sources, int count) =>
    'home_radar_last_${sources.map((source) => source.code).join('-')}_c$count';

/// New-songs candidate pool cache key: the per-(source, board) buckets,
/// so 换一批 can rotate the bucket order without re-fetching. Count-free
/// like the daily pool (boards are fetched at a fixed 20 tracks).
String homeNewSongsPoolCacheKey(List<MusicSource> sources) =>
    'home_new_songs_pool_${sources.map((source) => source.code).join('-')}_v2';

/// Featured-playlists bucket cache key: the per-source buckets, so 换一批
/// rotates instead of re-fetching. Buckets are fetched with limit=count,
/// so the key keeps the count.
String homeFeaturedCacheKey(List<MusicSource> sources, int count) =>
    'home_featured_${sources.map((source) => source.code).join('-')}_c$count';

/// Featured-playlists cache TTL: upstream playlists rotate slowly, so an
/// hour-old shelf is fine and a cold start skips the network entirely.
const Duration featuredCacheTtl = Duration(hours: 1);

/// 百听不厌 resolution cache key: stats song id -> playable entry, so a
/// song resolved once (by keyword search) never needs searching again.
/// Song identity is stable, so this cache has no TTL — it only grows to
/// its cap and then drops the oldest rows.
const String homeTopPlayedResolvedKey = 'home_top_played_resolved_v1';
const int homeTopPlayedResolvedCap = 200;

/// Bounds one network leg so a single stalled source cannot stall the
/// shelf: on error or after 10s the leg contributes [fallback] instead of
/// failing (or hanging) the whole shelf. The SDKs already time out at
/// 15s/30s, but a shelf gated on the slowest of a dozen parallel legs
/// should not wait that long.
Future<T> _withTimeout<T>(Future<T> future, T fallback) {
  return future
      .then<T>((value) => value, onError: (_) => fallback)
      .timeout(const Duration(seconds: 10), onTimeout: () => fallback);
}

/// Drops the home shelf pool caches so a pull-to-refresh fetches fresh
/// data instead of re-drawing from the pool. The 百听不厌 resolution
/// cache is NOT cleared: it maps stable song ids to playable entries.
/// The radar last-resort fallback is also kept — it only shows when
/// generation fails.
Future<void> clearHomePoolCaches(WidgetRef ref, int count) async {
  final prefs = ref.read(sharedPreferencesProvider);
  final sources = _sourcesFromSettings(ref.read(settingsProvider));
  await Future.wait([
    prefs.remove(homeDailyPoolCacheKey(sources)),
    prefs.remove(homeNewSongsPoolCacheKey(sources)),
    prefs.remove(homeFeaturedCacheKey(sources, count)),
    prefs.remove(homeRadarPoolKey(sources, count * 3)),
  ]);
}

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

/// Bumps to draw another batch from a shelf's own candidate pool
/// (换一批). Each shelf has its own nonce so refreshing one shelf never
/// touches the others. Daily and new-songs fold the nonce into the cache
/// key, so each draw is cached separately for the day.
final dailyRefreshNonceProvider = StateProvider<int>((ref) => 0);
final newSongsRefreshNonceProvider = StateProvider<int>((ref) => 0);
final featuredPlaylistsRefreshNonceProvider = StateProvider<int>(
  (ref) => 0,
);
final topPlayedRefreshNonceProvider = StateProvider<int>((ref) => 0);

/// All enabled sources in the user's discovery order (skipping `all`),
/// so the multi-source shelves mix platforms instead of following one.
List<MusicSource> _sourcesFromSettings(AppSettings settings) {
  final sources = [
    for (final source in settings.discoverySourceOrder)
      if (source != MusicSource.all &&
          settings.enabledSearchSources.contains(source))
        source,
  ];
  return sources.isEmpty ? [kDefaultDiscoverySourceOrder.first] : sources;
}

List<MusicSource> _homeFeedSources(Ref ref) =>
    _sourcesFromSettings(ref.watch(settingsProvider));

/// The home shelves use the first enabled source in the user's discovery
/// order instead of following whatever source the discovery tab last had
/// selected, so browsing around never reshuffles the home page.
MusicSource _homeFeedSource(Ref ref) => _homeFeedSources(ref).first;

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

/// 「每日推荐」：每天从全部启用音源的多个榜单混采，再按本地口味（喜欢+最近播放的
/// 歌手权重）重排，剔除已经喜欢/听过的歌。候选池按天缓存（只存一次），换一批
/// 从池里再抽一拨，不再重拉榜单；口味过滤在抽取时做，所以池建好之后喜欢或
/// 听过的歌也不会再出现在下一拨里。
final dailyPicksProvider = FutureProvider.autoDispose
    .family<List<DownloadHistoryEntry>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final sources = _homeFeedSources(ref);
      final prefs = ref.watch(sharedPreferencesProvider);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      final nonce = ref.watch(dailyRefreshNonceProvider);
      final day = homeDayIndex(DateTime.now());
      final poolKey = homeDailyPoolCacheKey(sources);

      var pool = _readDailyPool(prefs, poolKey, day);
      if (pool.isEmpty) {
        pool = await _fetchDailyPool(api: api, sources: sources, day: day);
        // A clearly partial pool (some boards failed) is used but not
        // locked into the day cache, so the next visit can retry for a
        // full one.
        if (pool.length >= count) {
          await prefs.setString(
            poolKey,
            jsonEncode({
              'day': day,
              'candidates': [for (final item in pool) item.toJson()],
            }),
          );
        }
      }
      if (pool.isEmpty) return const [];
      // Liked/recent exclusion runs at draw time (not pool-build time),
      // so a song liked or played after the pool was cached still drops
      // out of the next draw instead of lingering until tomorrow.
      final seen = <String>{
        for (final entry in [...liked, ...recent]) songIdentityKey(entry),
      };
      final seenSongKeys = <String>{
        for (final entry in [...liked, ...recent])
          radarSongKeyForEntry(entry),
      };
      final drawable = <DailyCandidate>[
        for (final candidate in pool)
          if (seen.add(songIdentityKey(candidate.entry)) &&
              seenSongKeys.add(radarSongKeyForEntry(candidate.entry)))
            candidate,
      ];
      if (drawable.isEmpty) return const [];
      final weights = buildArtistWeights(recent: recent, liked: liked);
      final picks = selectDailyBatch(
        pool: drawable,
        weights: weights,
        count: count,
        nonce: nonce,
      );
      if (picks.isEmpty) return const [];
      return List<DownloadHistoryEntry>.unmodifiable(picks);
    });

/// Reads the persisted daily candidate pool for [day]; a stale, corrupt
/// or empty pool is the same as no pool and triggers a refetch.
List<DailyCandidate> _readDailyPool(
  SharedPreferences prefs,
  String poolKey,
  int day,
) {
  final cached = prefs.getString(poolKey);
  if (cached == null || cached.isEmpty) return const [];
  try {
    final decoded = jsonDecode(cached);
    if (decoded is! Map || decoded['day'] != day) return const [];
    final rows = decoded['candidates'];
    if (rows is! List) return const [];
    return [
      for (final row in rows)
        if (row is Map)
          DailyCandidate.tryFromJson(Map<String, dynamic>.from(row)),
    ].nonNulls.toList(growable: false);
  } catch (_) {
    return const [];
  }
}

/// Fetches the daily candidate pool from the network: leaderboards from
/// every enabled source in parallel, then up to 3 boards per source in
/// parallel. Each (source, board) is one bucket; the pool is the
/// round-robin interleave deduped across platforms (the same song on two
/// platforms collapses to one). Liked/recent are NOT excluded here — that
/// happens at draw time, so the cached pool stays valid as taste changes.
Future<List<DailyCandidate>> _fetchDailyPool({
  required MusicApi api,
  required List<MusicSource> sources,
  required int day,
}) async {
  // Leaderboards from every enabled source, fetched in parallel. A
  // source that fails or stalls contributes no boards instead of failing
  // (or hanging) the shelf.
  final perSourceBoards = await Future.wait(
    sources.map((source) async {
      try {
        return await _withTimeout(
          api.getLeaderboards(source),
          const <LeaderboardSummary>[],
        );
      } catch (_) {
        return const <LeaderboardSummary>[];
      }
    }),
  );
  // Rotate each source's boards by day so the mix drifts over the week,
  // but always draw from several boards instead of a single chart.
  final targets = <({MusicSource source, LeaderboardSummary board})>[];
  for (var s = 0; s < sources.length; s++) {
    final boards = perSourceBoards[s];
    if (boards.isEmpty) continue;
    final start = day % boards.length;
    for (var i = 0; i < boards.length && i < 3; i++) {
      targets.add(
        (source: sources[s], board: boards[(start + i) % boards.length]),
      );
    }
  }
  if (targets.isEmpty) return const [];
  // Board details are fetched in parallel (一次拉完各源的榜，再按榜单顺序
  // 拼回候选池，和原来串行循环拼出的池子一致，只是更快）。
  final details = await Future.wait(
    targets.map((target) async {
      try {
        return await _withTimeout<PlaylistInfo?>(
          api.getLeaderboard(
            source: target.source,
            boardId: target.board.boardId,
            maxTracks: 20,
          ),
          null,
        );
      } catch (_) {
        // Skipping a broken board keeps the mix alive with the others.
        return null;
      }
    }),
  );
  // One bucket per (source, board), interleaved round-robin so the pool
  // order mixes platforms before taste ranking; `board.key` is already
  // `source:boardId`, so the per-board cap in selectDailyPicks applies
  // per (source, board). Two dedup keys: songIdentityKey drops exact
  // (source, musicId) duplicates, radarSongKey (name + lead singer)
  // collapses the same song across platforms to one — otherwise the
  // shelf would show the same song once per source.
  final seen = <String>{};
  final seenSongKeys = <String>{};
  final buckets = <List<DailyCandidate>>[];
  for (var i = 0; i < targets.length; i++) {
    final detail = details[i];
    if (detail == null) continue;
    final board = targets[i].board;
    final entries = _entriesFor(detail.tracks, 'home-daily');
    final bucket = <DailyCandidate>[
      for (var index = 0; index < entries.length; index++)
        DailyCandidate(
          entry: entries[index],
          boardKey: board.key,
          rank: index,
          boardSize: entries.length,
        ),
    ];
    if (bucket.isNotEmpty) buckets.add(bucket);
  }
  if (buckets.isEmpty) return const [];
  final pool = <DailyCandidate>[];
  for (final candidate in interleaveBuckets(buckets)) {
    if (!seen.add(songIdentityKey(candidate.entry))) continue;
    if (!seenSongKeys.add(radarSongKeyForEntry(candidate.entry))) continue;
    pool.add(candidate);
  }
  return pool;
}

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
  /// The generated candidate pool (up to count*3) behind the shown slice.
  /// 换一批 rotates the slice; 加载更多 appends the next chunk from here
  /// instead of re-running the engines. Reset on every build().
  List<DownloadHistoryEntry> _pool = const [];

  @override
  Future<List<DownloadHistoryEntry>> build(int count) async {
    final api = ref.watch(musicApiProvider);
    final source = _homeFeedSource(ref);
    final sources = _homeFeedSources(ref);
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
    final lastKey = homeRadarLastKey(sources, count);
    final poolCount = count * 3;
    final poolKey = homeRadarPoolKey(sources, poolCount);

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

    // The pool is drawn from the taste profile (liked + recent) with a
    // fixed nonce 0 draw; the shuffle nonce only picks which slice of
    // the pool the shelf shows. That keeps the pool cache valid across
    // 换一批 taps and song changes — previously every tap and every song
    // change re-seeded, changed the fingerprint, and forced a full
    // regeneration (3 engines x every source) before the shelf could
    // show anything.
    var pool = _readRadarPool(prefs, poolKey);
    if (pool.isEmpty) {
      final seeds = pickRadarSeeds(
        current: current,
        liked: liked,
        recent: recent,
        nonce: 0,
      );
      var effectiveSeeds = seeds;
      if (effectiveSeeds.isEmpty) {
        // No signal at all (brand-new user): fall back to the hot chart's
        // top song as the seed, mirroring lx's overview-songs fallback and
        // the old 猜你喜欢 hot-chart fallback.
        try {
          final boards = await _withTimeout(
            api.getLeaderboards(source),
            const <LeaderboardSummary>[],
          );
          if (boards.isNotEmpty) {
            final hot = boards.firstWhere(
              (board) =>
                  board.name.contains('热歌') || board.name.contains('热门'),
              orElse: () => boards.first,
            );
            final detail = await _withTimeout<PlaylistInfo?>(
              api.getLeaderboard(
                source: source,
                boardId: hot.boardId,
                maxTracks: 1,
              ),
              null,
            );
            if (detail != null) {
              final entries = _entriesFor(detail.tracks, 'home-radar');
              if (entries.isNotEmpty) effectiveSeeds = [entries.first];
            }
          }
        } catch (_) {
          // No seed, no radar; the shelf hides.
        }
      }
      if (effectiveSeeds.isEmpty) return lastResort();

      try {
        final excludedIdentityKeys = <String>{
          for (final entry in [...liked, ...recent]) songIdentityKey(entry),
          ...dislikedKeys,
        };
        final excludedSongKeys = <String>{
          for (final seed in effectiveSeeds) radarSongKeyForEntry(seed),
          for (final entry in [...liked, ...recent])
            radarSongKeyForEntry(entry),
        };
        pool = await _generateRadar(
          api: api,
          sources: sources,
          seeds: effectiveSeeds,
          excludedIdentityKeys: excludedIdentityKeys,
          excludedSongKeys: excludedSongKeys,
          count: poolCount,
        );
        if (pool.isEmpty) return lastResort();
        await prefs.setString(
          poolKey,
          jsonEncode({
            'ts': DateTime.now().millisecondsSinceEpoch,
            'entries': [for (final entry in pool) entry.toJson()],
          }),
        );
        await prefs.setString(
          lastKey,
          jsonEncode([
            for (final entry in pool.take(count)) entry.toJson(),
          ]),
        );
      } catch (_) {
        return lastResort();
      }
    }
    _pool = pool;
    // Exclusions run at draw time (not pool-build time), so a song liked,
    // played or disliked after the pool was built still drops out of the
    // next draw instead of lingering until the pool expires.
    final drawSeeds = pickRadarSeeds(
      current: current,
      liked: liked,
      recent: recent,
      nonce: nonce,
    );
    final excludedIdentityKeys = <String>{
      for (final entry in [...liked, ...recent]) songIdentityKey(entry),
      ...dislikedKeys,
    };
    final excludedSongKeys = <String>{
      for (final seed in drawSeeds) radarSongKeyForEntry(seed),
      for (final entry in [...liked, ...recent]) radarSongKeyForEntry(entry),
    };
    final drawable = <DownloadHistoryEntry>[
      for (final entry in pool)
        if (excludedIdentityKeys.add(songIdentityKey(entry)) &&
            excludedSongKeys.add(radarSongKeyForEntry(entry)))
          entry,
    ];
    if (drawable.isEmpty) return lastResort();
    final result = slicePool(drawable, count: count, nonce: nonce);
    return List<DownloadHistoryEntry>.unmodifiable(result);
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

  /// 继续加载更多推荐：先从已生成的候选池里取下一拨没展示过、不重复的
  /// （零网络）；池子吃完了才走老路——用当前结果里随机 4 首当新种子，
  /// 再跑一遍引擎补 18 首。Returns how many were added.
  Future<int> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isEmpty) return 0;
    final liked = ref.read(likedSongsProvider);
    final recent = ref.read(recentPlaysProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final dislikedKeys = _readDislikedKeys(prefs);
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
    final appended = <DownloadHistoryEntry>[];
    for (final entry in _pool) {
      if (appended.length >= 18) break;
      if (!shownSongKeys.add(radarSongKeyForEntry(entry))) continue;
      if (!excludedIdentityKeys.add(songIdentityKey(entry))) continue;
      if (!excludedSongKeys.add(radarSongKeyForEntry(entry))) continue;
      appended.add(entry);
    }
    if (appended.isNotEmpty) {
      state = AsyncValue.data([...current, ...appended]);
      return appended.length;
    }
    // Pool exhausted (or empty after a rebuild): lx's `loadMoreRadar` —
    // 4 random songs from the current results become the new seeds, 18
    // more are requested and only the not-yet-shown ones are appended.
    final api = ref.read(musicApiProvider);
    final pool = [...current]..shuffle(math.Random());
    final seeds = pool.take(4).toList(growable: false);
    if (seeds.isEmpty) return 0;
    try {
      final fresh = await _generateRadar(
        api: api,
        sources: _homeFeedSources(ref),
        seeds: seeds,
        excludedIdentityKeys: excludedIdentityKeys,
        excludedSongKeys: excludedSongKeys,
        count: 18,
      );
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

/// Reads the persisted radar candidate pool; a stale (6h TTL), corrupt
/// or empty pool is the same as no pool and triggers a regeneration.
List<DownloadHistoryEntry> _readRadarPool(
  SharedPreferences prefs,
  String poolKey,
) {
  final cached = prefs.getString(poolKey);
  if (cached == null || cached.isEmpty) return const [];
  try {
    final decoded = jsonDecode(cached);
    if (decoded is! Map) return const [];
    final ts = decoded['ts'];
    if (ts is! int) return const [];
    if (!isRadarCacheFresh(
      cachedMs: ts,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    )) {
      return const [];
    }
    final entries = _decodeEntries(decoded['entries']);
    if (entries.isEmpty) return const [];
    return entries;
  } catch (_) {
    return const [];
  }
}

/// Runs the three radar engines on every enabled source in parallel
/// (lx's `recommendFromSeeds` fan-out, widened to all sources). Every
/// (engine, source) pair is one bucket; the round-robin interleave mixes
/// platforms and engines together, then dedupes by song key and drops
/// everything in the exclusion sets. A song keeps its own source (the
/// badge shows it); the same song on two platforms collapses to the
/// first copy.
Future<List<DownloadHistoryEntry>> _generateRadar({
  required MusicApi api,
  required List<MusicSource> sources,
  required List<DownloadHistoryEntry> seeds,
  required Set<String> excludedIdentityKeys,
  required Set<String> excludedSongKeys,
  required int count,
}) async {
  if (seeds.isEmpty || count <= 0 || sources.isEmpty) return const [];
  final artists = <String>[];
  for (final seed in seeds) {
    final names = splitArtistNames(seed.singer);
    if (names.isEmpty) continue;
    if (!artists.contains(names.first)) artists.add(names.first);
    if (artists.length >= 3) break;
  }
  // One bucket per (engine, source); a stalled engine contributes nothing
  // instead of holding the whole radar hostage.
  final buckets = await Future.wait([
    for (final source in sources)
      _withTimeout(
        _singerBucket(api, source, artists),
        const <DownloadHistoryEntry>[],
      ),
    for (final source in sources)
      _withTimeout(
        _albumBucket(api, source, seeds),
        const <DownloadHistoryEntry>[],
      ),
    for (final source in sources)
      _withTimeout(
        _keywordBucket(api, source, seeds),
        const <DownloadHistoryEntry>[],
      ),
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

/// Engine 1 on one source — main-singer search (lx's wy/kw/kg artist
/// engines): the first 3 seeds' lead singers, 4 tracks each, bucket
/// capped at 12.
Future<List<DownloadHistoryEntry>> _singerBucket(
  MusicApi api,
  MusicSource source,
  List<String> artists,
) async {
  if (artists.isEmpty) return const <DownloadHistoryEntry>[];
  final perArtist = await Future.wait(
    artists.map((artist) => _loadArtistTracks(api, source, artist)),
  );
  return interleaveBuckets([
    for (final tracks in perArtist) tracks.take(4).toList(),
  ]).take(12).toList(growable: false);
}

/// Engine 2 on one source — same album: 4 tracks per seed album, bucket
/// capped at 8.
Future<List<DownloadHistoryEntry>> _albumBucket(
  MusicApi api,
  MusicSource source,
  List<DownloadHistoryEntry> seeds,
) async {
  final perSeed = await Future.wait(
    seeds.take(3).map((seed) => _loadAlbumTracks(api, source, seed)),
  );
  return interleaveBuckets([
    for (final tracks in perSeed) tracks.take(4).toList(),
  ]).take(8).toList(growable: false);
}

/// Engine 3 on one source — keyword search: 4 tracks per seed, bucket
/// capped at 8.
Future<List<DownloadHistoryEntry>> _keywordBucket(
  MusicApi api,
  MusicSource source,
  List<DownloadHistoryEntry> seeds,
) async {
  final perSeed = await Future.wait(
    seeds.map((seed) => _loadKeywordTracks(api, source, seed)),
  );
  return interleaveBuckets([
    for (final tracks in perSeed) tracks.take(4).toList(),
  ]).take(8).toList(growable: false);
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

/// Rotates a bucket list by [nonce] positions, so a 换一批 draw starts
/// from a different bucket and the round-robin interleave picks a
/// different shelf. nonce 0 is the original order.
List<T> _rotated<T>(List<T> items, int nonce) {
  if (items.isEmpty || nonce <= 0) return items;
  final start = nonce % items.length;
  return [
    for (var index = 0; index < items.length; index++)
      items[(start + index) % items.length],
  ];
}

/// 「新歌速递」：lx's new-songs job, multi-source — every enabled source's
/// new-song charts are fetched in parallel and each (source, board) is one
/// bucket in the round-robin interleave, deduped by song name + lead
/// singer (lx's `dedupeSongs`, so the same song on two platforms collapses
/// to one), then sliced to the shelf. The buckets are cached per day, so
/// 换一批 just rotates the bucket order instead of re-fetching; liked/
/// recent exclusion runs at draw time. A source that fails contributes no
/// bucket instead of failing the shelf.
final newSongsProvider = FutureProvider.autoDispose
    .family<List<DownloadHistoryEntry>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final sources = _homeFeedSources(ref);
      final prefs = ref.watch(sharedPreferencesProvider);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      final nonce = ref.watch(newSongsRefreshNonceProvider);
      final day = homeDayIndex(DateTime.now());
      final poolKey = homeNewSongsPoolCacheKey(sources);

      var buckets = _readNewSongsPool(prefs, poolKey, day);
      if (buckets.isEmpty) {
        buckets = await _fetchNewSongsPool(api, sources);
        final total = buckets.fold<int>(0, (sum, bucket) => sum + bucket.length);
        // A clearly partial pool (some boards failed) is used but not
        // locked into the day cache, so the next visit can retry for a
        // full one.
        if (total >= count) {
          await prefs.setString(
            poolKey,
            jsonEncode({
              'day': day,
              'buckets': [
                for (final bucket in buckets)
                  [for (final entry in bucket) entry.toJson()],
              ],
            }),
          );
        }
      }
      if (buckets.every((bucket) => bucket.isEmpty)) return const [];
      final seenIdentityKeys = <String>{
        for (final entry in [...liked, ...recent]) songIdentityKey(entry),
      };
      final seenSongKeys = <String>{};
      final merged = <DownloadHistoryEntry>[];
      for (final entry in interleaveBuckets(_rotated(buckets, nonce))) {
        if (merged.length >= count) break;
        if (!seenIdentityKeys.add(songIdentityKey(entry))) continue;
        if (!seenSongKeys.add(radarSongKeyForEntry(entry))) continue;
        merged.add(entry);
      }
      if (merged.isEmpty) return const [];
      return List<DownloadHistoryEntry>.unmodifiable(merged);
    });

/// Reads the persisted new-songs buckets for [day]; a stale, corrupt or
/// empty pool is the same as no pool and triggers a refetch.
List<List<DownloadHistoryEntry>> _readNewSongsPool(
  SharedPreferences prefs,
  String poolKey,
  int day,
) {
  final cached = prefs.getString(poolKey);
  if (cached == null || cached.isEmpty) return const [];
  try {
    final decoded = jsonDecode(cached);
    if (decoded is! Map || decoded['day'] != day) return const [];
    final rows = decoded['buckets'];
    if (rows is! List) return const [];
    return [
      for (final bucket in rows)
        if (bucket is List)
          [
            for (final row in bucket)
              if (row is Map)
                DownloadHistoryEntry.fromJson(
                  Map<String, dynamic>.from(row),
                ),
          ],
    ];
  } catch (_) {
    return const [];
  }
}

/// Fetches the new-songs buckets from the network: one bucket per
/// (source, board), each source fetched in parallel.
Future<List<List<DownloadHistoryEntry>>> _fetchNewSongsPool(
  MusicApi api,
  List<MusicSource> sources,
) async {
  final perSourceBuckets = await Future.wait(
    sources.map((source) => _loadNewSongBuckets(api, source)),
  );
  return [for (final list in perSourceBuckets) ...list];
}

/// One source's new-song buckets: its 新歌 charts (falling back to
/// rising / hot charts when it has no 新歌 chart), up to 4 boards, each
/// fetched in parallel. A source that fails outright yields no buckets.
Future<List<List<DownloadHistoryEntry>>> _loadNewSongBuckets(
  MusicApi api,
  MusicSource source,
) async {
  List<LeaderboardSummary> boards;
  try {
    boards = await _withTimeout(
      api.getLeaderboards(source),
      const <LeaderboardSummary>[],
    );
  } catch (_) {
    return const [];
  }
  if (boards.isEmpty) return const [];
  var picked = [
    for (final board in boards) if (board.name.contains('新歌')) board,
  ];
  if (picked.isEmpty) {
    // Sources without a 新歌 chart still get a fresh shelf from their
    // rising / hot charts.
    picked = [
      for (final board in boards)
        if (board.name.contains('飙升') || board.name.contains('热歌')) board,
    ];
  }
  if (picked.isEmpty) return const [];
  return Future.wait(
    picked.take(4).map((board) async {
      try {
        final detail = await _withTimeout<PlaylistInfo?>(
          api.getLeaderboard(
            source: source,
            boardId: board.boardId,
            maxTracks: 20,
          ),
          null,
        );
        if (detail == null) return const <DownloadHistoryEntry>[];
        return _entriesFor(detail.tracks, 'home-new-songs');
      } catch (_) {
        return const <DownloadHistoryEntry>[];
      }
    }),
  );
}

/// 「精选歌单」：lx's featured-playlists job, multi-source — one bucket
/// per enabled source in discovery order, fetched in parallel and
/// interleaved round-robin (the same way lx does), sliced to the shelf.
/// Each [PlaylistSummary] keeps its own [MusicSource], so every card
/// knows its platform. The buckets are cached for an hour, so cold start
/// skips the network and 换一批 just rotates the bucket order. A source
/// that fails contributes no bucket instead of failing the shelf.
/// Fetched once per hour (pull-to-refresh re-fetches); playlists rotate
/// upstream.
final featuredPlaylistsHomeProvider = FutureProvider.autoDispose
    .family<List<PlaylistSummary>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final sources = _homeFeedSources(ref);
      final nonce = ref.watch(featuredPlaylistsRefreshNonceProvider);
      final prefs = ref.watch(sharedPreferencesProvider);
      final cacheKey = homeFeaturedCacheKey(sources, count);
      var buckets = _readFeaturedBuckets(prefs, cacheKey);
      if (buckets.isEmpty) {
        buckets = await Future.wait(
          sources.map((source) async {
            try {
              return await _withTimeout(
                api.featuredPlaylists(
                  source: source,
                  page: 1,
                  limit: count,
                ),
                const <PlaylistSummary>[],
              );
            } catch (_) {
              return const <PlaylistSummary>[];
            }
          }),
        );
        if (buckets.any((bucket) => bucket.isNotEmpty)) {
          await prefs.setString(
            cacheKey,
            jsonEncode({
              'ts': DateTime.now().millisecondsSinceEpoch,
              'buckets': [
                for (final bucket in buckets)
                  [for (final item in bucket) item.toJson()],
              ],
            }),
          );
        }
      }
      // 换一批 rotates the per-source bucket order so a different
      // platform leads the interleave.
      final merged = interleaveBuckets(
        _rotated(buckets, nonce),
      ).take(count).toList(growable: false);
      return List<PlaylistSummary>.unmodifiable(merged);
    });

/// Reads the persisted featured-playlists buckets; a stale (1h TTL),
/// corrupt or empty cache is the same as no cache and triggers a refetch.
List<List<PlaylistSummary>> _readFeaturedBuckets(
  SharedPreferences prefs,
  String cacheKey,
) {
  final cached = prefs.getString(cacheKey);
  if (cached == null || cached.isEmpty) return const [];
  try {
    final decoded = jsonDecode(cached);
    if (decoded is! Map) return const [];
    final ts = decoded['ts'];
    if (ts is! int) return const [];
    if (!isRadarCacheFresh(
      cachedMs: ts,
      nowMs: DateTime.now().millisecondsSinceEpoch,
      ttl: featuredCacheTtl,
    )) {
      return const [];
    }
    final rows = decoded['buckets'];
    if (rows is! List) return const [];
    return [
      for (final bucket in rows)
        if (bucket is List)
          [
            for (final row in bucket)
              if (row is Map)
                PlaylistSummary.fromJson(Map<String, dynamic>.from(row)),
          ].where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
          .toList(growable: false),
    ];
  } catch (_) {
    return const [];
  }
}

/// One 百听不厌 row: the playable entry plus its play count for the
/// subtitle (e.g. 「王菲 · 128次」).
class TopPlayedPick {
  const TopPlayedPick({required this.entry, required this.playCount});

  final DownloadHistoryEntry entry;
  final int playCount;
}

/// 百听不厌的解析池：把「统计 → 可播条目」的解析和「换一批」的旋转分开。
/// 解析只依赖统计/喜欢/最近播放，不依赖 nonce，所以换一批不再重跑搜索；
/// 最近播放每 30 秒更新一次时，解析也只重跑本地部分——已解析过的歌走
/// 持久化解析缓存，不再发搜索请求。
final topPlayedPoolProvider = FutureProvider.autoDispose
    .family<List<TopPlayedPick>, int>((ref, count) async {
      final api = ref.watch(musicApiProvider);
      final source = _homeFeedSource(ref);
      final liked = ref.watch(likedSongsProvider);
      final recent = ref.watch(recentPlaysProvider);
      final prefs = ref.watch(sharedPreferencesProvider);
      try {
        final service = StatsService.instance;
        // Fetch a 3x pool so 换一批 can rotate through three tiers of
        // most-played songs instead of always showing the same top list.
        final results = await Future.wait([
          service.fetchTopSongs(limit: count * 3),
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
        // Songs resolved by search before are read back from the
        // persistent resolution cache instead of being searched again.
        final cachedResolved = readTopPlayedResolved(prefs);
        final stillMissing = <SongListeningStat>[];
        for (final stat in missing) {
          final entry = cachedResolved[stat.songId];
          if (entry != null) {
            resolved[stat.songId] = entry;
          } else {
            stillMissing.add(stat);
          }
        }
        if (stillMissing.isNotEmpty) {
          final found = await Future.wait(
            stillMissing.map((stat) async {
              final song = metadata[stat.songId]!;
              try {
                final response = await _withTimeout<SearchResponse?>(
                  api.searchMusic(
                    keyword: '${song.title} ${song.artist}'.trim(),
                    source: source,
                    limit: 5,
                  ),
                  null,
                );
                if (response == null) return null;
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
          final newlyResolved = <String, DownloadHistoryEntry>{};
          for (final hit in found) {
            if (hit != null) {
              resolved[hit.$1] = hit.$2;
              newlyResolved[hit.$1] = hit.$2;
            }
          }
          if (newlyResolved.isNotEmpty) {
            await writeTopPlayedResolved(prefs, newlyResolved);
          }
        }
        final picks = <TopPlayedPick>[];
        final seenSongKeys = <String>{};
        for (final stat in stats) {
          final entry = resolved[stat.songId];
          if (entry == null) continue;
          if (!seenSongKeys.add(radarSongKeyForEntry(entry))) continue;
          picks.add(TopPlayedPick(entry: entry, playCount: stat.playCount));
        }
        if (picks.isEmpty) return const [];
        return List<TopPlayedPick>.unmodifiable(picks);
      } catch (_) {
        return const [];
      }
    });

/// Reads the persistent 百听不厌 resolution cache (stats song id ->
/// playable entry). Corrupt rows are dropped, never fatal.
Map<String, DownloadHistoryEntry> readTopPlayedResolved(
  SharedPreferences prefs,
) {
  final raw = prefs.getString(homeTopPlayedResolvedKey);
  if (raw == null || raw.isEmpty) return const {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const {};
    final out = <String, DownloadHistoryEntry>{};
    decoded.forEach((key, value) {
      if (key is! String || value is! Map) return;
      try {
        out[key] = DownloadHistoryEntry.fromJson(
          Map<String, dynamic>.from(value),
        );
      } catch (_) {
        // One bad row drops out, the rest stay.
      }
    });
    return out;
  } catch (_) {
    return const {};
  }
}

/// Merges newly resolved entries into the persistent resolution cache,
/// trimming the oldest rows past the cap. The map keeps insertion order,
/// so trimming drops the stalest entries first.
Future<void> writeTopPlayedResolved(
  SharedPreferences prefs,
  Map<String, DownloadHistoryEntry> fresh,
) async {
  if (fresh.isEmpty) return;
  final merged = {...readTopPlayedResolved(prefs), ...fresh};
  final trimmed = merged.length > homeTopPlayedResolvedCap
      ? Map<String, DownloadHistoryEntry>.fromEntries(
          merged.entries.skip(merged.length - homeTopPlayedResolvedCap),
        )
      : merged;
  await prefs.setString(
    homeTopPlayedResolvedKey,
    jsonEncode({for (final e in trimmed.entries) e.key: e.value.toJson()}),
  );
}

/// 「百听不厌」：lx's 汽水专栏 splits 我喜欢 / 最近播放 into two views;
/// here the same split is playCount vs recency — the stats library's
/// `fetchTopSongs`, resolved to playable entries. The resolution lives in
/// [topPlayedPoolProvider]; this provider only rotates the pool by nonce,
/// so 换一批 is a pure index rotation with no stats query and no search.
final topPlayedProvider = FutureProvider.autoDispose
    .family<List<TopPlayedPick>, int>((ref, count) async {
      final nonce = ref.watch(topPlayedRefreshNonceProvider);
      try {
        final pool = await ref.watch(topPlayedPoolProvider(count).future);
        if (pool.isEmpty) return const [];
        // 换一批 rotates through the ranked pool by one shelf at a time,
        // wrapping around, so every tap shows the next tier of most-played.
        final rotated = slicePool(pool, count: count, nonce: nonce);
        return List<TopPlayedPick>.unmodifiable(rotated);
      } catch (_) {
        return const [];
      }
    });

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panghu_music/core/api/music_api.dart';
import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/leaderboard_info.dart';
import 'package:panghu_music/core/models/music_info.dart';
import 'package:panghu_music/core/models/playlist_info.dart';
import 'package:panghu_music/core/models/playlist_summary.dart';
import 'package:panghu_music/core/models/search_category.dart';
import 'package:panghu_music/core/models/search_response.dart';
import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/features/downloads/download_history_entry.dart';
import 'package:panghu_music/features/home/home_feed.dart';
import 'package:panghu_music/features/home/home_page.dart';
import 'package:panghu_music/features/home/recent_plays_store.dart';
import 'package:panghu_music/features/home/widgets/home_search_capsule.dart';
import 'package:panghu_music/features/home/widgets/home_track_rail.dart';
import 'package:panghu_music/features/home/widgets/source_badge.dart';
import 'package:panghu_music/features/player/player_audio_handler.dart';
import 'package:panghu_music/features/songs/songs_toolbar_state.dart';
import 'package:panghu_music/router.dart';

import 'helpers/prism_test_environment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home shows the search capsule, shortcuts and the shelves', (
    tester,
  ) async {
    // 首页内容比一屏高（搜索胶囊 + 快捷入口 + 五个推荐货架 + 最近播放），
    // 用加高的视口让整页一次布局完，断言不依赖滚动位置。
    await _usePhoneViewport(tester, size: const Size(390, 2800));
    SharedPreferences.setMockInitialValues({
      recentPlaysStorageKey: jsonEncode([_entry('seed', '最近听的歌').toJson()]),
    });
    final prefs = await SharedPreferences.getInstance();
    final audioHandler = PlayerAudioHandler();
    final router = createAppRouter(initialLocation: '/home');
    addTearDown(() {
      router.dispose();
      audioHandler.disposeHandler();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerAudioHandlerProvider.overrideWithValue(audioHandler),
          musicApiProvider.overrideWithValue(_HomeMusicApi()),
        ],
        child: MaterialApp.router(
          builder: buildPrismTestEnvironment,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          ),
          routerConfig: router,
        ),
      ),
    );
    await _pumpUi(tester);

    expect(find.byType(HomePage), findsOneWidget);
    // 搜索入口在首页，继续播放交给下面的迷你播放条。
    expect(find.byKey(const ValueKey('home-search-capsule')), findsOneWidget);
    expect(find.text(HomeSearchCapsule.hintText), findsOneWidget);
    expect(find.text('每日推荐'), findsOneWidget);
    expect(find.text('衍生雷达'), findsOneWidget);
    expect(find.text('新歌速递'), findsOneWidget);
    expect(find.text('精选歌单'), findsOneWidget);
    expect(find.text('精选歌单 wy'), findsOneWidget);
    expect(find.text('精选歌单 tx'), findsOneWidget);
    expect(find.text('最近播放'), findsOneWidget);
    // The stats database is unavailable in tests, so 百听不厌 has no data —
    // but the shelf still shows its empty state instead of hiding.
    expect(find.text('百听不厌'), findsOneWidget);
    expect(
      find.text('多听几首歌，播满 30 秒的歌会按播放次数出现在这里'),
      findsOneWidget,
    );
    expect(find.text('最近听的歌'), findsOneWidget);
    for (final key in [
      'home-quick-liked',
      'home-quick-local',
      'home-quick-playlists',
      'home-quick-downloads',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    // Daily picks come from the fake leaderboard; the rail renders its songs.
    expect(find.text('每日歌 1'), findsOneWidget);
    // 雷达现在多源：网易云和 QQ 的推荐都在同一货架里。
    expect(find.text('雷达歌 wy-1'), findsOneWidget);
    expect(find.text('雷达歌 tx-1'), findsOneWidget);
    // 新歌 wy-1 / tx-1 既在每日推荐的多源榜单池里，也在新歌速递里，
    // 所以各出现两次。
    expect(find.text('新歌 wy-1'), findsNWidgets(2));
    expect(find.text('新歌 tx-1'), findsNWidgets(2));
    // 每张封面左上角有平台角标：QQ 来自 QQ 的卡片，网易来自网易云的卡片。
    expect(find.text('QQ'), findsWidgets);
    expect(find.text('网易'), findsWidgets);

    final fresh = _entry('fresh', '另一首歌');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(recentPlaysProvider.notifier).record(fresh);
    await _pumpUi(tester);
    // The recorded song shows up in 最近播放; the radar keeps its own
    // recommendations (a same-name radar track would be excluded by song key).
    expect(find.text('另一首歌'), findsOneWidget);
    expect(find.text('雷达歌 wy-1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-quick-playlists')));
    await _pumpUi(tester);
    expect(
      container.read(songsLibraryTabProvider),
      SongsLibraryTab.playlists,
    );
    expect(router.routeInformationProvider.value.uri.path, '/songs');

    // 胶囊把用户送进首页自己的搜索页并直接打开搜索输入。
    router.go('/home');
    await _pumpUi(tester);
    await tester.tap(find.byKey(const ValueKey('home-search-capsule')));
    await _pumpUi(tester);
    expect(router.routeInformationProvider.value.uri.path, '/home/search');
    expect(find.byKey(const ValueKey('search-input-slot')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recent plays store keeps one row per song, newest first', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(recentPlaysProvider.notifier);
    notifier.record(_entry('a', '第一首'));
    notifier.record(_entry('b', '第二首'));
    notifier.record(_entry('a', '第一首'));

    final entries = container.read(recentPlaysProvider);
    expect(entries.map((entry) => entry.name), ['第一首', '第二首']);
    expect(prefs.getString(recentPlaysStorageKey), isNotNull);
  });

  testWidgets('source badge shows the platform short label, nothing for all',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              SourceBadge(source: MusicSource.tx),
              SourceBadge(source: MusicSource.wy),
              SourceBadge(source: MusicSource.qs),
              SourceBadge(source: MusicSource.all),
            ],
          ),
        ),
      ),
    );
    expect(find.text('QQ'), findsOneWidget);
    expect(find.text('网易'), findsOneWidget);
    expect(find.text('汽水'), findsOneWidget);
    expect(find.text('全部'), findsNothing);
  });

  testWidgets('track rail appends a load-more end card', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeTrackRail(
            entries: [_entry('a', '第一首'), _entry('b', '第二首')],
            onPlay: (_) {},
            onLoadMore: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.text('加载更多'), findsOneWidget);
    expect(find.text('已加载 2 首'), findsOneWidget);
    // The end card is a 128x128 block like the covers, not stretched to
    // the full 208-tall row (cover + title + subtitle).
    final card = find
        .ancestor(
          of: find.text('加载更多'),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getSize(card), const Size(128, 128));
    await tester.tap(find.text('加载更多'));
    expect(tapped, isTrue);
  });

  test('new-songs refresh draws a different order from the same pool',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = _HomeMusicApi();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        musicApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);

    final first = await container.read(newSongsProvider(12).future);
    expect(first, hasLength(12));
    final boards = api.leaderboardsCalls;
    final details = api.leaderboardCalls;
    expect(boards, greaterThan(0));
    expect(details, greaterThan(0));
    container.read(newSongsRefreshNonceProvider.notifier).state++;
    final second = await container.read(newSongsProvider(12).future);
    expect(second, hasLength(12));
    // The second draw comes from the cached pool: no extra network.
    expect(api.leaderboardsCalls, boards);
    expect(api.leaderboardCalls, details);
    expect(
      second.map((entry) => entry.name).toList(),
      isNot(first.map((entry) => entry.name).toList()),
    );
    // Same pool, just reordered.
    expect(
      second.map((entry) => entry.name).toSet(),
      first.map((entry) => entry.name).toSet(),
    );
  });

  test('featured-playlists refresh draws a different order', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = _HomeMusicApi();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        musicApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);

    final first = await container.read(featuredPlaylistsHomeProvider(12).future);
    expect(
      first.map((item) => item.source.code).toList(),
      ['wy', 'tx', 'kw', 'kg', 'qs', 'am'],
    );
    final calls = api.featuredCalls;
    expect(calls, greaterThan(0));
    container.read(featuredPlaylistsRefreshNonceProvider.notifier).state++;
    final second = await container.read(featuredPlaylistsHomeProvider(12).future);
    // The second draw comes from the cached buckets: no extra network.
    expect(api.featuredCalls, calls);
    expect(
      second.map((item) => item.source.code).toList(),
      isNot(first.map((item) => item.source.code).toList()),
    );
    expect(
      second.map((item) => item.source.code).toSet(),
      first.map((item) => item.source.code).toSet(),
    );
  });

  test('daily refresh draws another slice from the cached pool', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = _HomeMusicApi();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        musicApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);

    final first = await container.read(dailyPicksProvider(2).future);
    expect(first, hasLength(2));
    final boards = api.leaderboardsCalls;
    final details = api.leaderboardCalls;
    expect(boards, greaterThan(0));
    expect(details, greaterThan(0));
    container.read(dailyRefreshNonceProvider.notifier).state++;
    final second = await container.read(dailyPicksProvider(2).future);
    expect(second, hasLength(2));
    // No extra network: the second draw is a slice of the cached pool.
    expect(api.leaderboardsCalls, boards);
    expect(api.leaderboardCalls, details);
    expect(
      second.map((entry) => entry.name).toList(),
      isNot(first.map((entry) => entry.name).toList()),
    );
  });

  test('radar refresh and load-more serve from the cached pool', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = _HomeMusicApi();
    final audioHandler = PlayerAudioHandler();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        musicApiProvider.overrideWithValue(api),
        playerAudioHandlerProvider.overrideWithValue(audioHandler),
      ],
    );
    addTearDown(() {
      container.dispose();
      audioHandler.disposeHandler();
    });
    // Hold a subscription so the notifier (and its in-memory pool)
    // survives across the refresh.
    final sub = container.listen(radarPicksProvider(6), (_, _) {});
    addTearDown(sub.close);

    final first = await container.read(radarPicksProvider(6).future);
    expect(first, hasLength(6));
    final boards = api.leaderboardsCalls;
    final details = api.leaderboardCalls;
    final searches = api.searchMusicCalls;
    final catalog = api.searchContentCalls;
    expect(searches, greaterThan(0));

    final notifier = container.read(radarPicksProvider(6).notifier);
    await notifier.refreshSeeds();
    final second = await container.read(radarPicksProvider(6).future);
    expect(second, hasLength(6));
    // No extra network: the refresh is another slice of the cached pool.
    expect(api.leaderboardsCalls, boards);
    expect(api.leaderboardCalls, details);
    expect(api.searchMusicCalls, searches);
    expect(api.searchContentCalls, catalog);
    expect(
      second.map((entry) => entry.name).toList(),
      isNot(first.map((entry) => entry.name).toList()),
    );

    final added = await notifier.loadMore();
    expect(added, 6);
    expect(
      container.read(radarPicksProvider(6)).valueOrNull,
      hasLength(12),
    );
    // Load-more came from the pool too: still no extra network.
    expect(api.leaderboardsCalls, boards);
    expect(api.leaderboardCalls, details);
    expect(api.searchMusicCalls, searches);
    expect(api.searchContentCalls, catalog);
  });

  test('top-played resolution cache round-trips and drops bad rows', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    expect(readTopPlayedResolved(prefs), isEmpty);
    final entry = _entry('x', '缓存歌');
    await writeTopPlayedResolved(prefs, {'wy:x:remote': entry});
    final back = readTopPlayedResolved(prefs);
    expect(back['wy:x:remote']?.name, '缓存歌');
    await prefs.setString(
      homeTopPlayedResolvedKey,
      '{"good":${jsonEncode(entry.toJson())},"bad":42}',
    );
    expect(readTopPlayedResolved(prefs).keys, ['good']);
  });

  test('top-played resolution cache trims the oldest rows past the cap',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fresh = {
      for (var i = 0; i < homeTopPlayedResolvedCap + 5; i++)
        'wy:$i:remote': _entry('$i', '歌 $i'),
    };
    await writeTopPlayedResolved(prefs, fresh);
    final back = readTopPlayedResolved(prefs);
    expect(back, hasLength(homeTopPlayedResolvedCap));
    expect(back.containsKey('wy:0:remote'), isFalse);
    expect(
      back.containsKey('wy:${homeTopPlayedResolvedCap + 4}:remote'),
      isTrue,
    );
  });
}

class _HomeMusicApi extends MusicApi {
  var leaderboardsCalls = 0;
  var leaderboardCalls = 0;
  var featuredCalls = 0;
  var searchMusicCalls = 0;
  var searchContentCalls = 0;

  void resetCounts() {
    leaderboardsCalls = 0;
    leaderboardCalls = 0;
    featuredCalls = 0;
    searchMusicCalls = 0;
    searchContentCalls = 0;
  }

  @override
  Future<List<LeaderboardSummary>> getLeaderboards(MusicSource source) async {
    leaderboardsCalls++;
    return [
      LeaderboardSummary(
        id: '${source.code}__1',
        boardId: '1',
        name: '热歌榜',
        source: source,
      ),
      LeaderboardSummary(
        id: '${source.code}__2',
        boardId: '2',
        name: '新歌榜',
        source: source,
      ),
    ];
  }

  @override
  Future<PlaylistInfo> getLeaderboard({
    required MusicSource source,
    required String boardId,
    int? maxTracks,
  }) async {
    leaderboardCalls++;
    if (boardId == '2') {
      return PlaylistInfo(
        id: boardId,
        name: '新歌榜',
        source: source,
        tracks: [
          _music('new-${source.code}-1', '新歌 ${source.code}-1', '歌手戊', source),
          _music('new-${source.code}-2', '新歌 ${source.code}-2', '歌手己', source),
        ],
      );
    }
    return PlaylistInfo(
      id: boardId,
      name: '热歌榜',
      source: source,
      tracks: [
        _music('daily-1', '每日歌 1', '歌手甲', source),
        _music('daily-2', '每日歌 2', '歌手乙', source),
      ],
    );
  }

  @override
  Future<List<PlaylistSummary>> featuredPlaylists({
    required MusicSource source,
    int page = 1,
    int limit = 20,
    String? categoryId,
    String? tagId,
  }) async {
    featuredCalls++;
    return [
      PlaylistSummary(
        id: 'pl-1',
        name: '精选歌单 ${source.code}',
        source: source,
        creator: '网易云音乐',
      ),
    ];
  }

  @override
  Future<SearchResponse> searchContent({
    required String keyword,
    required MusicSource source,
    required SearchCategory category,
    int page = 1,
    int limit = 30,
  }) async {
    searchContentCalls++;
    // No catalogue entries in the fake: the radar engines fall back to
    // keyword search (searchMusic) instead of hitting the real network.
    return SearchResponse(
      list: const [],
      page: page,
      limit: limit,
      allPage: 0,
      total: 0,
      source: source,
    );
  }

  @override
  Future<SearchResponse> searchMusic({
    required String keyword,
    required MusicSource source,
    int page = 1,
    int limit = 30,
  }) async {
    searchMusicCalls++;
    return SearchResponse(
      list: [
        _music('radar-${source.code}-1', '雷达歌 ${source.code}-1', '歌手丙', source),
        _music('radar-${source.code}-2', '雷达歌 ${source.code}-2', '歌手丁', source),
      ],
      page: page,
      limit: limit,
      allPage: 1,
      total: 2,
      source: source,
    );
  }
}

MusicInfo _music(
  String id,
  String name,
  String singer, [
  MusicSource source = MusicSource.wy,
]) {
  return MusicInfo.fromJson({
    'id': id,
    'name': name,
    'singer': singer,
    'source': source.code,
    'interval': '03:30',
    'meta': {
      'songId': id,
      'albumName': '测试专辑',
      'qualitys': [
        {'type': Quality.k320.code, 'size': '1024'},
      ],
    },
  });
}

DownloadHistoryEntry _entry(String id, String name) {
  return DownloadHistoryEntry(
    id: 'home:$id',
    musicId: id,
    name: name,
    singer: '歌手丙',
    albumName: '测试专辑',
    sourceCode: MusicSource.wy.code,
    qualityCode: Quality.k320.code,
    status: DownloadHistoryStatus.completed,
    createdAt: DateTime.utc(2026, 7, 20),
  );
}

Future<void> _pumpUi(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _usePhoneViewport(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
  });
}

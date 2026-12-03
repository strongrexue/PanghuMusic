import 'dart:async';
import 'dart:io';

import 'package:bass_player/bass_player.dart' as bass;
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panghu_music/core/api/music_api.dart';
import 'package:panghu_music/core/models/apple_music_service.dart';
import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/music_info.dart';
import 'package:panghu_music/core/models/music_url.dart';
import 'package:panghu_music/core/models/online_collection_kind.dart';
import 'package:panghu_music/core/models/search_category.dart';
import 'package:panghu_music/core/music_sources/apple_music_resolver.dart';
import 'package:panghu_music/core/music_sources/cross_platform_matcher.dart';
import 'package:panghu_music/core/music_sources/music_source_controller.dart';
import 'package:panghu_music/core/music_sources/music_source_models.dart';
import 'package:panghu_music/core/music_sources/music_source_runtime.dart';
import 'package:panghu_music/core/music_sources/music_source_store.dart';
import 'package:panghu_music/core/music_sources/music_url_resolver.dart';
import 'package:panghu_music/core/sdk/catalog/apple_music_catalog.dart';
import 'package:panghu_music/core/sdk/catalog/ceru_apple_music_client.dart';
import 'package:panghu_music/core/sdk/catalog/ikun_apple_music_client.dart';
import 'package:panghu_music/core/sdk/internal/builders.dart';
import 'package:panghu_music/core/storage/apple_music_card_store.dart';
import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/features/search/search_controller.dart';

const _channel = MethodChannel('cy_shine_music/apple_music_stream');
final _song = buildMusicInfo(
  name: '歌曲',
  singer: '歌手',
  source: MusicSource.am,
  songId: '123',
  qualitys: const [],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    clearAppleMusicResolverCaches();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  Future<ProviderContainer> container({
    Dio? dio,
    String? service,
    bool hasIkun = true,
    bool hasCeru = false,
    List<MusicSourceRecord>? crossPlatformRecords,
    MusicSourceRuntime? crossPlatformRuntime,
    CrossPlatformSearch? crossPlatformSearch,
  }) async {
    SharedPreferences.setMockInitialValues({'apple_music_service': ?service});
    final prefs = await SharedPreferences.getInstance();
    final result = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appleMusicCardProvider.overrideWith(
          () => _Card(hasIkun ? 'fixture-card' : null),
        ),
        ceruAppleMusicCardProvider.overrideWith(
          () => _Card(hasCeru ? 'fixture-ceru' : null),
        ),
        if (crossPlatformRecords != null)
          musicSourceControllerProvider.overrideWith(
            () => _StaticSourceController(
              MusicSourceState(
                records: List.unmodifiable(crossPlatformRecords),
                enabledIds: List.unmodifiable(
                  crossPlatformRecords.map((record) => record.id),
                ),
              ),
            ),
          )
        else
          musicSourceControllerProvider.overrideWith(_NoJsSources.new),
        if (crossPlatformRecords != null)
          musicSourceStoreProvider.overrideWithValue(
            _MemorySourceStore(prefs),
          ),
        if (crossPlatformRuntime != null)
          musicSourceRuntimeProvider.overrideWithValue(crossPlatformRuntime),
        if (crossPlatformSearch != null)
          musicUrlResolverProvider.overrideWith(
            (ref) => LocalMusicUrlResolver(ref, null, crossPlatformSearch),
          ),
        if (dio != null)
          appleMusicCatalogProvider.overrideWithValue(AppleMusicCatalog(dio)),
        if (dio != null)
          ikunAppleMusicClientProvider.overrideWithValue(
            IkunAppleMusicClient(dio),
          ),
        if (dio != null)
          ceruAppleMusicClientProvider.overrideWithValue(
            CeruAppleMusicClient(dio),
          ),
      ],
    );
    addTearDown(result.dispose);
    await result.read(appleMusicServiceProvider.future);
    return result;
  }

  test('Ceru reads the old selection and card after an upgrade', () async {
    const preferenceKey = 'apple_music_service';
    SharedPreferences.setMockInitialValues({preferenceKey: 'linglan'});
    FlutterSecureStorage.setMockInitialValues({
      'apple_music_linglan_card': 'fixture-old-card',
      'apple_music_ikun_card': 'fixture-ikun-card',
    });
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    final prefs = await SharedPreferences.getInstance();
    final ref = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(ref.dispose);

    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.ceru,
    );
    expect(
      await ref.read(ceruAppleMusicCardProvider.future),
      'fixture-old-card',
    );

    await ref
        .read(appleMusicServiceProvider.notifier)
        .select(AppleMusicService.ceru);
    expect(prefs.getString(preferenceKey), 'ceru');
    const storage = FlutterSecureStorage();
    await storage.write(
      key: 'apple_music_ceru_card',
      value: 'fixture-new-card',
    );
    ref.invalidate(ceruAppleMusicCardProvider);
    expect(
      await ref.read(ceruAppleMusicCardProvider.future),
      'fixture-new-card',
    );

    await ref.read(ceruAppleMusicCardProvider.notifier).clear();
    ref.invalidate(ceruAppleMusicCardProvider);
    expect(await ref.read(ceruAppleMusicCardProvider.future), isNull);
    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.ikun,
    );
  });

  test('old directory setting uses the available playback service', () async {
    final ref = await container(
      service: 'directory',
      hasIkun: false,
      hasCeru: true,
    );
    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.ceru,
    );
    await ref.read(ceruAppleMusicCardProvider.notifier).clear();
    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.directory,
    );
  });

  test('saving both cards keeps only the selected service active', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    final prefs = await SharedPreferences.getInstance();
    var acceptCeru = false;
    var validationCount = 0;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            validationCount++;
            final data = switch (request.uri.path) {
              '/app/checkAuth' => {'valid': true},
              '/api/music/url' when acceptCeru => {
                'code': 200,
                'data': {'url': 'https://audio.example.com/track.m3u8'},
              },
              '/api/music/url' => {'code': 403},
              _ => throw StateError('Unexpected route ${request.uri.path}'),
            };
            handler.resolve(
              Response(requestOptions: request, statusCode: 200, data: data),
            );
          },
        ),
      );
    addTearDown(dio.close);
    final ref = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ikunAppleMusicClientProvider.overrideWithValue(
          IkunAppleMusicClient(dio),
        ),
        ceruAppleMusicClientProvider.overrideWithValue(
          CeruAppleMusicClient(dio),
        ),
      ],
    );
    addTearDown(ref.dispose);
    await ref.read(appleMusicServiceProvider.future);
    final settings = ref.read(appleMusicServiceProvider.notifier);
    const cards = {
      AppleMusicService.ikun: 'fixture-ikun',
      AppleMusicService.ceru: 'fixture-ceru',
    };

    await expectLater(
      settings.save(AppleMusicService.ikun, cards: cards),
      throwsA(isA<AppleMusicException>()),
    );
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(prefs.getString('apple_music_service'), isNull);

    acceptCeru = true;
    await settings.save(AppleMusicService.ikun, cards: cards);
    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.ikun,
    );
    expect(await ref.read(appleMusicCardProvider.future), 'fixture-ikun');
    expect(await ref.read(ceruAppleMusicCardProvider.future), 'fixture-ceru');

    await settings.save(AppleMusicService.ceru);
    expect(
      await ref.read(appleMusicServiceProvider.future),
      AppleMusicService.ceru,
    );
    expect(validationCount, 4);
  });

  test(
    'Apple search and playlist detail work after removing the download card',
    () async {
      final ref = await container(dio: _publicCatalogueDio());
      await ref.read(musicSourceControllerProvider.future);
      expect(
        ref.read(effectiveSearchSourcesProvider),
        contains(MusicSource.am),
      );
      final capabilities = ref.read(downloadCapabilitiesProvider).requireValue;
      expect(capabilities.isAvailable(MusicSource.am), isTrue);
      expect(capabilities.qualitiesFor(MusicSource.am), kAppleMusicQualities);
      expect(
        await ref.read(musicUrlResolverProvider).highestQualityFor(_song),
        Quality.flac,
      );
      await ref.read(appleMusicCardProvider.notifier).clear();
      expect(
        await ref.read(appleMusicServiceProvider.future),
        AppleMusicService.directory,
      );
      expect(
        ref.read(effectiveSearchSourcesProvider),
        contains(MusicSource.am),
      );
      expect(
        ref
            .read(downloadCapabilitiesProvider)
            .requireValue
            .isAvailable(MusicSource.am),
        isFalse,
      );

      final api = ref.read(musicApiProvider);
      final results = await api.searchContent(
        keyword: '公开',
        source: MusicSource.am,
        category: SearchCategory.playlists,
      );
      final summary = results.catalog[SearchCategory.playlists]!.single.summary;
      final detail = await api.getCollection(
        source: summary.source,
        id: summary.id,
        kind: OnlineCollectionKind.playlist,
      );
      expect(detail.tracks.single.id, 'am_123');
    },
  );

  test(
    'Apple Music stays the preferred search source across settings loads',
    () async {
      final first = await container();
      final settings = first.read(settingsProvider.notifier);
      await settings.setDefaultSearchSource(MusicSource.am);
      await settings.setSearchSourceEnabled(MusicSource.qs, false);
      expect(first.read(searchControllerProvider).source, MusicSource.am);
      expect(first.read(settingsProvider).defaultSearchSource, MusicSource.am);

      final restored = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            first.read(sharedPreferencesProvider),
          ),
          appleMusicCardProvider.overrideWith(_Card.new),
        ],
      );
      addTearDown(restored.dispose);
      expect(
        restored.read(settingsProvider).defaultSearchSource,
        MusicSource.am,
      );
      expect(restored.read(searchControllerProvider).source, MusicSource.am);

      await restored.read(appleMusicCardProvider.future);
      await restored.read(appleMusicCardProvider.notifier).clear();
      expect(restored.read(searchControllerProvider).source, MusicSource.am);
      await restored
          .read(settingsProvider.notifier)
          .setSearchSourceEnabled(MusicSource.am, false);
      expect(restored.read(searchControllerProvider).source, MusicSource.all);
    },
  );

  test(
    'service changes isolate Apple searches, cached results and playback',
    () async {
      if (Platform.isWindows) return;
      final requests = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              final host = request.uri.host;
              final path = request.uri.path;
              requests.add('$host$path');
              if (host == 'c.wwwweb.top') {
                expect(request.headers['X-Api-Key'], 'fixture-card');
              } else if (host == 'source.shiqianjiang.cn') {
                expect(request.headers['X-Api-Key'], 'fixture-ceru');
              } else {
                expect(request.headers['X-Api-Key'], isNull);
              }
              final Object data = switch (path) {
                '/music/search' => {
                  'code': 200,
                  'data': [
                    {'id': '123', 'name': 'ikun 结果'},
                  ],
                },
                '/cn/browse' =>
                  '<script src="/assets/index.fixture.js"></script>',
                '/assets/index.fixture.js' =>
                  'eyJhbGciOiJFUzI1NiJ9.eyJpc3MiOiJBTVBXZWJQbGF5In0.fixture',
                '/v1/catalog/cn/search' => {
                  'results': {
                    'songs': {
                      'data': [
                        {
                          'id': '123',
                          'type': 'songs',
                          'attributes': {'name': '聆澜目录结果'},
                        },
                      ],
                    },
                  },
                },
                '/api/music/url' => {
                  'code': 200,
                  'data': {
                    'url': 'https://audio.example.com/master.m3u8',
                    'codec': 'alac',
                  },
                },
                _ => throw StateError('Unexpected Apple Music route $path'),
              };
              handler.resolve(
                Response(requestOptions: request, statusCode: 200, data: data),
              );
            },
          ),
        );
      final ref = await container(dio: dio, hasCeru: true);
      final controller = ref.read(searchControllerProvider.notifier);
      controller.setCategory(SearchCategory.songs);
      await controller.search(keyword: '相同查询', source: MusicSource.am);
      expect(
        ref.read(searchControllerProvider).response?.list.single.name,
        'ikun 结果',
      );

      final service = ref.read(appleMusicServiceProvider.notifier);
      await service.select(AppleMusicService.ceru);
      await ref.pump();
      await controller.search(keyword: '相同查询', source: MusicSource.am);
      expect(
        ref.read(searchControllerProvider).response?.list.single.name,
        '聆澜目录结果',
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            final args = call.arguments as Map;
            expect(args['service'], 'ceru');
            expect(args['card'], 'fixture-ceru');
            expect(args['codec'], 'alac');
            expect(
              args['keyEndpoint'],
              'https://source.shiqianjiang.cn/api/music/key',
            );
            return {
              'url': 'http://127.0.0.1:12345/fixture.m4a',
              'timings': {'playlistMs': 100, 'indexMs': 400},
            };
          });
      final resolver = ref.read(
        Provider(
          (scope) => readMusicUrlResolverForTrack(scope, MusicSource.am),
        ),
      );
      await service.select(AppleMusicService.ikun);
      await ref.pump();
      final result = await resolver.useFirstAvailable(
        music: _song,
        quality: Quality.flac,
        use: (source, url, _) async {
          await url.release!();
          return source.id;
        },
      );
      expect(result.value, 'builtin-ceru-apple-music');
      expect(requests.where((route) => route.startsWith('c.wwwweb.top')), [
        'c.wwwweb.top/music/search',
        'c.wwwweb.top/music/search',
      ]);
      expect(requests.last, 'source.shiqianjiang.cn/api/music/url');
    },
  );

  for (final type in [
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  ]) {
    test('Ceru bounds quality attempts after ${type.name}', () async {
      final qualities = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              qualities.add(request.uri.queryParameters['quality']!);
              expect(request.cancelToken != null, qualities.length > 1);
              handler.reject(DioException(requestOptions: request, type: type));
            },
          ),
        );
      final ref = await container(dio: dio, service: 'ceru', hasCeru: true);
      await expectLater(
        ref
            .read(musicUrlResolverProvider)
            .useFirstAvailable(
              music: _song,
              quality: Quality.hires,
              use: (_, _, _) async =>
                  fail('a failed lookup cannot reach the player'),
            ),
        throwsA(isA<MusicSourceFallbackException>()),
      );
      expect(qualities, [
        'hires',
        if (type == DioExceptionType.receiveTimeout) 'flac',
      ]);
    });
  }

  test(
    'failed Apple preparation downgrades quality and releases each session',
    () async {
      final requested = <String>[];
      final released = <String>[];
      var prepares = 0;
      final isWindows = Platform.isWindows;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            final id = (call.arguments as Map)['id'] as String;
            if (call.method == 'release') {
              released.add(id);
              return null;
            }
            if (isWindows || prepares++ == 0) {
              throw PlatformException(code: 'APPLE_STREAM', message: '音频准备失败');
            }
            return 'http://127.0.0.1:12345/$id.m4a';
          });
      final ref = await container(dio: _mediaDio(requested));
      if (isWindows) {
        await expectLater(
          ref.read(musicUrlResolverProvider).useFirstAvailable(
                music: _song,
                quality: Quality.hires,
                use: (_, _, _) async => fail('a failed prepare cannot reach the player'),
              ),
          throwsA(isA<MusicSourceFallbackException>()),
        );
        expect(requested, ['hires', 'flac', '320k']);
        return;
      }
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable(
            music: _song,
            quality: Quality.hires,
            use: (_, url, _) async {
              expect(url.type, Quality.flac);
              expect(url.url, endsWith('.m4a'));
              await url.release!();
              await url.release!();
              return url.type;
            },
          );
      expect(requested, ['hires', 'flac']);
      expect(result.value, Quality.flac);
      expect(released.toSet(), hasLength(2));
      expect(released, hasLength(2));
    },
  );

  test(
    'cached Apple Music media avoids a second getMedia for the same quality',
    () async {
      final requested = <String>[];
      final released = <String>[];
      if (Platform.isWindows) return;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') {
              released.add((call.arguments as Map)['id'] as String);
            }
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final ref = await container(dio: _mediaDio(requested));
      final resolver = ref.read(musicUrlResolverProvider);
      for (var attempt = 0; attempt < 2; attempt++) {
        final result = await resolver.useFirstAvailable(
          music: _song,
          quality: Quality.flac,
          use: (_, url, _) async {
            expect(url.type, Quality.flac);
            await url.release!();
          },
        );
        expect(result.value, isNull);
      }
      expect(requested, ['flac']);
      expect(released, hasLength(2));
    },
  );

  test(
    'flac consumer load failure is cached so the next play starts at 320k',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      var flacLoads = 0;
      var k320Loads = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final ref = await container(dio: _mediaDio(requested));
      final resolver = ref.read(musicUrlResolverProvider);
      Future<void> playHighest() async {
        final result = await resolver.useFirstAvailable(
          music: _song,
          quality: Quality.flac,
          use: (_, url, _) async {
            switch (url.type) {
              case Quality.flac:
                if (flacLoads++ == 0) {
                  throw const bass.BassPlayerException(
                    code: 1,
                    message: 'BASS load stream error 0: BASS operation failed',
                  );
                }
                fail('flac must not be retried after a load failure');
              case Quality.k320:
                k320Loads++;
              default:
                fail('unexpected quality ${url.type}');
            }
            await url.release!();
          },
        );
        expect(result.value, isNull);
      }

      await playHighest();
      expect(flacLoads, 1);
      expect(k320Loads, 1);
      expect(requested, ['flac', '320k']);

      requested.clear();
      await playHighest();
      expect(flacLoads, 1);
      expect(k320Loads, 2);
      expect(requested, ['320k']);
    },
  );

  test(
    'failed high quality is skipped on later Apple Music track switches',
    () async {
      final requested = <String>[];
      var prepares = 0;
      final isWindows = Platform.isWindows;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'prepare' && (isWindows || prepares++ == 0)) {
              throw PlatformException(code: 'APPLE_STREAM', message: '音频准备失败');
            }
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final ref = await container(dio: _mediaDio(requested));
      final resolver = ref.read(musicUrlResolverProvider);
      if (isWindows) {
        await expectLater(
          resolver.useFirstAvailable(
            music: _song,
            quality: Quality.hires,
            use: (_, _, _) async => fail('a failed prepare cannot reach the player'),
          ),
          throwsA(isA<MusicSourceFallbackException>()),
        );
        expect(requested, ['hires', 'flac', '320k']);
        return;
      }
      for (var attempt = 0; attempt < 2; attempt++) {
        final result = await resolver.useFirstAvailable(
          music: _song,
          quality: Quality.hires,
          use: (_, url, _) async {
            expect(url.type, Quality.flac);
            await url.release!();
          },
        );
        expect(result.value, isNull);
      }
      expect(requested, ['hires', 'flac']);
      expect(prepares, 2);
    },
  );

  test(
    'prefetched Apple Music media is reused by the resolver',
    () async {
      final requested = <String>[];
      if (Platform.isWindows) return;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final ref = await container(dio: _mediaDio(requested));
      await prefetchAppleMusicMedia(
        service: AppleMusicService.ikun,
        card: 'fixture-card',
        music: _song,
        quality: Quality.flac,
        ikun: ref.read(ikunAppleMusicClientProvider),
      );
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable(
            music: _song,
            quality: Quality.flac,
            use: (_, _, _) async {},
          );
      expect(result.value, isNull);
      expect(requested, ['flac']);
    },
  );

  test(
    'switching tracks cancels pending native preparation and closes its session',
    () async {
      if (Platform.isWindows) return;
      final prepared = Completer<String>();
      final preparing = Completer<void>();
      final released = <String>[];
      var cancelled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') {
              released.add((call.arguments as Map)['id'] as String);
              return null;
            }
            preparing.complete();
            return prepared.future;
          });
      final ref = await container(dio: _mediaDio([]));
      final pending = ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable(
            music: _song,
            quality: Quality.flac,
            isCancelled: () => cancelled,
            use: (_, _, _) async =>
                fail('a cancelled song cannot reach the player'),
          );
      final expectation = expectLater(
        pending,
        throwsA(isA<MusicSourceFallbackCancelledException>()),
      );
      await preparing.future;
      cancelled = true;
      await expectation;
      expect(released, hasLength(1));
      prepared.complete('http://127.0.0.1:12345/late.m4a');
    },
  );

  test(
    'Apple flac prepare failure switches to another platform instead of 320k',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      var prepares = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            if (prepares++ == 0) {
              throw PlatformException(code: 'APPLE_STREAM', message: '音频准备失败');
            }
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final runtime = _FakeCrossPlatformRuntime({
        'qq-plugin:hires': const MusicUrl(
          url: 'https://qq.example.com/track-hires.flac',
          type: Quality.hires,
        ),
        'qq-plugin:flac': const MusicUrl(
          url: 'https://qq.example.com/track.flac',
          type: Quality.flac,
        ),
      });
      final ref = await container(
        dio: _mediaDio(requested),
        crossPlatformRecords: [_qqRecord()],
        crossPlatformRuntime: runtime,
        crossPlatformSearch: (_) async => [_qqMatch()],
      );
      final seen = <MusicInfo>[];
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable<Quality>(
            music: _song,
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (source, url, music) async {
              seen.add(music);
              expect(source.id, 'qq-plugin');
              expect(url.type, Quality.hires);
              return url.type!;
            },
          );
      // 320k was never tried: the switch replaced the downgrade. The
      // QQ copy reports Hi-Res, so the switch resolves Hi-Res first
      // even though FLAC was requested — it never drops to the QQ FLAC.
      expect(requested, ['flac']);
      expect(result.music, isNotNull);
      expect(result.music!.source, MusicSource.tx);
      expect(result.music!.name, '歌曲');
      expect(seen, hasLength(1));
      expect(seen.single.source, MusicSource.tx);
      expect(result.value, Quality.hires);
      expect(runtime.calls, ['qq-plugin:hires']);
    },
  );

  test(
    'parallel: slow Apple prepare loses to cross-platform after 1s',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      final preparedIds = <String>[];
      final released = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') {
              released.add((call.arguments as Map)['id'] as String);
              return null;
            }
            // The prepare would answer at 1.5s — after the 1s cutoff,
            // so the switch must win before it.
            final id = (call.arguments as Map)['id'] as String;
            preparedIds.add(id);
            await Future<void>.delayed(
              const Duration(milliseconds: 1500),
            );
            return 'http://127.0.0.1:12345/$id.m4a';
          });
      final runtime = _FakeCrossPlatformRuntime({
        'qq-plugin:hires': const MusicUrl(
          url: 'https://qq.example.com/track-hires.flac',
          type: Quality.hires,
        ),
      });
      final ref = await container(
        dio: _mediaDio(requested),
        crossPlatformRecords: [_qqRecord()],
        crossPlatformRuntime: runtime,
        crossPlatformSearch: (_) async => [_qqMatch()],
      );
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable<Quality>(
            music: _song,
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (source, url, music) async {
              expect(source.id, 'qq-plugin');
              expect(url.type, Quality.hires);
              return url.type!;
            },
          );

      expect(result.value, Quality.hires);
      expect(result.music?.source, MusicSource.tx);
      expect(runtime.calls, ['qq-plugin:hires']);
      // The abandoned prepare landed at 1.5s (the result already came
      // back at ~1s); its stream must be released instead of leaking.
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(preparedIds, hasLength(1));
      expect(released, preparedIds);
    },
  );

  test(
    'Apple flac prepare failure without a match falls back to 320k',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      var prepares = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            if (prepares++ == 0) {
              throw PlatformException(code: 'APPLE_STREAM', message: '音频准备失败');
            }
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final runtime = _FakeCrossPlatformRuntime({});
      final ref = await container(
        dio: _mediaDio(requested),
        crossPlatformRecords: [_qqRecord()],
        crossPlatformRuntime: runtime,
        crossPlatformSearch: (_) async => const <MusicInfo>[],
      );
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable<Quality>(
            music: _song,
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (_, url, music) async {
              expect(music.source, MusicSource.am);
              expect(url.type, Quality.k320);
              await url.release!();
              return url.type!;
            },
          );
      expect(requested, ['flac', '320k']);
      expect(result.music, isNull);
      expect(result.value, Quality.k320);
      expect(runtime.calls, isEmpty);
    },
  );

  test(
    'Apple flac prepare timeout switches to another platform',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      final prepared = Completer<String>();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            return prepared.future;
          });
      final runtime = _FakeCrossPlatformRuntime({
        'qq-plugin': const MusicUrl(
          url: 'https://qq.example.com/track.flac',
          type: Quality.flac,
        ),
      });
      final ref = await container(
        dio: _mediaDio(requested),
        crossPlatformRecords: [_qqRecord()],
        crossPlatformRuntime: runtime,
        crossPlatformSearch: (_) async => [_qqMatch()],
      );
      final stopwatch = Stopwatch()..start();
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable<Quality>(
            music: _song,
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (_, url, music) async {
              expect(music.source, MusicSource.tx);
              return url.type!;
            },
          );
      // The hanging prepare is cut off by the 2s bound instead of the
      // old 95s one, so the switch lands in ~2s, not ~95s.
      expect(stopwatch.elapsedMilliseconds, lessThan(10000));
      expect(requested, ['flac']);
      expect(result.music, isNotNull);
      expect(result.music!.source, MusicSource.tx);
      expect(result.value, Quality.flac);
    },
  );

  test(
    'Apple flac success does not switch platforms even when a match exists',
    () async {
      if (Platform.isWindows) return;
      final requested = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            if (call.method == 'release') return null;
            return 'http://127.0.0.1:12345/${(call.arguments as Map)['id']}.m4a';
          });
      final runtime = _FakeCrossPlatformRuntime({});
      final ref = await container(
        dio: _mediaDio(requested),
        crossPlatformRecords: [_qqRecord()],
        crossPlatformRuntime: runtime,
        crossPlatformSearch: (_) async => [_qqMatch()],
      );
      final result = await ref
          .read(musicUrlResolverProvider)
          .useFirstAvailable<Quality>(
            music: _song,
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (_, url, music) async {
              expect(music.source, MusicSource.am);
              expect(url.type, Quality.flac);
              await url.release!();
              return url.type!;
            },
          );
      expect(requested, ['flac']);
      expect(result.music, isNull);
      expect(result.value, Quality.flac);
      expect(runtime.calls, isEmpty);
    },
  );
}

class _Card extends AppleMusicCardStore {
  _Card([this.card = 'fixture-card']);

  final String? card;

  @override
  Future<String?> build() async => card;
  @override
  Future<void> clear() async {
    state = const AsyncData(null);
  }
}

class _NoJsSources extends MusicSourceController {
  @override
  Future<MusicSourceState> build() async =>
      const MusicSourceState(records: [], enabledIds: []);
}

class _StaticSourceController extends MusicSourceController {
  _StaticSourceController(this.initialState);

  final MusicSourceState initialState;

  @override
  Future<MusicSourceState> build() async => initialState;
}

class _MemorySourceStore extends MusicSourceStore {
  _MemorySourceStore(super.preferences);

  @override
  Future<String> readScript(String id) async => 'script:$id';
}

class _FakeCrossPlatformRuntime extends MusicSourceRuntime {
  _FakeCrossPlatformRuntime(this.responses)
    : super(Dio(), channel: const MethodChannel('test/fake-apple-xp-runtime'));

  final Map<String, Object> responses;
  final List<String> calls = [];

  @override
  Future<MusicUrl> resolveWithSource({
    required MusicSourceRecord record,
    required String script,
    required MusicInfo music,
    required Quality quality,
  }) async {
    calls.add('${record.id}:${quality.code}');
    final response =
        responses['${record.id}:${quality.code}'] ?? responses[record.id];
    if (response is MusicUrl) return response;
    throw response ?? StateError('missing response');
  }

  @override
  Future<void> disposeRuntime() async {}
}

MusicSourceRecord _qqRecord() {
  return MusicSourceRecord(
    id: 'qq-plugin',
    name: 'qq-plugin',
    description: '',
    author: 'test',
    homepage: '',
    version: '1',
    origin: 'test',
    importedAt: DateTime.utc(2026, 7, 31),
    updatedAt: DateTime.utc(2026, 7, 31),
    capabilities: {
      MusicSource.tx: [Quality.hires, Quality.flac, Quality.k320],
    },
  );
}

/// The QQ copy of the AM fixture song. Same name/singer (and no duration
/// on either side, so the duration gate is skipped) so the matcher
/// scores it; a different id/source so the switch is visible.
MusicInfo _qqMatch() {
  return buildMusicInfo(
    name: '歌曲',
    singer: '歌手',
    source: MusicSource.tx,
    songId: 'qq-123',
    qualitys: const [
      QualityOption(type: Quality.hires),
      QualityOption(type: Quality.flac),
      QualityOption(type: Quality.k320),
    ],
  );
}

Dio _mediaDio(List<String> requested) => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) {
        requested.add((request.data as Map)['quality'] as String);
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: <String, dynamic>{
              'code': 200,
              'adamId': '123',
              'url': 'https://example.com/track.m3u8',
              'keyEndpoint': '/music/key',
            },
          ),
        );
      },
    ),
  );

Dio _publicCatalogueDio() {
  const playlist = {
    'id': 'pl.example',
    'attributes': {'name': '公开歌单'},
  };
  return Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.headers['X-Api-Key'], isNull);
          final Object data = switch (request.uri.path) {
            '/cn/browse' => '<script src="/assets/index.fixture.js"></script>',
            '/assets/index.fixture.js' =>
              'eyJhbGciOiJFUzI1NiJ9.eyJpc3MiOiJBTVBXZWJQbGF5In0.fixture',
            '/v1/catalog/cn/search' => {
              'results': {
                'playlists': {
                  'data': [playlist],
                },
              },
            },
            '/v1/catalog/cn/playlists/pl.example' => {
              'data': [playlist],
            },
            '/v1/catalog/cn/playlists/pl.example/tracks' => {
              'data': [
                {
                  'id': '123',
                  'type': 'songs',
                  'attributes': {'name': '歌曲'},
                },
              ],
            },
            _ => throw StateError('Unexpected route ${request.uri.path}'),
          };
          handler.resolve(
            Response(requestOptions: request, data: data, statusCode: 200),
          );
        },
      ),
    );
}
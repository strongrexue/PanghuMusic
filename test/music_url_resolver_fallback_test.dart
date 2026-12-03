import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/music_info.dart';
import 'package:panghu_music/core/models/music_url.dart';
import 'package:panghu_music/core/music_sources/cross_platform_matcher.dart';
import 'package:panghu_music/core/music_sources/music_source_controller.dart';
import 'package:panghu_music/core/music_sources/music_source_models.dart';
import 'package:panghu_music/core/music_sources/music_source_runtime.dart';
import 'package:panghu_music/core/music_sources/music_source_store.dart';
import 'package:panghu_music/core/music_sources/music_url_resolver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'resolver tries every source at requested quality before downgrade',
    () async {
      final first = _record(
        'first',
        qualities: const [Quality.flac, Quality.k128],
      );
      final second = _record(
        'second',
        qualities: const [Quality.flac, Quality.k128],
      );
      final runtime = _FakeRuntime({
        'first:flac': StateError('first source failed'),
        'second:flac': const MusicUrl(
          url: 'https://audio.test/second.flac',
          type: Quality.flac,
        ),
      });
      final container = await _container(
        records: [first, second],
        runtime: runtime,
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .resolve(music: _music(), quality: Quality.flac);

      expect(result.url, 'https://audio.test/second.flac');
      expect(runtime.calls, ['first:flac', 'second:flac']);
    },
  );

  test(
    'resolver downgrades after all sources fail the current quality',
    () async {
      final first = _record(
        'first',
        qualities: const [Quality.master, Quality.atmosPlus, Quality.flac],
      );
      final second = _record(
        'second',
        qualities: const [Quality.master, Quality.atmosPlus, Quality.flac],
      );
      final runtime = _FakeRuntime({
        'first:master': StateError('first master failed'),
        'second:master': StateError('second master failed'),
        'first:atmos_plus': const MusicUrl(
          url: 'https://audio.test/first-atmos.flac',
          type: Quality.atmosPlus,
        ),
      });
      final container = await _container(
        records: [first, second],
        runtime: runtime,
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .resolve(music: _music(), quality: Quality.master);

      expect(result.type, Quality.atmosPlus);
      expect(runtime.calls, [
        'first:master',
        'second:master',
        'first:atmos_plus',
      ]);
    },
  );

  test('highest quality is selected across all enabled sources', () async {
    final first = _record('first', qualities: const [Quality.k128]);
    final second = _record('second', qualities: const [Quality.master]);
    final container = await _container(
      records: [first, second],
      runtime: _FakeRuntime(const {}),
    );
    addTearDown(container.dispose);

    expect(
      await container
          .read(musicUrlResolverProvider)
          .highestQualityFor(_music()),
      Quality.master,
    );
  });

  test(
    'consumer failure also falls back and intermediate errors stay internal',
    () async {
      final first = _record('first');
      final second = _record('second');
      final runtime = _FakeRuntime({
        first.id: const MusicUrl(url: 'https://audio.test/broken.mp3'),
        second.id: const MusicUrl(url: 'https://audio.test/working.mp3'),
      });
      final container = await _container(
        records: [first, second],
        runtime: runtime,
      );
      addTearDown(container.dispose);
      final loaded = <String>[];

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _music(),
            quality: Quality.k128,
            use: (source, url, _) async {
              loaded.add(source.id);
              if (source.id == first.id) throw StateError('audio load failed');
              return url.url;
            },
          );

      expect(result.source.id, second.id);
      expect(result.value, 'https://audio.test/working.mp3');
      expect(result.attemptedSourceIds, ['first', 'second']);
      expect(loaded, ['first', 'second']);
    },
  );

  test('consumer failures also keep quality before source order', () async {
    final first = _record(
      'first',
      qualities: const [Quality.master, Quality.atmosPlus],
    );
    final second = _record(
      'second',
      qualities: const [Quality.master, Quality.atmosPlus],
    );
    final runtime = _FakeRuntime({
      'first:master': const MusicUrl(
        url: 'https://audio.test/first-master.flac',
        type: Quality.master,
      ),
      'second:master': const MusicUrl(
        url: 'https://audio.test/second-master.flac',
        type: Quality.master,
      ),
      'first:atmos_plus': const MusicUrl(
        url: 'https://audio.test/first-atmos.flac',
        type: Quality.atmosPlus,
      ),
    });
    final container = await _container(
      records: [first, second],
      runtime: runtime,
    );
    addTearDown(container.dispose);
    final consumed = <String>[];

    final result = await container
        .read(musicUrlResolverProvider)
        .useFirstAvailable<Quality>(
          music: _music(),
          quality: Quality.master,
          use: (source, url, _) async {
            consumed.add('${source.id}:${url.type?.code}');
            if (url.type == Quality.master) {
              throw StateError('audio transfer failed');
            }
            return url.type!;
          },
        );

    expect(result.value, Quality.atmosPlus);
    expect(consumed, ['first:master', 'second:master', 'first:atmos_plus']);
  });

  test(
    'resolver skips unsupported sources and aggregates final failure',
    () async {
      final unsupported = _record('unsupported', source: MusicSource.tx);
      final first = _record('first');
      final second = _record('second');
      final runtime = _FakeRuntime({
        first.id: StateError('resolve failed'),
        second.id: const MusicUrl(url: 'https://audio.test/broken.mp3'),
      });
      final container = await _container(
        records: [unsupported, first, second],
        runtime: runtime,
      );
      addTearDown(container.dispose);

      Object? thrown;
      try {
        await container
            .read(musicUrlResolverProvider)
            .useFirstAvailable<void>(
              music: _music(),
              quality: Quality.k128,
              use: (_, _, _) async => throw StateError('audio load failed'),
            );
      } catch (error) {
        thrown = error;
      }

      expect(thrown, isA<MusicSourceFallbackException>());
      final failure = thrown! as MusicSourceFallbackException;
      expect(failure.failures.map((item) => item.source.id), [
        'first',
        'second',
      ]);
      expect(runtime.calls, ['first:128k', 'second:128k']);
    },
  );

  test('consumer can stop fallback for a non-source failure', () async {
    final first = _record('first');
    final second = _record('second');
    final runtime = _FakeRuntime({
      first.id: const MusicUrl(url: 'https://audio.test/first.mp3'),
      second.id: const MusicUrl(url: 'https://audio.test/second.mp3'),
    });
    final container = await _container(
      records: [first, second],
      runtime: runtime,
    );
    addTearDown(container.dispose);

    await expectLater(
      container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<void>(
            music: _music(),
            quality: Quality.k128,
            shouldFallbackOnConsumerError: (error) =>
                error is! FileSystemException,
            use: (_, _, _) async =>
                throw const FileSystemException('disk write failed'),
          ),
      throwsA(isA<FileSystemException>()),
    );

    expect(runtime.calls, ['first:128k']);
  });

  test('runtime serializes source load and resolve as one operation', () async {
    const channel = MethodChannel('test/music-source-serialized');
    final events = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'load':
              final arguments = Map<String, dynamic>.from(
                call.arguments as Map,
              );
              events.add('load:${arguments['id']}');
              await Future<void>.delayed(const Duration(milliseconds: 10));
              return {
                'sources': {
                  'kw': {
                    'actions': ['musicUrl'],
                    'qualitys': ['128k'],
                  },
                },
              };
            case 'resolve':
              final marker = events.last.startsWith('load:first')
                  ? 'first'
                  : 'second';
              events.add('resolve:$marker');
              await Future<void>.delayed(const Duration(milliseconds: 10));
              return {'url': 'https://audio.test/$marker.mp3'};
            case 'dispose':
              return null;
          }
          return null;
        });
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    final runtime = MusicSourceRuntime(Dio(), channel: channel);
    final first = _record('first');
    final second = _record('second');

    final results = await Future.wait([
      runtime.resolveWithSource(
        record: first,
        script: 'first script',
        music: _music(),
        quality: Quality.k128,
      ),
      runtime.resolveWithSource(
        record: second,
        script: 'second script',
        music: _music(),
        quality: Quality.k128,
      ),
    ]);

    expect(results.map((item) => item.url), [
      'https://audio.test/first.mp3',
      'https://audio.test/second.mp3',
    ]);
    expect(events, [
      'load:first',
      'resolve:first',
      'load:second',
      'resolve:second',
    ]);
    await runtime.disposeRuntime();
  });
  test(
    'cross-platform switch plays another platform copy after this one fails',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.master, Quality.hires],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:master': StateError('qq master failed'),
        'wy-plugin:master': const MusicUrl(
          url: 'https://audio.test/wy-master.flac',
          type: Quality.master,
        ),
      });
      final searched = <String>[];
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (keyword) async {
          searched.add(keyword);
          return [_wyMusic()];
        },
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, resolvedMusic) async =>
                '${resolvedMusic.source.code}:${url.url}',
          );

      expect(
        result.value,
        'wy:https://audio.test/wy-master.flac',
      );
      expect(result.music?.source, MusicSource.wy);
      expect(searched, ['Test Song Test Singer']);
      expect(runtime.calls, ['qq-plugin:master', 'wy-plugin:master']);
    },
  );

  test(
    'cross-platform switch degrades quality on the new platform',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.hires],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:master': StateError('qq master failed'),
        'wy-plugin:hires': const MusicUrl(
          url: 'https://audio.test/wy-hires.flac',
          type: Quality.hires,
        ),
      });
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async => [_wyMusic()],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );

      // Same behaviour as lx: QQ master fails, NetEase has no master for
      // this song, so it lands on NetEase Hi-Res.
      expect(result.value, 'https://audio.test/wy-hires.flac');
      expect(result.music?.source, MusicSource.wy);
      expect(runtime.calls, ['qq-plugin:master', 'wy-plugin:hires']);
    },
  );

  test(
    'cross-platform switch resolves the match from its highest quality',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.flac],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.hires, Quality.flac],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:flac': StateError('qq flac failed'),
        'wy-plugin:hires': const MusicUrl(
          url: 'https://audio.test/wy-hires.flac',
          type: Quality.hires,
        ),
        'wy-plugin:flac': const MusicUrl(
          url: 'https://audio.test/wy-flac.flac',
          type: Quality.flac,
        ),
      });
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async => [
          _wyMusic(
            qualities: const [
              QualityOption(type: Quality.hires),
              QualityOption(type: Quality.flac),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.flac,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );

      // The NetEase copy reports Hi-Res, so the switch resolves Hi-Res
      // first even though FLAC was requested — it never drops to the
      // NetEase FLAC.
      expect(result.value, 'https://audio.test/wy-hires.flac');
      expect(result.music?.source, MusicSource.wy);
      expect(runtime.calls, ['qq-plugin:flac', 'wy-plugin:hires']);
    },
  );

  test(
    'cross-platform switch happens before same-source quality degrade',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master, Quality.flac],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.hires],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:master': StateError('qq master failed'),
        // QQ flac would play fine: platform-first must never reach it.
        'qq-plugin:flac': const MusicUrl(
          url: 'https://audio.test/qq-flac.flac',
          type: Quality.flac,
        ),
        'wy-plugin:hires': const MusicUrl(
          url: 'https://audio.test/wy-hires.flac',
          type: Quality.hires,
        ),
      });
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async => [_wyMusic()],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );

      expect(result.value, 'https://audio.test/wy-hires.flac');
      expect(runtime.calls, ['qq-plugin:master', 'wy-plugin:hires']);
    },
  );

  test(
    'falls back to same-source degrade when no cross-platform match',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master, Quality.flac],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.master],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:master': StateError('qq master failed'),
        'qq-plugin:flac': const MusicUrl(
          url: 'https://audio.test/qq-flac.flac',
          type: Quality.flac,
        ),
      });
      var searches = 0;
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async {
          searches++;
          return const <MusicInfo>[];
        },
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );

      expect(result.value, 'https://audio.test/qq-flac.flac');
      expect(searches, 1);
      expect(runtime.calls, ['qq-plugin:master', 'qq-plugin:flac']);
    },
  );

  test('no cross-platform switch without the flag', () async {
    final qq = _record(
      'qq-plugin',
      source: MusicSource.tx,
      qualities: const [Quality.master],
    );
    final wy = _record(
      'wy-plugin',
      source: MusicSource.wy,
      qualities: const [Quality.master],
    );
    final runtime = _FakeRuntime({
      'qq-plugin:master': StateError('qq master failed'),
      'wy-plugin:master': const MusicUrl(
        url: 'https://audio.test/wy-master.flac',
        type: Quality.master,
      ),
    });
    var searches = 0;
    final container = await _container(
      records: [qq, wy],
      runtime: runtime,
      crossPlatformSearch: (_) async {
        searches++;
        return [_wyMusic()];
      },
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(musicUrlResolverProvider).useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            use: (source, url, _) async => url.url,
          ),
      throwsA(isA<MusicSourceFallbackException>()),
    );
    expect(searches, 0);
    expect(runtime.calls, ['qq-plugin:master']);
  });

  test('no switch when nothing matches, and the match is tried once', () async {
    final qq = _record(
      'qq-plugin',
      source: MusicSource.tx,
      qualities: const [Quality.master],
    );
    final wy = _record(
      'wy-plugin',
      source: MusicSource.wy,
      qualities: const [Quality.master],
    );
    final runtime = _FakeRuntime({
      'qq-plugin:master': StateError('qq master failed'),
      'wy-plugin:master': StateError('wy master failed'),
    });
    var searches = 0;
    final container = await _container(
      records: [qq, wy],
      runtime: runtime,
      crossPlatformSearch: (_) async {
        searches++;
        return [_wyMusic()];
      },
    );
    addTearDown(container.dispose);

    Object? thrown;
    try {
      await container.read(musicUrlResolverProvider).useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );
    } catch (error) {
      thrown = error;
    }

    expect(thrown, isA<MusicSourceFallbackException>());
    final failure = thrown! as MusicSourceFallbackException;
    // Both platforms' attempts are reported, and the search ran once.
    expect(failure.failures.length, 2);
    expect(searches, 1);
    expect(runtime.calls, ['qq-plugin:master', 'wy-plugin:master']);
  });
  test(
    'parallel: original wins when it answers within 1s',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.master, Quality.hires],
      );
      final runtime = _FakeRuntime({
        'qq-plugin:master': const MusicUrl(
          url: 'https://audio.test/qq-master.flac',
          type: Quality.master,
        ),
        'wy-plugin:master': const MusicUrl(
          url: 'https://audio.test/wy-master.flac',
          type: Quality.master,
        ),
      });
      final searched = <String>[];
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (keyword) async {
          searched.add(keyword);
          return [_wyMusic()];
        },
      );
      addTearDown(container.dispose);
      final consumed = <String>[];

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, resolvedMusic) async {
              consumed.add('${resolvedMusic.source.code}:${url.url}');
              return url.url;
            },
          );

      // The QQ master URL was ready immediately, so it wins even though
      // the cross-platform search already started in parallel.
      expect(result.value, 'https://audio.test/qq-master.flac');
      // The search's NetEase copy was discarded: the result still carries
      // the requested QQ track, not the match.
      expect(result.music?.source, MusicSource.tx);
      expect(result.music?.name, 'Test Song');
      expect(consumed, ['tx:https://audio.test/qq-master.flac']);
      expect(searched, ['Test Song Test Singer']);
      expect(runtime.calls, ['qq-plugin:master']);
    },
  );

  test(
    'parallel: slow original loses to cross-platform after 1s',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.master, Quality.hires],
      );
      final runtime = _FakeRuntime(
        {
          'qq-plugin:master': const MusicUrl(
            url: 'https://audio.test/qq-master.flac',
            type: Quality.master,
          ),
          'wy-plugin:master': const MusicUrl(
            url: 'https://audio.test/wy-master.flac',
            type: Quality.master,
          ),
        },
        const {'qq-plugin:master': Duration(milliseconds: 1500)},
      );
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async => [_wyMusic()],
      );
      addTearDown(container.dispose);
      final consumed = <String>[];

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, resolvedMusic) async {
              consumed.add('${resolvedMusic.source.code}:${url.url}');
              return url.url;
            },
          );

      // QQ master would have answered at 1.5s, but the 1s cutoff fired
      // first and the already-running search's NetEase copy won.
      expect(result.value, 'https://audio.test/wy-master.flac');
      expect(result.music?.source, MusicSource.wy);
      expect(consumed, ['wy:https://audio.test/wy-master.flac']);
      expect(runtime.calls, ['qq-plugin:master', 'wy-plugin:master']);
    },
  );

  test(
    'parallel: slow original with no match resumes and wins',
    () async {
      final qq = _record(
        'qq-plugin',
        source: MusicSource.tx,
        qualities: const [Quality.master],
      );
      final wy = _record(
        'wy-plugin',
        source: MusicSource.wy,
        qualities: const [Quality.master],
      );
      final runtime = _FakeRuntime(
        {
          'qq-plugin:master': const MusicUrl(
            url: 'https://audio.test/qq-master.flac',
            type: Quality.master,
          ),
        },
        const {'qq-plugin:master': Duration(milliseconds: 1500)},
      );
      var searches = 0;
      final container = await _container(
        records: [qq, wy],
        runtime: runtime,
        crossPlatformSearch: (_) async {
          searches++;
          return const <MusicInfo>[];
        },
      );
      addTearDown(container.dispose);

      final result = await container
          .read(musicUrlResolverProvider)
          .useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );

      // No cross-platform match: the cutoff fired at 1s, the switch had
      // nothing to use, so the original resolve was awaited to the end
      // and its (late) master URL still won instead of degrading.
      expect(result.value, 'https://audio.test/qq-master.flac');
      expect(result.music?.source, MusicSource.tx);
      expect(searches, 1);
      expect(runtime.calls, ['qq-plugin:master']);
    },
  );

  test('parallel: both fail throws the original failure', () async {
    final qq = _record(
      'qq-plugin',
      source: MusicSource.tx,
      qualities: const [Quality.master],
    );
    final wy = _record(
      'wy-plugin',
      source: MusicSource.wy,
      qualities: const [Quality.master],
    );
    final runtime = _FakeRuntime(
      {'qq-plugin:master': StateError('qq master failed')},
      const {'qq-plugin:master': Duration(milliseconds: 1500)},
    );
    var searches = 0;
    final container = await _container(
      records: [qq, wy],
      runtime: runtime,
      crossPlatformSearch: (_) async {
        searches++;
        return const <MusicInfo>[];
      },
    );
    addTearDown(container.dispose);

    Object? thrown;
    try {
      await container.read(musicUrlResolverProvider).useFirstAvailable<String>(
            music: _txMusic(),
            quality: Quality.master,
            allowCrossPlatform: true,
            use: (source, url, _) async => url.url,
          );
    } catch (error) {
      thrown = error;
    }

    expect(thrown, isA<MusicSourceFallbackException>());
    final failure = thrown! as MusicSourceFallbackException;
    expect(failure.failures.map((item) => item.source.id), ['qq-plugin']);
    expect(searches, 1);
    expect(runtime.calls, ['qq-plugin:master']);
  });
}

Future<ProviderContainer> _container({
  required List<MusicSourceRecord> records,
  required MusicSourceRuntime runtime,
  CrossPlatformSearch? crossPlatformSearch,
}) async {
  final preferences = await SharedPreferences.getInstance();
  final state = MusicSourceState(
    records: List.unmodifiable(records),
    enabledIds: List.unmodifiable(records.map((record) => record.id)),
  );
  return ProviderContainer(
    overrides: [
      musicSourceControllerProvider.overrideWith(
        () => _StaticSourceController(state),
      ),
      musicSourceStoreProvider.overrideWithValue(
        _MemorySourceStore(preferences),
      ),
      musicSourceRuntimeProvider.overrideWithValue(runtime),
      if (crossPlatformSearch != null)
        musicUrlResolverProvider.overrideWith(
          (ref) =>
              LocalMusicUrlResolver(ref, null, crossPlatformSearch),
        ),
    ],
  );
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

class _FakeRuntime extends MusicSourceRuntime {
  _FakeRuntime(this.responses, [this.delays = const {}])
    : super(Dio(), channel: const MethodChannel('test/fake-source-runtime'));

  final Map<String, Object> responses;

  /// Simulated resolve latency per key (`recordId:quality` or record id),
  /// for testing the 1s parallel cutoff: a slow original resolve must lose
  /// to the cross-platform search, a fast one must win.
  final Map<String, Duration> delays;
  final List<String> calls = [];

  @override
  Future<MusicUrl> resolveWithSource({
    required MusicSourceRecord record,
    required String script,
    required MusicInfo music,
    required Quality quality,
  }) async {
    calls.add('${record.id}:${quality.code}');
    final delay =
        delays['${record.id}:${quality.code}'] ?? delays[record.id];
    if (delay != null) await Future<void>.delayed(delay);
    final response =
        responses['${record.id}:${quality.code}'] ?? responses[record.id];
    if (response is MusicUrl) return response;
    throw response ?? StateError('missing response');
  }

  @override
  Future<void> disposeRuntime() async {}
}

MusicSourceRecord _record(
  String id, {
  MusicSource source = MusicSource.kw,
  List<Quality> qualities = const [Quality.k128],
}) {
  return MusicSourceRecord(
    id: id,
    name: id,
    description: '',
    author: 'test',
    homepage: '',
    version: '1',
    origin: 'test',
    importedAt: DateTime.utc(2026, 7, 31),
    updatedAt: DateTime.utc(2026, 7, 31),
    capabilities: {source: qualities},
  );
}

MusicInfo _txMusic() {
  const qualities = [
    QualityOption(type: Quality.master),
    QualityOption(type: Quality.k128),
  ];
  return MusicInfo(
    id: 'song-tx',
    name: 'Test Song',
    singer: 'Test Singer',
    source: MusicSource.tx,
    interval: '03:00',
    meta: const MusicMeta(
      songId: 'song-tx',
      albumName: 'Test Album',
      qualitys: qualities,
      raw: {},
    ),
    raw: const {},
  );
}

MusicInfo _wyMusic({
  List<QualityOption> qualities = const [
    QualityOption(type: Quality.master),
    QualityOption(type: Quality.hires),
  ],
}) {
  return MusicInfo(
    id: 'song-wy',
    name: 'Test Song',
    singer: 'Test Singer',
    source: MusicSource.wy,
    interval: '03:00',
    meta: MusicMeta(
      songId: 'song-wy',
      albumName: 'Test Album',
      qualitys: qualities,
      raw: {},
    ),
    raw: const {},
  );
}

MusicInfo _music() {
  const qualities = [
    QualityOption(type: Quality.flac),
    QualityOption(type: Quality.k128),
  ];
  return MusicInfo(
    id: 'song-1',
    name: 'Test Song',
    singer: 'Test Singer',
    source: MusicSource.kw,
    interval: '03:00',
    meta: const MusicMeta(
      songId: 'song-1',
      albumName: 'Test Album',
      qualitys: qualities,
      raw: {},
    ),
    raw: const {},
  );
}

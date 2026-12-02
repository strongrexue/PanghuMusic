import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:test/test.dart';

import 'package:panghu_music/core/api/music_api.dart';
import 'package:panghu_music/core/models/apple_music_service.dart';
import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/online_collection_kind.dart';
import 'package:panghu_music/core/models/search_category.dart';
import 'package:panghu_music/core/sdk/catalog/apple_music_catalog.dart';
import 'package:panghu_music/core/sdk/catalog/ikun_apple_music_client.dart';
import 'package:panghu_music/core/sdk/catalog/ceru_apple_music_client.dart';
import 'package:panghu_music/core/sdk/internal/builders.dart';
import 'package:panghu_music/core/sdk/internal/apple_lyrics.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

const _card = 'test-card-must-not-leak';

void main() {
  test('Apple word conversion preserves spaces in English lyrics', () {
    expect(
      convertAppleWordLyrics(
        '[00:01.00]<00:01.00>Hello <00:01.50>world<00:02.00>',
      ),
      '[00:01.00]<0,500>Hello <500,500>world',
    );
  });
  test(
    'Apple song search uses the public catalogue and keeps song IDs',
    () async {
      final catalog = _catalog((request) {
        expect(request.uri.host, 'amp-api.music.apple.com');
        expect(request.uri.path, '/v1/catalog/cn/search');
        expect(request.method, 'GET');
        expect(request.headers['Authorization'], 'Bearer $_webToken');
        expect(request.headers['X-Api-Key'], isNull);
        expect(request.followRedirects, isFalse);
        expect(request.uri.queryParameters, {
          'term': '歌曲',
          'types': 'songs',
          'limit': '25',
          'offset': '25',
          'extend[songs]': 'audioTraits',
        });
        return {
          'results': {
            'songs': {
              'next': '/v1/catalog/cn/search?offset=50',
              'data': [_song('1721450037'), _song('bad-id')],
            },
          },
        };
      });
      final result = await catalog.searchSongs('歌曲', 2, 30);
      expect(result.songs.single.id, 'am_1721450037');
      expect(result.songs.single.meta.songId, '1721450037');
      expect(result.songs.single.interval, '04:57');
      expect(result.songs.single.sortedQualities.map((q) => q.type), [
        Quality.flac,
        Quality.k320,
      ]);
      expect(result.hasMore, isTrue);
    },
  );

  test(
    'album detail follows pages, deduplicates and respects track limit',
    () async {
      const tracksPath = '/v1/catalog/cn/albums/100/tracks';
      final offsets = <int>[];
      final catalog = _catalog((request) {
        if (request.uri.path == '/v1/catalog/cn/albums/100') {
          return {
            'data': [
              {
                'id': '100',
                'attributes': {'name': '专辑', 'trackCount': 50},
              },
            ],
          };
        }
        expect(request.uri.path, tracksPath);
        final offset = int.parse(request.uri.queryParameters['offset'] ?? '0');
        offsets.add(offset);
        return {
          'next': '$tracksPath?offset=${offset + 2}',
          'data': offset == 0
              ? [_song('1'), _song('2')]
              : [_song('2'), _song('3'), _song('4')],
        };
      });
      final detail = await catalog.detail(
        '100',
        kind: OnlineCollectionKind.album,
        maxTracks: 3,
      );
      expect(offsets, [0, 2]);
      expect(detail.tracks.map((song) => song.meta.songId), ['1', '2', '3']);
      expect(detail.name, '专辑');
      expect(detail.totalTracks, 50);
    },
  );

  test(
    'public playlist search returns artwork, curator and catalogue ID',
    () async {
      final catalog = _catalog((request) {
        expect(request.uri.queryParameters['types'], 'playlists');
        expect(request.uri.queryParameters['term'], '华语');
        return {
          'results': {
            'playlists': {
              'data': [
                {
                  'id': 'pl.example',
                  'attributes': {
                    'name': '公开歌单',
                    'curatorName': 'Apple Music',
                    'artwork': {'url': 'https://example.com/{w}x{h}bb.jpg'},
                    'description': {'standard': '介绍'},
                  },
                },
              ],
            },
          },
        };
      });
      final result = await catalog.search(
        '华语',
        SearchCategory.playlists,
        1,
        10,
      );
      final summary = result.items.single.summary;
      expect(summary.source, MusicSource.am);
      expect(summary.id, 'pl.example');
      expect(summary.creator, 'Apple Music');
      expect(summary.coverUrl, 'https://example.com/600x600bb.jpg');
      expect(summary.description, '介绍');
    },
  );

  test('charts returns playlists and albums from the public catalogue', () async {
    final catalog = _catalog((request) {
      expect(request.uri.host, 'amp-api.music.apple.com');
      expect(request.uri.path, '/v1/catalog/cn/charts');
      expect(request.uri.queryParameters['types'], 'playlists,albums');
      expect(request.uri.queryParameters['limit'], '30');
      expect(request.headers['Authorization'], 'Bearer $_webToken');
      expect(request.headers['X-Api-Key'], isNull);
      return {
        'results': {
          'playlists': [
            {
              'chart': 'most-played',
              'data': [
                {
                  'id': 'pl.chart',
                  'type': 'playlists',
                  'attributes': {
                    'name': '热门歌单',
                    'curatorName': 'Apple Music',
                    'artwork': {'url': 'https://example.com/{w}x{h}bb.jpg'},
                  },
                },
                {'id': 'bad-id', 'attributes': {'name': '无效'}},
              ],
            },
            {
              'chart': 'most-played',
              'data': [
                {
                  'id': 'pl.chart2',
                  'type': 'playlists',
                  'attributes': {
                    'name': '热门歌单2',
                    'curatorName': 'Apple Music',
                  },
                },
              ],
            },
          ],
          'albums': [
            {
              'chart': 'most-played',
              'data': [
                {
                  'id': '123',
                  'type': 'albums',
                  'attributes': {'name': '热门专辑', 'artistName': '歌手'},
                },
              ],
            },
          ],
          'songs': [
            {'chart': 'most-played', 'data': []},
          ],
        },
      };
    });
    final groups = await catalog.charts(
      types: {'playlists', 'albums'},
      limit: 30,
    );
    expect(groups.keys, unorderedEquals(['playlists', 'albums']));
    expect(groups['playlists']!.map((s) => s.id), ['pl.chart', 'pl.chart2']);
    expect(groups['playlists']!.first.coverUrl, isNotNull);
    expect(groups['albums']!.single.id, '123');
  });

  test('charts do not depend on the selected Apple Music playback service', () async {
    final catalog = _catalog((request) {
      expect(request.uri.path, '/v1/catalog/cn/charts');
      return {
        'results': {
          'playlists': [
            {
              'chart': 'most-played',
              'data': [
                {
                  'id': 'pl.chart',
                  'type': 'playlists',
                  'attributes': {
                    'name': '热门歌单',
                    'curatorName': 'Apple Music',
                  },
                },
              ],
            },
          ],
        },
      };
    });
    for (final service in AppleMusicService.values) {
      final api = MusicApi(
        appleMusic: catalog,
        appleMusicService: Future.value(service),
      );
      final charts = await api.appleMusicCharts();
      expect(charts['playlists']?.single.id, 'pl.chart');
    }
  });

  test('charts still accepts the legacy single-chart map shape', () async {
    final catalog = _catalog((request) {
      expect(request.uri.path, '/v1/catalog/cn/charts');
      return {
        'results': {
          'playlists': {
            'chart': 'most-played',
            'data': [
              {
                'id': 'pl.legacy',
                'type': 'playlists',
                'attributes': {
                  'name': '旧格式歌单',
                  'curatorName': 'Apple Music',
                },
              },
            ],
          },
        },
      };
    });
    final groups = await catalog.charts(types: const {'playlists'});
    expect(groups['playlists']?.single.id, 'pl.legacy');
  });

  test('featured playlists merge four storefronts, interleave and dedupe', () async {
    final paths = <String>[];
    final catalog = _catalog((request) {
      paths.add(request.uri.path);
      final storefront = request.uri.pathSegments[2];
      return _chartsPlaylistsReply(
        {
          'cn': ['pl.cn1', 'pl.shared', 'pl.cn2'],
          'us': ['pl.us1', 'pl.shared', 'pl.us2'],
          'jp': ['pl.jp1'],
          'kr': <String>[],
        }[storefront]!,
      );
    });
    final page1 = await catalog.featuredPlaylists(page: 1, limit: 3);
    expect(
      page1.map((s) => s.id),
      ['pl.cn1', 'pl.us1', 'pl.jp1'],
    );
    final page2 = await catalog.featuredPlaylists(page: 2, limit: 3);
    expect(
      page2.map((s) => s.id),
      ['pl.shared', 'pl.cn2', 'pl.us2'],
    );
    expect(await catalog.featuredPlaylists(page: 3, limit: 3), isEmpty);
    expect(
      paths.where((p) => p.endsWith('/charts')).toSet(),
      {
        '/v1/catalog/cn/charts',
        '/v1/catalog/us/charts',
        '/v1/catalog/jp/charts',
        '/v1/catalog/kr/charts',
      },
    );
  });

  test('featured playlists survive a failing storefront', () async {
    final catalog = _catalog((request) {
      if (request.uri.path == '/v1/catalog/kr/charts') {
        throw StateError('kr down');
      }
      final storefront = request.uri.pathSegments[2];
      return _chartsPlaylistsReply(
        {
          'cn': ['pl.cn1'],
          'us': ['pl.us1'],
          'jp': ['pl.jp1'],
        }[storefront]!,
      );
    });
    final items = await catalog.featuredPlaylists(page: 1, limit: 30);
    expect(
      items.map((s) => s.id),
      ['pl.cn1', 'pl.us1', 'pl.jp1'],
    );
  });

  test('tag keyword searches playlists and paginates by offset', () async {
    final queries = <Map<String, String>>[];
    final catalog = _catalog((request) {
      expect(request.uri.path, '/v1/catalog/cn/search');
      queries.add(Map<String, String>.from(request.uri.queryParameters));
      final offset = int.parse(request.uri.queryParameters['offset'] ?? '0');
      return {
        'results': {
          'playlists': {
            'next': '/v1/catalog/cn/search?offset=${offset + 2}',
            'data': [
              for (var i = 0; i < 2; i++)
                {
                  'id': 'pl.tag${offset + i}',
                  'type': 'playlists',
                  'attributes': {
                    'name': '标签歌单 ${offset + i}',
                    'curatorName': 'Apple Music',
                  },
                },
            ],
          },
        },
      };
    });
    final page1 = await catalog.searchPlaylists('流行', page: 1, limit: 2);
    expect(page1.map((s) => s.id), ['pl.tag0', 'pl.tag1']);
    final page2 = await catalog.searchPlaylists('流行', page: 2, limit: 2);
    expect(page2.map((s) => s.id), ['pl.tag2', 'pl.tag3']);
    expect(queries, [
      {
        'term': '流行',
        'types': 'playlists',
        'limit': '2',
        'offset': '0',
      },
      {
        'term': '流行',
        'types': 'playlists',
        'limit': '2',
        'offset': '2',
      },
    ]);
  });

  test('AM featured playlists route a keyword tag to search, not charts', () async {
    final paths = <String>[];
    final catalog = _catalog((request) {
      paths.add(request.uri.path);
      if (request.uri.path.endsWith('/search')) {
        expect(request.uri.queryParameters['term'], '流行');
        expect(request.uri.queryParameters['types'], 'playlists');
        return {
          'results': {
            'playlists': {
              'data': [
                {
                  'id': 'pl.tagged',
                  'type': 'playlists',
                  'attributes': {
                    'name': '标签歌单',
                    'curatorName': 'Apple Music',
                  },
                },
              ],
            },
          },
        };
      }
      return _chartsPlaylistsReply(['pl.cn1']);
    });
    final api = MusicApi(appleMusic: catalog);
    final tagged = await api.featuredPlaylists(
      source: MusicSource.am,
      page: 1,
      limit: 30,
      tagId: 'am_tag_liuxing',
    );
    expect(tagged.map((s) => s.id), ['pl.tagged']);
    expect(paths, ['/v1/catalog/cn/search']);
    paths.clear();
    final unfiltered = await api.featuredPlaylists(
      source: MusicSource.am,
      page: 1,
      limit: 30,
    );
    expect(unfiltered.map((s) => s.id), ['pl.cn1']);
    expect(paths.every((p) => p.endsWith('/charts')), isTrue);
  });

  test('audio trait variants keep lossless and hi-res qualities', () async {
    final catalog = _catalog((request) {
      return {
        'results': {
          'songs': {
            'data': [
              _song('1', traits: ['LOSSLESS', 'lossy-stereo']),
              _song('2', traits: ['high-resolution-lossless']),
              _song('3', traits: ['lossy-stereo', 'atmos']),
            ],
          },
        },
      };
    });
    final result = await catalog.searchSongs('测试', 1, 10);
    expect(result.songs.map((song) => song.id), [
      'am_1',
      'am_2',
      'am_3',
    ]);
    expect(result.songs[0].sortedQualities.map((q) => q.type), [
      Quality.flac,
      Quality.k320,
    ]);
    expect(result.songs[1].sortedQualities.map((q) => q.type), [
      Quality.hires,
      Quality.flac,
      Quality.k320,
    ]);
    expect(result.songs[2].sortedQualities.map((q) => q.type), [
      Quality.k320,
    ]);
  });

  test(
    'public playlist detail follows the cursor and preserves repeated songs',
    () async {
      const resource = '/v1/catalog/cn/playlists/pl.example';
      final catalog = _catalog((request) {
        if (request.uri.path == resource) {
          return {
            'data': [
              {
                'id': 'pl.example',
                'attributes': {'name': '公开歌单', 'curatorName': 'Apple Music'},
              },
            ],
          };
        }
        expect(request.uri.path, '$resource/tracks');
        return request.uri.queryParameters.containsKey('offset')
            ? {
                'data': [_song('1'), _song('2')],
              }
            : {
                'data': [_song('1')],
                'next': '$resource/tracks?offset=1',
              };
      });

      final detail = await catalog.detail(
        'pl.example',
        kind: OnlineCollectionKind.playlist,
      );
      expect(detail.id, 'pl.example');
      expect(detail.tracks.map((track) => track.meta.songId), ['1', '1', '2']);
    },
  );

  test(
    'authentication failures never expose card, response or Dio request',
    () async {
      final catalog = _ikun((_) => {'code': 403, 'message': 'invalid $_card'});
      try {
        await catalog.getMedia(_card, _songInfo, Quality.k320);
        fail('should throw');
      } on AppleMusicException catch (error) {
        expect(error.message, contains('卡密'));
        expect(error.toString(), isNot(contains(_card)));
      }
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              handler.reject(
                DioException(
                  requestOptions: request,
                  message: _card,
                  response: Response(
                    requestOptions: request,
                    statusCode: 403,
                    data: {'message': _card},
                  ),
                ),
              );
            },
          ),
        );
      await expectLater(
        IkunAppleMusicClient(dio).validateCard(_card),
        throwsA(
          isA<AppleMusicException>().having(
            (error) => error.toString().contains(_card),
            'redacted',
            isFalse,
          ),
        ),
      );
    },
  );

  test(
    'lyrics from the backend retain word timings for the existing parser',
    () async {
      final music = buildMusicInfo(
        name: '歌曲',
        singer: '歌手',
        source: MusicSource.am,
        songId: '123',
        qualitys: const [],
      );
      final catalog = _ikun(
        (_) => {
          'code': 200,
          'data': {
            'lyric': '[00:01.000]你好',
            'trans': '[00:01.000]Hello',
            'chase': '[00:01.000]<00:01.000>你<00:01.500>好<00:02.000>',
            'chroma': '[00:01.000]<00:01.000>ni <00:01.500>hao<00:02.000>',
          },
        },
      );
      final lyric = await catalog.getLyric(_card, music);
      expect(lyric.tlyric, contains('Hello'));
      expect(KaraokeLyricsParser.parse(lyric).lines.single.text, '你好');
      expect(KaraokeLyricsParser.parse(lyric).lines.single.words, hasLength(2));
      expect(
        KaraokeLyricsParser.parse(lyric).lines.single.words.first.startMs,
        1000,
      );
      expect(
        KaraokeLyricsParser.parse(lyric).lines.single.words.last.endMs,
        2000,
      );
    },
  );

  test(
    'playback uses apple platform, the selected quality and both endpoints',
    () async {
      final music = buildMusicInfo(
        name: '歌曲',
        singer: '歌手',
        source: MusicSource.am,
        songId: '123',
        qualitys: const [],
      );
      final catalog = _ikun((request) {
        expect(request.uri.path, '/app/getUrl');
        expect(request.data, {
          'platform': 'apple',
          'musicId': '123',
          'quality': 'flac',
          'authst': _card,
        });
        return {
          'code': 200,
          'kind': 'apple-hls',
          'url': 'https://audio.example.com/track.m3u8',
          'adamId': '123',
        };
      });
      final media = await catalog.getMedia(_card, music, Quality.flac);
      expect(media.keyEndpoint, '/music/key');
      expect(media.adamId, '123');
    },
  );

  test(
    'Ceru requires its service authorization for playback and lyrics',
    () async {
      final client = CeruAppleMusicClient(
        _fixtureDio((request) {
          expect(request.uri.host, 'source.shiqianjiang.cn');
          expect(request.headers['X-Api-Key'], _card);
          expect(request.followRedirects, isFalse);
          if (request.uri.path == '/api/music/url') {
            expect(request.method, 'GET');
            expect(request.uri.queryParameters['source'], 'am');
            expect(request.uri.queryParameters['quality'], 'flac');
            return {
              'code': 200,
              'data': {
                'hls_playlist_url': 'https://audio.example.com/master.m3u8',
                'adam_id': 123,
                'codec': 'alac',
              },
            };
          }
          expect(request.uri.path, '/api/music/lyric');
          expect(request.method, 'POST');
          expect(request.data, {'source': 'am', 'musicId': '123'});
          return {
            'code': 200,
            'data': {
              'lyric':
                  '<tt xmlns="http://www.w3.org/ns/ttml"><body><div>'
                  '<p begin="0:01.000"><span begin="1s" end="1.5s">Hello</span> '
                  '<span begin="1.5s" end="2s">world</span></p></div></body></tt>',
            },
          };
        }),
      );
      final media = await client.getMedia(_card, _songInfo, Quality.flac);
      expect(media.url, endsWith('/master.m3u8'));
      expect(media.keyEndpoint, 'https://source.shiqianjiang.cn/api/music/key');
      expect(media.adamId, '123');
      expect(media.codec, 'alac');

      final lyric = await client.getLyric(_card, _songInfo);
      expect(lyric.lyric, '[00:01.000]Hello world');
      final parsed = KaraokeLyricsParser.parse(lyric);
      expect(parsed.lines.single.words.map((word) => word.startMs), [
        1000,
        1500,
      ]);
    },
  );

  test(
    'Ceru validates against its protected route and rejects a foreign template host',
    () async {
      final client = CeruAppleMusicClient(
        _fixtureDio((request) {
          expect(request.uri.path, '/api/music/url');
          expect(request.uri.queryParameters['songId'], '535824738');
          expect(request.headers['X-Api-Key'], _card);
          return {
            'code': 200,
            'url': 'https://audio.example.com/master.m3u8',
            'keyEndpoint': 'https://c.wwwweb.top/music/key',
          };
        }),
      );
      await expectLater(
        client.validateCard(_card),
        throwsA(isA<AppleMusicException>()),
      );
    },
  );
}

final _songInfo = buildMusicInfo(
  name: '歌曲',
  singer: '歌手',
  source: MusicSource.am,
  songId: '123',
  qualitys: const [],
);

String _jwtPart(Map<String, String> values) =>
    base64Url.encode(utf8.encode(jsonEncode(values))).replaceAll('=', '');

final _webToken =
    '${_jwtPart({'alg': 'ES256'})}.${_jwtPart({'iss': 'AMPWebPlay'})}.fixture';

Map<String, Object> _song(
  String id, {
  List<String> traits = const ['lossless', 'lossy-stereo'],
}) => {
  'id': id,
  'type': 'songs',
  'attributes': {
    'name': '歌曲',
    'artistName': '歌手',
    'albumName': '专辑',
    'durationInMillis': 297000,
    'audioTraits': traits,
  },
};

Map<String, Object?> _chartsPlaylistsReply(List<String> ids) => {
  'results': {
    'playlists': [
      {
        'chart': 'most-played',
        'data': [
          for (final id in ids)
            {
              'id': id,
              'type': 'playlists',
              'attributes': {
                'name': '歌单 $id',
                'curatorName': 'Apple Music',
              },
            },
        ],
      },
    ],
  },
};

AppleMusicCatalog _catalog(
  Map<String, Object?> Function(RequestOptions) reply,
) => AppleMusicCatalog(_fixtureDio(reply));

IkunAppleMusicClient _ikun(
  Map<String, Object?> Function(RequestOptions) reply,
) => IkunAppleMusicClient(_fixtureDio(reply));

Dio _fixtureDio(Map<String, Object?> Function(RequestOptions) reply) => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) {
        final Object data = switch (request.uri.path) {
          '/cn/browse' => '<script src="/assets/index.fixture.js"></script>',
          '/assets/index.fixture.js' => _webToken,
          _ => jsonDecode(jsonEncode(reply(request))) as Map<String, dynamic>,
        };
        handler.resolve(
          Response(requestOptions: request, statusCode: 200, data: data),
        );
      },
    ),
  );
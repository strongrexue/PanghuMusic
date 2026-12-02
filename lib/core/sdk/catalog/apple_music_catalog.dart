import 'dart:convert';

import 'package:dio/dio.dart';

import '../../models/apple_music_service.dart';
import '../../models/catalog_result.dart';
import '../../models/enums.dart';
import '../../models/music_info.dart';
import '../../models/online_collection_kind.dart';
import '../../models/playlist_info.dart';
import '../../models/playlist_summary.dart';
import '../../models/search_category.dart';
import '../internal/builders.dart';
import '../internal/format.dart';

class AppleMusicCatalog {
  AppleMusicCatalog(this._dio);

  final Dio _dio;
  static const _webOrigin = 'https://music.apple.com';
  static const _catalogHost = 'amp-api.music.apple.com';
  static const _storefront = 'cn';
  static const _webUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0 Safari/537.36';
  static final _catalogId = RegExp(r'^\d+$');
  static final _playlistId = RegExp(r'^pl\.[A-Za-z0-9._-]+$');
  static final _webScript = RegExp(
    r'''<script\b[^>]*\bsrc=["'](/assets/index[^"']+\.js)["']''',
  );
  static final _jwt = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
  );

  ({String value, DateTime expiresAt})? _token;
  Future<String>? _tokenRequest;

  Future<({List<MusicInfo> songs, bool hasMore})> searchSongs(
    String keyword,
    int page,
    int limit,
  ) async {
    final group = await _search(keyword, 'songs', page, limit);
    return (
      songs: _songs(group).toList(),
      hasMore: _text(group, ['next']).isNotEmpty,
    );
  }

  Future<CatalogResult> search(
    String keyword,
    SearchCategory category,
    int page,
    int limit,
  ) async {
    final type = switch (category) {
      SearchCategory.albums => 'albums',
      SearchCategory.artists => 'artists',
      SearchCategory.playlists => 'playlists',
      _ => throw ArgumentError.value(category, 'category'),
    };
    final group = await _search(keyword, type, page, limit);
    final items = [
      for (final row in _rows(group))
        if (_summary(row, type) case final PlaylistSummary summary)
          CatalogItem(
            category: category,
            summary: summary,
            subtitle: summary.creator ?? '',
          ),
    ];
    return CatalogResult(
      items: items,
      total: items.length,
      hasMore: _text(group, ['next']).isNotEmpty,
    );
  }

  /// Apple Music 官方榜单（most-played）。可按类型取最热专辑/歌单/歌曲，
  /// 复用网页播放器的 AMPWebPlay 令牌，无需卡密。
  Future<Map<String, List<PlaylistSummary>>> charts({
    Set<String> types = const {'albums', 'playlists', 'songs'},
    int limit = 30,
  }) async {
    final selected = types.map((t) => t.toLowerCase()).toSet()
      ..removeWhere((t) => !{'albums', 'playlists', 'songs'}.contains(t));
    if (selected.isEmpty) return const {};
    final size = limit.clamp(1, 100);
    final result = await _catalogGet(
      _catalogUri('charts', {
        'types': selected.join(','),
        'limit': size.toString(),
      }),
    );
    final groups = _map(result['results']);
    return {
      for (final type in selected)
        if (_chartRows(groups[type]).isNotEmpty)
          type: [
            for (final row in _chartRows(groups[type]))
              if (_summary(row, type) case final PlaylistSummary summary)
                summary,
          ],
    };
  }

  /// 目录模式的精选歌单：官方最热歌单榜单按页取，无需卡密。
  /// cn/us/jp/kr 四个店面并行拉榜单再轮询交错、按 id 去重（cn 优先），
  /// 单店面失败只丢该店面的一份，不拖垮整个精选架。
  Future<List<PlaylistSummary>> featuredPlaylists({
    int page = 1,
    int limit = 30,
  }) async {
    final size = limit.clamp(1, 100);
    final lists = await Future.wait([
      for (final storefront in _featuredStorefronts)
        _chartsPlaylists(storefront),
    ]);
    final merged = _interleavePlaylists(lists);
    final start = (page < 1 ? 0 : page - 1) * size;
    return start >= merged.length
        ? const <PlaylistSummary>[]
        : merged.skip(start).take(size).toList();
  }

  /// 标签即关键词：歌单搜索，走 catalog search?types=playlists（cn 店面）。
  /// 与精选歌单的榜单流不同，这里按关键词分页（offset 递增，实测无重叠）。
  Future<List<PlaylistSummary>> searchPlaylists(
    String keyword, {
    int page = 1,
    int limit = 30,
  }) async {
    final result = await search(
      keyword,
      SearchCategory.playlists,
      page,
      limit,
    );
    return [for (final item in result.items) item.summary];
  }

  /// 精选歌单取榜单的店面集（与 AM 排行榜的国家集一致）。
  static const _featuredStorefronts = ['cn', 'us', 'jp', 'kr'];

  Future<List<PlaylistSummary>> _chartsPlaylists(String storefront) async {
    try {
      final result = await _catalogGet(
        _catalogUri('charts', {
          'types': 'playlists',
          'limit': '100',
        }, storefront),
      );
      final groups = _map(result['results']);
      return [
        for (final row in _chartRows(groups['playlists']))
          if (_summary(row, 'playlists') case final PlaylistSummary summary)
            summary,
      ];
    } catch (_) {
      return const <PlaylistSummary>[];
    }
  }

  /// 四个店面的榜单轮询交错、按 id 去重；cn 在先，重复的歌单保留 cn 那条。
  static List<PlaylistSummary> _interleavePlaylists(
    List<List<PlaylistSummary>> lists,
  ) {
    final seen = <String>{};
    final merged = <PlaylistSummary>[];
    var index = 0;
    var added = true;
    while (added) {
      added = false;
      for (final list in lists) {
        if (index < list.length) {
          added = true;
          final item = list[index];
          if (seen.add(item.id)) merged.add(item);
        }
      }
      index++;
    }
    return merged;
  }

  Future<PlaylistInfo> detail(
    String id, {
    required OnlineCollectionKind kind,
    int? maxTracks,
  }) async {
    final type = switch (kind) {
      OnlineCollectionKind.album => 'albums',
      OnlineCollectionKind.artist => 'artists',
      OnlineCollectionKind.playlist => 'playlists',
      OnlineCollectionKind.leaderboard => throw ArgumentError.value(
        kind,
        'kind',
      ),
    };
    if (!_validId(id, type)) {
      throw const AppleMusicException('Apple Music ID 无效');
    }
    final maximum = maxTracks == null || maxTracks <= 0
        ? 5000
        : maxTracks.clamp(1, 5000);
    final isArtist = kind == OnlineCollectionKind.artist;
    final resource = '$type/$id';
    final tracksUri = _catalogUri(
      isArtist ? '$resource/view/top-songs' : '$resource/tracks',
      {
        'limit': maximum.clamp(1, isArtist ? 25 : 100).toString(),
        'extend[songs]': 'audioTraits',
      },
    );
    final [metadata, firstPage] = await Future.wait([
      _catalogGet(_catalogUri(resource)),
      _catalogGet(tracksUri),
    ]);
    final row = _rows(metadata).firstOrNull;
    if (row == null) {
      throw const AppleMusicException('Apple Music 目录中未找到该内容');
    }
    final summary = _summary(row, type);
    final tracks = <MusicInfo>[];
    final seenSongs = <String>{};
    final visitedPages = {tracksUri};
    var trackPage = firstPage;
    for (var page = 1; page <= 50; page++) {
      final songs = _songs(trackPage);
      final fresh = kind == OnlineCollectionKind.playlist
          ? songs
          : songs.where((song) => seenSongs.add(song.id));
      tracks.addAll(fresh.take(maximum - tracks.length));
      if (tracks.length >= maximum || page == 50) break;
      final nextPath = _text(trackPage, ['next']);
      if (nextPath.isEmpty) break;
      final next = Uri.tryParse(nextPath);
      if (next == null) break;
      final nextUri = tracksUri.resolveUri(next);
      if (nextUri.scheme != tracksUri.scheme ||
          nextUri.host != tracksUri.host ||
          nextUri.port != tracksUri.port ||
          nextUri.path != tracksUri.path ||
          nextUri.userInfo.isNotEmpty ||
          !visitedPages.add(nextUri)) {
        break;
      }
      trackPage = await _catalogGet(nextUri);
    }
    final count = summary?.trackCount;
    return PlaylistInfo(
      id: id,
      name: summary?.name ?? 'Apple Music ${kind.label}',
      source: MusicSource.am,
      tracks: tracks,
      coverUrl: summary?.coverUrl,
      creator: summary?.creator,
      description: summary?.description,
      trackCount: count != null && count >= tracks.length
          ? count
          : tracks.length,
    );
  }

  Future<Map<String, dynamic>> _search(
    String keyword,
    String type,
    int page,
    int limit,
  ) async {
    final term = keyword.trim();
    if (term.isEmpty) return const {};
    final size = limit.clamp(1, 25);
    final result = await _catalogGet(
      _catalogUri('search', {
        'term': term,
        'types': type,
        'limit': size.toString(),
        'offset': ((page < 1 ? 0 : page - 1) * size).toString(),
        if (type == 'songs') 'extend[songs]': 'audioTraits',
      }),
    );
    return _map(_map(result['results'])[type]);
  }

  static Uri _catalogUri(
    String path, [
    Map<String, String>? query,
    String storefront = _storefront,
  ]) => Uri.https(_catalogHost, '/v1/catalog/$storefront/$path', query);

  Future<Map<String, dynamic>> _catalogGet(
    Uri uri, {
    bool retryAuthentication = true,
  }) async {
    final token = await _currentToken();
    try {
      final response = await _dio.getUri<Map<String, dynamic>>(
        uri,
        options: Options(
          followRedirects: false,
          headers: {
            'Authorization': 'Bearer $token',
            'Origin': _webOrigin,
            'Referer': '$_webOrigin/',
            'User-Agent': _webUserAgent,
            'Accept': 'application/json',
          },
        ),
      );
      return response.data ??
          (throw const AppleMusicException('Apple Music 目录返回了无效响应'));
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) {
        if (_token?.value == token) _token = null;
        if (retryAuthentication) {
          return _catalogGet(uri, retryAuthentication: false);
        }
        throw const AppleMusicException('Apple Music 目录授权失败，请稍后重试');
      }
      if (status == 404) {
        throw const AppleMusicException('Apple Music 目录中未找到该内容');
      }
      throw const AppleMusicException('无法访问 Apple Music 目录，请稍后重试');
    }
  }

  Future<String> _currentToken() async {
    final cached = _token;
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.value;
    }
    return _tokenRequest ??= _fetchToken().whenComplete(() {
      _tokenRequest = null;
    });
  }

  Future<String> _fetchToken() async {
    final page = await _webText('$_webOrigin/$_storefront/browse');
    final script = _webScript.firstMatch(page)?.group(1);
    if (script == null) {
      throw const AppleMusicException('无法定位 Apple Music 网页资源');
    }
    final bundle = await _webText('$_webOrigin$script');
    String? token;
    for (final match in _jwt.allMatches(bundle)) {
      final candidate = match.group(0)!;
      try {
        final payload = candidate.split('.')[1];
        final claims = _map(
          jsonDecode(
            utf8.decode(base64Url.decode(base64Url.normalize(payload))),
          ),
        );
        if (claims['iss'] == 'AMPWebPlay') {
          token = candidate;
          break;
        }
        token ??= candidate;
      } on FormatException {
        continue;
      }
    }
    if (token == null) {
      throw const AppleMusicException('无法取得 Apple Music 网页令牌');
    }
    _token = (
      value: token,
      expiresAt: DateTime.now().add(const Duration(minutes: 45)),
    );
    return token;
  }

  Future<String> _webText(String url) async {
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'User-Agent': _webUserAgent,
            'Accept': 'text/html,application/javascript,*/*',
          },
        ),
      );
      return response.data ?? '';
    } on DioException {
      throw const AppleMusicException('无法加载 Apple Music 网页，请稍后重试');
    }
  }

  static bool _validId(String id, String type) =>
      (type == 'playlists' ? _playlistId : _catalogId).hasMatch(id);

  static PlaylistSummary? _summary(Map<String, dynamic> row, String type) {
    final id = _text(row, ['id']);
    final attributes = _map(row['attributes']);
    final name = _text(attributes, ['name']);
    if (!_validId(id, type) || name.isEmpty) return null;
    return PlaylistSummary(
      id: id,
      name: name,
      source: MusicSource.am,
      coverUrl: _artwork(attributes),
      creator: _optionalText(attributes, ['curatorName', 'artistName']),
      description:
          _optionalText(_map(attributes['description']), [
            'standard',
            'short',
          ]) ??
          _optionalText(_map(attributes['editorialNotes']), [
            'standard',
            'short',
          ]),
      trackCount: attributes['trackCount'] is int
          ? attributes['trackCount'] as int
          : null,
    );
  }

  static Iterable<MusicInfo> _songs(Map<String, dynamic> result) sync* {
    for (final row in _rows(result)) {
      if (row['type'] != 'songs') continue;
      final id = _text(row, ['id']);
      final attributes = _map(row['attributes']);
      final name = _text(attributes, ['name']);
      if (!_catalogId.hasMatch(id) || name.isEmpty) continue;
      final duration = attributes['durationInMillis'];
      final traits = attributes['audioTraits'];
      final hiRes = _hasAudioTrait(traits, const {
        'hi-res-lossless',
        'high-resolution-lossless',
        'hires-lossless',
        'master',
      });
      final lossless =
          hiRes ||
          _hasAudioTrait(traits, const {
            'lossless',
            'apple-lossless',
            'lossless-stereo',
          });
      final album = Uri.tryParse(_text(attributes, ['url']));
      final albumId =
          album != null &&
              album.pathSegments.length >= 4 &&
              album.pathSegments[1] == 'album'
          ? album.pathSegments.last
          : null;
      yield buildMusicInfo(
        name: name,
        singer: _text(attributes, ['artistName']),
        source: MusicSource.am,
        songId: id,
        qualitys: [
          if (hiRes) const QualityOption(type: Quality.hires),
          if (lossless) const QualityOption(type: Quality.flac),
          const QualityOption(type: Quality.k320),
        ],
        interval: duration is num && duration.isFinite && duration >= 0
            ? formatPlayTime(duration / 1000)
            : null,
        albumId: albumId,
        albumName: _text(attributes, ['albumName']),
        picUrl: _artwork(attributes),
      );
    }
  }

  /// Apple Music 的 audioTraits 允许大小写/分隔符变体（如 Dolby Atmos 相关
  /// 标记与 lossless 并列出现），按小写并归一分隔符后匹配，避免漏判无损。
  static bool _hasAudioTrait(Object? traits, Set<String> expected) {
    if (traits is! List) return false;
    return traits.any((value) {
      if (value is! String) return false;
      final normalized = value.toLowerCase().replaceAll('_', '-').trim();
      return expected.contains(normalized);
    });
  }

  static String? _artwork(Map<String, dynamic> attributes) {
    final template = _optionalText(_map(attributes['artwork']), ['url']);
    return template?.replaceAll('{w}', '600').replaceAll('{h}', '600');
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static Iterable<Map<String, dynamic>> _rows(Map<String, dynamic> result) =>
      result['data'] is List
      ? (result['data'] as List).whereType<Map<String, dynamic>>()
      : const [];

  /// Apple 官方 charts 的 results[type] 是 Chart 对象数组；兼容旧的单 Chart Map。
  static Iterable<Map<String, dynamic>> _chartRows(Object? value) {
    if (value is List) {
      return [
        for (final chart in value)
          if (chart is Map<String, dynamic>) ..._rows(chart),
      ];
    }
    return _rows(_map(value));
  }

  static String? _optionalText(Map<String, dynamic> row, List<String> keys) {
    final text = _text(row, keys);
    return text.isEmpty ? null : text;
  }

  static String _text(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      final text = switch (value) {
        String() => value.trim(),
        num() => value.toString(),
        _ => '',
      };
      if (text.isNotEmpty) return text;
    }
    return '';
  }
}

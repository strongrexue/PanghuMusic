import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'windows_mp4.dart';
import 'windows_temari.dart';

Future<Uint8List> readExactly(Stream<List<int>> source, int length) async {
  final result = BytesBuilder(copy: false);
  var total = 0;
  await for (final chunk in source) {
    result.add(chunk);
    total += chunk.length;
    if (total >= length) break;
  }
  final bytes = result.takeBytes();
  if (bytes.length < length) return bytes;
  return Uint8List.sublistView(bytes, 0, length);
}

final class AppleSegment {
  const AppleSegment(this.uri, this.start, this.end, this.keyUri);

  final String uri;
  final int start;
  final int end;
  final String keyUri;
}

final class ApplePlaylist {
  const ApplePlaylist(this.fileUrl, this.segments, this.initializationStart, this.initializationEnd);

  final String fileUrl;
  final List<AppleSegment> segments;
  final int initializationStart;
  final int initializationEnd;
}

final class AppleFragmentSample {
  const AppleFragmentSample(this.offset, this.size, this.duration);

  final int offset;
  final int size;
  final int duration;
}

final class AppleSubsample {
  const AppleSubsample(this.clearBytes, this.protectedBytes);

  final int clearBytes;
  final int protectedBytes;
}

final class AppleFragmentInfo {
  const AppleFragmentInfo(
    this.trackId,
    this.moofStart,
    this.payloadStart,
    this.payloadSize,
    this.samples,
    this.subsamples,
  );

  final int trackId;
  final int moofStart;
  final int payloadStart;
  final int payloadSize;
  final List<AppleFragmentSample> samples;
  final List<List<AppleSubsample>> subsamples;
}

final class _MutableSample {
  _MutableSample(this.size, this.duration);

  int size;
  int duration;
}

final class _TrunInfo {
  const _TrunInfo(this.dataOffset, this.samples);

  final int dataOffset;
  final List<_MutableSample> samples;
}

final class _AppleSegmentIndex {
  const _AppleSegmentIndex(this.remoteStart, this.samples);

  final int remoteStart;
  final List<AppleFragmentSample> samples;
}

final class AppleFragmentSlot {
  const AppleFragmentSlot(this.remoteStart, this.remoteEnd, this.sampleStart, this.bytes);

  final int remoteStart;
  final int remoteEnd;
  final int sampleStart;
  final int bytes;

  /// Virtual-file offset used by header fragments; same slot as [sampleStart].
  int get virtualStart => sampleStart;
}

final class AppleTrackIndex {
  const AppleTrackIndex({
    required this.sampleSizes,
    required this.sampleDurations,
    required this.fragments,
    required this.sampleBytes,
  });

  final List<int> sampleSizes;
  final List<int> sampleDurations;
  final List<AppleFragmentSlot> fragments;
  final int sampleBytes;
}

final class AppleTrackHeader {
  AppleTrackHeader({
    required this.bytes,
    required this.totalSize,
    required this.fragments,
  }) : assert(bytes.length <= totalSize);

  final Uint8List bytes;
  final int totalSize;
  final List<AppleFragmentSlot> fragments;
}

final class AppleHttpRange {
  const AppleHttpRange(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start + 1;
}

final class PreparedAppleTrack {
  PreparedAppleTrack({
    required this.fileUrl,
    required this.playlist,
    required this.init,
    required this.header,
    required this.templates,
    required this.client,
  });

  final String fileUrl;
  final ApplePlaylist playlist;
  final AppleInitSegment init;
  final AppleTrackHeader header;
  final Map<String, WindowsTemariTemplate> templates;
  final HttpClient client;

  int get size => header.totalSize;

  void close() {
    for (final template in templates.values) {
      template.close();
    }
    templates.clear();
  }
}

final class WindowsAppleStreamSession {
  WindowsAppleStreamSession._(this._server, this._port, this._prepared, this._fetch, this._id);

  final HttpServer _server;
  final int _port;
  final PreparedAppleTrack _prepared;
  final Future<Uint8List> Function(String, int, int) _fetch;
  final String _id;
  final Map<int, List<int>> _cache = {};
  int _cacheBytes = 0;
  bool _closed = false;

  static const _cacheLimit = 24 * 1024 * 1024;

  static Future<WindowsAppleStreamSession> prepare({
    required String url,
    required String adamId,
    required String keyEndpoint,
    required String card,
    required String service,
    String? codec,
    void Function(Map<String, Object?>)? onTimings,
  }) async {
    final sw = Stopwatch()..start();
    final timings = <String, Object?>{};
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final playlistUrl = await _selectVariant(client, url, codec);
      final playlistText = await _readText(client, playlistUrl);
      timings['playlistMs'] = sw.elapsedMilliseconds;
      final playlist = _parsePlaylist(playlistUrl, playlistText);
      if (playlist.segments.length > 2000) {
        throw const WindowsAppleStreamException('HLS 分片过多');
      }
      if (playlist.initializationEnd - playlist.initializationStart > 16 * 1024 * 1024) {
        throw const WindowsAppleStreamException('HLS 初始化段过大');
      }

      Future<Uint8List> fetch(String uri, int start, int end) =>
          _fetchRange(client, uri, start, end);

      final init = parseAppleInitSegment(
        await fetch(playlist.fileUrl, playlist.initializationStart, playlist.initializationEnd - 1),
      );
      timings['initMs'] = sw.elapsedMilliseconds;
      final indexFuture = _readTrackIndex(fetch, playlist, init.trex, init.ivSize);
      final templatesFuture = _loadTemplates(
        client: client,
        keyEndpoint: keyEndpoint,
        card: card,
        service: service,
        adamId: adamId,
        playlist: playlist,
      );
      final results = await Future.wait<Object?>([indexFuture, templatesFuture]);
      timings['indexMs'] = sw.elapsedMilliseconds;
      timings['templateMs'] = sw.elapsedMilliseconds;
      final index = results[0] as AppleTrackIndex;
      final templates = results[1] as Map<String, WindowsTemariTemplate>;
      final header = buildAppleTrackHeader(init, index);
      final prepared = PreparedAppleTrack(
        fileUrl: playlist.fileUrl,
        playlist: playlist,
        init: init,
        header: header,
        templates: templates,
        client: client,
      );
      final random = Random.secure();
      final id = List<int>.generate(24, (_) => random.nextInt(256))
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final session = WindowsAppleStreamSession._(server, server.port, prepared, fetch, id);
      server.listen(session._handleRequest, onError: (Object error) {});
      onTimings?.call(Map<String, Object?>.from(timings));
      return session;
    } catch (error) {
      final exception = error is WindowsAppleStreamException
          ? error
          : WindowsAppleStreamException('Windows Apple Music 准备失败: $error');
      onTimings?.call({
        ...timings,
        'Status': 'Error',
        'Error': exception.message,
      });
      client.close(force: true);
      throw exception;
    }
  }

  String get url => 'http://127.0.0.1:$_port/$_id.m4a';

  Future<void> release() async {
    if (_closed) return;
    _closed = true;
    await _server.close(force: true);
    _cache.clear();
    _cacheBytes = 0;
    _prepared.close();
    _prepared.client.close(force: true);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      final id = request.uri.path.replaceFirst('/', '').replaceFirst(RegExp(r'\.m4a$'), '');
      if (id != _id) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        request.response.statusCode = HttpStatus.methodNotAllowed;
        await request.response.close();
        return;
      }
      final size = _prepared.size;
      if (size <= 0) {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
        return;
      }
      final rangeHeader = request.headers.value('range');
      AppleHttpRange range;
      if (rangeHeader == null) {
        range = AppleHttpRange(0, size - 1);
      } else {
        final parsed = _parseHttpRange(rangeHeader, size);
        if (parsed == null) {
          request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          request.response.headers.set('Content-Range', 'bytes */$size');
          await request.response.close();
          return;
        }
        range = parsed;
      }
      request.response.headers.set('Content-Type', 'audio/mp4');
      request.response.headers.set('Accept-Ranges', 'bytes');
      request.response.headers.set('Cache-Control', 'no-store');
      request.response.contentLength = range.length;
      if (rangeHeader != null) {
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set('Content-Range', 'bytes ${range.start}-${range.end}/$size');
      }
      if (request.method == 'HEAD') {
        await request.response.close();
        return;
      }
      await request.response.addStream(_streamRange(range));
    } catch (_) {
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  }

  Stream<List<int>> _streamRange(AppleHttpRange range) async* {
    const chunk = 256 * 1024;
    var position = range.start;
    while (position <= range.end) {
      final chunkBytes = await read(position, min(chunk, range.end - position + 1));
      if (chunkBytes.isEmpty) break;
      yield chunkBytes;
      position += chunkBytes.length;
    }
  }

  Future<Uint8List> read(int start, int length) async {
    if (_closed) throw const WindowsAppleStreamException('Apple Music 流已释放');
    if (start < 0 || length <= 0) return Uint8List(0);
    final end = min(start + length, _prepared.size);
    if (start >= end) return Uint8List(0);
    final result = Uint8List(end - start);
    var position = start;
    while (position < end) {
      final header = _prepared.header.bytes;
      if (position < header.length) {
        final count = min(header.length - position, end - position);
        result.setAll(position - start, header.sublist(position, position + count));
        position += count;
        continue;
      }
      final slotIndex = _fragmentAt(position);
      final slot = _prepared.header.fragments[slotIndex];
      final plain = await _loadFragment(slotIndex);
      final offset = position - slot.virtualStart;
      if (offset < 0 || offset >= plain.length) {
        throw const WindowsAppleStreamException('Apple Music 虚拟样本偏移无效');
      }
      final count = min(plain.length - offset, end - position);
      result.setAll(position - start, plain.sublist(offset, offset + count));
      position += count;
    }
    return result;
  }

  int _fragmentAt(int position) {
    final fragments = _prepared.header.fragments;
    var low = 0;
    var high = fragments.length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (fragments[mid].virtualStart <= position) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  Future<List<int>> _loadFragment(int index) async {
    final cached = _cache[index];
    if (cached != null) return cached;
    final slot = _prepared.header.fragments[index];
    final segment = _prepared.playlist.segments[index];
    final template = _prepared.templates[segment.keyUri];
    if (template == null) {
      throw const WindowsAppleStreamException('缺少 Temari 密钥模板');
    }
    final data = await _fetch(_prepared.fileUrl, slot.remoteStart, slot.remoteEnd);
    final moof = readMp4Box(data, 0);
    if (moof.type != 'moof') {
      throw const WindowsAppleStreamException('Apple Music 分片起点不是 moof');
    }
    final info = _parseFragment(data, moof, _prepared.init.trex, _prepared.init.ivSize, slot.remoteStart);
    final plain = _decryptSamples(data, info, template);
    if (plain.length != slot.bytes) {
      throw const WindowsAppleStreamException('Apple Music 分片解密后长度不符');
    }
    _putCache(index, plain);
    return plain;
  }

  void _putCache(int index, List<int> data) {
    final old = _cache.remove(index);
    if (old != null) _cacheBytes -= old.length;
    _cache[index] = data;
    _cacheBytes += data.length;
    while (_cacheBytes > _cacheLimit && _cache.length > 1) {
      final key = _cache.keys.first;
      final removed = _cache.remove(key)!;
      _cacheBytes -= removed.length;
    }
  }
}

Future<String> _selectVariant(HttpClient client, String url, String? codec) async {
  final uri = Uri.parse(url);
  final request = await client.getUrl(uri);
  final response = await request.close();
  if (response.statusCode != 200) {
    response.drain<void>();
    throw WindowsAppleStreamException('Apple Music 清单请求失败 (${response.statusCode})');
  }
  final text = await utf8.decoder.bind(response).join();
  final lines = text.split('\n').map((line) => line.trim()).toList();
  final variants = <({String uri, bool alac})>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!line.startsWith('#EXT-X-STREAM-INF:')) continue;
    final target = i + 1 < lines.length ? lines[i + 1] : '';
    if (target.isEmpty || target.startsWith('#')) continue;
    final match = RegExp(r'CODECS="([^"]+)"').firstMatch(line);
    final codecs = match?.group(1)?.split(',').map((c) => c.trim()) ?? const <String>[];
    variants.add((
      uri: target,
      alac: codecs.any((c) => c.toLowerCase() == 'alac'),
    ));
  }
  if (variants.isEmpty) return url;
  final wantsAlac = codec?.toLowerCase().contains('alac') ?? false;
  final selected = variants.firstWhere(
    (variant) => variant.alac == wantsAlac,
    orElse: () => variants.first,
  );
  final resolved = uri.resolve(selected.uri);
  if (resolved.scheme != 'https' || resolved.userInfo.isNotEmpty) {
    throw const WindowsAppleStreamException('Apple Music HLS 音轨地址无效');
  }
  return resolved.toString();
}

Future<String> _readText(HttpClient client, String url) async {
  final request = await client.getUrl(Uri.parse(url));
  final response = await request.close();
  if (response.statusCode != 200) {
    response.drain<void>();
    throw WindowsAppleStreamException('Apple Music HLS 读取失败 (${response.statusCode})');
  }
  return utf8.decoder.bind(response).join();
}

ApplePlaylist _parsePlaylist(String playlistUrl, String text) {
  final segments = <AppleSegment>[];
  final keyUriPattern = RegExp(r'URI="([^"]+)"');
  final keyFormatPattern = RegExp(r'KEYFORMAT="com\.apple\.streamingkeydelivery"');
  final mapRangePattern = RegExp(r'BYTERANGE="([^"]+)"');
  final base = Uri.parse(playlistUrl);
  var keyUri = '';
  int? pendingLength;
  int? pendingOffset;
  var pending = false;
  var nextOffset = 0;
  int? initStart;
  int? initLength;
  String? initUrl;
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-MAP:')) {
      final uri = keyUriPattern.firstMatch(line)?.group(1);
      final bytes = mapRangePattern.firstMatch(line)?.group(1);
      if (uri != null && bytes != null) {
        final parts = bytes.split('@');
        final length = int.tryParse(parts[0]);
        final start = parts.length > 1 ? int.tryParse(parts[1]) : 0;
        if (length == null || length <= 0 || start == null || start < 0) {
          throw const WindowsAppleStreamException('HLS 初始化段字节范围无效');
        }
        final rangeStart = start;
        final rangeEnd = start + length;
        final url = base.resolve(uri).toString();
        if ((initStart != null || initLength != null) &&
            (initStart != rangeStart || initLength != length || initUrl != url)) {
          throw const WindowsAppleStreamException('HLS 中途更换初始化段');
        }
        initStart = rangeStart;
        initLength = length;
        initUrl = url;
        if (segments.isEmpty) nextOffset = rangeEnd;
      }
    } else if (line.startsWith('#EXT-X-KEY:')) {
      final uri = keyUriPattern.firstMatch(line)?.group(1);
      if (uri != null && (keyFormatPattern.hasMatch(line) || uri.startsWith('skd://'))) {
        keyUri = uri;
      }
    } else if (line.startsWith('#EXT-X-BYTERANGE:')) {
      final parts = line.substring('#EXT-X-BYTERANGE:'.length).split('@');
      pendingLength = int.tryParse(parts[0]);
      pendingOffset = parts.length > 1 ? int.tryParse(parts[1]) : null;
      pending = true;
    } else if (line.isNotEmpty && !line.startsWith('#') && pending) {
      final length = pendingLength;
      final start = pendingOffset ?? nextOffset;
      if (length == null || length <= 0 || start < 0) {
        throw const WindowsAppleStreamException('HLS 分片字节范围无效');
      }
      final end = start + length - 1;
      segments.add(AppleSegment(base.resolve(line).toString(), start, end, keyUri));
      nextOffset = end + 1;
      pending = false;
      pendingLength = null;
      pendingOffset = null;
    }
  }
  if (segments.isEmpty) {
    throw const WindowsAppleStreamException('HLS 没有可用的字节分片');
  }
  final fileUrl = segments.first.uri;
  if (segments.any((segment) => segment.uri != fileUrl)) {
    throw const WindowsAppleStreamException('暂不支持多个独立音频文件组成的 HLS');
  }
  if (initUrl != null && initUrl != fileUrl) {
    throw const WindowsAppleStreamException('HLS 初始化段与音频分片位于不同文件');
  }
  return ApplePlaylist(
    fileUrl,
    segments,
    initStart ?? 0,
    (initStart ?? 0) + (initLength ?? segments.first.start),
  );
}

Future<Uint8List> _fetchRange(HttpClient client, String url, int start, int end) async {
  if (start < 0 || end < start) {
    throw const WindowsAppleStreamException('无效的 Apple Range');
  }
  final length = end - start + 1;
  final request = await client.getUrl(Uri.parse(url));
  request.headers.set('Range', 'bytes=$start-$end');
  final response = await request.close();
  if (response.statusCode < 200 || response.statusCode >= 300) {
    response.drain<void>();
    throw WindowsAppleStreamException('Apple Music 分片请求失败 (${response.statusCode})');
  }
  if (response.statusCode == 206) {
    final contentRange = response.headers.value('content-range') ?? '';
    final match = RegExp(r'bytes (\d+)-(\d+)/(?:\d+|\*)').firstMatch(contentRange);
    if (match == null ||
        int.tryParse(match.group(1)!) != start ||
        int.tryParse(match.group(2)!) != end) {
      response.drain<void>();
      throw const WindowsAppleStreamException('Apple Music 分片范围不符');
    }
  }
  final bytes = await readExactly(response, length);
  if (bytes.length != length) {
    throw const WindowsAppleStreamException('Apple Music 分片响应不完整');
  }
  return bytes;
}

/// Extracts the JSON payload handed to the native Temari template loader.
///
/// Mirrors Android `ApplePlaybackService.templateData()` in
/// `android/src/main/kotlin/.../AppleTrackPreparer.kt`: ikun wraps the template
/// in `{"code":200,"data":{...}}`, ceru may return either that envelope or a
/// bare `data` object. The returned string is passed to Temari untouched.
String windowsTemplatePayload(String text, {required String service}) {
  final decoded = jsonDecode(text);
  final envelope = decoded is Map ? decoded : <Object?, Object?>{};
  final code = envelope['code'];
  if (code is int && code != 200) {
    if (code == 401 || code == 403) {
      throw const WindowsAppleStreamException('卡密无效或已过期');
    }
    throw WindowsAppleStreamException('Temari 模板请求失败 (code=$code)');
  }
  final data = envelope['data'] is Map
      ? envelope['data'] as Map
      : service == 'ceru'
          ? envelope
          : null;
  if (data is! Map) {
    throw WindowsAppleStreamException('Temari 模板响应无效: $text');
  }
  // Android hands templateData() to Temari verbatim; the native loader decides
  // which keys it needs. Forward the whole object for ceru's contentKey/ctx.
  return jsonEncode(data);
}

Future<Map<String, WindowsTemariTemplate>> _loadTemplates({
  required HttpClient client,
  required String keyEndpoint,
  required String card,
  required String service,
  required String adamId,
  required ApplePlaylist playlist,
}) async {
  final endpoint = _serviceEndpoint(keyEndpoint, service);
  final templates = <String, WindowsTemariTemplate>{};
  for (final keyUri in playlist.segments.map((segment) => segment.keyUri).toSet()) {
    if (!keyUri.startsWith('skd://')) {
      throw const WindowsAppleStreamException('Apple Music 密钥地址不是 skd://');
    }
    final musicId = keyUri == 'skd://itunes.apple.com/P000000000/s1/e1' ? '0' : adamId;
    final request = await client.postUrl(endpoint);
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Api-Key', card);
    request.write(jsonEncode(<String, Object?>{
      'source': 'am',
      'musicId': musicId,
      'uri': keyUri,
    }));
    final response = await request.close();
    final text = await utf8.decoder.bind(response).join();
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const WindowsAppleStreamException('卡密无效或已过期');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw WindowsAppleStreamException('Temari 模板请求失败 (${response.statusCode})');
    }
    templates[keyUri] = WindowsTemariTemplate.fromJson(
      windowsTemplatePayload(text, service: service),
    );
  }
  return templates;
}

Uri _serviceEndpoint(String keyEndpoint, String service) {
  final allowed = service.toLowerCase() == 'ceru'
      ? 'source.shiqianjiang.cn'
      : 'c.wwwweb.top';
  final uri = Uri.parse(keyEndpoint);
  if (uri.scheme != 'https' || uri.host != allowed || uri.userInfo.isNotEmpty) {
    throw WindowsAppleStreamException('卡密服务地址无效: $keyEndpoint');
  }
  return uri;
}

Future<AppleTrackIndex> _readTrackIndex(
  Future<Uint8List> Function(String, int, int) fetch,
  ApplePlaylist playlist,
  TrexTable trex,
  int ivSize,
) async {
  const concurrency = 4;
  final results = List<_AppleSegmentIndex?>.filled(playlist.segments.length, null);
  var next = 0;
  Future<void> worker() async {
    while (true) {
      final position = next++;
      if (position >= playlist.segments.length) return;
      final segment = playlist.segments[position];
      var window = 32768;
      for (var attempt = 0; attempt <= 3; attempt++) {
        final end = segment.start + min(window - 1, segment.end - segment.start).toInt();
        final data = await fetch(playlist.fileUrl, segment.start, end);
        final info = _locateFragment(data, trex, ivSize, segment.start);
        if (info != null) {
          if (info.samples.isEmpty) {
            throw const WindowsAppleStreamException('HLS 分片没有样本');
          }
          results[position] = _AppleSegmentIndex(segment.start + info.moofStart, info.samples);
          break;
        }
        if (data.length >= segment.end - segment.start + 1 || attempt == 3) break;
        window = min(window * 4, segment.end - segment.start + 1);
      }
      if (results[position] == null) {
        throw const WindowsAppleStreamException('HLS 分片头解析失败');
      }
    }
  }

  await Future.wait(List.generate(min(concurrency, playlist.segments.length), (_) => worker()));
  final sampleSizes = <int>[];
  final sampleDurations = <int>[];
  final fragments = <AppleFragmentSlot>[];
  var sampleBytes = 0;
  for (var i = 0; i < playlist.segments.length; i++) {
    final segment = playlist.segments[i];
    final index = results[i]!;
    if (index.remoteStart < segment.start || index.remoteStart > segment.end) {
      throw const WindowsAppleStreamException('HLS 分片远端起点无效');
    }
    var bytes = 0;
    for (final sample in index.samples) {
      if (sample.size <= 0) {
        throw const WindowsAppleStreamException('HLS 分片样本大小无效');
      }
      bytes += sample.size;
      sampleSizes.add(sample.size);
      sampleDurations.add(sample.duration);
    }
    fragments.add(AppleFragmentSlot(index.remoteStart, segment.end, sampleBytes, bytes));
    sampleBytes += bytes;
  }
  return AppleTrackIndex(
    sampleSizes: sampleSizes,
    sampleDurations: sampleDurations,
    fragments: fragments,
    sampleBytes: sampleBytes,
  );
}

AppleFragmentInfo? _locateFragment(Uint8List data, TrexTable trex, int ivSize, int base) {
  var position = 0;
  while (true) {
    Mp4Box box;
    try {
      box = readMp4Box(data, position);
    } catch (_) {
      return null;
    }
    if (box.type == 'moof') {
      var at = box.end;
      while (true) {
        Mp4Box next;
        try {
          next = readMp4Box(data, at);
        } catch (_) {
          return null;
        }
        if (next.type == 'mdat') return _parseFragment(data, box, trex, ivSize, base);
        if (next.type != 'emsg' && next.type != 'prft') {
          throw WindowsAppleStreamException('HLS 分片里 moof 后面是 ${next.type}');
        }
        at = next.end;
      }
    }
    position = box.end;
  }
}

const _piffSencUuid = <int>[
  0xa2, 0x39, 0x4f, 0x52, 0x5a, 0x9b, 0x4f, 0x14,
  0xa2, 0x44, 0x6c, 0x42, 0x7c, 0x64, 0x8d, 0xf4,
];

AppleFragmentInfo _parseFragment(
  Uint8List data,
  Mp4Box moof,
  TrexTable trex,
  int ivSize,
  int base,
) {
  if (moof.type != 'moof') {
    throw const WindowsAppleStreamException('Apple Music 分片起点不是 moof');
  }
  var next = readMp4Box(data, moof.end);
  while (next.type == 'emsg' || next.type == 'prft') {
    next = readMp4Box(data, next.end);
  }
  if (next.type != 'mdat') {
    throw const WindowsAppleStreamException('moof 后缺少 mdat');
  }
  final samples = <AppleFragmentSample>[];
  final allSubsamples = <List<AppleSubsample>>[];
  var trackId = 0;
  for (final traf in mp4Children(data, moof)) {
    if (traf.type != 'traf') continue;
    final info = _parseTraf(data, traf, trex, ivSize);
    if (info.truns.isEmpty) continue;
    trackId = info.trackId;
    var sampleIndex = 0;
    for (final trun in info.truns) {
      final origin = info.baseDataOffset ?? base + moof.start;
      var offset = origin + trun.dataOffset - base;
      for (final sample in trun.samples) {
        samples.add(AppleFragmentSample(offset, sample.size, sample.duration));
        allSubsamples.add(
          sampleIndex < info.subsamples.length ? info.subsamples[sampleIndex] : const <AppleSubsample>[],
        );
        sampleIndex++;
        offset += sample.size;
      }
    }
  }
  return AppleFragmentInfo(
    trackId,
    moof.start,
    next.body,
    next.end - next.body,
    samples,
    allSubsamples,
  );
}

final class _TrafInfo {
  const _TrafInfo(this.trackId, this.baseDataOffset, this.truns, this.subsamples);

  final int trackId;
  final int? baseDataOffset;
  final List<_TrunInfo> truns;
  final List<List<AppleSubsample>> subsamples;
}

_TrafInfo _parseTraf(Uint8List data, Mp4Box traf, TrexTable trex, int ivSize) {
  var trackId = 0;
  int? baseDataOffset;
  var defaultSampleSize = 0;
  var defaultSampleDuration = 0;
  final truns = <_TrunInfo>[];
  Mp4Box? senc;
  for (final child in mp4Children(data, traf)) {
    switch (child.type) {
      case 'tfhd':
        final flags = readU32(data, child.body) & 0xffffff;
        trackId = readU32(data, child.body + 4);
        var at = child.body + 8;
        if (flags & 1 != 0) {
          baseDataOffset = readU64(data, at);
          at += 8;
        }
        if (flags & 2 != 0) at += 4;
        if (flags & 8 != 0) {
          defaultSampleDuration = readU32(data, at);
          at += 4;
        }
        if (flags & 16 != 0) defaultSampleSize = readU32(data, at);
        break;
      case 'trun':
        final flags = readU32(data, child.body) & 0xffffff;
        final count = readU32(data, child.body + 4);
        var at = child.body + 8;
        final dataOffset = flags & 1 != 0 ? readU32(data, at) : 0;
        if (flags & 1 != 0) at += 4;
        if (flags & 4 != 0) at += 4;
        final fieldBytes = [
              0x100, 0x200, 0x400, 0x800,
            ].where((flag) => flags & flag != 0).length * 4;
        if (fieldBytes == 0 || count > (child.end - at) ~/ fieldBytes) {
          throw const WindowsAppleStreamException('trun 样本数越界');
        }
        final samples = <_MutableSample>[];
        for (var i = 0; i < count; i++) {
          var duration = 0;
          var size = 0;
          if (flags & 0x100 != 0) {
            duration = readU32(data, at);
            at += 4;
          }
          if (flags & 0x200 != 0) {
            size = readU32(data, at);
            at += 4;
          }
          if (flags & 0x400 != 0) at += 4;
          if (flags & 0x800 != 0) at += 4;
          samples.add(_MutableSample(size, duration));
        }
        truns.add(_TrunInfo(dataOffset, samples));
        break;
      case 'senc':
        senc = child;
        break;
      case 'uuid':
        if (child.end - child.body >= 16 &&
            _equals(data, child.body, _piffSencUuid)) {
          senc = child;
        }
        break;
    }
  }
  if (defaultSampleSize == 0) defaultSampleSize = trex.defaultSampleSize;
  if (defaultSampleDuration == 0) defaultSampleDuration = trex.defaultSampleDuration;
  for (final trun in truns) {
    for (final sample in trun.samples) {
      if (sample.size == 0) sample.size = defaultSampleSize;
      if (sample.duration == 0) sample.duration = defaultSampleDuration;
    }
  }
  for (var i = 0; i + 1 < truns.length; i++) {
    final current = truns[i];
    if (current.samples.isEmpty || current.samples.every((s) => s.size > 0)) continue;
    final delta = truns[i + 1].dataOffset - current.dataOffset;
    if (delta < 0 || delta % current.samples.length != 0) {
      throw const WindowsAppleStreamException('trun 样本大小无法推导');
    }
    final size = delta ~/ current.samples.length;
    for (final sample in current.samples) {
      if (sample.size == 0) sample.size = size;
    }
  }
  final sampleCount = truns.fold(0, (sum, trun) => sum + trun.samples.length);
  final subsamples = senc == null
      ? List<List<AppleSubsample>>.generate(sampleCount, (_) => const <AppleSubsample>[])
      : _parseSenc(data, senc, sampleCount, ivSize);
  return _TrafInfo(trackId, baseDataOffset, truns, subsamples);
}

bool _equals(Uint8List data, int at, List<int> expected) {
  for (var i = 0; i < expected.length; i++) {
    if (data[at + i] != expected[i]) return false;
  }
  return true;
}

List<List<AppleSubsample>> _parseSenc(Uint8List data, Mp4Box box, int sampleCount, int ivSize) {
  final at = box.type == 'uuid' ? box.body + 16 : box.body;
  final flags = readU32(data, at) & 0xffffff;
  final count = readU32(data, at + 4);
  if (count != sampleCount) {
    throw const WindowsAppleStreamException('senc 与 trun 样本数不一致');
  }
  if (flags & 2 == 0) {
    return List<List<AppleSubsample>>.generate(sampleCount, (_) => const <AppleSubsample>[]);
  }
  final bytes = Uint8List.sublistView(data, at + 8, box.end);
  final candidates = <int>{ivSize, 0, 8, 16};
  for (final candidate in candidates) {
    var offset = 0;
    final result = <List<AppleSubsample>>[];
    var valid = true;
    for (var i = 0; i < sampleCount; i++) {
      if (candidate > bytes.length - offset) {
        valid = false;
        break;
      }
      offset += candidate;
      if (bytes.length - offset < 2) {
        valid = false;
        break;
      }
      final count = readU16(bytes, offset);
      offset += 2;
      if (count > (bytes.length - offset) ~/ 6) {
        valid = false;
        break;
      }
      final patterns = <AppleSubsample>[];
      for (var j = 0; j < count; j++) {
        patterns.add(AppleSubsample(readU16(bytes, offset), readU32(bytes, offset + 2)));
        offset += 6;
      }
      result.add(patterns);
    }
    if (valid && offset == bytes.length && result.length == sampleCount) return result;
  }
  throw const WindowsAppleStreamException('senc 子样本信息解析失败');
}

List<int> _decryptSamples(
  Uint8List data,
  AppleFragmentInfo info,
  WindowsTemariTemplate template,
) {
  var total = 0;
  for (final sample in info.samples) {
    if (sample.size <= 0 || sample.offset < 0 || sample.offset + sample.size > data.length) {
      throw const WindowsAppleStreamException('MP4 样本越界');
    }
    total += sample.size;
  }
  final output = Uint8List(total);
  var at = 0;
  for (var i = 0; i < info.samples.length; i++) {
    final sample = info.samples[i];
    final cipher = Uint8List.sublistView(data, sample.offset, sample.offset + sample.size);
    final patterns = i < info.subsamples.length ? info.subsamples[i] : const <AppleSubsample>[];
    if (patterns.isEmpty) {
      final plain = template.decrypt(cipher);
      if (plain.length != cipher.length) {
        throw const WindowsAppleStreamException('Temari 样本解密长度不符');
      }
      output.setAll(at, plain);
    } else {
      var cursor = 0;
      for (final pattern in patterns) {
        final clearEnd = cursor + pattern.clearBytes;
        final protectedEnd = clearEnd + pattern.protectedBytes;
        if (clearEnd < cursor || protectedEnd < clearEnd || protectedEnd > cipher.length) {
          throw const WindowsAppleStreamException('子样本范围越界');
        }
        output.setAll(at + cursor, cipher.sublist(cursor, clearEnd));
        final plain = template.decrypt(cipher.sublist(clearEnd, protectedEnd));
        if (plain.length != protectedEnd - clearEnd) {
          throw const WindowsAppleStreamException('Temari 样本解密长度不符');
        }
        output.setAll(at + clearEnd, plain);
        cursor = protectedEnd;
      }
      if (cursor < cipher.length) {
        output.setAll(at + cursor, cipher.sublist(cursor, cipher.length));
      }
    }
    at += sample.size;
  }
  return output;
}

AppleTrackHeader buildAppleTrackHeader(AppleInitSegment init, AppleTrackIndex index) {
  if (index.sampleSizes.isEmpty) {
    throw const WindowsAppleStreamException('HLS 分片没有样本');
  }
  if (index.sampleSizes.length != index.sampleDurations.length) {
    throw const WindowsAppleStreamException('样本大小与时长数量不一致');
  }
  for (final size in index.sampleSizes) {
    if (size <= 0 || size > 0xffffffff) {
      throw const WindowsAppleStreamException('样本大小无效');
    }
  }
  final sampleBytes = index.sampleSizes.fold(0, (sum, size) => sum + size);
  if (sampleBytes != index.sampleBytes) {
    throw const WindowsAppleStreamException('曲目样本字节数不一致');
  }
  var fragmentBytes = 0;
  for (final fragment in index.fragments) {
    if (fragment.sampleStart != fragmentBytes) {
      throw const WindowsAppleStreamException('分片样本偏移不连续');
    }
    fragmentBytes += fragment.bytes;
  }
  if (fragmentBytes != sampleBytes) {
    throw const WindowsAppleStreamException('分片样本字节数不一致');
  }
  final durations = List<int>.from(index.sampleDurations);
  if (durations.every((duration) => duration <= 0)) {
    throw const WindowsAppleStreamException('分片没有样本时长，AAC 也没有可用的帧长');
  }
  for (final duration in durations) {
    if (duration <= 0 || duration > 0xffffffff) {
      throw const WindowsAppleStreamException('样本时长无效');
    }
  }
  final trackDuration = durations.fold(0, (sum, duration) => sum + duration);
  final movieDuration = _scaleDuration(
    trackDuration,
    init.metadata.movieTimescale,
    init.metadata.timescale,
  );
  if (init.metadata.codec.toLowerCase().contains('alac')) {
    throw const WindowsAppleStreamException('Windows 端暂不支持 ALAC 音质，请选择 320k AAC');
  }

  final root = readMp4Box(init.moov, 0);
  final trak = _child(init.moov, root, 'trak');
  final mdia = _child(init.moov, trak, 'mdia');
  final minf = _child(init.moov, mdia, 'minf');
  final stbl = _child(init.moov, minf, 'stbl');
  final stsd = _child(init.moov, stbl, 'stsd');
  final mvhd = _child(init.moov, root, 'mvhd');
  final tkhd = _child(init.moov, trak, 'tkhd');
  final mdhd = _child(init.moov, mdia, 'mdhd');

  List<Uint8List> childrenExcept(Mp4Box parent, Set<String> skip) => mp4Children(init.moov, parent)
      .where((child) => !skip.contains(child.type))
      .map((child) => boxBytes(init.moov, child))
      .toList();
  final mdiaParts = childrenExcept(mdia, const {'mdhd', 'minf'});
  final minfParts = childrenExcept(minf, const {'stbl'});
  final stsdBytes = boxBytes(init.moov, stsd);

  Uint8List build(List<int> offsets) {
    final runs = <({int count, int duration})>[];
    for (final duration in durations) {
      final last = runs.isEmpty ? null : runs.last;
      if (last != null && last.duration == duration) {
        runs[runs.length - 1] = (count: last.count + 1, duration: duration);
      } else {
        runs.add((count: 1, duration: duration));
      }
    }
    final stts = _fullBox('stts', [
      _u32Bytes(runs.length),
      for (final run in runs) ...[_u32Bytes(run.count), _u32Bytes(run.duration)],
    ]);
    final stsz = _fullBox('stsz', [
      _u32Bytes(0),
      _u32Bytes(index.sampleSizes.length),
      for (final size in index.sampleSizes) _u32Bytes(size),
    ]);
    final stsc = _fullBox('stsc', [_u32Bytes(1), _u32Bytes(1), _u32Bytes(1), _u32Bytes(1)]);
    final stco = _fullBox('stco', [
      _u32Bytes(offsets.length),
      for (final offset in offsets) _u32Bytes(offset),
    ]);
    final stblBox = makeMp4Box('stbl', [stsdBytes, stts, stsz, stsc, stco]);
    final minfBox = makeMp4Box('minf', [...minfParts, stblBox]);
    final mdiaBox = makeMp4Box('mdia', [
      _withDuration(init.moov, mdhd, trackDuration),
      ...mdiaParts,
      minfBox,
    ]);
    final trakBox = makeMp4Box('trak', [
      _withDuration(init.moov, tkhd, movieDuration),
      mdiaBox,
    ]);
    return makeMp4Box('moov', [
      _withDuration(init.moov, mvhd, movieDuration),
      trakBox,
    ]);
  }

  final probe = build(List<int>.filled(index.sampleSizes.length, 0));
  final mdatHeader = makeMp4Box('mdat', const <Uint8List>[]);
  final base = init.ftyp.length + probe.length + mdatHeader.length;
  final totalSize = base + sampleBytes;
  if (totalSize > 0xffffffff) {
    throw const WindowsAppleStreamException('Apple Music 曲目过大，超出 32 位偏移');
  }
  writeU32(mdatHeader, 0, sampleBytes + mdatHeader.length);
  final offsets = <int>[];
  var cursor = base;
  for (final size in index.sampleSizes) {
    offsets.add(cursor);
    cursor += size;
  }
  final moov = build(offsets);
  if (moov.length != probe.length) {
    throw const WindowsAppleStreamException('合成 moov 长度不稳定');
  }
  final fragments = index.fragments
      .map(
        (slot) => AppleFragmentSlot(
          slot.remoteStart,
          slot.remoteEnd,
          base + slot.sampleStart,
          slot.bytes,
        ),
      )
      .toList();
  // Header only: ftyp + moov + mdat header. The sample area is NOT part of
  // these bytes; read() serves it from fragments via _loadFragment. Allocating
  // Uint8List(totalSize) here used to zero-fill the whole media area and made
  // every read() hit the header branch, so _loadFragment was unreachable and
  // players decoded silence (instant completion, no sound).
  final bytes = Uint8List(base);
  var at = 0;
  for (final part in <Uint8List>[init.ftyp, moov, mdatHeader]) {
    bytes.setAll(at, part);
    at += part.length;
  }
  return AppleTrackHeader(bytes: bytes, totalSize: totalSize, fragments: fragments);
}

Mp4Box _child(Uint8List data, Mp4Box parent, String type) =>
    mp4Children(data, parent).firstWhere(
      (child) => child.type == type,
      orElse: () => throw WindowsAppleStreamException('${parent.type} 里没有 $type'),
    );

Uint8List _fullBox(String type, List<Uint8List> parts) =>
    makeMp4Box(type, [Uint8List(4), ...parts]);

Uint8List _u32Bytes(int value) {
  final bytes = Uint8List(4);
  writeU32(bytes, 0, value);
  return bytes;
}

Uint8List _withDuration(Uint8List data, Mp4Box box, int duration) {
  final output = boxBytes(data, box);
  final version = data[box.body];
  final offset = switch (box.type) {
    'mvhd' || 'mdhd' => box.body + (version == 1 ? 24 : 16),
    'tkhd' => box.body + (version == 1 ? 28 : 20),
    _ => throw WindowsAppleStreamException('不支持改写 ${box.type} 的时长'),
  };
  if (version == 1) {
    for (var i = 0; i < 8; i++) {
      output[offset - box.start + i] = (duration >> (56 - i * 8)) & 0xff;
    }
  } else {
    writeU32(output, offset - box.start, duration);
  }
  return output;
}

int _scaleDuration(int duration, int movieTimescale, int timescale) {
  if (movieTimescale <= 0 || timescale <= 0) return duration;
  final numerator = duration * movieTimescale;
  final quotient = numerator ~/ timescale;
  final remainder = numerator % timescale;
  return remainder * 2 >= timescale ? quotient + 1 : quotient;
}

AppleHttpRange? _parseHttpRange(String header, int size) {
  if (size <= 0) return null;
  final match = RegExp(r'bytes=(\d*)-(\d*)').firstMatch(header.trim());
  if (match == null) return null;
  final first = match.group(1)!;
  final last = match.group(2)!;
  if (first.isEmpty) {
    final suffix = int.tryParse(last);
    if (suffix == null || suffix <= 0) return null;
    return AppleHttpRange(max(0, size - suffix), size - 1);
  }
  final start = int.tryParse(first);
  if (start == null || start < 0 || start >= size) return null;
  final end = last.isEmpty ? size - 1 : int.tryParse(last);
  if (end == null || end < start) return null;
  return AppleHttpRange(start, min(end, size - 1));
}

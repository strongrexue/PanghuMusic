import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/core/audio/windows_bass_backend.dart'
    show isLoopbackPlaybackUri, prefetchLoopbackUriToFile;
import 'package:path/path.dart' as p;

void main() {
  test('loopback playback uri matches only local http hosts', () {
    expect(isLoopbackPlaybackUri(Uri.parse('http://127.0.0.1:5001/abc.m4a')),
        isTrue);
    expect(isLoopbackPlaybackUri(Uri.parse('http://localhost:5001/abc.m4a')),
        isTrue);
    expect(
        isLoopbackPlaybackUri(Uri.parse('https://127.0.0.1:5001/abc.m4a')),
        isFalse);
    expect(isLoopbackPlaybackUri(Uri.parse('http://example.com/abc.m4a')),
        isFalse);
  });

  test('loopback URL is prefetched asynchronously into a chunked .m4a',
      () async {
    final payload = List<int>.generate(2048, (i) => i % 256);
    late final HttpServer server;
    final earlyCompleter = Completer<void>();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      request.response.headers.contentType = ContentType.parse('audio/mp4');
      request.response.add(payload.sublist(0, 1024));
      // Force a second event-loop turn: synchronous FFI would never see this.
      Timer(const Duration(milliseconds: 10), () {
        request.response.add(payload.sublist(1024));
        request.response.close();
        if (!earlyCompleter.isCompleted) earlyCompleter.complete();
      });
    });

    final dir = await Directory.systemTemp.createTemp('bass-loopback-test-');
    final uri = Uri.parse('http://127.0.0.1:${server.port}/track.m4a');
    String? path;
    try {
      // The await below must yield to the event loop and let the server reply.
      path = await prefetchLoopbackUriToFile(uri, tempDir: dir);
      final bytes = await File(path).readAsBytes();
      expect(bytes, payload);
      expect(p.extension(path), '.m4a');
      expect(earlyCompleter.isCompleted, isTrue);
    } finally {
      if (path != null && File(path).existsSync()) File(path).deleteSync();
      await server.close();
      dir.deleteSync(recursive: true);
    }
  });
}

import 'dart:io';

import 'package:flutter/services.dart';

import 'src/ffi_stream.dart';

export 'src/mp4.dart'
    show
        AppleInitSegment,
        AppleTrackMetadata,
        Mp4Box,
        boxBytes,
        findMp4Box,
        makeMp4Box,
        mp4Children,
        parseAppleInitSegment,
        readAscii,
        readMp4Box,
        readU32,
        writeU32;
export 'src/ffi_stream.dart'
    show
        AppleFragmentSlot,
        AppleTrackHeader,
        AppleTrackIndex,
        buildAppleTrackHeader,
        readExactly,
        ffiTemplatePayload;

class AppleMusicStream {
  const AppleMusicStream._();

  static const _channel = MethodChannel('cy_shine_music/apple_music_stream');
  static final Map<String, FfiAppleStreamSession> _ffiSessions = {};

  /// Windows 与 iOS 走纯 Dart FFI 实现（本地回环服务 + Temari 解密），
  /// Android 走原生 MethodChannel（Kotlin 实现）。其他平台无实现。
  static bool get _useFfi => Platform.isWindows || Platform.isIOS;

  static Future<String> prepare({
    required String id,
    required String url,
    required String adamId,
    required String keyEndpoint,
    required String card,
    String service = 'ikun',
    String? codec,
    void Function(Map<Object?, Object?>)? onTimings,
  }) async {
    if (_useFfi) {
      final session = await FfiAppleStreamSession.prepare(
        url: url,
        adamId: adamId,
        keyEndpoint: keyEndpoint,
        card: card,
        service: service,
        codec: codec,
        onTimings: (timings) => onTimings?.call(timings),
      );
      _ffiSessions[id] = session;
      return session.url;
    }
    try {
      final result = await _channel.invokeMethod<Object>('prepare', {
        'id': id,
        'url': url,
        'adamId': adamId,
        'keyEndpoint': keyEndpoint,
        'card': card,
        'service': service,
        'codec': codec,
      });
      final address = result is Map ? result['url'] : result;
      if (result case {'timings': final Map<Object?, Object?> timings}) {
        onTimings?.call(timings);
      }
      if (address is! String || address.isEmpty) {
        throw PlatformException(
          code: 'APPLE_STREAM',
          message: 'Apple Music 音频准备失败',
        );
      }
      return address;
    } on PlatformException catch (error) {
      if (error.details case final Map<Object?, Object?> timings) {
        onTimings?.call(timings);
      }
      rethrow;
    }
  }

  static Future<void> release(String id) async {
    if (_useFfi) {
      final session = _ffiSessions.remove(id);
      await session?.release();
      return;
    }
    await _channel.invokeMethod<void>('release', {'id': id});
  }
}

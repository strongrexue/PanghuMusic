import 'dart:async';

import 'dart:convert';

import 'package:apple_music_stream/apple_music_stream.dart'
    show readExactly, ffiTemplatePayload;
import 'package:apple_music_stream/src/ffi_temari.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FFI Apple fragment reader does not listen twice', () async {
    final controller = StreamController<List<int>>();
    Future<void>.microtask(() async {
      controller.add(<int>[1, 2, 3]);
      await controller.close();
    });
    // The test controller is single-subscription; a second listen would throw
    // "Bad state: Stream has already been listened to.", matching the FFI bug.
    expect(
      await readExactly(controller.stream, 3),
      <int>[1, 2, 3],
    );
    expect(controller.isClosed, isTrue);
  });

  test('Ceru contentKey/ctx payload is forwarded to Temari verbatim', () {
    // Sanitized shape of the real Windows release response: no "template" key.
    final response = jsonEncode(<String, Object?>{
      'code': 200,
      'data': <String, Object?>{
        'adamId': '0',
        'contentKey': 'FAKE-CONTENT-KEY',
        'ctx': 'FAKE-CTX',
      },
    });
    final payload = jsonDecode(
      ffiTemplatePayload(response, service: 'ceru'),
    ) as Map<String, dynamic>;
    expect(payload, <String, dynamic>{
      'adamId': '0',
      'contentKey': 'FAKE-CONTENT-KEY',
      'ctx': 'FAKE-CTX',
    });
    expect(payload.containsKey('template'), isFalse);
  });

  test('Ikun envelope still unwraps its template field', () {
    final response = jsonEncode(<String, Object?>{
      'code': 200,
      'data': <String, Object?>{
        'template': <String, Object?>{'fake': 'template'},
      },
    });
    expect(
      jsonDecode(ffiTemplatePayload(response, service: 'ikun')),
      <String, dynamic>{
        'template': <String, dynamic>{'fake': 'template'},
      },
    );
  });

  test('Ceru bare data envelope is accepted', () {
    final response = jsonEncode(<String, Object?>{
      'contentKey': 'FAKE-CONTENT-KEY',
      'ctx': 'FAKE-CTX',
    });
    expect(
      jsonDecode(ffiTemplatePayload(response, service: 'ceru')),
      <String, dynamic>{
        'contentKey': 'FAKE-CONTENT-KEY',
        'ctx': 'FAKE-CTX',
      },
    );
  });

  test('Non-200 envelope codes still fail', () {
    final response = jsonEncode(<String, Object?>{'code': 403});
    expect(
      () => ffiTemplatePayload(response, service: 'ceru'),
      throwsA(isA<Exception>().having(
        (error) => error.toString(),
        'message',
        '卡密无效或已过期',
      )),
    );
  });

  test('FFI Temari loader reports a clear error when the native library is absent', () {
    // Runs on the Linux test host, where neither temari.dll nor the
    // Temari static library exists: the loader must fail with a message that
    // names the missing library instead of a bare DynamicLibrary error.
    // On iOS the same throw carries the build-script hint.
    expect(
      () => FfiTemariTemplate.fromJson('{"ctx":"e30=","state":"e30="}'),
      throwsA(isA<AppleStreamException>().having(
        (error) => error.message,
        'message',
        contains('Temari 原生库不可用'),
      )),
    );
  });
}

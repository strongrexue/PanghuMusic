import 'dart:async';

import 'package:apple_music_stream/apple_music_stream.dart' show readExactly;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Windows Apple fragment reader does not listen twice', () async {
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
}

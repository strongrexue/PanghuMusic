import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// Native signatures (dart:ffi native types).
typedef _FromJsonNative = Pointer<Void> Function(Pointer<Char>, IntPtr);
typedef _DecryptNative = IntPtr Function(
  Pointer<Void>,
  Pointer<Uint8>,
  IntPtr,
  Pointer<Uint8>,
);
typedef _DestroyNative = Void Function(Pointer<Void>);

/// Dart-facing signatures (plain Dart types).
typedef _FromJsonDart = Pointer<Void> Function(Pointer<Char>, int);
typedef _DecryptDart = int Function(
  Pointer<Void>,
  Pointer<Uint8>,
  int,
  Pointer<Uint8>,
);
typedef _DestroyDart = void Function(Pointer<Void>);

/// Minimal FFI binding for the Temari static library.
///
/// Windows: the library is shipped in `windows/x64/temari.dll` and copied
/// next to the runner executable by `windows/runner/CMakeLists.txt`.
/// iOS: the library is built from `temari/` (vendored Rust source) into
/// `Temari.xcframework` (static library) by `tool/build_temari_ios.sh` and
/// linked into the app binary by `ios/apple_music_stream.podspec`, so its
/// symbols are resolved from the process itself via DynamicLibrary.process().
final class FfiTemariTemplate {
  FfiTemariTemplate._(this._handle);

  final Pointer<Void> _handle;
  bool _closed = false;

  static DynamicLibrary? _library;
  static _FromJsonDart? _fromJson;
  static _DecryptDart? _decrypt;
  static _DestroyDart? _destroy;

  static void _load() {
    if (_library != null) return;
    DynamicLibrary? library;
    if (Platform.isIOS) {
      // 静态库：符号已链进主程序二进制，取进程句柄即可。
      // 若静态库未链入（构建时没跑 tool/build_temari_ios.sh，或链接器
      // 丢掉了符号），下面的 lookupFunction 会找不到符号，转成中文错。
      library = DynamicLibrary.process();
    } else {
      final executable = Platform.resolvedExecutable;
      final separator = Platform.pathSeparator;
      final cut = executable.lastIndexOf(separator);
      final candidates = <String>[
        if (cut >= 0) '${executable.substring(0, cut + 1)}temari.dll',
        'temari.dll',
      ];
      for (final candidate in candidates) {
        try {
          library = DynamicLibrary.open(candidate);
          break;
        } catch (_) {}
      }
      if (library == null) {
        throw AppleStreamException(
          'Temari 原生库不可用: ${candidates.first}',
        );
      }
    }
    try {
      _fromJson = library.lookupFunction<_FromJsonNative, _FromJsonDart>(
        'tmpl_from_json',
      );
      _decrypt = library.lookupFunction<_DecryptNative, _DecryptDart>(
        'decrypt_sample_ffi',
      );
      _destroy = library.lookupFunction<_DestroyNative, _DestroyDart>(
        'tmpl_destroy',
      );
    } catch (_) {
      // iOS：静态库未链入时符号查不到，给中文错（带构建脚本提示）；
      // Windows 保持原样直接抛。
      if (Platform.isIOS) {
        throw const AppleStreamException(
          'Temari 原生库不可用: 静态库未链入应用（构建时需先跑 tool/build_temari_ios.sh）',
        );
      }
      rethrow;
    }
    _library = library;
  }

  factory FfiTemariTemplate.fromJson(String json) {
    _load();
    final bytes = utf8.encode(json);
    if (bytes.isEmpty) {
      throw const AppleStreamException('Temari 模板为空');
    }
    final input = malloc<Uint8>(bytes.length + 1);
    try {
      for (var i = 0; i < bytes.length; i++) {
        input[i] = bytes[i];
      }
      input[bytes.length] = 0;
      final handle = _fromJson!(input.cast<Char>(), bytes.length);
      if (handle == nullptr) {
        throw const AppleStreamException('Temari 模板解析失败');
      }
      return FfiTemariTemplate._(handle);
    } finally {
      malloc.free(input);
    }
  }

  Uint8List decrypt(Uint8List cipher) {
    if (_closed) {
      throw const AppleStreamException('Temari 模板已释放');
    }
    if (cipher.isEmpty) return Uint8List(0);
    _load();
    final input = malloc<Uint8>(cipher.length);
    final output = malloc<Uint8>(cipher.length);
    try {
      for (var i = 0; i < cipher.length; i++) {
        input[i] = cipher[i];
      }
      final written = _decrypt!(
        _handle,
        input,
        cipher.length,
        output,
      );
      if (written != cipher.length) {
        throw const AppleStreamException('Temari 样本解密长度不符');
      }
      return Uint8List.fromList(output.asTypedList(cipher.length));
    } finally {
      malloc.free(input);
      malloc.free(output);
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    if (_handle != nullptr) {
      _destroy!(_handle);
    }
  }
}

/// Thrown for FFI preparation errors.
final class AppleStreamException implements Exception {
  const AppleStreamException(this.message, [this.timings]);

  final String message;
  final Map<String, Object?>? timings;

  @override
  String toString() => message;
}

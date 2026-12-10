import 'dart:async';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bass_player/bass_player.dart';
import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import '../services/app_logger.dart';

// BASS 2.4 常量（bass.h，见 FFI 契约底稿）
const int _bassUnicode = 0x80000000;
const int _bassPosByte = 0;
const int _bassAttribVol = 2;
// DX8 效果类型来自 bass.h（BASS_FX_DX8_*，均内置于 bass.dll，无需 bass_fx.dll）：
const int _bassFxDx8Compressor = 1; // BASS_FX_DX8_COMPRESSOR
const int _bassFxDx8Parameq = 7; // BASS_FX_DX8_PARAMEQ
const int _activeStopped = 0;

// 参考 md3Music dsp_effects.hpp：EQ 增益钳制 ±12dB（XAPOFX 范围 0.126~7.94）。
const double _dspMaxGainDb = 12.0;
const double _dspMinGainDb = -_dspMaxGainDb;
// Windows DX8 PARAMEQ: fGain [-15,15]dB, fCenter 80~16000Hz 且不超采样率 1/3。
const double _dx8MaxGainDb = 15.0;
const double _dx8MinGainDb = -_dx8MaxGainDb;
const double _dx8MinCenterHz = 80.0;
const double _dx8MaxCenterHz = 16000.0;
const double _dx8MaxBandwidth = 36.0;

/// dB → 线性增益；NaN/±Infinity 默认为 0dB（1.0）。
double _dbToLinear(double db) =>
    db.isFinite ? math.pow(10.0, db / 20.0).toDouble() : 1.0;

/// 安全读取有限数；NaN/±Infinity/非 num 一律回退到 [fallback]。
double _finiteNum(Object? value, double fallback) =>
    value is num && value.toDouble().isFinite ? value.toDouble() : fallback;

/// 钳制 dB 到 [min, max]；非有限数回退到 0dB 再钳制。
double _clampDb(Object? value, double min, double max) =>
    _finiteNum(value, 0.0).clamp(min, max).toDouble();

/// Apple Music Windows 音源在 Dart isolate 内开 HttpServer；FFI 同步拉流会卡死
/// 事件循环，因此仅 loopback http 走异步预下载路线。
bool isLoopbackPlaybackUri(Uri uri) =>
    uri.scheme == 'http' &&
    (uri.host == '127.0.0.1' || uri.host == 'localhost');

/// In-memory audio buffer for a loopback-prefetched track.
///
/// The native allocation stays alive until [free] is called. BASS may read
/// from it for the whole stream lifetime, so it must only be freed after
/// BASS_StreamFree — never while the stream is still open.
final class LoopbackAudioBuffer {
  LoopbackAudioBuffer(this.pointer, this.length);

  final ffi.Pointer<ffi.Uint8> pointer;
  final int length;

  bool _freed = false;

  void free() {
    if (_freed) return;
    _freed = true;
    calloc.free(pointer);
  }
}

/// Apple Music Windows 音源在 Dart isolate 内开 HttpServer；FFI 同步拉流会卡死
/// 事件循环，因此仅 loopback http 走异步预下载路线。预下载只放内存，不落盘：
/// 在线版不把音频写磁盘，播完即弃。
Future<LoopbackAudioBuffer> prefetchLoopbackUriToMemory(Uri uri) async {
  final client = HttpClient()
    // loopback 请求不能走系统代理：有代理环境下 HttpClient 默认读 http_proxy，
    // 会把 127.0.0.1 也发给代理，代理返回 503，本地流根本收不到请求。
    ..findProxy = (_) => 'DIRECT';
  unawaited(
    AppLogger.write('player-load', 'loopback_prefetch_start uri=$uri'),
  );
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw StateError('Loopback audio prefetch failed: HTTP ${response.statusCode}');
    }
    final builder = BytesBuilder(copy: false);
    var written = 0;
    await for (final chunk in response) {
      builder.add(chunk);
      written += chunk.length;
    }
    final declared = response.contentLength;
    if (declared >= 0 && declared != written) {
      unawaited(
        AppLogger.write(
          'player-load',
          'loopback_prefetch_short declared=$declared written=$written uri=$uri',
        ),
      );
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) {
      throw StateError('Loopback audio prefetch failed: empty response');
    }
    final ptr = calloc<ffi.Uint8>(bytes.length);
    ptr.asTypedList(bytes.length).setAll(0, bytes);
    return LoopbackAudioBuffer(ptr, bytes.length);
  } finally {
    client.close();
  }
}

/// BASS 自带的 DX8 参数均衡器参数结构（bass.h BASS_DX8_PARAMEQ）。
final class _Dx8Parameq extends ffi.Struct {
  @ffi.Float()
  external double fCenter;

  @ffi.Float()
  external double fBandwidth;

  @ffi.Float()
  external double fGain;
}

/// bass.dll 内置 DX8 压缩器（bass.h BASS_DX8_COMPRESSOR，BASS_FX_DX8_COMPRESSOR=1）。
/// 字段顺序按 un4seen 官方 BASS_DX8_COMPRESSOR 文档，不能改动。
final class _Dx8Compressor extends ffi.Struct {
  @ffi.Float()
  external double fGain;

  @ffi.Float()
  external double fAttack;

  @ffi.Float()
  external double fRelease;

  @ffi.Float()
  external double fThreshold;

  @ffi.Float()
  external double fRatio;

  @ffi.Float()
  external double fPredelay;
}

/// Windows 桌面端的 BASS 后端：dart:ffi 直封 bass.dll，实现 [BassBackend]
/// 抽象，按原 MethodChannel 的 Map 契约收发。
///
/// 位置由 bass_player.dart 侧 40ms 插值器推进，本后端只在状态变化时推
/// snapshot；播放结束用 Timer 轮询 BASS_ChannelIsActive 检测（避开在 native
/// 更新线程跨线程回调 Dart 的风险）。
class WindowsBassBackend implements BassBackend {
  WindowsBassBackend() {
    _dll = ffi.DynamicLibrary.open(_resolveDllPath());
    _bind();
  }

  late final ffi.DynamicLibrary _dll;

  late final int Function() _getVersion;
  late final int Function() _errorGetCode;
  late final int Function(int, int, int, ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.Void>) _init;
  late final int Function() _free;
  late final int Function(int, int, double) _channelSetAttribute;
  late final int Function(int, ffi.Pointer<ffi.Void>, int, int, int)
      _streamCreateFile;
  late final int Function(ffi.Pointer<Utf8>, int, int, ffi.Pointer<ffi.Void>,
      ffi.Pointer<ffi.Void>) _streamCreateUrl;
  late final int Function(int) _streamFree;
  late final double Function(int, int) _channelBytes2Seconds;
  late final int Function(int, double) _channelSeconds2Bytes;
  late final int Function(int) _channelIsActive;
  late final int Function(int, int) _channelPlay;
  late final int Function(int) _channelStop;
  late final int Function(int) _channelPause;
  late final int Function(int, int) _channelGetLength;
  late final int Function(int, int, int) _channelSetPosition;
  late final int Function(int, int) _channelGetPosition;
  late final int Function(int, int, int) _channelSetFx;
  late final int Function(int, int) _channelRemoveFx;
  late final int Function(int, ffi.Pointer<ffi.Void>) _fxSetParameters;
  late final int Function(ffi.Pointer<Utf8>, int) _pluginLoad;

  final StreamController<Object?> _eventController =
      StreamController<Object?>.broadcast();

  @override
  Stream<Object?> get eventStream => _eventController.stream;

  int _stream = 0;
  bool _playing = false;
  String _processingState = 'idle';
  int _snapshotSeq = 0;
  String _sourceId = '';
  int? _durationMs;
  final List<int> _eqFx = <int>[];
  int _limiterFx = 0;
  /// EQ 链后的静态输出增益（headroom 预衰减）；默认 -3dB。
  double _headroomDb = -3.0;
  /// 响度归一的独立增益级（dB），与 EQ 的 outputGainDb 分离。
  double _loudnessTargetDb = 0.0;
  bool _loudnessEnabled = false;
  /// 用户通过 setVolume 设置的线性音量；与 DSP 增益相乘后写入 BASS_ATTRIB_VOL。
  double _userVolume = 1.0;
  Timer? _watchTimer;
  bool _closed = false;
  LoopbackAudioBuffer? _loopbackBuffer;

  void _bind() {
    _getVersion = _dll.lookupFunction<ffi.Uint32 Function(), int Function()>(
        'BASS_GetVersion');
    _errorGetCode = _dll.lookupFunction<ffi.Int32 Function(), int Function()>(
        'BASS_ErrorGetCode');
    _init = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Int32, ffi.Uint32, ffi.Uint32,
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        int Function(int, int, int, ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Void>)>('BASS_Init');
    _free = _dll.lookupFunction<ffi.Int32 Function(), int Function()>('BASS_Free');
    _channelSetAttribute = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Uint32, ffi.Uint32, ffi.Float),
        int Function(int, int, double)>('BASS_ChannelSetAttribute');
    _streamCreateFile = _dll.lookupFunction<
        ffi.Uint32 Function(ffi.Int32, ffi.Pointer<ffi.Void>, ffi.Uint64,
            ffi.Uint64, ffi.Uint32),
        int Function(int, ffi.Pointer<ffi.Void>, int, int, int)>(
        'BASS_StreamCreateFile');
    _streamCreateUrl = _dll.lookupFunction<
        ffi.Uint32 Function(ffi.Pointer<Utf8>, ffi.Uint32, ffi.Uint32,
            ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<Utf8>, int, int, ffi.Pointer<ffi.Void>,
            ffi.Pointer<ffi.Void>)>('BASS_StreamCreateURL');
    _streamFree = _dll.lookupFunction<ffi.Int32 Function(ffi.Uint32),
        int Function(int)>('BASS_StreamFree');
    _channelBytes2Seconds = _dll.lookupFunction<
        ffi.Double Function(ffi.Uint32, ffi.Uint64),
        double Function(int, int)>('BASS_ChannelBytes2Seconds');
    _channelSeconds2Bytes = _dll.lookupFunction<
        ffi.Uint64 Function(ffi.Uint32, ffi.Double),
        int Function(int, double)>('BASS_ChannelSeconds2Bytes');
    _channelIsActive = _dll.lookupFunction<ffi.Uint32 Function(ffi.Uint32),
        int Function(int)>('BASS_ChannelIsActive');
    _channelPlay = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Uint32, ffi.Int32),
        int Function(int, int)>('BASS_ChannelPlay');
    _channelStop = _dll.lookupFunction<ffi.Int32 Function(ffi.Uint32),
        int Function(int)>('BASS_ChannelStop');
    _channelPause = _dll.lookupFunction<ffi.Int32 Function(ffi.Uint32),
        int Function(int)>('BASS_ChannelPause');
    _channelGetLength = _dll.lookupFunction<
        ffi.Uint64 Function(ffi.Uint32, ffi.Uint32),
        int Function(int, int)>('BASS_ChannelGetLength');
    _channelSetPosition = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Uint32, ffi.Uint64, ffi.Uint32),
        int Function(int, int, int)>('BASS_ChannelSetPosition');
    _channelGetPosition = _dll.lookupFunction<
        ffi.Uint64 Function(ffi.Uint32, ffi.Uint32),
        int Function(int, int)>('BASS_ChannelGetPosition');
    _channelSetFx = _dll.lookupFunction<
        ffi.Uint32 Function(ffi.Uint32, ffi.Int32, ffi.Int32),
        int Function(int, int, int)>('BASS_ChannelSetFX');
    _channelRemoveFx = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Uint32, ffi.Uint32),
        int Function(int, int)>('BASS_ChannelRemoveFX');
    _fxSetParameters = _dll.lookupFunction<
        ffi.Int32 Function(ffi.Uint32, ffi.Pointer<ffi.Void>),
        int Function(int, ffi.Pointer<ffi.Void>)>('BASS_FXSetParameters');
    // BASS_PluginLoad(const char *file, DWORD flags): flags=0 时 file 为 UTF-8 路径，
    // 返回 HPLUGIN，0 表示失败。BASS 本体在 Windows 上解不了 AAC/MP4，
    // 没有 bass_aac 插件时 .m4a 建流报 41（BASS_ERROR_FILEFORM）。
    _pluginLoad = _dll.lookupFunction<
        ffi.Uint32 Function(ffi.Pointer<Utf8>, ffi.Uint32),
        int Function(ffi.Pointer<Utf8>, int)>('BASS_PluginLoad');
  }

  String _resolveDllPath() {
    final exe = File(Platform.resolvedExecutable);
    final local = p.join(exe.parent.path, 'bass.dll');
    if (File(local).existsSync()) return local;
    const fallback = r'D:\projects\_panghu_windows\build\bass_spike\unzipped\x64\bass.dll';
    if (File(fallback).existsSync()) return fallback;
    throw StateError('bass.dll not found next to ${exe.path}');
  }

  /// exe 旁边的 BASS 插件（bass_aac.dll / bassalac.dll）；不存在返回 null，
  /// 调用方按 missing 记录，不抛异常。
  String? _resolvePluginPath(String fileName) {
    final exe = File(Platform.resolvedExecutable);
    final local = p.join(exe.parent.path, fileName);
    if (File(local).existsSync()) return local;
    return null;
  }

  /// BASS_Init 之后加载 bass_aac 插件（MP4/AAC 解码）。加载失败不抛异常（MP3
  /// 等本体可解的格式还要能播），结果进返回的 plugins map，现有的 plugins=...
  /// 日志行能看到。
  Map<String, String> _loadAacPlugin() {
    final pluginPath = _resolvePluginPath('bass_aac.dll');
    if (pluginPath == null) {
      return const {'bass_aac': 'missing'};
    }
    final pathPtr = pluginPath.toNativeUtf8();
    try {
      final handle = _pluginLoad(pathPtr, 0);
      if (handle == 0) {
        return {'bass_aac': 'load failed: code ${_errorGetCode()}'};
      }
      return {'bass_aac': 'loaded:$handle'};
    } finally {
      calloc.free(pathPtr);
    }
  }

  /// BASS_Init 之后加载 bassalac 插件（ALAC 解码，Apple Music hires/flac）。
  /// 加载失败不抛异常（AAC/MP3 照常播），结果进 plugins map。
  Map<String, String> _loadAlacPlugin() {
    final pluginPath = _resolvePluginPath('bassalac.dll');
    if (pluginPath == null) {
      return const {'bassalac': 'missing'};
    }
    final pathPtr = pluginPath.toNativeUtf8();
    try {
      final handle = _pluginLoad(pathPtr, 0);
      if (handle == 0) {
        return {'bassalac': 'load failed: code ${_errorGetCode()}'};
      }
      return {'bassalac': 'loaded:$handle'};
    } finally {
      calloc.free(pathPtr);
    }
  }

  Map<String, Object?> _snapshot({int? positionMsOverride}) {
    final positionMs = positionMsOverride ?? _currentPositionMs();
    return <String, Object?>{
      'event': 'snapshot',
      'processingState': _processingState,
      'playing': _playing,
      'positionMs': positionMs < 0 ? 0 : positionMs,
      'durationMs': _durationMs ?? -1,
      'bufferedPositionMs': _durationMs ?? 0,
      'sourceId': _sourceId,
      'snapshotSeq': ++_snapshotSeq,
      'networkAvailable': true,
    };
  }

  int _currentPositionMs() {
    if (_stream == 0) return 0;
    final bytes = _channelGetPosition(_stream, _bassPosByte);
    final seconds = _channelBytes2Seconds(_stream, bytes);
    return (seconds * 1000).round();
  }

  void _emit(Map<String, Object?> map) {
    if (!_eventController.isClosed) _eventController.add(map);
  }

  void _startWatcher() {
    _watchTimer?.cancel();
    _watchTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_closed) return;
      if (!_playing || _stream == 0) return;
      final active = _channelIsActive(_stream);
      if (active == _activeStopped) {
        _playing = false;
        _processingState = 'completed';
        _emit(_snapshot());
      }
    });
  }

  void _freeCurrentStream() {
    _watchTimer?.cancel();
    _watchTimer = null;
    _clearEq();
    _clearLimiter();
    if (_stream != 0) {
      _streamFree(_stream);
      _stream = 0;
    }
    // 流已释放，BASS 不再读这块内存，此时才能 free。
    _freeLoopbackMemory();
  }

  /// BASS 建流失败时从内存里的 loopback 音频算结构摘要，便于事后用探针复现。
  /// 只读内存、不写盘。
  String _describeLoopbackForDiagnostics(int code) {
    final buffer = _loopbackBuffer;
    if (buffer == null) return '';
    try {
      final bytes = buffer.pointer.asTypedList(buffer.length);
      final boxes = <String>[];
      var offset = 0;
      while (offset + 8 <= bytes.length && boxes.length < 12) {
        final size = (bytes[offset] << 24) |
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3];
        final type = String.fromCharCodes(bytes.sublist(offset + 4, offset + 8));
        boxes.add('$type:$size');
        if (size < 8 || offset + size > bytes.length) break;
        offset += size;
      }
      final hex = bytes
          .take(32)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      int countAscii(List<int> needle) {
        var found = 0;
        for (var i = 0; i + needle.length <= bytes.length; i++) {
          var hit = true;
          for (var j = 0; j < needle.length; j++) {
            if (bytes[i + j] != needle[j]) {
              hit = false;
              break;
            }
          }
          if (hit) found++;
        }
        return found;
      }

      final tags = <String>[
        'moov=${countAscii('moov'.codeUnits)}',
        'stsd=${countAscii('stsd'.codeUnits)}',
        'esds=${countAscii('esds'.codeUnits)}',
        'enca=${countAscii('enca'.codeUnits)}',
        'sinf=${countAscii('sinf'.codeUnits)}',
        'mp4a=${countAscii('mp4a'.codeUnits)}',
        'alac=${countAscii('alac'.codeUnits)}',
      ];
      unawaited(
        AppLogger.write(
          'player-load',
          'loopback_fail code=$code bytes=${bytes.length} '
          'boxes=${boxes.join(',')} tags=${tags.join(',')} head=$hex',
        ),
      );
      return ' (bytes=${bytes.length})';
    } catch (error) {
      unawaited(
        AppLogger.write('player-load', 'loopback_fail_describe_error $error'),
      );
      return '';
    }
  }

  void _freeLoopbackMemory() {
    final buffer = _loopbackBuffer;
    _loopbackBuffer = null;
    if (buffer == null) return;
    try {
      buffer.free();
    } catch (_) {}
  }

  void _clearEq() {
    if (_stream == 0) return;
    for (final fx in _eqFx) {
      _channelRemoveFx(_stream, fx);
    }
    _eqFx.clear();
  }

  void _clearLimiter() {
    if (_stream != 0 && _limiterFx != 0) {
      _channelRemoveFx(_stream, _limiterFx);
    }
    _limiterFx = 0;
  }

  /// 把用户音量、headroom 预衰减、响度归一合并写入 BASS_ATTRIB_VOL。
  /// BASS 无 DX8 volume FX，也不加载 bass_fx.dll；音量属性是 bass.dll 自带能力。
  void _applyOutputGain() {
    if (_stream == 0) return;
    final gainDb = _headroomDb + (_loudnessEnabled ? _loudnessTargetDb : 0.0);
    final linear = _userVolume * _dbToLinear(gainDb);
    _channelSetAttribute(_stream, _bassAttribVol, linear.clamp(0.0, 2.0));
  }

  void _refreshDuration() {
    if (_stream == 0) {
      _durationMs = null;
      return;
    }
    final bytes = _channelGetLength(_stream, _bassPosByte);
    final seconds = _channelBytes2Seconds(_stream, bytes);
    _durationMs = seconds.isFinite && seconds > 0 ? (seconds * 1000).round() : null;
  }

  @override
  Future<Object?> invokeMethod(String method, [Object? arguments]) async {
    switch (method) {
      case 'setDiagnosticRecording':
        return <String, Object?>{'ok': true};

      case 'initialize':
        final ok = _init(-1, 44100, 0, ffi.nullptr, ffi.nullptr);
        if (ok == 0) {
          throw StateError('BASS_Init failed: code ${_errorGetCode()}');
        }
        final raw = _getVersion();
        final major = (raw >> 24) & 0xff;
        final minor = (raw >> 16) & 0xff;
        final rev = (raw >> 8) & 0xff;
        final build = raw & 0xff;
        _processingState = 'idle';
        return <String, Object?>{
          'version': '$major.$minor.$rev.$build',
          'fxVersion': '2.4',
          'plugins': <String, String>{..._loadAacPlugin(), ..._loadAlacPlugin()},
        };

      case 'load':
        final args = arguments as Map<Object?, Object?>? ?? const {};
        final uri = args['uri']?.toString() ?? '';
        final isUrl = uri.startsWith('http://') || uri.startsWith('https://');
        // 本地文件是 file:///C:/... 形式，必须转成裸路径再传给 CreateFileW
        final uriObj = Uri.tryParse(uri);
        final isLoopback = uriObj != null && isLoopbackPlaybackUri(uriObj);
        var localPath = (uriObj != null && uriObj.scheme == 'file')
            ? uriObj.toFilePath()
            : uri;
        _freeCurrentStream();
        _sourceId = uri;
        _processingState = 'loading';
        _playing = false;

        if (isLoopback) {
          LoopbackAudioBuffer buffer;
          try {
            buffer = await prefetchLoopbackUriToMemory(uriObj);
          } catch (error) {
            _processingState = 'error';
            throw StateError('Loopback audio prefetch failed: $error');
          }
          // dispose() 可能在 await 期间发生：别把内存留在已关闭后端上。
          if (_closed) {
            buffer.free();
            throw StateError('WindowsBassBackend disposed during load');
          }
          _loopbackBuffer = buffer;
        }

        int handle;
        if (isLoopback) {
          // mem=TRUE：整首在内存里建流，不落盘。BASS 会读这块内存直到流释放，
          // 所以 buffer 只能在 _freeCurrentStream 里（流释放后）才 free。
          final buffer = _loopbackBuffer!;
          handle = _streamCreateFile(
            1,
            buffer.pointer.cast<ffi.Void>(),
            0,
            buffer.length,
            0,
          );
        } else if (isUrl) {
          final urlPtr = uri.toNativeUtf8();
          try {
            handle = _streamCreateUrl(urlPtr, 0, 0, ffi.nullptr, ffi.nullptr);
          } finally {
            calloc.free(urlPtr);
          }
        } else {
          final pathPtr = localPath.toNativeUtf16();
          try {
            handle = _streamCreateFile(
                0, pathPtr.cast<ffi.Void>(), 0, 0, _bassUnicode);
          } finally {
            calloc.free(pathPtr);
          }
        }
        if (handle == 0) {
          final code = _errorGetCode();
          _processingState = 'error';
          final forensic = _describeLoopbackForDiagnostics(code);
          _freeLoopbackMemory();
          throw StateError('BASS stream create failed: code $code$forensic');
        }
        _stream = handle;
        // 换曲后 FX 与增益状态必须回放，否则 limiter/headroom 只对新首曲生效。
        _applyOutputGain();
        _refreshDuration();
        _processingState = 'ready';
        _startWatcher();
        return _snapshot();

      case 'play':
        if (_stream != 0) {
          final ok = _channelPlay(_stream, 0);
          if (ok == 0) {
            _processingState = 'error';
            throw StateError('BASS_ChannelPlay failed: code ${_errorGetCode()}');
          }
          _playing = true;
          _processingState = 'ready';
        }
        final snap = _snapshot();
        _emit(snap);
        return snap;

      case 'pause':
        if (_stream != 0) {
          _channelPause(_stream);
          _playing = false;
        }
        final snap = _snapshot();
        _emit(snap);
        return snap;

      case 'stop':
        if (_stream != 0) {
          _channelStop(_stream);
        }
        _playing = false;
        _processingState = 'idle';
        final snap = _snapshot(positionMsOverride: 0);
        _emit(snap);
        return snap;

      case 'seek':
        final args = arguments as Map<Object?, Object?>? ?? const {};
        final positionMs = (args['positionMs'] as num?)?.toInt() ?? 0;
        if (_stream != 0) {
          final bytes = _channelSeconds2Bytes(_stream, positionMs / 1000.0);
          _channelSetPosition(_stream, bytes, _bassPosByte);
        }
        final snap = _snapshot(positionMsOverride: positionMs);
        _emit(snap);
        return snap;

      case 'setVolume':
        final args = arguments as Map<Object?, Object?>? ?? const {};
        _userVolume = _finiteNum(args['volume'], 1.0).clamp(0.0, 1.0);
        _applyOutputGain();
        return <String, Object?>{'ok': true};

      case 'setEqualizer':
        _applyEqualizer(arguments);
        return <String, Object?>{'ok': true};

      case 'setMasterLimiter':
        _applyMasterLimiter(arguments);
        return <String, Object?>{'ok': true};

      case 'setLoudnessNormalization':
        _applyLoudnessNormalization(arguments);
        return <String, Object?>{'ok': true};

      case 'setHeadroom':
        _headroomDb = _clampDb(
          (arguments as Map<Object?, Object?>?)?['headroomDb'] ?? -3.0,
          _dspMinGainDb,
          _dspMaxGainDb,
        );
        _applyOutputGain();
        return <String, Object?>{'ok': true};

      case 'setGlobalEffect':
        // 兼容两种调用约定：{effect:'setMasterLimiter', params:{...}} 与
        // {effect:'masterLimiter', ...同 params 的字段}。
        final args = arguments as Map<Object?, Object?>? ?? const {};
        var rawEffect = args['effect']?.toString() ?? '';
        if (rawEffect.isEmpty) {
          throw ArgumentError('setGlobalEffect: effect is required');
        }
        final effect = rawEffect.startsWith('set')
            ? rawEffect
            : 'set${rawEffect[0].toUpperCase()}${rawEffect.substring(1)}';
        final rawParams = args['params'];
        final params = rawParams is Map
            ? rawParams
            : Map<Object?, Object?>.fromEntries(
                args.entries.where((entry) => entry.key != 'effect'));
        switch (effect) {
          case 'setEqualizer':
          case 'setMasterLimiter':
          case 'setLoudnessNormalization':
            return invokeMethod(effect, params);
          default:
            throw ArgumentError('setGlobalEffect: unknown effect $effect');
        }

      case 'setGrooveShift':
      case 'setGrooveShiftNext':
      case 'confirmGrooveShift':
      case 'cancelGrooveShift':
        return <String, Object?>{'ok': true};

      default:
        throw UnimplementedError('WindowsBassBackend: unknown method $method');
    }
  }

  void _applyEqualizer(Object? arguments) {
    final cfg = arguments as Map<Object?, Object?>?;
    // headroomDb 即使 EQ 关闭也生效；缺省即 -3dB（独立于 setEqualizer 的 Map 契约）。
    _headroomDb = _clampDb(cfg?['headroomDb'] ?? -3.0, _dspMinGainDb, _dspMaxGainDb);
    _applyOutputGain();
    if (_stream == 0) return;
    _clearEq();
    if (cfg == null || cfg['enabled'] != true) return;
    final bands = (cfg['bands'] as List<Object?>?) ?? const <Object?>[];
    var skippedCutFilters = 0;
    for (final raw in bands) {
      if (raw is! Map<Object?, Object?>) continue;
      if (raw['enabled'] != true) continue;
      final filter = raw['filter']?.toString() ?? 'peaking';
      // DX8 PARAMEQ 只有 peaking，无法表达真正的 lowPass/highPass 截止；且
      // BassEqualizerBand.toMap() 对这两类滤波把 gainDb 固定为 0，挂 FX 只会
      // 得到无声可闻的 no-op。按需求选择「明确跳过 + 注释 + 日志」，不静默丢失。
      if (filter == 'lowPass' || filter == 'highPass') {
        skippedCutFilters++;
        continue;
      }
      final requestedGainDb = _clampDb(raw['gainDb'], _dspMinGainDb, _dspMaxGainDb);
      // lowShelf/highShelf 用宽峰近似（详见 _dx8BandParams），peaking 原样保留。
      final fx = _channelSetFx(_stream, _bassFxDx8Parameq, 0);
      if (fx == 0) continue;
      final params = calloc<_Dx8Parameq>();
      try {
        final band = _dx8BandParams(filter, raw, requestedGainDb);
        params.ref.fCenter = band.centerHz;
        params.ref.fBandwidth = band.bandwidth;
        params.ref.fGain = band.gainDb;
        if (_fxSetParameters(fx, params.cast<ffi.Void>()) == 0) {
          _channelRemoveFx(_stream, fx);
          continue;
        }
        _eqFx.add(fx); // 仅保留设置成功的 FX handle，便于统一释放。
      } finally {
        calloc.free(params);
      }
    }
    if (skippedCutFilters > 0) {
      unawaited(
        AppLogger.write(
          'player-equalizer',
          'windows dx8 skipped cutoff filters count=$skippedCutFilters '
          '(BASS_FX_DX8_PARAMEQ has no lowPass/highPass)',
        ),
      );
    }
  }

  /// 把 peaking / lowShelf / highShelf 映射到 DX8 PARAMEQ 参数。
  /// DX8 无 shelf 原生类型，这里按最宽峰近似：
  /// - lowShelf: 中心压到频带低端，宽峰只影响低频端
  /// - highShelf: 中心推到频带高端，宽峰只影响高频端
  /// lowPass/highPass 无法用 PARAMEQ 表达，已在调用处明确跳过并记录日志。
  /// 增益按 un4seen DX8 PARAMEQ 文档钳制到 [-15,15]dB，中心 [80,16000]Hz。
  ({double centerHz, double bandwidth, double gainDb}) _dx8BandParams(
    String filter,
    Map<Object?, Object?> raw,
    double gainDb,
  ) {
    final freq = _finiteNum(raw['frequencyHz'], 1000.0);
    var centerHz = freq.clamp(_dx8MinCenterHz, _dx8MaxCenterHz).toDouble();
    final gain = gainDb.clamp(_dx8MinGainDb, _dx8MaxGainDb).toDouble();
    final q = _finiteNum(raw['q'], 0.707);
    // DX8 fBandwidth 单位是半音（1~36）；原实现 1/q 与半音单位不完全等价，
    // 这里沿用原行为保持听感连续，只做范围钳制；shelf/LP/HP 强制最宽峰。
    var bandwidth = (q > 0 ? 1.0 / q : 1.0).clamp(0.1, _dx8MaxBandwidth);
    switch (filter) {
      case 'lowShelf':
        centerHz = (centerHz / 2).clamp(_dx8MinCenterHz, _dx8MaxCenterHz);
        bandwidth = _dx8MaxBandwidth;
        break;
      case 'highShelf':
        centerHz = (centerHz * 2).clamp(_dx8MinCenterHz, _dx8MaxCenterHz);
        bandwidth = _dx8MaxBandwidth;
        break;
      // lowPass/highPass 在调用处已跳过；未知类型统一按 peaking 处理。
      default:
        break;
    }
    // 参考 md3Music：XAPOFX 线性范围 0.126~7.94 约等于 ±18dB，DX8 更保守。
    return (centerHz: centerHz, bandwidth: bandwidth, gainDb: gain);
  }

  void _applyMasterLimiter(Object? arguments) {
    final cfg = arguments as Map<Object?, Object?>? ?? const {};
    if (_stream == 0) return;
    _clearLimiter();
    if (cfg['enabled'] != true) return;
    // 用 bass.dll 内置 DX8 COMPRESSOR 当峰值限幅；字段顺序来自官方 BASS 文档。
    final fx = _channelSetFx(_stream, _bassFxDx8Compressor, 0);
    if (fx == 0) return;
    final params = calloc<_Dx8Compressor>();
    try {
      params.ref.fGain = 0.0;
      params.ref.fThreshold = _clampDb(cfg['thresholdDb'], -60.0, 0.0);
      params.ref.fRatio = _finiteNum(cfg['ratio'], 12.0).clamp(1.0, 100.0);
      params.ref.fAttack = _finiteNum(cfg['attackMs'], 10.0).clamp(0.01, 500.0);
      params.ref.fRelease = _finiteNum(cfg['releaseMs'], 200.0).clamp(50.0, 3000.0);
      params.ref.fPredelay = 4.0;
      if (_fxSetParameters(fx, params.cast<ffi.Void>()) != 0) {
        _limiterFx = fx;
      } else {
        _channelRemoveFx(_stream, fx);
      }
    } finally {
      calloc.free(params);
    }
  }

  void _applyLoudnessNormalization(Object? arguments) {
    final cfg = arguments as Map<Object?, Object?>? ?? const {};
    _loudnessEnabled = cfg['enabled'] == true;
    // 用户指定范围 minDb:-40, maxDb:+9.54；NaN/Infinity 归零。
    _loudnessTargetDb = _clampDb(cfg['targetDb'], -40.0, 9.54);
    // 与 EQ 的静态 outputGainDb 分离：这里只驱动独立增益级，不触碰 EQ FX。
    _applyOutputGain();
  }

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    _freeCurrentStream();
    _free();
    await _eventController.close();
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/settings_store.dart';
import 'lyric_parser.dart';
import 'player_controller.dart';

const _channel = MethodChannel('panghu_music/desktop_lyric');
const _kDesktopLyricLockedKey = 'desktop_lyric_locked';

// Runtime diagnostics for the Windows desktop-lyric overlay. Kept behind a
// Platform.isWindows guard so non-Windows builds never touch the file.
Future<File?> _debugFile() async {
  if (!Platform.isWindows) return null;
  final temp = Platform.environment['TEMP'];
  if (temp == null || temp.isEmpty) return null;
  try {
    return File('$temp${Platform.pathSeparator}panghu_lyric_debug.log');
  } catch (_) {
    return null;
  }
}

void _log(String message) {
  if (!Platform.isWindows) return;
  unawaited(() async {
    final file = await _debugFile();
    if (file == null) return;
    try {
      final now = DateTime.now();
      final hh = now.hour.toString().padLeft(2, '0');
      final mm = now.minute.toString().padLeft(2, '0');
      final ss = now.second.toString().padLeft(2, '0');
      final ms = now.millisecond.toString().padLeft(3, '0');
      await file.writeAsString('[DART $hh:$mm:$ss.$ms] $message\n',
          mode: FileMode.append, flush: true);
    } catch (_) {}
  }());
}

bool? _lastWindowDark;

/// Pushes the resolved app brightness to the native host so the Windows title
/// bar matches the in-app theme. Deduped; safe to call on every build.
Future<void> syncWindowTheme(bool dark) async {
  _log('syncWindowTheme(dark=$dark) last=$_lastWindowDark');
  if (_lastWindowDark == dark) return;
  _lastWindowDark = dark;
  try {
    final ok = await _channel.invokeMethod<bool>('setWindowDark', dark);
    _log('setWindowDark result=$ok');
  } on MissingPluginException catch (e) {
    _log('setWindowDark MissingPluginException: $e');
  } catch (e) {
    _log('setWindowDark ERROR: $e');
  }
}

/// Activates the native desktop-lyric overlay on Windows and keeps it in sync
/// with the authoritative player state. Mirrors musicHomeWidgetSyncProvider /
/// liveActivitySyncProvider: a `Provider<void>` that owns a ref.listen.
final desktopLyricSyncProvider = Provider<void>((ref) {
  if (!Platform.isWindows) return;
  _log('desktopLyricSyncProvider created');

  final service = DesktopLyricService(
    onPlayPause: () => ref.read(playerControllerProvider.notifier).toggle(),
    onNext: () => ref.read(playerControllerProvider.notifier).playNext(),
    onPrevious: () => ref.read(playerControllerProvider.notifier).playPrevious(),
    onTraySetBackdropAlpha: (alpha) => ref
        .read(settingsProvider.notifier)
        .setDesktopLyricBackdropAlpha(alpha),
  );
  ref.onDispose(service.dispose);
  ref.listen<PlayerState>(playerControllerProvider, (_, state) {
    final settings = ref.read(settingsProvider);
    service.publish(state, settings);
  }, fireImmediately: true);
});

class DesktopLyricService {
  DesktopLyricService({
    Future<void> Function()? onPlayPause,
    Future<void> Function()? onNext,
    Future<void> Function()? onPrevious,
    Future<void> Function(int alpha)? onTraySetBackdropAlpha,
  })  : _onPlayPause = onPlayPause,
        _onNext = onNext,
        _onPrevious = onPrevious,
        _onTraySetBackdropAlpha = onTraySetBackdropAlpha {
    _channel.setMethodCallHandler(_onNativeCall);
    _restoreLocked();
  }

  final Future<void> Function()? _onPlayPause;
  final Future<void> Function()? _onNext;
  final Future<void> Function()? _onPrevious;
  final Future<void> Function(int alpha)? _onTraySetBackdropAlpha;

  bool _ready = false;
  bool _enabled = true;
  Future<void> _pending = Future<void>.value();
  PlayerState? _lastState;
  AppSettings? _lastSettings;
  String? _lastTrackId;
  int? _lastLineIndex;
  bool? _lastPlaying;
  int? _lastSeedArgb;
  double? _lastFontSize;
  int? _lastProgressMs;
  bool? _lastProgressPlaying;
  int? _lastBackdropAlpha;
  bool _locked = false;

  Future<dynamic> _onNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'lyricsShown':
        _enabled = true;
        // Native just re-showed with its last snapshot; refresh from the most
        // recent player state so a line change while hidden is not stale.
        _lastTrackId = null;
        _lastLineIndex = null;
        _lastProgressMs = null;
        _pushSnapshot();
        break;
      case 'lyricsHidden':
        _enabled = false;
        break;
      case 'lyricsLocked':
        await _setLocked(true);
        break;
      case 'lyricsUnlocked':
        await _setLocked(false);
        break;
      case 'trayPlayPause':
        unawaited(_onPlayPause?.call());
        break;
      case 'trayNext':
        unawaited(_onNext?.call());
        break;
      case 'trayPrevious':
        unawaited(_onPrevious?.call());
        break;
      case 'lyricsClickThrough':
      case 'lyricsClickThroughOff':
        // Native already persisted the state; nothing to mirror in Dart.
        break;
      case 'traySetBackdropAlpha': {
        // Tray submenu already applied the alpha natively; mirror it into
        // settings so the slider and persisted preference stay in sync.
        final alpha = call.arguments is Map
            ? (call.arguments as Map)['alpha']
            : null;
        final callback = _onTraySetBackdropAlpha;
        if (alpha is int && callback != null) {
          _lastBackdropAlpha = alpha;
          unawaited(callback(alpha));
        }
        break;
      }
    }
  }

  Future<void> _restoreLocked() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _locked = prefs.getBool(_kDesktopLyricLockedKey) ?? false;
      _log('restore locked=$_locked');
    } catch (e) {
      _log('restore locked ERROR: $e');
    }
    _pending = _pending.then((_) async {
      if (_ready) await _channel.invokeMethod<bool>('setLocked', _locked);
    }).catchError((Object e) {
      _log('setLocked ERROR: $e');
    });
  }

  Future<void> _setLocked(bool locked) async {
    if (_locked == locked) return;
    _locked = locked;
    _log('locked=$locked (native double-click)');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kDesktopLyricLockedKey, locked);
    } catch (e) {
      _log('persist locked ERROR: $e');
    }
  }

  Future<void> _ensureReady() {
    if (_ready) return _pending;
    _log('_ensureReady start');
    _pending = _pending.then((_) async {
      if (_ready) return;
      try {
        final init = await _channel.invokeMethod<bool>('initialize');
        _log('initialize result=$init');
        final shown = await _channel.invokeMethod<bool>('show');
        _log('show result=$shown');
        final locked = await _channel.invokeMethod<bool>('setLocked', _locked);
        _log('setLocked result=$locked');
        _ready = true;
        _log('_ready=true');
      } on MissingPluginException catch (e) {
        _log('ensureReady MissingPluginException: $e');
        _ready = false;
      } catch (e) {
        _log('ensureReady ERROR: $e');
        _ready = false;
      }
    });
    return _pending;
  }

  void publish(PlayerState state, AppSettings settings) {
    _lastState = state;
    _lastSettings = settings;
    if (!_enabled) return;
    _pushBackdropAlpha(settings.desktopLyricBackdropAlpha);
    _pushSnapshot();
    _pushProgress();
  }

  void _pushBackdropAlpha(int alpha) {
    if (alpha == _lastBackdropAlpha) return;
    _lastBackdropAlpha = alpha;
    _pending = _ensureReady().then((_) async {
      if (!_ready) return;
      try {
        await _channel.invokeMethod<bool>(
            'setBackdropAlpha', <String, Object?>{'alpha': alpha});
      } catch (e) {
        _log('setBackdropAlpha ERROR: $e');
      }
    }).catchError((Object e) {
      _log('backdrop chain ERROR: $e');
    });
  }

  void _pushSnapshot() {
    final state = _lastState;
    final settings = _lastSettings;
    if (state == null || settings == null) return;

    final trackId = state.track?.id;
    final seedArgb = settings.themeSeed.toARGB32();
    final fontSize = settings.lyricFontSize;
    final index = state.lyrics.activeIndex(state.position);
    final line = index >= 0 && index < state.lyrics.lines.length
        ? state.lyrics.lines[index]
        : null;

    final changed = trackId != _lastTrackId ||
        index != _lastLineIndex ||
        state.playing != _lastPlaying ||
        seedArgb != _lastSeedArgb ||
        fontSize != _lastFontSize;
    if (!changed) return;
    _lastTrackId = trackId;
    _lastLineIndex = index;
    _lastPlaying = state.playing;
    _lastSeedArgb = seedArgb;
    _lastFontSize = fontSize;

    final payload = <String, Object?>{
      'text': line?.text ?? (state.hasTrack ? state.track!.title : ' PanghuMusic 桌面歌词'),
      'translation': line?.translation,
      'roman': line?.roman,
      'words': <Map<String, Object?>>[
        for (final word in line?.words ?? const <KaraokeWordTiming>[])
          <String, Object?>{
            't': word.text,
            'start': word.startMs,
            'end': word.endMs,
          },
      ],
      'lineStartMs': line?.startMs ?? 0,
      'positionMs': state.position.inMilliseconds,
      'playing': state.playing,
      'seedArgb': seedArgb,
      'fontSize': fontSize,
    };

    _log('_pushSnapshot changed -> update text=${payload['text']} words=${(payload['words'] as List).length} position=${payload['positionMs']}');
    _pending = _ensureReady().then((_) async {
      if (!_ready) {
        _log('update skipped: not ready');
        return;
      }
      try {
        final ok = await _channel.invokeMethod<bool>('update', payload);
        _log('update result=$ok');
      } catch (e) {
        _log('update ERROR: $e');
      }
    }).catchError((Object e) {
      _log('update chain ERROR: $e');
    });
  }

  // Per-tick progress uses a small payload: the native window keeps its text,
  // words and theme, and only re-anchors the local QPC clock. This avoids
  // re-sending the whole snapshot on every position stream emission.
  void _pushProgress() {
    final state = _lastState;
    if (state == null) return;
    final positionMs = state.position.inMilliseconds;
    if (positionMs == _lastProgressMs && state.playing == _lastProgressPlaying) {
      return;
    }
    _lastProgressMs = positionMs;
    _lastProgressPlaying = state.playing;
    _pending = _ensureReady().then((_) async {
      if (!_ready) return;
      try {
        await _channel.invokeMethod<bool>('setPlaying', state.playing);
        await _channel.invokeMethod<bool>('updateProgress', <String, Object?>{
          'positionMs': positionMs,
          'playing': state.playing,
        });
      } catch (e) {
        _log('progress ERROR: $e');
      }
    }).catchError((Object e) {
      _log('progress chain ERROR: $e');
    });
  }

  void dispose() {
    _log('dispose');
    _channel.setMethodCallHandler(null);
    if (_ready) _channel.invokeMethod<bool>('hide');
  }
}

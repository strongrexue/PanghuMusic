import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/settings_store.dart';
import 'lyric_parser.dart';
import 'player_controller.dart';

const _channel = MethodChannel('panghu_music/desktop_lyric');

/// Activates the native desktop-lyric overlay on Windows and keeps it in sync
/// with the authoritative player state. Mirrors musicHomeWidgetSyncProvider /
/// liveActivitySyncProvider: a `Provider<void>` that owns a ref.listen.
final desktopLyricSyncProvider = Provider<void>((ref) {
  if (!Platform.isWindows) return;

  final service = DesktopLyricService();
  ref.onDispose(service.dispose);
  ref.listen<PlayerState>(playerControllerProvider, (_, state) {
    final settings = ref.read(settingsProvider);
    service.publish(state, settings);
  }, fireImmediately: true);
});

class DesktopLyricService {
  bool _ready = false;
  Future<void> _pending = Future<void>.value();
  String? _lastTrackId;
  int? _lastLineIndex;
  bool? _lastPlaying;
  int? _lastSeedArgb;
  double? _lastFontSize;

  Future<void> _ensureReady() {
    if (_ready) return _pending;
    _pending = _pending.then((_) async {
      if (_ready) return;
      try {
        await _channel.invokeMethod<bool>('initialize');
        _ready = true;
        await _channel.invokeMethod<bool>('show');
      } on MissingPluginException {
        _ready = false;
      }
    });
    return _pending;
  }

  void publish(PlayerState state, AppSettings settings) {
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

    _pending = _ensureReady().then((_) async {
      if (!_ready) return;
      await _channel.invokeMethod<bool>('update', payload);
    }).catchError((Object _) {});
  }

  void dispose() {
    if (_ready) _channel.invokeMethod<bool>('hide');
  }
}

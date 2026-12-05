// ignore_for_file: deprecated_member_use
// 注意：window_manager 0.6.0 的 legacy API（windowManager 单例）在当前版本仍
// 可用但已标记弃用，迁移到新 native API 是后续任务。
import 'dart:async';
import 'dart:io';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/legacy.dart';

import '../../core/services/desktop_lyrics_protocol.dart';
import '../../core/storage/settings_store.dart';
import '../player/lyric_parser.dart';
import '../player/player_controller.dart';

/// 主窗口侧的桌面歌词服务，实现 [DesktopLyricsControl]（托盘菜单与设置
/// 开关只依赖这个抽象）。
///
/// - 窗口：[WindowController.create] 建歌词窗口（arguments =
///   `desktop-lyrics`，hiddenAtLaunch），[getAll] 找回已存在的窗口避免
///   重复创建；关闭 = [WindowController.hide]（窗口不销毁，引擎留着，
///   下次 show 直接复用，通道注册也不用重建）。
/// - 同步：监听 playerControllerProvider 与 settingsProvider，只在
///   track / 当前行 / 播放状态 / 可切歌 / 时长 / 锁定变化时推 sync，
///   position 每 40ms 都在变，绝不每 tick 推；外加 2 秒心跳补推一次
///   （纠漂移、覆盖同行内 seek）；seek 跳变（新 position 与按锚点推算值
///   差 >1500ms）也推一次。
/// - 命令：歌词窗口经通道发回的播放控制 / 显示主窗口 / 切换锁定。
///
/// 生命周期：主窗口启动后构造一次（[DesktopLyricsService] 持有
/// [ProviderContainer]），调 [initialize]；App 退出前调 [dispose]。
/// 只在 Windows 上工作，其他平台 [initialize] 与开关都是 no-op。
class DesktopLyricsService implements DesktopLyricsControl {
  DesktopLyricsService({required ProviderContainer container})
    : _container = container;

  final ProviderContainer _container;

  /// 与歌词窗口的双向通道（歌词窗口侧用同一个名字注册另一端）。
  final _channel = const WindowMethodChannel(
    kDesktopLyricsChannelName,
    mode: ChannelMode.bidirectional,
  );

  static const Duration _heartbeatInterval = Duration(seconds: 2);

  /// seek 判定阈值：新 position 与按锚点推算值差超过它，视为跳变。
  static const int _seekJumpThresholdMs = 1500;

  WindowController? _windowController;
  bool _isOpen = false;
  bool _isDisposed = false;
  Timer? _heartbeat;
  ProviderSubscription<PlayerState>? _playerSubscription;
  ProviderSubscription<AppSettings>? _settingsSubscription;

  // 上一次推过去的 sync 字段：只有它们变化（或 seek / 心跳）才再推。
  (String?, String?)? _lastTrackKey;
  KaraokeLyricLine? _lastLine;
  bool _lastPlaying = false;
  bool _lastBuffering = false;
  bool _lastLoading = false;
  bool _lastEnded = false;
  bool _lastCanNext = false;
  bool _lastCanPrev = false;
  bool _lastLocked = false;
  int _lastDurationMs = 0;

  // 上一次 sync 的锚点：位置 + 发出时刻，用于 seek 跳变判定。
  int _lastAnchorMs = 0;
  DateTime _lastAnchorAt = DateTime.now();

  @override
  bool get isLyricsOpen => _isOpen;

  @override
  bool get isLocked => _container.read(settingsProvider).desktopLyricsLocked;

  /// 注册命令 handler、开始监听播放状态与设置；设置里开着桌面歌词时
  /// （上次退出前开着）直接把窗口恢复出来。
  Future<void> initialize() async {
    if (!Platform.isWindows || _isDisposed) return;
    await windowManager.ensureInitialized();
    await _channel.setMethodCallHandler(_onMethodCall);
    _playerSubscription = _container.listen(
      playerControllerProvider,
      (_, next) => _onPlayerState(next),
    );
    _settingsSubscription = _container.listen(
      settingsProvider,
      (_, next) => _onSettings(next),
    );
    _heartbeat = Timer.periodic(_heartbeatInterval, (_) => _sendSync());
    if (_container.read(settingsProvider).desktopLyricsEnabled) {
      await _ensureWindowShown();
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _heartbeat?.cancel();
    _heartbeat = null;
    _playerSubscription?.close();
    _playerSubscription = null;
    _settingsSubscription?.close();
    _settingsSubscription = null;
    await _channel.setMethodCallHandler(null);
  }

  @override
  Future<void> toggleLyricsWindow() async {
    if (!Platform.isWindows || _isDisposed) return;
    if (_isOpen) {
      await _windowController?.hide();
      _isOpen = false;
      await _setEnabled(false);
    } else {
      await _ensureWindowShown();
      await _setEnabled(true);
    }
  }

  @override
  Future<void> setLocked(bool locked) async {
    if (!Platform.isWindows || _isDisposed) return;
    await _container
        .read(settingsProvider.notifier)
        .setDesktopLyricsLocked(locked);
    // 锁定变化由 _onSettings 收到后随下一次 sync 推给歌词窗口。
  }

  Future<void> _setEnabled(bool value) async {
    await _container
        .read(settingsProvider.notifier)
        .setDesktopLyricsEnabled(value);
  }

  /// 找回已存在的歌词窗口（getAll 按 arguments 匹配），没有才新建；
  /// 显示后立刻推一次全量 sync（歌词窗口拿到新鲜锚点）。
  Future<void> _ensureWindowShown() async {
    if (_isDisposed) return;
    var controller = _windowController;
    if (controller == null) {
      final all = await WindowController.getAll();
      for (final candidate in all) {
        if (candidate.arguments == kDesktopLyricsWindowArgument) {
          controller = candidate;
          break;
        }
      }
      controller ??= await WindowController.create(
        const WindowConfiguration(
          arguments: kDesktopLyricsWindowArgument,
          hiddenAtLaunch: true,
        ),
      );
      _windowController = controller;
    }
    await controller.show();
    _isOpen = true;
    _sendSync();
  }

  void _onSettings(AppSettings settings) {
    // 设置开关是窗口可见性的另一入口（设置页直接写设置时也跟上），
    // 与 toggleLyricsWindow 幂等：状态一致时什么都不做。
    if (settings.desktopLyricsEnabled && !_isOpen) {
      unawaited(_ensureWindowShown());
    } else if (!settings.desktopLyricsEnabled && _isOpen) {
      unawaited(_hideWindow());
    } else if (settings.desktopLyricsLocked != _lastLocked) {
      _sendSync();
    }
  }

  Future<void> _hideWindow() async {
    await _windowController?.hide();
    _isOpen = false;
  }

  void _onPlayerState(PlayerState state) {
    if (!_isOpen || _isDisposed) return;
    final positionMs = state.position.inMilliseconds;
    // seek 跳变：新 position 与按上次锚点推算的值差 >1500ms。
    final expectedMs =
        _lastAnchorMs +
        (_lastPlaying && !_lastBuffering
            ? DateTime.now().difference(_lastAnchorAt).inMilliseconds
            : 0);
    final seeked = (positionMs - expectedMs).abs() > _seekJumpThresholdMs;
    final changed = _syncFieldsChanged(state);
    if (changed || seeked) _sendSync();
  }

  bool _syncFieldsChanged(PlayerState state) {
    final track = state.track;
    final trackKey = track == null ? null : (track.id, track.coverUrl);
    final lyricIndex = state.lyricLoading || state.lyrics.isEmpty
        ? -1
        : state.lyrics.activeIndex(state.position);
    final line = lyricIndex >= 0 ? state.lyrics.lines[lyricIndex] : null;
    final ended = state.processingState == PlayerProcessingState.completed;
    final durationMs = state.duration.inMilliseconds;
    return trackKey != _lastTrackKey ||
        !identical(line, _lastLine) ||
        state.playing != _lastPlaying ||
        state.buffering != _lastBuffering ||
        state.loading != _lastLoading ||
        ended != _lastEnded ||
        state.canPlayNext != _lastCanNext ||
        state.canPlayPrevious != _lastCanPrev ||
        durationMs != _lastDurationMs ||
        isLocked != _lastLocked;
  }

  /// 推一次 sync（positionMs 是锚点，歌词窗口收到后自己插值）。
  /// 歌词窗口还没起来时 invokeMethod 会抛错，直接吞掉，心跳会再推。
  void _sendSync() {
    if (!_isOpen || _windowController == null || _isDisposed) return;
    final state = _container.read(playerControllerProvider);
    final track = state.track;
    final lyricIndex = state.lyricLoading || state.lyrics.isEmpty
        ? -1
        : state.lyrics.activeIndex(state.position);
    final line = lyricIndex >= 0 ? state.lyrics.lines[lyricIndex] : null;
    final positionMs = state.position.inMilliseconds;
    final locked = isLocked;
    final payload = <String, dynamic>{
      DesktopLyricsSyncFields.track: track == null
          ? null
          : {
              'title': track.title,
              'artist': track.artist,
              if (track.coverUrl != null) 'coverUrl': track.coverUrl,
            },
      DesktopLyricsSyncFields.line: line?.toJson(),
      DesktopLyricsSyncFields.positionMs: positionMs,
      DesktopLyricsSyncFields.durationMs: state.duration.inMilliseconds,
      DesktopLyricsSyncFields.playing: state.playing,
      DesktopLyricsSyncFields.buffering: state.buffering,
      DesktopLyricsSyncFields.loading: state.loading,
      DesktopLyricsSyncFields.ended:
          state.processingState == PlayerProcessingState.completed,
      DesktopLyricsSyncFields.canPlayNext: state.canPlayNext,
      DesktopLyricsSyncFields.canPlayPrevious: state.canPlayPrevious,
      DesktopLyricsSyncFields.locked: locked,
    };
    _lastTrackKey = track == null ? null : (track.id, track.coverUrl);
    _lastLine = line;
    _lastPlaying = state.playing;
    _lastBuffering = state.buffering;
    _lastLoading = state.loading;
    _lastEnded = state.processingState == PlayerProcessingState.completed;
    _lastCanNext = state.canPlayNext;
    _lastCanPrev = state.canPlayPrevious;
    _lastDurationMs = state.duration.inMilliseconds;
    _lastLocked = locked;
    _lastAnchorMs = positionMs;
    _lastAnchorAt = DateTime.now();
    unawaited(
      _channel
          .invokeMethod(kDesktopLyricsMethodSync, payload)
          .catchError((_) => null),
    );
  }

  Future<dynamic> _onMethodCall(MethodCall call) async {
    if (call.method != kDesktopLyricsMethodCommand || _isDisposed) {
      return null;
    }
    final action = (call.arguments as Map?)?['action'] as String?;
    final controller = _container.read(playerControllerProvider.notifier);
    switch (action) {
      case DesktopLyricsCommand.togglePlay:
        await controller.toggle();
      case DesktopLyricsCommand.replay:
        await controller.replay();
      case DesktopLyricsCommand.playNext:
        await controller.playNext();
      case DesktopLyricsCommand.playPrevious:
        await controller.playPrevious();
      case DesktopLyricsCommand.showMain:
        await windowManager.show();
        await windowManager.focus();
      case DesktopLyricsCommand.toggleLock:
        await setLocked(!isLocked);
      case DesktopLyricsCommand.closed:
        // 备用：歌词窗口被关掉（正常由主窗口控制开关）。
        _isOpen = false;
        _windowController = null;
        await _setEnabled(false);
    }
    return null;
  }
}

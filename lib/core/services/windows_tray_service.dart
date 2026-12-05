// ignore_for_file: deprecated_member_use
// 注意：window_manager 0.6.0 / tray_manager 0.8.3 的 legacy API（windowManager /
// trayManager / Menu / WindowListener）在当前版本仍可用但已标记弃用，上游将来
// 会移除；迁移到新 native API（package:window_manager/window_manager.dart）
// 是后续任务，见桌面歌词交付报告的风险项。
/// Windows 系统托盘服务（胖虎音乐）。
///
/// 只在 Windows 上生效；其它平台上 [initialize] 直接返回，什么都不做。
///
/// 依赖（legacy API，见 pub cache 源码）：
/// - `package:window_manager/legacy.dart`：拦截关闭（点 X 进托盘）、
///   隐藏 / 恢复主窗口、退出时 [WindowManager.destroy]。
/// - `package:tray_manager/legacy.dart`：托盘图标、右键菜单。
///
/// 关键行为（均以 0.6.0 / 0.8.3 源码为准）：
/// - 点 X：[setMinimizeToTray] 为真时 `setPreventClose(true)`，
///   [onWindowClose] 里只 [WindowManager.hide]，不退出；为假时不拦截，
///   恢复默认关闭行为。
/// - 最小化按钮不拦截：只监听 [onWindowClose]，不碰最小化事件。
/// - 左键单击托盘图标恢复主窗口（`show() + focus()`；窗口只是隐藏，
///   App 没退出，什么都不重载）。双击没有单独的 legacy 回调
///   （`TrayIconDoubleClickedEvent` 在桥接层被丢弃），但双击的第一下
///   本来就是一次单击，所以双击同样恢复。
/// - 右键菜单：0.8.3 在 Windows 上不会自动弹菜单——原生默认
///   `context_menu_trigger_` 是 `None`，Dart 层 `setContextMenu` 只在
///   Linux 上设 `RightClicked` 触发器；所以必须在
///   [onTrayIconRightMouseDown] 里调 [TrayManager.popUpContextMenu]。
/// - 托盘图标：`assets/app_icons/classic.png`（pubspec 已声明的 Flutter
///   asset）。`setIcon` 先走 `ImageAsset.fromAsset`，按
///   `<exe 目录>/data/flutter_assets/<asset 名>` 解析成文件再解码，
///   不需要改 CMake，也不需要运行期拷临时文件。
///   用 classic 是因为 Windows 的应用图标就是它
///   （`windows/runner/resources/app_icon.ico` 由它生成，且该 .ico 只
///   编进 exe，不以松散文件部署在 exe 旁，运行期拿不到）。
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/legacy.dart';
import 'package:window_manager/legacy.dart';

import 'desktop_lyrics_protocol.dart';

/// 托盘菜单要的播放状态快照。上层在播放状态 / 设置变化时调
/// [WindowsTrayService.refresh] 重建菜单。
class TrayMenuState {
  const TrayMenuState({
    this.trackTitle,
    this.trackArtist,
    this.playing = false,
    this.lyricsEnabled = false,
    this.lyricsLocked = false,
  });

  /// 无歌时为 null，菜单顶部显示“暂无播放”。
  final String? trackTitle;
  final String? trackArtist;
  final bool playing;
  final bool lyricsEnabled;
  final bool lyricsLocked;
}

/// 托盘菜单动作的回调包。服务本身不依赖 playerController：
/// 播放控制由上层接 playerController，退出由上层执行真正退出。
class TrayActions {
  const TrayActions({
    required this.onTogglePlay,
    required this.onPlayNext,
    required this.onPlayPrevious,
    required this.onShowMain,
    required this.onOpenSettings,
    required this.onQuit,
  });

  final VoidCallback onTogglePlay;
  final VoidCallback onPlayNext;
  final VoidCallback onPlayPrevious;

  /// 恢复主界面（托盘菜单“显示主界面”、单击托盘图标都走这里，
  /// 上层一般直接调 [WindowsTrayService.showMainWindow]）。
  final VoidCallback onShowMain;

  /// 打开主界面设置页（上层负责导航）。
  final VoidCallback onOpenSettings;

  /// 真正退出 App（上层执行，见 [WindowsTrayService.quit] 的说明）。
  final VoidCallback onQuit;
}

/// Windows 托盘图标 + 右键菜单 + 点 X 进托盘。
class WindowsTrayService with TrayListener, WindowListener {
  WindowsTrayService({
    required TrayActions actions,
    this.lyrics,
    bool minimizeToTray = true,
  }) : _actions = actions,
       _minimizeToTray = minimizeToTray;

  /// 托盘图标用的应用图标（pubspec 已声明的 asset）。
  static const String kTrayIconAsset = 'assets/app_icons/classic.png';

  final TrayActions _actions;

  /// 桌面歌词控制（可选；为 null 时菜单里的歌词两项置灰）。
  final DesktopLyricsControl? lyrics;

  bool _minimizeToTray;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// 初始化托盘。只能在 Windows 下调用，其它平台直接返回。
  /// [initialState] 是首次建菜单用的播放状态快照。
  Future<void> initialize({
    required bool minimizeToTray,
    TrayMenuState initialState = const TrayMenuState(),
  }) async {
    if (!Platform.isWindows || _initialized) return;
    _minimizeToTray = minimizeToTray;

    await windowManager.ensureInitialized();
    await windowManager.setPreventClose(minimizeToTray);
    windowManager.addListener(this);
    trayManager.addListener(this);

    await trayManager.setIcon(kTrayIconAsset);
    await trayManager.setToolTip('胖虎音乐');
    await _applyMenu(initialState);

    _initialized = true;
  }

  /// 运行时切换“关闭时最小化到托盘”，即时生效。
  Future<void> setMinimizeToTray(bool value) async {
    _minimizeToTray = value;
    if (!_initialized) return;
    await windowManager.setPreventClose(value);
  }

  /// 按最新状态重建托盘菜单。上层在播放状态 / 设置变化时调用。
  Future<void> refresh(TrayMenuState state) async {
    if (!_initialized) return;
    await _applyMenu(state);
  }

  /// 恢复主界面：窗口只是隐藏，App 没退出，什么都不重载。
  Future<void> showMainWindow() async {
    if (!_initialized) return;
    await windowManager.show();
    await windowManager.focus();
  }

  /// 真正退出 App：上层把 [TrayActions.onQuit] 接到这里。
  ///
  /// `destroy()` 绕过 prevent-close 的拦截关掉主窗口；runner 里
  /// `SetQuitOnClose(true)`（`windows/runner/main.cpp`），主窗口一关
  /// 进程就退出，不需要再 `exit(0)`。
  Future<void> quit() async {
    await windowManager.destroy();
  }

  Future<void> dispose() async {
    if (!_initialized) return;
    _initialized = false;
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    await trayManager.destroy();
  }

  // -- WindowListener ---------------------------------------------------

  @override
  void onWindowClose() {
    if (_minimizeToTray) {
      // 点 X：只隐藏窗口，不退出。BASS 是进程内的，窗口藏起来歌照常放。
      unawaited(windowManager.hide());
    }
    // minimizeToTray 为假：不拦截，默认关闭行为继续（窗口关闭 → 退出）。
  }

  // -- TrayListener -----------------------------------------------------

  @override
  void onTrayIconMouseDown() {
    // 左键单击：恢复主界面。双击的第一下本来就是一次单击，
    // 所以双击同样恢复（legacy 桥接层没有单独的双击回调）。
    unawaited(showMainWindow());
  }

  @override
  void onTrayIconRightMouseDown() {
    // Windows 上菜单不会自动弹（见文件头注释），必须手动弹出。
    unawaited(trayManager.popUpContextMenu());
  }

  // -- 菜单 ---------------------------------------------------------------

  Future<void> _applyMenu(TrayMenuState state) async {
    final lyricsControl = lyrics;
    final hasTrack = state.trackTitle != null;
    final statusLine = !hasTrack
        ? '暂无播放'
        : '${state.trackArtist ?? ''} · ${state.playing ? '正在播放' : '已暂停'}';
    await trayManager.setContextMenu(
      Menu(
        items: [
          // 顶部：当前歌名 + 歌手/状态行（只读）。
          MenuItem(key: 'track-title', label: state.trackTitle ?? '暂无播放', disabled: true),
          if (hasTrack) MenuItem(key: 'track-status', label: statusLine, disabled: true),
          MenuItem(
            key: 'show-main',
            label: '显示主界面',
            onClick: (_) => _actions.onShowMain(),
          ),
          MenuItem(
            key: 'toggle-play',
            label: state.playing ? '暂停' : '播放',
            onClick: (_) => _actions.onTogglePlay(),
          ),
          MenuItem(
            key: 'play-previous',
            label: '上一首',
            onClick: (_) => _actions.onPlayPrevious(),
          ),
          MenuItem(
            key: 'play-next',
            label: '下一首',
            onClick: (_) => _actions.onPlayNext(),
          ),
          MenuItem.separator(),
          MenuItem.checkbox(
            key: 'desktop-lyrics',
            label: '桌面歌词',
            checked: state.lyricsEnabled,
            disabled: lyricsControl == null,
            onClick: (_) => unawaited(lyricsControl?.toggleLyricsWindow()),
          ),
          MenuItem(
            key: 'toggle-lyrics-lock',
            label: state.lyricsLocked ? '解锁桌面歌词' : '锁定桌面歌词',
            disabled: lyricsControl == null || !state.lyricsEnabled,
            onClick: (_) =>
                unawaited(lyricsControl?.setLocked(!state.lyricsLocked)),
          ),
          MenuItem.separator(),
          MenuItem(
            key: 'settings',
            label: '设置',
            onClick: (_) => _actions.onOpenSettings(),
          ),
          MenuItem(
            key: 'quit',
            label: '退出',
            onClick: (_) => _actions.onQuit(),
          ),
        ],
      ),
    );
  }
}

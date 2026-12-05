import 'dart:async';
import 'dart:io';

import 'package:bass_player/bass_player.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'core/audio/windows_bass_backend.dart';
import 'core/services/app_logger.dart';
import 'core/services/desktop_lyrics_protocol.dart';
import 'core/services/native_log_bridge.dart';
import 'core/services/storage_browser_service.dart';
import 'core/services/windows_tray_service.dart';
import 'core/debug/debug_paint_guard.dart';
import 'core/storage/settings_store.dart';
import 'features/desktop_lyrics/desktop_lyrics_service.dart';
import 'features/desktop_lyrics/desktop_lyrics_window.dart';
import 'features/folia/sonnet_style.dart';
import 'features/player/player_audio_handler.dart';
import 'features/player/player_controller.dart';
import 'features/player/live_activity_service.dart';
import 'features/player/music_home_widget_service.dart';
import 'router.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // 桌面歌词窗口（desktop_multi_window 的第二个引擎）跑同一个 main：
  // 先看本引擎的 arguments，是歌词窗口就只跑歌词窗口，不初始化主窗口
  // 的音频 / 数据库。通道异常或超时时走正常主窗口流程兜底。
  if (Platform.isWindows) {
    try {
      final controller = await WindowController.fromCurrentEngine()
          .timeout(const Duration(seconds: 2));
      if (controller.arguments == kDesktopLyricsWindowArgument) {
        await runDesktopLyricsWindow();
        return;
      }
    } catch (_) {
      // 不是歌词窗口：继续正常启动。
    }
  }
  // sqflite 只自带 Android / iOS / macOS 的实现；Windows 与 Linux 必须
  // 用 sqflite_common_ffi，否则听歌统计的数据库打不开
  //（MissingPluginException），且写入失败被静默吞掉，表现为统计一直没有数据。
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  AppLogger.installErrorHandlers();
  try {
    await _startApp();
  } catch (error, stack) {
    await AppLogger.recordUnhandledError('startup', error, stack);
    rethrow;
  }
}

Future<void> _startApp() async {
  final prefs = await SharedPreferences.getInstance();
  AppLogger.configureRecording(prefs);
  await AppLogger.logEnvironment();
  DebugPaintGuard.install();
  // iOS 原生失败（实时活动 / 备用图标…）默认只写 NSLog，Release 包用户看不到。
  // 尽早装上这条桥，后面原生一有问题就直接出现在 App 内的「日志」页。
  if (Platform.isIOS) NativeLogBridge.install();
  if (Platform.isAndroid) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
    );
    // A widget or media service can start this engine without an Activity.
    // Android's platform channel then has no UI handler and never replies;
    // waiting here would prevent the player and widget controls from starting.
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }
  hydrateNetworkAdapterPreference(prefs);
  final audioHandler = await initializePlayerAudioHandler(
    allowMixWithOthers: readAllowMixWithOthersPreference(prefs),
    player: Platform.isWindows ? BassPlayer(backend: WindowsBassBackend()) : null,
  );
  // iOS / Windows 默认目录在运行时解析：扫描根 = Documents，下载 = Documents/PanghuMusic。
  // Android 沿用 base_url.dart 的历史常量，保持既有行为。
  final documentsDir = (Platform.isIOS || Platform.isWindows)
      ? (await getApplicationDocumentsDirectory()).path
      : null;
  final defaultScanDir = documentsDir ?? kDefaultDownloadDir;
  final defaultDownloadDir = documentsDir == null
      ? kDefaultDownloadDir
      : '$documentsDir/PanghuMusic';
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      playerAudioHandlerProvider.overrideWithValue(audioHandler),
      defaultMusicDirProvider.overrideWithValue(defaultScanDir),
      defaultDownloadDirProvider.overrideWithValue(defaultDownloadDir),
    ],
  );
  // The media-service engine can start without an Activity or a rendered
  // frame. Install widget controls before runApp, using the same providers.
  await container.read(musicHomeWidgetProvider).initialize();
  // iOS 的灵动岛 / 锁屏实时活动：与桌面小组件同理，尽早建立通道监听，
  // 免得从锁屏直接点播放时错过第一次状态变化。
  await container.read(liveActivityProvider).initialize();
  // 立刻接上播放状态跟随：巨魔 / 无 Live Activity 权限时，系统媒体卡片
  // （灵动岛 / 锁屏）完全依赖 nowPlayingInfo 降级通道，而它靠这里的监听触发。
  // 放在 runApp 之前可覆盖「锁屏直接点播放、App 还没渲染首帧」的场景。
  // iOS：尽早为已授权的 bookmark 根持有 security scope，避免锁屏直接播放
  // 等绕过首帧的路径读不到沙盒外文件。失败不阻断启动（app.dart 会再试一次）。
  if (Platform.isIOS) {
    try {
      await const StorageBrowserService().acquireAllAccess();
    } catch (error, stack) {
      await AppLogger.recordUnhandledError('acquireAllAccess', error, stack);
    }
  }
  container.read(liveActivitySyncProvider);
  // Windows 托盘 + 桌面歌词：只在 Windows 上建，实例须全程持有。
  WindowsTrayService? trayService;
  DesktopLyricsService? lyricsService;
  if (Platform.isWindows) {
    lyricsService = DesktopLyricsService(container: container);
    await lyricsService.initialize();
    trayService = WindowsTrayService(
      actions: TrayActions(
        onTogglePlay: () => unawaited(
          container.read(playerControllerProvider.notifier).toggle(),
        ),
        onPlayNext: () => unawaited(
          container.read(playerControllerProvider.notifier).playNext(),
        ),
        onPlayPrevious: () => unawaited(
          container.read(playerControllerProvider.notifier).playPrevious(),
        ),
        onShowMain: () => unawaited(trayService!.showMainWindow()),
        onOpenSettings: () {
          unawaited(trayService!.showMainWindow());
          appRouter.go('/settings');
        },
        onQuit: () => unawaited(trayService!.quit()),
      ),
      lyrics: lyricsService,
    );
    await trayService.initialize(
      minimizeToTray: container.read(settingsProvider).minimizeToTray,
      initialState: _trayMenuStateFrom(container),
    );
    // 播放状态 / 设置变化时重建托盘菜单（歌名、播放/暂停、锁定文案）。
    container.listen(playerControllerProvider, (_, _) {
      unawaited(trayService!.refresh(_trayMenuStateFrom(container)));
    });
    container.listen(settingsProvider, (prev, next) {
      if (prev?.minimizeToTray != next.minimizeToTray) {
        unawaited(trayService!.setMinimizeToTray(next.minimizeToTray));
      }
      unawaited(trayService!.refresh(_trayMenuStateFrom(container)));
    });
  }
  // Folia 舞台样式注册（纯 Dart 注册表，无 IO）：必须在首帧前
  // 完成，否则 Folia 模式进场时没有可用样式。
  registerFoliaStyles();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PanghuMusicApp(),
    ),
  );
}

/// 托盘菜单用的播放状态快照（歌名 / 播放 / 桌面歌词开关 / 锁定）。
TrayMenuState _trayMenuStateFrom(ProviderContainer container) {
  final player = container.read(playerControllerProvider);
  final settings = container.read(settingsProvider);
  return TrayMenuState(
    trackTitle: player.track?.title,
    trackArtist: player.track?.artist,
    playing: player.playing,
    lyricsEnabled: settings.desktopLyricsEnabled,
    lyricsLocked: settings.desktopLyricsLocked,
  );
}

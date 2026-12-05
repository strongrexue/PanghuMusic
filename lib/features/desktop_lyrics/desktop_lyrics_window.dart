// ignore_for_file: deprecated_member_use
// 注意：window_manager 0.6.0 的 legacy API（windowManager 单例 / WindowListener）
// 在当前版本仍可用但已标记弃用，迁移到新 native API 是后续任务。
import 'dart:async';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/legacy.dart';

import '../../core/services/desktop_lyrics_protocol.dart';
import '../../core/storage/glass_preview_provider.dart';
import '../../core/storage/settings_store.dart';
import '../../core/ui/widgets/prism_environment.dart';
import '../../theme/app_theme.dart';
import 'channel_mini_player_data_source.dart';
import 'desktop_lyrics_view.dart';
import '../shell/widgets/wide_sidebar_navigation.dart'
    show kDesktopLyricsBaseWidth;

/// 歌词窗口侧入口（main.dart 接线：`WindowController.fromCurrentEngine()`
/// 的 arguments == [kDesktopLyricsWindowArgument] 时调这里，不走正常 main）。
///
/// 职责：建自己的 ProviderContainer（只 override sharedPreferencesProvider，
/// 使 settingsProvider 能用；不 override playerControllerProvider——
/// 歌词窗口没有播放状态，数据全走通道）；注册双向通道收 sync；按
/// window_manager 配置本窗口（无边框、透明、跳过任务栏、永远置顶、可调
/// 尺寸）；按保存的矩形恢复位置尺寸；监听移动 / 尺寸变化防抖落盘；锁定
/// 态点透；最后 runApp。
///
/// 窗口关闭只由主窗口控制（托盘 / 设置开关 → hide）；本窗口无关闭按钮。
/// 默认高度 112：大号胶囊 92（padding 14×2 + 内容 64）上下各留 10。
const Size _kDefaultLyricsWindowSize = Size(kDesktopLyricsBaseWidth, 112);

Future<void> runDesktopLyricsWindow() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  final settings = container.read(settingsProvider);

  const channel = WindowMethodChannel(
    kDesktopLyricsChannelName,
    mode: ChannelMode.bidirectional,
  );
  final dataSource = ChannelMiniPlayerDataSource(
    channel: channel,
    locked: settings.desktopLyricsLocked,
  );
  await channel.setMethodCallHandler((call) async {
    if (call.method == kDesktopLyricsMethodSync) {
      final arguments = call.arguments;
      if (arguments is Map) {
        dataSource.applySync(Map<String, dynamic>.from(arguments));
      }
    }
    return null;
  });

  // 锁定态点透：跟 lockedListenable 走（主窗口是锁定唯一来源，随 sync 推
  // 过来；初始值取设置）。
  Future<void> applyLocked(bool locked) async {
    await windowManager.setIgnoreMouseEvents(locked);
  }

  await applyLocked(settings.desktopLyricsLocked);
  dataSource.lockedListenable.addListener(() {
    unawaited(applyLocked(dataSource.lockedListenable.value));
  });

  await windowManager.setAsFrameless();
  await windowManager.setBackgroundColor(Colors.transparent);
  await windowManager.setSkipTaskbar(true);
  await windowManager.setAlwaysOnTop(true);
  await windowManager.setResizable(true);
  // 内容按宽等比缩放（Transform.scale，宽/640）：锁纵横比，拉宽时高跟着
  // 走，胶囊不会被上下裁掉。最小尺寸按同一比例。
  await windowManager.setAspectRatio(
    kDesktopLyricsBaseWidth / _kDefaultLyricsWindowSize.height,
  );
  await windowManager.setMinimumSize(const Size(320, 56));
  await windowManager.setHasShadow(false);
  final rect = settings.desktopLyricsWindowRect;
  if (rect != null) {
    await windowManager.setSize(Size(rect.width, rect.height));
    if (rect.left != null && rect.top != null) {
      await windowManager.setPosition(Offset(rect.left!, rect.top!));
    } else {
      await windowManager.center();
    }
  } else {
    await windowManager.setSize(_kDefaultLyricsWindowSize);
    await windowManager.center();
    // 默认居中偏下：居中后再下移 120。
    final position = await windowManager.getPosition();
    await windowManager.setPosition(Offset(position.dx, position.dy + 120));
  }

  windowManager.addListener(_LyricsWindowRectSaver(container));

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: _DesktopLyricsApp(dataSource: dataSource),
    ),
  );
  await windowManager.waitUntilReadyToShow();
  await windowManager.show();
}

/// 歌词窗口的 MaterialApp：照 app.dart 最小必要的主题构建
/// （AppTheme.schemeFor + themeMode + glassConfig → prism 环境），
/// 颜色默认跟随 Prism 主题。
class _DesktopLyricsApp extends ConsumerWidget {
  const _DesktopLyricsApp({required this.dataSource});

  final ChannelMiniPlayerDataSource dataSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final glassConfig = ref.watch(effectiveGlassConfigProvider);
    return MaterialApp(
      title: '胖虎音乐 · 桌面歌词',
      debugShowCheckedModeBanner: false,
      themeAnimationDuration: Duration.zero,
      themeMode: settings.themeMode,
      theme: AppTheme.fromScheme(
        AppTheme.schemeFor(settings.themeSeed, Brightness.light),
      ),
      darkTheme: AppTheme.fromScheme(
        AppTheme.schemeFor(settings.themeSeed, Brightness.dark),
      ),
      home: DesktopLyricsView(
        source: dataSource,
        lockedListenable: dataSource.lockedListenable,
      ),
      builder: (context, child) {
        return PrismEnvironment(
          mode: settings.liquidGlassMode,
          glassConfig: glassConfig,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

/// 窗口移动 / 尺寸变化后防抖保存矩形到设置（下次打开恢复位置尺寸）。
/// 只在移动 / 缩放结束时保存（onWindowMoved / onWindowResized），
/// 与上次保存相同就不写盘。
class _LyricsWindowRectSaver with WindowListener {
  _LyricsWindowRectSaver(this._container);

  final ProviderContainer _container;
  Timer? _debounce;
  DesktopLyricsWindowRect? _lastSaved;

  @override
  void onWindowMoved() => _scheduleSave();

  @override
  void onWindowResized() => _scheduleSave();

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _save);
  }

  Future<void> _save() async {
    try {
      final size = await windowManager.getSize();
      final position = await windowManager.getPosition();
      final rect = DesktopLyricsWindowRect(
        width: size.width,
        height: size.height,
        left: position.dx,
        top: position.dy,
      );
      final last = _lastSaved;
      if (last != null &&
          last.width == rect.width &&
          last.height == rect.height &&
          last.left == rect.left &&
          last.top == rect.top) {
        return;
      }
      _lastSaved = rect;
      await _container
          .read(settingsProvider.notifier)
          .setDesktopLyricsWindowRect(rect);
    } catch (_) {
      // 窗口已关 / 引擎已拆时 getSize 会抛错，忽略即可。
    }
  }
}

/// Windows 桌面歌词：主窗口与歌词窗口之间的跨窗口协议。
///
/// 歌词窗口是 desktop_multi_window 创建的第二个 Flutter 引擎（独立
/// isolate），与主窗口没有共享内存。两边用同一个
/// [WindowMethodChannel]（双向模式）通信；设置（开关、锁定、窗口矩形）
/// 走 SharedPreferences，两边各自的 SettingsNotifier 都能读写。
library;

/// 传给 [WindowController.create] 的 arguments：歌词窗口的标识。
const String kDesktopLyricsWindowArgument = 'desktop-lyrics';

/// 跨窗口通道名（双向模式：主窗口与歌词窗口各注册一次，互发互收）。
const String kDesktopLyricsChannelName = 'panghu/desktop_lyrics';

/// 主窗口 → 歌词窗口：播放状态快照（行切换 / 播放暂停 / 切歌 / seek 时推，
/// 不每帧推位置；歌词窗口按锚点自己插值）。
const String kDesktopLyricsMethodSync = 'sync';

/// 歌词窗口 → 主窗口：播放控制命令。
const String kDesktopLyricsMethodCommand = 'command';

/// 命令动作（[kDesktopLyricsMethodCommand] 的 `action` 字段）。
class DesktopLyricsCommand {
  const DesktopLyricsCommand._();

  static const String togglePlay = 'toggle';
  static const String replay = 'replay';
  static const String playNext = 'next';
  static const String playPrevious = 'prev';

  /// 歌词窗口里点封面 / 标题：让主窗口显示出来。
  static const String showMain = 'showMain';

  /// 歌词窗口里的锁按钮：请主窗口切换锁定（主窗口是锁定状态的唯一来源）。
  static const String toggleLock = 'toggleLock';

  /// 歌词窗口被用户关掉（备用；正常由主窗口控制开关）。
  static const String closed = 'closed';
}

/// 同步快照（[kDesktopLyricsMethodSync]）的 JSON 字段。
class DesktopLyricsSyncFields {
  const DesktopLyricsSyncFields._();

  /// {title, artist, coverUrl?}，无歌时为 null。
  static const String track = 'track';

  /// 当前行（[KaraokeLyricLine.toJson]），无歌词时为 null。
  static const String line = 'line';

  /// 锚点位置（毫秒）：歌词窗口收到时记下收到时刻，按此插值。
  static const String positionMs = 'positionMs';

  /// 总时长（毫秒），0 表示未知。
  static const String durationMs = 'durationMs';
  static const String playing = 'playing';
  static const String buffering = 'buffering';
  static const String loading = 'loading';
  static const String ended = 'ended';
  static const String canPlayNext = 'canNext';
  static const String canPlayPrevious = 'canPrev';

  /// 锁定状态由主窗口的设置推过来（歌词窗口不自己写设置）。
  static const String locked = 'locked';
}

/// 托盘菜单操作桌面歌词的接口：托盘服务只依赖这个抽象，具体实现由
/// 桌面歌词服务提供，主窗口在启动时把两者接起来。
abstract class DesktopLyricsControl {
  bool get isLyricsOpen;
  bool get isLocked;

  /// 开关桌面歌词窗口（与设置里的 desktopLyricsEnabled 同步）。
  Future<void> toggleLyricsWindow();

  /// 锁定 / 解锁（与设置里的 desktopLyricsLocked 同步）。
  Future<void> setLocked(bool locked);
}

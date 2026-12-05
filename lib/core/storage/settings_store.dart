import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/storage_location.dart';
import '../services/saf_storage.dart';
import '../api/dio_factory.dart';
import '../models/enums.dart';
import '../../theme/glass_settings.dart';
import '../../theme/liquid_glass_mode.dart';
import '../../theme/seed_palette.dart';
import 'base_url.dart';

export 'base_url.dart';

const String _kDownloadDirKey = 'download_dir';
const String _kDownloadFileNameFormatKey = 'download_file_name_format';
const String _kDownloadGroupByArtistKey = 'download_group_by_artist';
const String _kFoliaModeEnabledKey = 'player_folia_mode_enabled';
const String _kFoliaStyleIdKey = 'folia_style_id';
const String _kFoliaBackgroundIdKey = 'folia_background_id';
const String _kIosDynamicIslandEnabledKey = 'ios_dynamic_island_enabled';
const String _kLocalMusicDirKey = 'local_music_dir';
const String _kLocalMusicDirsKey = 'local_music_dirs';
const String _kLocalMusicIgnoredPathsKey = 'local_music_ignored_paths';
const String _kLocalMusicIgnoredRecordsKey = 'local_music_ignored_records';
const String _kUseBuiltInSourceFilePickerKey =
    'use_built_in_source_file_picker';
const String _kThemeModeKey = 'theme_mode';
const String _kThemeSeedKey = 'theme_seed_argb';
const String _kThemePaletteKey = 'theme_palette';
const String _kGlassConfigKey = 'glass_config';
const String _kLiquidGlassModeKey = 'liquid_glass_mode';
const String _kPlaylistArtworkColorsEnabledKey =
    'playlist_artwork_colors_enabled';
const String _kFlowingLightEnabledKey = 'flowing_light_enabled';
const String _kLyricViewBlurDisabledKey = 'lyric_view_blur_disabled';
const String _kLyricAlignModeKey = 'lyric_align_mode';
const String _kLyricAlignModeLandscapeKey = 'lyric_align_mode_landscape';
const String _kSquareAlbumCoverEnabledKey = 'square_album_cover_enabled';
const String _kLyricFontWeightKey = 'lyric_font_weight';
const String _kLyricFontSizeKey = 'lyric_font_size';
const String _kAutoPlayOnStartupKey = 'auto_play_on_startup';
const String _kSkipStartupScreenKey = 'skip_startup_screen';
const String _kCheckForUpdatesOnStartupKey = 'check_for_updates_on_startup';
const String _kIgnoredAppUpdateVersionKey = 'ignored_app_update_version';
// 旧版更新弹窗的「忽略更新」会把启动检查全局关掉且设置里无处恢复，
// 用这个标记对存量安装做一次复位迁移。
const String _kAppUpdateStartupCheckResetKey =
    'app_update_startup_check_reset_v1';
const String _kNetworkAdapterModeKey = 'network_adapter_mode';
const String _kEnabledSearchSourcesKey = 'enabled_search_source_codes';
// 汽水音乐 was added as a search source after release, so installs that already
// saved an enabled-source list never learn about it. This flag makes the
// one-time opt-in run exactly once.
const String _kQsSearchAddedKey = 'qs_search_added_v1';
// Apple Music is another late-added search platform; merge it in once.
const String _kAppleMusicSearchAddedKey = 'apple_music_search_added_v1';
// iOS 存量迁移标记：早期版本把 Android 路径写进 download_dir/local_music_dirs。
const String _kIosDirMigratedKey = 'ios_default_dir_migrated_v1';
const String _kDefaultSearchSourceKey = 'default_search_source';
const String _kReplaceQueueOnSearchPlayKey = 'replace_queue_on_search_play';
const String _kDiscoverySourceOrderKey = 'discovery_source_order';
const String _kPlatformButtonOnLeftKey = 'platform_button_on_left';
const String _kBottomBarBehaviorKey = 'bottom_bar_behavior';
const String _kOnlinePlaybackQualityKey = 'online_playback_quality';
// 在线播放音质按网络拆分：WiFi / 移动流量各一档。
const String _kOnlinePlaybackQualityWifiKey = 'online_playback_quality_wifi';
const String _kOnlinePlaybackQualityCellularKey =
    'online_playback_quality_cellular';
const String _kOnlinePlaybackQualitySplitKey =
    'online_playback_quality_split_v1';
const String _kBatchDownloadQualityKey = 'batch_download_quality';
const String _kGrooveShiftEnabledKey = 'groove_shift_enabled';
const String _kAllowMixWithOthersKey = 'allow_mix_with_others';
const String _kPlayerVolumeKey = 'player_volume';
const String _kOutputGainDbKey = 'output_gain_db';
const String _kBluetoothLyricEnabledKey = 'bluetooth_lyric_enabled';
const String _kBluetoothFullLyricEnabledKey = 'bluetooth_full_lyric_enabled';
const String _kBluetoothLyricLeadMsKey = 'bluetooth_lyric_lead_ms';
const String _kBluetoothLyricNoticeSeenKey = 'bluetooth_lyric_notice_seen';
const String _kDebugModeKey = 'debug_mode';
const String _kMinimizeToTrayKey = 'minimize_to_tray';
const String _kDesktopLyricsEnabledKey = 'desktop_lyrics_enabled';
const String _kDesktopLyricsLockedKey = 'desktop_lyrics_locked';
const String _kDesktopLyricsWindowRectKey = 'desktop_lyrics_window_rect';
const String _kLegacyBaseUrlKey = 'base_url';

const kLyricFontWeightMin = 100.0;
const kLyricFontWeightMax = 1000.0;
const kLyricFontWeightDefault = 200.0;
const kLyricFontSizeMin = 16.0;
const kLyricFontSizeMax = 56.0;
const kLyricFontSizeDefault = 28.0;

double normalizeLyricFontWeight(double value) =>
    (value.clamp(kLyricFontWeightMin, kLyricFontWeightMax) / 100)
        .roundToDouble() *
    100;

double normalizeLyricFontSize(double value) =>
    value.clamp(kLyricFontSizeMin, kLyricFontSizeMax).roundToDouble();

const double kOutputGainMinDb = 0.0;
const double kOutputGainMaxDb = 12.0;

/// 输出增益只做提升不做衰减：0 dB 等于直通，非有限值一律回到 0。
double normalizeOutputGainDb(double value) {
  if (!value.isFinite) return 0;
  return value.clamp(kOutputGainMinDb, kOutputGainMaxDb);
}

const int kBluetoothLyricLeadMinMs = 0;
const int kBluetoothLyricLeadMaxMs = 1000;
const int kBluetoothLyricLeadDefaultMs = 500;

/// 蓝牙歌词提前量（毫秒）：车载蓝牙显示的歌词行滞后于歌声时，把蓝牙元数据
/// 里的歌词行提前这么多毫秒发出；0 等于不提前。
int normalizeBluetoothLyricLeadMs(int value) =>
    value.clamp(kBluetoothLyricLeadMinMs, kBluetoothLyricLeadMaxMs);

/// 一条忽略记录的展示信息：忽略名单本体只存路径（扫描过滤消费），
/// 已忽略页要靠这里的标题/歌手/位置才能辨认歌曲——MediaStore 条目的
/// 路径是 content URI，末段只是数字 ID，靠路径本身无法展示。
@immutable
class IgnoredLocalSongRecord {
  const IgnoredLocalSongRecord({
    required this.path,
    this.title = '',
    this.singer = '',
    this.location = '',
  });

  /// 与忽略名单一致的匹配路径（归一化后的存储位置）。
  final String path;
  final String title;
  final String singer;

  /// 可读位置：有本地文件路径时是完整路径，否则是文件名/显示名。
  final String location;

  Map<String, dynamic> toJson() => {
    'path': path,
    'title': title,
    'singer': singer,
    'location': location,
  };

  static IgnoredLocalSongRecord? fromJson(Object? value) {
    if (value is! Map) return null;
    final path = value['path'];
    if (path is! String || path.trim().isEmpty) return null;
    String text(String key) {
      final field = value[key];
      return field is String ? field : '';
    }

    return IgnoredLocalSongRecord(
      path: path,
      title: text('title'),
      singer: text('singer'),
      location: text('location'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is IgnoredLocalSongRecord &&
      other.path == path &&
      other.title == title &&
      other.singer == singer &&
      other.location == location;

  @override
  int get hashCode => Object.hash(path, title, singer, location);
}

List<IgnoredLocalSongRecord> _decodeIgnoredLocalSongRecords(String? encoded) {
  if (encoded == null) return const [];
  try {
    final decoded = jsonDecode(encoded);
    if (decoded is! List) return const [];
    return List.unmodifiable(
      decoded
          .map(IgnoredLocalSongRecord.fromJson)
          .whereType<IgnoredLocalSongRecord>(),
    );
  } catch (_) {
    return const [];
  }
}

String _encodeIgnoredLocalSongRecords(
  List<IgnoredLocalSongRecord> records,
) => jsonEncode([for (final record in records) record.toJson()]);

/// 歌词对齐方式。竖屏歌词页与手机横屏歌词面板各用一份独立设置，
/// 共用这组选项。
enum LyricAlignMode {
  left('left', '左对齐'),
  center('center', '居中对齐');

  const LyricAlignMode(this.code, this.label);

  final String code;
  final String label;

  static LyricAlignMode fromCode(String? code) =>
      values.firstWhere((mode) => mode.code == code, orElse: () => left);
}

@immutable
/// 桌面歌词窗口（Windows）的矩形：位置与尺寸落盘，下次打开恢复。
/// 以 JSON 字符串存 SharedPreferences；left/top 为 null 表示未保存过。
class DesktopLyricsWindowRect {
  const DesktopLyricsWindowRect({
    required this.width,
    required this.height,
    this.left,
    this.top,
  });

  final double width;
  final double height;
  final double? left;
  final double? top;

  String encode() => jsonEncode({
    'w': width,
    'h': height,
    if (left != null) 'x': left,
    if (top != null) 'y': top,
  });

  static DesktopLyricsWindowRect? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final width = (map['w'] as num?)?.toDouble();
      final height = (map['h'] as num?)?.toDouble();
      if (width == null || height == null || width <= 0 || height <= 0) {
        return null;
      }
      return DesktopLyricsWindowRect(
        width: width,
        height: height,
        left: (map['x'] as num?)?.toDouble(),
        top: (map['y'] as num?)?.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }
}

class AppSettings {
  const AppSettings({
    required this.downloadDir,
    this.downloadFileNameFormat = DownloadFileNameFormat.artistTitle,
    this.downloadGroupByArtist = false,
    this.foliaModeEnabled = false,
    this.foliaStyleId = 'sonnet',
    this.foliaBackgroundId = 'common',
    required this.localMusicDirs,
    this.ignoredLocalSongPaths = const [],
    this.ignoredLocalSongRecords = const [],
    this.useBuiltInSourceFilePicker = false,
    required this.themeMode,
    required this.themeSeed,
    this.themePalette = SeedPalette.defaultColors,
    this.liquidGlassMode = LiquidGlassMode.standard,
    this.glassConfig = GlassConfig.defaults,
    this.playlistArtworkColorsEnabled = true,
    required this.flowingLightEnabled,
    this.lyricViewBlurDisabled = false,
    this.lyricAlignMode = LyricAlignMode.left,
    this.lyricAlignModeLandscape = LyricAlignMode.left,
    this.squareAlbumCoverEnabled = false,
    this.lyricFontWeight = kLyricFontWeightDefault,
    this.lyricFontSize = kLyricFontSizeDefault,
    this.autoPlayOnStartup = false,
    this.skipStartupScreen = false,
    this.checkForUpdatesOnStartup = true,
    this.ignoredAppUpdateVersion = '',
    required this.networkAdapterMode,
    required this.enabledSearchSources,
    this.defaultSearchSource = MusicSource.all,
    this.replaceQueueOnSearchPlay = true,
    required this.discoverySourceOrder,
    this.platformButtonOnLeft = false,
    this.bottomBarBehavior = BottomBarBehavior.always,
    required this.onlinePlaybackQualityWifi,
    required this.onlinePlaybackQualityCellular,
    required this.batchDownloadQuality,
    this.grooveShiftEnabled = false,
    this.iosDynamicIslandEnabled = true,
    required this.allowMixWithOthers,
    this.playerVolume = 1.0,
    this.outputGainDb = 0.0,
    this.bluetoothLyricLeadMs = kBluetoothLyricLeadDefaultMs,
    required this.bluetoothLyricEnabled,
    required this.bluetoothFullLyricEnabled,
    required this.bluetoothLyricNoticeSeen,
    required this.debugMode,
    this.minimizeToTray = true,
    this.desktopLyricsEnabled = false,
    this.desktopLyricsLocked = false,
    this.desktopLyricsWindowRect,
  });

  final String downloadDir;
  final DownloadFileNameFormat downloadFileNameFormat;
  final bool downloadGroupByArtist;
  final bool foliaModeEnabled;

  /// Folia 模式内选中的舞台样式 id（见 FoliaStageRegistry，如
  /// 'sonnet' 商籁）；未注册的 id 回落到首个已注册样式。
  final String foliaStyleId;

  /// Folia 模式内选中的背景 id（见 FoliaStageRegistry，如
  /// 'common' 通用背景）；未注册的 id 由舞台页回落到 'common'。
  final String foliaBackgroundId;

  final List<String> localMusicDirs;
  String get localMusicDir => localMusicDirs.first;

  /// 被「仅从本地列表移除」的歌曲路径（归一化后的存储位置）。扫描时按
  /// 路径键过滤，名单内文件不进本地库；本机设置，不参与跨设备同步。
  final List<String> ignoredLocalSongPaths;

  /// 与 [ignoredLocalSongPaths] 平行的展示信息（标题/歌手/位置），
  /// 供已忽略页辨认歌曲。旧版本写入的名单没有记录，对应条目为空缺，
  /// 页面回退到按路径解析。扫描过滤不消费这份数据。
  final List<IgnoredLocalSongRecord> ignoredLocalSongRecords;
  final bool useBuiltInSourceFilePicker;
  final ThemeMode themeMode;
  final Color themeSeed;
  final List<int> themePalette;
  final LiquidGlassMode liquidGlassMode;
  final GlassConfig glassConfig;
  bool get glassEnabled => liquidGlassMode != LiquidGlassMode.none;
  final bool playlistArtworkColorsEnabled;

  /// Whether the player backdrop animates its extracted colors. Off falls back
  /// to the static blurred-artwork backdrop.
  final bool flowingLightEnabled;
  final bool lyricViewBlurDisabled;
  final LyricAlignMode lyricAlignMode;

  /// 手机横屏歌词面板的对齐方式，与竖屏歌词页的 [lyricAlignMode]
  /// 相互独立、互不联动。本机设置，不参与跨设备同步。
  final LyricAlignMode lyricAlignModeLandscape;
  final bool squareAlbumCoverEnabled;
  final double lyricFontWeight;
  final double lyricFontSize;

  final bool autoPlayOnStartup;
  final bool skipStartupScreen;
  final bool checkForUpdatesOnStartup;

  /// 更新弹窗里被「忽略此版本」的版本号（tag）。只压住自动提示：
  /// 手动检查永远绕过，出现更新的版本时仍会重新提示。
  final String ignoredAppUpdateVersion;
  final NetworkAdapterMode networkAdapterMode;
  final Set<MusicSource> enabledSearchSources;
  final MusicSource defaultSearchSource;

  /// Applies to song search results in discovery, libraries and collections.
  final bool replaceQueueOnSearchPlay;
  final List<MusicSource> discoverySourceOrder;
  final bool platformButtonOnLeft;

  /// What the mini player and the floating dock do while a list scrolls.
  final BottomBarBehavior bottomBarBehavior;
  final OnlinePlaybackQuality onlinePlaybackQualityWifi;
  final OnlinePlaybackQuality onlinePlaybackQualityCellular;
  final OnlinePlaybackQuality batchDownloadQuality;

  /// 兼容旧引用：代表默认（WiFi）网络下的在线播放音质。
  /// 新代码应按当前网络类型选 wifi/cellular 字段，勿再依赖此 getter 做选档。
  OnlinePlaybackQuality get onlinePlaybackQuality => onlinePlaybackQualityWifi;

  /// Whether playback should avoid taking exclusive audio focus so other apps
  /// can continue playing at the same time.
  final bool grooveShiftEnabled;

  /// iOS 是否发布系统播放卡片（灵动岛与锁屏是同一张系统卡）。关闭后
  /// 自研通道与 audio_service 两条发布路径都停发，规避部分侧载机型
  /// 点卡误跳签名工具的问题。非 iOS 平台无此设置项。
  final bool iosDynamicIslandEnabled;
  final bool allowMixWithOthers;

  /// Playback gain in 0..1, applied to the BASS stream. Remembered so a level
  /// dialled in for a quiet Bluetooth path survives restarts.
  final double playerVolume;

  /// Extra output gain in dB (0..[kOutputGainMaxDb]), applied at the BASS FX
  /// gain stage on top of [playerVolume]. Lets a quiet Bluetooth/car path be
  /// lifted without touching the 0..1 user volume; 0 is a straight pass.
  final double outputGainDb;

  /// Bluetooth lyric lead in milliseconds (0..[kBluetoothLyricLeadMaxMs]).
  /// Only shifts the lyric line published to the Bluetooth media session
  /// (the car display lags the singing); the in-app lyrics and the
  /// lock-screen card line are unaffected.
  final int bluetoothLyricLeadMs;

  final bool bluetoothLyricEnabled;
  final bool bluetoothFullLyricEnabled;
  final bool bluetoothLyricNoticeSeen;
  final bool debugMode;

  /// 关闭窗口时最小化到托盘（Windows）。关掉则点 X 直接退出。
  final bool minimizeToTray;

  /// 桌面歌词窗口是否打开（Windows）。
  final bool desktopLyricsEnabled;

  /// 桌面歌词是否锁定（点透，只剩歌词行）。
  final bool desktopLyricsLocked;

  /// 桌面歌词窗口上次的矩形（落盘记住位置与尺寸）；null 表示未保存过。
  final DesktopLyricsWindowRect? desktopLyricsWindowRect;

  AppSettings copyWith({
    String? downloadDir,
    DownloadFileNameFormat? downloadFileNameFormat,
    bool? downloadGroupByArtist,
    bool? foliaModeEnabled,
    String? foliaStyleId,
    String? foliaBackgroundId,
    String? localMusicDir,
    List<String>? localMusicDirs,
    List<String>? ignoredLocalSongPaths,
    List<IgnoredLocalSongRecord>? ignoredLocalSongRecords,
    bool? useBuiltInSourceFilePicker,
    ThemeMode? themeMode,
    Color? themeSeed,
    List<int>? themePalette,
    LiquidGlassMode? liquidGlassMode,
    GlassConfig? glassConfig,
    bool? playlistArtworkColorsEnabled,
    bool? flowingLightEnabled,
    bool? lyricViewBlurDisabled,
    LyricAlignMode? lyricAlignMode,
    LyricAlignMode? lyricAlignModeLandscape,
    bool? squareAlbumCoverEnabled,
    double? lyricFontWeight,
    double? lyricFontSize,
    bool? autoPlayOnStartup,
    bool? skipStartupScreen,
    bool? checkForUpdatesOnStartup,
    String? ignoredAppUpdateVersion,
    NetworkAdapterMode? networkAdapterMode,
    Set<MusicSource>? enabledSearchSources,
    MusicSource? defaultSearchSource,
    bool? replaceQueueOnSearchPlay,
    List<MusicSource>? discoverySourceOrder,
    bool? platformButtonOnLeft,
    BottomBarBehavior? bottomBarBehavior,
    OnlinePlaybackQuality? onlinePlaybackQualityWifi,
    OnlinePlaybackQuality? onlinePlaybackQualityCellular,
    OnlinePlaybackQuality? batchDownloadQuality,
    bool? grooveShiftEnabled,
    bool? iosDynamicIslandEnabled,
    bool? allowMixWithOthers,
    double? playerVolume,
    double? outputGainDb,
    int? bluetoothLyricLeadMs,
    bool? bluetoothLyricEnabled,
    bool? bluetoothFullLyricEnabled,
    bool? bluetoothLyricNoticeSeen,
    bool? debugMode,
    bool? minimizeToTray,
    bool? desktopLyricsEnabled,
    bool? desktopLyricsLocked,
    DesktopLyricsWindowRect? desktopLyricsWindowRect,
  }) => AppSettings(
    downloadDir: downloadDir ?? this.downloadDir,
    downloadFileNameFormat:
        downloadFileNameFormat ?? this.downloadFileNameFormat,
    downloadGroupByArtist: downloadGroupByArtist ?? this.downloadGroupByArtist,
    foliaModeEnabled: foliaModeEnabled ?? this.foliaModeEnabled,
    foliaStyleId: foliaStyleId ?? this.foliaStyleId,
    foliaBackgroundId: foliaBackgroundId ?? this.foliaBackgroundId,
    localMusicDirs:
        localMusicDirs ??
        (localMusicDir != null ? [localMusicDir] : this.localMusicDirs),
    ignoredLocalSongPaths: ignoredLocalSongPaths ?? this.ignoredLocalSongPaths,
    ignoredLocalSongRecords:
        ignoredLocalSongRecords ?? this.ignoredLocalSongRecords,
    useBuiltInSourceFilePicker:
        useBuiltInSourceFilePicker ?? this.useBuiltInSourceFilePicker,
    themeMode: themeMode ?? this.themeMode,
    themeSeed: themeSeed ?? this.themeSeed,
    themePalette: themePalette ?? this.themePalette,
    liquidGlassMode: liquidGlassMode ?? this.liquidGlassMode,
    glassConfig: glassConfig ?? this.glassConfig,
    playlistArtworkColorsEnabled:
        playlistArtworkColorsEnabled ?? this.playlistArtworkColorsEnabled,
    flowingLightEnabled: flowingLightEnabled ?? this.flowingLightEnabled,
    lyricViewBlurDisabled: lyricViewBlurDisabled ?? this.lyricViewBlurDisabled,
    lyricAlignMode: lyricAlignMode ?? this.lyricAlignMode,
    lyricAlignModeLandscape:
        lyricAlignModeLandscape ?? this.lyricAlignModeLandscape,
    squareAlbumCoverEnabled:
        squareAlbumCoverEnabled ?? this.squareAlbumCoverEnabled,
    lyricFontWeight: lyricFontWeight ?? this.lyricFontWeight,
    lyricFontSize: lyricFontSize ?? this.lyricFontSize,
    autoPlayOnStartup: autoPlayOnStartup ?? this.autoPlayOnStartup,
    skipStartupScreen: skipStartupScreen ?? this.skipStartupScreen,
    checkForUpdatesOnStartup:
        checkForUpdatesOnStartup ?? this.checkForUpdatesOnStartup,
    ignoredAppUpdateVersion:
        ignoredAppUpdateVersion ?? this.ignoredAppUpdateVersion,
    networkAdapterMode: networkAdapterMode ?? this.networkAdapterMode,
    enabledSearchSources: enabledSearchSources ?? this.enabledSearchSources,
    defaultSearchSource: defaultSearchSource ?? this.defaultSearchSource,
    replaceQueueOnSearchPlay:
        replaceQueueOnSearchPlay ?? this.replaceQueueOnSearchPlay,
    discoverySourceOrder: discoverySourceOrder ?? this.discoverySourceOrder,
    platformButtonOnLeft: platformButtonOnLeft ?? this.platformButtonOnLeft,
    bottomBarBehavior: bottomBarBehavior ?? this.bottomBarBehavior,
    onlinePlaybackQualityWifi:
        onlinePlaybackQualityWifi ?? this.onlinePlaybackQualityWifi,
    onlinePlaybackQualityCellular:
        onlinePlaybackQualityCellular ?? this.onlinePlaybackQualityCellular,
    batchDownloadQuality: batchDownloadQuality ?? this.batchDownloadQuality,
    grooveShiftEnabled: grooveShiftEnabled ?? this.grooveShiftEnabled,
    iosDynamicIslandEnabled:
        iosDynamicIslandEnabled ?? this.iosDynamicIslandEnabled,
    allowMixWithOthers: allowMixWithOthers ?? this.allowMixWithOthers,
    playerVolume: playerVolume ?? this.playerVolume,
    outputGainDb: outputGainDb ?? this.outputGainDb,
    bluetoothLyricLeadMs: bluetoothLyricLeadMs ?? this.bluetoothLyricLeadMs,
    bluetoothLyricEnabled: bluetoothLyricEnabled ?? this.bluetoothLyricEnabled,
    bluetoothFullLyricEnabled:
        bluetoothFullLyricEnabled ?? this.bluetoothFullLyricEnabled,
    bluetoothLyricNoticeSeen:
        bluetoothLyricNoticeSeen ?? this.bluetoothLyricNoticeSeen,
    debugMode: debugMode ?? this.debugMode,
    minimizeToTray: minimizeToTray ?? this.minimizeToTray,
    desktopLyricsEnabled: desktopLyricsEnabled ?? this.desktopLyricsEnabled,
    desktopLyricsLocked: desktopLyricsLocked ?? this.desktopLyricsLocked,
    desktopLyricsWindowRect:
        desktopLyricsWindowRect ?? this.desktopLyricsWindowRect,
  );

  static const AppSettings fallback = AppSettings(
    downloadDir: kDefaultDownloadDir,
    localMusicDirs: [kDefaultDownloadDir],
    themeMode: ThemeMode.system,
    themeSeed: SeedPalette.defaultSeed,
    flowingLightEnabled: true,
    autoPlayOnStartup: false,
    skipStartupScreen: false,
    networkAdapterMode: NetworkAdapterMode.system,
    enabledSearchSources: kDefaultEnabledSearchSources,
    replaceQueueOnSearchPlay: true,
    discoverySourceOrder: kDefaultDiscoverySourceOrder,
    onlinePlaybackQualityWifi: OnlinePlaybackQuality.highest,
    onlinePlaybackQualityCellular: OnlinePlaybackQuality.highest,
    batchDownloadQuality: OnlinePlaybackQuality.highest,
    allowMixWithOthers: false,
    bluetoothLyricEnabled: false,
    bluetoothFullLyricEnabled: false,
    bluetoothLyricNoticeSeen: false,
    debugMode: false,
    minimizeToTray: true,
    desktopLyricsEnabled: false,
    desktopLyricsLocked: false,
  );
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override sharedPreferencesProvider before runApp');
});

/// 平台默认音乐扫描根目录。Android 用历史常量，iOS 在 main.dart 用
/// getApplicationDocumentsDirectory() 解析后 override。
final defaultMusicDirProvider = Provider<String>((ref) {
  return kDefaultDownloadDir;
});

/// 平台默认下载目录。iOS 默认为 Documents/PanghuMusic，与
/// download_service.dart 的兜底一致；iOS 在 main.dart override。
final defaultDownloadDirProvider = Provider<String>((ref) {
  return kDefaultDownloadDir;
});

class SettingsNotifier extends Notifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  AppSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    hydrateNetworkAdapterPreference(_prefs);
    SafStorage.loadLabels(_prefs);
    if (_prefs.containsKey(_kLegacyBaseUrlKey)) {
      unawaited(_prefs.remove(_kLegacyBaseUrlKey));
    }
    final defaultScanDir = ref.read(defaultMusicDirProvider);
    final defaultDownloadDir = ref.read(defaultDownloadDirProvider);
    final defaults = _migrateIosDirectories(
      _prefs,
      defaultScanDir,
      defaultDownloadDir,
    );
    final downloadDir = defaults.downloadDir;
    final onlineQuality = _migrateOnlinePlaybackQuality(_prefs);
    final enabledSearchSources = _migrateAddedSearchSources(
      _prefs,
      decodeEnabledSearchSources(
        _prefs.getStringList(_kEnabledSearchSourcesKey),
      ),
    );
    final defaultSearchSource = MusicSource.fromCode(
      _prefs.getString(_kDefaultSearchSourceKey) ?? 'all',
    );
    final checkForUpdatesOnStartup = _migrateAppUpdateStartupCheck(_prefs);
    return AppSettings(
      downloadDir: downloadDir,
      downloadFileNameFormat: DownloadFileNameFormat.fromCode(
        _prefs.getString(_kDownloadFileNameFormatKey),
      ),
      downloadGroupByArtist:
          _prefs.getBool(_kDownloadGroupByArtistKey) ?? false,
      foliaModeEnabled: _prefs.getBool(_kFoliaModeEnabledKey) ?? false,
      foliaStyleId: _prefs.getString(_kFoliaStyleIdKey) ?? 'sonnet',
      foliaBackgroundId: _prefs.getString(_kFoliaBackgroundIdKey) ?? 'common',
      localMusicDirs: _normalizeLocalMusicDirs(
        _prefs.getStringList(_kLocalMusicDirsKey) ??
            [_prefs.getString(_kLocalMusicDirKey) ?? defaults.scanDir],
        fallback: defaults.scanDir,
      ),
      ignoredLocalSongPaths: _normalizeIgnoredLocalSongPaths(
        _prefs.getStringList(_kLocalMusicIgnoredPathsKey) ?? const [],
      ),
      ignoredLocalSongRecords: _decodeIgnoredLocalSongRecords(
        _prefs.getString(_kLocalMusicIgnoredRecordsKey),
      ),
      useBuiltInSourceFilePicker:
          _prefs.getBool(_kUseBuiltInSourceFilePickerKey) ?? false,
      themeMode: _decodeThemeMode(_prefs.getString(_kThemeModeKey)),
      themeSeed: Color(
        _prefs.getInt(_kThemeSeedKey) ?? SeedPalette.defaultSeed.toARGB32(),
      ),
      themePalette: List<int>.unmodifiable({
        ...(_prefs
                    .getStringList(_kThemePaletteKey)
                    ?.map(int.tryParse)
                    .whereType<int>() ??
                SeedPalette.defaultColors)
            .where((color) => color >= 0 && color <= 0xFFFFFFFF),
        if (!_prefs.containsKey(_kThemePaletteKey) &&
            _prefs.containsKey(_kThemeSeedKey))
          _prefs.getInt(_kThemeSeedKey)!,
      }),
      glassConfig: GlassConfig.decode(_prefs.getString(_kGlassConfigKey)),
      liquidGlassMode: LiquidGlassMode.fromCode(
        _prefs.getString(_kLiquidGlassModeKey),
      ),
      playlistArtworkColorsEnabled:
          _prefs.getBool(_kPlaylistArtworkColorsEnabledKey) ?? true,
      flowingLightEnabled: _prefs.getBool(_kFlowingLightEnabledKey) ?? true,
      lyricViewBlurDisabled:
          _prefs.getBool(_kLyricViewBlurDisabledKey) ?? false,
      lyricAlignMode: LyricAlignMode.fromCode(
        _prefs.getString(_kLyricAlignModeKey),
      ),
      lyricAlignModeLandscape: LyricAlignMode.fromCode(
        _prefs.getString(_kLyricAlignModeLandscapeKey),
      ),
      squareAlbumCoverEnabled:
          _prefs.getBool(_kSquareAlbumCoverEnabledKey) ?? false,
      lyricFontWeight: _validLyricFontWeight(_prefs.get(_kLyricFontWeightKey))
          ? normalizeLyricFontWeight(
              (_prefs.get(_kLyricFontWeightKey) as num).toDouble(),
            )
          : kLyricFontWeightDefault,
      lyricFontSize: _validLyricFontSize(_prefs.get(_kLyricFontSizeKey))
          ? normalizeLyricFontSize(
              (_prefs.get(_kLyricFontSizeKey) as num).toDouble(),
            )
          : kLyricFontSizeDefault,
      autoPlayOnStartup: _prefs.getBool(_kAutoPlayOnStartupKey) ?? false,
      skipStartupScreen: _prefs.getBool(_kSkipStartupScreenKey) ?? false,
      checkForUpdatesOnStartup: checkForUpdatesOnStartup,
      ignoredAppUpdateVersion:
          _prefs.getString(_kIgnoredAppUpdateVersionKey) ?? '',
      networkAdapterMode: NetworkAdapterPreference.current,
      enabledSearchSources: enabledSearchSources,
      defaultSearchSource: enabledSearchSources.contains(defaultSearchSource)
          ? defaultSearchSource
          : MusicSource.all,
      replaceQueueOnSearchPlay:
          _prefs.getBool(_kReplaceQueueOnSearchPlayKey) ?? true,
      discoverySourceOrder: decodeDiscoverySourceOrder(
        _prefs.getStringList(_kDiscoverySourceOrderKey),
      ),
      platformButtonOnLeft: _prefs.getBool(_kPlatformButtonOnLeftKey) ?? false,
      bottomBarBehavior: BottomBarBehavior.fromCode(
        _prefs.getString(_kBottomBarBehaviorKey),
      ),
      onlinePlaybackQualityWifi: onlineQuality.wifi,
      onlinePlaybackQualityCellular: onlineQuality.cellular,
      batchDownloadQuality: OnlinePlaybackQuality.fromCode(
        _prefs.getString(_kBatchDownloadQualityKey),
      ),
      grooveShiftEnabled: _prefs.getBool(_kGrooveShiftEnabledKey) ?? false,
      allowMixWithOthers: readAllowMixWithOthersPreference(_prefs),
      iosDynamicIslandEnabled:
          _prefs.getBool(_kIosDynamicIslandEnabledKey) ?? true,
      playerVolume: (_prefs.getDouble(_kPlayerVolumeKey) ?? 1.0).clamp(
        0.0,
        1.0,
      ),
      outputGainDb: normalizeOutputGainDb(
        _prefs.getDouble(_kOutputGainDbKey) ?? 0,
      ),
      bluetoothLyricLeadMs: normalizeBluetoothLyricLeadMs(
        _prefs.getInt(_kBluetoothLyricLeadMsKey) ??
            kBluetoothLyricLeadDefaultMs,
      ),
      bluetoothLyricEnabled:
          _prefs.getBool(_kBluetoothLyricEnabledKey) ?? false,
      bluetoothFullLyricEnabled:
          _prefs.getBool(_kBluetoothFullLyricEnabledKey) ?? false,
      bluetoothLyricNoticeSeen:
          _prefs.getBool(_kBluetoothLyricNoticeSeenKey) ?? false,
      debugMode: _prefs.getBool(_kDebugModeKey) ?? false,
      minimizeToTray: _prefs.getBool(_kMinimizeToTrayKey) ?? true,
      desktopLyricsEnabled:
          _prefs.getBool(_kDesktopLyricsEnabledKey) ?? false,
      desktopLyricsLocked: _prefs.getBool(_kDesktopLyricsLockedKey) ?? false,
      desktopLyricsWindowRect: DesktopLyricsWindowRect.decode(
        _prefs.getString(_kDesktopLyricsWindowRectKey),
      ),
    );
  }

  Future<void> setDownloadDir(String value) async {
    final previousLocalPath = await SafStorage.resolveLocalPath(
      state.downloadDir,
      requireReadable: false,
    );
    final nextLocalPath = await SafStorage.resolveLocalPath(
      value,
      requireReadable: false,
    );
    final localMusicFollowsDownload =
        state.localMusicDirs.length == 1 &&
        (normalizeStorageLocation(state.localMusicDir) ==
                normalizeStorageLocation(state.downloadDir) ||
            (previousLocalPath != null &&
                normalizeStorageLocation(state.localMusicDir) ==
                    normalizeStorageLocation(previousLocalPath)));
    await _prefs.setString(_kDownloadDirKey, value);
    if (localMusicFollowsDownload && nextLocalPath != null) {
      final directories = _normalizeLocalMusicDirs([
        nextLocalPath,
      ], fallback: nextLocalPath);
      await _persistLocalMusicDirs(directories);
      state = state.copyWith(downloadDir: value, localMusicDirs: directories);
    } else {
      state = state.copyWith(downloadDir: value);
    }
  }

  Future<void> setDownloadFileNameFormat(DownloadFileNameFormat format) async {
    await _prefs.setString(_kDownloadFileNameFormatKey, format.code);
    state = state.copyWith(downloadFileNameFormat: format);
  }

  Future<void> setDownloadGroupByArtist(bool value) async {
    await _prefs.setBool(_kDownloadGroupByArtistKey, value);
    state = state.copyWith(downloadGroupByArtist: value);
  }

  Future<void> setFoliaModeEnabled(bool enabled) async {
    await _prefs.setBool(_kFoliaModeEnabledKey, enabled);
    state = state.copyWith(foliaModeEnabled: enabled);
  }

  /// 切换 Folia 模式内的舞台样式（按 id，未注册的 id 由舞台页
  /// 回落到首个已注册样式）。伪 id `'random'` 表示随机模式：
  /// 切歌时由舞台页从已注册样式里随机抽一个（与当前的不同），
  /// 选具体样式即退出随机模式。
  Future<void> setFoliaStyleId(String id) async {
    await _prefs.setString(_kFoliaStyleIdKey, id);
    state = state.copyWith(foliaStyleId: id);
  }

  /// 切换 Folia 模式内的背景（按 id，未注册的 id 由舞台页
  /// 回落到 'common'）。
  Future<void> setFoliaBackgroundId(String id) async {
    await _prefs.setString(_kFoliaBackgroundIdKey, id);
    state = state.copyWith(foliaBackgroundId: id);
  }

  Future<void> setIosDynamicIslandEnabled(bool value) async {
    await _prefs.setBool(_kIosDynamicIslandEnabledKey, value);
    state = state.copyWith(iosDynamicIslandEnabled: value);
  }

  Future<void> setLocalMusicDir(String value) => setLocalMusicDirs([value]);

  Future<void> setLocalMusicDirs(List<String> values) async {
    final directories = _normalizeLocalMusicDirs(
      values,
      fallback: state.downloadDir,
    );
    await _persistLocalMusicDirs(directories);
    state = state.copyWith(localMusicDirs: directories);
  }

  Future<void> _persistLocalMusicDirs(List<String> directories) async {
    await _prefs.setStringList(_kLocalMusicDirsKey, directories);
    await _prefs.setString(_kLocalMusicDirKey, directories.first);
  }

  static List<String> _normalizeLocalMusicDirs(
    List<String> values, {
    required String fallback,
  }) {
    final directories = <String>[];
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) continue;
      final directory = normalizeStorageLocation(trimmed);
      if (directories.any((existing) => existing == directory)) {
        continue;
      }
      directories.add(directory);
    }
    if (directories.isEmpty) {
      // fallback 由调用方传入，iOS 上是运行时解析出的默认目录；不再写死 Android 路径。
      directories.add(normalizeStorageLocation(fallback.trim()));
    }
    return List.unmodifiable(directories);
  }

  static List<String> _normalizeIgnoredLocalSongPaths(List<String> values) {
    final paths = <String>[];
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) continue;
      final path = normalizeStorageLocation(trimmed);
      if (!paths.contains(path)) paths.add(path);
    }
    return List.unmodifiable(paths);
  }

  /// 把歌曲加入忽略名单：文件保留，之后扫描不再把它们收进本地库。
  Future<void> ignoreLocalSongPaths(Iterable<String> paths) async {
    final merged = _normalizeIgnoredLocalSongPaths([
      ...state.ignoredLocalSongPaths,
      ...paths,
    ]);
    if (merged.length == state.ignoredLocalSongPaths.length) return;
    await _prefs.setStringList(_kLocalMusicIgnoredPathsKey, merged);
    state = state.copyWith(ignoredLocalSongPaths: merged);
  }

  /// 与 [ignoreLocalSongPaths] 相同，但同时带上展示信息（标题/歌手/
  /// 位置），供已忽略页辨认歌曲。路径集合的语义与合并规则不变。
  Future<void> ignoreLocalSongs(
    Iterable<IgnoredLocalSongRecord> records,
  ) async {
    final incoming = <String, IgnoredLocalSongRecord>{};
    for (final record in records) {
      final trimmed = record.path.trim();
      if (trimmed.isEmpty) continue;
      final path = normalizeStorageLocation(trimmed);
      incoming[path] = IgnoredLocalSongRecord(
        path: path,
        title: record.title.trim(),
        singer: record.singer.trim(),
        location: record.location.trim(),
      );
    }
    if (incoming.isEmpty) return;
    final mergedPaths = _normalizeIgnoredLocalSongPaths([
      ...state.ignoredLocalSongPaths,
      ...incoming.keys,
    ]);
    final mergedRecords = <String, IgnoredLocalSongRecord>{
      for (final record in state.ignoredLocalSongRecords)
        record.path: record,
      ...incoming,
    };
    final nextRecords = List<IgnoredLocalSongRecord>.unmodifiable([
      for (final path in mergedPaths)
        if (mergedRecords.containsKey(path)) mergedRecords[path]!,
    ]);
    final pathsChanged =
        mergedPaths.length != state.ignoredLocalSongPaths.length;
    final recordsChanged =
        nextRecords.length != state.ignoredLocalSongRecords.length ||
        nextRecords.any(
          (record) => !state.ignoredLocalSongRecords.contains(record),
        );
    if (!pathsChanged && !recordsChanged) return;
    if (pathsChanged) {
      await _prefs.setStringList(_kLocalMusicIgnoredPathsKey, mergedPaths);
    }
    if (recordsChanged) {
      await _prefs.setString(
        _kLocalMusicIgnoredRecordsKey,
        _encodeIgnoredLocalSongRecords(nextRecords),
      );
    }
    state = state.copyWith(
      ignoredLocalSongPaths: mergedPaths,
      ignoredLocalSongRecords: nextRecords,
    );
  }

  /// 把歌曲移出忽略名单；调用方随后触发重扫，歌曲才回到本地列表。
  Future<void> unignoreLocalSongPaths(Iterable<String> paths) async {
    final removed = {
      for (final path in paths)
        if (path.trim().isNotEmpty) normalizeStorageLocation(path.trim()),
    };
    if (removed.isEmpty) return;
    final remaining = state.ignoredLocalSongPaths
        .where((path) => !removed.contains(path))
        .toList();
    if (remaining.length == state.ignoredLocalSongPaths.length) return;
    await _prefs.setStringList(_kLocalMusicIgnoredPathsKey, remaining);
    final remainingRecords = List<IgnoredLocalSongRecord>.unmodifiable(
      state.ignoredLocalSongRecords.where(
        (record) => !removed.contains(record.path),
      ),
    );
    if (remainingRecords.length != state.ignoredLocalSongRecords.length) {
      await _prefs.setString(
        _kLocalMusicIgnoredRecordsKey,
        _encodeIgnoredLocalSongRecords(remainingRecords),
      );
    }
    state = state.copyWith(
      ignoredLocalSongPaths: List.unmodifiable(remaining),
      ignoredLocalSongRecords: remainingRecords,
    );
  }

  Future<void> setUseBuiltInSourceFilePicker(bool value) async {
    await _prefs.setBool(_kUseBuiltInSourceFilePickerKey, value);
    state = state.copyWith(useBuiltInSourceFilePicker: value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_kThemeModeKey, _encodeThemeMode(mode));
  }

  Future<void> setThemeSeed(Color color) async {
    await _prefs.setInt(_kThemeSeedKey, color.toARGB32());
    state = state.copyWith(themeSeed: color);
  }

  Future<void> selectThemeColor(Color color) async {
    await _prefs.setInt(_kThemeSeedKey, color.toARGB32());
    state = state.copyWith(themeSeed: color);
  }

  Future<void> saveThemeColor(Color color, {int? replacing}) async {
    final argb = color.toARGB32();
    final palette = [...state.themePalette];
    final index = replacing == null ? -1 : palette.indexOf(replacing);
    if (index >= 0) palette.removeAt(index);
    if (!palette.contains(argb)) {
      palette.insert(index < 0 ? palette.length : index, argb);
    }
    await _prefs.setStringList(
      _kThemePaletteKey,
      palette.map((value) => value.toString()).toList(),
    );
    state = state.copyWith(themePalette: List<int>.unmodifiable(palette));
    if (replacing == null || replacing == state.themeSeed.toARGB32()) {
      await selectThemeColor(color);
    }
  }

  Future<void> deleteThemeColor(int color) async {
    final palette = state.themePalette
        .where((value) => value != color)
        .toList();
    await _prefs.setStringList(
      _kThemePaletteKey,
      palette.map((value) => value.toString()).toList(),
    );
    state = state.copyWith(themePalette: List<int>.unmodifiable(palette));
    if (state.themeSeed.toARGB32() == color) {
      await selectThemeColor(SeedPalette.defaultSeed);
    }
  }

  Future<void> resetThemeColors() async {
    await _prefs.remove(_kThemePaletteKey);
    state = state.copyWith(themePalette: SeedPalette.defaultColors);
    await selectThemeColor(SeedPalette.defaultSeed);
  }

  /// 玻璃总开关。画质固定 ultra：开=ultra、关=none。
  Future<void> setGlassEnabled(bool value) =>
      setLiquidGlassMode(value ? LiquidGlassMode.ultra : LiquidGlassMode.none);

  Future<void> setGlassConfig(GlassConfig config) async {
    await _prefs.setString(_kGlassConfigKey, config.encode());
    state = state.copyWith(glassConfig: config);
  }

  Future<void> setGlassAppearance(GlassAppearance appearance) =>
      setGlassConfig(state.glassConfig.copyWith(appearance: appearance));

  Future<void> setGlassSettingsForTab(
    GlassAppearance tab,
    GlassSettings settings,
  ) => setGlassConfig(
    state.glassConfig.copyWith(
      tabs: state.glassConfig.tabs.withAppearance(tab, settings),
    ),
  );

  Future<void> setLiquidGlassMode(LiquidGlassMode mode) async {
    await _prefs.setString(_kLiquidGlassModeKey, mode.code);
    state = state.copyWith(liquidGlassMode: mode);
  }

  Future<void> setPlaylistArtworkColorsEnabled(bool value) async {
    await _prefs.setBool(_kPlaylistArtworkColorsEnabledKey, value);
    state = state.copyWith(playlistArtworkColorsEnabled: value);
  }

  Future<void> setFlowingLightEnabled(bool value) async {
    await _prefs.setBool(_kFlowingLightEnabledKey, value);
    state = state.copyWith(flowingLightEnabled: value);
  }

  Future<void> setLyricViewBlurDisabled(bool value) async {
    await _prefs.setBool(_kLyricViewBlurDisabledKey, value);
    state = state.copyWith(lyricViewBlurDisabled: value);
  }

  Future<void> setLyricAlignMode(LyricAlignMode mode) async {
    await _prefs.setString(_kLyricAlignModeKey, mode.code);
    state = state.copyWith(lyricAlignMode: mode);
  }

  Future<void> setLyricAlignModeLandscape(LyricAlignMode mode) async {
    await _prefs.setString(_kLyricAlignModeLandscapeKey, mode.code);
    state = state.copyWith(lyricAlignModeLandscape: mode);
  }

  Future<void> setSquareAlbumCoverEnabled(bool value) async {
    await _prefs.setBool(_kSquareAlbumCoverEnabledKey, value);
    state = state.copyWith(squareAlbumCoverEnabled: value);
  }

  static bool _validLyricFontWeight(Object? value) =>
      value is num &&
      value.isFinite &&
      value >= kLyricFontWeightMin &&
      value <= kLyricFontWeightMax;

  static bool _validLyricFontSize(Object? value) =>
      value is num &&
      value.isFinite &&
      value >= kLyricFontSizeMin &&
      value <= kLyricFontSizeMax;

  Future<void> setLyricFontStyle({
    required double weight,
    required double size,
  }) async {
    if (!_validLyricFontWeight(weight) || !_validLyricFontSize(size)) {
      throw ArgumentError('歌词字体粗细或大小超出范围');
    }
    final nextWeight = normalizeLyricFontWeight(weight);
    final nextSize = normalizeLyricFontSize(size);
    if (state.lyricFontWeight == nextWeight &&
        state.lyricFontSize == nextSize) {
      return;
    }
    state = state.copyWith(
      lyricFontWeight: nextWeight,
      lyricFontSize: nextSize,
    );
    await _prefs.setDouble(_kLyricFontWeightKey, nextWeight);
    await _prefs.setDouble(_kLyricFontSizeKey, nextSize);
  }

  Future<void> setAutoPlayOnStartup(bool value) async {
    await _prefs.setBool(_kAutoPlayOnStartupKey, value);
    state = state.copyWith(autoPlayOnStartup: value);
  }

  Future<void> setSkipStartupScreen(bool value) async {
    await _prefs.setBool(_kSkipStartupScreenKey, value);
    state = state.copyWith(skipStartupScreen: value);
  }

  Future<void> setCheckForUpdatesOnStartup(bool value) async {
    await _prefs.setBool(_kCheckForUpdatesOnStartupKey, value);
    state = state.copyWith(checkForUpdatesOnStartup: value);
  }

  Future<void> setIgnoredAppUpdateVersion(String value) async {
    await _prefs.setString(_kIgnoredAppUpdateVersionKey, value);
    state = state.copyWith(ignoredAppUpdateVersion: value);
  }

  Map<String, dynamic> exportAppearanceForSync() => {
    'themeMode': _encodeThemeMode(state.themeMode),
    'themeSeedArgb': state.themeSeed.toARGB32(),
    'themePalette': state.themePalette,
    'glassConfig': state.glassConfig.encode(),
    'liquidGlassMode': state.liquidGlassMode.code,
    'playlistArtworkColorsEnabled': state.playlistArtworkColorsEnabled,
    'flowingLightEnabled': state.flowingLightEnabled,
    'iosDynamicIslandEnabled': state.iosDynamicIslandEnabled,
    'lyricViewBlurDisabled': state.lyricViewBlurDisabled,
    'lyricAlignMode': state.lyricAlignMode.code,
    'squareAlbumCoverEnabled': state.squareAlbumCoverEnabled,
    'lyricFontWeight': state.lyricFontWeight,
    'lyricFontSize': state.lyricFontSize,
  };

  Future<void> applyAppearanceFromSync(Object value) async {
    if (value is! Map) throw const FormatException('云端外观设置格式无效');
    final json = Map<String, dynamic>.from(value);
    final rawMode = json['themeMode'];
    final rawSeed = json['themeSeedArgb'];
    // 旧备份里的 colorStyle / useDynamicColor 键一并忽略（这两项已移除）。
    if (rawMode is! String ||
        rawSeed is! int ||
        rawSeed < 0 ||
        rawSeed > 0xFFFFFFFF) {
      throw const FormatException('云端外观设置不完整');
    }
    if (!const {'system', 'light', 'dark'}.contains(rawMode)) {
      throw const FormatException('云端主题模式无效');
    }

    // 玻璃配置是单 JSON blob；非法类型直接拒绝，内容缺字段在 decode 里回退默认。
    final rawGlassConfig = json['glassConfig'];
    if (rawGlassConfig != null && rawGlassConfig is! String) {
      throw const FormatException('云端玻璃设置无效');
    }

    // flowingLightEnabled 同样是后加字段，缺失时保留本机开关。
    final rawFlowingLight = json['flowingLightEnabled'];
    final bool? syncedFlowingLight;
    if (rawFlowingLight == null) {
      syncedFlowingLight = null;
    } else if (rawFlowingLight is bool) {
      syncedFlowingLight = rawFlowingLight;
    } else {
      throw const FormatException('云端流光设置无效');
    }

    // iosDynamicIslandEnabled 同样是后加字段，缺失时保留本机开关。
    final rawIosDynamicIsland = json['iosDynamicIslandEnabled'];
    final bool? syncedIosDynamicIsland;
    if (rawIosDynamicIsland == null) {
      syncedIosDynamicIsland = null;
    } else if (rawIosDynamicIsland is bool) {
      syncedIosDynamicIsland = rawIosDynamicIsland;
    } else {
      throw const FormatException('云端灵动岛设置无效');
    }

    final rawLyricBlurDisabled = json['lyricViewBlurDisabled'];
    if (json.containsKey('lyricViewBlurDisabled') &&
        rawLyricBlurDisabled is! bool) {
      throw const FormatException('云端歌词视图模糊设置无效');
    }
    final rawSquareCover = json['squareAlbumCoverEnabled'];
    if (json.containsKey('squareAlbumCoverEnabled') &&
        rawSquareCover is! bool) {
      throw const FormatException('云端专辑封面设置无效');
    }

    final rawGlass = json['liquidGlassMode'];
    if (rawGlass != null &&
        (rawGlass is! String ||
            !LiquidGlassMode.values.any((mode) => mode.code == rawGlass))) {
      throw const FormatException('云端液态玻璃设置无效');
    }
    final syncedGlass = rawGlass == null
        ? state.liquidGlassMode
        : LiquidGlassMode.fromCode(rawGlass as String);
    // lyricAlignMode 同样是后加字段，缺失时保留本机选择。
    final rawLyricAlign = json['lyricAlignMode'];
    if (rawLyricAlign != null &&
        (rawLyricAlign is! String ||
            !LyricAlignMode.values.any((mode) => mode.code == rawLyricAlign))) {
      throw const FormatException('云端歌词对齐设置无效');
    }
    final syncedLyricAlign = rawLyricAlign == null
        ? state.lyricAlignMode
        : LyricAlignMode.fromCode(rawLyricAlign as String);
    final rawPalette = json['themePalette'];
    if (rawPalette != null &&
        (rawPalette is! List ||
            rawPalette.any(
              (color) => color is! int || color < 0 || color > 0xFFFFFFFF,
            ))) {
      throw const FormatException('云端主题颜色列表无效');
    }
    final syncedPalette = List<int>.unmodifiable({
      ...(rawPalette == null
          ? state.themePalette
          : (rawPalette as List).cast<int>()),
      rawSeed,
    });
    // Old backups may contain customTheme. Ignore the retired editor settings.

    final rawLyricWeight = json['lyricFontWeight'];
    if (json.containsKey('lyricFontWeight') &&
        !_validLyricFontWeight(rawLyricWeight)) {
      throw const FormatException('云端歌词字体粗细无效');
    }
    final syncedLyricWeight = rawLyricWeight == null
        ? null
        : normalizeLyricFontWeight((rawLyricWeight as num).toDouble());
    final rawLyricSize = json['lyricFontSize'];
    if (json.containsKey('lyricFontSize') &&
        !_validLyricFontSize(rawLyricSize)) {
      throw const FormatException('云端歌词字体大小无效');
    }
    final syncedLyricSize = rawLyricSize == null
        ? null
        : normalizeLyricFontSize((rawLyricSize as num).toDouble());
    final rawPlaylistColors = json['playlistArtworkColorsEnabled'];
    if (json.containsKey('playlistArtworkColorsEnabled') &&
        rawPlaylistColors is! bool) {
      throw const FormatException('云端歌单动态配色设置无效');
    }
    final syncedPlaylistColors =
        rawPlaylistColors as bool? ?? state.playlistArtworkColorsEnabled;

    final next = state.copyWith(
      themeMode: _decodeThemeMode(rawMode),
      themeSeed: Color(rawSeed),
      themePalette: syncedPalette,
      glassConfig: rawGlassConfig == null
          ? state.glassConfig
          : GlassConfig.decode(rawGlassConfig as String),
      liquidGlassMode: syncedGlass,
      playlistArtworkColorsEnabled: syncedPlaylistColors,
      flowingLightEnabled: syncedFlowingLight,
      iosDynamicIslandEnabled: syncedIosDynamicIsland,
      lyricAlignMode: syncedLyricAlign,
      lyricViewBlurDisabled: rawLyricBlurDisabled as bool?,
      squareAlbumCoverEnabled: rawSquareCover as bool?,
      lyricFontWeight: syncedLyricWeight,
      lyricFontSize: syncedLyricSize,
    );
    await _prefs.setString(_kThemeModeKey, rawMode);
    await _prefs.setInt(_kThemeSeedKey, rawSeed);
    await _prefs.setStringList(
      _kThemePaletteKey,
      syncedPalette.map((color) => color.toString()).toList(),
    );
    if (rawGlassConfig != null) {
      await _prefs.setString(_kGlassConfigKey, rawGlassConfig as String);
    }
    if (syncedFlowingLight != null) {
      await _prefs.setBool(_kFlowingLightEnabledKey, syncedFlowingLight);
    }
    if (syncedIosDynamicIsland != null) {
      await _prefs.setBool(
        _kIosDynamicIslandEnabledKey,
        syncedIosDynamicIsland,
      );
    }
    if (rawLyricBlurDisabled != null) {
      await _prefs.setBool(_kLyricViewBlurDisabledKey, rawLyricBlurDisabled);
    }
    if (rawSquareCover != null) {
      await _prefs.setBool(_kSquareAlbumCoverEnabledKey, rawSquareCover);
    }
    if (syncedLyricWeight != null) {
      await _prefs.setDouble(_kLyricFontWeightKey, syncedLyricWeight);
    }
    if (syncedLyricSize != null) {
      await _prefs.setDouble(_kLyricFontSizeKey, syncedLyricSize);
    }
    await _prefs.setString(_kLiquidGlassModeKey, syncedGlass.code);
    await _prefs.setString(_kLyricAlignModeKey, syncedLyricAlign.code);
    await _prefs.setBool(
      _kPlaylistArtworkColorsEnabledKey,
      syncedPlaylistColors,
    );
    state = next;
  }

  Future<void> setNetworkAdapterMode(NetworkAdapterMode mode) async {
    NetworkAdapterPreference.current = mode;
    await _prefs.setString(_kNetworkAdapterModeKey, mode.code);
    state = state.copyWith(networkAdapterMode: mode);
  }

  Future<bool> setSearchSourceEnabled(MusicSource source, bool enabled) async {
    if (!kManageableSearchSources.contains(source)) return false;
    final next = {...state.enabledSearchSources};
    enabled ? next.add(source) : next.remove(source);
    if (next.isEmpty) return false;

    final ordered = {
      for (final candidate in kManageableSearchSources)
        if (next.contains(candidate)) candidate,
    };
    await _prefs.setStringList(
      _kEnabledSearchSourcesKey,
      ordered.map((candidate) => candidate.code).toList(growable: false),
    );
    final defaultSource = ordered.contains(state.defaultSearchSource)
        ? state.defaultSearchSource
        : MusicSource.all;
    if (defaultSource != state.defaultSearchSource) {
      await _prefs.setString(_kDefaultSearchSourceKey, defaultSource.code);
    }
    state = state.copyWith(
      enabledSearchSources: Set<MusicSource>.unmodifiable(ordered),
      defaultSearchSource: defaultSource,
    );
    return true;
  }

  Future<void> setDefaultSearchSource(MusicSource source) async {
    if (source != MusicSource.all &&
        !state.enabledSearchSources.contains(source)) {
      return;
    }
    await _prefs.setString(_kDefaultSearchSourceKey, source.code);
    state = state.copyWith(defaultSearchSource: source);
  }

  Future<void> setDiscoverySourceOrder(Iterable<MusicSource> sources) async {
    final order = normalizeDiscoverySourceOrder(sources);
    await _prefs.setStringList(
      _kDiscoverySourceOrderKey,
      order.map((source) => source.code).toList(growable: false),
    );
    state = state.copyWith(discoverySourceOrder: order);
  }

  Future<void> setReplaceQueueOnSearchPlay(bool value) async {
    await _prefs.setBool(_kReplaceQueueOnSearchPlayKey, value);
    state = state.copyWith(replaceQueueOnSearchPlay: value);
  }

  Future<void> setPlatformButtonOnLeft(bool value) async {
    state = state.copyWith(platformButtonOnLeft: value);
    await _prefs.setBool(_kPlatformButtonOnLeftKey, value);
  }

  Future<void> setBottomBarBehavior(BottomBarBehavior behavior) async {
    state = state.copyWith(bottomBarBehavior: behavior);
    await _prefs.setString(_kBottomBarBehaviorKey, behavior.code);
  }

  Future<void> setOnlinePlaybackQualityWifi(
    OnlinePlaybackQuality quality,
  ) async {
    await _prefs.setString(_kOnlinePlaybackQualityWifiKey, quality.code);
    state = state.copyWith(onlinePlaybackQualityWifi: quality);
  }

  Future<void> setOnlinePlaybackQualityCellular(
    OnlinePlaybackQuality quality,
  ) async {
    await _prefs.setString(_kOnlinePlaybackQualityCellularKey, quality.code);
    state = state.copyWith(onlinePlaybackQualityCellular: quality);
  }

  /// 兼容旧引用：等价于设置 WiFi 档。新代码按网络用上面两个方法。
  Future<void> setOnlinePlaybackQuality(OnlinePlaybackQuality quality) =>
      setOnlinePlaybackQualityWifi(quality);

  Future<void> setBatchDownloadQuality(OnlinePlaybackQuality quality) async {
    await _prefs.setString(_kBatchDownloadQualityKey, quality.code);
    state = state.copyWith(batchDownloadQuality: quality);
  }

  Future<void> setGrooveShiftEnabled(bool value) async {
    await _prefs.setBool(_kGrooveShiftEnabledKey, value);
    state = state.copyWith(grooveShiftEnabled: value);
  }

  Future<void> setAllowMixWithOthers(bool value) async {
    await _prefs.setBool(_kAllowMixWithOthersKey, value);
    state = state.copyWith(allowMixWithOthers: value);
  }

  Future<void> setPlayerVolume(double value) async {
    final volume = value.clamp(0.0, 1.0);
    await _prefs.setDouble(_kPlayerVolumeKey, volume);
    state = state.copyWith(playerVolume: volume);
  }

  Future<void> setOutputGainDb(double value) async {
    final gainDb = normalizeOutputGainDb(value);
    await _prefs.setDouble(_kOutputGainDbKey, gainDb);
    state = state.copyWith(outputGainDb: gainDb);
  }

  Future<void> setBluetoothLyricLeadMs(int value) async {
    final leadMs = normalizeBluetoothLyricLeadMs(value);
    await _prefs.setInt(_kBluetoothLyricLeadMsKey, leadMs);
    state = state.copyWith(bluetoothLyricLeadMs: leadMs);
  }

  Future<void> setBluetoothLyricEnabled(bool value) async {
    await _prefs.setBool(_kBluetoothLyricEnabledKey, value);
    state = state.copyWith(bluetoothLyricEnabled: value);
  }

  Future<void> setBluetoothFullLyricEnabled(bool value) async {
    await _prefs.setBool(_kBluetoothFullLyricEnabledKey, value);
    state = state.copyWith(bluetoothFullLyricEnabled: value);
  }

  Future<void> markBluetoothLyricNoticeSeen() async {
    if (state.bluetoothLyricNoticeSeen) return;
    await _prefs.setBool(_kBluetoothLyricNoticeSeenKey, true);
    state = state.copyWith(bluetoothLyricNoticeSeen: true);
  }

  Future<void> setDebugMode(bool value) async {
    await _prefs.setBool(_kDebugModeKey, value);
    state = state.copyWith(debugMode: value);
  }

  Future<void> setMinimizeToTray(bool value) async {
    await _prefs.setBool(_kMinimizeToTrayKey, value);
    state = state.copyWith(minimizeToTray: value);
  }

  Future<void> setDesktopLyricsEnabled(bool value) async {
    await _prefs.setBool(_kDesktopLyricsEnabledKey, value);
    state = state.copyWith(desktopLyricsEnabled: value);
  }

  Future<void> setDesktopLyricsLocked(bool value) async {
    await _prefs.setBool(_kDesktopLyricsLockedKey, value);
    state = state.copyWith(desktopLyricsLocked: value);
  }

  Future<void> setDesktopLyricsWindowRect(
    DesktopLyricsWindowRect rect,
  ) async {
    await _prefs.setString(_kDesktopLyricsWindowRectKey, rect.encode());
    state = state.copyWith(desktopLyricsWindowRect: rect);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

bool readAllowMixWithOthersPreference(SharedPreferences preferences) =>
    preferences.getBool(_kAllowMixWithOthersKey) ?? false;

String _encodeThemeMode(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return 'system';
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
  }
}

ThemeMode _decodeThemeMode(String? raw) {
  switch (raw) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

void hydrateNetworkAdapterPreference(SharedPreferences prefs) {
  NetworkAdapterPreference.current = NetworkAdapterMode.fromCode(
    prefs.getString(_kNetworkAdapterModeKey),
  );
}

Set<MusicSource> decodeEnabledSearchSources(List<String>? codes) {
  if (codes == null) return kDefaultEnabledSearchSources;
  final decoded = <MusicSource>{};
  for (final code in codes) {
    final source = MusicSource.tryFromCode(code);
    if (source != null && kManageableSearchSources.contains(source)) {
      decoded.add(source);
    }
  }
  if (decoded.isEmpty) return kDefaultEnabledSearchSources;
  return Set<MusicSource>.unmodifiable({
    for (final source in kManageableSearchSources)
      if (decoded.contains(source)) source,
  });
}

/// 新旧在线播放音质设置的迁移结果（内存值），prefs 异步落盘。
class _OnlineQuality {
  const _OnlineQuality({required this.wifi, required this.cellular});
  final OnlinePlaybackQuality wifi;
  final OnlinePlaybackQuality cellular;
}

/// 旧版本只有一个在线播放音质 key。首次升级时把它里的值同时写进
/// WiFi / 移动流量两个新 key，避免老用户设置丢失；随后删除旧 key。
_OnlineQuality _migrateOnlinePlaybackQuality(SharedPreferences prefs) {
  var wifi = prefs.getString(_kOnlinePlaybackQualityWifiKey);
  var cellular = prefs.getString(_kOnlinePlaybackQualityCellularKey);
  if (prefs.getBool(_kOnlinePlaybackQualitySplitKey) != true) {
    final legacy = prefs.getString(_kOnlinePlaybackQualityKey);
    if (legacy != null) {
      wifi ??= legacy;
      cellular ??= legacy;
      unawaited(prefs.setString(_kOnlinePlaybackQualityWifiKey, legacy));
      unawaited(prefs.setString(_kOnlinePlaybackQualityCellularKey, legacy));
      unawaited(prefs.remove(_kOnlinePlaybackQualityKey));
    }
    unawaited(prefs.setBool(_kOnlinePlaybackQualitySplitKey, true));
  }
  return _OnlineQuality(
    wifi: OnlinePlaybackQuality.fromCode(wifi),
    cellular: OnlinePlaybackQuality.fromCode(cellular),
  );
}

/// 旧版更新弹窗的「忽略更新」会把启动检查全局关掉，且设置里没有重新打开的
/// 入口，误点一次就再也收不到新版本提示。这里做一次复位：把被旧逻辑关掉的
/// 启动检查恢复为开；之后「忽略」只针对单个版本（见 ignoredAppUpdateVersion）。
bool _migrateAppUpdateStartupCheck(SharedPreferences prefs) {
  if (prefs.getBool(_kAppUpdateStartupCheckResetKey) != true) {
    unawaited(prefs.setBool(_kAppUpdateStartupCheckResetKey, true));
    if (prefs.getBool(_kCheckForUpdatesOnStartupKey) == false) {
      unawaited(prefs.setBool(_kCheckForUpdatesOnStartupKey, true));
      return true;
    }
  }
  return prefs.getBool(_kCheckForUpdatesOnStartupKey) ?? true;
}

/// A saved list only ever contains the sources that existed when the user last
/// touched the setting, so a newly added platform has to be merged in once.
Set<MusicSource> _migrateAddedSearchSources(
  SharedPreferences prefs,
  Set<MusicSource> current,
) {
  final addQs = prefs.getBool(_kQsSearchAddedKey) != true;
  final addAppleMusic = prefs.getBool(_kAppleMusicSearchAddedKey) != true;
  if (!addQs && !addAppleMusic) return current;
  final merged = Set<MusicSource>.unmodifiable({
    for (final source in kManageableSearchSources)
      if (current.contains(source) ||
          (addQs && source == MusicSource.qs) ||
          (addAppleMusic && source == MusicSource.am))
        source,
  });
  unawaited(
    prefs.setStringList(
      _kEnabledSearchSourcesKey,
      merged.map((source) => source.code).toList(growable: false),
    ),
  );
  if (addQs) unawaited(prefs.setBool(_kQsSearchAddedKey, true));
  if (addAppleMusic) {
    unawaited(prefs.setBool(_kAppleMusicSearchAddedKey, true));
  }
  return merged;
}

/// iOS 存量目录迁移结果：build() 同步使用这些内存值，prefs 异步落盘。
class _IosDirectories {
  const _IosDirectories({required this.downloadDir, required this.scanDir});
  final String downloadDir;
  final String scanDir;
}

/// 早期 iOS 版本把 Android 路径 /storage/emulated/0/... 写进了设置。
/// 一次性把 download_dir 与 local_music_dirs 换成运行时解析出的 iOS 默认目录。
_IosDirectories _migrateIosDirectories(
  SharedPreferences prefs,
  String defaultScanDir,
  String defaultDownloadDir,
) {
  var downloadDir = prefs.getString(_kDownloadDirKey);
  var scanDirs = prefs.getStringList(_kLocalMusicDirsKey);
  final legacyScan = prefs.getString(_kLocalMusicDirKey);

  bool isAndroidPath(String value) => value.startsWith('/storage/emulated/');

  // 侧载 App 升级/重装后 Documents 容器的 UUID 会变。持久化的是绝对路径，
  // 若仍指向旧 UUID：下载落到新容器、扫描却盯旧路径，saved 事件的 owner
  // 归属判断失败被静默丢弃，表现为「下载成功但扫描不到」。
  // 每次启动校验：只刷新落在沙盒容器内但 UUID 已过期的路径；用户手动选的
  // 外部目录（不含此标记）原样保留。
  const marker = '/Containers/Data/Application/';
  final idx = defaultScanDir.indexOf(marker);
  final currentUuid = idx < 0
      ? ''
      : defaultScanDir.substring(idx + marker.length).split('/').first;
  bool stale(String value) {
    if (currentUuid.isEmpty) return false;
    final i = value.indexOf(marker);
    if (i < 0) return false;
    return value.substring(i + marker.length).split('/').first != currentUuid;
  }

  if (Platform.isIOS) {
    if (downloadDir != null && stale(downloadDir)) {
      downloadDir = defaultDownloadDir;
      unawaited(prefs.setString(_kDownloadDirKey, downloadDir));
    }
    if (scanDirs != null && scanDirs.isNotEmpty) {
      var changed = false;
      final refreshed = <String>[];
      for (final dir in scanDirs) {
        final value = stale(dir) ? defaultScanDir : dir;
        if (value != dir) changed = true;
        if (refreshed.contains(value)) {
          changed = true;
        } else {
          refreshed.add(value);
        }
      }
      if (changed) {
        scanDirs = refreshed;
        unawaited(prefs.setStringList(_kLocalMusicDirsKey, scanDirs));
      }
    }
    if (legacyScan != null && stale(legacyScan)) {
      unawaited(prefs.setString(_kLocalMusicDirKey, defaultScanDir));
    }
  }

  // 一次性迁移旧版本写入的 Android 路径。
  if (Platform.isIOS && prefs.getBool(_kIosDirMigratedKey) != true) {
    if (downloadDir == null || isAndroidPath(downloadDir)) {
      downloadDir = defaultDownloadDir;
      unawaited(prefs.setString(_kDownloadDirKey, downloadDir));
    }
    if (scanDirs == null || scanDirs.isEmpty) {
      scanDirs = [defaultScanDir];
      unawaited(prefs.setStringList(_kLocalMusicDirsKey, scanDirs));
    } else if (scanDirs.any(isAndroidPath)) {
      // 剔除 Android 路径；若剔除后为空则回落到 iOS 默认扫描目录。
      final kept = scanDirs.where((dir) => !isAndroidPath(dir)).toList();
      scanDirs = kept.isEmpty ? [defaultScanDir] : kept;
      unawaited(prefs.setStringList(_kLocalMusicDirsKey, scanDirs));
    }
    if (legacyScan == null || isAndroidPath(legacyScan)) {
      unawaited(prefs.setString(_kLocalMusicDirKey, defaultScanDir));
    }
    unawaited(prefs.setBool(_kIosDirMigratedKey, true));
  }

  // 下载根与扫描根同源：iOS 上让下载目录始终是扫描根下的 PanghuMusic，
  // 保证落点归属判断恒成立（对齐 Cymusic「固定自有目录」的做法）。
  if (Platform.isIOS) {
    final scanRoot = scanDirs?.isEmpty == true
        ? defaultScanDir
        : (scanDirs?.first ?? defaultScanDir);
    final derived = p.join(scanRoot, 'PanghuMusic');
    if (downloadDir == null ||
        isAndroidPath(downloadDir) ||
        stale(downloadDir)) {
      downloadDir = derived;
    } else {
      final dl = normalizeStorageLocation(downloadDir);
      final expected = normalizeStorageLocation(derived);
      final root = normalizeStorageLocation(scanRoot);
      if (dl != expected && dl != root) downloadDir = derived;
    }
  }

  return _IosDirectories(
    downloadDir: downloadDir ?? defaultDownloadDir,
    scanDir: scanDirs?.isEmpty == true
        ? defaultScanDir
        : (scanDirs?.first ?? defaultScanDir),
  );
}

const List<MusicSource> kDefaultDiscoverySourceOrder = <MusicSource>[
  MusicSource.wy,
  MusicSource.tx,
  MusicSource.kw,
  MusicSource.kg,
  MusicSource.mg,
  MusicSource.qs,
  MusicSource.am,
];

List<MusicSource> decodeDiscoverySourceOrder(List<String>? codes) {
  if (codes == null) return kDefaultDiscoverySourceOrder;
  return normalizeDiscoverySourceOrder(
    codes.map(MusicSource.tryFromCode).nonNulls,
  );
}

List<MusicSource> normalizeDiscoverySourceOrder(Iterable<MusicSource> sources) {
  final order = <MusicSource>[];
  for (final source in sources) {
    if (kDefaultDiscoverySourceOrder.contains(source) &&
        !order.contains(source)) {
      order.add(source);
    }
  }
  for (final source in kDefaultDiscoverySourceOrder) {
    if (!order.contains(source)) order.add(source);
  }
  return List<MusicSource>.unmodifiable(order);
}

final effectiveSearchSourcesProvider = Provider<Set<MusicSource>>((ref) {
  return ref.watch(settingsProvider.select((s) => s.enabledSearchSources));
});

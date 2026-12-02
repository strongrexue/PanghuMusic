import 'dart:math';

import 'package:flutter/material.dart';

import '../player/lyric_parser.dart';
import 'audio_analysis.dart';
import 'folia_b_group_params.dart';
import 'folia_envelope_approximations.dart';
import 'folia_smart_settings.dart';
import 'folia_theme.dart';
import 'sonnet_tuning.dart';

/// Folia porting rule (user, 2026-11-28): verify every style/background
/// behaviour, parameter and display name against the Folia source
/// registry first — never from screenshots or memory. Source of truth
/// is the read-only copy at ~/workspace/folia-sonnet-research:
///   src/types/visualizerModes.ts — BUILTIN_VISUALIZER_MODES (21 styles)
///     blank 无歌词, cadenza 心象, cappella 群唱, claddagh 回环,
///     classic 流光, diorama 镜台, fume 浮名, hanabi 花火, kinetic 文字PV,
///     lumiere 绘光, machi 町景, metaphor 隐喻, monet 莫奈, nebbia 雾笺,
///     partita 云阶, pendolo 时计, prompt 提示词, sonnet 商籁, still 静止,
///     tempera 凝彩, tilt 倾诉
///   BUILTIN_VISUALIZER_BACKGROUND_MODES (9 backgrounds)
///     common 通用, latent 隐现, monet 莫奈, mv MV, nomand 漫游,
///     particles 粒子, sonic 音域回响, sora 空, url 嵌入
///   src/components/visualizer/`<id>`/entry.tsx — per-mode behaviour
///   src/i18n/locales/zh-CN.ts — display names
/// Bilibili MV is NOT a built-in style (it has a zh-CN entry but no
/// BUILTIN_VISUALIZER_MODES id); the 94 on-device count includes mods
/// and prompt-generated styles. Anything not found in the source goes
/// to the user as a question, never a guess.
///
/// Everything a stage style needs to evaluate a frame as f(absolute
/// playback time). Styles read the position on demand via [positionNow]
/// — never cached — so seeks and pauses stay exact.
@immutable
class FoliaStageContext {
  const FoliaStageContext({
    required this.lyrics,
    required this.theme,
    required this.analysis,
    required this.songId,
    required this.positionNow,
    required this.playingNow,
    this.sonnetTuning = SonnetTuning.defaults,
    this.sonnetTunables = SonnetTunables.defaults,
    this.commonBackground = FoliaCommonBackgroundSettings.defaults,
    this.smartBeat = SmartBeatSettings.defaults,
    this.gyroTilt = GyroTiltSettings.defaults,
    this.lyricsFont = const FoliaLyricsFontSettings(),
    this.subtitleSettings = const FoliaSubtitleSettings(),
    this.fumeTuning = const FumeTuning(),
    this.classicTuning = const ClassicTuning(),
    this.partitaTuning = const PartitaTuning(),
    this.tiltTuning = const TiltTuning(),
    FoliaBGroupTunings? bGroupTunings,
    this.coverImage,
    this.envelopeSource,
    this.songTitle = '',
    this.songArtist = '',
    this.songAlbum = '',
  }) : bGroupTunings = bGroupTunings ?? const FoliaBGroupTunings();

  final KaraokeLyrics lyrics;
  final FoliaTheme theme;
  final Stream<AudioAnalysisFrame> analysis;
  final String songId;
  final Duration Function() positionNow;

  /// Whether playback is running right now. Stages use it to
  /// freeze their interpolated clock on pause instead of drifting
  /// forward on the wall clock.
  final bool Function() playingNow;

  /// 商籁调音（蓝本 SonnetTuning 面板）：舞台页从
  /// sonnetTuningProvider 取当前值传进来；调参时舞台实时重建。
  final SonnetTuning sonnetTuning;

  /// 11 个 folium 倍率乘子（蓝本 entry.tsx foliumTunables）：
  /// 舞台页从 sonnetTunablesProvider 取当前值传进来。
  final SonnetTunables sonnetTunables;

  /// 通用背景设置（蓝本 common）：同上，由舞台页传入。
  final FoliaCommonBackgroundSettings commonBackground;

  /// 智能动感模式 + 推镜裂光（蓝本全局 tab / 歌词动画 tab）：
  /// 同上，由舞台页传入。
  final SmartBeatSettings smartBeat;

  /// 陀螺仪适配（蓝本全局 tab）：同上，由舞台页传入。
  final GyroTiltSettings gyroTilt;

  /// 歌词字体设置（蓝本歌词 tab 的字体/字号/字重/自定义字体/回退字体/透明度）：
  /// 由舞台页从 foliaLyricsFontSettingsProvider 取当前值传入。
  final FoliaLyricsFontSettings lyricsFont;

  /// 字幕设置（蓝本字幕 tab：隐藏译文、字幕叠层行数/内容/透明度/模糊、
  /// 和声字幕及字体继承等）：由舞台页从 foliaSubtitleSettingsProvider 取当前值传入。
  final FoliaSubtitleSettings subtitleSettings;

  /// 浮名调参（蓝本 fume/tuning.ts 的 8 项）：舞台页从
  /// fumeTuningProvider 取当前值传进来；调参时舞台实时重建。
  final FumeTuning fumeTuning;

  /// 各样式独立动画调参（蓝本各 `<id>/tuning.ts`）：舞台页从对应
  /// provider 取当前值传进来；调参时舞台实时重建。
  final ClassicTuning classicTuning;
  final PartitaTuning partitaTuning;
  final TiltTuning tiltTuning;

  /// B 组 13 样式的统一调参表（表驱动，见 folia_b_group_params.dart）：
  /// 舞台页从 foliaBGroupTuningsProvider 取当前值传入；
  /// 调参时舞台实时重建，各 stage 按 key 读取替换硬编码默认值。
  final FoliaBGroupTunings bGroupTunings;

  /// 当前歌曲的封面图（蓝本 common 的 FluidBackground 用它画
  /// 模糊封面层；无封面时流体层只画主题色渐变）。
  final ImageProvider<Object>? coverImage;

  /// 统一包络采样源（蓝本 beatFxLive.ts:513-539 的 sampleAt 思路）。
  /// 舞台页默认用 [FoliaApproxEnvelopeSource] 从实时频段派生近似轨；
  /// 未来真分轨（预分析 JSON / SCNet 四轨）实现同一接口即可替换，
  /// 样式消费方无需改动。可空以便测试/旧构造不传。
  final FoliaEnvelopeSource? envelopeSource;

  /// 当前曲目元信息（花火片尾卡用 artist/album/title）。
  /// 舞台页从 PlayerTrack 取真实值传入；默认空串不影响其它样式。
  final String songTitle;
  final String songArtist;
  final String songAlbum;
}

/// One registered stage style: an id, the display label shown in the
/// style picker list, and the widget that draws it. The label is what
/// users see — every style needs a proper name, not a generic one.
///
/// Styles draw the lyric layer only, on a transparent background: the
/// backdrop comes from the player page's existing background layer
/// (KTV photo / flowing light), never from the style. Phase 1 builds
/// no backgrounds at all.
@immutable
class FoliaStageStyle {
  const FoliaStageStyle({
    required this.id,
    required this.label,
    required this.builder,
  });

  final String id;
  final String label;
  final Widget Function(BuildContext context, FoliaStageContext stage)
  builder;
}

/// One registered stage background. The folia stage page renders
/// the registered 'common' background as its opaque bottom layer.
@immutable
class FoliaStageBackground {
  const FoliaStageBackground({
    required this.id,
    required this.label,
    required this.builder,
  });

  final String id;
  final String label;
  final Widget Function(BuildContext context, FoliaStageContext stage)
  builder;
}

/// 随机模式的伪样式 id：不是注册样式，没有 builder。它存在
/// settings 的 foliaStyleId 里，表示“切歌时随机换样式”；
/// 当前实际生效的样式由 foliaRandomStyleProvider 另记（会话内）。
/// 舞台页和抽屉见到这个 id 时都先换算成实际生效的样式再用。
const String kFoliaRandomStyleId = 'random';

/// 随机瓦片在样式网格里显示的名字。
const String kFoliaRandomStyleLabel = '随机';

/// Style registry for the folia mode: styles register themselves and
/// the stage page hosts the selected one. The foundation registers
/// none — styles arrive with the style phase.
class FoliaStageRegistry {
  final Map<String, FoliaStageStyle> _styles = {};
  final Map<String, FoliaStageBackground> _backgrounds = {};

  List<FoliaStageStyle> get styles => List.unmodifiable(_styles.values);

  FoliaStageStyle? byId(String id) => _styles[id];

  void register(FoliaStageStyle style) {
    if (_styles.containsKey(style.id)) {
      throw StateError('Duplicate folia style id: ${style.id}');
    }
    _styles[style.id] = style;
  }

  void unregister(String id) => _styles.remove(id);

  /// 随机模式抽一个样式 id：从已注册样式里均匀随机抽，
  /// 与 [excludeId] 不同（避免切歌后样式不变）。只剩一个
  /// 样式时只能抽到它自己；没有注册样式时返回 null。
  /// [random] 供测试注入确定性随机源，默认用 Random()。
  String? pickRandomStyleId({String? excludeId, Random? random}) {
    if (_styles.isEmpty) return null;
    final pool = excludeId == null
        ? _styles.values.toList()
        : _styles.values.where((s) => s.id != excludeId).toList();
    final candidates = pool.isEmpty ? _styles.values.toList() : pool;
    return candidates[(random ?? Random()).nextInt(candidates.length)].id;
  }

  /// Background slot. The stage page renders the registered
  /// 'common' background as its opaque bottom layer.
  List<FoliaStageBackground> get backgrounds =>
      List.unmodifiable(_backgrounds.values);

  FoliaStageBackground? backgroundById(String id) => _backgrounds[id];

  void registerBackground(FoliaStageBackground background) {
    if (_backgrounds.containsKey(background.id)) {
      throw StateError(
        'Duplicate folia background id: ${background.id}',
      );
    }
    _backgrounds[background.id] = background;
  }

  void unregisterBackground(String id) => _backgrounds.remove(id);
}

/// App-wide registry. Styles register at startup; tests use their own
/// [FoliaStageRegistry] instances.
final FoliaStageRegistry foliaStageRegistry = FoliaStageRegistry();

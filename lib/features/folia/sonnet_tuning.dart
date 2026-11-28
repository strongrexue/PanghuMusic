import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/settings_store.dart';
import 'sonnet_mg.dart';

// 商籁（sonnet）调音与通用背景设置。
//
// 两层蓝本对照（2026-11-29 核对 folia-sonnet-research）：
//   SonnetTuning — 蓝本用户在「歌词样式」设置页里真正能调的面板
//   （SonnetSettingsPanel.tsx + types.ts DEFAULT_SONNET_TUNING +
//   zh-CN.ts 5252–5280 行）。21 个字段，分 5 组；中文名一律用蓝本原文。
//   11 个 folium tunables 是纯 mod API（zh-CN.ts 里 0 命中），不在 UI 里。
//   通用背景 — CommonBackgroundSettingsCard.tsx，4 项。
//
// 存储：各一组 JSON 落 SharedPreferences（键见下），缺失/损坏/越界
// 一律回落蓝本默认值并夹取到蓝本范围。改动即时生效：舞台页 watch
// 这两个 provider，调参时舞台实时重建。

const String _kSonnetTuningKey = 'sonnet_tuning';
const String _kFoliaCommonBackgroundKey = 'folia_common_background';

/// 蓝本 render.scale：歌词画布分辨率倍数（LYRIC_RENDER_SCALES =
/// 0.5/0.75/1/1.5/2），global = 跟随全局挡位。当前 Flutter 实现是
/// 矢量渲染，没有画布分辨率概念，此项只存不消费（抽屉里置灰）。
enum SonnetRenderScale {
  global('global', '跟随全局'),
  half('0.5', '0.5×'),
  threeQuarter('0.75', '0.75×'),
  one('1', '1×'),
  oneHalf('1.5', '1.5×'),
  two('2', '2×');

  const SonnetRenderScale(this.code, this.label);

  final String code;
  final String label;

  static SonnetRenderScale fromCode(String? code) => values.firstWhere(
        (scale) => scale.code == code,
        orElse: () => global,
      );
}

/// 蓝本 render.antialias：歌词画布抗锯齿，global = 跟随全局挡位。
/// 同上，当前实现无消费点，只存不消费（抽屉里置灰）。
enum SonnetRenderAntialias {
  global('global', '跟随全局'),
  on('on', '开'),
  off('off', '关');

  const SonnetRenderAntialias(this.code, this.label);

  final String code;
  final String label;

  static SonnetRenderAntialias fromCode(String? code) => values.firstWhere(
        (mode) => mode.code == code,
        orElse: () => global,
      );
}

double _clampDouble(Object? value, double min, double max, double fallback) {
  if (value is num) return value.toDouble().clamp(min, max);
  return fallback;
}

bool _clampBool(Object? value, bool fallback) {
  if (value is bool) return value;
  return fallback;
}

/// 商籁调音（蓝本 SonnetTuning，21 个字段）。
///
/// 范围与默认值全部取自 DEFAULT_SONNET_TUNING；cameraIntensity 的
/// 上限 0.7 即默认值（蓝本注释：默认即安全上限，只能往下收）。
@immutable
class SonnetTuning {
  const SonnetTuning({
    this.renderScale = SonnetRenderScale.global,
    this.renderAntialias = SonnetRenderAntialias.global,
    this.textureResolution = 1.5,
    this.cameraIntensity = 0.7,
    this.typographyMotion = 1,
    this.mgDensity = 1,
    this.postProcessEnabled = false,
    this.postProcessGrain = 0.2,
    this.postProcessContrast = 0,
    this.postProcessRgbShift = 0,
    this.postProcessLensDistortion = 0.3,
    this.postProcessLensDispersion = 0.6,
    this.postProcessHalftone = 0,
    this.postProcessVignette = 0.85,
    this.outerFrameMode = SonnetOuterFrameMode.full,
    this.showOnlyText = false,
    this.showGuide = true,
    this.showBackgroundMg = true,
    this.showFixedGeo = true,
    this.showGiantDecorativeText = true,
    this.showBackgroundDecor = true,
    this.enableTransitions = true,
  });

  static const SonnetTuning defaults = SonnetTuning();

  // 渲染质量：纹理分辨率 0.5–4，步进 0.25。
  final double textureResolution;

  // 渲染：画布分辨率 / 抗锯齿，默认跟随全局。
  final SonnetRenderScale renderScale;
  final SonnetRenderAntialias renderAntialias;

  // 动态与构图：镜头运动强度 0–0.7；文字动势 0–2；背景短线密度 0–2。
  final double cameraIntensity;
  final double typographyMotion;
  final double mgDensity;

  // 后处理：总开关 + 7 个滑块。
  final bool postProcessEnabled;
  final double postProcessGrain; // 0–1
  final double postProcessContrast; // 0–1
  final double postProcessRgbShift; // 0–1
  final double postProcessLensDistortion; // 0–2
  final double postProcessLensDispersion; // 0–1
  final double postProcessHalftone; // 0–1
  final double postProcessVignette; // 0–2

  // 显示内容：外层边框 + 7 个开关。
  final SonnetOuterFrameMode outerFrameMode;
  final bool showOnlyText;
  final bool showGuide;
  final bool showBackgroundMg;
  final bool showFixedGeo;
  final bool showGiantDecorativeText;
  final bool showBackgroundDecor;
  final bool enableTransitions;

  SonnetTuning copyWith({
    SonnetRenderScale? renderScale,
    SonnetRenderAntialias? renderAntialias,
    double? textureResolution,
    double? cameraIntensity,
    double? typographyMotion,
    double? mgDensity,
    bool? postProcessEnabled,
    double? postProcessGrain,
    double? postProcessContrast,
    double? postProcessRgbShift,
    double? postProcessLensDistortion,
    double? postProcessLensDispersion,
    double? postProcessHalftone,
    double? postProcessVignette,
    SonnetOuterFrameMode? outerFrameMode,
    bool? showOnlyText,
    bool? showGuide,
    bool? showBackgroundMg,
    bool? showFixedGeo,
    bool? showGiantDecorativeText,
    bool? showBackgroundDecor,
    bool? enableTransitions,
  }) => SonnetTuning(
    renderScale: renderScale ?? this.renderScale,
    renderAntialias: renderAntialias ?? this.renderAntialias,
    textureResolution: textureResolution ?? this.textureResolution,
    cameraIntensity: cameraIntensity ?? this.cameraIntensity,
    typographyMotion: typographyMotion ?? this.typographyMotion,
    mgDensity: mgDensity ?? this.mgDensity,
    postProcessEnabled: postProcessEnabled ?? this.postProcessEnabled,
    postProcessGrain: postProcessGrain ?? this.postProcessGrain,
    postProcessContrast: postProcessContrast ?? this.postProcessContrast,
    postProcessRgbShift: postProcessRgbShift ?? this.postProcessRgbShift,
    postProcessLensDistortion:
        postProcessLensDistortion ?? this.postProcessLensDistortion,
    postProcessLensDispersion:
        postProcessLensDispersion ?? this.postProcessLensDispersion,
    postProcessHalftone: postProcessHalftone ?? this.postProcessHalftone,
    postProcessVignette: postProcessVignette ?? this.postProcessVignette,
    outerFrameMode: outerFrameMode ?? this.outerFrameMode,
    showOnlyText: showOnlyText ?? this.showOnlyText,
    showGuide: showGuide ?? this.showGuide,
    showBackgroundMg: showBackgroundMg ?? this.showBackgroundMg,
    showFixedGeo: showFixedGeo ?? this.showFixedGeo,
    showGiantDecorativeText:
        showGiantDecorativeText ?? this.showGiantDecorativeText,
    showBackgroundDecor: showBackgroundDecor ?? this.showBackgroundDecor,
    enableTransitions: enableTransitions ?? this.enableTransitions,
  );

  Map<String, dynamic> toJson() => {
    'renderScale': renderScale.code,
    'renderAntialias': renderAntialias.code,
    'textureResolution': textureResolution,
    'cameraIntensity': cameraIntensity,
    'typographyMotion': typographyMotion,
    'mgDensity': mgDensity,
    'postProcessEnabled': postProcessEnabled,
    'postProcessGrain': postProcessGrain,
    'postProcessContrast': postProcessContrast,
    'postProcessRgbShift': postProcessRgbShift,
    'postProcessLensDistortion': postProcessLensDistortion,
    'postProcessLensDispersion': postProcessLensDispersion,
    'postProcessHalftone': postProcessHalftone,
    'postProcessVignette': postProcessVignette,
    'outerFrameMode': outerFrameMode.code,
    'showOnlyText': showOnlyText,
    'showGuide': showGuide,
    'showBackgroundMg': showBackgroundMg,
    'showFixedGeo': showFixedGeo,
    'showGiantDecorativeText': showGiantDecorativeText,
    'showBackgroundDecor': showBackgroundDecor,
    'enableTransitions': enableTransitions,
  };

  static SonnetTuning fromJson(Object? value) {
    if (value is! Map) return defaults;
    return SonnetTuning(
      renderScale: SonnetRenderScale.fromCode(value['renderScale'] as String?),
      renderAntialias: SonnetRenderAntialias.fromCode(
        value['renderAntialias'] as String?,
      ),
      textureResolution:
          _clampDouble(value['textureResolution'], 0.5, 4, 1.5),
      cameraIntensity: _clampDouble(value['cameraIntensity'], 0, 0.7, 0.7),
      typographyMotion: _clampDouble(value['typographyMotion'], 0, 2, 1),
      mgDensity: _clampDouble(value['mgDensity'], 0, 2, 1),
      postProcessEnabled: _clampBool(value['postProcessEnabled'], false),
      postProcessGrain: _clampDouble(value['postProcessGrain'], 0, 1, 0.2),
      postProcessContrast:
          _clampDouble(value['postProcessContrast'], 0, 1, 0),
      postProcessRgbShift:
          _clampDouble(value['postProcessRgbShift'], 0, 1, 0),
      postProcessLensDistortion:
          _clampDouble(value['postProcessLensDistortion'], 0, 2, 0.3),
      postProcessLensDispersion:
          _clampDouble(value['postProcessLensDispersion'], 0, 1, 0.6),
      postProcessHalftone: _clampDouble(value['postProcessHalftone'], 0, 1, 0),
      postProcessVignette:
          _clampDouble(value['postProcessVignette'], 0, 2, 0.85),
      outerFrameMode: SonnetOuterFrameMode.fromCode(
        value['outerFrameMode'] as String?,
      ),
      showOnlyText: _clampBool(value['showOnlyText'], false),
      showGuide: _clampBool(value['showGuide'], true),
      showBackgroundMg: _clampBool(value['showBackgroundMg'], true),
      showFixedGeo: _clampBool(value['showFixedGeo'], true),
      showGiantDecorativeText:
          _clampBool(value['showGiantDecorativeText'], true),
      showBackgroundDecor: _clampBool(value['showBackgroundDecor'], true),
      enableTransitions: _clampBool(value['enableTransitions'], true),
    );
  }

  static SonnetTuning decode(String? encoded) {
    if (encoded == null) return defaults;
    try {
      return fromJson(jsonDecode(encoded));
    } catch (_) {
      return defaults;
    }
  }

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is SonnetTuning &&
      renderScale == other.renderScale &&
      renderAntialias == other.renderAntialias &&
      textureResolution == other.textureResolution &&
      cameraIntensity == other.cameraIntensity &&
      typographyMotion == other.typographyMotion &&
      mgDensity == other.mgDensity &&
      postProcessEnabled == other.postProcessEnabled &&
      postProcessGrain == other.postProcessGrain &&
      postProcessContrast == other.postProcessContrast &&
      postProcessRgbShift == other.postProcessRgbShift &&
      postProcessLensDistortion == other.postProcessLensDistortion &&
      postProcessLensDispersion == other.postProcessLensDispersion &&
      postProcessHalftone == other.postProcessHalftone &&
      postProcessVignette == other.postProcessVignette &&
      outerFrameMode == other.outerFrameMode &&
      showOnlyText == other.showOnlyText &&
      showGuide == other.showGuide &&
      showBackgroundMg == other.showBackgroundMg &&
      showFixedGeo == other.showFixedGeo &&
      showGiantDecorativeText == other.showGiantDecorativeText &&
      showBackgroundDecor == other.showBackgroundDecor &&
      enableTransitions == other.enableTransitions;

  @override
  int get hashCode => Object.hashAll([
    renderScale,
    renderAntialias,
    textureResolution,
    cameraIntensity,
    typographyMotion,
    mgDensity,
    postProcessEnabled,
    postProcessGrain,
    postProcessContrast,
    postProcessRgbShift,
    postProcessLensDistortion,
    postProcessLensDispersion,
    postProcessHalftone,
    postProcessVignette,
    outerFrameMode,
    showOnlyText,
    showGuide,
    showBackgroundMg,
    showFixedGeo,
    showGiantDecorativeText,
    showBackgroundDecor,
    enableTransitions,
  ]);
}

/// 通用背景设置（蓝本 CommonBackgroundSettingsCard.tsx，4 项）。
///
/// 注意：useCoverColorBg + opacity 的封面色彩流体层未移植（蓝本
/// 默认就是关），这两项只存不消费；disableVignette /
/// disableGeometricBackground 直接接在背景 widget 上。
@immutable
class FoliaCommonBackgroundSettings {
  const FoliaCommonBackgroundSettings({
    this.disableVignette = false,
    this.disableGeometricBackground = false,
    this.useCoverColorBg = false,
    this.opacity = 0.75,
  });

  static const FoliaCommonBackgroundSettings defaults =
      FoliaCommonBackgroundSettings();

  final bool disableVignette;
  final bool disableGeometricBackground;
  final bool useCoverColorBg;

  /// 叠层透明度 0–1，仅封面色彩开时可用。
  final double opacity;

  FoliaCommonBackgroundSettings copyWith({
    bool? disableVignette,
    bool? disableGeometricBackground,
    bool? useCoverColorBg,
    double? opacity,
  }) => FoliaCommonBackgroundSettings(
    disableVignette: disableVignette ?? this.disableVignette,
    disableGeometricBackground:
        disableGeometricBackground ?? this.disableGeometricBackground,
    useCoverColorBg: useCoverColorBg ?? this.useCoverColorBg,
    opacity: opacity ?? this.opacity,
  );

  Map<String, dynamic> toJson() => {
    'disableVignette': disableVignette,
    'disableGeometricBackground': disableGeometricBackground,
    'useCoverColorBg': useCoverColorBg,
    'opacity': opacity,
  };

  static FoliaCommonBackgroundSettings fromJson(Object? value) {
    if (value is! Map) return defaults;
    return FoliaCommonBackgroundSettings(
      disableVignette: _clampBool(value['disableVignette'], false),
      disableGeometricBackground:
          _clampBool(value['disableGeometricBackground'], false),
      useCoverColorBg: _clampBool(value['useCoverColorBg'], false),
      opacity: _clampDouble(value['opacity'], 0, 1, 0.75),
    );
  }

  static FoliaCommonBackgroundSettings decode(String? encoded) {
    if (encoded == null) return defaults;
    try {
      return fromJson(jsonDecode(encoded));
    } catch (_) {
      return defaults;
    }
  }

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is FoliaCommonBackgroundSettings &&
      disableVignette == other.disableVignette &&
      disableGeometricBackground == other.disableGeometricBackground &&
      useCoverColorBg == other.useCoverColorBg &&
      opacity == other.opacity;

  @override
  int get hashCode => Object.hash(
    disableVignette,
    disableGeometricBackground,
    useCoverColorBg,
    opacity,
  );
}

class SonnetTuningNotifier extends Notifier<SonnetTuning> {
  late SharedPreferences _prefs;

  @override
  SonnetTuning build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return SonnetTuning.decode(_prefs.getString(_kSonnetTuningKey));
  }

  Future<void> update(SonnetTuning Function(SonnetTuning) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kSonnetTuningKey, next.encode());
  }

  /// 恢复默认：清掉存量键，回到蓝本默认值。
  Future<void> resetToDefaults() async {
    state = SonnetTuning.defaults;
    await _prefs.remove(_kSonnetTuningKey);
  }
}

final sonnetTuningProvider =
    NotifierProvider<SonnetTuningNotifier, SonnetTuning>(
      SonnetTuningNotifier.new,
    );

class FoliaCommonBackgroundNotifier
    extends Notifier<FoliaCommonBackgroundSettings> {
  late SharedPreferences _prefs;

  @override
  FoliaCommonBackgroundSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return FoliaCommonBackgroundSettings.decode(
      _prefs.getString(_kFoliaCommonBackgroundKey),
    );
  }

  Future<void> update(
    FoliaCommonBackgroundSettings Function(FoliaCommonBackgroundSettings)
    patch,
  ) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kFoliaCommonBackgroundKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = FoliaCommonBackgroundSettings.defaults;
    await _prefs.remove(_kFoliaCommonBackgroundKey);
  }
}

final foliaCommonBackgroundProvider =
    NotifierProvider<
      FoliaCommonBackgroundNotifier,
      FoliaCommonBackgroundSettings
    >(FoliaCommonBackgroundNotifier.new);

/// 参数抽屉（右侧）是否打开。⋯ 菜单里的「舞台参数」置 true，
/// 舞台页监听到后把抽屉叠在舞台右侧；离开 Folia 模式时舞台页
/// 在 dispose 里复位。
final foliaParamsDrawerVisibleProvider = StateProvider<bool>((ref) => false);

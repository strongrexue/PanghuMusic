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
//   zh-CN.ts 5252–5280 行）。蓝本 21 个字段，分 5 组；中文名一律用蓝本原文。
//   其中 3 个（纹理分辨率 / 歌词画布分辨率 / 歌词画布抗锯齿）
//   在矢量渲染（CustomPaint + Impeller）里没有对应概念，已整
//   项删除，不存不显；旧存量 JSON 里若有这三个键，fromJson 静默
//   忽略（只读已知键），不会崩。
//   11 个 folium tunables 是纯 mod API（zh-CN.ts 里 0 命中），
//   2026-11-29 起进 UI（抽屉「倍率乘子」组），见 SonnetTunables。
//   通用背景 — CommonBackgroundSettingsCard.tsx，4 项。
//
// 存储：各一组 JSON 落 SharedPreferences（键见下），缺失/损坏/越界
// 一律回落蓝本默认值并夹取到蓝本范围。改动即时生效：舞台页 watch
// 这两个 provider，调参时舞台实时重建。

const String _kSonnetTuningKey = 'sonnet_tuning';
const String _kFoliaCommonBackgroundKey = 'folia_common_background';
const String _kSonnetTunablesKey = 'sonnet_tunables';

/// The 11 folium tunables (blueprint entry.tsx foliumTunables,
/// SONNET_TUNABLE = { min: 0, max: 3, identity: 1 }):
/// "Every sonnet tunable is a multiplier: 1 leaves the builtin look
/// unchanged." 0 switches that effect off, 3 triples it.
///
/// Wiring (verified against the blueprint before connecting):
///   cameraScale — cameraIntensity (sonnetShotFrame.ts:84)
///   motionScale — typographyMotion (:83)
///   breathScale — breathing float (:119)
///   parallaxScale — decor-layer parallax (:185–186; the glyph
///     zDepth parallax at :271 is not ported)
///   mgSwimScale — decor-layer swim rotation (:190)
///   driftScale — gap drift after a shot ends (:102)
///   caScale — chromatic-aberration separation (:300)
///   ghostScale — echo-ghost spread (:315)
///   transitionMotionScale — transition displacement
///     (createSonnetPixiRuntime.ts:470; the blueprint's own
///     transition frames carry no motion — x 0, scale 1 — so this
///     multiplier has no visible effect yet, here or there)
///   transitionBlurScale — transition blur (:471)
///   transitionGlitchScale — transition glitch (:472)
@immutable
class SonnetTunables {
  const SonnetTunables({
    this.cameraScale = 1,
    this.motionScale = 1,
    this.breathScale = 1,
    this.parallaxScale = 1,
    this.mgSwimScale = 1,
    this.driftScale = 1,
    this.caScale = 1,
    this.ghostScale = 1,
    this.transitionMotionScale = 1,
    this.transitionBlurScale = 1,
    this.transitionGlitchScale = 1,
  });

  static const SonnetTunables defaults = SonnetTunables();

  final double cameraScale;
  final double motionScale;
  final double breathScale;
  final double parallaxScale;
  final double mgSwimScale;
  final double driftScale;
  final double caScale;
  final double ghostScale;
  final double transitionMotionScale;
  final double transitionBlurScale;
  final double transitionGlitchScale;

  SonnetTunables copyWith({
    double? cameraScale,
    double? motionScale,
    double? breathScale,
    double? parallaxScale,
    double? mgSwimScale,
    double? driftScale,
    double? caScale,
    double? ghostScale,
    double? transitionMotionScale,
    double? transitionBlurScale,
    double? transitionGlitchScale,
  }) => SonnetTunables(
    cameraScale: cameraScale ?? this.cameraScale,
    motionScale: motionScale ?? this.motionScale,
    breathScale: breathScale ?? this.breathScale,
    parallaxScale: parallaxScale ?? this.parallaxScale,
    mgSwimScale: mgSwimScale ?? this.mgSwimScale,
    driftScale: driftScale ?? this.driftScale,
    caScale: caScale ?? this.caScale,
    ghostScale: ghostScale ?? this.ghostScale,
    transitionMotionScale:
        transitionMotionScale ?? this.transitionMotionScale,
    transitionBlurScale: transitionBlurScale ?? this.transitionBlurScale,
    transitionGlitchScale:
        transitionGlitchScale ?? this.transitionGlitchScale,
  );

  Map<String, dynamic> toJson() => {
    'cameraScale': cameraScale,
    'motionScale': motionScale,
    'breathScale': breathScale,
    'parallaxScale': parallaxScale,
    'mgSwimScale': mgSwimScale,
    'driftScale': driftScale,
    'caScale': caScale,
    'ghostScale': ghostScale,
    'transitionMotionScale': transitionMotionScale,
    'transitionBlurScale': transitionBlurScale,
    'transitionGlitchScale': transitionGlitchScale,
  };

  static SonnetTunables fromJson(Object? value) {
    if (value is! Map) return defaults;
    return SonnetTunables(
      cameraScale: _clampDouble(value['cameraScale'], 0, 3, 1),
      motionScale: _clampDouble(value['motionScale'], 0, 3, 1),
      breathScale: _clampDouble(value['breathScale'], 0, 3, 1),
      parallaxScale: _clampDouble(value['parallaxScale'], 0, 3, 1),
      mgSwimScale: _clampDouble(value['mgSwimScale'], 0, 3, 1),
      driftScale: _clampDouble(value['driftScale'], 0, 3, 1),
      caScale: _clampDouble(value['caScale'], 0, 3, 1),
      ghostScale: _clampDouble(value['ghostScale'], 0, 3, 1),
      transitionMotionScale:
          _clampDouble(value['transitionMotionScale'], 0, 3, 1),
      transitionBlurScale:
          _clampDouble(value['transitionBlurScale'], 0, 3, 1),
      transitionGlitchScale:
          _clampDouble(value['transitionGlitchScale'], 0, 3, 1),
    );
  }

  static SonnetTunables decode(String? encoded) {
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
      other is SonnetTunables &&
      cameraScale == other.cameraScale &&
      motionScale == other.motionScale &&
      breathScale == other.breathScale &&
      parallaxScale == other.parallaxScale &&
      mgSwimScale == other.mgSwimScale &&
      driftScale == other.driftScale &&
      caScale == other.caScale &&
      ghostScale == other.ghostScale &&
      transitionMotionScale == other.transitionMotionScale &&
      transitionBlurScale == other.transitionBlurScale &&
      transitionGlitchScale == other.transitionGlitchScale;

  @override
  int get hashCode => Object.hashAll([
    cameraScale,
    motionScale,
    breathScale,
    parallaxScale,
    mgSwimScale,
    driftScale,
    caScale,
    ghostScale,
    transitionMotionScale,
    transitionBlurScale,
    transitionGlitchScale,
  ]);
}

double _clampDouble(Object? value, double min, double max, double fallback) {
  if (value is num) return value.toDouble().clamp(min, max);
  return fallback;
}

bool _clampBool(Object? value, bool fallback) {
  if (value is bool) return value;
  return fallback;
}

/// 商籁调音（蓝本 SonnetTuning，18 个字段——蓝本 21 个，去掉
/// 矢量渲染里不存在的纹理分辨率 / 画布分辨率 / 画布抗锯齿三项）。
///
/// 范围与默认值全部取自 DEFAULT_SONNET_TUNING；cameraIntensity 的
/// 上限 0.7 即默认值（蓝本注释：默认即安全上限，只能往下收）。
@immutable
class SonnetTuning {
  const SonnetTuning({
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
    // 只读已知键：旧存量 JSON 里的 textureResolution /
    // renderScale / renderAntialias 在此静默忽略，不会崩。
    return SonnetTuning(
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
/// useCoverColorBg + opacity 接在通用背景的封面色彩流体层上
/// （FoliaCoverFluidLayer：模糊封面 + 对角渐变）；disableVignette /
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

class SonnetTunablesNotifier extends Notifier<SonnetTunables> {
  late SharedPreferences _prefs;

  @override
  SonnetTunables build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return SonnetTunables.decode(_prefs.getString(_kSonnetTunablesKey));
  }

  Future<void> update(SonnetTunables Function(SonnetTunables) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kSonnetTunablesKey, next.encode());
  }

  /// 恢复默认：清掉存量键，回到全部 ×1。
  Future<void> resetToDefaults() async {
    state = SonnetTunables.defaults;
    await _prefs.remove(_kSonnetTunablesKey);
  }
}

final sonnetTunablesProvider =
    NotifierProvider<SonnetTunablesNotifier, SonnetTunables>(
      SonnetTunablesNotifier.new,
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

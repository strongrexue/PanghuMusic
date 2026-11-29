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
const String _kFoliaLyricsFontKey = 'folia_lyrics_font_settings';
const String _kFoliaSubtitleKey = 'folia_subtitle_settings';
const String _kFumeTuningKey = 'fume_tuning';
const String _kClassicTuningKey = 'classic_tuning';
const String _kPartitaTuningKey = 'partita_tuning';
const String _kTiltTuningKey = 'tilt_tuning';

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

int _clampInt(Object? value, int min, int max, int fallback) {
  if (value is num) return value.round().clamp(min, max);
  return fallback;
}

/// 字重：null = 自动；给出时夹取到 100–900 并取整到 10 的倍数。
int? _normalizeFontWeight(Object? value) {
  if (value == null) return null;
  if (value is! num) return null;
  final w = value.round().clamp(100, 900);
  return (w / 10).round() * 10;
}

/// 字符串枚举：命中候选集原样返回，否则回落默认值。
String _clampString(Object? value, List<String> allowed, String fallback) {
  if (value is String && allowed.contains(value)) return value;
  return fallback;
}

/// 字符串列表：只保留 String 元素，否则回落默认值。
List<String> _clampStringList(Object? value, List<String> fallback) {
  if (value is List) {
    return value.whereType<String>().toList();
  }
  return List<String>.from(fallback);
}

bool _stringListsEqual(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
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

/// 供可空字段在 copyWith 里区分「未传」与「显式传 null（恢复自动/清除）」。
const Object _unset = Object();

/// Folia「字体」tab 的歌词字体设置。蓝本 typography settings，
/// 落一枚独立 SP JSON，键见 _kFoliaLyricsFontKey。
@immutable
class FoliaLyricsFontSettings {
  const FoliaLyricsFontSettings({
    this.fontStyle = 'sans',
    this.fontScale = 1.0,
    this.fontWeight,
    this.customFontFamily,
    this.fallbackFamilies = const <String>[],
    this.lyricsOpacity = 1.0,
  });

  static const FoliaLyricsFontSettings defaults = FoliaLyricsFontSettings();

  final String fontStyle; // sans / serif / mono
  final double fontScale; // 0.85–1.4
  final int? fontWeight; // null = 自动；否则 100–900 且 10 的倍数
  final String? customFontFamily;
  final List<String> fallbackFamilies;
  final double lyricsOpacity; // 0.2–1

  FoliaLyricsFontSettings copyWith({
    String? fontStyle,
    double? fontScale,
    Object? fontWeight = _unset,
    Object? customFontFamily = _unset,
    List<String>? fallbackFamilies,
    double? lyricsOpacity,
  }) => FoliaLyricsFontSettings(
    fontStyle: fontStyle ?? this.fontStyle,
    fontScale: fontScale ?? this.fontScale,
    fontWeight: identical(fontWeight, _unset)
        ? this.fontWeight
        : fontWeight as int?,
    customFontFamily: identical(customFontFamily, _unset)
        ? this.customFontFamily
        : customFontFamily as String?,
    fallbackFamilies: fallbackFamilies ?? this.fallbackFamilies,
    lyricsOpacity: lyricsOpacity ?? this.lyricsOpacity,
  );

  Map<String, dynamic> toJson() => {
    'fontStyle': fontStyle,
    'fontScale': fontScale,
    'fontWeight': fontWeight,
    'customFontFamily': customFontFamily,
    'fallbackFamilies': fallbackFamilies,
    'lyricsOpacity': lyricsOpacity,
  };

  static FoliaLyricsFontSettings fromJson(Object? value) {
    if (value is! Map) return defaults;
    return FoliaLyricsFontSettings(
      fontStyle: _clampString(
        value['fontStyle'],
        const <String>['sans', 'serif', 'mono'],
        'sans',
      ),
      fontScale: _clampDouble(value['fontScale'], 0.85, 1.4, 1.0),
      fontWeight: _normalizeFontWeight(value['fontWeight']),
      customFontFamily: value['customFontFamily'] is String
          ? value['customFontFamily'] as String
          : null,
      fallbackFamilies:
          _clampStringList(value['fallbackFamilies'], const <String>[]),
      lyricsOpacity: _clampDouble(value['lyricsOpacity'], 0.2, 1, 1.0),
    );
  }

  static FoliaLyricsFontSettings decode(String? encoded) {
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
      other is FoliaLyricsFontSettings &&
      fontStyle == other.fontStyle &&
      fontScale == other.fontScale &&
      fontWeight == other.fontWeight &&
      customFontFamily == other.customFontFamily &&
      _stringListsEqual(fallbackFamilies, other.fallbackFamilies) &&
      lyricsOpacity == other.lyricsOpacity;

  @override
  int get hashCode => Object.hash(
    fontStyle,
    fontScale,
    fontWeight,
    customFontFamily,
    Object.hashAll(fallbackFamilies),
    lyricsOpacity,
  );
}

/// Folia「字幕」tab 的字幕设置。蓝本 typography settings，
/// 落一枚独立 SP JSON，键见 _kFoliaSubtitleKey。
@immutable
class FoliaSubtitleSettings {
  const FoliaSubtitleSettings({
    this.hidePlayerTranslationSubtitle = false,
    this.subtitleOverlayRows = 2,
    this.subtitleContentMode = 'none',
    this.subtitleOverlayOpacity = 0.6,
    this.subtitleUpcomingLyricsBlur = true,
    this.showHarmonySubtitle = true,
    this.harmonySubtitleBackground = true,
    this.subtitleFontInheritsLyrics = true,
    this.subtitleFontScale = 1.0,
    this.subtitleFontStyle = 'sans',
    this.subtitleFontWeight,
    this.subtitleFontFamily,
    this.subtitleFontFallbackFamilies = const <String>[],
  });

  static const FoliaSubtitleSettings defaults = FoliaSubtitleSettings();

  final bool hidePlayerTranslationSubtitle;
  final int subtitleOverlayRows; // 1–3
  final String subtitleContentMode; // translation / romanization / both / none
  final double subtitleOverlayOpacity; // 0.2–1
  final bool subtitleUpcomingLyricsBlur;
  final bool showHarmonySubtitle;
  final bool harmonySubtitleBackground;
  final bool subtitleFontInheritsLyrics;
  final double subtitleFontScale; // 0.85–1.4
  final String subtitleFontStyle; // sans / serif / mono
  final int? subtitleFontWeight; // null = 自动
  final String? subtitleFontFamily;
  final List<String> subtitleFontFallbackFamilies;

  FoliaSubtitleSettings copyWith({
    bool? hidePlayerTranslationSubtitle,
    int? subtitleOverlayRows,
    String? subtitleContentMode,
    double? subtitleOverlayOpacity,
    bool? subtitleUpcomingLyricsBlur,
    bool? showHarmonySubtitle,
    bool? harmonySubtitleBackground,
    bool? subtitleFontInheritsLyrics,
    double? subtitleFontScale,
    String? subtitleFontStyle,
    Object? subtitleFontWeight = _unset,
    Object? subtitleFontFamily = _unset,
    List<String>? subtitleFontFallbackFamilies,
  }) => FoliaSubtitleSettings(
    hidePlayerTranslationSubtitle:
        hidePlayerTranslationSubtitle ?? this.hidePlayerTranslationSubtitle,
    subtitleOverlayRows: subtitleOverlayRows ?? this.subtitleOverlayRows,
    subtitleContentMode: subtitleContentMode ?? this.subtitleContentMode,
    subtitleOverlayOpacity:
        subtitleOverlayOpacity ?? this.subtitleOverlayOpacity,
    subtitleUpcomingLyricsBlur:
        subtitleUpcomingLyricsBlur ?? this.subtitleUpcomingLyricsBlur,
    showHarmonySubtitle: showHarmonySubtitle ?? this.showHarmonySubtitle,
    harmonySubtitleBackground:
        harmonySubtitleBackground ?? this.harmonySubtitleBackground,
    subtitleFontInheritsLyrics:
        subtitleFontInheritsLyrics ?? this.subtitleFontInheritsLyrics,
    subtitleFontScale: subtitleFontScale ?? this.subtitleFontScale,
    subtitleFontStyle: subtitleFontStyle ?? this.subtitleFontStyle,
    subtitleFontWeight: identical(subtitleFontWeight, _unset)
        ? this.subtitleFontWeight
        : subtitleFontWeight as int?,
    subtitleFontFamily: identical(subtitleFontFamily, _unset)
        ? this.subtitleFontFamily
        : subtitleFontFamily as String?,
    subtitleFontFallbackFamilies:
        subtitleFontFallbackFamilies ?? this.subtitleFontFallbackFamilies,
  );

  Map<String, dynamic> toJson() => {
    'hidePlayerTranslationSubtitle': hidePlayerTranslationSubtitle,
    'subtitleOverlayRows': subtitleOverlayRows,
    'subtitleContentMode': subtitleContentMode,
    'subtitleOverlayOpacity': subtitleOverlayOpacity,
    'subtitleUpcomingLyricsBlur': subtitleUpcomingLyricsBlur,
    'showHarmonySubtitle': showHarmonySubtitle,
    'harmonySubtitleBackground': harmonySubtitleBackground,
    'subtitleFontInheritsLyrics': subtitleFontInheritsLyrics,
    'subtitleFontScale': subtitleFontScale,
    'subtitleFontStyle': subtitleFontStyle,
    'subtitleFontWeight': subtitleFontWeight,
    'subtitleFontFamily': subtitleFontFamily,
    'subtitleFontFallbackFamilies': subtitleFontFallbackFamilies,
  };

  static FoliaSubtitleSettings fromJson(Object? value) {
    if (value is! Map) return defaults;
    return FoliaSubtitleSettings(
      hidePlayerTranslationSubtitle:
          _clampBool(value['hidePlayerTranslationSubtitle'], false),
      subtitleOverlayRows:
          _clampInt(value['subtitleOverlayRows'], 1, 3, 2),
      subtitleContentMode: _clampString(
        value['subtitleContentMode'],
        const <String>['translation', 'romanization', 'both', 'none'],
        'none',
      ),
      subtitleOverlayOpacity:
          _clampDouble(value['subtitleOverlayOpacity'], 0.2, 1, 0.6),
      subtitleUpcomingLyricsBlur:
          _clampBool(value['subtitleUpcomingLyricsBlur'], true),
      showHarmonySubtitle: _clampBool(value['showHarmonySubtitle'], true),
      harmonySubtitleBackground:
          _clampBool(value['harmonySubtitleBackground'], true),
      subtitleFontInheritsLyrics:
          _clampBool(value['subtitleFontInheritsLyrics'], true),
      subtitleFontScale:
          _clampDouble(value['subtitleFontScale'], 0.85, 1.4, 1.0),
      subtitleFontStyle: _clampString(
        value['subtitleFontStyle'],
        const <String>['sans', 'serif', 'mono'],
        'sans',
      ),
      subtitleFontWeight: _normalizeFontWeight(value['subtitleFontWeight']),
      subtitleFontFamily: value['subtitleFontFamily'] is String
          ? value['subtitleFontFamily'] as String
          : null,
      subtitleFontFallbackFamilies: _clampStringList(
        value['subtitleFontFallbackFamilies'],
        const <String>[],
      ),
    );
  }

  static FoliaSubtitleSettings decode(String? encoded) {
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
      other is FoliaSubtitleSettings &&
      hidePlayerTranslationSubtitle == other.hidePlayerTranslationSubtitle &&
      subtitleOverlayRows == other.subtitleOverlayRows &&
      subtitleContentMode == other.subtitleContentMode &&
      subtitleOverlayOpacity == other.subtitleOverlayOpacity &&
      subtitleUpcomingLyricsBlur == other.subtitleUpcomingLyricsBlur &&
      showHarmonySubtitle == other.showHarmonySubtitle &&
      harmonySubtitleBackground == other.harmonySubtitleBackground &&
      subtitleFontInheritsLyrics == other.subtitleFontInheritsLyrics &&
      subtitleFontScale == other.subtitleFontScale &&
      subtitleFontStyle == other.subtitleFontStyle &&
      subtitleFontWeight == other.subtitleFontWeight &&
      subtitleFontFamily == other.subtitleFontFamily &&
      _stringListsEqual(
        subtitleFontFallbackFamilies,
        other.subtitleFontFallbackFamilies,
      );

  @override
  int get hashCode => Object.hash(
    hidePlayerTranslationSubtitle,
    subtitleOverlayRows,
    subtitleContentMode,
    subtitleOverlayOpacity,
    subtitleUpcomingLyricsBlur,
    showHarmonySubtitle,
    harmonySubtitleBackground,
    subtitleFontInheritsLyrics,
    subtitleFontScale,
    subtitleFontStyle,
    subtitleFontWeight,
    subtitleFontFamily,
    Object.hashAll(subtitleFontFallbackFamilies),
  );
}

class FoliaLyricsFontSettingsNotifier
    extends Notifier<FoliaLyricsFontSettings> {
  late SharedPreferences _prefs;

  @override
  FoliaLyricsFontSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return FoliaLyricsFontSettings.decode(
      _prefs.getString(_kFoliaLyricsFontKey),
    );
  }

  Future<void> update(
    FoliaLyricsFontSettings Function(FoliaLyricsFontSettings) patch,
  ) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kFoliaLyricsFontKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = FoliaLyricsFontSettings.defaults;
    await _prefs.remove(_kFoliaLyricsFontKey);
  }
}

final foliaLyricsFontSettingsProvider =
    NotifierProvider<
      FoliaLyricsFontSettingsNotifier,
      FoliaLyricsFontSettings
    >(FoliaLyricsFontSettingsNotifier.new);

class FoliaSubtitleSettingsNotifier extends Notifier<FoliaSubtitleSettings> {
  late SharedPreferences _prefs;

  @override
  FoliaSubtitleSettings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return FoliaSubtitleSettings.decode(_prefs.getString(_kFoliaSubtitleKey));
  }

  Future<void> update(
    FoliaSubtitleSettings Function(FoliaSubtitleSettings) patch,
  ) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kFoliaSubtitleKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = FoliaSubtitleSettings.defaults;
    await _prefs.remove(_kFoliaSubtitleKey);
  }
}

final foliaSubtitleSettingsProvider =
    NotifierProvider<FoliaSubtitleSettingsNotifier, FoliaSubtitleSettings>(
      FoliaSubtitleSettingsNotifier.new,
    );

/// Fume（浮名）调参 — 蓝本 types.ts:549-559 / fume/tuning.ts 的 8 项参数。
/// 下沉到本文件（纯数据模型、不 import registry），避免
/// fume_stage.dart → folia_stage_registry.dart → sonnet_tuning.dart
/// 的循环 import。镜像 SonnetTuning 的存储范式：独立 JSON 落 SP，
/// 键见 _kFumeTuningKey；舞台页 watch fumeTuningProvider 实时重建。
enum FumeCameraTrackingMode { stepped, smooth }

@immutable
class FumeTuning {
  const FumeTuning({
    this.renderScale = 1,
    this.renderAntialias = true,
    this.hidePrintSymbols = false,
    this.disableGeometricBackground = true,
    this.backgroundObjectOpacity = 0.5,
    this.textHoldRatio = 1,
    this.cameraTrackingMode = FumeCameraTrackingMode.smooth,
    this.cameraSpeed = 1,
    this.glowIntensity = 1,
    this.heroScale = 1,
  });

  static const FumeTuning defaults = FumeTuning();

  final double renderScale;
  final bool renderAntialias;
  final bool hidePrintSymbols;
  final bool disableGeometricBackground;
  final double backgroundObjectOpacity;
  final double textHoldRatio;
  final FumeCameraTrackingMode cameraTrackingMode;
  final double cameraSpeed;
  final double glowIntensity;
  final double heroScale;

  double get safeCameraSpeed => cameraSpeed.clamp(0.55, 1.85);
  double get safeGlow => glowIntensity.clamp(0.0, 1.8);
  double get safeHeroScale => heroScale.clamp(0.82, 1.32);
  double get safeTextHoldRatio => textHoldRatio.clamp(0.0, 1.0);

  FumeTuning copyWith({
    Object? renderScale = _unset,
    Object? renderAntialias = _unset,
    Object? hidePrintSymbols = _unset,
    Object? disableGeometricBackground = _unset,
    Object? backgroundObjectOpacity = _unset,
    Object? textHoldRatio = _unset,
    Object? cameraTrackingMode = _unset,
    Object? cameraSpeed = _unset,
    Object? glowIntensity = _unset,
    Object? heroScale = _unset,
  }) => FumeTuning(
    renderScale: identical(renderScale, _unset)
        ? this.renderScale
        : renderScale as double,
    renderAntialias: identical(renderAntialias, _unset)
        ? this.renderAntialias
        : renderAntialias as bool,
    hidePrintSymbols: identical(hidePrintSymbols, _unset)
        ? this.hidePrintSymbols
        : hidePrintSymbols as bool,
    disableGeometricBackground: identical(disableGeometricBackground, _unset)
        ? this.disableGeometricBackground
        : disableGeometricBackground as bool,
    backgroundObjectOpacity: identical(backgroundObjectOpacity, _unset)
        ? this.backgroundObjectOpacity
        : backgroundObjectOpacity as double,
    textHoldRatio: identical(textHoldRatio, _unset)
        ? this.textHoldRatio
        : textHoldRatio as double,
    cameraTrackingMode: identical(cameraTrackingMode, _unset)
        ? this.cameraTrackingMode
        : cameraTrackingMode as FumeCameraTrackingMode,
    cameraSpeed: identical(cameraSpeed, _unset)
        ? this.cameraSpeed
        : cameraSpeed as double,
    glowIntensity: identical(glowIntensity, _unset)
        ? this.glowIntensity
        : glowIntensity as double,
    heroScale: identical(heroScale, _unset)
        ? this.heroScale
        : heroScale as double,
  );

  Map<String, dynamic> toJson() => {
    'renderScale': renderScale,
    'renderAntialias': renderAntialias,
    'hidePrintSymbols': hidePrintSymbols,
    'disableGeometricBackground': disableGeometricBackground,
    'backgroundObjectOpacity': backgroundObjectOpacity,
    'textHoldRatio': textHoldRatio,
    'cameraTrackingMode': cameraTrackingMode.name,
    'cameraSpeed': cameraSpeed,
    'glowIntensity': glowIntensity,
    'heroScale': heroScale,
  };

  static FumeTuning fromJson(Object? value) {
    if (value is! Map) return defaults;
    return FumeTuning(
      renderScale: _clampDouble(value['renderScale'], 0.5, 2, 1),
      renderAntialias: _clampBool(value['renderAntialias'], true),
      hidePrintSymbols: _clampBool(value['hidePrintSymbols'], false),
      disableGeometricBackground:
          _clampBool(value['disableGeometricBackground'], true),
      backgroundObjectOpacity:
          _clampDouble(value['backgroundObjectOpacity'], 0, 1, 0.5),
      textHoldRatio: _clampDouble(value['textHoldRatio'], 0, 1, 1),
      cameraTrackingMode: value['cameraTrackingMode'] == 'stepped'
          ? FumeCameraTrackingMode.stepped
          : FumeCameraTrackingMode.smooth,
      cameraSpeed: _clampDouble(value['cameraSpeed'], 0.55, 1.85, 1),
      glowIntensity: _clampDouble(value['glowIntensity'], 0, 1.8, 1),
      heroScale: _clampDouble(value['heroScale'], 0.82, 1.32, 1),
    );
  }

  static FumeTuning decode(String? encoded) {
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
      other is FumeTuning &&
      renderScale == other.renderScale &&
      renderAntialias == other.renderAntialias &&
      hidePrintSymbols == other.hidePrintSymbols &&
      disableGeometricBackground == other.disableGeometricBackground &&
      backgroundObjectOpacity == other.backgroundObjectOpacity &&
      textHoldRatio == other.textHoldRatio &&
      cameraTrackingMode == other.cameraTrackingMode &&
      cameraSpeed == other.cameraSpeed &&
      glowIntensity == other.glowIntensity &&
      heroScale == other.heroScale;

  @override
  int get hashCode => Object.hash(
    renderScale,
    renderAntialias,
    hidePrintSymbols,
    disableGeometricBackground,
    backgroundObjectOpacity,
    textHoldRatio,
    cameraTrackingMode,
    cameraSpeed,
    glowIntensity,
    heroScale,
  );
}

class FumeTuningNotifier extends Notifier<FumeTuning> {
  late SharedPreferences _prefs;

  @override
  FumeTuning build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return FumeTuning.decode(_prefs.getString(_kFumeTuningKey));
  }

  Future<void> update(FumeTuning Function(FumeTuning) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kFumeTuningKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = FumeTuning.defaults;
    await _prefs.remove(_kFumeTuningKey);
  }
}

final fumeTuningProvider =
    NotifierProvider<FumeTuningNotifier, FumeTuning>(FumeTuningNotifier.new);

/// 流光（classic）调参 — 蓝本 types.ts:483-498 / DEFAULT_CLASSIC_TUNING。
/// 下沉到本文件（纯数据模型、不 import registry），避免循环 import。
/// 独立 JSON 落 SP（键 _kClassicTuningKey），舞台页 watch 实时重建。
@immutable
class ClassicTuning {
  const ClassicTuning({
    this.enableWordRotation = true,
    this.breathingFloatMultiplier = 1,
    this.useLegacyLayout = false,
    this.wordSpacing = 0.7,
    this.avoidOverlap = false,
  });

  static const ClassicTuning defaults = ClassicTuning();

  final bool enableWordRotation;
  final double breathingFloatMultiplier;
  final bool useLegacyLayout;
  final double wordSpacing;
  final bool avoidOverlap;

  ClassicTuning copyWith({
    Object? enableWordRotation = _unset,
    Object? breathingFloatMultiplier = _unset,
    Object? useLegacyLayout = _unset,
    Object? wordSpacing = _unset,
    Object? avoidOverlap = _unset,
  }) =>
      ClassicTuning(
        enableWordRotation: identical(enableWordRotation, _unset)
            ? this.enableWordRotation
            : enableWordRotation as bool,
        breathingFloatMultiplier: identical(breathingFloatMultiplier, _unset)
            ? this.breathingFloatMultiplier
            : breathingFloatMultiplier as double,
        useLegacyLayout: identical(useLegacyLayout, _unset)
            ? this.useLegacyLayout
            : useLegacyLayout as bool,
        wordSpacing: identical(wordSpacing, _unset)
            ? this.wordSpacing
            : wordSpacing as double,
        avoidOverlap: identical(avoidOverlap, _unset)
            ? this.avoidOverlap
            : avoidOverlap as bool,
      );

  Map<String, dynamic> toJson() => {
    'enableWordRotation': enableWordRotation,
    'breathingFloatMultiplier': breathingFloatMultiplier,
    'useLegacyLayout': useLegacyLayout,
    'wordSpacing': wordSpacing,
    'avoidOverlap': avoidOverlap,
  };

  static ClassicTuning fromJson(Object? value) {
    if (value is! Map) return defaults;
    return ClassicTuning(
      enableWordRotation: _clampBool(value['enableWordRotation'], true),
      breathingFloatMultiplier:
          _clampDouble(value['breathingFloatMultiplier'], 0, 2, 1),
      useLegacyLayout: _clampBool(value['useLegacyLayout'], false),
      wordSpacing: _clampDouble(value['wordSpacing'], 0, 2, 0.7),
      avoidOverlap: _clampBool(value['avoidOverlap'], false),
    );
  }

  static ClassicTuning decode(String? encoded) {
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
      other is ClassicTuning &&
      enableWordRotation == other.enableWordRotation &&
      breathingFloatMultiplier == other.breathingFloatMultiplier &&
      useLegacyLayout == other.useLegacyLayout &&
      wordSpacing == other.wordSpacing &&
      avoidOverlap == other.avoidOverlap;

  @override
  int get hashCode => Object.hash(
    enableWordRotation,
    breathingFloatMultiplier,
    useLegacyLayout,
    wordSpacing,
    avoidOverlap,
  );
}

class ClassicTuningNotifier extends Notifier<ClassicTuning> {
  late SharedPreferences _prefs;

  @override
  ClassicTuning build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return ClassicTuning.decode(_prefs.getString(_kClassicTuningKey));
  }

  Future<void> update(ClassicTuning Function(ClassicTuning) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kClassicTuningKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = ClassicTuning.defaults;
    await _prefs.remove(_kClassicTuningKey);
  }
}

final classicTuningProvider =
    NotifierProvider<ClassicTuningNotifier, ClassicTuning>(
      ClassicTuningNotifier.new,
    );

/// 云阶（partita）调参 — 蓝本 types.ts:519-534 / DEFAULT_PARTITA_TUNING。
/// staggerMin/staggerMax 从 JSON 读入时做 min<=max 联动修正
/// （蓝本 settingsPanels.tsx:126-139）。
@immutable
class PartitaTuning {
  const PartitaTuning({
    this.showGuideLines = true,
    this.useSemanticLayout = true,
    this.staggerMin = 20,
    this.staggerMax = 100,
    this.avoidOverlap = false,
  });

  static const PartitaTuning defaults = PartitaTuning();

  final bool showGuideLines;
  final bool useSemanticLayout;
  final double staggerMin;
  final double staggerMax;
  final bool avoidOverlap;

  PartitaTuning copyWith({
    Object? showGuideLines = _unset,
    Object? useSemanticLayout = _unset,
    Object? staggerMin = _unset,
    Object? staggerMax = _unset,
    Object? avoidOverlap = _unset,
  }) =>
      PartitaTuning(
        showGuideLines: identical(showGuideLines, _unset)
            ? this.showGuideLines
            : showGuideLines as bool,
        useSemanticLayout: identical(useSemanticLayout, _unset)
            ? this.useSemanticLayout
            : useSemanticLayout as bool,
        staggerMin: identical(staggerMin, _unset)
            ? this.staggerMin
            : staggerMin as double,
        staggerMax: identical(staggerMax, _unset)
            ? this.staggerMax
            : staggerMax as double,
        avoidOverlap: identical(avoidOverlap, _unset)
            ? this.avoidOverlap
            : avoidOverlap as bool,
      );

  Map<String, dynamic> toJson() => {
    'showGuideLines': showGuideLines,
    'useSemanticLayout': useSemanticLayout,
    'staggerMin': staggerMin,
    'staggerMax': staggerMax,
    'avoidOverlap': avoidOverlap,
  };

  static PartitaTuning fromJson(Object? value) {
    if (value is! Map) return defaults;
    var min = _clampDouble(value['staggerMin'], 0, 180, 20);
    var max = _clampDouble(value['staggerMax'], 0, 180, 100);
    if (min > max) {
      final swapped = min;
      min = max;
      max = swapped;
    }
    return PartitaTuning(
      showGuideLines: _clampBool(value['showGuideLines'], true),
      useSemanticLayout: _clampBool(value['useSemanticLayout'], true),
      staggerMin: min,
      staggerMax: max,
      avoidOverlap: _clampBool(value['avoidOverlap'], false),
    );
  }

  static PartitaTuning decode(String? encoded) {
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
      other is PartitaTuning &&
      showGuideLines == other.showGuideLines &&
      useSemanticLayout == other.useSemanticLayout &&
      staggerMin == other.staggerMin &&
      staggerMax == other.staggerMax &&
      avoidOverlap == other.avoidOverlap;

  @override
  int get hashCode => Object.hash(
    showGuideLines,
    useSemanticLayout,
    staggerMin,
    staggerMax,
    avoidOverlap,
  );
}

class PartitaTuningNotifier extends Notifier<PartitaTuning> {
  late SharedPreferences _prefs;

  @override
  PartitaTuning build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return PartitaTuning.decode(_prefs.getString(_kPartitaTuningKey));
  }

  Future<void> update(PartitaTuning Function(PartitaTuning) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kPartitaTuningKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = PartitaTuning.defaults;
    await _prefs.remove(_kPartitaTuningKey);
  }
}

final partitaTuningProvider =
    NotifierProvider<PartitaTuningNotifier, PartitaTuning>(
      PartitaTuningNotifier.new,
    );

/// 倾诉（tilt）调参 — 蓝本 types.ts:608-620 / DEFAULT_TILT_TUNING。
/// 'default' 是 Dart 关键字，枚举值用 defaultScheme（JSON 里仍是 'default'）。
enum TiltColorScheme { defaultScheme, swap, accentAll, primaryAll }

@immutable
class TiltTuning {
  const TiltTuning({
    this.splitProbability = 0.75,
    this.tiltStyleProbability = 0.35,
    this.colorScheme = TiltColorScheme.defaultScheme,
  });

  static const TiltTuning defaults = TiltTuning();

  final double splitProbability;
  final double tiltStyleProbability;
  final TiltColorScheme colorScheme;

  TiltTuning copyWith({
    Object? splitProbability = _unset,
    Object? tiltStyleProbability = _unset,
    Object? colorScheme = _unset,
  }) =>
      TiltTuning(
        splitProbability: identical(splitProbability, _unset)
            ? this.splitProbability
            : splitProbability as double,
        tiltStyleProbability: identical(tiltStyleProbability, _unset)
            ? this.tiltStyleProbability
            : tiltStyleProbability as double,
        colorScheme: identical(colorScheme, _unset)
            ? this.colorScheme
            : colorScheme as TiltColorScheme,
      );

  Map<String, dynamic> toJson() => {
    'splitProbability': splitProbability,
    'tiltStyleProbability': tiltStyleProbability,
    'colorScheme': _tiltSchemeToJson(colorScheme),
  };

  static String _tiltSchemeToJson(TiltColorScheme scheme) => switch (scheme) {
    TiltColorScheme.defaultScheme => 'default',
    TiltColorScheme.swap => 'swap',
    TiltColorScheme.accentAll => 'accentAll',
    TiltColorScheme.primaryAll => 'primaryAll',
  };

  static TiltColorScheme _tiltSchemeFromJson(Object? value) =>
      switch (value) {
        'default' => TiltColorScheme.defaultScheme,
        'swap' => TiltColorScheme.swap,
        'accentAll' => TiltColorScheme.accentAll,
        'primaryAll' => TiltColorScheme.primaryAll,
        _ => TiltColorScheme.defaultScheme,
      };

  static TiltTuning fromJson(Object? value) {
    if (value is! Map) return defaults;
    return TiltTuning(
      splitProbability: _clampDouble(value['splitProbability'], 0, 1, 0.75),
      tiltStyleProbability:
          _clampDouble(value['tiltStyleProbability'], 0, 1, 0.35),
      colorScheme: _tiltSchemeFromJson(value['colorScheme']),
    );
  }

  static TiltTuning decode(String? encoded) {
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
      other is TiltTuning &&
      splitProbability == other.splitProbability &&
      tiltStyleProbability == other.tiltStyleProbability &&
      colorScheme == other.colorScheme;

  @override
  int get hashCode =>
      Object.hash(splitProbability, tiltStyleProbability, colorScheme);
}

class TiltTuningNotifier extends Notifier<TiltTuning> {
  late SharedPreferences _prefs;

  @override
  TiltTuning build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return TiltTuning.decode(_prefs.getString(_kTiltTuningKey));
  }

  Future<void> update(TiltTuning Function(TiltTuning) patch) async {
    final next = patch(state);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kTiltTuningKey, next.encode());
  }

  Future<void> resetToDefaults() async {
    state = TiltTuning.defaults;
    await _prefs.remove(_kTiltTuningKey);
  }
}

final tiltTuningProvider =
    NotifierProvider<TiltTuningNotifier, TiltTuning>(TiltTuningNotifier.new);

/// 参数抽屉（右侧）是否打开。⋯ 菜单里的「舞台参数」置 true，
/// 舞台页监听到后把抽屉叠在舞台右侧；离开 Folia 模式时舞台页
/// 在 dispose 里复位。
final foliaParamsDrawerVisibleProvider = StateProvider<bool>((ref) => false);

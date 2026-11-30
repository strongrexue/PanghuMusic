import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/settings_store.dart';

// B 组 13 个歌词样式的可调参数（抽屉「歌词动画」tab）。
//
// 为什么用表驱动而不是每个样式一套 Tuning 类：
//   1) 13 套 @immutable 类 + copyWith + toJson + Notifier ≈ 2000 行样板，
//      且每套都要下沉到不 import registry 的文件才能避开循环 import；
//   2) 抽屉只需按 schema 渲染控件，stage 只需按 key 取值，改动面最小；
//   3) 参数是否「真的接进渲染」由各 stage 的读取点决定，schema 只描述
//      蓝本面板里用户可感知的项（已参与渲染的 A 类），不列内部常量。
//
// 取值一律带默认值；SP 缺失/损坏/越界时回落到 Dart 当前默认，
// 保证更新前后画面一致（除非用户主动改）。

const String _kBGroupTuningsKey = 'folia_b_group_tunings';

/// 一个可调参数的描述。抽屉按 kind 渲染控件；stage 按 key 取值。
@immutable
class FoliaParamSpec {
  const FoliaParamSpec.slider({
    required this.key,
    required this.label,
    required this.defaultValue,
    required this.min,
    required this.max,
    required this.step,
    this.unit = '',
  })  : kind = FoliaParamKind.slider,
        options = const [],
        optionLabels = const [],
        maxLength = null;

  const FoliaParamSpec.toggle({
    required this.key,
    required this.label,
    required this.defaultValue,
  })  : kind = FoliaParamKind.toggle,
        min = 0,
        max = 1,
        step = 1,
        unit = '',
        options = const [],
        optionLabels = const [],
        maxLength = null;

  const FoliaParamSpec.options({
    required this.key,
    required this.label,
    required this.defaultValue,
    required this.options,
    this.optionLabels = const [],
  })  : kind = FoliaParamKind.options,
        min = 0,
        max = 0,
        step = 1,
        unit = '',
        maxLength = null;

  const FoliaParamSpec.text({
    required this.key,
    required this.label,
    required this.defaultValue,
    this.maxLength = 120,
  })  : kind = FoliaParamKind.text,
        min = 0,
        max = 0,
        step = 1,
        unit = '',
        options = const [],
        optionLabels = const [];

  final String key;
  final String label;
  final Object defaultValue;
  final FoliaParamKind kind;
  final double min;
  final double max;
  final double step;
  final String unit;
  final List<String> options;
  final List<String> optionLabels;
  final int? maxLength;
}

enum FoliaParamKind { slider, toggle, options, text }

FoliaParamSpec _s(String k, String l, double d, double min, double max,
        [double step = 0.05, String unit = '']) =>
    FoliaParamSpec.slider(
        key: k, label: l, defaultValue: d, min: min, max: max, step: step,
        unit: unit);
FoliaParamSpec _b(String k, String l, bool d) =>
    FoliaParamSpec.toggle(key: k, label: l, defaultValue: d);
FoliaParamSpec _o(String k, String l, String d, List<String> opts,
        [List<String> labels = const []]) =>
    FoliaParamSpec.options(
        key: k, label: l, defaultValue: d, options: opts, optionLabels: labels);

/// styleId -> 参数列表。顺序即抽屉显示顺序。
/// 只列「Dart 渲染链路真正读取」的项；纯内部常量与未接线字段不列，
/// 避免用户调了没反应。
final Map<String, List<FoliaParamSpec>> kBGroupParamSpecs = {
  'cadenza': [
    _s('fontScale', '字体比例', 1.12, 0.7, 1.5),
    _s('widthRatio', '行宽', 0.72, 0.4, 1.0),
    _s('motionAmount', '动势', 1.0, 0, 1.5),
    _s('glowIntensity', '辉光', 1.0, 0, 1.6),
    _s('haloBreathStrength', '心象晕光', 1.0, 0, 1),
    _s('scatterDriftStrength', '字云浮散', 1.0, 0, 1),
  ],
  'claddagh': [
    _s('focusScaleRatio', '主歌词放大倍率', 0.65, 0, 1.5),
    _s('radiusScale', '轨道半径', 1.0, 0.5, 1.5),
    _s('ellipseTiltDeg', '轨道倾斜度', 30.0, 0, 60, 1, '°'),
    _b('showAxisLine', '中间轴线', true),
    _s('letterSpacingOffset', '主歌词字符间距', 0.0, -5, 20, 0.5),
    _s('positionX', '左右位置', 0.0, -40, 40, 1, '%'),
    _s('positionY', '上下位置', 0.0, -40, 40, 1, '%'),
  ],
  'cappella': [
    _b('showEmoMessages', '显示表情包', true),
    _o('animationIntensity', '动画强度', 'normal', ['calm', 'normal', 'chaotic'],
        ['平静', '标准', '混乱']),
  ],
  'monet': [
    _s('fontScale', '字体缩放', 1.2, 0.7, 1.5),
    _b('mirrorLayout', '歌词左右镜像', false),
    _b('keywordColoringEnabled', '关键字着色', true),
    _b('showAudioVisualization', '音频图案', true),
    _o('audioStyle', '频谱样式', 'bar', ['bar', 'line'], ['柱状', '线条']),
    _o('portraitStyle', '封面形状', 'square', ['rectangle', 'square'],
        ['长方形', '正方形']),
    _s('backgroundOverlayOpacity', '主题叠色强度', 0.74, 0, 1),
  ],
  // 花火 (hanabi) — 蓝本 A 类参与渲染字段。
  // 9 项基础 + 8 项增强（ornamentAmount/riseSpeed/spin/ambient/launches/
  // overlayFrame/collage/renderQuality），全部在增强模块中有真实消费点。
  'hanabi': [
    _o('colorMode', '配色', 'mixed', ['mixed', 'vivid', 'theme'],
        ['混合', '鲜艳', '主题']),
    _s('sparkAmount', '火花数量', 1.0, 0, 2),
    _s('textMotion', '文字动作', 1.0, 0, 2),
    _s('blockOpacity', '字底色块', 1.0, 0, 1),
    _s('glow', '烟花辉光', 1.0, 0, 2),
    _s('bloom', '整体辉光', 0.8, 0, 2),
    _s('chorusBloom', '副歌辉光', 1.3, 0, 2),
    _b('textOnly', '仅显示歌词文字', false),
    _s('sky', '夜空', 0.85, 0, 1),
    _s('ornamentAmount', '装饰密度', 1.0, 0, 2),
    _s('riseSpeed', '镜头上浮', 1.0, 0, 2),
    _s('spin', '世界旋转', 1.0, 0, 2),
    _s('ambient', '夜空环境', 1.0, 0, 2),
    _b('launches', '升空弹', true),
    _b('overlayFrame', '画面边框', true),
    _s('collage', '拼贴贴纸', 1.0, 0, 2),
    _o('renderQuality', '画质档', 'full', ['full', 'balanced', 'low'],
        ['高', '均衡', '低']),
  ],
  // 凝彩 (tempera) — 蓝本 DEFAULT_TEMPERA_TUNING 全部 A 类参与渲染字段
  // (src/types.ts:888-914 / TemperaSettingsPanel.tsx:103-228)。
  'tempera': [
    _s('cameraIntensity', '镜头律动强度', 1.0, 0, 2, 0.05),
    _s('glyphMotion', '逐字动势', 1.0, 0, 2, 0.05),
    _b('wholeLineLyrics', '整句成镜', false),
    _s('glyphSettleStretch', '逐字落定节奏', 0.5, 0, 1, 0.05),
    _s('depthOfField', '景深', 1.0, 0, 2, 0.05),
    _s('depthPan', '景深视差', 1.0, 0, 2, 0.05),
    _s('glyphDepth', '逐字景深', 1.0, 0, 2, 0.05),
    _o('colorMode', '配色模式', 'duo', ['mono', 'duo', 'gradient'],
        ['单色', '双色', '渐变']),
    _b('showBlocks', '色块场景', true),
    _b('showDecor', '装饰元素', true),
    _b('showCornerMarks', '边角线框', true),
    _b('textInversion', '文字动态反色', true),
    _s('layerImageFrequency', '图片层频率', 0.6, 0, 1, 0.05),
    _b('enableTransitions', '段落转场', true),
    _s('textureResolution', '纹理精度', 1.5, 0.5, 4, 0.25),
    _b('postProcessEnabled', '后处理', true),
    _b('postProcessTextureCompression', '后处理压缩', false),
    _s('postProcessGrain', '颗粒', 0.2, 0, 1, 0.05),
    _s('postProcessContrast', '对比度', 0.0, 0, 1, 0.05),
    _s('postProcessRgbShift', 'RGB 偏移', 0.0, 0, 1, 0.05),
    _s('postProcessVignette', '暗角', 0.85, 0, 2, 0.05),
    _s('postProcessLensDistortion', '透镜畸变', 0.3, 0, 2, 0.05),
  ],
  'lumiere': [
    _s('maxShotDuration', '单镜头最长时长', 7.0, 3, 12, 0.5, 's'),
    _s('maxLinesPerShot', '单镜头最多行数', 2.0, 1, 4, 1),
    _s('longLine', '长句独立成镜阈值', 3.6, 1, 8, 0.1),
    _s('bridgeGap', '间奏镜头空隙阈值', 4.0, 1, 10, 0.5),
  ],
  'metaphor': [
    _s('cutPace', '切换快慢', 1.0, 0.4, 2),
    _b('negative', '反相镜头', true),
    _b('transitions', '转场', true),
    _s('flow', '流体', 1.0, 0, 2),
    _s('grain', '颗粒', 1.0, 0, 2),
    _s('halftone', '网点大小', 1.0, 0.5, 2.5),
  ],
  'pendolo': [
    _s('arcRadius', '轮盘半径', 0.42, 0.25, 0.8, 0.01),
    _s('arcAngleDeg', '弧度角度', 100.0, 40, 160, 5, '°'),
    _s('wheelCenterX', '轮盘水平位置', 0.0, -0.2, 0.4, 0.01),
    _s('tickSnappiness', '擒纵咬合力度', 2.0, 0.5, 2, 0.1),
    _s('activeScale', '聚焦句缩放', 1.25, 1, 1.6),
    _o('decor', '机械齿轮饰线', 'subtle', ['none', 'subtle', 'full'],
        ['无', '半透明', '完整']),
    _b('centerGradient', '齿轮中央深色渐变', true),
    _b('cover', '表盘显示专辑封面', false),
    _b('lineGlow', '线条发光效果', false),
    _b('mirror', '歌词左右镜像', false),
  ],
  'diorama': [
    _s('cameraSpeed', '镜头速度', 1.0, 0.55, 1.85),
    _s('motionAmount', '运动幅度', 1.0, 0.4, 1.6),
    _s('audioReactivity', '点云音频响应', 0.8, 0, 1.5),
    _s('particleDensity', '点云密度', 576.0, 96, 1536, 24),
    _s('particleScale', '点云整体体积', 1.0, 0.65, 1.6),
    _s('fontPx', '字号', 0.62, 0.3, 1.2, 0.02),
    _s('fogNear', '近雾距离', 12.0, 4, 24, 1),
    _s('fogFar', '远雾距离', 30.0, 16, 60, 1),
    _b('glowEnabled', '普通辉光跟唱', true),
    _b('soulEnabled', '灵魂出窍跟唱', false),
    _s('soulIntensity', '灵魂出窍强度', 1.0, 0.1, 1.5),
    _b('keywordColoringEnabled', '关键字着色', true),
  ],
  'nebbia': [
    _s('writeSpeed', '书写速度', 1.0, 0.4, 2.5),
    _s('holdSec', '下一句开始后保持', 6.0, 0, 6, 0.1, 's'),
    _s('refogSec', '重新起雾用时', 5.0, 0.5, 12, 0.5, 's'),
  ],
  'machi': [
    _o('scene', '场景', 'auto', ['auto', 'konbini', 'station', 'kowloon'],
        ['自动', '便利店', '车站', '九龙']),
    _o('timeOfDay', '时间', 'auto', ['auto', 'day', 'dusk', 'night'],
        ['自动', '白天', '黄昏', '夜晚']),
    _o('weather', '天气', 'auto', ['auto', 'clear', 'rain', 'snow', 'fog'],
        ['自动', '晴', '雨', '雪', '雾']),
    _o('camera', '视角', 'default', ['default', 'custom'], ['默认', '自定义']),
    _s('views.konbini.azimuth', '便利店水平转角', 0.0, -75, 75, 1, '°'),
    _s('views.konbini.elevation', '便利店俯仰', 0.0, -12, 40, 1, '°'),
    _s('views.konbini.zoom', '便利店远近', 1.0, 0.5, 2.8),
    _s('views.station.azimuth', '车站水平转角', 0.0, -75, 75, 1, '°'),
    _s('views.station.elevation', '车站俯仰', 0.0, -12, 40, 1, '°'),
    _s('views.station.zoom', '车站远近', 1.0, 0.5, 2.8),
    _s('views.kowloon.azimuth', '九龙水平转角', 0.0, -75, 75, 1, '°'),
    _s('views.kowloon.elevation', '九龙俯仰', 0.0, -12, 40, 1, '°'),
    _s('views.kowloon.zoom', '九龙远近', 1.0, 0.5, 2.8),
    _b('motion', '运镜', false),
    _s('motionSpeed', '运镜速度', 1.0, 0.25, 3),
    _o('aperture', '光圈', '8', ['1.4', '2', '2.8', '4', '5.6', '8', '11', '16']),
    _s('dof', '景深强度', 1.0, 0, 2),
    _s('dofRange', '清晰范围', 1.0, 0.3, 3),
    _s('tiltShift', '移轴', 0.3, 0, 1),
    _o('focus', '对焦', 'center', ['center', 'lyrics', 'manual'],
        ['中心', '歌词', '手动']),
    _s('focusOffset', '对焦前后', 0.0, -10, 10, 0.1),
    _b('simulatedBeat', '模拟节拍', true),
    _o('quality.renderScale', '分辨率', 'global', ['global', '1', '0.75', '0.5'],
        ['跟随全局', '1', '0.75', '0.5']),
    _o('quality.antialias', '抗锯齿', 'global',
        ['global', 'off', 'fxaa', 'smaa', 'ssaa'],
        ['跟随全局', '关', 'FXAA', 'SMAA', 'SSAA']),
    _o('quality.shadows', '阴影', 'high', ['off', 'low', 'high'],
        ['关', '低', '高']),
    _o('quality.reflections', '倒影', 'high', ['off', 'low', 'high'],
        ['关', '低', '高']),
    _b('quality.glow', '辉光与光条', true),
  ],
  // kinetic 蓝本 tuning 为空 {}（kinetic/tuning.ts:3-31），
  // 设置面板只有「打开原版编辑台」按钮，Flutter 侧无等价能力，
  // 抽屉显示「该样式没有动画参数」而不是商籁面板。
  'kinetic': [],
};

/// 全部 B 组样式的取值表。按 styleId + key 存扁平 map，
/// 只存与默认值不同的项，SP 体积小、升级新增字段自动回落默认。
@immutable
class FoliaBGroupTunings {
  const FoliaBGroupTunings([Map<String, Map<String, dynamic>>? values])
      : _values = values ?? const {};

  final Map<String, Map<String, dynamic>> _values;

  static FoliaBGroupTunings get defaults => const FoliaBGroupTunings();

  T get<T>(String style, String key, T fallback) {
    final v = _values[style]?[key];
    if (v is T) return v;
    // JSON 解码后 int 可能变 double（或反过来），做一次数值兼容。
    if (T == double && v is num) return v.toDouble() as T;
    if (T == int && v is num) return v.round() as T;
    return fallback;
  }

  double d(String style, String key, double fallback) =>
      get<double>(style, key, fallback);
  bool b(String style, String key, bool fallback) =>
      get<bool>(style, key, fallback);
  String s(String style, String key, String fallback) =>
      get<String>(style, key, fallback);

  FoliaBGroupTunings withValue(String style, String key, Object value) {
    final spec = kBGroupParamSpecs[style];
    if (spec == null) return this;
    final found = spec.where((p) => p.key == key);
    if (found.isEmpty) return this;
    final p = found.first;
    final next = Map<String, Map<String, dynamic>>.from(
      _values.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v))),
    );
    final bucket = next.putIfAbsent(style, () => {});
    if (value == p.defaultValue) {
      bucket.remove(key);
      if (bucket.isEmpty) next.remove(style);
    } else {
      bucket[key] = value;
    }
    return FoliaBGroupTunings(next);
  }

  FoliaBGroupTunings resetStyle(String style) {
    if (!_values.containsKey(style)) return this;
    final next = Map<String, Map<String, dynamic>>.from(_values);
    next.remove(style);
    return FoliaBGroupTunings(next);
  }

  Map<String, dynamic> toJson() => _values;

  static FoliaBGroupTunings decode(String? encoded) {
    if (encoded == null) return defaults;
    try {
      final raw = jsonDecode(encoded);
      if (raw is! Map) return defaults;
      final cleaned = <String, Map<String, dynamic>>{};
      raw.forEach((style, value) {
        if (value is! Map || !kBGroupParamSpecs.containsKey(style)) return;
        final spec = {for (final p in kBGroupParamSpecs[style]!) p.key: p};
        final bucket = <String, dynamic>{};
        value.forEach((key, v) {
          final p = spec[key];
          if (p == null) return;
          final checked = _coerce(v, p);
          if (checked != null && checked != p.defaultValue) bucket[key] = checked;
        });
        if (bucket.isNotEmpty) cleaned[style as String] = bucket;
      });
      return FoliaBGroupTunings(cleaned);
    } catch (_) {
      return defaults;
    }
  }

  static Object? _coerce(Object? v, FoliaParamSpec p) {
    switch (p.kind) {
      case FoliaParamKind.slider:
        if (v is! num) return null;
        final d = v.toDouble();
        // 越界视为损坏数据：回落到默认值，而不是静默 clamp 到边界。
        return d >= p.min && d <= p.max ? d : null;
      case FoliaParamKind.toggle:
        return v is bool ? v : null;
      case FoliaParamKind.options:
        return v is String && p.options.contains(v) ? v : null;
      case FoliaParamKind.text:
        return v is String ? v : null;
    }
  }

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is FoliaBGroupTunings && mapEquals(_values, other._values);

  @override
  int get hashCode => Object.hashAll(
        _values.entries.map((e) => MapEntry(e.key, Object.hashAll(e.value.entries))),
      );
}

class FoliaBGroupTuningsNotifier extends Notifier<FoliaBGroupTunings> {
  late SharedPreferences _prefs;

  @override
  FoliaBGroupTunings build() {
    _prefs = ref.read(sharedPreferencesProvider);
    return FoliaBGroupTunings.decode(_prefs.getString(_kBGroupTuningsKey));
  }

  Future<void> setValue(String style, String key, Object value) async {
    final next = state.withValue(style, key, value);
    if (next == state) return;
    state = next;
    await _prefs.setString(_kBGroupTuningsKey, next.encode());
  }

  Future<void> resetStyle(String style) async {
    final next = state.resetStyle(style);
    if (next == state) return;
    state = next;
    if (next == FoliaBGroupTunings.defaults) {
      await _prefs.remove(_kBGroupTuningsKey);
    } else {
      await _prefs.setString(_kBGroupTuningsKey, next.encode());
    }
  }
}

final foliaBGroupTuningsProvider =
    NotifierProvider<FoliaBGroupTuningsNotifier, FoliaBGroupTunings>(
        FoliaBGroupTuningsNotifier.new);

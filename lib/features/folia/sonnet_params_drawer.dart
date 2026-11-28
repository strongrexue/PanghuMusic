import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sonnet_mg.dart';
import 'sonnet_tuning.dart';

// 商籁参数抽屉（方案 B：右侧抽屉，⋯ 菜单 → 舞台参数）。
//
// 内容是蓝本设置页的 SonnetTuning 面板（SonnetSettingsPanel.tsx，
// 5 组）+ 通用背景 4 项，中文名一律用蓝本原文；11 个 folium
// tunables 是纯 mod API，不进 UI。改动即时生效：每一次滑动/开关
// 都写 sonnetTuningProvider / foliaCommonBackgroundProvider，
// 舞台页 watch 到后实时重建舞台。
//
// 宽：屏宽 ×45%，夹在 360–540dp 之间。800dp 横屏手机上是
// 360dp（占屏 45%），舞台左侧留 440dp（55%）；宽屏封顶
// 540dp。下限 360dp 保证滑块行可用。
class SonnetParamsDrawer extends ConsumerWidget {
  const SonnetParamsDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tuning = ref.watch(sonnetTuningProvider);
    final common = ref.watch(foliaCommonBackgroundProvider);
    final scheme = Theme.of(context).colorScheme;
    final width = (MediaQuery.sizeOf(context).width * 0.45).clamp(360.0, 540.0);
    // 磨砂玻璃：BackdropFilter 模糊背后的舞台 + 半透明 surface。
    // surface 本身跟随亮暗（浅色白玻璃、深色黑玻璃）。模糊取
    // 10px：背后舞台一直在动，强度再大就吃性能；再小则看不出
    // 玻璃感。左侧一条细边分隔舞台与抽屉。
    return SizedBox(
      width: width,
      height: double.infinity,
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.75),
              border: Border(
                left: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            // 透明 Material：SwitchListTile 的水波纹画在最近的
            // Material 祖先上，玻璃层本身是 DecoratedBox，没有它
            //  ink 会被玻璃背景盖住（ListTile 会直接断言报错）。
            child: Material(
              color: Colors.transparent,
              child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              onReset: () async {
                await ref.read(sonnetTuningProvider.notifier).resetToDefaults();
                await ref
                    .read(foliaCommonBackgroundProvider.notifier)
                    .resetToDefaults();
              },
              onClose: () => ref
                  .read(foliaParamsDrawerVisibleProvider.notifier)
                  .state = false,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _Group(
                    title: '渲染质量',
                    children: [
                      _SliderRow(
                        label: '纹理分辨率',
                        value: tuning.textureResolution,
                        min: 0.5,
                        max: 4,
                        divisions: 14,
                        format: _times,
                        // 当前实现是矢量渲染，没有纹理分辨率概念：
                        // 只存蓝本默认值，不接渲染。
                        onChanged: null,
                        note: '当前实现为矢量渲染，无纹理分辨率概念，此项不起作用。',
                      ),
                      const _Note(
                        '提高纹理分辨率会增加 GPU 显存占用和渲染负载，可能影响性能。',
                      ),
                    ],
                  ),
                  _Group(
                    title: '渲染',
                    children: [
                      _DisabledDropdownRow<SonnetRenderScale>(
                        label: '歌词画布分辨率',
                        value: tuning.renderScale,
                        options: SonnetRenderScale.values,
                        note: '跟随全局（当前无全局渲染挡位，矢量渲染由引擎处理）。',
                      ),
                      _DisabledSegmentedRow<SonnetRenderAntialias>(
                        label: '歌词画布抗锯齿',
                        value: tuning.renderAntialias,
                        options: SonnetRenderAntialias.values,
                        note: '跟随全局（当前无全局渲染挡位，矢量渲染由引擎处理）。',
                      ),
                    ],
                  ),
                  _Group(
                    title: '动态与构图',
                    children: [
                      _SliderRow(
                        label: '镜头运动强度',
                        value: tuning.cameraIntensity,
                        min: 0,
                        max: 0.7,
                        divisions: 14,
                        format: _times,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(cameraIntensity: value)),
                      ),
                      _SliderRow(
                        label: '文字动势',
                        value: tuning.typographyMotion,
                        min: 0,
                        max: 2,
                        divisions: 40,
                        format: _times,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(typographyMotion: value),
                            ),
                      ),
                      _SliderRow(
                        label: '背景短线密度',
                        value: tuning.mgDensity,
                        min: 0,
                        max: 2,
                        divisions: 40,
                        format: _times,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(mgDensity: value)),
                      ),
                    ],
                  ),
                  _Group(
                    title: '后处理',
                    children: [
                      SwitchListTile(
                        title: const Text('整体后处理滤镜'),
                        value: tuning.postProcessEnabled,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(postProcessEnabled: value),
                            ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      ..._postSliders(context, ref, tuning),
                    ],
                  ),
                  _Group(
                    title: '显示内容',
                    children: [
                      _SegmentedRow<SonnetOuterFrameMode>(
                        label: '外层边框',
                        value: tuning.outerFrameMode,
                        options: const [
                          (SonnetOuterFrameMode.none, '完全隐藏'),
                          (SonnetOuterFrameMode.frame, '仅显示框架'),
                          (SonnetOuterFrameMode.full, '完全显示'),
                        ],
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(outerFrameMode: value)),
                      ),
                      _SwitchRow(
                        label: '仅显示文字',
                        value: tuning.showOnlyText,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(showOnlyText: value)),
                      ),
                      _SwitchRow(
                        label: '轨迹线',
                        value: tuning.showGuide,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(showGuide: value)),
                      ),
                      _SwitchRow(
                        label: '主场景',
                        value: tuning.showBackgroundMg,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(showBackgroundMg: value),
                            ),
                      ),
                      _SwitchRow(
                        label: '文字浮标',
                        value: tuning.showFixedGeo,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update((t) => t.copyWith(showFixedGeo: value)),
                      ),
                      _SwitchRow(
                        label: '巨型装饰镂空文字',
                        value: tuning.showGiantDecorativeText,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(
                                showGiantDecorativeText: value,
                              ),
                            ),
                      ),
                      _SwitchRow(
                        label: '背景装饰',
                        value: tuning.showBackgroundDecor,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(showBackgroundDecor: value),
                            ),
                      ),
                      _SwitchRow(
                        label: '场景转场',
                        value: tuning.enableTransitions,
                        onChanged: (value) => ref
                            .read(sonnetTuningProvider.notifier)
                            .update(
                              (t) => t.copyWith(enableTransitions: value),
                            ),
                      ),
                    ],
                  ),
                  _Group(
                    title: '通用背景',
                    children: [
                      _SwitchRow(
                        label: '禁用暗角',
                        value: common.disableVignette,
                        onChanged: (value) => ref
                            .read(foliaCommonBackgroundProvider.notifier)
                            .update(
                              (c) => c.copyWith(disableVignette: value),
                            ),
                      ),
                      _SwitchRow(
                        label: '隐藏通用几何背景',
                        value: common.disableGeometricBackground,
                        onChanged: (value) => ref
                            .read(foliaCommonBackgroundProvider.notifier)
                            .update(
                              (c) => c.copyWith(
                                disableGeometricBackground: value,
                              ),
                            ),
                      ),
                      _SwitchRow(
                        label: '添加封面色彩',
                        value: common.useCoverColorBg,
                        onChanged: (value) => ref
                            .read(foliaCommonBackgroundProvider.notifier)
                            .update(
                              (c) => c.copyWith(useCoverColorBg: value),
                            ),
                      ),
                      _SliderRow(
                        label: '叠层透明度',
                        value: common.opacity,
                        min: 0,
                        max: 1,
                        divisions: 20,
                        format: (value) => '${(value * 100).round()}%',
                        enabled: common.useCoverColorBg,
                        onChanged: (value) => ref
                            .read(foliaCommonBackgroundProvider.notifier)
                            .update((c) => c.copyWith(opacity: value)),
                      ),
                      const _Note('封面色彩流体层尚未移植：开关与透明度已保存，待后续实现。'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    ),
    ),
    );
  }

  List<Widget> _postSliders(
    BuildContext context,
    WidgetRef ref,
    SonnetTuning tuning,
  ) {
    final enabled = tuning.postProcessEnabled;
    final notifier = ref.read(sonnetTuningProvider.notifier);
    Widget slider({
      required String label,
      required double value,
      required double max,
      required SonnetTuning Function(SonnetTuning current, double value)
      patch,
    }) => _SliderRow(
      label: label,
      value: value,
      min: 0,
      max: max,
      divisions: (max / 0.05).round(),
      format: _times,
      enabled: enabled,
      onChanged: enabled
          ? (v) => notifier.update((t) => patch(t, v))
          : null,
    );
    return [
      slider(
        label: '胶片颗粒',
        value: tuning.postProcessGrain,
        max: 1,
        patch: (t, v) => t.copyWith(postProcessGrain: v),
      ),
      slider(
        label: '对比度增强',
        value: tuning.postProcessContrast,
        max: 1,
        patch: (t, v) => t.copyWith(postProcessContrast: v),
      ),
      slider(
        label: 'RGB 色差',
        value: tuning.postProcessRgbShift,
        max: 1,
        patch: (t, v) => t.copyWith(postProcessRgbShift: v),
      ),
      slider(
        label: '透镜扭曲',
        value: tuning.postProcessLensDistortion,
        max: 2,
        patch: (t, v) => t.copyWith(postProcessLensDistortion: v),
      ),
      slider(
        label: '透镜色散',
        value: tuning.postProcessLensDispersion,
        max: 1,
        patch: (t, v) => t.copyWith(postProcessLensDispersion: v),
      ),
      slider(
        label: '半调网点',
        value: tuning.postProcessHalftone,
        max: 1,
        patch: (t, v) => t.copyWith(postProcessHalftone: v),
      ),
      slider(
        label: '暗角',
        value: tuning.postProcessVignette,
        max: 2,
        patch: (t, v) => t.copyWith(postProcessVignette: v),
      ),
    ];
  }
}

String _times(double value) => '×${value.toStringAsFixed(2)}';

class _Header extends StatelessWidget {
  const _Header({required this.onReset, required this.onClose});

  final VoidCallback onReset;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          // 标题可省：窄抽屉里标题 + 恢复默认 + × 三者不能互相挤截。
          Flexible(
            child: Text(
              '舞台参数 · 商籁',
              style: Theme.of(context).textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          TextButton(
            onPressed: onReset,
            // 紧凑按钮：默认 TextButton 的最小尺寸会在窄抽屉里
            // 把「恢复默认」四个字截断，收掉内边距与点击区。
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('恢复默认'),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: '关闭',
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Divider(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
    this.enabled = true,
    this.note,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value) format;
  final ValueChanged<double>? onChanged;
  final bool enabled;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final disabled = !enabled || onChanged == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const Spacer(),
              Text(
                format(value),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: disabled
                      ? Theme.of(context).disabledColor
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: disabled ? null : onChanged,
          ),
          if (note != null) _Note(note!),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}

class _SegmentedRow<T> extends StatelessWidget {
  const _SegmentedRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          SegmentedButton<T>(
            segments: [
              for (final (option, label) in options)
                ButtonSegment<T>(value: option, label: Text(label)),
            ],
            selected: {value},
            onSelectionChanged: (selected) {
              if (selected.isNotEmpty) onChanged(selected.first);
            },
          ),
        ],
      ),
    );
  }
}

/// 置灰的下拉行：当前实现没有消费点，只展示蓝本默认值。
class _DisabledDropdownRow<T> extends StatelessWidget {
  const _DisabledDropdownRow({
    required this.label,
    required this.value,
    required this.options,
    required this.note,
  });

  final String label;
  final T value;
  final List<T> options;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const Spacer(),
              DropdownButton<T>(
                value: value,
                items: [
                  for (final option in options)
                    DropdownMenuItem<T>(
                      value: option,
                      child: Text((option as dynamic).label as String),
                    ),
                ],
                onChanged: null,
              ),
            ],
          ),
          _Note(note),
        ],
      ),
    );
  }
}

/// 置灰的分段行：当前实现没有消费点，只展示蓝本默认值。
class _DisabledSegmentedRow<T> extends StatelessWidget {
  const _DisabledSegmentedRow({
    required this.label,
    required this.value,
    required this.options,
    required this.note,
  });

  final String label;
  final T value;
  final List<T> options;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          SegmentedButton<T>(
            segments: [
              for (final option in options)
                ButtonSegment<T>(
                  value: option,
                  label: Text((option as dynamic).label as String),
                ),
            ],
            selected: {value},
            onSelectionChanged: null,
          ),
          _Note(note),
        ],
      ),
    );
  }
}

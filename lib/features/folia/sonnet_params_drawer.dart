import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'folia_smart_settings.dart';
import 'sonnet_mg.dart';
import 'sonnet_tuning.dart';

// 商籁参数抽屉（方案 B：右侧抽屉，⋯ 菜单 → 舞台参数）。
//
// 内容是蓝本设置页的 SonnetTuning 面板（SonnetSettingsPanel.tsx，
// 蓝本 5 组）+ 11 个 folium 倍率乘子（entry.tsx foliumTunables，
// 0–3，默认 ×1）+ 通用背景 4 项 + 蓝本「全局」tab 的智能动感
// 模式与陀螺仪适配，中文名一律用蓝本原文（乘子用拟定译名）。
// 蓝本的「渲染质量」「渲染」两组在矢量渲染里没有对应概念，已整
// 组删除（见 sonnet_tuning.dart）。
// 改动即时生效：每一次滑动/开关都写 sonnetTuningProvider /
// sonnetTunablesProvider / foliaCommonBackgroundProvider /
// smartBeatSettingsProvider / gyroTiltSettingsProvider，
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
    final tunables = ref.watch(sonnetTunablesProvider);
    final common = ref.watch(foliaCommonBackgroundProvider);
    final smartBeat = ref.watch(smartBeatSettingsProvider);
    final gyroTilt = ref.watch(gyroTiltSettingsProvider);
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
                    .read(sonnetTunablesProvider.notifier)
                    .resetToDefaults();
                await ref
                    .read(foliaCommonBackgroundProvider.notifier)
                    .resetToDefaults();
                await ref
                    .read(smartBeatSettingsProvider.notifier)
                    .resetToDefaults();
                await ref
                    .read(gyroTiltSettingsProvider.notifier)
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
                    title: '倍率乘子',
                    children: [
                      const _Note(
                        '全部是倍率乘子：0 = 关掉该效果，1 = 蓝本原貌，最大 3。',
                      ),
                      ..._tunableSliders(context, ref, tunables),
                      const _Note(
                        '转场位移：蓝本转场帧本身没有位移（x = 0、缩放 = 1），'
                        '此项暂无可见效果。',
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
                    ],
                  ),
                  _Group(
                    title: '智能动感',
                    children: [
                      _SegmentedRow<SmartBeatMode>(
                        label: '模式',
                        value: smartBeat.mode,
                        options: const [
                          (SmartBeatMode.off, '关闭'),
                          (SmartBeatMode.cached, '只用已分析'),
                          (SmartBeatMode.on, '开启'),
                        ],
                        onChanged: (mode) => ref
                            .read(smartBeatSettingsProvider.notifier)
                            .update((s) => s.copyWith(mode: mode)),
                      ),
                      _Note(
                        switch (smartBeat.mode) {
                          SmartBeatMode.off =>
                            '关闭：所有画面保持原样，拍点不驱动镜头。',
                          SmartBeatMode.cached =>
                            '只用已分析：本应用没有离线分析管线、也没有'
                            '存过的拍点数据，这档目前等同于关闭。',
                          SmartBeatMode.on =>
                            '开启：商籁按 live FFT 拍点驱动画面（每拍'
                            '推近镜头，小节第一拍撕裂并泛起辉光）。',
                        },
                      ),
                      _SwitchRow(
                        label: '推镜裂光',
                        value: smartBeat.lensTearEnabled,
                        onChanged: (value) => ref
                            .read(smartBeatSettingsProvider.notifier)
                            .update(
                              (s) => s.copyWith(lensTearEnabled: value),
                            ),
                      ),
                      _SliderRow(
                        label: '推镜裂光强度',
                        value: smartBeat.lensTearStrength,
                        min: 0,
                        max: 2,
                        divisions: 20,
                        format: _times,
                        enabled: smartBeat.lensTearEnabled,
                        onChanged: (value) => ref
                            .read(smartBeatSettingsProvider.notifier)
                            .update(
                              (s) => s.copyWith(lensTearStrength: value),
                            ),
                      ),
                      if (!smartBeat.active)
                        const _Note(
                          '推镜裂光需先把模式设为「开启」才生效。',
                        ),
                    ],
                  ),
                  _Group(
                    title: '陀螺仪适配',
                    children: [
                      _SwitchRow(
                        label: '镜头随手机倾斜',
                        value: gyroTilt.enabled,
                        onChanged: (value) => ref
                            .read(gyroTiltSettingsProvider.notifier)
                            .update((g) => g.copyWith(enabled: value)),
                      ),
                      _SliderRow(
                        label: '倾斜灵敏度',
                        value: gyroTilt.gain,
                        min: 0.2,
                        max: 2.5,
                        divisions: 23,
                        format: _times,
                        enabled: gyroTilt.enabled,
                        onChanged: (value) => ref
                            .read(gyroTiltSettingsProvider.notifier)
                            .update((g) => g.copyWith(gain: value)),
                      ),
                      const _Note(
                        '拿起手机左右晃晃，镜头跟着轻轻偏一点；放下不'
                        '动就是固定机位。只驱动商籁镜头。蓝本的四个分'
                        '开关（场景 / 封面粒子 / 音域回响 / 町景）没有'
                        '对应物：场景与町景是未移植的样式，音域回响背'
                        '景未移植，封面粒子未实现，均未接入。Windows '
                        '上没有陀螺仪读数，开关不起作用。',
                      ),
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

  List<Widget> _tunableSliders(
    BuildContext context,
    WidgetRef ref,
    SonnetTunables tunables,
  ) {
    final notifier = ref.read(sonnetTunablesProvider.notifier);
    Widget slider({
      required String label,
      required double value,
      required SonnetTunables Function(SonnetTunables current, double value)
      patch,
    }) => _SliderRow(
      label: label,
      value: value,
      min: 0,
      max: 3,
      divisions: 30,
      format: _times,
      onChanged: (v) => notifier.update((t) => patch(t, v)),
    );
    return [
      slider(
        label: '镜头幅度',
        value: tunables.cameraScale,
        patch: (t, v) => t.copyWith(cameraScale: v),
      ),
      slider(
        label: '文字动势',
        value: tunables.motionScale,
        patch: (t, v) => t.copyWith(motionScale: v),
      ),
      slider(
        label: '呼吸浮动',
        value: tunables.breathScale,
        patch: (t, v) => t.copyWith(breathScale: v),
      ),
      slider(
        label: '视差深度',
        value: tunables.parallaxScale,
        patch: (t, v) => t.copyWith(parallaxScale: v),
      ),
      slider(
        label: '装饰游动',
        value: tunables.mgSwimScale,
        patch: (t, v) => t.copyWith(mgSwimScale: v),
      ),
      slider(
        label: '间隙漂移',
        value: tunables.driftScale,
        patch: (t, v) => t.copyWith(driftScale: v),
      ),
      slider(
        label: '色散分离',
        value: tunables.caScale,
        patch: (t, v) => t.copyWith(caScale: v),
      ),
      slider(
        label: '残影扩散',
        value: tunables.ghostScale,
        patch: (t, v) => t.copyWith(ghostScale: v),
      ),
      slider(
        label: '转场位移',
        value: tunables.transitionMotionScale,
        patch: (t, v) => t.copyWith(transitionMotionScale: v),
      ),
      slider(
        label: '转场模糊',
        value: tunables.transitionBlurScale,
        patch: (t, v) => t.copyWith(transitionBlurScale: v),
      ),
      slider(
        label: '转场故障',
        value: tunables.transitionGlitchScale,
        patch: (t, v) => t.copyWith(transitionGlitchScale: v),
      ),
    ];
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
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value) format;
  final ValueChanged<double>? onChanged;
  final bool enabled;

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

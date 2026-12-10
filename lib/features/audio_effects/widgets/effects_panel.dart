import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../../core/ui/widgets/app_navigation_button.dart';
import '../../settings/widgets/settings_action.dart';
import '../../settings/widgets/settings_sheet.dart';
import '../audio_effects_store.dart';
import 'master_eq_panel.dart';
import 'sound_effects_sheet.dart';
import 'spectrum_visualizer.dart';

/// 音效总面板：母带链、限幅、响度归一、AutoMix、系统音效链、headroom、
/// 频谱可视化，以及简洁 EQ / 音效库入口。
/// 所有状态通过 audioEffectsStoreProvider 读写。
class EffectsPanel extends ConsumerWidget {
  const EffectsPanel({
    super.key,
    this.onOpenEqualizer,
  });

  /// 由主会话传入，跳现有完整 EQ 页（/settings/equalizer）。
  final VoidCallback? onOpenEqualizer;

  /// 独立打开音效总面板。
  static Future<T?> show<T>(
    BuildContext context, {
    VoidCallback? onOpenEqualizer,
  }) =>
      showEffectsPanel<T>(context, onOpenEqualizer: onOpenEqualizer);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioEffectsStoreProvider);
    final notifier = ref.read(audioEffectsStoreProvider.notifier);
    final scheme = prism.Theme.of(context).colorScheme;
    final limiter = state.limiterParams;
    final loudness = state.loudnessParams;
    final threshold = _doubleOf(limiter['thresholdDb'], -6);
    final release = _doubleOf(limiter['releaseMs'], 120);
    final target = _doubleOf(loudness['targetDb'], -14);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '音效',
                        style: prism.AppTextStyle.title3.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '母带 · 限幅 · 响度 · AutoMix',
                        style: prism.AppTextStyle.caption1.of(context).copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AppNavigationButton.close(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsCard(
                    title: '母带链',
                    children: [
                      SettingsSwitchAction(
                        icon: Icons.graphic_eq_rounded,
                        title: '蝰蛇母带',
                        subtitle: '启用母带音效链',
                        value: state.masterEnabled,
                        onChanged: (_) => notifier.toggleMaster(),
                      ),
                      SettingsSwitchAction(
                        icon: Icons.auto_awesome_rounded,
                        title: 'AutoMix',
                        subtitle: '自动响度与场景适配',
                        value: state.automixEnabled,
                        onChanged: (_) => notifier.toggleAutomix(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    title: '限幅器',
                    insetContent: true,
                    children: [
                      SettingsSwitchAction(
                        icon: Icons.tune_rounded,
                        title: '启用限幅',
                        value: state.limiterEnabled,
                        onChanged: (_) => notifier.toggleLimiter(),
                      ),
                      const SizedBox(height: 8),
                      _PanelSlider(
                        label: '阈值',
                        value: threshold,
                        valueLabel: '${threshold.toStringAsFixed(1)} dB',
                        min: -24,
                        max: 0,
                        enabled: state.limiterEnabled,
                        onChanged: (value) => notifier.setLimiterParams({
                          ...limiter,
                          'thresholdDb': value,
                        }),
                      ),
                      const SizedBox(height: 8),
                      _PanelSlider(
                        label: '释放时间',
                        value: release,
                        valueLabel: '${release.round()} ms',
                        min: 20,
                        max: 500,
                        enabled: state.limiterEnabled,
                        onChanged: (value) => notifier.setLimiterParams({
                          ...limiter,
                          'releaseMs': value,
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    title: '响度归一',
                    insetContent: true,
                    children: [
                      SettingsSwitchAction(
                        icon: Icons.volume_up_rounded,
                        title: '启用响度归一',
                        value: state.loudnessEnabled,
                        onChanged: (_) => notifier.toggleLoudness(),
                      ),
                      const SizedBox(height: 8),
                      _PanelSlider(
                        label: '目标响度',
                        value: target,
                        valueLabel: '${target.toStringAsFixed(1)} dB',
                        min: -24,
                        max: -6,
                        enabled: state.loudnessEnabled,
                        onChanged: (value) => notifier.setLoudnessParams({
                          ...loudness,
                          'targetDb': value,
                        }),
                      ),
                      const SizedBox(height: 8),
                      _PanelSlider(
                        label: '余量 (Headroom)',
                        value: state.headroomDb,
                        valueLabel: '${state.headroomDb.toStringAsFixed(1)} dB',
                        min: -6,
                        max: 0,
                        enabled: true,
                        onChanged: notifier.setHeadroom,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    title: '系统',
                    children: [
                      SettingsSwitchAction(
                        icon: Icons.power_settings_new_rounded,
                        title: '禁用系统音效链',
                        subtitle: '关闭系统自带的音效处理',
                        value: state.systemEffectsDisabled,
                        onChanged: (_) => notifier.toggleSystemEffectsDisabled(),
                      ),
                      SettingsAction(
                        icon: Icons.graphic_eq_rounded,
                        title: '频谱可视化',
                        subtitle: state.spectrumEnabled ? '已开启' : '已关闭',
                        trailing: Icons.chevron_right_rounded,
                        onTap: () => _showSpectrumSheet(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SettingsCard(
                    title: '音效工具',
                    children: [
                      SettingsAction(
                        icon: Icons.tune_rounded,
                        title: '母带均衡器',
                        subtitle: '简洁 5/10 段视图',
                        trailing: Icons.chevron_right_rounded,
                        onTap: () => showMasterEqPanel<void>(
                          context,
                          onOpenDetailed: () {
                            Navigator.of(context).maybePop();
                            onOpenEqualizer?.call();
                          },
                        ),
                      ),
                      SettingsAction(
                        icon: Icons.library_music_rounded,
                        title: '音效库',
                        subtitle: '蝰蛇母带预设目录',
                        trailing: Icons.chevron_right_rounded,
                        onTap: () => showSoundEffectsSheet<void>(context),
                      ),
                      SettingsAction(
                        icon: Icons.equalizer_rounded,
                        title: '打开均衡器',
                        subtitle: '进入完整均衡器页',
                        trailing: Icons.chevron_right_rounded,
                        onTap: () {
                          Navigator.of(context).maybePop();
                          onOpenEqualizer?.call();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSpectrumSheet(BuildContext context, WidgetRef ref) {
    showSettingsSheet<void>(
      context: context,
      glass: true,
      heightFraction: 0.5,
      maxHeight: 480,
      builder: (_) {
        final state = ref.watch(audioEffectsStoreProvider);
        final notifier = ref.read(audioEffectsStoreProvider.notifier);
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '频谱可视化',
                        style: prism.AppTextStyle.title3.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                    ),
                    AppNavigationButton.close(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: SpectrumVisualizerCard(
                    enabled: state.spectrumEnabled,
                    onChanged: (_) => notifier.toggleSpectrum(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static double _doubleOf(Object? value, double fallback) {
    if (value is num && value.isFinite) return value.toDouble();
    return fallback;
  }
}

class _PanelSlider extends StatelessWidget {
  const _PanelSlider({
    required this.label,
    required this.value,
    required this.valueLabel,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final double value;
  final String valueLabel;
  final double min;
  final double max;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            Text(
              valueLabel,
              style: TextStyle(
                color: scheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Semantics(
          label: label,
          child: prism.Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}

/// 音效总面板的公开入口。支持直接 `EffectsPanel.show(context)` 打开。
Future<T?> showEffectsPanel<T>(
  BuildContext context, {
  VoidCallback? onOpenEqualizer,
}) {
  return showSettingsSheet<T>(
    context: context,
    glass: true,
    heightFraction: 0.85,
    maxHeight: 760,
    builder: (_) => EffectsPanel(onOpenEqualizer: onOpenEqualizer),
  );
}

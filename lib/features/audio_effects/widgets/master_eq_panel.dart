import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../equalizer/equalizer_store.dart';
import '../../equalizer/widgets/equalizer_controls.dart';
import '../../settings/widgets/settings_action.dart';
import '../../settings/widgets/settings_sheet.dart';

/// 简洁均衡器视图：在现有 32 段 store 上选取 5/10 个代表性频段展示，
/// 拖动写回现有 store，不重写任何 EQ 数学或持久化逻辑。
class MasterEqPanel extends ConsumerStatefulWidget {
  const MasterEqPanel({
    super.key,
    this.onOpenDetailed,
    this.initialBandCount = 10,
  });

  /// 由调用方传入，跳出现有完整均衡器页。
  final VoidCallback? onOpenDetailed;
  final int initialBandCount;

  @override
  ConsumerState<MasterEqPanel> createState() => _MasterEqPanelState();
}

class _MasterEqPanelState extends ConsumerState<MasterEqPanel> {
  late int _bandCount;

  @override
  void initState() {
    super.initState();
    _bandCount = widget.initialBandCount == 5 ? 5 : 10;
  }

  static const _tenFrequencies = <double>[
    60, 170, 350, 1000, 2500, 4000, 6000, 8000, 12000, 16000,
  ];
  static const _fiveFrequencies = <double>[60, 250, 1000, 4000, 12000];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(equalizerProvider);
    final notifier = ref.read(equalizerProvider.notifier);
    final scheme = prism.Theme.of(context).colorScheme;
    final frequencies = _bandCount == 5 ? _fiveFrequencies : _tenFrequencies;

    // 优先取频率最接近的现存频段；没有则给出默认频段，交由 store 管理。
    final slots = <({EqualizerBandSetting band, double frequency})>[];
    for (final frequency in frequencies) {
      EqualizerBandSetting? best;
      var bestDistance = double.infinity;
      for (final band in settings.bands) {
        final distance = (band.frequencyHz - frequency).abs();
        if (distance < bestDistance) {
          bestDistance = distance;
          best = band;
        }
      }
      slots.add((
        band: best ?? defaultEqualizerBands()[_tenFrequencies.indexOf(frequency)],
        frequency: frequency,
      ));
    }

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '母带均衡器',
                        style: prism.AppTextStyle.title3.of(
                          context,
                          emphasized: true,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        settings.summary,
                        style: prism.AppTextStyle.caption1.of(context).copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 5, label: Text('5 段')),
                    ButtonSegment(value: 10, label: Text('10 段')),
                  ],
                  selected: {_bandCount},
                  onSelectionChanged: (value) =>
                      setState(() => _bandCount = value.first),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsGroup(
                    children: [
                      SettingsSwitchAction(
                        icon: Icons.equalizer_rounded,
                        title: '启用母带均衡器',
                        value: settings.enabled,
                        onChanged: notifier.setEnabled,
                      ),
                      for (final slot in slots)
                        _SimpleBandSlider(
                          band: slot.band,
                          frequency: slot.frequency,
                          enabled: settings.enabled,
                          onChanged: (value) {
                            if (slot.band.frequencyHz == slot.frequency) {
                              notifier.setBandGain(slot.band.id, value);
                            } else {
                              notifier.updateBand(
                                slot.band.copyWith(gainDb: value),
                              );
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  prism.ListFooter(
                    text: '仅显示代表性频段；详细编辑可调整全部频段、Q 值与滤波类型。',
                  ),
                ],
              ),
            ),
          ),
          if (widget.onOpenDetailed != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: prism.FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).maybePop();
                  widget.onOpenDetailed!();
                },
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('详细编辑'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SimpleBandSlider extends StatelessWidget {
  const _SimpleBandSlider({
    required this.band,
    required this.frequency,
    required this.enabled,
    required this.onChanged,
  });

  final EqualizerBandSetting band;
  final double frequency;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = equalizerFrequencyLabel(frequency);
    final canAdjust = enabled && band.filter.usesGain;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 15)),
              ),
              Text(
                canAdjust ? equalizerDbLabel(band.gainDb) : '—',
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
            label: '$label 增益',
            child: prism.Slider(
              value: band.gainDb,
              min: equalizerMinGainDb,
              max: equalizerMaxGainDb,
              onChanged: canAdjust ? onChanged : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// 独立打开简洁 EQ 面板；[onOpenDetailed] 由主会话接线跳现有完整 EQ 页。
Future<T?> showMasterEqPanel<T>(
  BuildContext context, {
  VoidCallback? onOpenDetailed,
  int initialBandCount = 10,
}) {
  return showSettingsSheet<T>(
    context: context,
    glass: true,
    heightFraction: 0.82,
    maxHeight: 720,
    builder: (_) => MasterEqPanel(
      onOpenDetailed: onOpenDetailed,
      initialBandCount: initialBandCount,
    ),
  );
}

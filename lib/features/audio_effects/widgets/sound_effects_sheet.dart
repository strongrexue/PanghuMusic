import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../equalizer/equalizer_store.dart';
import '../../../core/ui/widgets/app_navigation_button.dart';
import '../../settings/widgets/settings_action.dart';
import '../../settings/widgets/settings_sheet.dart';
import '../models.dart';
import '../sound_effects_catalog.dart';

/// 音效库目录：按 classify 2（官方蝰蛇）/3（社区）分组，
/// 点击映射为现有均衡器预设并应用。
class SoundEffectsSheet extends ConsumerStatefulWidget {
  const SoundEffectsSheet({super.key});

  @override
  ConsumerState<SoundEffectsSheet> createState() => _SoundEffectsSheetState();
}

class _SoundEffectsSheetState extends ConsumerState<SoundEffectsSheet> {
  Future<List<SoundEffectItem>>? _future;

  @override
  void initState() {
    super.initState();
    _future = SoundEffectCatalog.fetch();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = prism.Theme.of(context).colorScheme;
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
                  child: Text(
                    '音效库',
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
            child: FutureBuilder<List<SoundEffectItem>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: scheme.error,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '音效库加载失败',
                          style: TextStyle(color: scheme.onSurface),
                        ),
                        const SizedBox(height: 8),
                        prism.TextButton.icon(
                          onPressed: () =>
                              setState(() => _future = SoundEffectCatalog.fetch()),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('重试'),
                        ),
                      ],
                    ),
                  );
                }
                final items = snapshot.data ?? const <SoundEffectItem>[];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.library_music_outlined,
                          color: scheme.onSurfaceVariant,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '暂无可用音效',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  );
                }
                final official = items
                    .where((item) => item.classify == 2)
                    .toList(growable: false);
                final community = items
                    .where((item) => item.classify == 3)
                    .toList(growable: false);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    if (official.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _group(context, '官方蝰蛇', official),
                    ],
                    if (community.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _group(context, '社区音效', community),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      '音效通过母带均衡器预设生效；只会应用曲线，不加载 .irs / .vpf 文件。',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(
    BuildContext context,
    String title,
    List<SoundEffectItem> items,
  ) {
    final notifier = ref.read(equalizerProvider.notifier);
    return SettingsCard(
      title: title,
      children: [
        for (final item in items)
          SettingsAction(
            icon: Icons.graphic_eq_rounded,
            title: item.name,
            subtitle: [
              if (item.tagName.isNotEmpty) item.tagName,
              if (item.author.isNotEmpty) item.author,
              if (item.userCount > 0) '${item.userCount} 人使用',
              if (!item.isFree) '会员音效',
            ].join(' · ').isEmpty
                ? '映射到母带预设'
                : [
                    if (item.tagName.isNotEmpty) item.tagName,
                    if (item.author.isNotEmpty) item.author,
                    if (item.userCount > 0) '${item.userCount} 人使用',
                    if (!item.isFree) '会员音效',
                  ].join(' · '),
            onTap: () {
              final preset = equalizerPresets
                  .where((candidate) => candidate.id == item.presetName)
                  .firstOrNull;
              if (preset == null) return;
              notifier.applyPreset(preset);
              Navigator.of(context).maybePop();
            },
          ),
      ],
    );
  }
}

Future<T?> showSoundEffectsSheet<T>(BuildContext context) {
  return showSettingsSheet<T>(
    context: context,
    glass: true,
    heightFraction: 0.72,
    maxHeight: 680,
    builder: (_) => const SoundEffectsSheet(),
  );
}

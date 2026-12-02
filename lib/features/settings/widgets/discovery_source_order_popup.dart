import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart' as glyph;
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../../core/models/enums.dart';
import '../../../core/storage/settings_store.dart';
import '../../player/widgets/player_popup_card.dart';
import 'settings_action.dart';

/// 设置项：发现页平台顺序。整行与右侧箭头都能打开锚点弹窗。
class DiscoverySourceOrderAction extends ConsumerWidget {
  const DiscoverySourceOrderAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final order = ref.watch(
      settingsProvider.select((state) => state.discoverySourceOrder),
    );
    VoidCallback? openPopup;
    return SettingsAction(
      interactionKey: const ValueKey('discovery-source-order'),
      icon: Icons.explore_outlined,
      title: '发现页平台顺序',
      onTap: () => openPopup?.call(),
      trailingWidget: prism.PopupAnchor(
        key: const ValueKey('discovery-source-order-anchor'),
        targetBuilder: (open) {
          openPopup = open;
          return prism.TextButton(
            onPressed: open,
            style: prism.ButtonStyle.from(
              foregroundColor: scheme.onSurfaceVariant,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const glyph.GlyphIcon(glyph.Glyphs.chevronForward, size: 16),
          );
        },
        popupBuilder: (_) => DiscoverySourceOrderPopup(
          initialOrder: order,
          onChanged: (next) =>
              ref.read(settingsProvider.notifier).setDiscoverySourceOrder(next),
        ),
      ),
    );
  }
}

/// 发现页平台顺序的锚点弹窗内容：拖动排序，行底透明。
class DiscoverySourceOrderPopup extends StatefulWidget {
  const DiscoverySourceOrderPopup({
    super.key,
    required this.initialOrder,
    required this.onChanged,
  });

  final List<MusicSource> initialOrder;
  final Future<void> Function(List<MusicSource>) onChanged;

  @override
  State<DiscoverySourceOrderPopup> createState() =>
      _DiscoverySourceOrderPopupState();
}

class _DiscoverySourceOrderPopupState extends State<DiscoverySourceOrderPopup> {
  late final List<MusicSource> _order = List<MusicSource>.of(
    widget.initialOrder,
  );

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final source = _order.removeAt(oldIndex);
      _order.insert(newIndex, source);
    });
    unawaited(widget.onChanged(List<MusicSource>.unmodifiable(_order)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PlayerPopupCard(
      key: const ValueKey('discovery-source-order-popup'),
      minWidth: 248,
      maxWidth: 288,
      maxHeight: 380,
      scrollable: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PlayerPopupHeader(
            title: '发现页平台顺序',
            subtitle: '拖动调整平台在发现页的排列',
          ),
          Flexible(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _order.length,
              onReorderItem: _reorder,
              buildDefaultDragHandles: false,
              proxyDecorator: prism.commonProxyDecorator,
              itemBuilder: (context, index) {
                final source = _order[index];
                return prism.PressSurface(
                  key: ValueKey(source.code),
                  fill: Colors.transparent,
                  shape: prism.AppShape.all(12),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: prism.ListRow(
                    padding: EdgeInsets.zero,
                    title: Text(source.label),
                    trailing: ReorderableDragStartListener(
                      index: index,
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: scheme.outline,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

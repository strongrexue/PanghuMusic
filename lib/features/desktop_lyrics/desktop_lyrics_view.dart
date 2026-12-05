// ignore_for_file: deprecated_member_use
// 注意：window_manager 0.6.0 的 legacy API（windowManager / DragToResizeArea）
// 在当前版本仍可用但已标记弃用，迁移到新 native API 是后续任务。
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';

import '../shell/widgets/wide_sidebar_navigation.dart';
import 'channel_mini_player_data_source.dart';

/// 歌词窗口的 UI（MaterialApp 的 home）：大号迷你播放器，内容按 640 基准
/// 宽排版、随窗口宽等比缩放；颜色跟随 Prism 主题（主题构建在
/// runDesktopLyricsWindow 里，照 app.dart 的最小集合）。
class DesktopLyricsView extends StatelessWidget {
  const DesktopLyricsView({
    super.key,
    required this.source,
    required this.lockedListenable,
  });

  final ChannelMiniPlayerDataSource source;
  final ValueListenable<bool> lockedListenable;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: lockedListenable,
      builder: (context, locked, _) {
        final Widget content = LayoutBuilder(
          builder: (context, constraints) {
            final scale = constraints.maxWidth / kDesktopLyricsBaseWidth;
            return Center(
              child: Transform.scale(
                scale: scale,
                child: SizedBox(
                  width: kDesktopLyricsBaseWidth,
                  child: MiniPlayerCapsule(
                    source: source,
                    large: true,
                    locked: locked,
                    showLockButton: true,
                    onLockToggle: source.toggleLock,
                    useChannelCover: true,
                  ),
                ),
              ),
            );
          },
        );
        // 锁定态：点透（setIgnoreMouseEvents 在入口处跟 locked 走），
        // 不挂拖动与缩放能力。
        final Widget interactive = locked
            ? content
            : _LyricsWindowDragArea(child: DragToResizeArea(child: content));
        return Scaffold(backgroundColor: Colors.transparent, body: interactive);
      },
    );
  }
}

/// 歌词窗口的拖动：解锁态才挂。原生 [DragToMoveArea] 是 Pan 手势，会抢
/// 胶囊的左右滑切歌，所以这里用 Listener 自己判向：纵向为主的移动才调
/// [windowManager.startDragging]（原生拖拽接管），横向为主的移动让给
/// 胶囊的滑切歌；8px 缩放带（+2px 余量）内的按下留给 DragToResizeArea。
class _LyricsWindowDragArea extends StatefulWidget {
  const _LyricsWindowDragArea({required this.child});

  final Widget child;

  @override
  State<_LyricsWindowDragArea> createState() => _LyricsWindowDragAreaState();
}

class _LyricsWindowDragAreaState extends State<_LyricsWindowDragArea> {
  Offset? _down;
  bool _decided = false;

  void _onPointerDown(PointerDownEvent event) {
    _down = event.localPosition;
    _decided = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    final down = _down;
    if (down == null || _decided) return;
    final size = context.size;
    if (size != null &&
        (down.dx < 10 ||
            down.dy < 10 ||
            down.dx > size.width - 10 ||
            down.dy > size.height - 10)) {
      // 起点在缩放带上：交给 DragToResizeArea。
      _decided = true;
      return;
    }
    final delta = event.localPosition - down;
    if (delta.dy.abs() > delta.dx.abs() && delta.dy.abs() > 6) {
      _decided = true;
      unawaited(windowManager.startDragging());
    } else if (delta.dx.abs() > 12 && delta.dx.abs() > delta.dy.abs()) {
      _decided = true;
    }
  }

  void _onPointerUpOrCancel(PointerEvent event) {
    _down = null;
    _decided = false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUpOrCancel,
      onPointerCancel: _onPointerUpOrCancel,
      child: widget.child,
    );
  }
}

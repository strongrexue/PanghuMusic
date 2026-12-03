import 'package:flutter/material.dart';

import '../../../core/ui/container_transform.dart';
import '../../../core/ui/widgets/spring_artwork_hero.dart';
import 'immersive_playlist_chrome.dart';

/// 详情页分栏的页面级宽度阈值：低于全局 expanded 断点（780），让逻辑宽
/// 约 780–820 的手机横屏也能分栏；仅作用于歌单/排行榜详情页。
const double playlistDetailWideMinWidth = 768;

/// Whether playlist and leaderboard details should use their split layout.
///
/// Purely width driven: the split layout engages once the window width
/// reaches the page-level [playlistDetailWideMinWidth] threshold,
/// regardless of orientation or any manual display preference.
bool playlistDetailUsesWideLayout(BuildContext context) {
  return MediaQuery.sizeOf(context).width >= playlistDetailWideMinWidth;
}

/// 分栏左列（歌单信息）最大宽度：内容够宽时到顶。
const double playlistDetailInfoColumnMaxWidth = 340;

/// 分栏左列宽度：按详情页实际内容宽（扣掉宽屏侧栏后）自适应，窄了就小、
/// 宽了到顶 [playlistDetailInfoColumnMaxWidth]。内容 604 时约 242、
/// 800 时 320、≥ 850 时 340。
double playlistDetailInfoColumnWidth(double contentWidth) {
  return (contentWidth * 0.4).clamp(
    200.0,
    playlistDetailInfoColumnMaxWidth,
  );
}

/// 宽屏分栏骨架：顶栏横跨顶部，下方自适应左列（歌单信息，宽见
/// [playlistDetailInfoColumnWidth]）+ 右列（歌曲列表）。本地/在线详情页的
/// 数据、加载、错误态共用。
class PlaylistWideBody extends StatelessWidget {
  const PlaylistWideBody({
    super.key,
    required this.topBar,
    required this.infoPane,
    required this.right,
    required this.infoWidth,
  });

  final Widget topBar;
  final Widget infoPane;
  final Widget right;

  /// 左列宽度，由调用方按内容宽自适应算出（[playlistDetailInfoColumnWidth]）。
  final double infoWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('playlist-wide-layout'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topBar,
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: infoWidth, child: infoPane),
              Expanded(child: right),
            ],
          ),
        ),
      ],
    );
  }
}

/// 分栏左列：方形封面卡片 + 标题/元信息/简介 + 操作按钮，整列可滚动。
class PlaylistWideInfoPane extends StatelessWidget {
  const PlaylistWideInfoPane({
    super.key,
    required this.artworkProvider,
    required this.title,
    required this.metadata,
    this.artworkLoading = false,
    this.artworkHeroTag,
    this.scrollStorageId,
    this.persistScrollOrigin = true,
    this.description,
    this.descriptionLoading = false,
    this.actions,
    this.bottomPadding = 156,
  });

  final ImageProvider<Object>? artworkProvider;
  final bool artworkLoading;
  final Object? artworkHeroTag;
  final Object? scrollStorageId;
  final bool persistScrollOrigin;
  final String title;
  final String metadata;
  final String? description;
  final bool descriptionLoading;
  final Widget? actions;

  /// 底部留白，默认避开浮动工具栏；批量态底栏接管时传小值。
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(20));
    final artwork = AspectRatio(
      aspectRatio: 1,
      child: PlaylistArtworkImage(
        provider: artworkProvider,
        loading: artworkLoading,
      ),
    );
    return ContainerTransformScrollRegion(
      key: scrollStorageId != null && persistScrollOrigin
          ? PageStorageKey(('playlist-wide-info-pane', scrollStorageId))
          : null,
      storageId: scrollStorageId == null ? null : ('wide', scrollStorageId),
      persistScrollOrigin: persistScrollOrigin,
      child: SingleChildScrollView(
        key: const ValueKey('playlist-wide-info-pane'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20, 4, 12, bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (artworkHeroTag case final tag?)
              if (ContainerTransformTransition.usesSpringHeroOf(context))
                SpringArtworkHero(
                  tag: tag,
                  child: ClipRRect(borderRadius: radius, child: artwork),
                )
              else
                Hero(
                  tag: tag,
                  transitionOnUserGestures: true,
                  createRectTween: containerTransformHeroRectTween,
                  flightShuttleBuilder: buildArtworkHeroFlightShuttle,
                  // 卡片端圆角 → 这里的 20dp 圆角，由 shuttle 在飞行中插值。
                  child: HeroArtworkShape(borderRadius: radius, child: artwork),
                )
            else
              ClipRRect(borderRadius: radius, child: artwork),
            PlaylistDetailInfo(
              title: title,
              metadata: metadata,
              description: description,
              descriptionLoading: descriptionLoading,
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
            ),
            ?actions,
          ],
        ),
      ),
    );
  }
}

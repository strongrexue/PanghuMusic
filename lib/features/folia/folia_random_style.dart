import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'folia_stage_registry.dart';

/// 随机模式下当前实际生效的样式 id（会话内状态，不落盘）。
///
/// 用户的选择存在 settings 的 foliaStyleId 里（`'random'` 表示
/// 随机模式，选具体样式即退出随机模式）；这里只记本进程内当前
/// 随机抽到的那一个，由舞台页在切歌 / 进入随机模式时抽取。
/// 舞台页和抽屉都读这个值来确定当前实际渲染的样式。
class FoliaRandomStyleNotifier extends Notifier<String?> {
  /// 本次抽取对应的曲目 id：切歌后若与当前曲目不同，舞台页
  /// 在重建时补抽一次（覆盖“舞台关闭时切了歌”这个空档）。
  String? pickedForTrackId;

  /// 当前实际生效的随机样式 id（null 表示尚未抽取）。
  String? get currentStyleId => state;

  @override
  String? build() => null;

  /// 从已注册样式里随机抽一个，与当前生效的不同（除非只剩
  /// 一个样式）。[trackId] 记下本次抽取对应的曲目。
  void pick({String? trackId, Random? random}) {
    final id = foliaStageRegistry.pickRandomStyleId(
      excludeId: state,
      random: random,
    );
    if (id == null) return;
    pickedForTrackId = trackId;
    state = id;
  }
}

final foliaRandomStyleProvider =
    NotifierProvider<FoliaRandomStyleNotifier, String?>(
      FoliaRandomStyleNotifier.new,
    );

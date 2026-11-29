import 'package:flutter/material.dart';

import 'folia_stage_registry.dart';

/// Folia「无歌词」(blank) 样式：什么都不画。
///
/// 蓝本核对（只读）：
///   src/components/visualizer/blank/entry.tsx:16-38
///     mode 'blank', order 900（末位，「不是效果是不要效果」）,
///     background: false（背景交还宿主）。
///   src/components/visualizer/blank/VisualizerBlank.tsx:20-33
///     保留 VisualizerShell 外壳（背景/视频/透明度），children 为 null——
///     一个歌词元素都不挂，但不直接 return null（否则外壳一起消失）。
///   src/i18n/locales/zh-CN.ts:2434 "visualizerBlank": "无歌词"。
///
/// 目标仓库的 stage page 已经把背景层画在歌词层下面，样式只负责歌词层，
/// 所以这里直接返回空组件即可；背景/视频由宿主保留，不在本 widget 清除。
class BlankStageWidget extends StatelessWidget {
  const BlankStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// 注册「无歌词」样式：id 'blank'，显示名「无歌词」。
FoliaStageStyle blankStageStyle() => FoliaStageStyle(
  id: 'blank',
  label: '无歌词',
  builder: (context, stage) => BlankStageWidget(stage: stage),
);

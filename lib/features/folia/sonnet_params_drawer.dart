import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../core/storage/settings_store.dart';
import '../player/widgets/player_popup_card.dart';
import '../../core/ui/app_toast.dart';
import 'folia_b_group_params.dart';
import 'folia_random_style.dart';
import 'folia_smart_settings.dart';
import 'folia_stage_registry.dart';
import 'sonnet_mg.dart';
import 'sonnet_tuning.dart';

// Folia 舞台参数弹窗（⋯ 菜单 → 舞台参数）。容器与「定时关闭音乐」一致：
// ⋯ 菜单项走 AnchoredPopupRoute，内容以 PlayerPopupCard 玻璃卡片呈现，
// 保留原参数面板的全部控件与 5 个 tab。
//
// 结构：顶部「样式网格」切换 foliaStyleId，下方 5 个 tab：
//   动画 / 背景 / 字体 / 字幕 / 全局。
// 动画 tab 收纳随样式变的内容（动态与构图、后处理、显示内容、
// 倍率乘子(11)、推镜裂光）；背景 tab 收纳背景选择网格与通用背景；
// 字体 tab 收纳 FoliaLyricsFontSettings 控件（含 ttf/otf 自定义字体）；
// 字幕 tab 收纳 FoliaSubtitleSettings 控件；全局 tab 收纳智能动感
// （模式）与陀螺仪适配。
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
const List<String> _foliaParamTabs = ['动画', '背景', '字体', '字幕', '全局'];

// 内置字体样式到 Flutter  fontFamily 名的映射（仅预览用，字体是否可用
// 取决于系统/打包资源，见文末说明）。
const Map<String, String> _fontFamilyForStyle = <String, String>{
  'sans': 'Noto Sans CJK SC',
  'serif': 'Noto Serif CJK SC',
  'mono': 'Noto Sans Mono CJK SC',
};

// 字体 tab 的本地 UI 状态（不落 SP）：预览文本内容、自定义字体行是否展开。
final _fontPreviewTextProvider = StateProvider<String>((ref) => '神文之诗');
final _fontCustomExpandedProvider = StateProvider<bool>((ref) => false);
final _subtitleFontCustomExpandedProvider = StateProvider<bool>((ref) => false);

class SonnetParamsSheet extends ConsumerStatefulWidget {
  const SonnetParamsSheet({super.key});

  @override
  ConsumerState<SonnetParamsSheet> createState() => _SonnetParamsSheetState();
}

class _SonnetParamsSheetState extends ConsumerState<SonnetParamsSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _foliaParamTabs.length, vsync: this);
    // header 标题要跟随当前 tab，切页时重绘一次（动画帧不重绘）。
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tuning = ref.watch(sonnetTuningProvider);
    final tunables = ref.watch(sonnetTunablesProvider);
    final common = ref.watch(foliaCommonBackgroundProvider);
    final smartBeat = ref.watch(smartBeatSettingsProvider);
    final gyroTilt = ref.watch(gyroTiltSettingsProvider);
    final lyricsFont = ref.watch(foliaLyricsFontSettingsProvider);
    final subtitle = ref.watch(foliaSubtitleSettingsProvider);
    final fume = ref.watch(fumeTuningProvider);
    final classic = ref.watch(classicTuningProvider);
    final partita = ref.watch(partitaTuningProvider);
    final tilt = ref.watch(tiltTuningProvider);
    final bGroupTunings = ref.watch(foliaBGroupTuningsProvider);
    final foliaStyleId = ref.watch(
      settingsProvider.select((s) => s.foliaStyleId),
    );
    final foliaBackgroundId = ref.watch(
      settingsProvider.select((s) => s.foliaBackgroundId),
    );
    // 随机模式下参数面板跟随当前实际生效的样式（标题、动画 tab、
    // 重置按钮都以它为准）；样式网格仍以 foliaStyleId 选中“随机”。
    final randomStyleId = ref.watch(foliaRandomStyleProvider);
    final effectiveStyleId = foliaStyleId == kFoliaRandomStyleId
        ? (randomStyleId ??
              foliaStageRegistry.styles.firstOrNull?.id ??
              foliaStyleId)
        : foliaStyleId;
    final effectiveLabel =
        foliaStageRegistry.byId(effectiveStyleId)?.label ?? '商籁';
    final styleLabel = foliaStyleId == kFoliaRandomStyleId
        ? '随机 · $effectiveLabel'
        : effectiveLabel;
    // 与定时弹窗同款卡片外壳：圆角玻璃底板、无 X、无拖拽把手。
    // maxWidth 保持 PlayerPopupCard 默认值（与定时弹窗一致：304dp），
    // 高度交给锚点弹窗路由约束；内容自己滚动，避免双层滚动。
    return PlayerPopupCard(
      key: const ValueKey('folia-params-popup'),
      maxHeight: double.infinity,
      scrollable: false,
      // 参数面板的 Slider 等 Material 控件需要透明 Material 祖先。
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PlayerPopupHeader(
              title: '$styleLabel · ${_foliaParamTabs[_tabController.index]}',
              trailing: _ResetButton(
                onPressed: () async {
                  await ref
                      .read(sonnetTuningProvider.notifier)
                      .resetToDefaults();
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
                  await ref
                      .read(foliaLyricsFontSettingsProvider.notifier)
                      .resetToDefaults();
                  await ref
                      .read(foliaSubtitleSettingsProvider.notifier)
                      .resetToDefaults();
                  await ref.read(fumeTuningProvider.notifier).resetToDefaults();
                  await ref
                      .read(classicTuningProvider.notifier)
                      .resetToDefaults();
                  await ref
                      .read(partitaTuningProvider.notifier)
                      .resetToDefaults();
                  await ref.read(tiltTuningProvider.notifier).resetToDefaults();
                  await ref
                      .read(foliaBGroupTuningsProvider.notifier)
                      .resetStyle(effectiveStyleId);
                },
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 顶部样式网格：全部注册样式，点选切 foliaStyleId。
                  // 首位是“随机”：选中后进入随机模式（切歌自动换样式），
                  // 再点具体样式即退出随机模式。
                  // 网格内部限高并可滚动，避免样式多时吃掉 TabBarView 的视口。
                  _TileGrid(
                    label: '样式',
                    tiles: [
                      (kFoliaRandomStyleId, kFoliaRandomStyleLabel),
                      for (final style in foliaStageRegistry.styles)
                        (style.id, style.label),
                    ],
                    selectedId: foliaStyleId,
                    onSelected: (id) => unawaited(
                      ref.read(settingsProvider.notifier).setFoliaStyleId(id),
                    ),
                  ),
                  // 5 个 tab 用系统胶囊分段控件（prism.SegmentedControl），
                  // 选中态文字强调色、外壳跟随主题/玻璃；内容切换仍由
                  // TabController + TabBarView 驱动，header 随 index 变化。
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: prism.SegmentedControl<int>(
                      segments: [
                        for (var i = 0; i < _foliaParamTabs.length; i++)
                          (i, _foliaParamTabs[i]),
                      ],
                      value: _tabController.index,
                      onChanged: (i) => _tabController.animateTo(i),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // ── 歌词动画 tab ──────────────────────────
                        // 随机模式下按当前实际生效的样式出参数。
                        ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: switch (effectiveStyleId) {
                            'fume' => _fumeParams(context, ref, fume),
                            'classic' => _classicParams(context, ref, classic),
                            'partita' => _partitaParams(context, ref, partita),
                            'tilt' => _tiltParams(context, ref, tilt),
                            'still' ||
                            'blank' ||
                            'prompt' => <Widget>[const _Note('该样式没有动画参数')],
                            // B 组样式按统一 schema 渲染各自专属参数；
                            // 商籁/sonnet 仍走下面商籁那一套。
                            _ =>
                              kBGroupParamSpecs.containsKey(effectiveStyleId)
                                  ? _bGroupParamWidgets(
                                      context,
                                      ref,
                                      effectiveStyleId,
                                      bGroupTunings,
                                    )
                                  : [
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
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    cameraIntensity: value,
                                                  ),
                                                ),
                                          ),
                                          _SliderRow(
                                            label: '文字动势',
                                            value: tuning.typographyMotion,
                                            min: 0,
                                            max: 2,
                                            divisions: 40,
                                            format: _times,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    typographyMotion: value,
                                                  ),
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
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    mgDensity: value,
                                                  ),
                                                ),
                                          ),
                                        ],
                                      ),
                                      _Group(
                                        title: '后处理',
                                        children: [
                                          _SwitchRow(
                                            label: '整体后处理滤镜',
                                            value: tuning.postProcessEnabled,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    postProcessEnabled: value,
                                                  ),
                                                ),
                                          ),
                                          // 总开关关掉时折叠其下 7 个后处理滑块
                                          // （与字体/字幕 tab 的 if 折叠风格一致）。
                                          if (tuning.postProcessEnabled)
                                            ..._postSliders(
                                              context,
                                              ref,
                                              tuning,
                                            ),
                                        ],
                                      ),
                                      _Group(
                                        title: '显示内容',
                                        children: [
                                          _SegmentedRow<SonnetOuterFrameMode>(
                                            label: '外层边框',
                                            value: tuning.outerFrameMode,
                                            options: const [
                                              (
                                                SonnetOuterFrameMode.none,
                                                '完全隐藏',
                                              ),
                                              (
                                                SonnetOuterFrameMode.frame,
                                                '仅显示框架',
                                              ),
                                              (
                                                SonnetOuterFrameMode.full,
                                                '完全显示',
                                              ),
                                            ],
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    outerFrameMode: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '仅显示文字',
                                            value: tuning.showOnlyText,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showOnlyText: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '轨迹线',
                                            value: tuning.showGuide,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showGuide: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '主场景',
                                            value: tuning.showBackgroundMg,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showBackgroundMg: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '文字浮标',
                                            value: tuning.showFixedGeo,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showFixedGeo: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '巨型装饰镂空文字',
                                            value:
                                                tuning.showGiantDecorativeText,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showGiantDecorativeText:
                                                        value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '背景装饰',
                                            value: tuning.showBackgroundDecor,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    showBackgroundDecor: value,
                                                  ),
                                                ),
                                          ),
                                          _SwitchRow(
                                            label: '场景转场',
                                            value: tuning.enableTransitions,
                                            onChanged: (value) => ref
                                                .read(
                                                  sonnetTuningProvider.notifier,
                                                )
                                                .update(
                                                  (t) => t.copyWith(
                                                    enableTransitions: value,
                                                  ),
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
                                          ..._tunableSliders(
                                            context,
                                            ref,
                                            tunables,
                                          ),
                                          const _Note(
                                            '转场位移：蓝本转场帧本身没有位移（x = 0、缩放 = 1），'
                                            '此项暂无可见效果。',
                                          ),
                                        ],
                                      ),
                                      // 「推镜裂光」从原「智能动感」组拆出，随样式变，
                                      // 归入歌词动画 tab（模式选择留在全局 tab）。
                                      _Group(
                                        title: '推镜裂光',
                                        children: [
                                          _SwitchRow(
                                            label: '推镜裂光',
                                            value: smartBeat.lensTearEnabled,
                                            onChanged: (value) => ref
                                                .read(
                                                  smartBeatSettingsProvider
                                                      .notifier,
                                                )
                                                .update(
                                                  (s) => s.copyWith(
                                                    lensTearEnabled: value,
                                                  ),
                                                ),
                                          ),
                                          // 开关关掉时折叠强度滑块（与后处理、
                                          // 字体/字幕 tab 的 if 折叠风格一致）。
                                          if (smartBeat.lensTearEnabled)
                                            _SliderRow(
                                              label: '推镜裂光强度',
                                              value: smartBeat.lensTearStrength,
                                              min: 0,
                                              max: 2,
                                              divisions: 20,
                                              format: _times,
                                              onChanged: (value) => ref
                                                  .read(
                                                    smartBeatSettingsProvider
                                                        .notifier,
                                                  )
                                                  .update(
                                                    (s) => s.copyWith(
                                                      lensTearStrength: value,
                                                    ),
                                                  ),
                                            ),
                                          if (!smartBeat.active)
                                            const _Note('推镜裂光需先把模式设为「开启」才生效。'),
                                        ],
                                      ),
                                    ],
                          },
                        ),
                        // ── 背景 tab ─────────────────────────────
                        ListView(
                          padding: const EdgeInsets.fromLTRB(0, 4, 16, 24),
                          children: [
                            _TileGrid(
                              label: '背景',
                              tiles: [
                                for (final background
                                    in foliaStageRegistry.backgrounds)
                                  (background.id, background.label),
                              ],
                              selectedId: foliaBackgroundId,
                              onSelected: (id) => unawaited(
                                ref
                                    .read(settingsProvider.notifier)
                                    .setFoliaBackgroundId(id),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: _Group(
                                title: '通用背景',
                                children: [
                                  _SwitchRow(
                                    label: '禁用暗角',
                                    value: common.disableVignette,
                                    onChanged: (value) => ref
                                        .read(
                                          foliaCommonBackgroundProvider
                                              .notifier,
                                        )
                                        .update(
                                          (c) => c.copyWith(
                                            disableVignette: value,
                                          ),
                                        ),
                                  ),
                                  _SwitchRow(
                                    label: '隐藏通用几何背景',
                                    value: common.disableGeometricBackground,
                                    onChanged: (value) => ref
                                        .read(
                                          foliaCommonBackgroundProvider
                                              .notifier,
                                        )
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
                                        .read(
                                          foliaCommonBackgroundProvider
                                              .notifier,
                                        )
                                        .update(
                                          (c) => c.copyWith(
                                            useCoverColorBg: value,
                                          ),
                                        ),
                                  ),
                                  _SliderRow(
                                    label: '叠层透明度',
                                    value: common.opacity,
                                    min: 0,
                                    max: 1,
                                    divisions: 20,
                                    format: (value) =>
                                        '${(value * 100).round()}%',
                                    enabled: common.useCoverColorBg,
                                    onChanged: (value) => ref
                                        .read(
                                          foliaCommonBackgroundProvider
                                              .notifier,
                                        )
                                        .update(
                                          (c) => c.copyWith(opacity: value),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // ── 字体 tab ─────────────────────────────
                        ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: _fontTabChildren(context, ref, lyricsFont),
                        ),
                        // ── 字幕 tab ─────────────────────────────
                        ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: _subtitleTabChildren(
                            context,
                            ref,
                            subtitle,
                          ),
                        ),
                        // ── 全局 tab ─────────────────────────────
                        ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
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
                                _Note(switch (smartBeat.mode) {
                                  SmartBeatMode.off => '关闭：所有画面保持原样，拍点不驱动镜头。',
                                  SmartBeatMode.cached =>
                                    '只用已分析：本应用没有离线分析管线、也没有'
                                        '存过的拍点数据，这档目前等同于关闭。',
                                  SmartBeatMode.on =>
                                    '开启：商籁按 live FFT 拍点驱动画面（每拍'
                                        '推近镜头，小节第一拍撕裂并泛起辉光）。',
                                }),
                              ],
                            ),
                            // 商籁样式本身支持陀螺仪镜头（gyroRelevant 恒
                            // 真），卡片无条件渲染，关掉开关后仍可在抽屉
                            // 里重新打开。
                            _Group(
                              title: '陀螺仪适配',
                              children: [
                                _SwitchRow(
                                  label: '镜头随手机倾斜',
                                  value: gyroTilt.enabled,
                                  onChanged: (value) => ref
                                      .read(gyroTiltSettingsProvider.notifier)
                                      .update(
                                        (g) => g.copyWith(enabled: value),
                                      ),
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
                                  '动就是固定机位。只驱动商籁镜头。蓝本的分开关'
                                  '（场景 / 封面粒子 / 音域回响）没有对应物：场'
                                  '景是未移植的样式，音域回响背景未移植，封面粒'
                                  '子未实现，均未接入。Windows 上没有陀螺仪读数，'
                                  '开关不起作用。',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// B 组样式：按统一 schema 渲染该样式专属的动画参数（表驱动）。
  /// 不落商籁的 tuning 面板——用户明确反馈过 B 组仍显示商籁那套。
  List<Widget> _bGroupParamWidgets(
    BuildContext context,
    WidgetRef ref,
    String styleId,
    FoliaBGroupTunings tunings,
  ) {
    final specs = kBGroupParamSpecs[styleId];
    if (specs == null || specs.isEmpty) {
      return const [_Note('该样式没有动画参数')];
    }
    final notifier = ref.read(foliaBGroupTuningsProvider.notifier);
    return [
      _Group(
        title: '样式参数',
        children: [
          const _Note('只作用于当前样式，改动即时生效并自动保存。'),
          for (final p in specs)
            _bGroupParamWidget(context, styleId, tunings, notifier, p),
        ],
      ),
    ];
  }

  Widget _bGroupParamWidget(
    BuildContext context,
    String styleId,
    FoliaBGroupTunings tunings,
    FoliaBGroupTuningsNotifier notifier,
    FoliaParamSpec p,
  ) {
    switch (p.kind) {
      case FoliaParamKind.slider:
        final fallback = (p.defaultValue as num).toDouble();
        final value = tunings.d(styleId, p.key, fallback);
        final divisions = ((p.max - p.min) / p.step).round();
        final digits = p.step >= 1 ? 0 : (p.step >= 0.1 ? 1 : 2);
        String fmt(double v) {
          final s = v.toStringAsFixed(digits);
          return p.unit.isEmpty ? s : '$s${p.unit}';
        }
        return _SliderRow(
          label: p.label,
          value: value,
          min: p.min,
          max: p.max,
          divisions: divisions < 1 ? 1 : divisions,
          format: fmt,
          onChanged: (v) => notifier.setValue(styleId, p.key, v),
        );
      case FoliaParamKind.toggle:
        return _SwitchRow(
          label: p.label,
          value: tunings.b(styleId, p.key, p.defaultValue as bool),
          onChanged: (v) => notifier.setValue(styleId, p.key, v),
        );
      case FoliaParamKind.options:
        final value = tunings.s(styleId, p.key, p.defaultValue as String);
        return _SegmentedRow<String>(
          label: p.label,
          value: value,
          options: [
            for (var i = 0; i < p.options.length; i++)
              (
                p.options[i],
                i < p.optionLabels.length ? p.optionLabels[i] : p.options[i],
              ),
          ],
          onChanged: (v) => notifier.setValue(styleId, p.key, v),
        );
      case FoliaParamKind.text:
        return _BGroupTextFieldRow(
          label: p.label,
          value: tunings.s(styleId, p.key, p.defaultValue as String),
          maxLength: p.maxLength ?? 120,
          onChanged: (v) => notifier.setValue(styleId, p.key, v),
        );
    }
  }

  List<Widget> _fumeParams(
    BuildContext context,
    WidgetRef ref,
    FumeTuning fume,
  ) {
    final notifier = ref.read(fumeTuningProvider.notifier);
    return [
      _Group(
        title: '浮名参数',
        children: [
          const _Note('整首歌词排成文章，相机在其中穿行；以下参数实时生效。'),
          _SwitchRow(
            label: '隐藏打印方块',
            value: fume.hidePrintSymbols,
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(hidePrintSymbols: v)),
          ),
          _SwitchRow(
            label: '通用几何图形',
            value: !fume.disableGeometricBackground,
            onChanged: (v) => notifier.update(
              (f) => f.copyWith(disableGeometricBackground: !v),
            ),
          ),
          _SliderRow(
            label: '世界背景物体透明度',
            value: fume.backgroundObjectOpacity,
            min: 0,
            max: 1,
            divisions: 20,
            format: _percent,
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(backgroundObjectOpacity: v)),
          ),
          _SliderRow(
            label: '文字停留比例',
            value: fume.textHoldRatio,
            min: 0,
            max: 1,
            divisions: 20,
            format: _percent,
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(textHoldRatio: v)),
          ),
          _SliderRow(
            label: '摄影机移动速度',
            value: fume.cameraSpeed,
            min: 0.55,
            max: 1.85,
            divisions: 26,
            format: _times,
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(cameraSpeed: v)),
          ),
          _SegmentedRow<FumeCameraTrackingMode>(
            label: '摄影机追焦方式',
            value: fume.cameraTrackingMode,
            options: const [
              (FumeCameraTrackingMode.stepped, '定格'),
              (FumeCameraTrackingMode.smooth, '平滑'),
            ],
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(cameraTrackingMode: v)),
          ),
          _SliderRow(
            label: '当前句辉光强度',
            value: fume.glowIntensity,
            min: 0,
            max: 1.8,
            divisions: 36,
            format: _times,
            onChanged: (v) =>
                notifier.update((f) => f.copyWith(glowIntensity: v)),
          ),
          _SliderRow(
            label: '大标题比例',
            value: fume.heroScale,
            min: 0.82,
            max: 1.32,
            divisions: 25,
            format: _times,
            onChanged: (v) => notifier.update((f) => f.copyWith(heroScale: v)),
          ),
        ],
      ),
    ];
  }

  /// 流光（classic）参数。蓝本 settingsPanels.tsx:40-104：
  /// 非旧版排版（!useLegacyLayout）时才显示单词间距与防重叠。
  List<Widget> _classicParams(
    BuildContext context,
    WidgetRef ref,
    ClassicTuning classic,
  ) {
    final notifier = ref.read(classicTuningProvider.notifier);
    return [
      _Group(
        title: '流光参数',
        children: [
          const _Note('单行大字居中，逐字旋转点亮，整行随呼吸轻浮。'),
          _SwitchRow(
            label: '逐字旋转',
            value: classic.enableWordRotation,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(enableWordRotation: v)),
          ),
          _SliderRow(
            label: '呼吸浮动范围',
            value: classic.breathingFloatMultiplier,
            min: 0,
            max: 2,
            divisions: 40,
            format: _times,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(breathingFloatMultiplier: v)),
          ),
          _SegmentedRow<bool>(
            label: '排版模式',
            value: classic.useLegacyLayout,
            options: const [(false, '自适应'), (true, '旧版')],
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(useLegacyLayout: v)),
          ),
          if (!classic.useLegacyLayout) ...[
            _SliderRow(
              label: '单词间距',
              value: classic.wordSpacing,
              min: 0,
              max: 2,
              divisions: 40,
              format: _times,
              onChanged: (v) =>
                  notifier.update((t) => t.copyWith(wordSpacing: v)),
            ),
            _SwitchRow(
              label: '防止文字重叠',
              value: classic.avoidOverlap,
              onChanged: (v) =>
                  notifier.update((t) => t.copyWith(avoidOverlap: v)),
            ),
          ],
        ],
      ),
    ];
  }

  /// 云阶（partita）参数。蓝本 settingsPanels.tsx:106-163。
  List<Widget> _partitaParams(
    BuildContext context,
    WidgetRef ref,
    PartitaTuning partita,
  ) {
    final notifier = ref.read(partitaTuningProvider.notifier);
    return [
      _Group(
        title: '云阶参数',
        children: [
          const _Note('歌词沿引导线逐块错落下行，像一级级云中阶梯。'),
          _SwitchRow(
            label: '引导线',
            value: partita.showGuideLines,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(showGuideLines: v)),
          ),
          _SwitchRow(
            label: '语义排列',
            value: partita.useSemanticLayout,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(useSemanticLayout: v)),
          ),
          _SliderRow(
            label: '错位最小值',
            value: partita.staggerMin,
            min: 0,
            max: 180,
            divisions: 36,
            format: _times,
            onChanged: (v) => notifier.update(
              (t) => t.copyWith(staggerMin: v.clamp(0, t.staggerMax)),
            ),
          ),
          _SliderRow(
            label: '错位最大值',
            value: partita.staggerMax,
            min: 0,
            max: 180,
            divisions: 36,
            format: _times,
            onChanged: (v) => notifier.update(
              (t) => t.copyWith(staggerMax: v.clamp(t.staggerMin, 180)),
            ),
          ),
          _SwitchRow(
            label: '防止文字重叠',
            value: partita.avoidOverlap,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(avoidOverlap: v)),
          ),
        ],
      ),
    ];
  }

  /// 倾诉（tilt）参数。蓝本 settingsPanels.tsx + zh-CN.ts:5210-5217。
  List<Widget> _tiltParams(
    BuildContext context,
    WidgetRef ref,
    TiltTuning tilt,
  ) {
    final notifier = ref.read(tiltTuningProvider.notifier);
    return [
      _Group(
        title: '倾诉参数',
        children: [
          const _Note('整行随机倾斜，逐字如低语般起伏。'),
          _SliderRow(
            label: '分行概率',
            value: tilt.splitProbability,
            min: 0,
            max: 1,
            divisions: 20,
            format: _percent,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(splitProbability: v)),
          ),
          _SliderRow(
            label: '斜体强调概率',
            value: tilt.tiltStyleProbability,
            min: 0,
            max: 1,
            divisions: 20,
            format: _percent,
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(tiltStyleProbability: v)),
          ),
          _SegmentedRow<TiltColorScheme>(
            label: '配色方案',
            value: tilt.colorScheme,
            options: const [
              (TiltColorScheme.defaultScheme, '双色1'),
              (TiltColorScheme.swap, '双色2'),
              (TiltColorScheme.accentAll, '单色1'),
              (TiltColorScheme.primaryAll, '单色2'),
            ],
            onChanged: (v) =>
                notifier.update((t) => t.copyWith(colorScheme: v)),
          ),
        ],
      ),
    ];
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
      required SonnetTuning Function(SonnetTuning current, double value) patch,
    }) => _SliderRow(
      label: label,
      value: value,
      min: 0,
      max: max,
      divisions: (max / 0.05).round(),
      format: _times,
      enabled: enabled,
      onChanged: enabled ? (v) => notifier.update((t) => patch(t, v)) : null,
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

  // ── 字体 tab ────────────────────────────────────────────────
  List<Widget> _fontTabChildren(
    BuildContext context,
    WidgetRef ref,
    FoliaLyricsFontSettings font,
  ) {
    final notifier = ref.read(foliaLyricsFontSettingsProvider.notifier);
    final previewText = ref.watch(_fontPreviewTextProvider);
    final customExpanded = ref.watch(_fontCustomExpandedProvider);

    Widget fontTiles() => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (style, label) in const [
          ('sans', '无衬线'),
          ('serif', '衬线'),
          ('mono', '等宽'),
        ])
          _FontTile(
            label: label,
            previewText: previewText,
            fontFamily: _fontFamilyForStyle[style],
            selected: font.fontStyle == style && font.customFontFamily == null,
            onTap: () => notifier.update(
              (s) => s.copyWith(fontStyle: style, customFontFamily: null),
            ),
          ),
        _FontTile(
          label: '自定义',
          previewText: previewText,
          fontFamily: font.customFontFamily,
          selected: font.customFontFamily != null,
          onTap: () =>
              ref.read(_fontCustomExpandedProvider.notifier).state = true,
        ),
      ],
    );

    Widget customFontRow() {
      if (!customExpanded) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '当前自定义字体：${font.customFontFamily ?? '未选择'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            FilledButton.tonal(
              onPressed: () => _pickAndLoadFont(
                context,
                onPicked: (family) => notifier.update(
                  (s) => s.copyWith(customFontFamily: family),
                ),
              ),
              child: const Text('选择自定义字体'),
            ),
            if (font.customFontFamily != null)
              TextButton(
                onPressed: () =>
                    notifier.update((s) => s.copyWith(customFontFamily: null)),
                child: const Text('清除自定义字体'),
              ),
          ],
        ),
      );
    }

    return [
      _Group(
        title: '字体预览',
        children: [
          _SegmentedRow<String>(
            label: '预览文本',
            value: previewText,
            options: const [('神文之诗', '神文之诗'), ('野芝麻', '野芝麻')],
            onChanged: (v) =>
                ref.read(_fontPreviewTextProvider.notifier).state = v,
          ),
        ],
      ),
      _Group(
        title: '字体样式',
        children: [
          fontTiles(),
          customFontRow(),
          const _Note('内置字体是否可用取决于系统/打包资源；自定义仅支持 ttf / otf 文件。'),
        ],
      ),
      _Group(
        title: '字号与字重',
        children: [
          _SliderRow(
            label: '字号',
            value: font.fontScale,
            min: 0.85,
            max: 1.4,
            divisions: 11,
            format: _percent,
            onChanged: (v) => notifier.update((s) => s.copyWith(fontScale: v)),
          ),
          _SwitchRow(
            label: '自动字重',
            value: font.fontWeight == null,
            onChanged: (auto) => notifier.update(
              (s) =>
                  s.copyWith(fontWeight: auto ? null : (s.fontWeight ?? 400)),
            ),
          ),
          if (font.fontWeight != null)
            _SliderRow(
              label: '字重',
              value: font.fontWeight!.toDouble(),
              min: 100,
              max: 900,
              divisions: 80,
              format: (v) => '${v.round()}',
              onChanged: (v) =>
                  notifier.update((s) => s.copyWith(fontWeight: v.round())),
            ),
          _SliderRow(
            label: '歌词不透明度',
            value: font.lyricsOpacity,
            min: 0.2,
            max: 1,
            divisions: 16,
            format: _percent,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(lyricsOpacity: v)),
          ),
        ],
      ),
    ];
  }

  // ── 字幕 tab ────────────────────────────────────────────────
  List<Widget> _subtitleTabChildren(
    BuildContext context,
    WidgetRef ref,
    FoliaSubtitleSettings sub,
  ) {
    final notifier = ref.read(foliaSubtitleSettingsProvider.notifier);
    final previewText = ref.watch(_fontPreviewTextProvider);
    final customExpanded = ref.watch(_subtitleFontCustomExpandedProvider);

    Widget fontTiles() => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (style, label) in const [
          ('sans', '无衬线'),
          ('serif', '衬线'),
          ('mono', '等宽'),
        ])
          _FontTile(
            label: label,
            previewText: previewText,
            fontFamily: _fontFamilyForStyle[style],
            selected:
                sub.subtitleFontStyle == style &&
                sub.subtitleFontFamily == null,
            onTap: () => notifier.update(
              (s) => s.copyWith(
                subtitleFontStyle: style,
                subtitleFontFamily: null,
              ),
            ),
          ),
        _FontTile(
          label: '自定义',
          previewText: previewText,
          fontFamily: sub.subtitleFontFamily,
          selected: sub.subtitleFontFamily != null,
          onTap: () =>
              ref.read(_subtitleFontCustomExpandedProvider.notifier).state =
                  true,
        ),
      ],
    );

    Widget customFontRow() {
      if (!customExpanded) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '当前自定义字体：${sub.subtitleFontFamily ?? '未选择'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            FilledButton.tonal(
              onPressed: () => _pickAndLoadFont(
                context,
                onPicked: (family) => notifier.update(
                  (s) => s.copyWith(subtitleFontFamily: family),
                ),
              ),
              child: const Text('选择自定义字体'),
            ),
            if (sub.subtitleFontFamily != null)
              TextButton(
                onPressed: () => notifier.update(
                  (s) => s.copyWith(subtitleFontFamily: null),
                ),
                child: const Text('清除自定义字体'),
              ),
          ],
        ),
      );
    }

    return [
      _Group(
        title: '字幕显示',
        children: [
          _SwitchRow(
            label: '隐藏底部字幕层',
            value: sub.hidePlayerTranslationSubtitle,
            onChanged: (v) => notifier.update(
              (s) => s.copyWith(hidePlayerTranslationSubtitle: v),
            ),
          ),
          _SegmentedRow<int>(
            label: '底部字幕行数',
            value: sub.subtitleOverlayRows,
            options: const [(1, '单行'), (2, '双行'), (3, '三行')],
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(subtitleOverlayRows: v)),
          ),
          _SegmentedRow<String>(
            label: '副字幕内容',
            value: sub.subtitleContentMode,
            options: const [
              ('translation', '翻译'),
              ('romanization', '罗马音'),
              ('both', '罗马音 + 翻译'),
              ('none', '不显示'),
            ],
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(subtitleContentMode: v)),
          ),
          _SliderRow(
            label: '字幕透明度',
            value: sub.subtitleOverlayOpacity,
            min: 0.2,
            max: 1,
            divisions: 16,
            format: _percent,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(subtitleOverlayOpacity: v)),
          ),
          _SwitchRow(
            label: '下一句歌词添加模糊效果',
            value: sub.subtitleUpcomingLyricsBlur,
            onChanged: (v) => notifier.update(
              (s) => s.copyWith(subtitleUpcomingLyricsBlur: v),
            ),
          ),
        ],
      ),
      _Group(
        title: '和声字幕',
        children: [
          _SwitchRow(
            label: '显示和声字幕',
            value: sub.showHarmonySubtitle,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(showHarmonySubtitle: v)),
          ),
          if (sub.showHarmonySubtitle)
            _SwitchRow(
              label: '和声字幕背景',
              value: sub.harmonySubtitleBackground,
              onChanged: (v) => notifier.update(
                (s) => s.copyWith(harmonySubtitleBackground: v),
              ),
            ),
          const _Note('当前歌词数据无和声轨，开关已保存但舞台不渲染和声字幕。'),
        ],
      ),
      _Group(
        title: '字幕字体',
        children: [
          _SwitchRow(
            label: '字幕继承歌词字体',
            value: sub.subtitleFontInheritsLyrics,
            onChanged: (v) => notifier.update(
              (s) => s.copyWith(subtitleFontInheritsLyrics: v),
            ),
          ),
          if (!sub.subtitleFontInheritsLyrics) ...[
            fontTiles(),
            customFontRow(),
            const _Note('内置字体是否可用取决于系统/打包资源；自定义仅支持 ttf / otf 文件。'),
            _SwitchRow(
              label: '自动字重',
              value: sub.subtitleFontWeight == null,
              onChanged: (auto) => notifier.update(
                (s) => s.copyWith(
                  subtitleFontWeight: auto
                      ? null
                      : (s.subtitleFontWeight ?? 400),
                ),
              ),
            ),
            if (sub.subtitleFontWeight != null)
              _SliderRow(
                label: '字重',
                value: sub.subtitleFontWeight!.toDouble(),
                min: 100,
                max: 900,
                divisions: 80,
                format: (v) => '${v.round()}',
                onChanged: (v) => notifier.update(
                  (s) => s.copyWith(subtitleFontWeight: v.round()),
                ),
              ),
            _SliderRow(
              label: '字幕缩放',
              value: sub.subtitleFontScale,
              min: 0.85,
              max: 1.4,
              divisions: 11,
              format: _percent,
              onChanged: (v) =>
                  notifier.update((s) => s.copyWith(subtitleFontScale: v)),
            ),
          ],
        ],
      ),
    ];
  }
}

String _times(double value) => '×${value.toStringAsFixed(2)}';

String _percent(double value) => '${(value * 100).round()}%';

/// 选一个 ttf/otf 文件并动态加载；成功后回调加载生成的 family 名。
Future<void> _pickAndLoadFont(
  BuildContext context, {
  required void Function(String family) onPicked,
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['ttf', 'otf'],
  );
  if (result == null || result.files.isEmpty) return;
  final path = result.files.single.path;
  if (path == null) {
    if (context.mounted) {
      showAppToast(context, '无法读取所选字体文件', type: AppToastType.warning);
    }
    return;
  }
  try {
    final bytes = await File(path).readAsBytes();
    final family = 'FoliaCustom_${DateTime.now().microsecondsSinceEpoch}';
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
    onPicked(family);
    if (context.mounted) {
      showAppToast(context, '自定义字体已加载', type: AppToastType.success);
    }
  } catch (e) {
    if (context.mounted) {
      showAppToast(context, '字体加载失败：$e', type: AppToastType.error);
    }
  }
}

/// 顶部样式/背景选择网格。只读时 onSelected 传 null（不猜背景切换键）。
class _TileGrid extends StatelessWidget {
  const _TileGrid({
    required this.label,
    required this.tiles,
    required this.selectedId,
    this.onSelected,
  });

  final String label;
  final List<(String id, String label)> tiles;
  final String selectedId;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          // 样式已增至 20 个，Wrap 直接撑高会吃掉 Expanded 的 TabBarView
          // 视口（横屏抽屉高度有限时几乎为 0），表现为参数列表不能滚动。
          // 限高后超出行在网格内部滚动，tab 内容始终保有余量。
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 96),
            child: SingleChildScrollView(
              // 内容不足时按内容高度，避免背景等单 tile 网格多出空白。
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (id, tileLabel) in tiles)
                        _Tile(
                          label: tileLabel,
                          selected: id == selectedId,
                          onTap: onSelected != null
                              ? () => onSelected!(id)
                              : null,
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
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 对齐系统胶囊瓦片：圆角取 prism.AppCorner.full（1000 的胶囊半径），
    // InkWell 水波纹同步裁成胶囊；选中态文字用强调色 primary。
    final capsule = BorderRadius.circular(prism.AppCorner.full);
    return InkWell(
      onTap: onTap,
      borderRadius: capsule,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest.withValues(alpha: 0.44),
          border: Border.all(
            color: selected
                ? scheme.secondary
                : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          borderRadius: capsule,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: selected ? scheme.primary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// 字体样式瓦片：标签 + 一行预览文本（用对应 fontFamily 渲染）。
class _FontTile extends StatelessWidget {
  const _FontTile({
    required this.label,
    required this.previewText,
    required this.fontFamily,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String previewText;
  final String? fontFamily;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final capsule = BorderRadius.circular(prism.AppCorner.full);
    return InkWell(
      onTap: onTap,
      borderRadius: capsule,
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest.withValues(alpha: 0.44),
          border: Border.all(
            color: selected
                ? scheme.secondary
                : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          borderRadius: capsule,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              previewText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: fontFamily,
                fontSize: 11,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 36),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: const Text('默认'),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          Divider(
            height: 16,
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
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
    // 自绘行：label 用 Expanded 占满左侧并保持 textAlign.left，
    // 与 _SliderRow 的 label 左边缘完全对齐；Switch 固定靠右。
    // （SwitchListTile 的 title 受 ListTile 内部间距影响，视觉上会缩进。）
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.left,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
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
          // 系统胶囊分段控件：选中态文字强调色、外壳跟随主题/玻璃。
          prism.SegmentedControl<T>(
            segments: options,
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// B 组 text 类参数：显示为单行输入框。
/// 失焦或提交时保存，避免每敲一个字都写 SP + 重建舞台。
class _BGroupTextFieldRow extends StatefulWidget {
  const _BGroupTextFieldRow({
    required this.label,
    required this.value,
    required this.maxLength,
    required this.onChanged,
  });

  final String label;
  final String value;
  final int maxLength;
  final ValueChanged<String> onChanged;

  @override
  State<_BGroupTextFieldRow> createState() => _BGroupTextFieldRowState();
}

class _BGroupTextFieldRowState extends State<_BGroupTextFieldRow> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _BGroupTextFieldRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _commit() {
    final v = _controller.text;
    if (v != widget.value) widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          TextField(
            controller: _controller,
            maxLength: widget.maxLength,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              isDense: true,
              hintText: '留空用默认',
            ),
            onSubmitted: (_) => _commit(),
            onEditingComplete: _commit,
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/settings_store.dart';
import '../player/player_audio_handler.dart';
import '../player/player_controller.dart';
import '../player/widgets/player_control_color.dart';
import '../player/widgets/transport_bar.dart';
import 'audio_analysis.dart';
import 'folia_b_group_params.dart';
import 'folia_chrome.dart';
import 'folia_envelope_approximations.dart';
import 'folia_random_style.dart';
import 'folia_semantic_colors.dart';
import 'folia_stage_registry.dart';
import 'folia_subtitle_overlay.dart';
import 'folia_theme.dart';
import 'folia_smart_settings.dart';
import 'sonnet_tuning.dart';

/// 只有这些样式挂全局底部字幕层。blank 无歌词、still 自己内联了翻译行，
/// 两者都不能再叠一层字幕（否则双重显示）。
// Styles whose blueprint mounts the shared VisualizerSubtitleOverlay.
// monet renders its own translation inside the poster (no shared overlay),
// pendolo lays subtitles inside its clockwork, blank/still have none.
const Set<String> _kSubtitleStyleIds = <String>{
  'classic',
  'tilt',
  'partita',
  'fume',
  'prompt',
  'sonnet',
  'cadenza',
  'claddagh',
  'cappella',
  'hanabi',
  'tempera',
};

/// The folia mode's full-screen stage shell. It draws its
/// own background (Folia's built-in 'common': a dark cover-derived
/// base + geometric layer) as an opaque bottom layer, so the player
/// page's background (the KTV photo) does not show through; styles
/// draw the lyric layer on top of it.
///
/// The shell owns the [AudioAnalysisService], resolves the per-song
/// theme from the cover, and hosts the style selected in settings
/// (falling back to the first registered style). Switching styles
/// mid-playback cross-fades with a soft transition; the song never
/// restarts.
class FoliaStagePage extends ConsumerStatefulWidget {
  const FoliaStagePage({super.key});

  @override
  ConsumerState<FoliaStagePage> createState() => _FoliaStagePageState();
}

class _FoliaStagePageState extends ConsumerState<FoliaStagePage> {
  late final AudioAnalysisService _analysis;
  // Captured in initState: ref.read is not usable in dispose (the
  // element is already marked disposed), so the chrome notifier is
  // kept here for the dispose-time restore.
  late final FoliaChromeNotifier _chrome;

  @override
  void initState() {
    super.initState();
    final handler = ref.read(playerAudioHandlerProvider);
    _analysis = AudioAnalysisService(
      fetchFft: handler.getFft,
      positionNow: () => ref.read(playerControllerProvider).position,
    )..start();
    // Enter immersive: the chrome starts hidden while playing so the
    // stage fills the whole screen; a paused song keeps it visible.
    final playing = ref.read(playerControllerProvider).playing;
    _chrome = ref.read(foliaChromeProvider.notifier);
    _chrome.syncPlaying(playing);
    if (playing) _chrome.hide();
    // 随机模式下进舞台就要有实际样式：首次进入（无抽取）或上次
    // 抽取对应的不是当前这首（舞台关闭时切了歌）时补抽一次。
    // 同一首歌重复进舞台不重抽，样式保持不变。
    if (ref.read(settingsProvider).foliaStyleId == kFoliaRandomStyleId) {
      final random = ref.read(foliaRandomStyleProvider.notifier);
      final trackId = ref.read(playerControllerProvider).track?.id;
      if (random.currentStyleId == null ||
          random.pickedForTrackId != trackId) {
        random.pick(trackId: trackId);
      }
    }
  }

  @override
  void dispose() {
    // Leaving folia mode restores the normal chrome.
    _chrome.show();
    unawaited(_analysis.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the chrome's auto-hide in step with playback.
    ref.listen<bool>(
      playerControllerProvider.select((s) => s.playing),
      (_, playing) =>
          ref.read(foliaChromeProvider.notifier).syncPlaying(playing),
    );
    // 随机模式：切歌时换一个随机样式（与当前的不同），播放不中断，
    // 只换舞台（AnimatedSwitcher 300ms 交叉淡入淡出）。
    // pickedForTrackId 的判断挡掉“进舞台时首个曲目加载”那次
    // 触发——initState 已为这首抽过，不用再抽一次。
    ref.listen<String?>(
      playerControllerProvider.select((s) => s.track?.id),
      (_, nextTrackId) {
        if (nextTrackId == null) return;
        if (ref.read(settingsProvider).foliaStyleId !=
            kFoliaRandomStyleId) {
          return;
        }
        final random = ref.read(foliaRandomStyleProvider.notifier);
        if (random.pickedForTrackId == nextTrackId) return;
        random.pick(trackId: nextTrackId);
      },
    );
    // 随机模式刚被选中时立即抽一个（与当前样式不同），不用等
    // 到下一首才换。
    ref.listen<String>(
      settingsProvider.select((s) => s.foliaStyleId),
      (prev, next) {
        if (next != kFoliaRandomStyleId || prev == kFoliaRandomStyleId) {
          return;
        }
        final trackId = ref.read(playerControllerProvider).track?.id;
        ref
            .read(foliaRandomStyleProvider.notifier)
            .pick(trackId: trackId);
      },
    );

    final vm = ref.watch(
      playerControllerProvider.select(
        (s) => (
          lyricLoading: s.lyricLoading,
          lyrics: s.lyrics,
          trackId: s.track?.id,
          trackTitle: s.track?.title ?? '',
          trackArtist: s.track?.artist ?? '',
          trackAlbum: s.track?.album ?? '',
          localWithoutLyrics: s.track?.isLocal ?? false,
        ),
      ),
    );
    final baseTheme =
        (ref.watch(playerArtworkColorsProvider).valueOrNull?.foliaTheme ??
                FoliaTheme.fallback)
            // The stage (background + lyrics) follows the app's
            // current brightness: the blueprint's common background
            // base is daylight #f5f5f4 in light mode and #09090b in
            // dark mode (buildAppStyle.ts, baseThemes.ts).
            .resolveForBrightness(Theme.of(context).brightness);
    // The blueprint's wordColors come from a per-song AI theme we don't
    // ship; fall back to the local semantic lexicon so the colour-aware
    // styles (classic/partita/fume/prompt/tilt) can tint keyword lyrics.
    final theme = baseTheme.wordColors.isNotEmpty
        ? baseTheme
        : baseTheme.copyWith(
            wordColors: semanticColorsForLyrics(
              vm.lyrics.lines.map((line) => line.text).join(' '),
            ),
          );
    final foliaStyleId = ref.watch(
      settingsProvider.select((s) => s.foliaStyleId),
    );
    final foliaBackgroundId = ref.watch(
      settingsProvider.select((s) => s.foliaBackgroundId),
    );
    // 随机模式下实际渲染的样式是抽到的那一个（会话内状态），
    // 而非伪 id 'random'；尚未抽取时先回落到首个注册样式。
    final effectiveStyleId = foliaStyleId == kFoliaRandomStyleId
        ? (ref.watch(foliaRandomStyleProvider) ??
              foliaStageRegistry.styles.firstOrNull?.id ??
              foliaStyleId)
        : foliaStyleId;
    final style =
        foliaStageRegistry.byId(effectiveStyleId) ??
        foliaStageRegistry.styles.firstOrNull;
    final stageContext = FoliaStageContext(
      lyrics: vm.lyrics,
      theme: theme,
      analysis: _analysis.frames,
      songId: vm.trackId ?? '',
      songTitle: vm.trackTitle,
      songArtist: vm.trackArtist,
      songAlbum: vm.trackAlbum,
      positionNow: () => ref.read(playerControllerProvider).position,
      playingNow: () => ref.read(playerControllerProvider).playing,
      // Live tuning: every drawer change rebuilds the stage with
      // the new values, so tweaks apply while the song plays.
      sonnetTuning: ref.watch(sonnetTuningProvider),
      sonnetTunables: ref.watch(sonnetTunablesProvider),
      commonBackground: ref.watch(foliaCommonBackgroundProvider),
      smartBeat: ref.watch(smartBeatSettingsProvider),
      gyroTilt: ref.watch(gyroTiltSettingsProvider),
      lyricsFont: ref.watch(foliaLyricsFontSettingsProvider),
      subtitleSettings: ref.watch(foliaSubtitleSettingsProvider),
      fumeTuning: ref.watch(fumeTuningProvider),
      classicTuning: ref.watch(classicTuningProvider),
      partitaTuning: ref.watch(partitaTuningProvider),
      tiltTuning: ref.watch(tiltTuningProvider),
      // B 组 13 样式的统一调参表：抽屉改动即时重建 stage。
      bGroupTunings: ref.watch(foliaBGroupTuningsProvider),
      // 封面图供通用背景的流体层用（蓝本 common 的 FluidBackground）。
      coverImage: ref.watch(playerArtworkProvider),
      // 统一近似包络源：每帧读最新频段的近似轨；未来可换成真分轨源。
      envelopeSource: FoliaApproxEnvelopeSource(
        () => _analysis.latest?.bands ?? const AudioBands.zero(),
      ),
    );
    // The folia background (only 'common' is registered): an opaque
    // bottom layer that replaces the player page's background (the
    // KTV photo) while in folia mode. Unregistered ids (e.g. a stored
    // id of a removed background) fall back to 'common'. KTV and
    // portrait keep their own backgrounds — this layer only exists
    // in this page.
    final background = foliaStageRegistry.backgroundById(foliaBackgroundId) ??
        foliaStageRegistry.backgroundById('common');
    final backgroundLayer = background == null
        ? const SizedBox.shrink()
        : Positioned.fill(child: background.builder(context, stageContext));
    // The center content varies (loading / no lyrics / the stage),
    // but the tap-to-toggle detector, the bottom transport bar and
    // the progress line are the same in every case: without the
    // detector the empty state has nothing to tap, so the chrome
    // could never be shown, and without the bar there would be no
    // controls to show.
    final Widget center = vm.lyricLoading
        ? const _FoliaStatus(text: '歌词加载中')
        : vm.lyrics.isEmpty
            ? _FoliaStatus(
                text: vm.localWithoutLyrics ? '本地播放 · 未找到歌词' : '暂无歌词',
              )
            : style != null
                ? AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: KeyedSubtree(
                      key: ValueKey(style.id),
                      child: style.builder(context, stageContext),
                    ),
                  )
                : const _FoliaStatus(text: 'Folia 模式 · 舞台效果即将到来');
    return Stack(
      fit: StackFit.expand,
      children: [
        backgroundLayer,
        // A tap on the stage toggles the chrome (top bar +
        // bottom bar). Taps on the transport bar's own buttons win
        // the gesture arena, so they keep working as controls.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => ref.read(foliaChromeProvider.notifier).toggle(),
            child: center,
          ),
        ),
        // 底部字幕层挂在 stage 之上、chrome 之下；挂载集合按蓝本各
        // 样式的 VisualizerSubtitleOverlay 使用情况维护（见 _kSubtitleStyleIds）。
        // IgnorePointer 让点击穿透到底下的 stage（切换 chrome）。
        // 字幕层直接读 playerController.position：pause 冻结、seek 跟随。
        if (style != null &&
            !vm.lyrics.isEmpty &&
            _kSubtitleStyleIds.contains(style.id))
          IgnorePointer(
            child: FoliaSubtitleOverlay(
              lyrics: vm.lyrics,
              theme: theme,
              settings: ref.watch(foliaSubtitleSettingsProvider),
              lyricsFont: ref.watch(foliaLyricsFontSettingsProvider),
              positionNow: () => ref.read(playerControllerProvider).position,
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: FoliaChromeFade(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) =>
                  ref.read(foliaChromeProvider.notifier).poke(),
              child: const TransportBar(compact: true),
            ),
          ),
        ),
        // The only bottom element while the chrome is hidden: a thin
        // progress line, like the blueprint's full-screen stage.
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _FoliaProgressLine(),
        ),
      ],
    );
  }
}

/// Thin progress line pinned to the bottom edge, visible only while
/// the folia chrome is hidden. A separate consumer so position ticks
/// rebuild just this 2px strip, not the stage.
class _FoliaProgressLine extends ConsumerWidget {
  const _FoliaProgressLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chromeVisible = ref.watch(foliaChromeProvider);
    final progress = ref.watch(
      playerControllerProvider.select(
        (s) => (position: s.position, duration: s.duration),
      ),
    );
    final totalMs = progress.duration.inMilliseconds;
    final fraction = totalMs <= 0
        ? 0.0
        : (progress.position.inMilliseconds / totalMs).clamp(0.0, 1.0);
    return AnimatedOpacity(
      opacity: chromeVisible ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      child: SizedBox(
        height: 2,
        child: LinearProgressIndicator(
          value: fraction,
          backgroundColor: Colors.white.withValues(alpha: 0.25),
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          minHeight: 2,
        ),
      ),
    );
  }
}

class _FoliaStatus extends StatelessWidget {
  const _FoliaStatus({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Colors.white.withValues(alpha: 0.75),
        ),
      ),
    );
  }
}

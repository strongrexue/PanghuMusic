import 'dart:async';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/services/desktop_lyrics_protocol.dart';
import '../player/lyric_parser.dart';
import '../player/player_models.dart';
import '../shell/widgets/mini_player_data_source.dart';

/// 歌词窗口侧的 [MiniPlayerDataSource]：快照来自跨窗口通道的 sync 消息，
/// 位置用本地锚点插值，控制命令经通道发回主窗口执行。
///
/// 插值：收到 sync 时记下锚点位置 + 收到时刻，40ms Timer 周期推
/// `positionMs = anchorMs + elapsed`（playing 且非 buffering 时走表，
/// 暂停 / 缓冲冻结）；seek 导致跳变时下一个 sync 会纠正锚点。
/// 跨窗口只传 JSON（`Map<String, dynamic>`），不传 Dart 对象。
class ChannelMiniPlayerDataSource implements MiniPlayerDataSource {
  ChannelMiniPlayerDataSource({required this.channel, bool locked = false}) {
    _locked.value = locked;
    _positionTimer = Timer.periodic(
      const Duration(milliseconds: 40),
      (_) => _onPositionTick(),
    );
  }

  /// 双向跨窗口通道（与主窗口的 DesktopLyricsService 共用同一个名字）。
  final WindowMethodChannel channel;

  final _snapshot = ValueNotifier<MiniPlayerSnapshot>(
    const MiniPlayerSnapshot(),
  );
  final _positionMs = ValueNotifier<int>(0);
  final _playing = ValueNotifier<bool>(false);
  final _buffering = ValueNotifier<bool>(false);
  final _locked = ValueNotifier<bool>(false);

  int _anchorMs = 0;
  DateTime _anchorAt = DateTime.now();
  late final Timer _positionTimer;

  @override
  ValueListenable<MiniPlayerSnapshot> get snapshotListenable => _snapshot;

  @override
  ValueListenable<int> get positionMsListenable => _positionMs;

  @override
  ValueListenable<bool> get playingListenable => _playing;

  @override
  ValueListenable<bool> get bufferingListenable => _buffering;

  /// 锁定态（主窗口是唯一来源，随 sync 推过来）：歌词窗口的 UI 与点透
  /// 都跟这个值。
  ValueListenable<bool> get lockedListenable => _locked;

  /// 主窗口推来的 sync 快照（[DesktopLyricsSyncFields] 的 JSON 字段）。
  void applySync(Map<String, dynamic> json) {
    PlayerTrack? track;
    final trackJson = json[DesktopLyricsSyncFields.track];
    if (trackJson is Map) {
      final trackMap = Map<String, dynamic>.from(trackJson);
      track = PlayerTrack(
        // 同步只传标题 / 歌手 / 封面，其余字段歌词窗口用不上，填占位值。
        id: 'desktop-lyrics',
        kind: PlayerTrackKind.remote,
        title: trackMap['title'] as String? ?? '',
        artist: trackMap['artist'] as String? ?? '',
        album: '',
        sourceLabel: '',
        qualityLabel: '',
        coverUrl: trackMap['coverUrl'] as String?,
      );
    }
    KaraokeLyricLine? line;
    final lineJson = json[DesktopLyricsSyncFields.line];
    if (lineJson is Map) {
      line = KaraokeLyricLine.fromJson(Map<String, dynamic>.from(lineJson));
    }
    final positionMs =
        (json[DesktopLyricsSyncFields.positionMs] as num?)?.toInt() ?? 0;
    final playing = json[DesktopLyricsSyncFields.playing] as bool? ?? false;
    final buffering = json[DesktopLyricsSyncFields.buffering] as bool? ?? false;
    final loading = json[DesktopLyricsSyncFields.loading] as bool? ?? false;
    final ended = json[DesktopLyricsSyncFields.ended] as bool? ?? false;
    final canNext = json[DesktopLyricsSyncFields.canPlayNext] as bool? ?? false;
    final canPrev =
        json[DesktopLyricsSyncFields.canPlayPrevious] as bool? ?? false;
    final durationMs =
        (json[DesktopLyricsSyncFields.durationMs] as num?)?.toInt() ?? 0;

    _anchorMs = positionMs;
    _anchorAt = DateTime.now();
    _positionMs.value = positionMs;
    _playing.value = playing;
    _buffering.value = buffering;
    final locked = json[DesktopLyricsSyncFields.locked] as bool?;
    if (locked != null) _locked.value = locked;
    _snapshot.value = MiniPlayerSnapshot(
      track: track,
      playing: playing,
      loading: loading,
      buffering: buffering,
      ended: ended,
      lyricLine: line,
      canPlayNext: canNext,
      canPlayPrevious: canPrev,
      durationMs: durationMs,
    );
  }

  void _onPositionTick() {
    if (!_playing.value || _buffering.value) return;
    final elapsed = DateTime.now().difference(_anchorAt).inMilliseconds;
    _positionMs.value = _anchorMs + elapsed;
  }

  Future<void> _sendCommand(String action) async {
    try {
      await channel.invokeMethod(kDesktopLyricsMethodCommand, {
        'action': action,
      });
    } catch (_) {
      // 主窗口还没注册命令 handler（例如歌词窗口先启动）：下一次 sync
      // 或用户下一次操作会再试，不抛到 UI 上。
    }
  }

  @override
  void togglePlay() {
    unawaited(_sendCommand(DesktopLyricsCommand.togglePlay));
  }

  @override
  void replay() {
    unawaited(_sendCommand(DesktopLyricsCommand.replay));
  }

  @override
  void playNext() {
    unawaited(_sendCommand(DesktopLyricsCommand.playNext));
  }

  @override
  void playPrevious() {
    unawaited(_sendCommand(DesktopLyricsCommand.playPrevious));
  }

  @override
  void openPlayer(BuildContext context) {
    // 歌词窗口里点封面 / 标题：请主窗口显示出来。
    unawaited(_sendCommand(DesktopLyricsCommand.showMain));
  }

  /// 锁按钮：请主窗口切换锁定（主窗口是锁定状态的唯一来源）。
  void toggleLock() {
    unawaited(_sendCommand(DesktopLyricsCommand.toggleLock));
  }

  void dispose() {
    _positionTimer.cancel();
    _snapshot.dispose();
    _positionMs.dispose();
    _playing.dispose();
    _buffering.dispose();
    _locked.dispose();
  }
}

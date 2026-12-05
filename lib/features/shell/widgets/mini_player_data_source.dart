import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../player/lyric_parser.dart';
import '../../player/player_models.dart';

/// 迷你播放器（侧栏胶囊 / 桌面歌词大号胶囊）的一次快照。
///
/// 不可变；`==` 按值比较（track 按 id/标题/歌手/封面，歌词行按
/// startMs/endMs/文本/逐词时间），所以：
/// - 侧栏 Riverpod 适配器里同一行对象引用不变时快照相等，迷你条不重建；
/// - 通道数据源每次从 JSON 重建行对象时，没有实质变化也不会触发重建。
class MiniPlayerSnapshot {
  const MiniPlayerSnapshot({
    this.track,
    this.playing = false,
    this.loading = false,
    this.buffering = false,
    this.ended = false,
    this.lyricLine,
    this.canPlayNext = false,
    this.canPlayPrevious = false,
    this.durationMs = 0,
  });

  final PlayerTrack? track;
  final bool playing;
  final bool loading;
  final bool buffering;
  final bool ended;

  /// 当前歌词行（行切换时才换对象，同一行内 position 更新不换）。
  final KaraokeLyricLine? lyricLine;
  final bool canPlayNext;
  final bool canPlayPrevious;

  /// 总时长（毫秒），0 表示未知。
  final int durationMs;

  static bool _sameTrack(PlayerTrack? a, PlayerTrack? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    return a.id == b.id &&
        a.title == b.title &&
        a.artist == b.artist &&
        a.coverUrl == b.coverUrl;
  }

  static bool _sameWords(List<KaraokeWordTiming> a, List<KaraokeWordTiming> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.text != y.text || x.startMs != y.startMs || x.endMs != y.endMs) {
        return false;
      }
    }
    return true;
  }

  static bool _sameLine(KaraokeLyricLine? a, KaraokeLyricLine? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    return a.startMs == b.startMs &&
        a.endMs == b.endMs &&
        a.text == b.text &&
        _sameWords(a.words, b.words);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MiniPlayerSnapshot &&
        _sameTrack(track, other.track) &&
        playing == other.playing &&
        loading == other.loading &&
        buffering == other.buffering &&
        ended == other.ended &&
        _sameLine(lyricLine, other.lyricLine) &&
        canPlayNext == other.canPlayNext &&
        canPlayPrevious == other.canPlayPrevious &&
        durationMs == other.durationMs;
  }

  @override
  int get hashCode => Object.hash(
    track?.id,
    track?.title,
    track?.artist,
    track?.coverUrl,
    playing,
    loading,
    buffering,
    ended,
    lyricLine?.startMs,
    lyricLine?.endMs,
    lyricLine?.text,
    canPlayNext,
    canPlayPrevious,
    durationMs,
  );
}

/// 迷你播放器的数据源：胶囊 UI 只依赖这个抽象，不直接读 provider。
///
/// - 侧栏：[_RiverpodMiniPlayerDataSource]（见 wide_sidebar_navigation.dart），
///   从 `playerControllerProvider` 投影；
/// - 桌面歌词窗口：[ChannelMiniPlayerDataSource]，快照来自跨窗口通道，
///   位置用本地锚点插值，控制命令经通道发回主窗口。
abstract class MiniPlayerDataSource {
  /// 快照：只有 track / 播放状态 / 当前行对象 / 可切歌 / 时长变化时才更新，
  /// position 高频更新不经过这里。
  ValueListenable<MiniPlayerSnapshot> get snapshotListenable;

  /// 当前位置（毫秒）：侧栏是 provider 的 position，歌词窗口是本地插值。
  /// 逐字着色与无词行扫掠都以它为锚点。
  ValueListenable<int> get positionMsListenable;

  /// 供无词行扫掠（LyricSweepLine）用的播放 / 缓冲状态。
  ValueListenable<bool> get playingListenable;
  ValueListenable<bool> get bufferingListenable;

  void togglePlay();
  void replay();
  void playNext();
  void playPrevious();

  /// 点封面 / 标题：侧栏打开播放页，歌词窗口请主窗口显示出来。
  void openPlayer(BuildContext context);
}

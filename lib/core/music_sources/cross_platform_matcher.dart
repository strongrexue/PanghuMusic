import 'dart:async';

import '../models/enums.dart';
import '../models/music_info.dart';

/// Cross-platform match order. Deliberately NOT lxserver's baseOrder
/// (NetEase first): NetEase per-character lyrics coverage is spotty
/// (upstream, per song), while Kugou / QQ / Kuwo have full coverage.
/// Kugou goes first, then QQ. This order is now only the final
/// tie-breaker: quality outranks it (see [findCrossPlatformMatch]), so
/// ties between equal-score, equal-quality matches still go to the
/// sources whose word-by-word lyrics are most complete. Apple Music
/// resolves through its own resolver ladder and 汽水 was never in lx's
/// order, so neither is searched here.
const List<MusicSource> kCrossPlatformSourceOrder = [
  MusicSource.kg,
  MusicSource.tx,
  MusicSource.kw,
  MusicSource.wy,
  MusicSource.mg,
];

/// Overall cap for the fan-out search. The platform searches run in parallel,
/// so the wall time is the slowest single platform, not the sum.
const Duration kCrossPlatformSearchTimeout = Duration(seconds: 5);

/// Wall-clock head start for the parallel cross-platform search: when a
/// playback starts, the original platform's resolve and the cross-platform
/// search run at the same time. If the original platform has not produced
/// a playable URL within this long, the already-running search wins and
/// its best match is resolved instead of waiting out the original
/// platform's timeouts. If the original platform answers within this
/// long, it wins and the search result is discarded.
const Duration kParallelCrossPlatformCutoff = Duration(seconds: 1);

/// One parallel search across the enabled platforms. Implementations fan out
/// (MusicApi.searchMusic with source=all already does) and swallow
/// per-platform failures, returning whatever candidates came back.
typedef CrossPlatformSearch = Future<List<MusicInfo>> Function(String keyword);

/// Scores a candidate from another platform against the failed track,
/// mirroring lxserver's getSongMatchScore. Returns null when the candidate
/// must be rejected: title does not match, the singer does not match, or the
/// duration is off by more than 8 seconds.
int? scoreCrossPlatformMatch({
  required MusicInfo original,
  required MusicInfo candidate,
}) {
  final originalName = original.name.trim().toLowerCase();
  final candidateName = candidate.name.trim().toLowerCase();
  if (originalName.isEmpty || candidateName.isEmpty) return null;
  var score = 0;
  if (candidateName == originalName) {
    score += 20;
  } else if (candidateName.contains(originalName) ||
      originalName.contains(candidateName)) {
    score += 10;
  } else {
    return null;
  }
  if (!_singersMatch(original.singer, candidate.singer)) return null;
  final originalSeconds = _seconds(original.interval);
  final candidateSeconds = _seconds(candidate.interval);
  if (originalSeconds > 0 &&
      candidateSeconds > 0 &&
      (originalSeconds - candidateSeconds).abs() > 8) {
    return null;
  }
  final originalAlbum = original.albumName.trim().toLowerCase();
  final candidateAlbum = candidate.albumName.trim().toLowerCase();
  if (originalAlbum.isNotEmpty && originalAlbum == candidateAlbum) {
    score += 3;
  }
  return score;
}

bool _singersMatch(String a, String b) {
  final firstA = _mainSinger(a);
  final firstB = _mainSinger(b);
  if (firstA.isEmpty || firstB.isEmpty) return false;
  return firstA == firstB ||
      firstA.contains(firstB) ||
      firstB.contains(firstA);
}

String _mainSinger(String singer) {
  return singer
      .split(RegExp(r'[/、，,；;&＆()（）]'))
      .first
      .trim()
      .toLowerCase();
}

int _seconds(String? interval) {
  if (interval == null || interval.isEmpty) return 0;
  var total = 0;
  for (final part in interval.split(':')) {
    total = total * 60 + (int.tryParse(part) ?? 0);
  }
  return total;
}

/// Finds the best same-song match on another platform. Returns null when
/// nothing scores (or the search times out). Ranking: identity score
/// first (the right song matters most), then the highest quality the
/// match reports (so a Hi-Res copy beats a FLAC copy), then platform
/// order (Kugou first, for per-character lyrics coverage).
Future<MusicInfo?> findCrossPlatformMatch({
  required CrossPlatformSearch search,
  required MusicInfo music,
  required List<MusicSource> candidateSources,
}) async {
  final sources = [
    for (final source in kCrossPlatformSourceOrder)
      if (source != music.source && candidateSources.contains(source)) source,
  ];
  if (sources.isEmpty) return null;
  final keyword = '${music.name} ${music.singer}'.trim();
  if (keyword.isEmpty) return null;
  late final List<MusicInfo> results;
  try {
    results = await search(keyword).timeout(kCrossPlatformSearchTimeout);
  } on TimeoutException {
    return null;
  } catch (_) {
    return null;
  }
  MusicInfo? best;
  var bestScore = -1;
  var bestQualityRank = kQualityRank.length;
  var bestOrder = sources.length;
  for (final candidate in results) {
    final order = sources.indexOf(candidate.source);
    if (order < 0) continue;
    final score = scoreCrossPlatformMatch(original: music, candidate: candidate);
    if (score == null) continue;
    // bestQuality is k128 (the bottom of the rank) when the track
    // reports no qualities, so such a match sorts last on quality.
    final qualityRank = kQualityRank.indexOf(candidate.bestQuality);
    if (score > bestScore ||
        (score == bestScore && qualityRank < bestQualityRank) ||
        (score == bestScore &&
            qualityRank == bestQualityRank &&
            order < bestOrder)) {
      best = candidate;
      bestScore = score;
      bestQualityRank = qualityRank;
      bestOrder = order;
    }
  }
  return best;
}

/// The quality a cross-platform match should be resolved at: the highest
/// quality the matched track reports, so the switch plays the best copy
/// available instead of merely the originally requested one. Falls back
/// to the requested quality when the track reports no qualities (an
/// empty list would otherwise start the ladder at the bottom, k128).
Quality crossPlatformStartQuality(MusicInfo matched, Quality requested) {
  if (matched.meta.qualitys.isEmpty) return requested;
  return matched.bestQuality;
}

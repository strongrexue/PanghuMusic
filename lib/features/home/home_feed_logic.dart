import 'dart:math' as math;

import '../../core/models/music_info.dart';
import '../downloads/download_history_entry.dart';
import '../songs/liked_songs_store.dart';

/// Pure selection logic for the home shelves （每日推荐 / 衍生雷达）, split out
/// of home_feed.dart so it can be unit-tested without providers or network.

final RegExp _artistSplitPattern = RegExp(r'[、,，/&·]');

/// Splits a singer field into individual artist names, in credit order.
List<String> splitArtistNames(String singer) => [
  for (final part in singer.split(_artistSplitPattern))
    if (part.trim().isNotEmpty) part.trim(),
];

/// Builds the local taste profile: every recent play and every liked song
/// counts once for its main artist; featured/collaborating artists count half.
Map<String, double> buildArtistWeights({
  required Iterable<DownloadHistoryEntry> recent,
  required Iterable<DownloadHistoryEntry> liked,
}) {
  final weights = <String, double>{};
  void add(String singer) {
    final names = splitArtistNames(singer);
    for (var index = 0; index < names.length; index++) {
      final value = index == 0 ? 1.0 : 0.5;
      weights.update(names[index], (old) => old + value, ifAbsent: () => value);
    }
  }

  for (final entry in recent) {
    add(entry.singer);
  }
  for (final entry in liked) {
    add(entry.singer);
  }
  return weights;
}

/// Artists sorted by weight, highest first; ties keep first-seen order.
List<MapEntry<String, double>> rankArtists(Map<String, double> weights) {
  final entries = weights.entries.toList();
  final order = List<int>.generate(entries.length, (index) => index);
  order.sort((a, b) {
    final byWeight = entries[b].value.compareTo(entries[a].value);
    return byWeight != 0 ? byWeight : a.compareTo(b);
  });
  return [for (final index in order) entries[index]];
}

/// Whether [artist] is actually credited in a track's singer field.
bool isTrackByArtist(String singerField, String artist) {
  final target = artist.trim().toLowerCase();
  if (target.isEmpty) return false;
  return splitArtistNames(
    singerField,
  ).any((name) => name.toLowerCase() == target);
}

const List<String> _nonOriginalMarkers = ['伴奏', '翻唱', '铃声'];

/// Titles that are clearly not the artist's original recording.
bool hasNonOriginalMarker(String title) =>
    _nonOriginalMarkers.any(title.contains);

/// One leaderboard track with the board it came from and its rank inside it.
class DailyCandidate {
  const DailyCandidate({
    required this.entry,
    required this.boardKey,
    required this.rank,
    required this.boardSize,
  });

  final DownloadHistoryEntry entry;
  final String boardKey;
  final int rank;
  final int boardSize;

  Map<String, dynamic> toJson() => {
    'entry': entry.toJson(),
    'boardKey': boardKey,
    'rank': rank,
    'boardSize': boardSize,
  };

  factory DailyCandidate.fromJson(Map<String, dynamic> json) {
    final rawEntry = json['entry'];
    final entry = rawEntry is Map
        ? DownloadHistoryEntry.fromJson(
            Map<String, dynamic>.from(rawEntry),
          )
        : null;
    if (entry == null) {
      throw const FormatException('DailyCandidate entry missing');
    }
    return DailyCandidate(
      entry: entry,
      boardKey: json['boardKey']?.toString() ?? '',
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      boardSize: (json['boardSize'] as num?)?.toInt() ?? 0,
    );
  }

  /// Lenient decode for the persisted pool: a corrupt row is skipped
  /// instead of failing the whole pool.
  static DailyCandidate? tryFromJson(Map<String, dynamic> json) {
    try {
      return DailyCandidate.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}

/// Takes one [count]-sized slice out of a cached candidate pool, rotating
/// by [nonce] so each 换一批 shows the next slice, wrapping around to the
/// head when the pool runs short. The pool itself is already deduped, so
/// this is pure index math — no network, no re-ranking.
List<T> slicePool<T>(List<T> pool, {required int count, required int nonce}) {
  if (pool.isEmpty || count <= 0) return const [];
  final take = count < pool.length ? count : pool.length;
  final start = (nonce * count) % pool.length;
  return [
    for (var i = 0; i < take; i++) pool[(start + i) % pool.length],
  ];
}

/// Ranks the cross-board pool by local taste and takes [count] picks.
///
/// A track by a high-weight artist scores above chart position; with no
/// taste profile (or on ties) the original board rank decides, so the shelf
/// degrades to a plain multi-board mix in board order. No board may take
/// more than a third of the shelf while other boards still have tracks to
/// give; the cap is only relaxed to fill the shelf when supply runs out.
List<DownloadHistoryEntry> selectDailyPicks({
  required List<DailyCandidate> pool,
  required Map<String, double> weights,
  required int count,
}) {
  if (pool.isEmpty || count <= 0) return const [];
  final maxWeight = weights.values.fold<double>(
    0,
    (best, value) => value > best ? value : best,
  );

  double score(DailyCandidate candidate) {
    final names = splitArtistNames(candidate.entry.singer);
    final weight = names.isEmpty ? 0.0 : (weights[names.first] ?? 0.0);
    final taste = maxWeight > 0 ? weight / maxWeight : 0.0;
    final rankBonus = candidate.boardSize > 0
        ? (candidate.boardSize - candidate.rank) / candidate.boardSize
        : 0.0;
    return taste * 100 + rankBonus;
  }

  final indexed = [
    for (var index = 0; index < pool.length; index++) (index, pool[index]),
  ];
  indexed.sort((a, b) {
    final byScore = score(b.$2).compareTo(score(a.$2));
    return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
  });

  final cap = (count / 3).ceil();
  final perBoard = <String, int>{};
  final picks = <DownloadHistoryEntry>[];
  final capped = <DailyCandidate>[];
  for (final (_, candidate) in indexed) {
    if (picks.length >= count) break;
    final taken = perBoard[candidate.boardKey] ?? 0;
    if (taken >= cap) {
      capped.add(candidate);
      continue;
    }
    perBoard[candidate.boardKey] = taken + 1;
    picks.add(candidate.entry);
  }
  for (final candidate in capped) {
    if (picks.length >= count) break;
    picks.add(candidate.entry);
  }
  return picks;
}

/// Draws one batch from a day's candidate pool. nonce 0 is the default
/// draw; a refresh (nonce > 0) takes the next slice of a doubled
/// selection, filling from the top when the pool runs short, so the shelf
/// never comes back empty while the pool still has songs.
List<DownloadHistoryEntry> selectDailyBatch({
  required List<DailyCandidate> pool,
  required Map<String, double> weights,
  required int count,
  required int nonce,
}) {
  if (nonce <= 0) {
    return selectDailyPicks(pool: pool, weights: weights, count: count);
  }
  final ranked = selectDailyPicks(
    pool: pool,
    weights: weights,
    count: count * (nonce + 1),
  );
  if (ranked.isEmpty) return const [];
  final taken = <DownloadHistoryEntry>[];
  final seenKeys = <String>{};
  // The next slice first…
  for (final entry in ranked.skip(count * nonce).take(count)) {
    if (seenKeys.add(songIdentityKey(entry))) taken.add(entry);
  }
  // …then top up from the head when the pool runs short.
  if (taken.length < count) {
    for (final entry in ranked) {
      if (taken.length >= count) break;
      if (seenKeys.add(songIdentityKey(entry))) taken.add(entry);
    }
  }
  return taken;
}

/// Splits [total] shelf slots across the top artists in proportion to their
/// weights: every considered artist gets at least one slot, nobody gets more
/// than the single-artist cap, and the quotas always add up to [total] when
/// the artists can absorb it.
Map<String, int> allocateArtistQuotas({
  required List<MapEntry<String, double>> ranked,
  required int total,
  int maxArtists = 8,
}) {
  if (total <= 0 || ranked.isEmpty) return const {};
  final artists = ranked.take(maxArtists).toList();
  final cap = math.max(6, (total / 2).ceil());
  final totalWeight = artists.fold<double>(
    0,
    (sum, entry) => sum + entry.value,
  );
  final quotas = <String, int>{};
  for (final entry in artists) {
    var quota = totalWeight > 0
        ? (total * entry.value / totalWeight).floor()
        : 0;
    if (quota < 1) quota = 1;
    if (quota > cap) quota = cap;
    quotas[entry.key] = quota;
  }
  var sum = quotas.values.fold(0, (a, b) => a + b);
  while (sum > total) {
    var changed = false;
    for (final entry in artists.reversed) {
      if (sum <= total) break;
      if ((quotas[entry.key] ?? 0) > 1) {
        quotas[entry.key] = quotas[entry.key]! - 1;
        sum--;
        changed = true;
      }
    }
    if (!changed) break;
  }
  while (sum < total) {
    var changed = false;
    for (final entry in artists) {
      if (sum >= total) break;
      if ((quotas[entry.key] ?? 0) < cap) {
        quotas[entry.key] = quotas[entry.key]! + 1;
        sum++;
        changed = true;
      }
    }
    if (!changed) break;
  }
  return quotas;
}

/// Keeps only tracks genuinely credited to [artist] and drops obvious
/// non-original versions (instrumentals, covers, ringtones).
List<MusicInfo> filterArtistTracks(List<MusicInfo> tracks, String artist) => [
  for (final track in tracks)
    if (isTrackByArtist(track.singer, artist) &&
        !hasNonOriginalMarker(track.name))
      track,
];

/// Normalizes a song title for de-duplication, mirroring lx's
/// `normalizeSongName`: lowercased, spaces/punctuation stripped, and a
/// trailing version suffix (Live / Remix / 现场 / 伴奏 / 翻唱 …) removed, so
/// 「晴天 (Live)」 and 「晴天」 count as the same song.
String normalizeRadarSongName(String name) {
  var text = name.toLowerCase();
  text = text.replaceAll(
    RegExp(
      r'''[\s\-–—_]*[（(](live|remix|现场|伴奏|纯音乐|demo|翻唱|acoustic|instrumental|off\s*vocal|版)[^）)]*[）)]\s*$''',
    ),
    '',
  );
  text = text.replaceAll(
    RegExp(
      r'''\s*[-–—]\s*(live|remix|现场|伴奏|纯音乐|demo|翻唱|acoustic|instrumental|off\s*vocal)\s*$''',
    ),
    '',
  );
  text = text.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '');
  return text;
}

/// lx's dedupe key (`dedupeSongs`): normalized title + lead singer.
/// Two copies of the same song on different platforms share one key.
String radarSongKey(String name, String singer) {
  final names = splitArtistNames(singer);
  final lead = names.isEmpty ? '' : names.first.toLowerCase();
  return '${normalizeRadarSongName(name)}::$lead';
}

String radarSongKeyForEntry(DownloadHistoryEntry entry) =>
    radarSongKey(entry.name, entry.singer);

/// Reproduces the id the player reports for a queue entry to the stats
/// service (MediaItem id): online entries are `source:musicId:remote`,
/// entries with a saved file (or no embedded music) are `entryId:local`.
String statsSongIdForEntry(DownloadHistoryEntry entry) {
  final music = entry.musicInfo;
  final hasLocalFile = entry.savedPath?.trim().isNotEmpty ?? false;
  if (!hasLocalFile && music != null) {
    return '${music.source.code}:${music.id}:remote';
  }
  return '${entry.id}:local';
}

/// lx's `interleaveArrays`: round-robin by index across buckets, so no
/// single bucket (one engine, one board, one source) monopolizes the shelf.
List<T> interleaveBuckets<T>(List<List<T>> buckets) {
  final out = <T>[];
  var maxLen = 0;
  for (final bucket in buckets) {
    if (bucket.length > maxLen) maxLen = bucket.length;
  }
  for (var index = 0; index < maxLen; index++) {
    for (final bucket in buckets) {
      if (index < bucket.length) out.add(bucket[index]);
    }
  }
  return out;
}

/// Draws radar seeds the lx way (`collectAutoSeeds` +
/// `pickRepresentativeSeeds`): the currently playing song first, then a
/// deterministic (per [nonce]) shuffle of liked + recent, preferring liked
/// songs and keeping the first three picks on different artists when
/// possible. Deterministic per nonce so the fingerprint cache stays valid
/// until 换一批 bumps the nonce. One deliberate adaptation: lx has no fill
/// pass, so a pool with only one or two artists yields only one or two
/// seeds; here a second pass tops the list up to [maxSeeds] (still deduped
/// by track key) so a narrow taste does not starve the engines.
List<DownloadHistoryEntry> pickRadarSeeds({
  required DownloadHistoryEntry? current,
  required List<DownloadHistoryEntry> liked,
  required List<DownloadHistoryEntry> recent,
  required int nonce,
  int maxSeeds = 5,
}) {
  if (maxSeeds <= 0) return const [];
  final random = math.Random(nonce);
  final pool = [...liked, ...recent]..shuffle(random);
  final valid = <DownloadHistoryEntry>[
    ?current,
    ...pool,
  ].where((entry) => entry.name.trim().isNotEmpty).toList(growable: false);
  if (valid.isEmpty) return const [];
  final lovedKeys = <String>{
    for (final entry in liked) radarSongKeyForEntry(entry),
  };
  final headEnd = math.max(3, (valid.length * 0.3).ceil());
  final loved = valid
      .where((entry) => lovedKeys.contains(radarSongKeyForEntry(entry)))
      .toList()
    ..shuffle(random);
  final head = valid.take(headEnd).toList()..shuffle(random);
  final tail = valid.skip(headEnd).toList()..shuffle(random);
  final shuffled = [...valid]..shuffle(random);
  final candidates = [
    ...loved.take(2),
    ...head.take(3),
    ...tail.take(2),
    ...shuffled,
  ];
  final picked = <DownloadHistoryEntry>[];
  final seenTracks = <String>{};
  final seenArtists = <String>{};
  for (final entry in candidates) {
    if (picked.length >= maxSeeds) break;
    final trackKey = radarSongKeyForEntry(entry);
    if (!seenTracks.add(trackKey)) continue;
    final names = splitArtistNames(entry.singer);
    final artistKey = names.isEmpty ? '' : names.first.toLowerCase();
    if (artistKey.isNotEmpty &&
        seenArtists.contains(artistKey) &&
        picked.length < math.min(maxSeeds, 3)) {
      continue;
    }
    seenArtists.add(artistKey);
    picked.add(entry);
  }
  // Fill pass (adaptation, not lx): top up to [maxSeeds] with same-artist
  // picks when the diversity guard left slots empty. Still deduped by
  // track key.
  if (picked.length < maxSeeds) {
    for (final entry in candidates) {
      if (picked.length >= maxSeeds) break;
      if (seenTracks.add(radarSongKeyForEntry(entry))) picked.add(entry);
    }
  }
  return picked;
}

/// Radar pool cache TTL: a cached pool is fresh for 6 hours; after
/// that the next home visit regenerates it.
const Duration radarCacheTtl = Duration(hours: 6);

/// Whether a cached radar draw (stored at [cachedMs] epoch millis) is
/// still fresh. [nowMs] is injectable for tests. A missing timestamp
/// (pre-TTL cache) counts as expired.
bool isRadarCacheFresh({
  required int? cachedMs,
  required int nowMs,
  Duration ttl = radarCacheTtl,
}) {
  if (cachedMs == null) return false;
  final age = nowMs - cachedMs;
  return age >= 0 && age < ttl.inMilliseconds;
}

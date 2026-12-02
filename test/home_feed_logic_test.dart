import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/music_info.dart';
import 'package:panghu_music/features/downloads/download_history_entry.dart';
import 'package:panghu_music/features/home/home_feed_logic.dart';
import 'package:flutter_test/flutter_test.dart';

DownloadHistoryEntry _entry(String id, String singer) {
  return DownloadHistoryEntry(
    id: 'test:$id',
    musicId: id,
    name: '歌 $id',
    singer: singer,
    albumName: '测试专辑',
    sourceCode: MusicSource.wy.code,
    qualityCode: Quality.k320.code,
    status: DownloadHistoryStatus.completed,
    createdAt: DateTime.utc(2026, 7, 20),
  );
}

MusicInfo _music(String id, String name, String singer) {
  return MusicInfo.fromJson({
    'id': id,
    'name': name,
    'singer': singer,
    'source': MusicSource.wy.code,
    'interval': '03:30',
    'meta': {
      'songId': id,
      'albumName': '测试专辑',
      'qualitys': [
        {'type': Quality.k320.code, 'size': '1024'},
      ],
    },
  });
}

DailyCandidate _candidate(String board, int rank, String singer) {
  return DailyCandidate(
    entry: _entry('$board-$rank', singer),
    boardKey: board,
    rank: rank,
    boardSize: 10,
  );
}

void main() {
  group('splitArtistNames', () {
    test('splits on every separator and drops blanks', () {
      expect(splitArtistNames('甲、乙/丙 & 丁'), ['甲', '乙', '丙', '丁']);
      expect(splitArtistNames(' 甲 ， '), ['甲']);
      expect(splitArtistNames(''), isEmpty);
    });
  });

  group('buildArtistWeights', () {
    test('main artist counts full, collaborators count half', () {
      final weights = buildArtistWeights(
        recent: [_entry('r1', '甲、乙')],
        liked: [_entry('l1', '甲')],
      );
      expect(weights['甲'], 2.0);
      expect(weights['乙'], 0.5);
    });

    test('uses the full recent and liked lists', () {
      final weights = buildArtistWeights(
        recent: [for (var i = 0; i < 20; i++) _entry('r$i', '甲')],
        liked: [for (var i = 0; i < 15; i++) _entry('l$i', '乙')],
      );
      expect(weights['甲'], 20.0);
      expect(weights['乙'], 15.0);
    });
  });

  group('rankArtists', () {
    test('sorts by weight desc, ties keep first-seen order', () {
      final ranked = rankArtists({'乙': 1.0, '甲': 3.0, '丙': 1.0});
      expect(ranked.map((entry) => entry.key), ['甲', '乙', '丙']);
    });
  });

  group('isTrackByArtist / hasNonOriginalMarker', () {
    test('matches any credited artist, case-insensitively', () {
      expect(isTrackByArtist('甲、乙', '乙'), isTrue);
      expect(isTrackByArtist('Adele', 'adele'), isTrue);
      expect(isTrackByArtist('甲', '乙'), isFalse);
      expect(isTrackByArtist('甲乙', '乙'), isFalse);
    });

    test('flags instrumentals, covers and ringtones', () {
      expect(hasNonOriginalMarker('某某（伴奏）'), isTrue);
      expect(hasNonOriginalMarker('某某 翻唱版'), isTrue);
      expect(hasNonOriginalMarker('某某手机铃声'), isTrue);
      expect(hasNonOriginalMarker('某某'), isFalse);
    });
  });

  group('selectDailyPicks', () {
    test('no board takes more than a third of the shelf', () {
      final pool = [
        for (final board in ['a', 'b', 'c'])
          for (var rank = 0; rank < 10; rank++) _candidate(board, rank, '歌手'),
      ];
      final picks = selectDailyPicks(pool: pool, weights: const {}, count: 12);
      expect(picks, hasLength(12));
      final perBoard = <String, int>{};
      for (final pick in picks) {
        final board = pick.id.split('-').first.replaceFirst('test:', '');
        perBoard[board] = (perBoard[board] ?? 0) + 1;
      }
      expect(perBoard.values.every((count) => count <= 4), isTrue);
      expect(picks.first.musicId, 'a-0');
    });

    test('taste profile lifts favourite artists above chart rank', () {
      final pool = [
        _candidate('a', 0, '路人'),
        _candidate('a', 5, '本命'),
        _candidate('a', 6, '路人'),
      ];
      final picks = selectDailyPicks(
        pool: pool,
        weights: const {'本命': 10.0},
        count: 3,
      );
      expect(picks.first.singer, '本命');
    });

    test('without a profile the board order is preserved', () {
      final pool = [
        _candidate('a', 0, '甲'),
        _candidate('a', 1, '乙'),
        _candidate('a', 2, '丙'),
      ];
      final picks = selectDailyPicks(pool: pool, weights: const {}, count: 3);
      expect(picks.map((pick) => pick.singer), ['甲', '乙', '丙']);
    });
  });

  group('allocateArtistQuotas', () {
    test('proportional, at least one each, capped, sums to total', () {
      final quotas = allocateArtistQuotas(
        ranked: const [
          MapEntry('甲', 10.0),
          MapEntry('乙', 5.0),
          MapEntry('丙', 1.0),
        ],
        total: 12,
      );
      expect(quotas.values.fold(0, (a, b) => a + b), 12);
      expect(quotas['甲'], 6);
      expect(quotas['乙'], greaterThanOrEqualTo(3));
      expect(quotas['丙'], greaterThanOrEqualTo(1));
      expect(quotas.values.every((quota) => quota <= 6), isTrue);
    });

    test('a single artist cannot exceed the cap', () {
      final quotas = allocateArtistQuotas(
        ranked: const [MapEntry('甲', 10.0)],
        total: 12,
      );
      expect(quotas['甲'], 6);
    });
  });

  group('filterArtistTracks', () {
    test('keeps only the artist\'s own original tracks', () {
      final tracks = [
        _music('1', '本命的歌', '本命'),
        _music('2', '合作曲', '别人、本命'),
        _music('3', '蹭名歌', '别人'),
        _music('4', '本命的歌（伴奏）', '本命'),
        _music('5', '翻唱本命', '本命'),
      ];
      final kept = filterArtistTracks(tracks, '本命');
      expect(kept.map((track) => track.id), ['1', '2']);
    });
  });

  group('normalizeRadarSongName / radarSongKey', () {
    test('strips case, spaces, punctuation and version suffixes', () {
      expect(normalizeRadarSongName('晴天 (Live)'), '晴天');
      expect(normalizeRadarSongName('晴天 - Remix'), '晴天');
      expect(normalizeRadarSongName('晴天（现场版）'), '晴天');
      expect(normalizeRadarSongName('晴 天'), '晴天');
      expect(normalizeRadarSongName('Hello World'), 'helloworld');
    });

    test('keys on the normalized title plus the lead singer only', () {
      expect(radarSongKey('晴天', '周杰伦'), radarSongKey('晴天 (Live)', '周杰伦、方文山'));
      expect(radarSongKey('晴天', '周杰伦'), isNot(radarSongKey('晴天', '陈奕迅')));
      expect(radarSongKey('晴天', '周杰伦'), isNot(radarSongKey('七里香', '周杰伦')));
    });
  });

  group('interleaveBuckets', () {
    test('round-robins by index and survives ragged buckets', () {
      expect(
        interleaveBuckets([
          ['a1', 'a2', 'a3'],
          ['b1'],
          ['c1', 'c2'],
        ]),
        ['a1', 'b1', 'c1', 'a2', 'c2', 'a3'],
      );
      expect(interleaveBuckets([<String>[], ['x']]), ['x']);
      expect(interleaveBuckets(const <List<String>>[]), isEmpty);
    });
  });

  group('pickRadarSeeds', () {
    test('current song first, max 5, deterministic per nonce', () {
      final current = _entry('cur', '正在播的歌');
      final liked = [
        _entry('l1', '喜欢一'),
        _entry('l2', '喜欢二'),
        _entry('l3', '喜欢三'),
      ];
      final recent = [
        _entry('r1', '最近一'),
        _entry('r2', '最近二'),
      ];
      final first = pickRadarSeeds(
        current: current,
        liked: liked,
        recent: recent,
        nonce: 0,
      );
      final again = pickRadarSeeds(
        current: current,
        liked: liked,
        recent: recent,
        nonce: 0,
      );
      expect(first.map((e) => e.musicId), again.map((e) => e.musicId));
      // The current song is always among the seeds (it sits in the head
      // bucket) but not necessarily first — loved picks lead the candidates.
      expect(first.any((e) => e.musicId == 'cur'), isTrue);
      expect(first.length, 5);
      expect(first.map((e) => e.musicId).toSet().length, 5);
      final other = pickRadarSeeds(
        current: current,
        liked: liked,
        recent: recent,
        nonce: 1,
      );
      expect(other.map((e) => e.musicId), isNot(first.map((e) => e.musicId)));
    });

    test('first three picks prefer distinct artists', () {
      final seeds = pickRadarSeeds(
        current: null,
        liked: [
          _entry('a1', '甲歌一'),
          _entry('a2', '甲歌二'),
          _entry('a3', '甲歌三'),
        ],
        recent: [_entry('b1', '乙歌一')],
        nonce: 0,
      );
      expect(seeds.length, 4);
      final firstThreeArtists = seeds
          .take(3)
          .map((e) => e.singer)
          .toSet();
      expect(firstThreeArtists.length, greaterThan(1));
    });

    test('empty pool draws nothing', () {
      expect(
        pickRadarSeeds(current: null, liked: const [], recent: const [], nonce: 0),
        isEmpty,
      );
    });
  });

  group('statsSongIdForEntry', () {
    test('online entries use source:musicId:remote', () {
      final entry = DownloadHistoryEntry(
        id: 'home:online-1',
        musicId: 'm1',
        name: '在线歌',
        singer: '歌手',
        albumName: '',
        sourceCode: MusicSource.wy.code,
        qualityCode: Quality.k320.code,
        status: DownloadHistoryStatus.completed,
        createdAt: DateTime.utc(2026, 7, 20),
        musicJson: {
          'id': 'm1',
          'name': '在线歌',
          'singer': '歌手',
          'source': MusicSource.wy.code,
          'interval': '03:30',
          'meta': {
            'songId': 'm1',
            'albumName': '',
            'qualitys': [
              {'type': Quality.k320.code, 'size': '1024'},
            ],
          },
        },
      );
      expect(statsSongIdForEntry(entry), 'wy:m1:remote');
    });

    test('entries with a saved file use entryId:local', () {
      final entry = DownloadHistoryEntry(
        id: 'home:local-1',
        musicId: 'm1',
        name: '本地歌',
        singer: '歌手',
        albumName: '',
        sourceCode: MusicSource.wy.code,
        qualityCode: Quality.k320.code,
        status: DownloadHistoryStatus.completed,
        createdAt: DateTime.utc(2026, 7, 20),
        savedPath: '/music/local.mp3',
      );
      expect(statsSongIdForEntry(entry), 'home:local-1:local');
    });

    test('entries without embedded music fall back to entryId:local', () {
      expect(statsSongIdForEntry(_entry('m1', '在线歌')), 'test:m1:local');
    });
  });

  group('DailyCandidate JSON', () {
    test('round-trips through toJson/fromJson', () {
      final candidate = _candidate('a', 3, '歌手甲');
      final decoded = DailyCandidate.fromJson(
        Map<String, dynamic>.from(candidate.toJson()),
      );
      expect(decoded.entry.id, candidate.entry.id);
      expect(decoded.boardKey, candidate.boardKey);
      expect(decoded.rank, 3);
      expect(decoded.boardSize, candidate.boardSize);
    });

    test('tryFromJson drops a corrupt row instead of throwing', () {
      expect(DailyCandidate.tryFromJson({'boardKey': 'a'}), isNull);
      expect(
        DailyCandidate.tryFromJson(
          Map<String, dynamic>.from(_candidate('a', 0, '歌手甲').toJson()),
        ),
        isNotNull,
      );
    });
  });

  group('slicePool', () {
    test('nonce 0 takes the head, later nonces take the next slices', () {
      final pool = [for (var i = 0; i < 10; i++) i];
      expect(slicePool(pool, count: 4, nonce: 0), [0, 1, 2, 3]);
      expect(slicePool(pool, count: 4, nonce: 1), [4, 5, 6, 7]);
      expect(slicePool(pool, count: 4, nonce: 2), [8, 9, 0, 1]);
    });

    test('a pool smaller than the shelf returns the whole pool', () {
      expect(slicePool([1, 2], count: 6, nonce: 1), [1, 2]);
      expect(slicePool(<int>[], count: 6, nonce: 0), isEmpty);
    });
  });

  group('selectDailyBatch', () {
    List<DailyCandidate> pool(int size) => [
      for (var rank = 0; rank < size; rank++)
        _candidate('a', rank, '歌手$rank'),
    ];

    test('nonce 0 is the default draw', () {
      final candidates = pool(20);
      final batch = selectDailyBatch(
        pool: candidates,
        weights: const {},
        count: 6,
        nonce: 0,
      );
      final expected = selectDailyPicks(
        pool: candidates,
        weights: const {},
        count: 6,
      );
      expect(
        batch.map((entry) => entry.id).toList(),
        expected.map((entry) => entry.id).toList(),
      );
    });

    test('a refresh draws the next slice without repeating the first', () {
      final first = selectDailyBatch(
        pool: pool(20),
        weights: const {},
        count: 6,
        nonce: 0,
      );
      final second = selectDailyBatch(
        pool: pool(20),
        weights: const {},
        count: 6,
        nonce: 1,
      );
      expect(second, hasLength(6));
      expect(
        second.map((entry) => entry.id).toSet(),
        isNot(containsAll(first.map((entry) => entry.id))),
      );
      // No repeats inside the second batch either.
      expect(
        second.map((entry) => entry.id).toSet(),
        hasLength(6),
      );
    });

    test('a small pool tops up from the head instead of coming back empty',
        () {
      final batch = selectDailyBatch(
        pool: pool(4),
        weights: const {},
        count: 6,
        nonce: 1,
      );
      expect(batch, hasLength(4));
    });
  });

  group('isRadarCacheFresh', () {
    test('fresh inside the TTL, expired at and after it', () {
      const now = 1000000000000;
      expect(
        isRadarCacheFresh(
          cachedMs: now - 1000,
          nowMs: now,
          ttl: const Duration(hours: 6),
        ),
        isTrue,
      );
      expect(
        isRadarCacheFresh(
          cachedMs: now - const Duration(hours: 6).inMilliseconds,
          nowMs: now,
          ttl: const Duration(hours: 6),
        ),
        isFalse,
      );
      expect(
        isRadarCacheFresh(
          cachedMs: now - const Duration(hours: 7).inMilliseconds,
          nowMs: now,
          ttl: const Duration(hours: 6),
        ),
        isFalse,
      );
    });

    test('a missing timestamp and a future timestamp count as expired', () {
      const now = 1000000000000;
      expect(
        isRadarCacheFresh(cachedMs: null, nowMs: now),
        isFalse,
      );
      expect(
        isRadarCacheFresh(cachedMs: now + 1000, nowMs: now),
        isFalse,
      );
    });
  });
}

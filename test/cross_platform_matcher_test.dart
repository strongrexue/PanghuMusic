import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/music_info.dart';
import 'package:panghu_music/core/music_sources/cross_platform_matcher.dart';

void main() {
  group('scoreCrossPlatformMatch', () {
    test('exact name, singer and album score 23', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy),
        ),
        23,
      );
    });

    test('contained name scores 10 before the album bonus', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx, name: '世界赠予我的'),
          candidate: _music(
            source: MusicSource.wy,
            name: '世界赠予我的 (Live)',
            albumName: 'Other Album',
          ),
        ),
        10,
      );
    });

    test('unrelated name is rejected', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy, name: 'Another Song'),
        ),
        isNull,
      );
    });

    test('singer mismatch is rejected', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy, singer: 'Someone Else'),
        ),
        isNull,
      );
    });

    test('duration off by more than 8 seconds is rejected', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy, interval: '03:09'),
        ),
        isNull,
      );
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy, interval: '03:08'),
        ),
        isNotNull,
      );
    });

    test('unknown duration does not reject', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx),
          candidate: _music(source: MusicSource.wy, interval: ''),
        ),
        isNotNull,
      );
    });

    test('featured singer still matches on the main singer', () {
      expect(
        scoreCrossPlatformMatch(
          original: _music(source: MusicSource.tx, singer: '王菲'),
          candidate: _music(
            source: MusicSource.wy,
            singer: '王菲 / 窦靖童',
          ),
        ),
        isNotNull,
      );
    });
  });

  group('findCrossPlatformMatch', () {
    test('picks the best score and breaks ties by platform order', () async {
      final match = await findCrossPlatformMatch(
        search: (_) async => [
          _music(source: MusicSource.kg, name: 'Test Song (Live)'),
          _music(source: MusicSource.wy),
          _music(source: MusicSource.tx),
        ],
        music: _music(source: MusicSource.tx),
        candidateSources: const [
          MusicSource.wy,
          MusicSource.tx,
          MusicSource.kw,
          MusicSource.kg,
          MusicSource.mg,
        ],
      );
      // The wy copy scores 23; the kg live version only 10; the tx copy is
      // the current platform and is never a candidate.
      expect(match?.source, MusicSource.wy);
    });

    test('breaks ties by platform order, QQ first', () async {
      final match = await findCrossPlatformMatch(
        search: (_) async => [
          _music(source: MusicSource.wy),
          _music(source: MusicSource.tx),
        ],
        music: _music(source: MusicSource.mg),
        candidateSources: const [
          MusicSource.tx,
          MusicSource.kg,
          MusicSource.kw,
          MusicSource.wy,
          MusicSource.mg,
        ],
      );
      // Both copies score 31 (exact name + same duration + same album);
      // the tie goes to QQ, which leads the order.
      expect(match?.source, MusicSource.tx);
    });

    test('returns null when nothing matches', () async {
      expect(
        await findCrossPlatformMatch(
          search: (_) async => [
            _music(source: MusicSource.wy, name: 'Another Song'),
          ],
          music: _music(source: MusicSource.tx),
          candidateSources: const [MusicSource.wy],
        ),
        isNull,
      );
    });

    test('returns null when the search fails', () async {
      expect(
        await findCrossPlatformMatch(
          search: (_) async => throw StateError('search down'),
          music: _music(source: MusicSource.tx),
          candidateSources: const [MusicSource.wy],
        ),
        isNull,
      );
    });

    test('search keyword is name plus singer', () async {
      var seen = '';
      await findCrossPlatformMatch(
        search: (keyword) async {
          seen = keyword;
          return const <MusicInfo>[];
        },
        music: _music(source: MusicSource.tx),
        candidateSources: const [MusicSource.wy],
      );
      expect(seen, 'Test Song Test Singer');
    });
  });
}

MusicInfo _music({
  required MusicSource source,
  String name = 'Test Song',
  String singer = 'Test Singer',
  String interval = '03:00',
  String albumName = 'Test Album',
}) {
  return MusicInfo(
    id: 'song-${source.code}',
    name: name,
    singer: singer,
    source: source,
    interval: interval,
    meta: MusicMeta(
      songId: 'song-${source.code}',
      albumName: albumName,
      qualitys: const [QualityOption(type: Quality.flac)],
      raw: const {},
    ),
    raw: const {},
  );
}

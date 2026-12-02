import 'package:test/test.dart';

import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/playlist_category.dart';
import 'package:panghu_music/core/models/playlist_tag.dart';

void main() {
  test('AM has a single recommend sort so the pill never shows 默认', () {
    final sorts = playlistSortOptionsFor(MusicSource.am);
    expect(sorts.map((s) => (s.id, s.label)), [('recommend', '推荐')]);
    expect(playlistSortsStackWithTags(MusicSource.am), isFalse);
  });

  test('AM tag groups are keyword tags and resolve by id', () {
    final groups = playlistTagGroupsFor(MusicSource.am);
    expect(groups.map((g) => g.label), ['风格', '语种', '场景']);
    final tags = groups.expand((g) => g.tags).toList();
    expect(tags.length, 25);
    expect(tags.every((tag) => tag.isKeyword), isTrue);
    expect(tags.map((tag) => tag.id).toSet(), hasLength(tags.length));
    expect(tags.map((tag) => tag.label).toSet(), hasLength(tags.length));
    for (final tag in tags) {
      expect(playlistTagFor(MusicSource.am, tag.id), same(tag));
      expect(tag.keyword, isNotEmpty);
    }
    expect(playlistTagFor(MusicSource.am, 'nope'), isNull);
    expect(playlistTagFor(MusicSource.am, null), isNull);
  });
}

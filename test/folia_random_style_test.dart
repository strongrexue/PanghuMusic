import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_random_style.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';

FoliaStageStyle _style(String id, String label) => FoliaStageStyle(
  id: id,
  label: label,
  builder: (context, stage) => const SizedBox(),
);

void main() {
  group('FoliaRandomStyleNotifier', () {
    late ProviderContainer container;

    setUp(() {
      // The notifier reads the app-wide registry; register a few
      // throwaway styles here and take them down afterwards.
      foliaStageRegistry.register(_style('a', 'A'));
      foliaStageRegistry.register(_style('b', 'B'));
      foliaStageRegistry.register(_style('c', 'C'));
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      foliaStageRegistry.unregister('a');
      foliaStageRegistry.unregister('b');
      foliaStageRegistry.unregister('c');
    });

    test('starts with no effective style', () {
      expect(container.read(foliaRandomStyleProvider), isNull);
    });

    test('pick sets a registered style and records the track', () {
      final notifier = container.read(foliaRandomStyleProvider.notifier);
      notifier.pick(trackId: 'track-1');
      expect(['a', 'b', 'c'], contains(container.read(foliaRandomStyleProvider)));
      expect(notifier.pickedForTrackId, 'track-1');
    });

    test('consecutive picks never repeat the current style', () {
      final notifier = container.read(foliaRandomStyleProvider.notifier);
      notifier.pick(trackId: 'track-1');
      for (var i = 0; i < 30; i++) {
        final before = container.read(foliaRandomStyleProvider);
        notifier.pick(trackId: 'track-$i');
        expect(container.read(foliaRandomStyleProvider), isNot(before));
      }
    });

    test('pick on an empty registry leaves the state alone', () {
      foliaStageRegistry.unregister('a');
      foliaStageRegistry.unregister('b');
      foliaStageRegistry.unregister('c');
      final notifier = container.read(foliaRandomStyleProvider.notifier);
      notifier.pick(trackId: 'track-1');
      expect(container.read(foliaRandomStyleProvider), isNull);
      expect(notifier.pickedForTrackId, isNull);
    });
  });
}

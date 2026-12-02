import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';

FoliaStageStyle _style(String id, String label) => FoliaStageStyle(
  id: id,
  label: label,
  builder: (context, stage) => const SizedBox(),
);

FoliaStageBackground _background(String id, String label) =>
    FoliaStageBackground(
      id: id,
      label: label,
      builder: (context, stage) => const SizedBox(),
    );

void main() {
  group('FoliaStageRegistry styles', () {
    test('starts empty and lists styles in registration order', () {
      final registry = FoliaStageRegistry();
      expect(registry.styles, isEmpty);
      expect(registry.byId('none'), isNull);

      registry.register(_style('director', '导演'));
      registry.register(_style('rings', '年轮'));
      expect(
        registry.styles.map((style) => style.id),
        ['director', 'rings'],
      );
      expect(registry.byId('rings')?.label, '年轮');
    });

    test('a duplicate style id throws', () {
      final registry = FoliaStageRegistry();
      registry.register(_style('director', '导演'));
      expect(
        () => registry.register(_style('director', '导演2')),
        throwsStateError,
      );
    });

    test('unregister removes the style', () {
      final registry = FoliaStageRegistry();
      registry.register(_style('director', '导演'));
      registry.unregister('director');
      expect(registry.styles, isEmpty);
      expect(registry.byId('director'), isNull);
    });
  });

  group('FoliaStageRegistry.pickRandomStyleId', () {
    test('returns a registered id', () {
      final registry = FoliaStageRegistry();
      registry.register(_style('a', 'A'));
      registry.register(_style('b', 'B'));
      registry.register(_style('c', 'C'));
      final picked = registry.pickRandomStyleId(random: Random(0));
      expect(['a', 'b', 'c'], contains(picked));
    });

    test('never returns the excluded id while alternatives exist', () {
      final registry = FoliaStageRegistry();
      registry.register(_style('a', 'A'));
      registry.register(_style('b', 'B'));
      registry.register(_style('c', 'C'));
      for (var seed = 0; seed < 50; seed++) {
        expect(
          registry.pickRandomStyleId(excludeId: 'b', random: Random(seed)),
          isNot('b'),
        );
      }
    });

    test('single style is returned even when excluded', () {
      final registry = FoliaStageRegistry();
      registry.register(_style('only', '唯一'));
      expect(
        registry.pickRandomStyleId(excludeId: 'only', random: Random(0)),
        'only',
      );
    });

    test('empty registry returns null', () {
      expect(FoliaStageRegistry().pickRandomStyleId(), isNull);
    });

    test('same seed gives the same pick (deterministic)', () {
      final first = FoliaStageRegistry()
        ..register(_style('a', 'A'))
        ..register(_style('b', 'B'))
        ..register(_style('c', 'C'));
      final second = FoliaStageRegistry()
        ..register(_style('a', 'A'))
        ..register(_style('b', 'B'))
        ..register(_style('c', 'C'));
      expect(
        first.pickRandomStyleId(random: Random(7)),
        second.pickRandomStyleId(random: Random(7)),
      );
    });
  });

  group('FoliaStageRegistry backgrounds (reserved slot)', () {
    test('starts empty; backgrounds register like styles', () {
      final registry = FoliaStageRegistry();
      expect(registry.backgrounds, isEmpty);

      registry.registerBackground(_background('monet', '莫奈'));
      expect(registry.backgroundById('monet')?.label, '莫奈');
      expect(
        () => registry.registerBackground(_background('monet', '莫奈2')),
        throwsStateError,
      );
      registry.unregisterBackground('monet');
      expect(registry.backgrounds, isEmpty);
    });
  });
}

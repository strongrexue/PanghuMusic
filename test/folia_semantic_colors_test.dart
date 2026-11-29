import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_semantic_colors.dart';
import 'package:panghu_music/features/folia/folia_word_colors.dart';

void main() {
  group('semanticColorsForLyrics', () {
    test('命中中文情绪词返回对应颜色', () {
      final result = semanticColorsForLyrics('夜色中燃烧的火，泪落成海');
      final byWord = {for (final e in result) e.word: e.color};

      expect(byWord['火'], const Color(0xFFE5484D));
      expect(byWord['夜'], const Color(0xFF2F2F3A));
      expect(byWord['泪'], const Color(0xFF4C8DFF));
      expect(byWord['海'], const Color(0xFF4C8DFF));
    });

    test('英文词按小写整词命中，忽略大小写与标点', () {
      final result = semanticColorsForLyrics('FIRE and rain, my Love, the star.');
      final byWord = {for (final e in result) e.word: e.color};

      expect(byWord['fire'], const Color(0xFFE5484D));
      expect(byWord['rain'], const Color(0xFF4C8DFF));
      expect(byWord['love'], const Color(0xFFFF6FA8));
      expect(byWord['star'], const Color(0xFFFFC857));
    });

    test('整词匹配：fire 命中但 firefly 不误命中', () {
      final result = semanticColorsForLyrics('firefly');
      expect(result, isEmpty);
    });

    test('同一词去重只出现一次', () {
      final result = semanticColorsForLyrics('火火火 fire fire FIRE');
      final words = result.map((e) => e.word).toList();

      expect(words.where((w) => w == '火').length, 1);
      expect(words.where((w) => w == 'fire').length, 1);
    });

    test('按首次出现位置排序', () {
      final result = semanticColorsForLyrics('海与火');
      expect(result.map((e) => e.word).toList(), <String>['海', '火']);
    });

    test('maxWords 上限生效', () {
      final lyrics = '火 水 夜 光 爱 生 血 云 梦 雪 风 秋 fire rain love';
      final result = semanticColorsForLyrics(lyrics, maxWords: 3);
      expect(result.length, 3);
    });

    test('maxWords <= 0 返回空表', () {
      expect(semanticColorsForLyrics('火光', maxWords: 0), isEmpty);
      expect(semanticColorsForLyrics('火光', maxWords: -1), isEmpty);
    });

    test('空歌词或无命中返回空表', () {
      expect(semanticColorsForLyrics(''), isEmpty);
      expect(semanticColorsForLyrics('今天天气不错'), isEmpty);
    });

    test('返回的条目是 FoliaWordColor 且 word 与 color 有值', () {
      final result = semanticColorsForLyrics('火');
      expect(result, hasLength(1));
      expect(result.first, isA<FoliaWordColor>());
      expect(result.first.word, '火');
      expect(result.first.color, const Color(0xFFE5484D));
    });
  });

  group('semanticColorForWord', () {
    test('中文命中返回颜色', () {
      expect(semanticColorForWord('火'), const Color(0xFFE5484D));
    });

    test('英文忽略大小写命中', () {
      expect(semanticColorForWord('LOVE'), const Color(0xFFFF6FA8));
      expect(semanticColorForWord('Rain'), const Color(0xFF4C8DFF));
    });

    test('未命中返回 null', () {
      expect(semanticColorForWord('桌面'), isNull);
      expect(semanticColorForWord('keyboard'), isNull);
      expect(semanticColorForWord(''), isNull);
    });
  });
}

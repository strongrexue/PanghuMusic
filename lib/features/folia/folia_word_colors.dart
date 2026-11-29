import 'package:flutter/material.dart';

/// How a CJK [FoliaWordColor.word] is matched against a lyric token.
///
/// Mirrors the blueprint's `WordColorCjkMatchMode`
/// (src/components/visualizer/wordColoring.ts:27).
enum FoliaCjkMatchMode {
  /// The configured phrase contains the current token (blueprint default).
  targetContainsToken,
  /// Either string contains the other.
  bidirectionalContains,
  /// The configured phrase equals the current token exactly.
  exact,
}

/// One configured keyword -> color entry. Mirrors a `Theme.wordColors` item.
@immutable
class FoliaWordColor {
  const FoliaWordColor({required this.word, required this.color});

  final String word;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is FoliaWordColor && other.word == word && other.color == color;

  @override
  int get hashCode => Object.hash(word, color);
}

/// A colored offset range inside one lyric line.
@immutable
class FoliaWordColorRange {
  const FoliaWordColorRange({
    required this.startOffset,
    required this.endOffset,
    required this.color,
    required this.priority,
  });

  final int startOffset;
  final int endOffset;
  final Color color;
  final int priority;

  @override
  bool operator ==(Object other) =>
      other is FoliaWordColorRange &&
      other.startOffset == startOffset &&
      other.endOffset == endOffset &&
      other.color == color &&
      other.priority == priority;

  @override
  int get hashCode =>
      Object.hash(startOffset, endOffset, color, priority);
}

final RegExp _cjkRegex =
    RegExp(r'[\u4e00-\u9fa5\u3040-\u30ff\uac00-\ud7af]');
final RegExp _nonWordRegex = RegExp(r'[^A-Za-z0-9_]');
final RegExp _whitespaceRegex = RegExp(r'\s+');
final RegExp _wordRegex = RegExp(r'\w+');

bool _isCjk(String text) => _cjkRegex.hasMatch(text);

/// Blueprint `normalizeWordColorToken` (wordColoring.ts:33):
/// lowercase then strip every non-`\w` character (ASCII word chars only).
String _normalizeToken(String text) =>
    text.toLowerCase().replaceAll(_nonWordRegex, '');

String _entryText(FoliaWordColor entry) => entry.word.trim();

bool _rangesOverlap(FoliaWordColorRange a, FoliaWordColorRange b) =>
    a.startOffset < b.endOffset && b.startOffset < a.endOffset;

/// Blueprint `selectNonOverlappingRanges` (wordColoring.ts:57-72):
/// drop overlapping ranges by descending priority, then sort by offset.
List<FoliaWordColorRange> _selectNonOverlappingRanges(
    List<FoliaWordColorRange> ranges) {
  final selected = <FoliaWordColorRange>[];
  final prioritySorted = List<FoliaWordColorRange>.from(ranges)
    ..sort((a, b) {
      final byPriority = b.priority.compareTo(a.priority);
      if (byPriority != 0) return byPriority;
      final byStart = a.startOffset.compareTo(b.startOffset);
      if (byStart != 0) return byStart;
      return a.endOffset.compareTo(b.endOffset);
    });

  for (final range in prioritySorted) {
    if (!selected.any((current) => _rangesOverlap(current, range))) {
      selected.add(range);
    }
  }

  selected.sort((a, b) {
    final byStart = a.startOffset.compareTo(b.startOffset);
    if (byStart != 0) return byStart;
    return a.endOffset.compareTo(b.endOffset);
  });
  return selected;
}

class _WordColorMatcher {
  const _WordColorMatcher({
    required this.color,
    required this.cjkPhrases,
    required this.englishWords,
    required this.priority,
  });

  final Color color;
  final List<String> cjkPhrases;
  final List<String> englishWords;
  final int priority;
}

/// Blueprint `prepareWordColorMatchers` (wordColoring.ts:74-118).
List<_WordColorMatcher> _prepareMatchers(List<FoliaWordColor> wordColors) {
  if (wordColors.isEmpty) return const <_WordColorMatcher>[];

  final matchers = <_WordColorMatcher>[];
  for (final entry in wordColors) {
    final target = _entryText(entry);
    if (target.isEmpty) continue;

    if (_isCjk(target)) {
      matchers.add(_WordColorMatcher(
        color: entry.color,
        cjkPhrases: <String>[target],
        englishWords: const <String>[],
        priority: target.length,
      ));
      continue;
    }

    final englishWords = target
        .split(_whitespaceRegex)
        .map(_normalizeToken)
        .where((word) => word.isNotEmpty)
        .toList();
    if (englishWords.isEmpty) continue;

    var longest = 0;
    for (final word in englishWords) {
      if (word.length > longest) longest = word.length;
    }
    matchers.add(_WordColorMatcher(
      color: entry.color,
      cjkPhrases: const <String>[],
      englishWords: englishWords,
      priority: longest,
    ));
  }
  return matchers;
}

class _WordColorInfo {
  const _WordColorInfo(this.color, this.priority);

  final Color color;
  final int priority;
}

/// Builds all keyword color ranges for one lyric line in a single pass so
/// token renderers can resolve colors by offset.
///
/// Mirrors blueprint `buildWordColorRanges` (wordColoring.ts:178-187).
List<FoliaWordColorRange> buildFoliaWordColorRanges(
  String lineText,
  List<FoliaWordColor> wordColors,
) {
  if (lineText.isEmpty || wordColors.isEmpty) {
    return const <FoliaWordColorRange>[];
  }

  final matchers = _prepareMatchers(wordColors);
  if (matchers.isEmpty) return const <FoliaWordColorRange>[];

  final ranges = <FoliaWordColorRange>[];
  final englishColorByWord = <String, _WordColorInfo>{};

  for (final matcher in matchers) {
    for (final target in matcher.cjkPhrases) {
      var cursor = 0;
      while (cursor < lineText.length) {
        final startOffset = lineText.indexOf(target, cursor);
        if (startOffset < 0) break;
        ranges.add(FoliaWordColorRange(
          startOffset: startOffset,
          endOffset: startOffset + target.length,
          color: matcher.color,
          priority: matcher.priority,
        ));
        cursor = startOffset + (target.isNotEmpty ? target.length : 1);
      }
    }

    for (final word in matcher.englishWords) {
      final current = englishColorByWord[word];
      if (current == null || matcher.priority > current.priority) {
        englishColorByWord[word] = _WordColorInfo(matcher.color, matcher.priority);
      }
    }
  }

  if (englishColorByWord.isNotEmpty) {
    for (final match in _wordRegex.allMatches(lineText)) {
      final wordColor =
          englishColorByWord[_normalizeToken(match.group(0) ?? '')];
      if (wordColor != null) {
        ranges.add(FoliaWordColorRange(
          startOffset: match.start,
          endOffset: match.end,
          color: wordColor.color,
          priority: wordColor.priority,
        ));
      }
    }
  }

  return _selectNonOverlappingRanges(ranges);
}

bool _matchCjk(String target, String cleanCurrent, FoliaCjkMatchMode mode) {
  switch (mode) {
    case FoliaCjkMatchMode.exact:
      return target == cleanCurrent;
    case FoliaCjkMatchMode.bidirectionalContains:
      return target.contains(cleanCurrent) || cleanCurrent.contains(target);
    case FoliaCjkMatchMode.targetContainsToken:
      return target.contains(cleanCurrent);
  }
}

bool _matchEnglish(String target, String cleanCurrent) {
  final targetWords = target
      .split(_whitespaceRegex)
      .map(_normalizeToken)
      .where((word) => word.isNotEmpty)
      .toList();
  final normalizedCurrent = _normalizeToken(cleanCurrent);
  return normalizedCurrent.isNotEmpty && targetWords.contains(normalizedCurrent);
}

/// Resolves the color for a single lyric token.
///
/// Mirrors blueprint `resolveWordColor` (wordColoring.ts:189-235):
/// CJK tokens use [mode]; non-CJK tokens match normalized English words.
Color resolveFoliaWordColor(
  String token,
  List<FoliaWordColor> wordColors,
  Color fallback, {
  FoliaCjkMatchMode mode = FoliaCjkMatchMode.targetContainsToken,
}) {
  if (wordColors.isEmpty) return fallback;

  final cleanCurrent = token.trim();
  if (cleanCurrent.isEmpty) return fallback;

  final isCjk = _isCjk(cleanCurrent);
  for (final entry in wordColors) {
    final target = _entryText(entry);
    if (target.isEmpty) continue;
    final matched = isCjk
        ? _matchCjk(target, cleanCurrent, mode)
        : _matchEnglish(target, cleanCurrent);
    if (matched) return entry.color;
  }
  return fallback;
}

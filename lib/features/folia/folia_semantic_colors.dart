import 'package:flutter/material.dart';

import 'folia_word_colors.dart';

/// 本地语义色词典（启发式扩展，非蓝本原样数据）。
///
/// 蓝本 folia-sonnet-research 没有静态词色表：内置主题的 wordColors 全空，
/// 真实数据源是按歌由 AI(LLM) 从歌词里挑 10-20 个情绪独立词逐词配色
/// （src/utils/aiThemePrompts.ts:113-116、134-138）。
/// 本词典用本地静态启发式映射替代 AI：纯 Dart、零新依赖、无网络、无 IO。
///
/// key 为情绪词/意象词：CJK 词按子串命中，拉丁词按 \w+ 整词小写命中。
const Map<String, Color> kSemanticColorLexicon = <String, Color>{
  // 火 / 燃 / 热 —— 暖红
  '火': Color(0xFFE5484D),
  '燃': Color(0xFFE5484D),
  '焰': Color(0xFFE5484D),
  '热': Color(0xFFE5484D),
  '烈': Color(0xFFE5484D),
  'fire': Color(0xFFE5484D),
  'flame': Color(0xFFE5484D),
  'burn': Color(0xFFE5484D),

  // 水 / 海 / 泪 / 雨 —— 冷蓝
  '水': Color(0xFF4C8DFF),
  '海': Color(0xFF4C8DFF),
  '泪': Color(0xFF4C8DFF),
  '雨': Color(0xFF4C8DFF),
  '浪': Color(0xFF4C8DFF),
  'blue': Color(0xFF4C8DFF),
  'ocean': Color(0xFF4C8DFF),
  'rain': Color(0xFF4C8DFF),

  // 夜 / 暗 / 黑 —— 深灰黑
  '夜': Color(0xFF2F2F3A),
  '暗': Color(0xFF2F2F3A),
  '黑': Color(0xFF2F2F3A),
  '深夜': Color(0xFF2F2F3A),
  '暮': Color(0xFF2F2F3A),
  'night': Color(0xFF2F2F3A),
  'dark': Color(0xFF2F2F3A),

  // 光 / 星 / 日 / 金 —— 金黄
  '光': Color(0xFFFFC857),
  '星': Color(0xFFFFC857),
  '日': Color(0xFFFFC857),
  '金': Color(0xFFFFC857),
  '辉': Color(0xFFFFC857),
  'gold': Color(0xFFFFC857),
  'light': Color(0xFFFFC857),
  'star': Color(0xFFFFC857),

  // 爱 / 心 / 恋 / 粉 —— 粉
  '爱': Color(0xFFFF6FA8),
  '心': Color(0xFFFF6FA8),
  '恋': Color(0xFFFF6FA8),
  '粉': Color(0xFFFF6FA8),
  '情': Color(0xFFFF6FA8),
  'love': Color(0xFFFF6FA8),
  'heart': Color(0xFFFF6FA8),

  // 生 / 绿 / 春 / 自然 —— 绿
  '生': Color(0xFF52C41A),
  '绿': Color(0xFF52C41A),
  '春': Color(0xFF52C41A),
  '芽': Color(0xFF52C41A),
  '自然': Color(0xFF52C41A),
  'green': Color(0xFF52C41A),
  'life': Color(0xFF52C41A),

  // 血 / 战 / 红 —— 红
  '血': Color(0xFFD32F2F),
  '战': Color(0xFFD32F2F),
  '红': Color(0xFFD32F2F),
  '伤': Color(0xFFD32F2F),
  '痛': Color(0xFFD32F2F),
  'blood': Color(0xFFD32F2F),
  'war': Color(0xFFD32F2F),

  // 云 / 雾 / 灰 —— 灰
  '云': Color(0xFF9AA0A6),
  '雾': Color(0xFF9AA0A6),
  '灰': Color(0xFF9AA0A6),
  '烟': Color(0xFF9AA0A6),
  'cloud': Color(0xFF9AA0A6),
  'fog': Color(0xFF9AA0A6),
  'mist': Color(0xFF9AA0A6),

  // 梦 / 幻 / 紫 —— 紫
  '梦': Color(0xFF9B6DFF),
  '幻': Color(0xFF9B6DFF),
  '紫': Color(0xFF9B6DFF),
  '幻想': Color(0xFF9B6DFF),
  'dream': Color(0xFF9B6DFF),
  'purple': Color(0xFF9B6DFF),
  'fantasy': Color(0xFF9B6DFF),

  // 雪 / 冰 / 霜 —— 冰白
  '雪': Color(0xFFBEE7F2),
  '冰': Color(0xFFBEE7F2),
  '霜': Color(0xFFBEE7F2),
  'snow': Color(0xFFBEE7F2),
  'ice': Color(0xFFBEE7F2),
  'frost': Color(0xFFBEE7F2),

  // 风 / 飞 / 自由 —— 青绿
  '风': Color(0xFF2DD4BF),
  '飞': Color(0xFF2DD4BF),
  '自由': Color(0xFF2DD4BF),
  'wind': Color(0xFF2DD4BF),
  'fly': Color(0xFF2DD4BF),
  'freedom': Color(0xFF2DD4BF),

  // 秋 / 橙 / 黄昏 —— 橙
  '秋': Color(0xFFFF9A3C),
  '橙': Color(0xFFFF9A3C),
  '黄昏': Color(0xFFFF9A3C),
  'autumn': Color(0xFFFF9A3C),
  'orange': Color(0xFFFF9A3C),
  'sunset': Color(0xFFFF9A3C),
};

final RegExp _cjkDetector =
    RegExp(r'[\u4e00-\u9fa5\u3040-\u30ff\uac00-\ud7af]');
final RegExp _latinWordRegex = RegExp(r'\w+');

bool _containsCjk(String text) => _cjkDetector.hasMatch(text);

class _ColorHit {
  const _ColorHit(this.word, this.color, this.position);

  final String word;
  final Color color;
  final int position;
}

/// 扫描歌词，返回命中的情绪词颜色条目。
///
/// CJK 词条用 [String.indexOf] 子串匹配；拉丁词条按 `\w+` 分词后小写整词匹配。
/// 同一词只出现一次，按首次出现位置排序（同位置长词优先），最多 [maxWords] 个。
/// 空歌词、无命中或 [maxWords] <= 0 时返回空表。
List<FoliaWordColor> semanticColorsForLyrics(
  String lyrics, {
  int maxWords = 16,
}) {
  if (lyrics.isEmpty || maxWords <= 0) {
    return const <FoliaWordColor>[];
  }

  final hits = <String, _ColorHit>{};

  // CJK：子串匹配，取首次出现位置。
  for (final entry in kSemanticColorLexicon.entries) {
    if (!_containsCjk(entry.key)) continue;
    final position = lyrics.indexOf(entry.key);
    if (position >= 0) {
      hits.putIfAbsent(
        entry.key,
        () => _ColorHit(entry.key, entry.value, position),
      );
    }
  }

  // 拉丁：预建小写词表，分词后整词匹配。
  final latinColorByWord = <String, Color>{};
  for (final entry in kSemanticColorLexicon.entries) {
    if (_containsCjk(entry.key)) continue;
    latinColorByWord[entry.key.toLowerCase()] = entry.value;
  }
  if (latinColorByWord.isNotEmpty) {
    for (final match in _latinWordRegex.allMatches(lyrics)) {
      final token = (match.group(0) ?? '').toLowerCase();
      final color = latinColorByWord[token];
      if (color != null && !hits.containsKey(token)) {
        hits[token] = _ColorHit(token, color, match.start);
      }
    }
  }

  if (hits.isEmpty) return const <FoliaWordColor>[];

  final ordered = hits.values.toList()
    ..sort((a, b) {
      final byPosition = a.position.compareTo(b.position);
      if (byPosition != 0) return byPosition;
      final byLength = b.word.length.compareTo(a.word.length);
      if (byLength != 0) return byLength;
      return a.word.compareTo(b.word);
    });

  return ordered
      .take(maxWords)
      .map((hit) => FoliaWordColor(word: hit.word, color: hit.color))
      .toList(growable: false);
}

/// 逐词查询语义色：拉丁词忽略大小写，CJK 按原样查表；未命中返回 null。
Color? semanticColorForWord(String word) {
  final trimmed = word.trim();
  if (trimmed.isEmpty) return null;
  final key = _containsCjk(trimmed) ? trimmed : trimmed.toLowerCase();
  return kSemanticColorLexicon[key];
}

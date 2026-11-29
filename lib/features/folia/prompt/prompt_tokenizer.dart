// Tokenizer helpers for the Folia "prompt" (提示词) style.
// Ported from blueprint promptSegments.ts / promptTokenId.ts / promptVocab.ts.
// 蓝本只读，逐条对齐；hash 与分词规则均照搬蓝本，保证同词同号、同句同切分。

import 'prompt_vocab_data.dart';
import 'prompt_segments_data.dart';

/// FNV-1a 32bit（蓝本 promptTokenId.ts:16-23）：只求稳定，不求随机质量。
/// 用 UTF-16 code unit（Dart codeUnitAt）与 JS charCodeAt 一致。
int _fnv1a(String value) {
  int hash = 2166136261;
  for (int i = 0; i < value.length; i++) {
    hash ^= value.codeUnitAt(i);
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash & 0xFFFFFFFF;
}

/// 词 → 它在词表里的位置（面板上每词底下那串数字）。
/// 词表里的词用真实 id；查不到的（多字词、英文、标点）按字面算稳定号，落在 [5, 29999]
/// （0–4 是特殊 token，不拿来当词）——与蓝本 promptTokenId.ts:25-32 一致。
int promptTokenId(String text) {
  final word = text.trim();
  if (word.isEmpty) return 5;
  final hit = kPromptVocabByText[word];
  if (hit != null) return hit;
  return 5 + (_fnv1a(word) % 29995);
}

/// 由 id 反查词；查不到返回 null。
String? promptVocabText(int id) => kPromptVocabById[id];

bool _isSpace(int c) =>
    c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0B ||
    c == 0x0C || c == 0x0D || c == 0xA0;

bool _isAscii(int c) =>
    (c >= 0x30 && c <= 0x39) || (c >= 0x41 && c <= 0x5A) ||
    (c >= 0x61 && c <= 0x7A);

bool _isCjk(int c) =>
    (c >= 0x4E00 && c <= 0x9FFF) || (c >= 0x3040 && c <= 0x30FF) ||
    (c >= 0xAC00 && c <= 0xD7AF);

const int _maxWord = 4;

/// 最长匹配分词（蓝本 promptSegments.ts:83-116 segmentWithVocab）：
/// 空白成段、ASCII 连成词（含 ' - ’）、CJK 按词典最长匹配、其余单字。
/// 返回每段的文本；与 tokenizer 合并 token 的方式一致，避免安卓端掉成逐字切。
List<String> segmentPromptChinese(String text) {
  final out = <String>[];
  if (text.isEmpty) return out;
  int index = 0;
  while (index < text.length) {
    final head = text.codeUnitAt(index);
    if (_isSpace(head)) {
      int end = index;
      while (end < text.length && _isSpace(text.codeUnitAt(end))) {
        end += 1;
      }
      out.add(text.substring(index, end));
      index = end;
      continue;
    }
    if (_isAscii(head)) {
      int end = index;
      while (end < text.length) {
        final c = text.codeUnitAt(end);
        if (_isAscii(c) || c == 0x27 || c == 0x2D || c == 0x2019) {
          end += 1;
        } else {
          break;
        }
      }
      out.add(text.substring(index, end));
      index = end;
      continue;
    }
    if (_isCjk(head)) {
      int size = _maxWord < text.length - index ? _maxWord : text.length - index;
      for (; size > 1; size -= 1) {
        if (kPromptSegments.contains(text.substring(index, index + size))) break;
      }
      out.add(text.substring(index, index + size));
      index += size;
      continue;
    }
    out.add(text[index]);
    index += 1;
  }
  return out;
}

/// JS Math.imul(a, b) 的低 32 位无符号结果。
int _imul(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

/// 混号（蓝本 promptVocab.ts:72-78 mix），供按种子取词用。
int _mix(int a, int b) {
  int hash = (_imul((a & 0xFFFFFFFF) ^ 0x9E3779B9, 16777619) ^
          _imul((b & 0xFFFFFFFF) + 0x85EBCA6B, 2246822519)) &
      0xFFFFFFFF;
  hash ^= hash >> 13;
  hash = _imul(hash, 0x5BD1E995);
  hash ^= hash >> 15;
  return hash & 0xFFFFFFFF;
}

/// 按种子取第 slot 个词（蓝本 promptVocab.ts:84-89）。步长 97–296 与素数 421 互质，
/// 同屏几个槽位算出的下标不撞。
int promptVocabPickIndex(int seed, int slot) {
  final size = kPromptVocabIds.length; // 421
  final base = _mix(seed, 17) % size;
  final stride = 97 + (_mix(seed, 977) % 200);
  return kPromptVocabIds[(base + stride * slot) % size];
}

/// 面板上印的五位数字：真实词表 id，不足五位前补 0（蓝本 promptVocabLabel）。
String promptVocabLabel(int seed, int slot) =>
    promptVocabPickIndex(seed, slot).toString().padLeft(5, '0');

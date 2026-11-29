/// Folia「grapheme 近似音节级时间」数据源（纯 Dart，零新依赖）。
///
/// 蓝本（`D:\projects\folia-sonnet-research`，只读核对）里唯一真实的音节
/// 时间来自随歌词打包的 TTML；本工程没有 TTML 数据源。因此这里按用户拍板的
/// 方案 B 提供近似时间：
///
/// * CJK / 日文假名 / 韩文：一个字符一个音节 —— 无损映射。QRC/YRC/KRC/MRC
///   中的 CJK 本来就是「一字一 tag」，即事实上的音节级时间。
/// * 拉丁及其它：按 Unicode 字素簇近似切分（无 `characters` 直接依赖，故以
///   rune 为基础并合并组合字符/变体选择符/ZWJ 序列），每个字素一个音节候选。
///   这是 grapheme 近似，**不是真实英语音节库**。
/// * 混合文本：逐 rune 判定 CJK 与否；CJK 字符永不与相邻拉丁字素合并，
///   拉丁段按字素近似，统一按音节数均分时间。
///
/// 时间分配对齐蓝本 `src/utils/lyrics/graphemeTiming.ts:29-59`：
/// 首音节 start 精确等于入参 startMs，末音节 end 精确等于入参 endMs，
/// 中间按 `(endMs - startMs) / 音节数` 四舍五入，保证边界连续。
///
/// 本文件只产出时间数据，不接入任何 stage；无网络、无 IO、无副作用。
library;

import '../player/lyric_parser.dart';

/// 一个近似音节及其在歌词行中的绝对时间窗（毫秒）。
class FoliaSyllable {
  const FoliaSyllable({
    required this.text,
    required this.startMs,
    required this.endMs,
  });

  final String text;
  final int startMs;
  final int endMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoliaSyllable &&
          other.text == text &&
          other.startMs == startMs &&
          other.endMs == endMs;

  @override
  int get hashCode => Object.hash(text, startMs, endMs);

  @override
  String toString() =>
      'FoliaSyllable(text: $text, startMs: $startMs, endMs: $endMs)';
}

/// 把一个 word 近似拆成音节，并在 `[startMs, endMs]` 内均分时间。
///
/// 空文本返回空表（没有可分配时间的音节）。无效时间 `endMs <= startMs`
/// 时返回一个原样文本、零时长的音节，避免调用方整词丢失；不抛异常。
List<FoliaSyllable> syllablesForWord(String text, int startMs, int endMs) {
  if (text.isEmpty) return const <FoliaSyllable>[];
  if (endMs <= startMs) {
    return [FoliaSyllable(text: text, startMs: startMs, endMs: startMs)];
  }

  final graphemes = _splitGraphemes(text);
  final count = graphemes.length;
  final duration = endMs - startMs;

  final syllables = <FoliaSyllable>[];
  for (var i = 0; i < count; i++) {
    final start = i == 0
        ? startMs
        : startMs + (duration * i / count).round();
    final end = i == count - 1
        ? endMs
        : startMs + (duration * (i + 1) / count).round();
    syllables.add(
      FoliaSyllable(text: graphemes[i], startMs: start, endMs: end),
    );
  }
  return syllables;
}

/// 批量版：按 `KaraokeWordTiming`（`lyric_parser.dart:244-261`）逐个 word
/// 生成音节时间，结果按输入顺序拼接。
List<FoliaSyllable> syllablesForWords(Iterable<KaraokeWordTiming> words) => [
  for (final word in words)
    ...syllablesForWord(word.text, word.startMs, word.endMs),
];

/// 该 rune 是否属于 CJK / 日文假名 / 韩文（与 `sonnet_motion.dart:188-192`
/// 的 `_isCjk` 同口径，并补充扩展 B~F 与兼容表意文字）。
bool foliaIsCjkRune(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) || // CJK 统一表意文字
    (rune >= 0x3400 && rune <= 0x4DBF) || // 扩展 A
    (rune >= 0x20000 && rune <= 0x2FA1F) || // 扩展 B~F
    (rune >= 0xF900 && rune <= 0xFAFF) || // 兼容表意文字
    (rune >= 0x3040 && rune <= 0x30FF) || // 日文假名
    (rune >= 0xAC00 && rune <= 0xD7A3); // 韩文音节

/// 无 `characters` 依赖时的最小 grapheme cluster 近似：
/// rune 为基准，合并后续的组合字符、变体选择符与 ZWJ 序列。
/// CJK 字符单独成簇（一字一音节，无损）。
List<String> _splitGraphemes(String text) {
  final runes = text.runes.toList();
  final clusters = <String>[];
  final buffer = StringBuffer();
  var i = 0;
  while (i < runes.length) {
    buffer.writeCharCode(runes[i]);
    i++;
    while (i < runes.length &&
        !foliaIsCjkRune(runes[i]) &&
        (_isCombiningMark(runes[i]) ||
            _isVariationSelector(runes[i]) ||
            runes[i] == 0x200D)) {
      final isJoiner = runes[i] == 0x200D;
      buffer.writeCharCode(runes[i]);
      i++;
      if (isJoiner && i < runes.length) {
        buffer.writeCharCode(runes[i]);
        i++;
      }
    }
    clusters.add(buffer.toString());
    buffer.clear();
  }
  return clusters;
}

bool _isCombiningMark(int rune) =>
    (rune >= 0x0300 && rune <= 0x036F) ||
    (rune >= 0x1AB0 && rune <= 0x1AFF) ||
    (rune >= 0x1DC0 && rune <= 0x1DFF) ||
    (rune >= 0x20D0 && rune <= 0x20FF) ||
    (rune >= 0xFE20 && rune <= 0xFE2F);

bool _isVariationSelector(int rune) =>
    (rune >= 0xFE00 && rune <= 0xFE0F) ||
    (rune >= 0xE0100 && rune <= 0xE01EF);

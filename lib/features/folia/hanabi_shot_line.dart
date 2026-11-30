// 花火歌词数据链：把 shot 的多个 slice 合并成一行词级时间，
// 并按段落生命窗返回所有同时可见的 shot / 段落退场 frame。
//
// 蓝本只读依据（禁止运行蓝本代码）：
//   program.ts:139-174   sliceLine：按字符裁文本、按词内相对偏移映射时间
//   program.ts:177-201   shotLine：多个 slice 拼成一行；跨行插入空格词
//   hanabiSceneEntry.ts:47-59 一个 paragraph 的 scene 持有该段所有 shots
//   hanabiSceneFrames.ts:48-76 段落 enter/exit frame（exit 时长非硬编码）
//   hanabiTransitions.ts:48-86 resolveFrame 系数与 duration/enterClamp
//   timeline.ts:177-222 逐字 enterAt/exitAt 连续时间

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;
import 'package:panghu_music/features/folia/hanabi_program.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

/// 段落退场/入场帧，对应蓝本 HanabiTransitionFrame + exitTotalMs。
@immutable
class HanabiParagraphFrame {
  const HanabiParagraphFrame({
    this.alpha = 1.0,
    this.scale = 1.0,
    this.blur = 0.0,
    this.y = 0.0,
    this.rotation = 0.0,
    this.exitTotalMs = 500.0,
  });

  static const HanabiParagraphFrame idle = HanabiParagraphFrame();

  final double alpha;
  final double scale;
  final double blur;
  final double y;
  final double rotation;

  /// 退场窗口总时长（毫秒），由 transition 决定，不是固定 500ms。
  final double exitTotalMs;

  @override
  bool operator ==(Object other) =>
      other is HanabiParagraphFrame &&
      other.alpha == alpha &&
      other.scale == scale &&
      other.blur == blur &&
      other.y == y &&
      other.rotation == rotation &&
      other.exitTotalMs == exitTotalMs;

  @override
  int get hashCode => Object.hash(alpha, scale, blur, y, rotation, exitTotalMs);
}

// ---------------------------------------------------------------------------
// shotLine：多个 slice -> 一行多词（program.ts:139-201）
// ---------------------------------------------------------------------------

class _LocatedWord {
  const _LocatedWord(this.text, this.startMs, this.endMs, this.start, this.end);

  final String text;
  final int startMs;
  final int endMs;
  final int start;
  final int end;
}

class _SliceWord {
  const _SliceWord(this.text, this.startMs, this.endMs);

  final String text;
  final int startMs;
  final int endMs;
}

double _timeAt({
  required int startMs,
  required int endMs,
  required int textLength,
  required int offset,
}) {
  final length = math.max(textLength, 1);
  return startMs + (endMs - startMs) * (offset / length);
}

int _roundMs(double value) => value.round();

/// 复刻蓝本 locateWords（program.ts:101-113）：逐个在 fullText 中顺序定位已有词。
List<_LocatedWord> _locateWords(KaraokeLyricLine line) {
  final located = <_LocatedWord>[];
  var cursor = 0;
  for (final word in line.words) {
    if (word.text.isEmpty) continue;
    final index = line.text.indexOf(word.text, cursor);
    if (index < 0) return const [];
    located.add(
      _LocatedWord(
        word.text,
        word.startMs,
        word.endMs,
        index,
        index + word.text.length,
      ),
    );
    cursor = index + word.text.length;
  }
  return located;
}

/// 复刻蓝本 sliceLine（program.ts:139-174）。
///
/// 逐词按字符偏移裁文本，时间按「该词时间 × 词内相对偏移」映射；
/// 找不到逐词时间时回退到整行线性比例（program.ts:161-163）。
List<_SliceWord> _sliceLineWords(
  KaraokeLyricLine line,
  int startOffset,
  int endOffset,
) {
  final text = line.text;
  final start = math.max(0, math.min(startOffset, text.length));
  final end = math.max(start, math.min(endOffset, text.length));
  if (start == end) return const [];
  if (start == 0 && end == text.length) {
    if (line.words.isNotEmpty) {
      return line.words
          .map((w) => _SliceWord(w.text, w.startMs, w.endMs))
          .toList(growable: false);
    }
    return [_SliceWord(text, line.startMs, line.endMs)];
  }

  final located = _locateWords(line);
  final words = <_SliceWord>[];
  final fallback = located.isEmpty;
  for (final word in located) {
    final from = math.max(word.start, start);
    final to = math.min(word.end, end);
    if (to <= from) continue;
    final span = math.max(word.end - word.start, 1);
    final duration = word.endMs - word.startMs;
    words.add(
      _SliceWord(
        text.substring(from, to),
        _roundMs(word.startMs + duration * ((from - word.start) / span)),
        _roundMs(word.startMs + duration * ((to - word.start) / span)),
      ),
    );
  }
  if (words.isEmpty || fallback) {
    if (words.isNotEmpty) words.clear();
    words.add(
      _SliceWord(
        text.substring(start, end),
        _roundMs(
          _timeAt(
            startMs: line.startMs,
            endMs: line.endMs,
            textLength: text.length,
            offset: start,
          ),
        ),
        _roundMs(
          _timeAt(
            startMs: line.startMs,
            endMs: line.endMs,
            textLength: text.length,
            offset: end,
          ),
        ),
      ),
    );
  }
  return words;
}

/// 把一个 shot 的多个 slice 按蓝本 program.ts:177-201 合并成"一行"，
/// 词级时间按比例映射：startMs = line.startMs + (line.endMs-line.startMs)*(sliceStartOffset/len)。
/// 绝对禁止字符偏移直接加到 startMs。
///
/// 返回的 KaraokeWordTiming 列表交给现有 layoutHanabiText 即可自动排多行。
List<KaraokeWordTiming> hanabiShotLineWords({
  required KaraokeLyricLine line,
  required List<HanabiSlice> slices,
  required String lineText,
}) {
  final parts = <List<_SliceWord>>[];
  for (final slice in slices) {
    if (slice.lineIndex != 0) continue;
    final words = _sliceLineWords(line, slice.startOffset, slice.endOffset);
    if (words.isEmpty) continue;
    if (words.length == 1 && words.first.text.trim().isEmpty) continue;
    parts.add(words);
  }
  if (parts.isEmpty) {
    return [
      KaraokeWordTiming(
        text: lineText,
        startMs: line.startMs,
        endMs: line.endMs,
      ),
    ];
  }
  if (parts.length == 1) {
    return parts.first
        .map(
          (w) => KaraokeWordTiming(
            text: w.text,
            startMs: w.startMs,
            endMs: w.endMs,
          ),
        )
        .toList(growable: false);
  }

  final words = <KaraokeWordTiming>[];
  for (var i = 0; i < parts.length; i += 1) {
    if (i > 0) {
      final gapAt = words.last.endMs;
      words.add(
        KaraokeWordTiming(
          text: ' ',
          startMs: gapAt,
          endMs: math.max(gapAt, parts[i].first.startMs),
        ),
      );
    }
    for (final w in parts[i]) {
      words.add(
        KaraokeWordTiming(text: w.text, startMs: w.startMs, endMs: w.endMs),
      );
    }
  }
  return words;
}

// ---------------------------------------------------------------------------
// active shots：段落时间窗重叠（hanabiSceneEntry.ts:47-59,71-94）
// ---------------------------------------------------------------------------

/// 段落级：给定所有 shots + 当前 tSec，返回当前时间窗内可见的所有 shot
/// （lifeStart/lifeEnd 重叠：前句退场+当前+后句入场），每个带 weight。
///
/// 替代 hanabiBlendedShots 的"非转场只返回1个 shot"。
List<({HanabiShot shot, double weight})> hanabiActiveShots({
  required HanabiProgram program,
  required double tSec,
}) {
  if (program.shots.isEmpty) return const [];

  // 一个 paragraph 的 scene 持有该段所有 shots；相邻 shot 生命窗可以重叠，
  // 所以任何时刻都按 [startTime, endTime] 取全部在窗内的 shot，而不是只取 1 个。
  final result = <({HanabiShot shot, double weight})>[];
  for (final shot in program.shots) {
    final weight = _shotWeight(shot, tSec);
    if (weight > 0) result.add((shot: shot, weight: weight));
  }
  if (result.isEmpty) {
    final at = _shotAtOrNull(program.shots, tSec);
    return at == null ? const [] : [(shot: at, weight: 1.0)];
  }

  // 段落交界后的 enter 窗口：上一段 shot 与当前段 shot 交叉渐变。
  final paragraphIndex = _paragraphIndexAt(program, tSec);
  if (paragraphIndex > 0) {
    final paragraph = program.paragraphs[paragraphIndex];
    final previous = program.paragraphs[paragraphIndex - 1];
    final kind = previous.transitionOut;
    final windowSec = kind == null
        ? 0.8
        : _transitionOutDuration(kind, gapSec: 0);
    final duration = _enterDuration(kind, windowSec);
    final progress = (tSec - paragraph.startTime) / math.max(duration, 1e-3);
    if (progress >= 0 && progress < 1) {
      final k = hanabiSmooth(progress);
      final previousIds = previous.shots.map((s) => s.id).toSet();
      final currentIds = paragraph.shots.map((s) => s.id).toSet();
      final blended = <({HanabiShot shot, double weight})>[];
      for (final entry in result) {
        final factor = previousIds.contains(entry.shot.id)
            ? 1 - k
            : currentIds.contains(entry.shot.id)
            ? k
            : 1.0;
        final weight = entry.weight * factor;
        if (weight > 0) blended.add((shot: entry.shot, weight: weight));
      }
      return blended;
    }
  }
  return result;
}

int _paragraphIndexAt(HanabiProgram program, double tSec) {
  for (var i = program.paragraphs.length - 1; i >= 0; i -= 1) {
    if (program.paragraphs[i].startTime <= tSec) return i;
  }
  return -1;
}

/// 蓝本 hanabiTransitions.ts:82-86 resolveHanabiEnterDuration。
double _enterDuration(HanabiTransitionKind? kind, double windowSec) {
  if (kind == null) return 0.8;
  final isFlash = kind == HanabiTransitionKind.flash;
  final low = isFlash ? 0.2 : 0.4;
  final high = isFlash ? 0.45 : 0.9;
  return math.max(low, math.min(high, windowSec));
}

double _shotWeight(HanabiShot shot, double tSec) {
  if (tSec < shot.startTime || tSec > shot.endTime) return 0;
  return 1.0;
}

HanabiShot? _shotAtOrNull(List<HanabiShot> shots, double tSec) {
  HanabiShot? found;
  for (final shot in shots) {
    if (shot.startTime <= tSec) found = shot;
  }
  return found;
}

// ---------------------------------------------------------------------------
// 段落 frame：hanabiSceneFrames.ts:24-77 + hanabiTransitions.ts:48-86
// ---------------------------------------------------------------------------

/// 段落 exit 时长/frame：等价 hanabiSceneFrames.ts:48-76，供 text_layout 用，
/// 返回 enter/exit 的 alpha/scale/blur/y/rotation 与 exitTotalMs。
///
/// tSec/lifeStart/lifeEnd 单位秒；exitTotalMs 单位毫秒。
HanabiParagraphFrame hanabiParagraphFrame({
  required double tSec,
  required double lifeStart,
  required double lifeEnd,
  required HanabiTransitionKind transition,
}) {
  final gapSec = math.max(0.0, lifeEnd - lifeStart);
  final exitTotalMs = _transitionOutDuration(transition, gapSec: gapSec) * 1000.0;
  final exitTotalSec = math.max(exitTotalMs / 1000, 1e-3);
  final windowStart = lifeEnd - exitTotalSec;
  final progress = (tSec - windowStart) / exitTotalSec;

  if (tSec < lifeStart || tSec > lifeEnd) {
    return HanabiParagraphFrame(alpha: 0, exitTotalMs: exitTotalMs);
  }
  if (progress <= 0) {
    return HanabiParagraphFrame(exitTotalMs: exitTotalMs);
  }
  final exitFrame = hanabiTransitionFrame(
    kind: transition,
    p: progress,
    isEnter: false,
  );
  return HanabiParagraphFrame(
    alpha: exitFrame.alpha,
    scale: exitFrame.scale,
    blur: exitFrame.blur,
    y: exitFrame.y,
    rotation: exitFrame.rotation,
    exitTotalMs: exitTotalMs,
  );
}

/// 蓝本 hanabiTransitions.ts:71-80 duration(gap)。
double _transitionOutDuration(HanabiTransitionKind kind, {double gapSec = 0}) {
  final gap = math.max(gapSec, 0.0);
  if (kind == HanabiTransitionKind.flash) {
    return math.min(0.5, math.max(0.28, gap > 0 ? gap * 0.4 : 0.35));
  }
  return math.min(1.1, math.max(0.5, gap > 0 ? gap * 0.6 : 0.8));
}

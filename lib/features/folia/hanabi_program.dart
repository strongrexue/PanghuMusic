// Hanabi (花火) timeline / paragraph / shot orchestration.
//
// Pure, seek-stable port of the read-only Folia blueprint:
//   H/timeline.ts:62-309            constants, easings, spin, shot timing, camera
//   H/program.ts:101-356            line segmentation, splitLine, planShots, castShot
//   H/hanabiProgram.ts:82-221       closeTail, splitLongBridges, paragraph assembly
//   H/hanabiTransitions.ts:13-98    ascend / flash / bloom coefficient table
//
// No state outside a call, no Random(): every result is a pure function of its
// inputs. Integer hashes emulate JS 32-bit bitwise semantics explicitly.

import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show immutable;

import 'package:panghu_music/features/folia/hanabi_catalog.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

// ---------------------------------------------------------------------------
// Public math helpers (ported 1:1 from H/timeline.ts:85-124, H/hanabiTransitions.ts:39-43)
// ---------------------------------------------------------------------------

/// `clamp(v, min, max)` with JS-like NaN-safe ordering (H/timeline.ts:85).
double hanabiClamp(double value, double min, double max) =>
    value < min ? min : (value > max ? max : value);

double _clamp01(double value) => hanabiClamp(value, 0, 1);

/// Cubic smoothstep `t*t*(3-2*t)` (H/timeline.ts:86-89).
double hanabiSmooth(double value) {
  final t = _clamp01(value);
  return t * t * (3 - 2 * t);
}

/// Seven-degree smootherstep `35t^4 - 84t^5 + 70t^6 - 20t^7` (H/timeline.ts:95-98).
double hanabiEaseSeptic(double value) {
  final t = _clamp01(value);
  return t * t * t * t * (35 + t * (-84 + t * (70 - 20 * t)));
}

/// Integral of [hanabiEaseSeptic] from 0 to t; equals 0.5 at t=1 (H/timeline.ts:100).
double hanabiEaseSepticIntegral(double value) {
  final t = _clamp01(value);
  return t * t * t * t * t * (7 + t * (-14 + t * (10 - 2.5 * t)));
}

/// `u - 4/3 u^3 + 6/5 u^5 - 4/7 u^7 + 1/9 u^9`, derivative `(1-u^2)^4`.
double hanabiSwingPrimitive(double u) {
  const coefficients = [1.0, -4.0 / 3, 6.0 / 5, -4.0 / 7, 1.0 / 9];
  final u2 = u * u;
  var power = u;
  var sum = 0.0;
  for (final coefficient in coefficients) {
    sum += coefficient * power;
    power *= u2;
  }
  return sum;
}

const double _swingHalf = 128.0 / 315.0;

/// `0.5 + (315/256) * swingPrimitive(2v-1)`; 0/0.5/1 are exact (H/timeline.ts:119-124).
double hanabiEaseSwing(double value) {
  if (value <= 0) return 0;
  if (value >= 1) return 1;
  return 0.5 + hanabiSwingPrimitive(2 * value - 1) / (2 * _swingHalf);
}

/// Asymmetric launch: rest at p=0, speed 2 at p=1, then linear (H/hanabiTransitions.ts:39-43).
double hanabiLaunch(double p) {
  if (p <= 0) return 0;
  if (p >= 1) return 1 + 2 * (p - 1);
  return p * p * p * (2 - p);
}

/// Generic CSS cubic-bezier timing helper (same 12-step solver as tempera).
double hanabiCubicBezier(
  double x1,
  double y1,
  double x2,
  double y2,
  double value,
) {
  final target = _clamp01(value);
  if (target == 0 || target == 1) return target;
  var low = 0.0;
  var high = 1.0;
  var parameter = target;
  for (var i = 0; i < 12; i += 1) {
    final x = _cubicCoordinate(x1, x2, parameter);
    if (x < target) {
      low = parameter;
    } else {
      high = parameter;
    }
    parameter = (low + high) / 2;
  }
  return _cubicCoordinate(y1, y2, parameter);
}

double _cubicCoordinate(double p1, double p2, double t) {
  final inverse = 1 - t;
  return 3 * inverse * inverse * t * p1 +
      3 * inverse * t * t * p2 +
      t * t * t;
}

// ---------------------------------------------------------------------------
// Deterministic 32-bit RNG (FNV-1a + mulberry32)
// ---------------------------------------------------------------------------

int _imul32(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

int _signed32(int value) {
  final unsigned = value & 0xFFFFFFFF;
  return unsigned >= 0x80000000 ? unsigned - 0x100000000 : unsigned;
}

/// FNV-1a 32-bit over UTF-16 code units (C/visualizerSeedHash.ts:6-14).
int hanabiRngSeed(String key) {
  var hash = 2166136261;
  for (var i = 0; i < key.length; i += 1) {
    hash ^= key.codeUnitAt(i);
    hash = _imul32(hash, 16777619);
  }
  return hash & 0xFFFFFFFF;
}

/// Advance a mulberry32 state by one step (state = (state + 0x6D2B79F5)|0).
int hanabiRngAdvance(int state) =>
    _signed32((state + 0x6D2B79F5) & 0xFFFFFFFF);

double _mulberryValueFromAdvanced(int state) {
  final unsigned = state & 0xFFFFFFFF;
  var t = _imul32(
    _signed32(state ^ (unsigned >>> 15)),
    _signed32(1 | state),
  );
  final tu = t & 0xFFFFFFFF;
  t = _signed32(
    t + _imul32(_signed32(t ^ (tu >>> 7)), _signed32(61 | t)),
  ) ^ t;
  return ((t & 0xFFFFFFFF) >>> 14) / 4294967296;
}

/// One mulberry32 step in [0,1) from [state] (the input state is advanced once).
double hanabiRngNext(int state) =>
    _mulberryValueFromAdvanced(hanabiRngAdvance(state));

/// Stateful wrapper around [hanabiRngNext] for the few algorithms that stream.
class HanabiRng {
  HanabiRng(int seed) : _state = _signed32(seed);

  int _state;
  int get state => _state;

  double next() {
    _state = hanabiRngAdvance(_state);
    return _mulberryValueFromAdvanced(_state);
  }
}

// ---------------------------------------------------------------------------
// Immutable data model (plan §2.1, lines 95-142)
// ---------------------------------------------------------------------------

enum HanabiShotKind { lead, body, tail, bridge }

enum HanabiTransitionKind { ascend, flash, bloom }

@immutable
class HanabiSlice {
  const HanabiSlice({
    required this.lineIndex,
    required this.startOffset,
    required this.endOffset,
  });

  final int lineIndex;
  final int startOffset;
  final int endOffset;

  @override
  bool operator ==(Object other) =>
      other is HanabiSlice &&
      other.lineIndex == lineIndex &&
      other.startOffset == startOffset &&
      other.endOffset == endOffset;

  @override
  int get hashCode => Object.hash(lineIndex, startOffset, endOffset);
}

@immutable
class HanabiShot {
  const HanabiShot({
    required this.id,
    required this.kind,
    required this.slices,
    required this.startTime,
    required this.endTime,
    required this.lyricEndTime,
    required this.isBridge,
    required this.preset,
    required this.typography,
    required this.block,
    required this.enter,
    required this.sing,
    required this.exit,
    required this.transitionIn,
    this.firstSung,
    this.lastSungEnd,
    this.cameraRise = 1.0,
    this.cameraPush = 0.015,
    this.cameraRoll = 0.02,
    this.cameraPunch = 0.5,
  });

  final int id;
  final HanabiShotKind kind;
  final List<HanabiSlice> slices;
  final double startTime;
  final double endTime;
  final double lyricEndTime;
  final bool isBridge;
  final String preset;
  final String typography;
  final String block;
  final String enter;
  final String sing;
  final String exit;
  final HanabiTransitionKind? transitionIn;

  // Optional H/scene.ts:139-143 sung range and camera profile, defaulted so
  // callers using only the plan's constructor still compile unchanged.
  final double? firstSung;
  final double? lastSungEnd;
  final double cameraRise;
  final double cameraPush;
  final double cameraRoll;
  final double cameraPunch;

  double get duration => math.max(endTime - startTime, 0.05);

  @override
  bool operator ==(Object other) =>
      other is HanabiShot &&
      other.id == id &&
      other.kind == kind &&
      _slicesEqual(other.slices, slices) &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.lyricEndTime == lyricEndTime &&
      other.isBridge == isBridge &&
      other.preset == preset &&
      other.typography == typography &&
      other.block == block &&
      other.enter == enter &&
      other.sing == sing &&
      other.exit == exit &&
      other.transitionIn == transitionIn &&
      other.firstSung == firstSung &&
      other.lastSungEnd == lastSungEnd;

  @override
  int get hashCode => Object.hash(
        id,
        kind,
        startTime,
        endTime,
        lyricEndTime,
        isBridge,
        preset,
        transitionIn,
      );
}

bool _slicesEqual(List<HanabiSlice> a, List<HanabiSlice> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i += 1) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

@immutable
class HanabiParagraph {
  const HanabiParagraph({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.lineIndices,
    required this.shots,
    required this.transitionOut,
  });

  final int id;
  final double startTime;
  final double endTime;
  final List<int> lineIndices;
  final List<HanabiShot> shots;
  final HanabiTransitionKind? transitionOut;

  @override
  bool operator ==(Object other) =>
      other is HanabiParagraph &&
      other.id == id &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      _intsEqual(other.lineIndices, lineIndices) &&
      other.transitionOut == transitionOut;

  @override
  int get hashCode =>
      Object.hash(id, startTime, endTime, transitionOut, lineIndices.length);
}

bool _intsEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i += 1) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

@immutable
class HanabiProgram {
  const HanabiProgram({
    required this.shots,
    required this.paragraphs,
    required this.chorusSpans,
  });

  final List<HanabiShot> shots;
  final List<HanabiParagraph> paragraphs;
  final List<({double start, double end})> chorusSpans;
}

@immutable
class HanabiShotTiming {
  const HanabiShotTiming({
    required this.launchAt,
    required this.enterAt,
    required this.punchAt,
    required this.riseInFrom,
    required this.riseInTo,
    required this.exitAt,
    required this.exitEnd,
    required this.driftPerSecond,
    required this.worldY,
    this.start = 0,
    this.end = 0,
    this.spin = 0,
    this.spinDrift = 0,
    this.rise = 1.0,
    this.exitDuration = 0.5,
  });

  final double launchAt;
  final double enterAt;
  final double punchAt;
  final double riseInFrom;
  final double riseInTo;
  final double exitAt;
  final double exitEnd;
  final double driftPerSecond;
  final double worldY;

  // Additional H/timeline.ts:186-199 fields, defaulted for API compatibility.
  final double start;
  final double end;
  final double spin;
  final double spinDrift;
  final double rise;
  final double exitDuration;
}

@immutable
class HanabiTransitionFrame {
  const HanabiTransitionFrame({
    required this.alpha,
    required this.scale,
    required this.blur,
    required this.y,
    required this.rotation,
  });

  final double alpha;
  final double scale;
  final double blur;
  final double y;
  final double rotation;

  @override
  bool operator ==(Object other) =>
      other is HanabiTransitionFrame &&
      other.alpha == alpha &&
      other.scale == scale &&
      other.blur == blur &&
      other.y == y &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(alpha, scale, blur, y, rotation);
}

// ---------------------------------------------------------------------------
// Line segmentation and splitLine (H/program.ts:101-261)
// ---------------------------------------------------------------------------

class _Segment {
  const _Segment(this.startOffset, this.endOffset, this.start, this.end);

  final int startOffset;
  final int endOffset;
  final double start;
  final double end;
}

class _Piece {
  const _Piece(this.slices, this.startTime, this.lyricEndTime);

  final List<HanabiSlice> slices;
  final double startTime;
  final double lyricEndTime;
}

bool _isVisibleRune(int rune) => String.fromCharCode(rune).trim().isNotEmpty;

int _visibleLength(String text) => text.runes.where(_isVisibleRune).length;

List<_Segment> _fallbackSegments(KaraokeLyricLine line) {
  final text = line.text;
  final length = text.length;
  if (length == 0) return const [];
  final start = line.startMs / 1000.0;
  final end = line.endMs / 1000.0;
  final spans = RegExp(r'\S+|\s+').allMatches(text).toList();
  if (spans.isEmpty) return [_Segment(0, length, start, end)];

  // A single CJK run has no whitespace separators. Fall back to one segment
  // per rune so long uninterrupted lyrics can still be split into shots.
  if (spans.length == 1 && text.runes.length > 1) {
    final runeSegments = <_Segment>[];
    var offset = 0;
    for (final rune in text.runes) {
      final runeEnd = offset + String.fromCharCode(rune).length;
      runeSegments.add(_Segment(
        offset,
        runeEnd,
        start + (end - start) * offset / length,
        start + (end - start) * runeEnd / length,
      ));
      offset = runeEnd;
    }
    if (runeSegments.isNotEmpty) return runeSegments;
  }

  final segments = <_Segment>[];
  for (final match in spans) {
    final pieceStart = match.start;
    final pieceEnd = match.end;
    final pieceStartSec = start + (end - start) * pieceStart / length;
    final pieceEndSec = start + (end - start) * pieceEnd / length;
    if (segments.isNotEmpty && !_isVisibleText(text.substring(pieceStart, pieceEnd))) {
      // Whitespace/punctuation-only span joins the previous word (P3.4).
      final last = segments.last;
      segments[segments.length - 1] =
          _Segment(last.startOffset, pieceEnd, last.start, pieceEndSec);
    } else {
      segments.add(_Segment(pieceStart, pieceEnd, pieceStartSec, pieceEndSec));
    }
  }
  return segments;
}

bool _isVisibleText(String text) => text.runes.any(_isVisibleRune);

/// Path A of H/program.ts:121-126: word timings located by indexOf; path B is
/// a whitespace/CJK heuristic fallback for lines without usable word timings.
List<_Segment> _segmentLine(KaraokeLyricLine line) {
  final text = line.text;
  var cursor = 0;
  final located = <_Segment>[];
  for (final word in line.words) {
    if (word.text.isEmpty) continue;
    final index = text.indexOf(word.text, cursor);
    if (index < 0) return _fallbackSegments(line);
    final end = index + word.text.length;
    located.add(_Segment(
      index,
      end,
      word.startMs / 1000.0,
      word.endMs / 1000.0,
    ));
    cursor = end;
  }
  if (located.isEmpty) return _fallbackSegments(line);
  return located;
}

List<_Piece> _splitLine({
  required int sourceIndex,
  required KaraokeLyricLine line,
  required List<_Segment> segments,
  required double renderEnd,
  required int maxChars,
  required double maxLineSeconds,
}) {
  final text = line.text;
  final start = line.startMs / 1000.0;
  final whole = [
    _Piece(
      [HanabiSlice(lineIndex: sourceIndex, startOffset: 0, endOffset: text.length)],
      start,
      renderEnd,
    ),
  ];
  if (segments.isEmpty) return whole;

  final count = _visibleLength(text);
  final duration = renderEnd - start;
  final effectiveChars = math.max(4, maxChars);
  final effectiveSeconds = math.max(1.0, maxLineSeconds);
  if (count <= effectiveChars && duration <= effectiveSeconds) return whole;

  const maxPieces = 3;
  final wanted = math.min(
    maxPieces,
    math.min(
      segments.length,
      math.max(
        2,
        math.max(count / effectiveChars, duration / effectiveSeconds).ceil(),
      ),
    ),
  );
  if (wanted < 2) return whole;

  final cuts = <int>[];
  var after = -1;
  for (var k = 1; k < wanted; k += 1) {
    final target = text.length * k / wanted;
    var best = -1;
    var bestDistance = double.infinity;
    final high = segments.length - 1 - (wanted - k);
    for (var j = after + 1; j <= high; j += 1) {
      final offset = segments[j + 1].startOffset;
      final distance = (offset - target).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = j;
      }
    }
    if (best < 0) return whole;
    cuts.add(best);
    after = best;
  }

  final bounds = [-1, ...cuts, segments.length - 1];
  final pieces = <_Piece>[];
  for (var k = 0; k < wanted; k += 1) {
    final first = segments[bounds[k] + 1];
    final last = segments[bounds[k + 1]];
    final isFirst = k == 0;
    final isLast = k == wanted - 1;
    pieces.add(_Piece(
      [
        HanabiSlice(
          lineIndex: sourceIndex,
          startOffset: isFirst ? 0 : first.startOffset,
          endOffset: isLast ? text.length : segments[bounds[k + 1] + 1].startOffset,
        ),
      ],
      isFirst ? start : first.start,
      isLast ? renderEnd : last.end,
    ));
  }
  return pieces;
}

// ---------------------------------------------------------------------------
// Program compilation (H/hanabiProgram.ts:106-221)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 成套预设选角（蓝本 program.ts `castShot` + catalog.ts）。
//
// 旧实现把 preset/typography/block/enter/sing/exit 各自独立随机抽；蓝本是
// 一镜只抽一种成套预设（50 种），全部属性从该种里取。`_castShot` 只返回
// profile kind，`_makeShot` 再从 `hanabiProfileOf(kind)` 填全部字段。
// 过滤顺序与蓝本一致：间奏 → 桥接族；段落 mood；避开最近 6 个；避开上一族。
// 段落 kind 目前用副歌近似（见 `_paragraphIsChorusLike`）：副歌段按
// chorus（loud/neutral），其余按 verse（neutral/quiet）；蓝本完整的
// `classifyParagraph`（breath/lift/outro/break）尚未移植。
// ---------------------------------------------------------------------------

const _bridgeTail = 0.6;
const _bridgeSplit = 10.0;
const _bridgeShot = 7.0;
const _recentLimit = 6;

/// 副歌近似：与文末 chorusSpans 同一判定（♪/chorus/副歌，或 ≥4 行且 ≥10s）。
bool _paragraphIsChorusLike(
  List<KaraokeLyricLine> lines,
  List<int> lineIndices,
  double startTime,
  double endTime,
) {
  final text = lineIndices.map((index) => lines[index].text).join(' ');
  return text.contains('♪') ||
      text.toLowerCase().contains('chorus') ||
      text.contains('副歌') ||
      (lineIndices.length >= 4 && endTime - startTime >= 10);
}

class _Structure {
  const _Structure(this.index, this.start, this.end, this.renderEnd);

  final int index;
  final double start;
  final double end;
  final double renderEnd;
}

/// Median-based paragraph gap threshold (C/paragraphStructure.ts:48-72).
double _paragraphGapThreshold(List<_Structure> structures) {
  final gaps = <double>[];
  for (var i = 1; i < structures.length; i += 1) {
    final gap = structures[i].start -
        math.min(structures[i - 1].renderEnd, structures[i].start);
    if (gap > 0) gaps.add(gap);
  }
  if (gaps.isEmpty) return 2.5;
  gaps.sort();
  final median = gaps.length.isOdd
      ? gaps[gaps.length ~/ 2]
      : (gaps[gaps.length ~/ 2 - 1] + gaps[gaps.length ~/ 2]) / 2;
  return (median * 2.5).clamp(1.25, 3.5).toDouble();
}

List<List<_Structure>> _draftParagraphs(List<_Structure> structures) {
  if (structures.isEmpty) return const [];
  final threshold = _paragraphGapThreshold(structures);
  final drafts = <List<_Structure>>[];
  var current = <_Structure>[structures.first];

  for (var i = 1; i < structures.length; i += 1) {
    final previous = current.last;
    final item = structures[i];
    final gap = item.start - math.min(previous.renderEnd, item.start);
    final span = item.end - current.first.start;
    if (gap >= threshold || current.length > 6 || (current.length > 1 && span > 18)) {
      drafts.add(List<_Structure>.unmodifiable(current));
      current = [item];
    } else {
      current.add(item);
    }
  }
  drafts.add(List<_Structure>.unmodifiable(current));
  return drafts;
}

HanabiTransitionKind _chooseTransition(
  int seed,
  int paragraphIndex,
  HanabiTransitionKind? previous,
) {
  final key = '$seed:$paragraphIndex:hanabi-transition';
  var hash = 0;
  for (var i = 0; i < key.length; i += 1) {
    hash = _signed32(hash * 31 + key.codeUnitAt(i));
  }
  final roll = (hash < 0 ? -hash : hash) & 0xFFFFFFFF;
  if (previous != HanabiTransitionKind.ascend && roll % 2 == 0) {
    return HanabiTransitionKind.ascend;
  }
  final choices = [HanabiTransitionKind.flash, HanabiTransitionKind.bloom];
  return choices[(roll >> 1) % choices.length];
}

/// 一镜只抽一种成套预设，返回 profile kind（蓝本 program.ts `castShot`）。
/// 过滤窄化时若候选为空则保留上一轮（蓝本 `narrow` 的语义），因此
/// `candidates` 恒非空。
String _castShot({
  required int seed,
  required int paragraphIndex,
  required int shotIndex,
  required bool isBridge,
  required bool isChorusLike,
  required List<String> recent,
  required String? lastFamily,
}) {
  final rng = HanabiRng(
    hanabiRngSeed('$seed:$paragraphIndex:$shotIndex:hanabi-cast'),
  );
  var candidates = kHanabiProfileKinds;
  void narrow(bool Function(String kind) keep) {
    final next = candidates.where(keep).toList();
    if (next.isNotEmpty) candidates = next;
  }

  if (isBridge) {
    narrow((kind) => kHanabiBridgeFamilies.contains(hanabiProfileOf(kind).family));
  }
  final moods = kHanabiMoodsByParagraphKind[isChorusLike ? 'chorus' : 'verse'];
  if (moods != null) {
    narrow((kind) => moods.contains(hanabiProfileOf(kind).mood));
  }
  narrow((kind) => !recent.contains(kind));
  if (lastFamily != null) {
    narrow((kind) => hanabiProfileOf(kind).family != lastFamily);
  }
  return candidates[(rng.next() * candidates.length).floor()];
}

List<HanabiShot> _splitLongBridges(List<HanabiShot> shots) {
  final result = <HanabiShot>[];
  for (final shot in shots) {
    final length = shot.endTime - shot.startTime;
    if (!shot.isBridge || length <= _bridgeSplit) {
      result.add(shot);
      continue;
    }
    final count = math.max(2, (length / _bridgeShot).round());
    for (var i = 0; i < count; i += 1) {
      final start = shot.startTime + length * i / count;
      final end = i == count - 1 ? shot.endTime : shot.startTime + length * (i + 1) / count;
      result.add(HanabiShot(
        id: shot.id,
        kind: HanabiShotKind.bridge,
        slices: const [],
        startTime: start,
        endTime: end,
        lyricEndTime: end,
        isBridge: true,
        preset: shot.preset,
        typography: shot.typography,
        block: shot.block,
        enter: shot.enter,
        sing: shot.sing,
        exit: shot.exit,
        transitionIn: shot.transitionIn,
        cameraRise: shot.cameraRise,
        cameraPush: shot.cameraPush,
        cameraRoll: shot.cameraRoll,
        cameraPunch: shot.cameraPunch,
      ));
    }
  }
  return result;
}

/// Compile lyrics into paragraphs and contiguous shots.
///
/// Deterministic for a fixed (lines, seed, tuning) tuple. Shot boundaries are
/// contiguous by construction: shot[i].endTime == shot[i+1].startTime.
HanabiProgram compileHanabiProgram(
  List<KaraokeLyricLine> lines, {
  required int seed,
  double bridgeGapSec = 3,
  int maxChars = 18,
  double maxLineSeconds = 6,
}) {
  if (lines.isEmpty) {
    return const HanabiProgram(shots: [], paragraphs: [], chorusSpans: []);
  }

  final structures = <_Structure>[];
  for (var i = 0; i < lines.length; i += 1) {
    final line = lines[i];
    final start = line.startMs / 1000.0;
    final rawEnd = line.endMs / 1000.0;
    final nextStart = i + 1 < lines.length ? lines[i + 1].startMs / 1000.0 : null;
    final renderEnd = math.max(
      start,
      math.min(rawEnd, nextStart ?? double.infinity),
    );
    structures.add(_Structure(i, start, renderEnd, renderEnd));
  }
  final programEnd = structures.last.renderEnd;
  final drafts = _draftParagraphs(structures);

  final transitions = <HanabiTransitionKind?>[];
  HanabiTransitionKind? previousTransition;
  for (var p = 0; p < drafts.length; p += 1) {
    final kind = p == 0
        ? null
        : _chooseTransition(seed, p - 1, previousTransition);
    transitions.add(kind);
    previousTransition = kind;
  }

  final paragraphs = <HanabiParagraph>[];
  final recent = <String>[];
  var lastFamily = '';
  var nextId = 0;

  for (var p = 0; p < drafts.length; p += 1) {
    final draft = drafts[p];
    final paragraphStart = draft.first.start;
    final paragraphEnd = p + 1 < drafts.length ? drafts[p + 1].first.start : programEnd;
    final paragraphLineIndices =
        draft.map((structure) => structure.index).toList();
    // 段落 mood 的副歌近似（与文末 chorusSpans 同一判定），供 _castShot 过滤。
    final isChorusLike = _paragraphIsChorusLike(
      lines,
      paragraphLineIndices,
      paragraphStart,
      paragraphEnd,
    );

    final pieces = <_Piece>[];
    for (final structure in draft) {
      final line = lines[structure.index];
      final segments = _segmentLine(line);
      pieces.addAll(_splitLine(
        sourceIndex: structure.index,
        line: line,
        segments: segments,
        renderEnd: structure.renderEnd,
        maxChars: maxChars,
        maxLineSeconds: maxLineSeconds,
      ));
    }

    var shots = <HanabiShot>[];
    var cursor = pieces.isEmpty
        ? paragraphStart
        : math.min(paragraphStart, pieces.first.startTime);

    for (var i = 0; i < pieces.length; i += 1) {
      final piece = pieces[i];
      final start = cursor;
      final nextStart = math.max(
        i + 1 < pieces.length ? pieces[i + 1].startTime : paragraphEnd,
        start + 0.05,
      );
      final lyricEnd = piece.lyricEndTime;

      if (i < pieces.length - 1 && nextStart - lyricEnd >= bridgeGapSec) {
        final lyricShotEnd = math.max(start + 0.05, lyricEnd + _bridgeTail);
        shots.add(_makeShot(
          id: nextId++,
          kind: nextId == 1 ? HanabiShotKind.lead : HanabiShotKind.body,
          slices: piece.slices,
          start: start,
          end: lyricShotEnd,
          lyricEnd: lyricEnd,
          isBridge: false,
          seed: seed,
          paragraphIndex: p,
          shotIndex: i,
          isChorusLike: isChorusLike,
          recent: recent,
          lastFamily: lastFamily,
          transitionIn: transitions[p],
          firstSung: piece.startTime,
          lastSungEnd: lyricEnd,
          onCast: (preset) {
            recent.add(preset);
            if (recent.length > _recentLimit) recent.removeAt(0);
            lastFamily = hanabiProfileOf(preset).family;
          },
        ));
        shots.add(_makeShot(
          id: nextId++,
          kind: HanabiShotKind.bridge,
          slices: const [],
          start: lyricShotEnd,
          end: nextStart,
          lyricEnd: nextStart,
          isBridge: true,
          seed: seed,
          paragraphIndex: p,
          shotIndex: i + 1000,
          isChorusLike: isChorusLike,
          recent: recent,
          lastFamily: lastFamily,
          transitionIn: transitions[p],
          onCast: (preset) {
            recent.add(preset);
            if (recent.length > _recentLimit) recent.removeAt(0);
            lastFamily = hanabiProfileOf(preset).family;
          },
        ));
      } else {
        final end = i == pieces.length - 1 ? paragraphEnd : nextStart;
        shots.add(_makeShot(
          id: nextId++,
          kind: nextId == 1 ? HanabiShotKind.lead : HanabiShotKind.body,
          slices: piece.slices,
          start: start,
          end: end,
          lyricEnd: math.min(lyricEnd, end),
          isBridge: false,
          seed: seed,
          paragraphIndex: p,
          shotIndex: i,
          isChorusLike: isChorusLike,
          recent: recent,
          lastFamily: lastFamily,
          transitionIn: transitions[p],
          firstSung: piece.startTime,
          lastSungEnd: lyricEnd,
          onCast: (preset) {
            recent.add(preset);
            if (recent.length > _recentLimit) recent.removeAt(0);
            lastFamily = hanabiProfileOf(preset).family;
          },
        ));
      }
      cursor = shots.last.endTime;
    }

    if (pieces.isEmpty && paragraphEnd > paragraphStart) {
      shots.add(_makeShot(
        id: nextId++,
        kind: HanabiShotKind.bridge,
        slices: const [],
        start: paragraphStart,
        end: paragraphEnd,
        lyricEnd: paragraphEnd,
        isBridge: true,
        seed: seed,
        paragraphIndex: p,
        shotIndex: 0,
        isChorusLike: isChorusLike,
        recent: recent,
        lastFamily: lastFamily,
        transitionIn: transitions[p],
        onCast: (preset) {
          recent.add(preset);
          if (recent.length > _recentLimit) recent.removeAt(0);
          lastFamily = hanabiProfileOf(preset).family;
        },
      ));
    }

    shots = _splitLongBridges(shots);
    paragraphs.add(HanabiParagraph(
      id: p,
      startTime: paragraphStart,
      endTime: paragraphEnd,
      lineIndices: draft.map((structure) => structure.index).toList(),
      shots: List<HanabiShot>.unmodifiable(shots),
      transitionOut: p < drafts.length - 1 ? transitions[p + 1] : null,
    ));
  }

  // closeTail: a long silence after the last lyric gets its own bridge shot.
  if (paragraphs.isNotEmpty) {
    final last = paragraphs.last;
    final tail = List<HanabiShot>.of(last.shots);
    if (tail.isNotEmpty &&
        !tail.last.isBridge &&
        programEnd - tail.last.lyricEndTime >= bridgeGapSec) {
      final previous = tail.last;
      tail[tail.length - 1] = HanabiShot(
        id: previous.id,
        kind: previous.kind,
        slices: previous.slices,
        startTime: previous.startTime,
        endTime: math.max(
          previous.startTime + 0.05,
          previous.lyricEndTime + _bridgeTail,
        ),
        lyricEndTime: previous.lyricEndTime,
        isBridge: false,
        preset: previous.preset,
        typography: previous.typography,
        block: previous.block,
        enter: previous.enter,
        sing: previous.sing,
        exit: previous.exit,
        transitionIn: previous.transitionIn,
        firstSung: previous.firstSung,
        lastSungEnd: previous.lastSungEnd,
        cameraRise: previous.cameraRise,
        cameraPush: previous.cameraPush,
        cameraRoll: previous.cameraRoll,
        cameraPunch: previous.cameraPunch,
      );
      final tailStart = tail.last.endTime;
      final preset = _castShot(
        seed: seed,
        paragraphIndex: paragraphs.length - 1,
        shotIndex: tail.length + 2000,
        isBridge: true,
        isChorusLike: _paragraphIsChorusLike(
          lines,
          last.lineIndices,
          last.startTime,
          last.endTime,
        ),
        recent: recent,
        lastFamily: lastFamily,
      );
      final tailProfile = hanabiProfileOf(preset);
      tail.add(HanabiShot(
        id: nextId++,
        kind: HanabiShotKind.bridge,
        slices: const [],
        startTime: tailStart,
        endTime: programEnd,
        lyricEndTime: programEnd,
        isBridge: true,
        preset: preset,
        typography: tailProfile.layout,
        block: tailProfile.block,
        enter: tailProfile.enter,
        sing: tailProfile.sing,
        exit: tailProfile.exit,
        transitionIn: null,
        cameraRise: tailProfile.cameraRise,
        cameraPush: tailProfile.cameraPush,
        cameraRoll: tailProfile.cameraRoll,
        cameraPunch: tailProfile.cameraPunch,
      ));
      paragraphs[paragraphs.length - 1] = HanabiParagraph(
        id: last.id,
        startTime: last.startTime,
        endTime: last.endTime,
        lineIndices: last.lineIndices,
        shots: List<HanabiShot>.unmodifiable(tail),
        transitionOut: last.transitionOut,
      );
    }
  }

  final allShots = <HanabiShot>[
    for (final paragraph in paragraphs) ...paragraph.shots,
  ];

  // lead on the very first shot, tail on the last non-bridge shot.
  final firstIndex = allShots.indexWhere((shot) => !shot.isBridge);
  if (firstIndex >= 0) {
    final shot = allShots[firstIndex];
    allShots[firstIndex] = _copyShot(shot, kind: HanabiShotKind.lead);
  }
  for (var i = allShots.length - 1; i >= 0; i -= 1) {
    if (allShots[i].isBridge) continue;
    final shot = allShots[i];
    allShots[i] = _copyShot(shot, kind: HanabiShotKind.tail);
    break;
  }
  // Keep each paragraph's shot objects in sync with the global kind fixes.
  var shotCursor = 0;
  for (var p = 0; p < paragraphs.length; p += 1) {
    final paragraph = paragraphs[p];
    final updated = <HanabiShot>[];
    for (var i = 0; i < paragraph.shots.length; i += 1) {
      updated.add(allShots[shotCursor++]);
    }
    paragraphs[p] = HanabiParagraph(
      id: paragraph.id,
      startTime: paragraph.startTime,
      endTime: paragraph.endTime,
      lineIndices: paragraph.lineIndices,
      shots: List<HanabiShot>.unmodifiable(updated),
      transitionOut: paragraph.transitionOut,
    );
  }

  final chorusSpans = <({double start, double end})>[];
  for (final paragraph in paragraphs) {
    if (_paragraphIsChorusLike(
      lines,
      paragraph.lineIndices,
      paragraph.startTime,
      paragraph.endTime,
    )) {
      chorusSpans.add((start: paragraph.startTime, end: paragraph.endTime));
    }
  }

  return HanabiProgram(
    shots: List<HanabiShot>.unmodifiable(allShots),
    paragraphs: List<HanabiParagraph>.unmodifiable(paragraphs),
    chorusSpans: List<({double start, double end})>.unmodifiable(chorusSpans),
  );
}

HanabiShot _makeShot({
  required int id,
  required HanabiShotKind kind,
  required List<HanabiSlice> slices,
  required double start,
  required double end,
  required double lyricEnd,
  required bool isBridge,
  required int seed,
  required int paragraphIndex,
  required int shotIndex,
  required bool isChorusLike,
  required List<String> recent,
  required String? lastFamily,
  required HanabiTransitionKind? transitionIn,
  required void Function(String preset) onCast,
  double? firstSung,
  double? lastSungEnd,
}) {
  final preset = _castShot(
    seed: seed,
    paragraphIndex: paragraphIndex,
    shotIndex: shotIndex,
    isBridge: isBridge,
    isChorusLike: isChorusLike,
    recent: recent,
    lastFamily: lastFamily,
  );
  onCast(preset);
  final profile = hanabiProfileOf(preset);
  return HanabiShot(
    id: id,
    kind: kind,
    slices: slices,
    startTime: start,
    endTime: math.max(start + 0.05, end),
    lyricEndTime: math.min(lyricEnd, math.max(start + 0.05, end)),
    isBridge: isBridge,
    preset: preset,
    typography: profile.layout,
    block: profile.block,
    enter: profile.enter,
    sing: profile.sing,
    exit: profile.exit,
    transitionIn: transitionIn,
    firstSung: firstSung,
    lastSungEnd: lastSungEnd,
    cameraRise: profile.cameraRise,
    cameraPush: profile.cameraPush,
    cameraRoll: profile.cameraRoll,
    cameraPunch: profile.cameraPunch,
  );
}

HanabiShot _copyShot(
  HanabiShot shot, {
  HanabiShotKind? kind,
  HanabiTransitionKind? transitionIn,
}) {
  return HanabiShot(
    id: shot.id,
    kind: kind ?? shot.kind,
    slices: shot.slices,
    startTime: shot.startTime,
    endTime: shot.endTime,
    lyricEndTime: shot.lyricEndTime,
    isBridge: shot.isBridge,
    preset: shot.preset,
    typography: shot.typography,
    block: shot.block,
    enter: shot.enter,
    sing: shot.sing,
    exit: shot.exit,
    transitionIn: transitionIn ?? shot.transitionIn,
    firstSung: shot.firstSung,
    lastSungEnd: shot.lastSungEnd,
    cameraRise: shot.cameraRise,
    cameraPush: shot.cameraPush,
    cameraRoll: shot.cameraRoll,
    cameraPunch: shot.cameraPunch,
  );
}

// ---------------------------------------------------------------------------
// buildTimeline (H/timeline.ts:155-243)
// ---------------------------------------------------------------------------

const _riseBefore = 0.6;
const _riseAfter = 0.6;
const _launchDuration = 0.45;
const _enterLead = 0.4;
const _driftPerSecond = 0.03;
const _driftMax = 0.15;

/// Per-shot launch/enter/rise/exit schedule, in seconds.
///
/// Mirrors H/timeline.ts:172-222: `enterAt = min(boundary, sung) - 0.4`,
/// `launchAt = enterAt - 0.45`, rise window `boundary +/- 0.6`, and the
/// double-clamped exit window. [riseSpeed] scales both world height and drift;
/// [spinAmount] drives the discrete planSpin angles/drifts.
List<HanabiShotTiming> buildHanabiTimings(
  List<HanabiShot> shots, {
  required double height,
  required double riseSpeed,
  required double spinAmount,
}) {
  if (shots.isEmpty) return const [];

  final count = shots.length;
  final durations = [for (final shot in shots) math.max(shot.endTime - shot.startTime, 0.05)];
  final before = List<double>.filled(count, 0);
  final after = List<double>.filled(count, 0);
  for (var i = 1; i < count; i += 1) {
    before[i] = math.min(_riseBefore, 0.45 * durations[i - 1]);
    after[i] = math.min(_riseAfter, 0.35 * durations[i]);
  }

  // planSpin (H/timeline.ts:132-153), stream keyed independently of casting.
  final angles = List<double>.filled(count, 0);
  final drifts = List<double>.filled(count, 0);
  var direction = 1;
  final rng = HanabiRng(0x5EED5EED);
  for (var i = 0; i < count; i += 1) {
    if (i > 0) {
      final last = i == count - 1;
      final roll = rng.next();
      final reversed = direction != 1;
      if (reversed ? (last || roll < 0.5) : (!last && roll < 0.2)) {
        direction = -direction;
      }
    }
    drifts[i] = direction *
        spinAmount *
        math.min(0.2, 0.85 / math.max(durations[i], 0.5));
    if (i > 0) {
      final swing = direction * spinAmount * (0.6 + 0.8 * rng.next());
      angles[i] = angles[i - 1] +
          (drifts[i - 1] * durations[i - 1] + drifts[i] * durations[i]) / 2 +
          swing;
    }
  }

  final timings = <HanabiShotTiming>[];
  var worldY = 0.0;
  for (var i = 0; i < count; i += 1) {
    final shot = shots[i];
    final boundary = shot.startTime;
    final sung = shot.isBridge
        ? boundary
        : (shot.firstSung ?? boundary);
    var enterAt = shot.isBridge
        ? boundary
        : math.min(boundary, sung) - _enterLead;
    if (i > 0) {
      enterAt = math.max(
        enterAt,
        math.max(boundary - before[i], timings[i - 1].enterAt + 0.1),
      );
      worldY -= hanabiClamp(shot.cameraRise, 0, 1.2) * riseSpeed * height;
    }
    final riseFrom = i == 0 ? boundary - _riseBefore : boundary - before[i];
    final riseTo = i == 0 ? boundary + 0.35 * durations[i] : boundary + after[i];
    final drift = riseSpeed *
        height *
        math.min(_driftPerSecond, _driftMax / durations[i]);

    final sungEnd = shot.lastSungEnd ?? shot.endTime;
    double exitAt;
    double exitDuration;
    if (i < count - 1) {
      final nextBoundary = shots[i + 1].startTime;
      exitAt = hanabiClamp(
        sungEnd,
        nextBoundary - before[i + 1],
        nextBoundary - 0.15,
      );
      exitDuration = hanabiClamp(
        nextBoundary + after[i + 1] - exitAt,
        0.35,
        0.9,
      );
    } else {
      exitAt = shot.endTime - 0.2;
      exitDuration = 0.5;
    }
    exitAt = math.max(exitAt, enterAt + 0.3);

    timings.add(HanabiShotTiming(
      launchAt: enterAt - _launchDuration,
      enterAt: enterAt,
      punchAt: enterAt + 0.08,
      riseInFrom: riseFrom,
      riseInTo: riseTo,
      exitAt: exitAt,
      exitEnd: exitAt + exitDuration,
      driftPerSecond: drift,
      worldY: worldY,
      start: boundary,
      end: shot.endTime,
      spin: angles[i],
      spinDrift: drifts[i],
      rise: shot.cameraRise,
      exitDuration: exitDuration,
    ));
  }
  return List<HanabiShotTiming>.unmodifiable(timings);
}

/// Last shot whose start is <= [tSec], or the first shot before t=start.
HanabiShot? hanabiShotAt(List<HanabiShot> shots, double tSec) {
  if (shots.isEmpty) return null;
  var found = 0;
  for (var i = 0; i < shots.length; i += 1) {
    if (shots[i].startTime <= tSec) found = i;
  }
  return shots[found];
}

/// Cross-fade pair inside a shot's rise window (H/timeline.ts:234-243).
List<({HanabiShot shot, double weight})> hanabiBlendedShots(
  List<HanabiShot> shots,
  double tSec,
) {
  if (shots.isEmpty) return const [];
  final timings = buildHanabiTimings(
    shots,
    height: 1,
    riseSpeed: 0,
    spinAmount: 0,
  );
  for (var i = 1; i < shots.length; i += 1) {
    final from = timings[i].riseInFrom;
    final to = timings[i].riseInTo;
    if (tSec >= from && tSec <= to) {
      final k = hanabiEaseSwing((tSec - from) / math.max(to - from, 1e-3));
      return [
        (shot: shots[i - 1], weight: 1 - k),
        (shot: shots[i], weight: k),
      ];
    }
  }
  return [(shot: hanabiShotAt(shots, tSec)!, weight: 1.0)];
}

/// Three-state transition frame, coefficients from H/hanabiTransitions.ts:48-69.
///
/// [isEnter] selects the phase; [p] is that phase's progress (exit progress may
/// exceed 1, enter progress is clamped). The plan's `p>0.5 is enter` comment is
/// honoured by callers passing an explicit [isEnter].
HanabiTransitionFrame hanabiTransitionFrame({
  required HanabiTransitionKind kind,
  required double p,
  required bool isEnter,
}) {
  switch (kind) {
    case HanabiTransitionKind.ascend:
      if (isEnter) {
        final k = hanabiLaunch(1 - _clamp01(p));
        return HanabiTransitionFrame(
          alpha: 1 - 0.7 * k,
          scale: 1,
          blur: 10 * k,
          y: -0.26 * k,
          rotation: -0.5 * k,
        );
      }
      final e = hanabiLaunch(p);
      return HanabiTransitionFrame(
        alpha: 1 - 0.7 * hanabiEaseSeptic((p - 0.5) / 0.5),
        scale: 1,
        blur: 10 * math.min(e, 1),
        y: 0.32 * e,
        rotation: 0.55 * e,
      );

    case HanabiTransitionKind.flash:
      final near = isEnter
          ? 1 - hanabiEaseSeptic(p)
          : hanabiEaseSeptic(p);
      final near2 = near * near;
      return HanabiTransitionFrame(
        alpha: 1 - 0.55 * near2,
        scale: 1 + 0.05 * near,
        blur: 9 * near2,
        y: 0,
        rotation: (isEnter ? -0.12 : 0.12) * near,
      );

    case HanabiTransitionKind.bloom:
      if (isEnter) {
        final k = 1 - hanabiEaseSeptic(p);
        return HanabiTransitionFrame(
          alpha: 1 - k,
          scale: 1 - 0.08 * k,
          blur: 4 * k,
          y: 0,
          rotation: -0.25 * k,
        );
      }
      final e = hanabiEaseSeptic(p);
      return HanabiTransitionFrame(
        alpha: 1 - e,
        scale: 1 + 0.18 * e,
        blur: 5 * e,
        y: 0,
        rotation: 0.3 * e,
      );
  }
}

/// Shot camera at [tSec]: push/roll plus the punch shock (H/timeline.ts:281-306).
///
/// [offset] is a viewport fraction (x/y), matching tempera's camera convention.
({double scale, double rotation, Offset offset}) hanabiShotCamera({
  required HanabiShotTiming timing,
  required double tSec,
  required int shotIndex,
  required double motion,
  required double punch,
}) {
  final duration = math.max(timing.end - timing.start, 0.05);
  var scale = 1 + 0.015 * hanabiSmooth((tSec - timing.start) / duration);
  final rotation =
      0.02 * motion * math.sin((tSec - timing.start) * 0.9 + shotIndex * 1.3);

  var dx = 0.0;
  var dy = 0.0;
  final age = tSec - timing.punchAt;
  if (age >= 0 && age <= 0.9 && punch > 0) {
    final amplitude = punch *
        motion *
        math.exp(-age / 0.16) *
        hanabiSmooth(age / 0.05);
    dx = amplitude * 0.012 * math.sin(age * 70 + shotIndex);
    dy = amplitude * 0.016 * math.cos(age * 55 + shotIndex * 2);
    scale *= 1 + amplitude * 0.03;
  }
  return (scale: scale, rotation: rotation, offset: Offset(dx, dy));
}

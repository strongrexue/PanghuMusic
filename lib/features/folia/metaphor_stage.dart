import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_syllable_timing.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';

/// Metaphor is a two-pass WebGL effect in the research build. Flutter has no
/// MRT, so the field (R=ink, G=tone, B=accent) and keyword tint are rendered to
/// two ordinary offscreen images and combined by metaphor_develop.frag.
FoliaStageStyle metaphorStageStyle() => FoliaStageStyle(
      id: 'metaphor',
      label: '隐喻',
      builder: (context, stage) => MetaphorStageWidget(stage: stage),
    );

class MetaphorStageWidget extends StatefulWidget {
  const MetaphorStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<MetaphorStageWidget> createState() => _MetaphorStageWidgetState();
}

const double metaphorGlyphEm = 72;
const double metaphorGlyphPad = 28;
const double metaphorGlyphCell = 128;
const double metaphorWorldPerCell = metaphorGlyphCell / metaphorGlyphEm;
const double metaphorTightRadius = 1;
const double metaphorWideRadius = 6;
const double metaphorWideGain = 1.5;
const double metaphorLineHeight = 1.14;
const double metaphorFov = 30 * math.pi / 180;
const double metaphorDotSize = 7;

int _s32(int value) => value < 0x80000000 ? value : value - 0x100000000;
int _imul32(int a, int b) => _s32((a * b) & 0xffffffff);

int metaphorHashSeed(String text) {
  var hash = 2166136261;
  for (final code in text.codeUnits) {
    hash = _imul32(hash ^ code, 16777619);
  }
  return hash >>> 0;
}

int metaphorMixSeed(int seed, int salt) =>
    _imul32((seed.toInt() ^ salt) >>> 0, 2654435761) >>> 0;

class MetaphorRng {
  MetaphorRng(int seed) : _state = seed >>> 0;

  int _state;

  double next() {
    _state = (_state + 0x6d2b79f5) & 0xffffffff;
    var t = _imul32(_state ^ (_state >>> 15), _state | 1);
    t = (t + _imul32(t ^ (t >>> 7), t | 61)) & 0xffffffff;
    t = _s32(t ^ t);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296.0;
  }

  double range(double min, double max) => min + next() * (max - min);
  double sign() => next() < 0.5 ? -1 : 1;
}

double _clamp01(double value) => value.clamp(0.0, 1.0);
double _mix(double a, double b, double t) => a + (b - a) * t;

double _channel(Color color, int shift) =>
    ((color.toARGB32() >> shift) & 0xff) / 255.0;

double metaphorLuma(Color color) =>
    _channel(color, 16) * 0.2126 +
    _channel(color, 8) * 0.7152 +
    _channel(color, 0) * 0.0722;

Color _mixColor(Color a, Color b, double t) => Color.lerp(a, b, t)!;

double _colorDistance(Color a, Color b) {
  final dr = _channel(a, 16) - _channel(b, 16);
  final dg = _channel(a, 8) - _channel(b, 8);
  final db = _channel(a, 0) - _channel(b, 0);
  return math.sqrt(dr * dr + dg * dg + db * db);
}

Color _awayFromPaper(Color color, Color paper, Color ink, double minimum) {
  var out = color;
  for (var amount = 0.2; amount <= 0.7001; amount += 0.1) {
    if (_colorDistance(out, paper) >= minimum) break;
    out = _mixColor(color, ink, amount);
  }
  return out;
}

class MetaphorPalette {
  const MetaphorPalette({
    required this.paper,
    required this.ink,
    required this.accent,
    required this.tone,
  });

  final Color paper;
  final Color ink;
  final Color accent;
  final Color tone;
}

MetaphorPalette resolveMetaphorPalette(FoliaTheme theme, {bool flip = false}) {
  var paper = theme.background;
  var ink = theme.primary;
  if ((metaphorLuma(ink) - metaphorLuma(paper)).abs() < 0.18) {
    ink = metaphorLuma(paper) > 0.5
        ? const Color(0xFF141416)
        : const Color(0xFFF2F0E6);
  }
  if (flip) {
    final oldPaper = paper;
    paper = ink;
    ink = oldPaper;
  }
  final tone = _awayFromPaper(theme.secondaryColor, paper, ink, 0.22);
  var accent = _awayFromPaper(theme.accent, paper, ink, 0.25);
  if (_colorDistance(accent, ink) < 0.25) {
    accent = _mixColor(paper, ink, 0.42);
  }
  return MetaphorPalette(paper: paper, ink: ink, accent: accent, tone: tone);
}

enum MetaphorShotKind {
  wide,
  close,
  follow,
  macro,
  dutch,
  voidShot,
  pullback,
  pushin,
}

enum MetaphorTransition { cut, flood, smash }

enum MetaphorComposition { block, stair, hero, column, scatter, justify }

const _screenAngles = <double>[0.26, 0.52, 0.79, 1.31];
const _firstShotWeights = <MetaphorShotKind, double>{
  MetaphorShotKind.wide: 3,
  MetaphorShotKind.close: 2,
  MetaphorShotKind.dutch: 1.5,
  MetaphorShotKind.voidShot: 0.8,
  MetaphorShotKind.follow: 1.5,
};
const _middleShotWeights = <MetaphorShotKind, double>{
  MetaphorShotKind.close: 3,
  MetaphorShotKind.follow: 2,
  MetaphorShotKind.macro: 2,
  MetaphorShotKind.dutch: 1.5,
  MetaphorShotKind.wide: 1,
  MetaphorShotKind.voidShot: 0.6,
};
const _interludeShotWeights = <MetaphorShotKind, double>{
  MetaphorShotKind.voidShot: 3,
  MetaphorShotKind.macro: 2,
  MetaphorShotKind.pullback: 1.5,
  MetaphorShotKind.wide: 1.5,
  MetaphorShotKind.dutch: 1,
};

class MetaphorShot {
  const MetaphorShot({
    required this.start,
    required this.end,
    required this.kind,
    required this.roll,
    required this.offsetX,
    required this.offsetY,
    required this.invert,
    required this.screenAngle,
    required this.seed,
  });

  final double start;
  final double end;
  final MetaphorShotKind kind;
  final double roll;
  final double offsetX;
  final double offsetY;
  final bool invert;
  final double screenAngle;
  final double seed;
}

class MetaphorCue {
  const MetaphorCue({
    required this.lineIndex,
    required this.start,
    required this.end,
    required this.singStart,
    required this.singEnd,
    required this.composition,
    required this.shots,
    required this.transition,
    required this.chorus,
    required this.text,
    required this.loop,
  });

  final int lineIndex;
  final double start;
  final double end;
  final double singStart;
  final double singEnd;
  final MetaphorComposition composition;
  final List<MetaphorShot> shots;
  final MetaphorTransition transition;
  final bool chorus;
  final String text;
  final double loop;
}

class MetaphorProgram {
  const MetaphorProgram({required this.cues, required this.seed});

  final List<MetaphorCue> cues;
  final int seed;
}

MetaphorShotKind _pickShot(
  MetaphorRng rng,
  Map<MetaphorShotKind, double> weights, {
  MetaphorShotKind? avoid,
}) {
  final entries = weights.entries
      .where((entry) => entry.value > 0 && entry.key != avoid)
      .toList();
  if (entries.isEmpty) entries.addAll(weights.entries.where((entry) => entry.value > 0));
  var total = 0.0;
  for (final entry in entries) {
    total += entry.value;
  }
  var roll = rng.next() * total;
  for (final entry in entries) {
    roll -= entry.value;
    if (roll <= 0) return entry.key;
  }
  return entries.last.key;
}

MetaphorShot _makeShot(
  MetaphorRng rng, {
  required double start,
  required double end,
  required MetaphorShotKind kind,
  required bool negative,
  required bool chorus,
  required int inverted,
  required double lastAngle,
}) {
  final chance = negative ? (chorus ? 0.34 : 0.2) : 0.0;
  final roll = rng.next();
  final invert = inverted < 2 && roll < chance;
  var angleIndex = (rng.next() * _screenAngles.length).floor();
  if ((_screenAngles[angleIndex] - lastAngle).abs() < 0.001) {
    angleIndex = (angleIndex + 1) % _screenAngles.length;
  }
  var shotRoll = 0.0;
  var x = 0.0;
  var y = 0.0;
  switch (kind) {
    case MetaphorShotKind.wide:
      shotRoll = (rng.next() - 0.5) * 0.1;
      break;
    case MetaphorShotKind.close:
      shotRoll = (rng.next() - 0.5) * 0.14;
      x = (rng.next() - 0.5) * 0.16;
      y = (rng.next() - 0.5) * 0.1;
      break;
    case MetaphorShotKind.follow:
      shotRoll = (rng.next() - 0.5) * 0.06;
      break;
    case MetaphorShotKind.macro:
      shotRoll = rng.sign() * rng.range(0.25, 0.6);
      x = (rng.next() - 0.5) * 0.24;
      y = (rng.next() - 0.5) * 0.24;
      break;
    case MetaphorShotKind.dutch:
      shotRoll = rng.sign() * rng.range(0.2, 0.4);
      x = (rng.next() - 0.5) * 0.2;
      break;
    case MetaphorShotKind.voidShot:
      shotRoll = (rng.next() - 0.5) * 0.08;
      x = rng.sign() * rng.range(0.18, 0.3);
      y = rng.sign() * rng.range(0.1, 0.22);
      break;
    case MetaphorShotKind.pullback:
      shotRoll = (rng.next() - 0.5) * 0.2;
      break;
    case MetaphorShotKind.pushin:
      shotRoll = (rng.next() - 0.5) * 0.24;
      break;
  }
  return MetaphorShot(
    start: start,
    end: end,
    kind: kind,
    roll: shotRoll,
    offsetX: x,
    offsetY: y,
    invert: invert,
    screenAngle: _screenAngles[angleIndex],
    seed: rng.next(),
  );
}

List<MetaphorShot> _lineShots(
  MetaphorRng rng, {
  required double start,
  required double end,
  required double pace,
  required bool chorus,
  required bool negative,
  required MetaphorTransition transition,
  required List<double> onsets,
}) {
  final duration = end - start;
  final count =
      math.max(1, math.min(7, (duration * pace * (chorus ? 1.25 : 1) / 2.6).round()));
  final cuts = <double>[start];
  final spacing = duration / count;
  final usable = onsets.where((value) => value > start + 0.6 && value < end - 0.6).toList();
  for (var index = 1; index < count; index++) {
    final ideal = start + spacing * index;
    var near = ideal;
    var best = double.infinity;
    for (final onset in usable) {
      final distance = (onset - ideal).abs();
      if (distance < best) {
        best = distance;
        near = onset;
      }
    }
    final at = best <= spacing * 0.4 ? near : ideal;
    if (at - cuts.last >= 0.6 && end - at >= 0.6) cuts.add(at);
  }
  cuts.add(end);
  final shots = <MetaphorShot>[];
  var inverted = 0;
  var lastAngle = -1.0;
  for (var index = 0; index < cuts.length - 1; index++) {
    final first = index == 0;
    final last = index == cuts.length - 2;
    final weights = first
        ? Map<MetaphorShotKind, double>.from(_firstShotWeights)
        : Map<MetaphorShotKind, double>.from(_middleShotWeights);
    if (last && index > 0 && end - start >= 1.4) {
      weights[MetaphorShotKind.pullback] = 5;
    }
    if (chorus) {
      weights[MetaphorShotKind.macro] = (weights[MetaphorShotKind.macro] ?? 0) + 1.5;
      weights[MetaphorShotKind.dutch] = (weights[MetaphorShotKind.dutch] ?? 0) + 1;
    }
    var kind = _pickShot(rng, weights, avoid: shots.isEmpty ? null : shots.last.kind);
    if (first && transition == MetaphorTransition.smash) {
      kind = MetaphorShotKind.pushin;
    }
    final shot = _makeShot(
      rng,
      start: cuts[index],
      end: cuts[index + 1],
      kind: kind,
      negative: negative,
      chorus: chorus,
      inverted: inverted,
      lastAngle: lastAngle,
    );
    inverted = shot.invert ? inverted + 1 : 0;
    lastAngle = shot.screenAngle;
    shots.add(shot);
  }
  return shots;
}

List<MetaphorShot> _interludeShots(
  MetaphorRng rng, {
  required double start,
  required double end,
  required double pace,
  required bool negative,
}) {
  final shots = <MetaphorShot>[];
  var at = start;
  var lastAngle = -1.0;
  var inverted = 0;
  while (at < end - 0.01) {
    final length = rng.range(4.5, 8) / pace;
    final next = end - (at + length) < 2.5 ? end : at + length;
    final kind = _pickShot(
      rng,
      _interludeShotWeights,
      avoid: shots.isEmpty ? null : shots.last.kind,
    );
    final shot = _makeShot(
      rng,
      start: at,
      end: next,
      kind: kind,
      negative: negative,
      chorus: false,
      inverted: inverted,
      lastAngle: lastAngle,
    );
    inverted = shot.invert ? inverted + 1 : 0;
    lastAngle = shot.screenAngle;
    shots.add(shot);
    at = next;
  }
  return shots;
}

bool _isCjk(String text) => text.runes.any(foliaIsCjkRune);

int _cjkCount(String text) => text.runes.where(foliaIsCjkRune).length;

bool _hasLetterOrNumber(String text) => text.runes.any(
      (rune) => (rune >= 0x30 && rune <= 0x39) ||
          (rune >= 0x41 && rune <= 0x5a) ||
          (rune >= 0x61 && rune <= 0x7a) ||
          (rune >= 0x80 && rune != 0x200b && rune != 0x200c && rune != 0x200d && rune != 0xfe0f),
    );

MetaphorComposition _pickComposition(
  MetaphorRng rng,
  String text, {
  MetaphorComposition? avoid,
}) {
  final chars = text.replaceAll(RegExp(r'\s+'), '').runes.length;
  final cjk = _cjkCount(text) / math.max(1, chars);
  final words = cjk > 0.5 ? chars / 2 : text.trim().split(RegExp(r'\s+')).length;
  final weights = <MetaphorComposition, double>{
    MetaphorComposition.block: 2,
    if (words >= 3) MetaphorComposition.justify: 3,
    if (chars >= 6) MetaphorComposition.stair: 2,
    if (words >= 2) MetaphorComposition.hero: 2.5,
    if (cjk > 0.7 && chars >= 2 && chars <= 16) MetaphorComposition.column: 2,
    if (words >= 3) MetaphorComposition.scatter: 1.5,
  };
  final entries = weights.entries.where((entry) => entry.key != avoid).toList();
  if (entries.isEmpty) entries.addAll(weights.entries);
  var total = 0.0;
  for (final entry in entries) {
    total += entry.value;
  }
  var roll = rng.next() * total;
  for (final entry in entries) {
    roll -= entry.value;
    if (roll <= 0) return entry.key;
  }
  return entries.last.key;
}

MetaphorTransition _pickTransition(
  MetaphorRng rng, {
  required bool enabled,
  required bool intoChorus,
}) {
  if (!enabled) return MetaphorTransition.cut;
  final weights = intoChorus
      ? const <MetaphorTransition, double>{
          MetaphorTransition.flood: 3,
          MetaphorTransition.smash: 3,
          MetaphorTransition.cut: 1.5,
        }
      : const <MetaphorTransition, double>{
          MetaphorTransition.cut: 5.5,
          MetaphorTransition.flood: 1.5,
          MetaphorTransition.smash: 1.2,
        };
  var total = 0.0;
  for (final value in weights.values) {
    total += value;
  }
  var roll = rng.next() * total;
  for (final entry in weights.entries) {
    roll -= entry.value;
    if (roll <= 0) return entry.key;
  }
  return MetaphorTransition.cut;
}

class _SungLine {
  const _SungLine(this.index, this.line, this.start, this.end, this.text);
  final int index;
  final KaraokeLyricLine line;
  final double start;
  final double end;
  final String text;
}

MetaphorProgram compileMetaphorProgram(
  List<KaraokeLyricLine> lines, {
  required int seed,
  double duration = 0,
  double cutPace = 1,
  String intensity = 'normal',
  bool negative = true,
  bool transitions = true,
  bool Function(KaraokeLyricLine line)? chorus,
}) {
  final shotRng = MetaphorRng(metaphorMixSeed(seed, 0x6d2b79f5));
  final composeRng = MetaphorRng(metaphorMixSeed(seed, 0x9e3779b9));
  final transitionRng = MetaphorRng(metaphorMixSeed(seed, 0x85ebca6b));
  final splitRng = MetaphorRng(metaphorMixSeed(seed, 0xc2b2ae35));
  final pace = cutPace *
      switch (intensity) {
        'calm' => 0.75,
        'chaotic' => 1.3,
        _ => 1.0,
      };
  final sung = <_SungLine>[];
  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    if (!_hasLetterOrNumber(line.text)) continue;
    final start = line.startMs / 1000.0;
    final end = math.max(line.endMs / 1000.0, start + 0.2);
    if (sung.isNotEmpty && (start - sung.last.start).abs() < 0.3) continue;
    sung.add(_SungLine(index, line, start, end, line.text));
  }
  sung.sort((a, b) => a.start.compareTo(b.start));

  final cues = <MetaphorCue>[];
  var cursor = 0.0;
  var previousChorus = false;
  MetaphorComposition? previousComposition;

  void pushInterlude(double start, double end, String text) {
    if (end - start < 0.15) return;
    final segments = end - start > 36 ? ((end - start) / 24).round() : 1;
    var at = start;
    for (var index = 0; index < segments; index++) {
      var next = index == segments - 1 ? end : at + (end - start) / segments;
      if (index < segments - 1) next += splitRng.range(-3, 3);
      next = math.min(end, math.max(at + 0.15, next));
      cues.add(MetaphorCue(
        lineIndex: -1,
        start: at,
        end: next,
        singStart: at,
        singEnd: next,
        composition: MetaphorComposition.block,
        shots: _interludeShots(
          shotRng,
          start: at,
          end: next,
          pace: pace,
          negative: negative,
        ),
        transition: cues.isEmpty
            ? MetaphorTransition.cut
            : _pickTransition(transitionRng, enabled: transitions, intoChorus: false),
        chorus: false,
        text: index == 0 ? text : '',
        loop: 0,
      ));
      at = next;
    }
  }

  if (sung.isEmpty) {
    pushInterlude(0, duration > 0 ? duration : 48, '');
    return MetaphorProgram(cues: cues, seed: seed);
  }

  for (var index = 0; index < sung.length; index++) {
    final current = sung[index];
    final begin = math.max(cursor, current.start - 0.6);
    if (begin - cursor >= 2.4 || (index == 0 && begin - cursor >= 1.2)) {
      pushInterlude(cursor, begin, '');
    }
    final singEnd = current.end;
    final hold = singEnd + 2;
    final nextBegin = index + 1 < sung.length ? sung[index + 1].start - 0.6 : double.infinity;
    var end = nextBegin - hold >= 2.4 ? hold : math.max(nextBegin, current.start);
    if (!end.isFinite) end = math.max(hold, current.start + 0.2);
    if (end - begin < 0.15) {
      cursor = math.max(cursor, end);
      continue;
    }
    final isChorus = chorus?.call(current.line) ?? false;
    final intoChorus = isChorus && !previousChorus;
    final transition = _pickTransition(
      transitionRng,
      enabled: transitions,
      intoChorus: intoChorus,
    );
    final composition = _pickComposition(composeRng, current.text, avoid: previousComposition);
    final onsets = current.line.words.map((word) => word.startMs / 1000.0).toList();
    cues.add(MetaphorCue(
      lineIndex: current.index,
      start: begin,
      end: end,
      singStart: current.start,
      singEnd: singEnd,
      composition: composition,
      shots: _lineShots(
        shotRng,
        start: begin,
        end: end,
        pace: pace,
        chorus: isChorus,
        negative: negative,
        transition: transition,
        onsets: onsets,
      ),
      transition: transition,
      chorus: isChorus,
      text: current.text,
      loop: 0,
    ));
    cursor = end;
    previousChorus = isChorus;
    previousComposition = composition;
  }
  return MetaphorProgram(cues: cues, seed: seed);
}

MetaphorCue? findMetaphorCue(MetaphorProgram program, double time) {
  if (program.cues.isEmpty) return null;
  var low = 0;
  var high = program.cues.length - 1;
  MetaphorCue? found;
  while (low <= high) {
    final middle = (low + high + 1) >> 1;
    final cue = program.cues[middle];
    if (cue.start <= time) {
      found = cue;
      low = middle + 1;
    } else {
      high = middle - 1;
    }
  }
  return found ?? program.cues.first;
}

double resolveMetaphorCueTime(MetaphorCue cue, double time) {
  final span = cue.end - cue.start;
  if (span <= 0) return 0;
  if (cue.loop <= 0) return math.max(0, time - cue.start);
  return ((time - cue.start) % span + span) % span;
}

MetaphorShot findMetaphorShot(MetaphorCue cue, double cueTime) {
  for (var index = cue.shots.length - 1; index >= 0; index--) {
    if (cue.shots[index].start <= cueTime) return cue.shots[index];
  }
  return cue.shots.first;
}

class MetaphorTokenChar {
  const MetaphorTokenChar(this.char, this.t0, this.t1);
  final String char;
  final double t0;
  final double t1;
}

class MetaphorToken {
  const MetaphorToken({
    required this.text,
    required this.chars,
    required this.wordLike,
    required this.space,
  });
  final String text;
  final List<MetaphorTokenChar> chars;
  final bool wordLike;
  final bool space;
}

List<MetaphorTokenChar> _charsWithTiming(String text, double start, double end) {
  final runes = text.runes.toList();
  if (runes.isEmpty) return const [];
  final span = math.max(0.001, end - start);
  final out = <MetaphorTokenChar>[];
  for (var index = 0; index < runes.length; index++) {
    var char = String.fromCharCode(runes[index]);
    if (index + 1 < runes.length && runes[index + 1] >= 0x300 && runes[index + 1] <= 0x36f) {
      char += String.fromCharCode(runes[++index]);
    }
    out.add(MetaphorTokenChar(
      char,
      start + span * index / runes.length,
      start + span * (index + 1) / runes.length,
    ));
  }
  return out;
}

List<MetaphorToken> metaphorTokensForLine(KaraokeLyricLine line) {
  if (line.words.isNotEmpty) {
    final tokens = <MetaphorToken>[];
    for (var index = 0; index < line.words.length; index++) {
      final word = line.words[index];
      final syllables = syllablesForWord(word.text, word.startMs, word.endMs);
      final chars = syllables.isEmpty
          ? _charsWithTiming(word.text, word.startMs / 1000.0, word.endMs / 1000.0)
          : syllables
              .map((syllable) => MetaphorTokenChar(
                    syllable.text,
                    syllable.startMs / 1000.0,
                    syllable.endMs / 1000.0,
                  ))
              .toList();
      tokens.add(MetaphorToken(
        text: word.text,
        chars: chars,
        wordLike: _hasLetterOrNumber(word.text),
        space: false,
      ));
      if (index != line.words.length - 1) {
        tokens.add(const MetaphorToken(
          text: ' ',
          chars: [MetaphorTokenChar(' ', 0, 0)],
          wordLike: false,
          space: true,
        ));
      }
    }
    return tokens;
  }
  final syllables = syllablesForWord(line.text, line.startMs, line.endMs);
  final tokens = <MetaphorToken>[];
  StringBuffer? word;
  double wordStart = 0;
  double wordEnd = 0;
  void flush() {
    final text = word?.toString();
    if (text == null || text.isEmpty) return;
    tokens.add(MetaphorToken(
      text: text,
      chars: _charsWithTiming(text, wordStart, wordEnd),
      wordLike: true,
      space: false,
    ));
    word = null;
  }

  for (final syllable in syllables) {
    final text = syllable.text;
    if (text.trim().isEmpty) {
      flush();
      tokens.add(MetaphorToken(
        text: text,
        chars: [MetaphorTokenChar(text, syllable.startMs / 1000.0, syllable.endMs / 1000.0)],
        wordLike: false,
        space: true,
      ));
    } else if (_isCjk(text)) {
      flush();
      tokens.add(MetaphorToken(
        text: text,
        chars: [MetaphorTokenChar(text, syllable.startMs / 1000.0, syllable.endMs / 1000.0)],
        wordLike: true,
        space: false,
      ));
    } else {
      if (word == null) {
        word = StringBuffer();
        wordStart = syllable.startMs / 1000.0;
      }
      wordEnd = syllable.endMs / 1000.0;
      word!.write(text);
    }
  }
  flush();
  return tokens;
}

class MetaphorGlyph {
  const MetaphorGlyph({
    required this.char,
    required this.x,
    required this.y,
    required this.size,
    required this.rot,
    required this.t0,
    required this.t1,
    required this.word,
    required this.accent,
    required this.tint,
    required this.seed,
  });
  final String char;
  final double x;
  final double y;
  final double size;
  final double rot;
  final double t0;
  final double t1;
  final int word;
  final bool accent;
  final Color? tint;
  final double seed;
}

class MetaphorRect {
  const MetaphorRect(this.x0, this.y0, this.x1, this.y1);
  final double x0;
  final double y0;
  final double x1;
  final double y1;
  double get width => x1 - x0;
  double get height => y1 - y0;
  double get centerX => (x0 + x1) / 2;
  double get centerY => (y0 + y1) / 2;
}

class MetaphorWord {
  const MetaphorWord({required this.rect, required this.t0, required this.t1});
  final MetaphorRect rect;
  final double t0;
  final double t1;
}

class MetaphorLayout {
  const MetaphorLayout({
    required this.composition,
    required this.glyphs,
    required this.words,
    required this.bounds,
  });
  final MetaphorComposition composition;
  final List<MetaphorGlyph> glyphs;
  final List<MetaphorWord> words;
  final MetaphorRect bounds;
}

class _Row {
  const _Row(this.tokens, this.widths, this.sizes, this.rotations);
  final List<MetaphorToken> tokens;
  final List<double> widths;
  final List<double> sizes;
  final List<double> rotations;
  double get width {
    var result = 0.0;
    for (final width in widths) {
      result += width;
    }
    return result;
  }
}

List<_Row> _wrapRows(
  List<MetaphorToken> tokens,
  double Function(String) measure,
  double maxWidth,
  double Function(MetaphorToken, MetaphorRng) sizeFor,
  double Function(MetaphorToken, MetaphorRng) rotationFor,
  MetaphorRng rng,
) {
  final rows = <_Row>[];
  var rowTokens = <MetaphorToken>[];
  var widths = <double>[];
  var sizes = <double>[];
  var rotations = <double>[];
  var rowWidth = 0.0;
  void finishRow() {
    while (rowTokens.isNotEmpty && rowTokens.last.space) {
      rowTokens.removeLast();
      widths.removeLast();
      sizes.removeLast();
      rotations.removeLast();
    }
    if (rowTokens.isNotEmpty) {
      rows.add(_Row(
        List<MetaphorToken>.of(rowTokens),
        List<double>.of(widths),
        List<double>.of(sizes),
        List<double>.of(rotations),
      ));
    }
    rowTokens = [];
    widths = [];
    sizes = [];
    rotations = [];
    rowWidth = 0;
  }

  for (final token in tokens) {
    if (token.space && rowTokens.isEmpty) continue;
    final width = token.chars.fold<double>(0, (sum, char) => sum + measure(char.char));
    if (rowTokens.isNotEmpty && rowWidth + width > maxWidth) finishRow();
    rowTokens.add(token);
    widths.add(width);
    sizes.add(sizeFor(token, rng));
    rotations.add(rotationFor(token, rng));
    rowWidth += width;
  }
  finishRow();
  return rows;
}

MetaphorLayout buildMetaphorLayout({
  required List<MetaphorToken> tokens,
  required MetaphorComposition composition,
  required double Function(String char) measure,
  required MetaphorRng rng,
}) {
  final glyphs = <MetaphorGlyph>[];
  final words = <MetaphorWord>[];
  final total = tokens.fold<double>(
    0,
    (sum, token) => sum + token.chars.fold<double>(0, (inner, char) => inner + measure(char.char)),
  );
  var wordIndex = 0;

  void addWord(MetaphorRect rect, double t0, double t1) {
    words.add(MetaphorWord(rect: rect, t0: t0, t1: t1));
  }

  if (composition == MetaphorComposition.column) {
    final cells = <MetaphorTokenChar>[];
    for (final token in tokens) {
      cells.addAll(token.chars.where((char) => char.char.trim().isNotEmpty));
    }
    final columns = math.max(1, (cells.length / 6).ceil());
    final perColumn = math.max(1, (cells.length / columns).ceil());
    for (var index = 0; index < cells.length; index++) {
      final cell = cells[index];
      final column = index ~/ perColumn;
      final order = index % perColumn;
      final x = -column * 1.3;
      final y = -(order * 1.08 + column * 0.5);
      glyphs.add(MetaphorGlyph(
        char: cell.char,
        x: x,
        y: y,
        size: 1,
        rot: 0,
        t0: cell.t0,
        t1: cell.t1,
        word: wordIndex,
        accent: false,
        tint: null,
        seed: rng.next(),
      ));
      addWord(MetaphorRect(x - 0.5, y - 0.55, x + 0.5, y + 0.55), cell.t0, cell.t1);
      wordIndex++;
    }
  } else {
    double maxWidth;
    switch (composition) {
      case MetaphorComposition.block:
        maxWidth = math.sqrt(total * 2.2).clamp(3.5, 11.0);
        break;
      case MetaphorComposition.stair:
        maxWidth = math.sqrt(total * 1.4).clamp(3.0, 8.0);
        break;
      case MetaphorComposition.scatter:
        maxWidth = math.sqrt(total * 2).clamp(3.5, 9.0);
        break;
      case MetaphorComposition.justify:
        maxWidth = math.sqrt(total * 1.5).clamp(3.0, 8.0);
        break;
      default:
        maxWidth = math.sqrt(total * 2.2).clamp(3.5, 11.0);
    }
    final rows = _wrapRows(
      tokens,
      measure,
      maxWidth,
      (token, localRng) => composition == MetaphorComposition.scatter && token.wordLike
          ? 0.8 + localRng.next() * 0.8
          : 1.0,
      (token, localRng) => composition == MetaphorComposition.scatter && !token.space
          ? (localRng.next() - 0.5) * 0.18
          : 0.0,
      rng,
    );
    final target = rows.fold<double>(0, (value, row) => math.max(value, row.width));
    var top = 0.0;
    for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
      final row = rows[rowIndex];
      var sizeScale = 1.0;
      if (composition == MetaphorComposition.justify && row.width > 0) {
        sizeScale = (target / row.width).clamp(1.0, 2.6);
      }
      final rowHeight = row.sizes.fold<double>(0, (value, size) => math.max(value, size)) * metaphorLineHeight;
      var rowLeft = -row.width / 2;
      if (composition == MetaphorComposition.stair) rowLeft += rowIndex * (0.7 + rng.next() * 0.6);
      if (composition == MetaphorComposition.scatter) rowLeft += (rng.next() - 0.5) * 2.2;
      if (composition == MetaphorComposition.justify) {
        rowLeft = rowIndex.isEven ? -target / 2 : target / 2 - row.width;
      }
      final y = top - rowHeight / 2;
      var x = rowLeft;
      for (var tokenIndex = 0; tokenIndex < row.tokens.length; tokenIndex++) {
        final token = row.tokens[tokenIndex];
        final size = row.sizes[tokenIndex] * sizeScale;
        final tokenWidth = row.widths[tokenIndex] * sizeScale;
        final tokenCenter = x + tokenWidth / 2;
        final rot = row.rotations[tokenIndex];
        var charX = x;
        var minX = double.infinity;
        var maxX = double.negativeInfinity;
        var minY = double.infinity;
        var maxY = double.negativeInfinity;
        var t0 = double.infinity;
        var t1 = double.negativeInfinity;
        for (final char in token.chars) {
          final advance = measure(char.char) * sizeScale;
          final dx = charX + advance / 2 - tokenCenter;
          final px = tokenCenter + dx * math.cos(rot) - dx * math.sin(rot);
          final py = y + dx * math.sin(rot) + dx * math.cos(rot);
          glyphs.add(MetaphorGlyph(
            char: char.char,
            x: px,
            y: py,
            size: size,
            rot: rot,
            t0: char.t0,
            t1: char.t1,
            word: wordIndex,
            accent: false,
            tint: null,
            seed: rng.next(),
          ));
          minX = math.min(minX, px - advance / 2);
          maxX = math.max(maxX, px + advance / 2);
          minY = math.min(minY, py - size * 0.55);
          maxY = math.max(maxY, py + size * 0.55);
          t0 = math.min(t0, char.t0);
          t1 = math.max(t1, char.t1);
          charX += advance;
        }
        if (minX.isFinite) {
          addWord(MetaphorRect(minX, minY, maxX, maxY), t0.isFinite ? t0 : 0, t1.isFinite ? t1 : 0);
        }
        wordIndex++;
        x += tokenWidth;
      }
      top -= rowHeight;
    }
  }

  if (glyphs.isEmpty) {
    return const MetaphorLayout(
      composition: MetaphorComposition.block,
      glyphs: [],
      words: [],
      bounds: MetaphorRect(-1, -0.5, 1, 0.5),
    );
  }
  var x0 = double.infinity;
  var y0 = double.infinity;
  var x1 = double.negativeInfinity;
  var y1 = double.negativeInfinity;
  for (final glyph in glyphs) {
    final half = glyph.size * 0.5;
    x0 = math.min(x0, glyph.x - half);
    x1 = math.max(x1, glyph.x + half);
    y0 = math.min(y0, glyph.y - half);
    y1 = math.max(y1, glyph.y + half);
  }
  final cx = (x0 + x1) / 2;
  final cy = (y0 + y1) / 2;
  return MetaphorLayout(
    composition: composition,
    glyphs: glyphs
        .map((glyph) => MetaphorGlyph(
              char: glyph.char,
              x: glyph.x - cx,
              y: glyph.y - cy,
              size: glyph.size,
              rot: glyph.rot,
              t0: glyph.t0,
              t1: glyph.t1,
              word: glyph.word,
              accent: glyph.accent,
              tint: glyph.tint,
              seed: glyph.seed,
            ))
        .toList(),
    words: words
        .map((word) => MetaphorWord(
              rect: MetaphorRect(word.rect.x0 - cx, word.rect.y0 - cy, word.rect.x1 - cx, word.rect.y1 - cy),
              t0: word.t0,
              t1: word.t1,
            ))
        .toList(),
    bounds: MetaphorRect(x0 - cx, y0 - cy, x1 - cx, y1 - cy),
  );
}

class MetaphorPose {
  const MetaphorPose({
    required this.x,
    required this.y,
    required this.distance,
    required this.roll,
    required this.visibleHeight,
  });
  final double x;
  final double y;
  final double distance;
  final double roll;
  final double visibleHeight;
  double visibleWidth(double aspect) => visibleHeight * aspect;
}

double metaphorFitDistance(double width, double height, double aspect, double margin) {
  final halfFov = math.tan(metaphorFov / 2);
  return math.max(height / 2, width / (2 * math.max(0.2, aspect))) * margin / halfFov;
}

double metaphorWobble(double time, double phase) =>
    math.sin(time * 0.23 + phase) * 0.6 + math.sin(time * 0.37 + phase * 2.3) * 0.4;

MetaphorRect _rectFocus(MetaphorRect rect) => MetaphorRect(
      rect.centerX - math.max(1.6, rect.width) / 2,
      rect.centerY - math.max(1.2, rect.height) / 2,
      rect.centerX + math.max(1.6, rect.width) / 2,
      rect.centerY + math.max(1.2, rect.height) / 2,
    );

int _wordIndexAt(MetaphorLayout layout, double time) {
  var index = 0;
  for (var i = 0; i < layout.words.length; i++) {
    if (layout.words[i].t0 <= time) index = i;
  }
  return index;
}

MetaphorRect _wholeFocus(MetaphorLayout layout) =>
    layout.words.isEmpty ? const MetaphorRect(-4.5, -2.6, 4.5, 2.6) : layout.bounds;

MetaphorPose metaphorPlannedPose({
  required MetaphorShot shot,
  required double time,
  required MetaphorLayout layout,
  required double aspect,
  double motion = 1,
}) {
  final duration = math.max(0.001, shot.end - shot.start);
  final u = _clamp01((time - shot.start) / duration);
  final creep = 1 - 0.035 * motion * u;
  final whole = _wholeFocus(layout);
  final wordIndex = _wordIndexAt(layout, shot.start);
  final currentWord = _wordIndexAt(layout, time);
  final word = layout.words.isEmpty ? whole : layout.words[wordIndex].rect;
  final following = layout.words.isEmpty ? whole : layout.words[currentWord].rect;
  var focus = whole;
  var margin = 1.1;
  var roll = shot.roll;
  switch (shot.kind) {
    case MetaphorShotKind.wide:
      margin = 1.1 * creep;
      break;
    case MetaphorShotKind.close:
      focus = _rectFocus(word);
      margin = 1.3 * creep;
      break;
    case MetaphorShotKind.follow:
      focus = _rectFocus(following);
      margin = 1.45;
      break;
    case MetaphorShotKind.macro:
      final anchor = layout.words.isEmpty ? null : layout.words[wordIndex];
      if (anchor != null && currentWord != wordIndex) {
        focus = _rectFocus(following);
        margin = 1.3 * creep;
        roll *= 0.12;
      } else {
        final glyph = layout.glyphs.isEmpty ? null : layout.glyphs[wordIndex.clamp(0, layout.glyphs.length - 1)];
        final size = glyph?.size ?? 1;
        focus = glyph == null
            ? whole
            : MetaphorRect(
                glyph.x - size * 0.45,
                glyph.y - size * 0.45,
                glyph.x + size * 0.45,
                glyph.y + size * 0.45,
              );
        margin = 0.8 * creep;
        roll += 0.03 * motion * (u - 0.5);
      }
      break;
    case MetaphorShotKind.dutch:
      margin = 1.1 * creep;
      break;
    case MetaphorShotKind.voidShot:
      margin = 1.85 * (2 - creep);
      break;
    case MetaphorShotKind.pullback:
      final near = _rectFocus(word);
      final out = (u * 3).floor() / 3;
      focus = MetaphorRect(
        _mix(near.x0, whole.x0, out),
        _mix(near.y0, whole.y0, out),
        _mix(near.x1, whole.x1, out),
        _mix(near.y1, whole.y1, out),
      );
      margin = _mix(
        metaphorFitDistance(near.width, near.height, aspect, 1.15),
        metaphorFitDistance(whole.width, whole.height, aspect, 1.4),
        out,
      );
      break;
    case MetaphorShotKind.pushin:
      final near = _rectFocus(word);
      final into = math.min(3, math.max(0, time - shot.start) ~/ 0.16) / 3;
      focus = MetaphorRect(
        _mix(whole.x0, near.x0, into),
        _mix(whole.y0, near.y0, into),
        _mix(whole.x1, near.x1, into),
        _mix(whole.y1, near.y1, into),
      );
      margin = _mix(
        metaphorFitDistance(whole.width, whole.height, aspect, 3.2),
        metaphorFitDistance(near.width, near.height, aspect, 1.3),
        into,
      ) *
          creep;
      break;
  }
  final distance = (shot.kind == MetaphorShotKind.pullback || shot.kind == MetaphorShotKind.pushin)
      ? margin
      : metaphorFitDistance(focus.width, focus.height, aspect, margin);
  final visibleHeight = 2 * distance * math.tan(metaphorFov / 2);
  final phase = shot.seed * 40;
  final drift = 0.008 * motion * visibleHeight;
  return MetaphorPose(
    x: focus.centerX - shot.offsetX * visibleHeight + metaphorWobble(time, phase) * drift,
    y: focus.centerY - shot.offsetY * visibleHeight + metaphorWobble(time, phase + 11) * drift,
    distance: distance,
    roll: roll + metaphorWobble(time, phase + 23) * 0.004 * motion,
    visibleHeight: visibleHeight,
  );
}

MetaphorPose metaphorStillPose(MetaphorLayout layout, double aspect) {
  final whole = _wholeFocus(layout);
  final distance = metaphorFitDistance(whole.width, whole.height, aspect, 1.1);
  return MetaphorPose(
    x: whole.centerX,
    y: whole.centerY,
    distance: distance,
    roll: 0,
    visibleHeight: 2 * distance * math.tan(metaphorFov / 2),
  );
}

double metaphorTransitionFlood(MetaphorProgram program, int cueIndex, double time) {
  final cue = program.cues[cueIndex];
  var flood = 0.0;
  if (cue.transition == MetaphorTransition.flood && time - cue.start < 0.9) {
    final x = _clamp01((time - cue.start) / 0.9);
    flood = 1.15 * (1 - (1 - x) * (1 - x) * (1 - x));
  }
  if (cueIndex + 1 < program.cues.length) {
    final next = program.cues[cueIndex + 1];
    if (next.transition == MetaphorTransition.flood && next.start - time < 0.7) {
      final x = _clamp01((next.start - time) / 0.7);
      flood = math.max(flood, 1.15 * (1 - x) * (1 - x));
    }
  }
  return flood;
}

double metaphorReveal(MetaphorCue cue, double time) =>
    _clamp01((time - cue.start) / 0.5 + (cue.lineIndex < 0 ? 1 : 0));

double metaphorMelt(MetaphorCue cue, double time) {
  if (cue.lineIndex < 0 || cue.end - cue.singEnd < 1.2) return 0;
  final from = math.max(cue.singEnd + 0.3, cue.end - 1.5);
  return _clamp01((time - from) / math.max(0.05, cue.end - from));
}

class MetaphorDevelopParams {
  const MetaphorDevelopParams({
    required this.time,
    required this.flow,
    required this.grain,
    required this.dot,
    required this.angle,
    required this.flood,
    required this.invert,
    required this.seed,
    required this.seeThrough,
  });
  final double time;
  final double flow;
  final double grain;
  final double dot;
  final double angle;
  final double flood;
  final double invert;
  final double seed;
  final double seeThrough;

  MetaphorDevelopParams withFlood(double value) => MetaphorDevelopParams(
        time: time,
        flow: flow,
        grain: grain,
        dot: dot,
        angle: angle,
        flood: value,
        invert: invert,
        seed: seed,
        seeThrough: seeThrough,
      );
}

MetaphorDevelopParams metaphorDevelopParams({
  required double time,
  required double audio,
  required MetaphorShot shot,
  bool still = false,
  double flow = 1,
  double grain = 1,
  double halftone = 1,
}) =>
    MetaphorDevelopParams(
      time: time,
      flow: still ? flow * 0.5 : flow * (1 + audio * 0.6),
      grain: grain,
      dot: metaphorDotSize * halftone,
      angle: still ? math.pi / 6 : shot.screenAngle,
      flood: 0,
      invert: shot.invert ? 1 : 0,
      seed: still ? 0.37 : shot.seed,
      seeThrough: 0,
    );

enum MetaphorShapeKind { blob, ring, bar, arc, wave }

class MetaphorShape {
  const MetaphorShape({
    required this.kind,
    required this.x,
    required this.y,
    required this.sx,
    required this.sy,
    required this.born,
    required this.rot,
    required this.ink,
    required this.tone,
    required this.accent,
    required this.ampX,
    required this.ampY,
    required this.w1,
    required this.w2,
    required this.p1,
    required this.p2,
    required this.orbit,
    required this.orbitSpeed,
    required this.steady,
    required this.pulse,
    required this.seed,
  });
  final MetaphorShapeKind kind;
  final double x;
  final double y;
  final double sx;
  final double sy;
  final double born;
  final double rot;
  final double ink;
  final double tone;
  final double accent;
  final double ampX;
  final double ampY;
  final double w1;
  final double w2;
  final double p1;
  final double p2;
  final double orbit;
  final double orbitSpeed;
  final bool steady;
  final double pulse;
  final double seed;
}

class MetaphorCollision {
  const MetaphorCollision({
    required this.born,
    required this.unit,
    required this.size,
    required this.dir,
    required this.fragments,
    required this.seed,
  });
  final double born;
  final double unit;
  final double size;
  final double dir;
  final int fragments;
  final double seed;
}

class MetaphorFieldPlan {
  const MetaphorFieldPlan({required this.shapes, required this.collisions});
  final List<MetaphorShape> shapes;
  final List<MetaphorCollision> collisions;
}

MetaphorFieldPlan planMetaphorField({
  required int cueIndex,
  required MetaphorLayout layout,
  required bool interlude,
  required double amount,
  required double aspect,
  required MetaphorRng rng,
}) {
  final halfW = layout.bounds.width / 2;
  final halfH = layout.bounds.height / 2;
  final reach = math.max(math.max(halfW, halfH), 2.0);
  final shapes = <MetaphorShape>[];

  MetaphorShape makeShape({
    required MetaphorShapeKind kind,
    required double x,
    required double y,
    required double sx,
    double? sy,
    double ink = 0,
    double tone = 0,
    double accent = 0,
    double ampX = 0,
    double ampY = 0,
    double orbit = 0,
    double orbitSpeed = 0,
    bool steady = false,
    double pulse = 0,
  }) =>
      MetaphorShape(
        kind: kind,
        x: x,
        y: y,
        sx: sx,
        sy: sy ?? sx,
        born: 0,
        rot: rng.range(-math.pi, math.pi),
        ink: ink,
        tone: tone,
        accent: accent,
        ampX: ampX,
        ampY: ampY,
        w1: 0.06 + rng.next() * 0.1,
        w2: 0.06 + rng.next() * 0.1,
        p1: rng.next() * math.pi * 2,
        p2: rng.next() * math.pi * 2,
        orbit: orbit,
        orbitSpeed: orbitSpeed,
        steady: steady,
        pulse: pulse,
        seed: rng.next(),
      );

  for (var i = 0; i < 4; i++) {
    shapes.add(makeShape(
      kind: MetaphorShapeKind.blob,
      x: rng.range(-2.4, 2.4) * reach,
      y: rng.range(-2.4, 2.4) * reach,
      sx: rng.range(0.5, 1.4) * reach,
      tone: rng.range(0.18, 0.32),
      ampX: rng.range(0.3, 1.2),
      ampY: rng.range(0.3, 1.2),
      pulse: 0.5,
    ));
  }
  final inkCount = interlude ? math.max(2, (amount * 1.2).round()) : math.max(3, (amount * 3).round());
  for (var i = 0; i < inkCount; i++) {
    final radius = interlude ? rng.range(0.1, 2.4) * reach : rng.range(0.25, 0.7) * reach;
    shapes.add(makeShape(
      kind: MetaphorShapeKind.blob,
      x: rng.range(-2.8, 2.8) * reach,
      y: rng.range(-2.8, 2.8) * reach,
      sx: radius,
      ink: rng.range(0.85, 1.25),
      ampX: rng.range(0.3, 1.2),
      ampY: rng.range(0.3, 1.2),
      pulse: 0.8,
    ));
    if (i < 2) {
      shapes.add(makeShape(
        kind: MetaphorShapeKind.blob,
        x: 0,
        y: 0,
        sx: rng.range(0.12, 0.3) * reach,
        ink: 0.9,
        orbit: radius * rng.range(0.55, 0.85),
        orbitSpeed: rng.sign() * rng.range(0.08, 0.22),
      ));
    }
  }
  for (var i = 0; i < 4; i++) {
    shapes.add(makeShape(
      kind: MetaphorShapeKind.blob,
      x: rng.range(-1.8, 1.8) * halfW,
      y: rng.range(-1.8, 1.8) * halfH,
      sx: rng.range(0.18, 0.45) * reach,
      ink: rng.range(0.7, 1.1),
      ampX: rng.range(0.2, 0.8),
      ampY: rng.range(0.2, 0.8),
    ));
  }
  final accentCount = math.max(1, (amount * 1.6).round());
  for (var i = 0; i < accentCount; i++) {
    shapes.add(makeShape(
      kind: MetaphorShapeKind.blob,
      x: rng.range(-0.9, 0.9) * halfW,
      y: rng.range(-0.9, 0.9) * halfH,
      sx: rng.range(0.9, 1.5) * math.min(1.6, math.max(0.45, math.min(halfW, halfH) * 0.9)),
      accent: rng.range(0.75, 1.15),
      tone: 0.4,
      pulse: 1,
    ));
  }
  if (rng.next() < 0.8) {
    shapes.add(makeShape(
      kind: MetaphorShapeKind.ring,
      x: rng.range(-1, 1) * halfW,
      y: rng.range(-1, 1) * halfH,
      sx: rng.range(0.5, 1.5) * reach,
      ink: 0.75,
      accent: rng.next() < 0.35 ? 0.8 : 0,
    ));
  }
  final collisions = <MetaphorCollision>[];
  final words = layout.words.take(interlude ? 12 : 3).toList();
  for (var i = 0; i < words.length; i++) {
    final unit = math.max(1, reach * 0.32) * rng.range(0.8, 1.2);
    collisions.add(MetaphorCollision(
      born: words[i].t0,
      unit: unit,
      size: unit * rng.range(0.08, 0.15),
      dir: rng.range(-math.pi, math.pi),
      fragments: math.max(3, (rng.next() * 9).round()),
      seed: rng.next(),
    ));
  }
  return MetaphorFieldPlan(shapes: shapes, collisions: collisions);
}

class _MetaphorStageWidgetState extends State<MetaphorStageWidget>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram?>? _programFuture;

  late final Ticker _ticker;
  MetaphorProgram? _metaphorProgram;
  String? _programKey;
  MetaphorPalette _palette = const MetaphorPalette(
    paper: Color(0xFF0F0F10),
    ink: Color(0xFFF2F0E6),
    accent: Color(0xFFE64D33),
    tone: Color(0xFF808080),
  );
  ui.FragmentProgram? _fragmentProgram;
  ui.FragmentShader? _activeShader;
  ui.Image? _fieldImage;
  ui.Image? _tintImage;
  double _pixelRatio = 1;

  int _anchorMs = 0;
  int _anchorWallMs = 0;
  double _audio = 0;
  double _lastTickMs = 0;
  double _beatPulse = 0;

  MetaphorLayout? _layout;
  MetaphorFieldPlan? _fieldPlan;
  String _cacheKey = '';

  final Map<String, Future<ui.Image?>> _glyphLoads = {};
  final Map<String, ui.Image> _glyphReady = {};
  final Map<String, double> _measures = {};

  @override
  void initState() {
    super.initState();
    _palette = resolveMetaphorPalette(widget.stage.theme);
    _anchorMs = widget.stage.positionNow().inMilliseconds;
    _anchorWallMs = DateTime.now().millisecondsSinceEpoch;
    _lastTickMs = _anchorWallMs.toDouble();
    _programFuture ??= _loadProgram();
    _programFuture!.then((program) {
      if (!mounted) return;
      setState(() => _fragmentProgram = program);
    });
    _ticker = createTicker(_onTick)..start();
    _rebuildProgram();
  }

  static Future<ui.FragmentProgram?> _loadProgram() async {
    try {
      return await ui.FragmentProgram.fromAsset('shaders/metaphor_develop.frag');
    } catch (_) {
      return null;
    }
  }

  @override
  void didUpdateWidget(covariant MetaphorStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.theme != widget.stage.theme) {
      _palette = resolveMetaphorPalette(widget.stage.theme);
    }
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.songId != widget.stage.songId ||
        oldWidget.stage.lyricsFont != widget.stage.lyricsFont ||
        oldWidget.stage.bGroupTunings != widget.stage.bGroupTunings) {
      _programKey = null;
      _cacheKey = '';
      _rebuildProgram();
    }
  }

  void _rebuildProgram() {
    final t = widget.stage.bGroupTunings;
    final cutPace = t.d('metaphor', 'cutPace', 1.0);
    final negative = t.b('metaphor', 'negative', true);
    final transitions = t.b('metaphor', 'transitions', true);
    final key = '${widget.stage.songId}:${widget.stage.lyrics.lines.length}:${widget.stage.lyricsFont.fontStyle}:$cutPace:$negative:$transitions';
    if (_programKey == key && _metaphorProgram != null) return;
    _programKey = key;
    _metaphorProgram = compileMetaphorProgram(
      widget.stage.lyrics.lines,
      seed: metaphorHashSeed(widget.stage.songId),
      cutPace: cutPace,
      negative: negative,
      transitions: transitions,
    );
  }

  int _clockMs() {
    final source = widget.stage.positionNow().inMilliseconds;
    final wall = DateTime.now().millisecondsSinceEpoch;
    if (!widget.stage.playingNow()) {
      _anchorMs = source;
      _anchorWallMs = wall;
      return source;
    }
    final expected = _anchorMs + wall - _anchorWallMs;
    if ((source - expected).abs() > 1500) {
      _anchorMs = source;
      _anchorWallMs = wall;
      return source;
    }
    return expected;
  }

  void _onTick(Duration elapsed) {
    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final dt = math.min(0.1, math.max(0.0, (now - _lastTickMs) / 1000));
    _lastTickMs = now;
    final position = Duration(milliseconds: _clockMs());
    final envelope = widget.stage.envelopeSource;
    final sample = envelope?.sampleAt(position);
    var target = sample?.energy ?? 0;
    target = target.isFinite ? target.clamp(0.0, 1.0) : 0.0;
    final tau = target > _audio ? 0.3 : 0.9;
    _audio += (target - _audio) * (1 - math.exp(-dt / tau));
    final kick = sample?.kick ?? 0;
    _beatPulse = math.max(_beatPulse - dt * 2.8, kick.isFinite ? kick.clamp(0.0, 1.0) : 0.0);
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _activeShader?.dispose();
    _fieldImage?.dispose();
    _tintImage?.dispose();
    for (final image in _glyphReady.values) {
      image.dispose();
    }
    super.dispose();
  }

  String get _fontKey {
    final font = widget.stage.lyricsFont;
    return '${font.fontStyle}|${font.fontWeight ?? ''}|${font.customFontFamily ?? ''}|${font.fallbackFamilies.join(',')}';
  }

  List<String> get _fontFamilies {
    final font = widget.stage.lyricsFont;
    final styleFamily = switch (font.fontStyle) {
      'serif' => 'Noto Serif CJK SC',
      'mono' => 'monospace',
      _ => kPlayerFontFallback.first,
    };
    final values = <String>[
      if (font.customFontFamily != null && font.customFontFamily!.isNotEmpty) font.customFontFamily!,
      styleFamily,
      ...kPlayerFontFallback,
      ...font.fallbackFamilies,
      'Georgia',
      'Times New Roman',
      'serif',
    ];
    return values.toSet().toList();
  }

  FontWeight? get _fontWeight {
    final weight = widget.stage.lyricsFont.fontWeight;
    return weight == null ? null : FontWeight(weight);
  }

  double _measure(String char) {
    final key = '$_fontKey|$char';
    final cached = _measures[key];
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(
        text: char,
        style: TextStyle(
          fontSize: metaphorGlyphEm,
          fontFamily: _fontFamilies.first,
          fontFamilyFallback: _fontFamilies.skip(1).toList(),
          fontWeight: _fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final value = math.max(0.2, painter.width / metaphorGlyphEm) * widget.stage.lyricsFont.fontScale;
    painter.dispose();
    _measures[key] = value;
    return value;
  }

  ui.Image? _glyphImage(String char) {
    if (char.trim().isEmpty) return null;
    final key = '$_fontKey|$char';
    final ready = _glyphReady[key];
    if (ready != null) return ready;
    if (!_glyphLoads.containsKey(key)) {
      _glyphLoads[key] = _rasterizeGlyph(char).then((image) {
        if (!mounted) {
          image?.dispose();
          return null;
        }
        if (image != null) {
          _glyphReady[key] = image;
          setState(() {});
        }
        return image;
      });
      if (_glyphReady.length > 400) {
        final oldest = _glyphReady.keys.first;
        _glyphReady.remove(oldest)?.dispose();
      }
    }
    return null;
  }

  Future<ui.Image?> _rasterizeGlyph(String char) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final painter = TextPainter(
      text: TextSpan(
        text: char,
        style: TextStyle(
          color: Colors.white,
          fontSize: metaphorGlyphEm,
          fontFamily: _fontFamilies.first,
          fontFamilyFallback: _fontFamilies.skip(1).toList(),
          fontWeight: _fontWeight,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      ui.Offset(
        metaphorGlyphCell / 2 - painter.width / 2,
        metaphorGlyphPad + metaphorGlyphEm * 0.86 - painter.height,
      ),
    );
    painter.dispose();
    final source = recorder.endRecording().toImageSync(128, 128);
    final data = await source.toByteData(format: ui.ImageByteFormat.rawRgba);
    source.dispose();
    if (data == null) return null;
    final rgba = data.buffer.asUint8List();
    final alpha = Float32List(128 * 128);
    for (var i = 0; i < alpha.length; i++) {
      alpha[i] = rgba[i * 4 + 3] / 255.0;
    }
    final tight = _blurAlpha(alpha, 128, 128, metaphorTightRadius.round());
    final wide = _blurAlpha(alpha, 128, 128, metaphorWideRadius.round());
    final dense = _isCjk(char);
    final out = Uint8List(128 * 128 * 4);
    for (var i = 0; i < alpha.length; i++) {
      out[i * 4] = (tight[i].clamp(0.0, 1.0) * 255).round();
      out[i * 4 + 1] = (wide[i].clamp(0.0, 1.0) * metaphorWideGain * (dense ? 0.6 : 1.0) * 255).round();
      out[i * 4 + 3] = 255;
    }
    final completer = Completer<ui.Image?>();
    ui.decodeImageFromPixels(out, 128, 128, ui.PixelFormat.rgba8888, (image) {
      completer.complete(image);
    });
    return completer.future;
  }

  void _ensureCue(int index, MetaphorCue cue, double aspect) {
    final bucket = (math.log(aspect / 1.6) / 0.25).round();
    final key = '$index|${cue.text}|${cue.composition.name}|$_fontKey|${widget.stage.lyricsFont.fontScale}|$bucket';
    if (_cacheKey == key && _layout != null && _fieldPlan != null) return;
    _cacheKey = key;
    final line = cue.lineIndex >= 0 && cue.lineIndex < widget.stage.lyrics.lines.length
        ? widget.stage.lyrics.lines[cue.lineIndex]
        : null;
    final tokens = line != null
        ? metaphorTokensForLine(line)
        : cue.text.isEmpty
            ? <MetaphorToken>[]
            : metaphorTokensForLine(KaraokeLyricLine(
                startMs: (cue.start * 1000).round(),
                endMs: (cue.end * 1000).round(),
                text: cue.text,
              ));
    final layout = buildMetaphorLayout(
      tokens: tokens,
      composition: cue.composition,
      measure: _measure,
      rng: MetaphorRng(metaphorMixSeed(metaphorHashSeed(widget.stage.songId), index + 1)),
    );
    _layout = layout;
    _fieldPlan = planMetaphorField(
      cueIndex: index,
      layout: layout,
      interlude: cue.lineIndex < 0,
      amount: 1,
      aspect: aspect,
      rng: MetaphorRng(metaphorMixSeed(metaphorHashSeed(widget.stage.songId), index + 101)),
    );
  }

  ui.Offset _project(double x, double y, Size size, MetaphorPose pose) {
    final scale = size.height / pose.visibleHeight;
    final dx = x - pose.x;
    final dy = y - pose.y;
    final c = math.cos(pose.roll);
    final s = math.sin(pose.roll);
    return ui.Offset(
      size.width / 2 + (dx * c + dy * s) * scale,
      size.height / 2 - (-dx * s + dy * c) * scale,
    );
  }

  void _drawShape(
    ui.Canvas field,
    ui.Canvas tint,
    MetaphorShape shape,
    double time,
    double audio,
    Size size,
    MetaphorPose pose,
  ) {
    final orbit = shape.orbit == 0
        ? 0.0
        : shape.orbit * (shape.steady ? 1 : 0.8 + 0.35 * math.sin(time * 0.3 + shape.p2));
    final angle = time * shape.orbitSpeed + shape.p2;
    final x = shape.x + shape.ampX * math.sin(time * shape.w1 + shape.p1) + math.cos(angle) * orbit;
    final y = shape.y + shape.ampY * math.cos(time * shape.w2 + shape.p1) + math.sin(angle) * orbit;
    final center = _project(x, y, size, pose);
    final scale = size.height / pose.visibleHeight;
    final swell = 1 + shape.pulse * (0.06 * math.sin(time * 0.4 + shape.p2) + 0.14 * audio);
    final radius = shape.sx * scale * swell;
    if (radius <= 0) return;
    if (shape.kind == MetaphorShapeKind.ring) {
      if (shape.ink > 0) {
        field.drawCircle(
          center,
          radius,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = math.max(1, scale * 0.016)
            ..color = ui.Color.fromARGB(170, 255, 0, 0)
            ..blendMode = ui.BlendMode.plus,
        );
      }
      if (shape.accent > 0) {
        field.drawCircle(
          center,
          radius,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = math.max(1, scale * 0.016)
            ..color = ui.Color.fromARGB(150, 0, 0, 255)
            ..blendMode = ui.BlendMode.plus,
        );
        tint.drawCircle(
          center,
          radius,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = math.max(1, scale * 0.016)
            ..color = _palette.accent.withValues(alpha: shape.accent.clamp(0.0, 1.0))
            ..blendMode = ui.BlendMode.plus,
        );
      }
      return;
    }
    void blob(ui.Canvas canvas, int channel, double weight, Color? tintColor) {
      if (weight <= 0) return;
      final amount = weight.clamp(0.0, 1.5);
      List<ui.Color> colors;
      if (tintColor != null) {
        colors = [
          tintColor.withValues(alpha: amount),
          tintColor.withValues(alpha: amount * 0.72),
          tintColor.withValues(alpha: amount * 0.28),
          tintColor.withValues(alpha: 0),
        ];
      } else {
        ui.Color scaled(double value) => ui.Color.fromARGB(
              255,
              channel == 0 ? (255 * value).round().clamp(0, 255) : 0,
              channel == 1 ? (255 * value).round().clamp(0, 255) : 0,
              channel == 2 ? (255 * value).round().clamp(0, 255) : 0,
            );
        colors = [scaled(amount), scaled(amount * 0.72), scaled(amount * 0.28), scaled(0)];
      }
      canvas.drawCircle(
        center,
        radius,
        ui.Paint()
          ..blendMode = ui.BlendMode.plus
          ..shader = ui.Gradient.radial(center, radius, colors, const [0, 0.35, 0.72, 1]),
      );
    }

    blob(field, 0, shape.ink, null);
    blob(field, 1, shape.tone, null);
    blob(field, 2, shape.accent, null);
    if (shape.accent > 0) blob(tint, 2, shape.accent, _palette.accent);
  }

  void _drawCollision(
    ui.Canvas field,
    ui.Canvas tint,
    MetaphorCollision collision,
    double time,
    Size size,
    MetaphorPose pose,
  ) {
    final age = time - collision.born;
    if (age < -2.6 || age > 6.5) return;
    final scale = size.height / pose.visibleHeight;
    final origin = _project(0, 0, size, pose);
    if (age < 0) {
      final u = _clamp01(1 + age / 2.6);
      final left = collision.unit * 5 * (1 - u * u * u) * scale;
      final alpha = (u * 0.8).clamp(0.0, 1.0);
      final paint = ui.Paint()
        ..color = ui.Color.fromARGB((alpha * 255).round(), 255, 0, 0)
        ..blendMode = ui.BlendMode.plus;
      field.drawCircle(ui.Offset(origin.dx - left, origin.dy), math.max(1, collision.unit * 0.22 * scale), paint);
      field.drawCircle(ui.Offset(origin.dx + left, origin.dy), math.max(1, collision.unit * 0.22 * scale), paint);
      return;
    }
    if (age < 4) {
      final radius = collision.unit * (0.35 + 2.6 * (1 - math.exp(-age * 0.55))) * scale;
      field.drawCircle(
        origin,
        radius,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = math.max(1, scale * 0.016)
          ..color = const ui.Color(0x88FF0000)
          ..blendMode = ui.BlendMode.plus,
      );
    }
    final life = 3.5 + collision.seed * 3;
    if (age > life) return;
    final range = collision.unit * (1.2 + collision.seed * 2);
    for (var dot = 0; dot < collision.fragments; dot++) {
      for (var trail = 0; trail < 5; trail++) {
        final fragmentAge = age - trail * 0.3;
        if (fragmentAge <= 0) continue;
        final travelled = range * (1 - math.exp(-fragmentAge * 0.6));
        final curl = (dot.isEven ? 1 : -1) * (0.5 + collision.seed) * (0.16 / (collision.size / collision.unit + 0.04));
        final angle = collision.dir + curl * travelled / collision.unit + dot * 0.7;
        final fade = (1 - fragmentAge / life).clamp(0.0, 1.0);
        final radius = collision.size * fade * (dot == 0 ? 1 : 0.6 - dot * 0.07) * scale;
        final pos = ui.Offset.fromDirection(angle, travelled * scale) + origin;
        field.drawCircle(
          pos,
          math.max(0.5, radius),
          ui.Paint()
            ..color = ui.Color.fromARGB((fade * 220).round(), 255, 0, 0)
            ..blendMode = ui.BlendMode.plus,
        );
      }
    }
  }

  void _drawGlyphs(
    ui.Canvas field,
    ui.Canvas tint,
    MetaphorLayout layout,
    double time,
    double reveal,
    double melt,
    Size size,
    MetaphorPose pose,
  ) {
    final scale = size.height / pose.visibleHeight;
    for (final glyph in layout.glyphs) {
      final image = _glyphImage(glyph.char);
      if (image == null) continue;
      final on = time >= glyph.t0 ? 1.0 : 0.0;
      final age = math.max(0.0, time - glyph.t0);
      final set = on * (1 - math.exp(-age * 4.5));
      final bulge = on * math.exp(-age * 1.5);
      final keep = 1 - melt;
      final tightA = set * keep * keep;
      final wideB = (bulge * 1.25 + 0.3 * set + 0.9 * melt * set) * keep;
      final ink = tightA + wideB;
      final tone = (tightA * 0.85 + wideB * (0.3 + 0.45 * set)) * reveal * keep;
      if (ink <= 0.001 && tone <= 0.001) continue;
      final center = _project(glyph.x, glyph.y, size, pose);
      final side = metaphorWorldPerCell * glyph.size * scale * (1 + melt * 0.25);
      final dst = ui.Rect.fromCenter(center: center, width: side, height: side);
      final accent = glyph.accent;
      final fieldPaint = ui.Paint()
        ..blendMode = ui.BlendMode.plus
        ..colorFilter = ui.ColorFilter.matrix([
          accent ? 0 : ink, accent ? 0 : wideB, 0, 0, 0,
          tone * 0.85, tone * 0.45, 0, 0, 0,
          accent ? ink : 0, accent ? wideB : 0, 0, 0, 0,
          0, 0, 0, 0, 255,
        ]);
      field.save();
      field.translate(center.dx, center.dy);
      field.rotate(-glyph.rot - pose.roll);
      field.translate(-center.dx, -center.dy);
      field.drawImageRect(image, const ui.Rect.fromLTWH(0, 0, 128, 128), dst, fieldPaint);
      field.restore();
      if (accent && glyph.tint != null && ink > 0.001) {
        final color = glyph.tint!;
        final r = _channel(color, 16);
        final g = _channel(color, 8);
        final b = _channel(color, 0);
        final tintPaint = ui.Paint()
          ..blendMode = ui.BlendMode.plus
          ..colorFilter = ui.ColorFilter.matrix([
            r * ink, r * wideB, 0, 0, 0,
            g * ink, g * wideB, 0, 0, 0,
            b * ink, b * wideB, 0, 0, 0,
            ink, wideB, 0, 0, 0,
          ]);
        tint.save();
        tint.translate(center.dx, center.dy);
        tint.rotate(-glyph.rot - pose.roll);
        tint.translate(-center.dx, -center.dy);
        tint.drawImageRect(image, const ui.Rect.fromLTWH(0, 0, 128, 128), dst, tintPaint);
        tint.restore();
      }
    }
  }

  void _renderField(Size size, MetaphorPose pose, MetaphorCue cue, double time) {
    if (size.isEmpty || _fieldPlan == null || _layout == null) return;
    final ratio = _pixelRatio;
    final pixelWidth = (size.width * ratio).ceil();
    final pixelHeight = (size.height * ratio).ceil();
    if (pixelWidth <= 0 || pixelHeight <= 0) return;
    final fieldRecorder = ui.PictureRecorder();
    final tintRecorder = ui.PictureRecorder();
    final field = ui.Canvas(fieldRecorder)..scale(ratio);
    final tint = ui.Canvas(tintRecorder)..scale(ratio);
    for (final shape in _fieldPlan!.shapes) {
      _drawShape(field, tint, shape, time, _audio, size, pose);
    }
    for (final collision in _fieldPlan!.collisions) {
      _drawCollision(field, tint, collision, time, size, pose);
    }
    if (_beatPulse > 0.01) {
      final center = _project(0, 0, size, pose);
      final radius = (0.5 + (1 - _beatPulse) * 3) * size.height / pose.visibleHeight;
      field.drawCircle(
        center,
        radius,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ui.Color.fromARGB((_beatPulse * 120).round(), 255, 0, 0)
          ..blendMode = ui.BlendMode.plus,
      );
    }
    _drawGlyphs(field, tint, _layout!, time, metaphorReveal(cue, time), metaphorMelt(cue, time), size, pose);
    final nextField = fieldRecorder.endRecording().toImageSync(pixelWidth, pixelHeight);
    final nextTint = tintRecorder.endRecording().toImageSync(pixelWidth, pixelHeight);
    _fieldImage?.dispose();
    _tintImage?.dispose();
    _fieldImage = nextField;
    _tintImage = nextTint;
  }

  void _paintDevelop(ui.Canvas canvas, Size size, MetaphorDevelopParams params) {
    final field = _fieldImage;
    final tint = _tintImage;
    if (field == null || tint == null) return;
    if (_fragmentProgram == null) {
      final matrix = <double>[
        _channel(_palette.ink, 16), _channel(_palette.tone, 16), _channel(_palette.accent, 16), 0, 0,
        _channel(_palette.ink, 8), _channel(_palette.tone, 8), _channel(_palette.accent, 8), 0, 0,
        _channel(_palette.ink, 0), _channel(_palette.tone, 0), _channel(_palette.accent, 0), 0, 0,
        1, 1, 1, 0, 0,
      ];
      canvas.drawImageRect(
        field,
        ui.Rect.fromLTWH(0, 0, field.width.toDouble(), field.height.toDouble()),
        ui.Offset.zero & size,
        ui.Paint()..colorFilter = ui.ColorFilter.matrix(matrix),
      );
      return;
    }
    final shader = _fragmentProgram!.fragmentShader();
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, _pixelRatio);
    shader.setFloat(3, params.time);
    shader.setFloat(4, params.flow);
    shader.setFloat(5, params.grain);
    shader.setFloat(6, params.dot);
    shader.setFloat(7, params.angle);
    shader.setFloat(8, params.flood);
    shader.setFloat(9, params.invert);
    shader.setFloat(10, params.seed);
    shader.setFloat(11, params.seeThrough);
    shader.setFloat(12, _channel(_palette.paper, 16));
    shader.setFloat(13, _channel(_palette.paper, 8));
    shader.setFloat(14, _channel(_palette.paper, 0));
    shader.setFloat(15, _channel(_palette.ink, 16));
    shader.setFloat(16, _channel(_palette.ink, 8));
    shader.setFloat(17, _channel(_palette.ink, 0));
    shader.setFloat(18, _channel(_palette.accent, 16));
    shader.setFloat(19, _channel(_palette.accent, 8));
    shader.setFloat(20, _channel(_palette.accent, 0));
    shader.setFloat(21, _channel(_palette.tone, 16));
    shader.setFloat(22, _channel(_palette.tone, 8));
    shader.setFloat(23, _channel(_palette.tone, 0));
    shader.setImageSampler(0, field);
    shader.setImageSampler(1, tint);
    _activeShader?.dispose();
    _activeShader = shader;
    canvas.drawRect(ui.Offset.zero & size, ui.Paint()..shader = shader);
  }

  @override
  Widget build(BuildContext context) {
    _pixelRatio = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 2.0);
    final program = _metaphorProgram;
    if (program == null || program.cues.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      if (size.isEmpty) return const SizedBox.shrink();
      final time = _clockMs() / 1000.0;
      final cueIndex = program.cues.indexWhere((cue) => cue.start <= time && time < cue.end);
      final index = cueIndex < 0 ? (time < program.cues.first.start ? 0 : program.cues.length - 1) : cueIndex;
      final cue = program.cues[index];
      final aspect = size.width / size.height;
      _ensureCue(index, cue, aspect);
      final shot = findMetaphorShot(cue, resolveMetaphorCueTime(cue, time));
      final pose = metaphorPlannedPose(shot: shot, time: time, layout: _layout!, aspect: aspect);
      _renderField(size, pose, cue, time);
      final t = widget.stage.bGroupTunings;
      final params = metaphorDevelopParams(
        time: time,
        audio: _audio,
        shot: shot,
        flow: t.d('metaphor', 'flow', 1.0),
        grain: t.d('metaphor', 'grain', 1.0),
        halftone: t.d('metaphor', 'halftone', 1.0),
      ).withFlood(metaphorTransitionFlood(program, index, time));
      return CustomPaint(
        size: size,
        painter: _MetaphorPainter(palette: _palette, params: params, onPaint: _paintDevelop),
      );
    });
  }
}

Float32List _blurAlpha(Float32List source, int width, int height, int radius) {
  var current = Float32List.fromList(source);
  var temp = Float32List(source.length);
  int clampInt(int value, int min, int max) => value < min ? min : (value > max ? max : value);
  for (var pass = 0; pass < 3; pass++) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var sum = 0.0;
        for (var offset = -radius; offset <= radius; offset++) {
          sum += current[y * width + clampInt(x + offset, 0, width - 1)];
        }
        temp[y * width + x] = sum / (radius * 2 + 1);
      }
    }
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var sum = 0.0;
        for (var offset = -radius; offset <= radius; offset++) {
          sum += temp[clampInt(y + offset, 0, height - 1) * width + x];
        }
        current[y * width + x] = sum / (radius * 2 + 1);
      }
    }
  }
  return current;
}

class _MetaphorPainter extends CustomPainter {
  const _MetaphorPainter({
    required this.palette,
    required this.params,
    required this.onPaint,
  });
  final MetaphorPalette palette;
  final MetaphorDevelopParams params;
  final void Function(ui.Canvas, Size, MetaphorDevelopParams) onPaint;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    canvas.drawRect(ui.Offset.zero & size, ui.Paint()..color = palette.paper);
    onPaint(canvas, size, params);
  }

  @override
  bool shouldRepaint(covariant _MetaphorPainter oldDelegate) => true;
}

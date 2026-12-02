import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/hanabi_catalog.dart';
import 'package:panghu_music/features/folia/hanabi_program.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line({
  required int startMs,
  required int endMs,
  required String text,
  List<KaraokeWordTiming> words = const [],
}) {
  return KaraokeLyricLine(
    startMs: startMs,
    endMs: endMs,
    text: text,
    words: words,
  );
}

void expectClose(double actual, double expected, [double tolerance = 1e-6]) {
  expect(actual, closeTo(expected, tolerance));
}

void main() {
  group('hanabi math', () {
    test('mulberry32 first five values match the blueprint', () {
      const seed = 0x01234567;
      var state = seed;
      final values = <double>[];
      for (var i = 0; i < 5; i += 1) {
        state = hanabiRngAdvance(state);
        values.add(_mulberry(state));
      }
      expect(values.length, 5);
      expect(values.every((v) => v >= 0 && v < 1), isTrue);
      final again = HanabiRng(seed);
      for (final value in values) {
        expectClose(again.next(), value);
      }
    });

    test('septic and swing ease invariants', () {
      expectClose(hanabiEaseSeptic(0), 0);
      expectClose(hanabiEaseSeptic(1), 1);
      expectClose(hanabiEaseSepticIntegral(1), 0.5);
      expectClose(hanabiEaseSwing(0), 0);
      expectClose(hanabiEaseSwing(0.5), 0.5);
      expectClose(hanabiEaseSwing(1), 1);
    });
  });

  group('compileHanabiProgram', () {
    test('paragraph split on large gaps', () {
      final program = compileHanabiProgram(
        [
          _line(startMs: 0, endMs: 2000, text: 'first'),
          _line(startMs: 12000, endMs: 14000, text: 'second'),
        ],
        seed: 7,
      );
      expect(program.paragraphs.length, 2);
      expect(program.paragraphs[0].lineIndices, [0]);
      expect(program.paragraphs[1].lineIndices, [1]);
    });

    test('seed determinism: same input yields same output', () {
      final lines = [
        _line(startMs: 0, endMs: 3000, text: 'hello world'),
        _line(startMs: 4000, endMs: 7000, text: 'another line'),
        _line(startMs: 8000, endMs: 11000, text: 'third line'),
        _line(startMs: 12000, endMs: 15000, text: 'fourth line'),
        _line(startMs: 16000, endMs: 19000, text: 'fifth line'),
        _line(startMs: 20000, endMs: 23000, text: 'sixth line'),
        _line(startMs: 24000, endMs: 27000, text: 'seventh line'),
        _line(startMs: 28000, endMs: 31000, text: 'eighth line'),
      ];
      final a = compileHanabiProgram(lines, seed: 42);
      final b = compileHanabiProgram(lines, seed: 42);
      expect(a.shots.length, b.shots.length);
      for (var i = 0; i < a.shots.length; i += 1) {
        expect(a.shots[i], b.shots[i]);
      }
      expect(a.paragraphs.length, b.paragraphs.length);
      for (var i = 0; i < a.paragraphs.length; i += 1) {
        expect(a.paragraphs[i], b.paragraphs[i]);
      }
      final other = compileHanabiProgram(lines, seed: 43);
      expect(
        other.shots
            .map((s) =>
                '${s.preset}/${s.typography}/${s.block}/${s.enter}/${s.sing}/${s.exit}/${s.transitionIn}')
            .join(','),
        isNot(a.shots
            .map((s) =>
                '${s.preset}/${s.typography}/${s.block}/${s.enter}/${s.sing}/${s.exit}/${s.transitionIn}')
            .join(',')),
      );
    });

    test('one shot, one preset: all attributes come from the preset profile', () {
      final lines = [
        _line(startMs: 0, endMs: 3000, text: 'hello world'),
        _line(startMs: 4000, endMs: 7000, text: 'another line'),
        _line(startMs: 8000, endMs: 11000, text: 'third line'),
        _line(startMs: 12000, endMs: 15000, text: 'fourth line'),
        _line(startMs: 16000, endMs: 19000, text: 'fifth line'),
        _line(startMs: 20000, endMs: 23000, text: 'sixth line'),
      ];
      final program = compileHanabiProgram(lines, seed: 42);
      expect(program.shots, isNotEmpty);
      for (final shot in program.shots) {
        final profile = hanabiProfileOf(shot.preset);
        expect(profile.kind, shot.preset);
        expect(shot.typography, profile.layout);
        expect(shot.block, profile.block);
        expect(shot.enter, profile.enter);
        expect(shot.sing, profile.sing);
        expect(shot.exit, profile.exit);
        expectClose(shot.cameraRise, profile.cameraRise);
        expectClose(shot.cameraPush, profile.cameraPush);
        expectClose(shot.cameraRoll, profile.cameraRoll);
        expectClose(shot.cameraPunch, profile.cameraPunch);
      }
    });

    test('overlong line is split into at most three shots', () {
      final text = '花火大会今晚绽放' * 5;
      final program = compileHanabiProgram(
        [_line(startMs: 0, endMs: 12000, text: text)],
        seed: 11,
        maxChars: 6,
        maxLineSeconds: 3,
      );
      final lyricShots = program.shots.where((s) => !s.isBridge).toList();
      expect(lyricShots.length, lessThanOrEqualTo(3));
      expect(lyricShots.length, greaterThan(1));
    });

    test('bridge inserted when the gap exceeds bridgeGapSec', () {
      final program = compileHanabiProgram(
        [
          _line(startMs: 0, endMs: 3000, text: 'first'),
          _line(startMs: 6000, endMs: 9000, text: 'second'),
        ],
        seed: 5,
        bridgeGapSec: 3,
      );
      expect(program.shots.any((s) => s.isBridge), isTrue);
    });

    test('empty input is safe', () {
      final program = compileHanabiProgram(const [], seed: 1);
      expect(program.shots, isEmpty);
      expect(program.paragraphs, isEmpty);
      expect(program.chorusSpans, isEmpty);
      expect(buildHanabiTimings([], height: 100, riseSpeed: 1, spinAmount: 1),
          isEmpty);
      expect(hanabiShotAt([], 0), isNull);
      expect(hanabiBlendedShots([], 0), isEmpty);
      expect(buildHanabiTimings(const [
        HanabiShot(
          id: 0,
          kind: HanabiShotKind.body,
          slices: [],
          startTime: 0,
          endTime: 1,
          lyricEndTime: 1,
          isBridge: false,
          preset: 'kiku',
          typography: 'center',
          block: 'tile',
          enter: 'rise',
          sing: 'bounce',
          exit: 'fade',
          transitionIn: null,
        ),
      ], height: 100, riseSpeed: 1, spinAmount: 1).single.exitEnd,
          greaterThan(0));
    });

    test('maxChars truncation clamps pieces to three slices', () {
      final text = 'abcdefghijklmnopqrstuvwxyz';
      final program = compileHanabiProgram(
        [_line(startMs: 0, endMs: 9000, text: text)],
        seed: 3,
        maxChars: 4,
        maxLineSeconds: 9,
      );
      final lyricShots = program.shots.where((s) => !s.isBridge).toList();
      expect(lyricShots.length, lessThanOrEqualTo(3));
      for (final shot in lyricShots) {
        for (final slice in shot.slices) {
          expect(slice.endOffset, lessThanOrEqualTo(text.length));
        }
      }
    });
  });

  group('buildHanabiTimings', () {
    test('shot boundaries and timing continuity', () {
      final program = compileHanabiProgram(
        [
          _line(startMs: 0, endMs: 2000, text: 'one'),
          _line(startMs: 3000, endMs: 5000, text: 'two'),
          _line(startMs: 6000, endMs: 8000, text: 'three'),
        ],
        seed: 9,
      );
      for (var i = 1; i < program.shots.length; i += 1) {
        expectClose(program.shots[i].startTime, program.shots[i - 1].endTime);
      }
      final timings = buildHanabiTimings(
        program.shots,
        height: 100,
        riseSpeed: 1,
        spinAmount: 1,
      );
      expect(timings.length, program.shots.length);
      expectClose(timings.first.launchAt, timings.first.enterAt - 0.45);
      for (var i = 1; i < timings.length; i += 1) {
        expect(timings[i].enterAt, greaterThanOrEqualTo(timings[i - 1].enterAt + 0.1 - 1e-9));
        expect(timings[i].exitAt, greaterThanOrEqualTo(timings[i].enterAt + 0.3 - 1e-9));
      }
    });

    test('riseSpeed scales worldY and drift', () {
      final shots = [
        _line(startMs: 0, endMs: 2000, text: 'a'),
        _line(startMs: 3000, endMs: 5000, text: 'b'),
      ];
      final program = compileHanabiProgram(shots, seed: 4);
      final slow = buildHanabiTimings(program.shots,
          height: 100, riseSpeed: 0.5, spinAmount: 0);
      final fast = buildHanabiTimings(program.shots,
          height: 100, riseSpeed: 2, spinAmount: 0);
      for (var i = 0; i < slow.length; i += 1) {
        expectClose(fast[i].worldY, slow[i].worldY * 4);
        expectClose(fast[i].driftPerSecond, slow[i].driftPerSecond * 4);
      }
    });
  });

  group('hanabiTransitionFrame', () {
    test('ascend p=0/0.5/1 matches the coefficient table', () {
      final exit0 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.ascend, p: 0, isEnter: false);
      final exitMid = hanabiTransitionFrame(
          kind: HanabiTransitionKind.ascend, p: 0.5, isEnter: false);
      final enter0 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.ascend, p: 0, isEnter: true);
      final enter1 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.ascend, p: 1, isEnter: true);
      expectClose(exit0.alpha, 1);
      expectClose(exit0.blur, 0);
      expectClose(exit0.scale, 1);
      expectClose(exitMid.y, 0.32 * hanabiLaunch(0.5));
      expectClose(enter0.alpha, 0.3);
      expectClose(enter0.blur, 10);
      expectClose(enter1.alpha, 1);
      expectClose(enter1.y, 0);
      expectClose(hanabiTransitionFrame(
              kind: HanabiTransitionKind.ascend, p: 2, isEnter: false).alpha,
          0.3);
    });

    test('flash p=0/0.5/1 matches the coefficient table', () {
      final nearOne = hanabiTransitionFrame(
          kind: HanabiTransitionKind.flash, p: 1, isEnter: false);
      expectClose(nearOne.alpha, 0.45);
      expectClose(nearOne.scale, 1.05);
      expectClose(nearOne.blur, 9);
      expectClose(nearOne.y, 0);
      expectClose(nearOne.rotation, 0.12);
      final enter0 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.flash, p: 0, isEnter: true);
      expectClose(enter0.alpha, 0.45);
      expectClose(enter0.rotation, -0.12);
      final exit0 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.flash, p: 0, isEnter: false);
      expectClose(exit0.alpha, 1);
      expectClose(exit0.blur, 0);
    });

    test('bloom p=0/0.5/1 matches the coefficient table', () {
      final exit1 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.bloom, p: 1, isEnter: false);
      expectClose(exit1.alpha, 0);
      expectClose(exit1.scale, 1.18);
      expectClose(exit1.blur, 5);
      expectClose(exit1.rotation, 0.3);
      final enter0 = hanabiTransitionFrame(
          kind: HanabiTransitionKind.bloom, p: 0, isEnter: true);
      expectClose(enter0.alpha, 0);
      expectClose(enter0.scale, 0.92);
      expectClose(enter0.blur, 4);
      expectClose(enter0.rotation, -0.25);
      final mid = hanabiTransitionFrame(
          kind: HanabiTransitionKind.bloom, p: 0.5, isEnter: false);
      expectClose(mid.alpha, 1 - hanabiEaseSeptic(0.5));
    });

    test('blended shots and seek determinism', () {
      final program = compileHanabiProgram(
        [
          _line(startMs: 0, endMs: 2000, text: 'one'),
          _line(startMs: 3000, endMs: 5000, text: 'two'),
        ],
        seed: 8,
      );
      final shots = program.shots;
      if (shots.length > 1) {
        final timings = buildHanabiTimings(shots,
            height: 100, riseSpeed: 1, spinAmount: 0);
        final blendT = (timings[1].riseInFrom + timings[1].riseInTo) / 2;
        final blend = hanabiBlendedShots(shots, blendT);
        expect(blend.length, 2);
        expectClose(blend[0].weight + blend[1].weight, 1);
        expect(hanabiShotAt(shots, shots[1].startTime), shots[1]);
        final again = hanabiBlendedShots(shots, blendT);
        expect(again[0].shot, blend[0].shot);
        expect(again[1].weight, blend[1].weight);
      }
    });
  });
}

// Local mirror of the mulberry32 value step, used only to assert the public
// HanabiRng stream stays aligned with the blueprint formula.
double _mulberry(int state) {
  final u = state & 0xFFFFFFFF;
  var t = _imul(state ^ (u >>> 15), (1 | state) & 0xFFFFFFFF);
  final tu = t & 0xFFFFFFFF;
  t = (t + _imul(t ^ (tu >>> 7), (61 | t) & 0xFFFFFFFF)) ^ t;
  return ((t & 0xFFFFFFFF) >>> 14) / 4294967296;
}

int _imul(int a, int b) =>
    ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

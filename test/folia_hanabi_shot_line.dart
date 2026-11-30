import 'package:panghu_music/features/folia/hanabi_program.dart';
import 'package:panghu_music/features/folia/hanabi_shot_line.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';
import 'package:test/test.dart';

HanabiShot _shot({
  required int id,
  required double start,
  required double end,
  required List<HanabiSlice> slices,
  HanabiTransitionKind? transitionIn,
}) {
  return HanabiShot(
    id: id,
    kind: HanabiShotKind.body,
    slices: slices,
    startTime: start,
    endTime: end,
    lyricEndTime: end,
    isBridge: false,
    preset: 'p',
    typography: 't',
    block: 'b',
    enter: 'ascend',
    sing: 'rise',
    exit: 'fade',
    transitionIn: transitionIn,
  );
}

void main() {
  group('hanabiShotLineWords', () {
    test('字符偏移按比例映射，不直接加到 startMs', () {
      final line = KaraokeLyricLine(
        startMs: 10000,
        endMs: 14000,
        text: 'ABCDEFGHIJ',
        words: const [
          KaraokeWordTiming(text: 'ABC', startMs: 10000, endMs: 11200),
          KaraokeWordTiming(text: 'DEFGHIJ', startMs: 11200, endMs: 14000),
        ],
      );
      final words = hanabiShotLineWords(
        line: line,
        slices: const [
          HanabiSlice(lineIndex: 0, startOffset: 5, endOffset: 10),
        ],
        lineText: line.text,
      );
      expect(words, hasLength(1));
      expect(words.first.text, 'FGHIJ');
      // 词内比例：(5-3)/7=2/7 -> 11200+2800*(2/7)=12000
      expect(words.first.startMs, 12000);
      expect(words.first.endMs, 14000);
    });

    test('整行无逐词时间时按整行比例映射', () {
      final line = KaraokeLyricLine(
        startMs: 1000,
        endMs: 5000,
        text: '0123456789',
      );
      final words = hanabiShotLineWords(
        line: line,
        slices: const [HanabiSlice(lineIndex: 0, startOffset: 2, endOffset: 6)],
        lineText: line.text,
      );
      expect(words, hasLength(1));
      expect(words.first.text, '2345');
      expect(words.first.startMs, 1800);
      expect(words.first.endMs, 3400);
    });

    test('多 slice 合并成多词并插入空格词', () {
      final line = KaraokeLyricLine(
        startMs: 0,
        endMs: 10000,
        text: 'HELLOWORLD',
        words: const [
          KaraokeWordTiming(text: 'HELLO', startMs: 0, endMs: 5000),
          KaraokeWordTiming(text: 'WORLD', startMs: 5000, endMs: 10000),
        ],
      );
      final words = hanabiShotLineWords(
        line: line,
        slices: const [
          HanabiSlice(lineIndex: 0, startOffset: 0, endOffset: 5),
          HanabiSlice(lineIndex: 0, startOffset: 5, endOffset: 10),
        ],
        lineText: line.text,
      );
      expect(words.map((w) => w.text), ['HELLO', ' ', 'WORLD']);
      expect(words.first.startMs, 0);
      expect(words[1].startMs, 5000);
      expect(words[1].endMs, 5000);
      expect(words.last.startMs, 5000);
    });
  });

  group('hanabiActiveShots', () {
    test('多 shot 生命窗重叠时同时返回前句与后句', () {
      final shotA = _shot(
        id: 1,
        start: 10,
        end: 16,
        slices: const [HanabiSlice(lineIndex: 0, startOffset: 0, endOffset: 2)],
      );
      final shotB = _shot(
        id: 2,
        start: 15,
        end: 20,
        slices: const [HanabiSlice(lineIndex: 0, startOffset: 2, endOffset: 4)],
      );
      final program = HanabiProgram(
        shots: [shotA, shotB],
        paragraphs: [
          HanabiParagraph(
            id: 1,
            startTime: 10,
            endTime: 16,
            lineIndices: const [0],
            shots: [shotA],
            transitionOut: HanabiTransitionKind.ascend,
          ),
          HanabiParagraph(
            id: 2,
            startTime: 16,
            endTime: 20,
            lineIndices: const [0],
            shots: [shotB],
            transitionOut: HanabiTransitionKind.ascend,
          ),
        ],
        chorusSpans: const [],
      );
      final active = hanabiActiveShots(program: program, tSec: 15.5);
      expect(active.map((e) => e.shot.id), [1, 2]);
      expect(active.every((e) => e.weight > 0), isTrue);
    });
  });

  group('hanabiParagraphFrame', () {
    test('exit 时长由 transition 决定，不是 0.5s 硬编码', () {
      final ascend = hanabiParagraphFrame(
        tSec: 20.5,
        lifeStart: 0,
        lifeEnd: 21,
        transition: HanabiTransitionKind.ascend,
      );
      expect(ascend.exitTotalMs, 1100);
      expect(ascend.alpha, lessThan(1));

      final bloom = hanabiParagraphFrame(
        tSec: 20,
        lifeStart: 0,
        lifeEnd: 21,
        transition: HanabiTransitionKind.bloom,
      );
      expect(bloom.exitTotalMs, 1100);

      final flash = hanabiParagraphFrame(
        tSec: 20,
        lifeStart: 0,
        lifeEnd: 21,
        transition: HanabiTransitionKind.flash,
      );
      expect(flash.exitTotalMs, 500);
      expect(ascend.exitTotalMs, isNot(flash.exitTotalMs));
    });
  });
}

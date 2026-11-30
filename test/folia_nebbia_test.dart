import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/nebbia_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics({bool empty = false}) {
  if (empty) return const KaraokeLyrics([]);
  return KaraokeLyrics([
    KaraokeLyricLine(
      startMs: 0,
      endMs: 2000,
      text: '雾中写字',
      words: const [
        KaraokeWordTiming(text: '雾中', startMs: 0, endMs: 1000),
        KaraokeWordTiming(text: '写字', startMs: 1000, endMs: 2000),
      ],
    ),
    const KaraokeLyricLine(startMs: 2000, endMs: 4000, text: '夜色风景'),
  ]);
}

FoliaStageContext _stage({
  required Duration position,
  bool playing = false,
  bool emptyLyrics = false,
  bool envelope = false,
}) =>
    FoliaStageContext(
      lyrics: _lyrics(empty: emptyLyrics),
      theme: FoliaTheme.fallback,
      analysis: const Stream.empty(),
      songId: 'nebbia-test',
      positionNow: () => position,
      playingNow: () => playing,
      envelopeSource: envelope
          ? FoliaApproxEnvelopeSource.fixed(
              const AudioBands(bass: 0.2, lowMid: 0.1, mid: 0.4, vocal: 0.8, treble: 0.3),
            )
          : null,
    );

void main() {
  group('nebbia 样式身份', () {
    testWidgets('id / label / builder', (tester) async {
      final style = nebbiaStageStyle();
      expect(style.id, 'nebbia');
      expect(style.label, '雾笺');
      late BuildContext captured;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ));
      expect(
        style.builder(captured, _stage(position: Duration.zero)),
        isA<NebbiaStageWidget>(),
      );
    });
  });

  group('纯函数确定性', () {
    test('nebbiaSmooth 夹取并按 smoothstep 求值', () {
      expect(nebbiaSmooth(-1), 0);
      expect(nebbiaSmooth(0), 0);
      expect(nebbiaSmooth(0.5), closeTo(0.5, 1e-12));
      expect(nebbiaSmooth(1), 1);
      expect(nebbiaSmooth(2), 1);
    });

    test('nebbiaWriteSeconds 对齐蓝本 naturalWriteTime', () {
      expect(nebbiaWriteSeconds(4, 1), closeTo((4 * 0.28 + 3 * 0.06), 1e-12));
      expect(nebbiaWriteSeconds(0, 1), 0);
      expect(nebbiaWriteSeconds(4, 2), closeTo(nebbiaWriteSeconds(4, 1) / 2, 1e-12));
    });

    test('nebbiaFogStartMs = min(next, end+6s) + hold', () {
      expect(nebbiaFogStartMs(1000, 9000, 7), 14000);
      expect(nebbiaFogStartMs(1000, 3000, 7), 10000);
    });

    test('nebbiaLoudness 对齐 2**((top+17.4)/8) 并夹取', () {
      expect(nebbiaLoudness(-17.4), closeTo(1, 1e-12));
      expect(nebbiaLoudness(-100), 0.5);
      expect(nebbiaLoudness(100), 3);
    });

    test('nebbiaSyllablesForLine 逐字时间来自 folia_syllable_timing', () {
      final line = _lyrics().lines.first;
      final slices = nebbiaSyllablesForLine(
        line,
        Colors.white,
        const [],
      );
      expect(slices.map((s) => s.text).toList(),
          equals(['雾', '中', '写', '字']));
      expect(slices.first.startMs, 0);
      expect(slices.first.endMs, 500);
      expect(slices.last.endMs, 2000);
      expect(slices, equals(nebbiaSyllablesForLine(line, Colors.white, const [])));
    });

    test('nebbiaFogColor 日/夜配色来自报告 §3', () {
      expect(nebbiaFogColor(true).toARGB32(), 0xFF12141A);
      expect(nebbiaFogColor(false).toARGB32(), 0xFFDBE3EB);
    });
  });

  group('NebbiaStageWidget 渲染稳定性', () {
    Future<void> pump(WidgetTester tester, FoliaStageContext stage) =>
        tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: SizedBox.expand(child: NebbiaStageWidget(stage: stage)),
          ),
        ));

    testWidgets('有 envelope + playing 冻结时钟不崩', (tester) async {
      await pump(
        tester,
        _stage(
          position: const Duration(milliseconds: 1200),
          playing: false,
          envelope: true,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('无 envelope 不崩', (tester) async {
      await pump(
        tester,
        _stage(position: const Duration(milliseconds: 1000)),
      );
      await tester.pump(const Duration(milliseconds: 32));
      expect(tester.takeException(), isNull);
    });

    testWidgets('空歌词不崩', (tester) async {
      await pump(
        tester,
        _stage(position: Duration.zero, emptyLyrics: true),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('playing=true ticker 推进不崩', (tester) async {
      await pump(
        tester,
        _stage(
          position: const Duration(milliseconds: 500),
          playing: true,
          envelope: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 32));
      expect(tester.takeException(), isNull);
    });
  });
}

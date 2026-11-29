import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/blank_stage.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

void main() {
  FoliaStageContext makeStage() {
    final lyrics = KaraokeLyrics([
      const KaraokeLyricLine(
        startMs: 0,
        endMs: 2000,
        text: '应该显示的歌词',
        words: [
          KaraokeWordTiming(text: '应该', startMs: 0, endMs: 1000),
          KaraokeWordTiming(text: '显示', startMs: 1000, endMs: 2000),
        ],
      ),
    ]);
    return FoliaStageContext(
      lyrics: lyrics,
      theme: FoliaTheme.fallback,
      analysis: const Stream.empty(),
      songId: 'blank-test',
      positionNow: () => const Duration(milliseconds: 1000),
      playingNow: () => false,
    );
  }

  Widget buildHarness(Widget child) => MaterialApp(
    home: Scaffold(body: SizedBox(width: 800, height: 400, child: child)),
  );

  group('BlankStageWidget', () {
    testWidgets(
      'renders no text and throws no error even with lyrics present',
      (tester) async {
        await tester.pumpWidget(
          buildHarness(BlankStageWidget(stage: makeStage())),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // 蓝本 blank：一个歌词元素都不挂，屏幕上不应出现任何文字。
        expect(find.byType(Text), findsNothing);
        expect(find.text('应该显示的歌词'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('blankStageStyle', () {
    test('id / label 正确', () {
      final style = blankStageStyle();
      expect(style.id, 'blank');
      expect(style.label, '无歌词');
    });

    testWidgets('builder 产出 BlankStageWidget', (tester) async {
      final style = blankStageStyle();
      final stage = makeStage();
      late Widget built;
      await tester.pumpWidget(
        buildHarness(
          Builder(
            builder: (context) {
              built = style.builder(context, stage);
              return built;
            },
          ),
        ),
      );
      expect(built, isA<BlankStageWidget>());
      expect(tester.takeException(), isNull);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/classic_stage.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyricLine _line(int start, int end, String text,
    [List<KaraokeWordTiming> words = const []]) {
  return KaraokeLyricLine(
    startMs: start,
    endMs: end,
    text: text,
    words: words,
  );
}

Widget _wrap(FoliaStageContext stage) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 800, height: 400, child: ClassicStageWidget(stage: stage)),
    ),
  );
}

FoliaStageContext _stage(KaraokeLyrics lyrics, int Function() position) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'classic-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
  );
}

void main() {
  test('classicStageStyle exposes id classic and label 流光', () {
    final style = classicStageStyle();
    expect(style.id, 'classic');
    expect(style.label, '流光');
    expect(style.builder, isNotNull);
  });

  testWidgets('lights words up with three states and follows the clock',
      (tester) async {
    // Four single-character words, one second each, starting at 1000ms.
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
      const KaraokeWordTiming(text: '云', startMs: 3000, endMs: 4000),
      const KaraokeWordTiming(text: '涌', startMs: 4000, endMs: 5000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 5000, '风起云涌', words)]);
    var positionMs = 500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 100));

    // Before the first word's lookahead (1000 - 150 = 850ms) nothing shows.
    expect(find.text('风'), findsNothing);
    expect(find.text('云'), findsNothing);

    // First word is active.
    positionMs = 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('云'), findsNothing);

    // The passed first word stays (opacity 0.82), later words arrive.
    positionMs = 3500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('起'), findsOneWidget);
    expect(find.text('云'), findsOneWidget);
    expect(find.text('涌'), findsNothing);

    // Seek forward: all words active/passed.
    positionMs = 4800;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('涌'), findsOneWidget);
  });

  testWidgets('empty lyrics render nothing', (tester) async {
    await tester.pumpWidget(_wrap(_stage(const KaraokeLyrics([]), () => 1000)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ClassicStageWidget), findsOneWidget);
    expect(find.text('风'), findsNothing);
  });
}

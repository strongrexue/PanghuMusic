import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/partita_stage.dart';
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
      body: SizedBox(
        width: 900,
        height: 600,
        child: PartitaStageWidget(stage: stage),
      ),
    ),
  );
}

FoliaStageContext _stage(KaraokeLyrics lyrics, int Function() position) {
  return FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'partita-test',
    positionNow: () => Duration(milliseconds: position()),
    playingNow: () => false,
  );
}

void main() {
  test('partitaStageStyle exposes id partita and label 云阶', () {
    final style = partitaStageStyle();
    expect(style.id, 'partita');
    expect(style.label, '云阶');
    expect(style.builder, isNotNull);
  });

  testWidgets('splits one line into staggered rows and lights words up',
      (tester) async {
    // Eight single-character words, one second each, starting at 1000ms.
    // With a 600px stage, rowCount = floor(600*0.65/100) = 3, so the line
    // is split into up to three visually staggered rows.
    final words = <KaraokeWordTiming>[
      for (var i = 0; i < 8; i++)
        KaraokeWordTiming(
          text: '云${i + 1}',
          startMs: 1000 + i * 1000,
          endMs: 2000 + i * 1000,
        ),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 9000, '云阶测试词句', words)]);
    var positionMs = 500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 100));

    // Before the first word's lookahead (1000 - 150 = 850ms) nothing shows.
    expect(find.text('云1'), findsNothing);

    // First word active; later words still waiting.
    positionMs = 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('云1'), findsOneWidget);
    expect(find.text('云5'), findsNothing);

    // Seek forward: earlier words become passed, later words arrive.
    positionMs = 5500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('云1'), findsOneWidget);
    expect(find.text('云5'), findsOneWidget);
    expect(find.text('云8'), findsNothing);

    // Layout: the line was split into multiple staggered rows. Each row has
    // a translate (stagger), a rotate, and a scale Transform.
    expect(find.byKey(const ValueKey<String>('partita-row-0')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('partita-row-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('partita-stagger-0')),
      findsOneWidget,
    );

    final translates = tester.widgetList<Transform>(
      find.byKey(const ValueKey<String>('partita-stagger-0')),
    );
    expect(translates.isNotEmpty, isTrue);
    // At least one staggered row is horizontally displaced.
    expect(translates.first.transform.getTranslation().x, isNonZero);
  });

  testWidgets('renders multiple lines across seeks', (tester) async {
    final first = _line(1000, 3000, '春风', [
      const KaraokeWordTiming(text: '春', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '风', startMs: 2000, endMs: 3000),
    ]);
    final second = _line(3000, 5000, '秋雨', [
      const KaraokeWordTiming(text: '秋', startMs: 3000, endMs: 4000),
      const KaraokeWordTiming(text: '雨', startMs: 4000, endMs: 5000),
    ]);
    final lyrics = KaraokeLyrics([first, second]);
    var positionMs = 1500;
    await tester.pumpWidget(_wrap(_stage(lyrics, () => positionMs)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('春'), findsOneWidget);
    expect(find.text('秋'), findsNothing);

    positionMs = 3500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('秋'), findsOneWidget);
  });

  testWidgets('empty lyrics render nothing', (tester) async {
    await tester.pumpWidget(_wrap(_stage(const KaraokeLyrics([]), () => 1000)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PartitaStageWidget), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('partita-row-0')), findsNothing);
  });
}

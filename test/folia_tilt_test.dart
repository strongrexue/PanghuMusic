import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/tilt_stage.dart';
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
      body: SizedBox(width: 800, height: 400, child: TiltStageWidget(stage: stage)),
    ),
  );
}

void main() {
  test('tiltStageStyle exposes id tilt and label 倾诉', () {
    final style = tiltStageStyle();
    expect(style.id, 'tilt');
    expect(style.label, '倾诉');
    expect(style.builder, isNotNull);
  });

  testWidgets('renders word-timed lyrics and follows the playback clock',
      (tester) async {
    // Four single-character words, each active for one second.
    final words = <KaraokeWordTiming>[
      const KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
      const KaraokeWordTiming(text: '起', startMs: 2000, endMs: 3000),
      const KaraokeWordTiming(text: '云', startMs: 3000, endMs: 4000),
      const KaraokeWordTiming(text: '涌', startMs: 4000, endMs: 5000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 5000, '风起云涌', words)]);
    var positionMs = 500;
    final stage = FoliaStageContext(
      lyrics: lyrics,
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'tilt-test',
      positionNow: () => Duration(milliseconds: positionMs),
      playingNow: () => false,
    );

    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));

    // Before the first word approaches nothing is rendered.
    expect(find.text('风'), findsNothing);
    expect(find.text('云'), findsNothing);

    // First word has arrived.
    positionMs = 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('云'), findsNothing);

    // Later words appear as the clock advances.
    positionMs = 3500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('风'), findsOneWidget);
    expect(find.text('起'), findsOneWidget);
    expect(find.text('云'), findsOneWidget);
  });

  testWidgets('glyphs use the accent ink by default (not plain white)',
      (tester) async {
    const words = <KaraokeWordTiming>[
      KaraokeWordTiming(text: '风', startMs: 1000, endMs: 2000),
    ];
    final lyrics = KaraokeLyrics([_line(1000, 2000, '风', words)]);
    final stage = FoliaStageContext(
      lyrics: lyrics,
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'tilt-color',
      positionNow: () => const Duration(milliseconds: 1500),
      playingNow: () => false,
    );

    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));

    final text = tester.widget<Text>(find.text('风'));
    // No wordColors data: the glyph must fall back to theme.accent, not
    // the near-white primary that made lyrics look uncoloured.
    expect(text.style?.color, FoliaTheme.fallback.accent);
  });

  testWidgets('empty lyrics render nothing', (tester) async {
    final stage = FoliaStageContext(
      lyrics: const KaraokeLyrics([]),
      theme: FoliaTheme.fallback,
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      songId: 'tilt-empty',
      positionNow: () => const Duration(milliseconds: 1000),
      playingNow: () => false,
    );
    await tester.pumpWidget(_wrap(stage));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(TiltStageWidget), findsOneWidget);
    expect(find.text('风'), findsNothing);
  });
}

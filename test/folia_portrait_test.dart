import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/sonnet_style.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

/// Portrait smoke test: every registered folia style (and the shared
/// common background) must render at a portrait phone size without
/// throwing. Styles lay their lyrics out from the stage size, so a
/// narrow/tall viewport must not overflow, misplace, or crash any
/// of them. Landscape rendering is covered by the per-style tests;
/// this file only pins the portrait half of the "folia portrait vs
/// folia landscape" pair.
void main() {
  final lyrics = KaraokeLyrics([
    KaraokeLyricLine(
      startMs: 0,
      endMs: 2000,
      text: '无论是后来',
      words: const [
        KaraokeWordTiming(text: '无论', startMs: 0, endMs: 400),
        KaraokeWordTiming(text: '是', startMs: 400, endMs: 600),
        KaraokeWordTiming(text: '后来', startMs: 600, endMs: 1800),
      ],
    ),
    KaraokeLyricLine(
      startMs: 2400,
      endMs: 3400,
      text: '故事怎么了',
      words: const [
        KaraokeWordTiming(text: '故事', startMs: 2400, endMs: 2800),
        KaraokeWordTiming(text: '怎么', startMs: 2800, endMs: 3200),
        KaraokeWordTiming(text: '了', startMs: 3200, endMs: 3400),
      ],
    ),
  ]);

  FoliaStageContext stage() => FoliaStageContext(
    lyrics: lyrics,
    theme: FoliaTheme.fallback,
    analysis: const Stream<AudioAnalysisFrame>.empty(),
    songId: 'portrait-test',
    positionNow: () => const Duration(milliseconds: 1000),
    playingNow: () => false,
  );

  testWidgets('every registered style renders in portrait', (tester) async {
    final registry = FoliaStageRegistry();
    registerFoliaStyles(registry);
    expect(registry.styles.length, 15);

    for (final style in registry.styles) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 844,
              child: Builder(
                builder: (context) => style.builder(context, stage()),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.takeException(),
        isNull,
        reason: 'style ${style.id} (${style.label}) threw in portrait',
      );
    }
  });

  testWidgets('the common background renders in portrait', (tester) async {
    final registry = FoliaStageRegistry();
    registerFoliaStyles(registry);
    final background = registry.backgroundById('common');
    expect(background, isNotNull);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            height: 844,
            child: Builder(
              builder: (context) => background!.builder(context, stage()),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}

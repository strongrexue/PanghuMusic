import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_latent_background.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('shader compilation', () {
    for (final asset in <String>[
      'shaders/latent_mesh_gradient.frag',
      'shaders/latent_dithering.frag',
    ]) {
      test('$asset compiles via FragmentProgram', () async {
        final program = await ui.FragmentProgram.fromAsset(asset);
        expect(program, isNotNull);
        expect(program.fragmentShader, isA<ui.FragmentShader Function()>());
        program.fragmentShader().dispose();
      });
    }
  });

  group('latentStageBackground identity', () {
    test('id / label / builder', () {
      final FoliaStageBackground background = latentStageBackground();
      expect(background.id, 'latent');
      expect(background.label, '隐现');
      expect(background.builder, isNotNull);
    });

    testWidgets('builder builds a FoliaLatentBackground', (tester) async {
      final FoliaStageBackground background = latentStageBackground();
      final FoliaStageContext stage = FoliaStageContext(
        lyrics: const KaraokeLyrics(<KaraokeLyricLine>[]),
        theme: FoliaTheme.fallback,
        analysis: const Stream<AudioAnalysisFrame>.empty(),
        songId: 'latent-test',
        positionNow: () => Duration.zero,
        playingNow: () => false,
      );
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
        background.builder(captured, stage),
        isA<FoliaLatentBackground>(),
      );
    });
  });
}

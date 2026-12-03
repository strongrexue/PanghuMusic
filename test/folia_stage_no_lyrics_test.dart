// Folia stage with no lyrics: tapping the stage must still toggle
// the chrome (top bar + bottom transport bar), exactly like the
// lyrics case. The empty state used to return a bare Stack with no
// tap detector and no transport bar, so the chrome could never be
// shown while a lyric-less song was playing.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/core/ui/artwork_colors.dart';
import 'package:panghu_music/core/ui/flow_palette.dart';
import 'package:panghu_music/features/folia/folia_chrome.dart';
import 'package:panghu_music/features/folia/folia_stage_page.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/sonnet_style.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';
import 'package:panghu_music/features/player/player_audio_handler.dart';
import 'package:panghu_music/features/player/player_controller.dart';
import 'package:panghu_music/features/player/widgets/player_control_color.dart';
import 'package:panghu_music/features/player/widgets/transport_bar.dart';

class _SeededController extends PlayerController {
  _SeededController(super.ref, PlayerState initialState) {
    state = initialState;
  }
}

Future<ProviderContainer> _pumpNoLyricsStage(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  registerFoliaStyles();
  addTearDown(() {
    foliaStageRegistry.unregister('sonnet');
    foliaStageRegistry.unregisterBackground('common');
  });
  final preferences = await SharedPreferences.getInstance();
  final audioHandler = PlayerAudioHandler();
  addTearDown(() => unawaited(audioHandler.disposeHandler()));
  const state = PlayerState(
    track: PlayerTrack(
      id: 'tx:test-song:remote',
      kind: PlayerTrackKind.remote,
      title: '测试歌曲',
      artist: '测试歌手',
      album: '测试专辑',
      sourceLabel: 'QQ',
      qualityLabel: 'FLAC',
      remoteUrl: 'https://audio.example/test-song.mp3',
    ),
    lyrics: KaraokeLyrics([]),
    lyricLoading: false,
    playing: true,
    position: Duration.zero,
    duration: Duration(seconds: 200),
  );
  const artworkColors = ArtworkColors(
    baseColor: Colors.teal,
    palette: FlowPalette(
      baseArgb: 0xFF008080,
      accentsArgb: [0xFF008080],
    ),
    lyricInk: null,
  );
  late final ProviderContainer container;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        playerAudioHandlerProvider.overrideWithValue(audioHandler),
        playerControllerProvider.overrideWith(
          (ref) => _SeededController(ref, state),
        ),
        playerArtworkColorsProvider.overrideWith(
          (ref) async => artworkColors,
        ),
      ],
      child: Builder(
        builder: (context) {
          container = ProviderScope.containerOf(context);
          return const MaterialApp(home: Scaffold(body: FoliaStagePage()));
        },
      ),
    ),
  );
  await tester.pump();
  return container;
}

void main() {
  testWidgets('tapping the no-lyrics stage toggles the chrome',
      (tester) async {
    final container = await _pumpNoLyricsStage(tester);
    final chrome = container.read(foliaChromeProvider.notifier);

    // The empty state is shown, and the transport bar is mounted
    // even without lyrics.
    expect(find.text('暂无歌词'), findsOneWidget);
    expect(find.byType(TransportBar), findsOneWidget);

    // Chrome starts hidden while playing.
    expect(container.read(foliaChromeProvider), isFalse);

    // Tap the stage: the chrome shows.
    await tester.tapAt(tester.getCenter(find.byType(FoliaStagePage)));
    await tester.pump();
    expect(container.read(foliaChromeProvider), isTrue);

    // Tap again: it hides.
    await tester.tapAt(tester.getCenter(find.byType(FoliaStagePage)));
    await tester.pump();
    expect(container.read(foliaChromeProvider), isFalse);

    // Cancel the auto-hide timer, then pump the page away so its
    // timers (analysis, geometry) are cancelled in dispose.
    chrome.hide();
    await tester.pump();
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
  });
}

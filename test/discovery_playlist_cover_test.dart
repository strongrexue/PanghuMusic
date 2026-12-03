import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panghu_music/core/models/enums.dart';
import 'package:panghu_music/core/models/playlist_summary.dart';
import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/core/ui/app_toast.dart';
import 'package:panghu_music/features/discovery/widgets/discovery_playlist_cover.dart';
import 'package:panghu_music/features/discovery/widgets/masonry_playlist_grid.dart';

import 'helpers/prism_test_environment.dart';

void main() {
  group('discoveryCoverCacheSize', () {
    test('floors at 480 for small cards and DPR 1', () {
      expect(discoveryCoverCacheSize(178, 1.0), 480);
      expect(discoveryCoverCacheSize(240, 2.0), 480);
      expect(discoveryCoverCacheSize(100, 1.0), 480);
    });

    test('scales with display width and device pixel ratio', () {
      // Huawei landscape card (~263 logical px) at DPR 3.11.
      expect(discoveryCoverCacheSize(263, 3.11), 818);
      expect(discoveryCoverCacheSize(252, 3.0), 756);
    });

    test('caps at 1024', () {
      expect(discoveryCoverCacheSize(400, 3.0), 1024);
      expect(discoveryCoverCacheSize(800, 2.0), 1024);
    });
  });

  testWidgets('cover decode cache follows display width and DPR', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DiscoveryPlaylistCover(
            url: 'https://img.test/cover.jpg',
            size: 36,
            displayWidth: 252,
          ),
        ),
      ),
    );
    await tester.pump();
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 756);
    expect(image.memCacheHeight, 756);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cover decode cache stays at the 480 floor on DPR 1', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DiscoveryPlaylistCover(
            url: 'https://img.test/cover.jpg',
            size: 36,
            displayWidth: 178,
          ),
        ),
      ),
    );
    await tester.pump();
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 480);
    expect(tester.takeException(), isNull);
  });

  testWidgets('masonry cover width follows the column width', (tester) async {
    final portraitCover = await _coverWidth(tester, const Size(390, 2400));
    final landscapeCover = await _coverWidth(tester, const Size(800, 2400));
    // 390 wide: 2 columns -> 390/2 - 5 (half gap) = 190.
    expect(portraitCover, closeTo(190, 0.5));
    // 800 wide: 3 columns -> 800/3 - 5 (half gap) = 261.67.
    expect(landscapeCover, closeTo(261.67, 0.5));
    expect(landscapeCover, greaterThan(portraitCover));
    expect(tester.takeException(), isNull);
  });
}

Future<double> _coverWidth(WidgetTester tester, Size viewport) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = viewport;
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
  });
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  final items = List.generate(
    4,
    (index) => PlaylistSummary(
      id: '${index + 1}',
      name: '歌单 ${index + 1}',
      source: MusicSource.kw,
      coverUrl: 'https://img.test/cover_$index.jpg',
    ),
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        builder: (context, child) => buildPrismTestEnvironment(
          context,
          AppToastOverlay(child: child ?? const SizedBox.shrink()),
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [SliverMasonryPlaylistGrid(items: items)],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return tester.getSize(find.byType(DiscoveryPlaylistCover).first).width;
}

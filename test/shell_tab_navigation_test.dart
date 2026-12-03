import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:panghu_music/features/shell/shell_navigation.dart';

/// Minimal shell mirroring the app router: Home is branch 0, Discover is
/// branch 1 and owns `/discover/playlists/:source/:id`. The Home page pushes
/// the detail the same way the Home featured rail does (`context.push`).
GoRouter _buildTestRouter() {
  final tabShellKey = GlobalKey<StatefulNavigationShellState>();
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        key: tabShellKey,
        builder: (context, state, navigationShell) {
          return ShellTabNavigationScope(
            navigationKey: tabShellKey,
            child: Scaffold(
              body: navigationShell,
              bottomNavigationBar: _TestTabBar(
                location: state.uri.path,
                routeLocation: state.uri.toString(),
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            initialLocation: '/home',
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Home page'),
                      TextButton(
                        onPressed: () => context.push(
                          '/discover/playlists/kg/123',
                        ),
                        child: const Text('Open featured playlist'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: '/',
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Discover page'),
                      TextButton(
                        onPressed: () => context.push(
                          '/discover/playlists/kg/123',
                        ),
                        child: const Text('Open playlist detail'),
                      ),
                    ],
                  ),
                ),
              ),
              GoRoute(
                path: '/discover/playlists/:source/:id',
                builder: (context, state) =>
                    const Text('Playlist detail'),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: '/songs',
            routes: [
              GoRoute(
                path: '/songs',
                builder: (context, state) => const Text('Songs page'),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: '/settings',
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const Text('Settings page'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _TestTabBar extends ConsumerWidget {
  const _TestTabBar({required this.location, required this.routeLocation});

  final String location;
  final String routeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        for (final (label, path) in [
          ('Tab Home', '/home'),
          ('Tab Discover', '/'),
          ('Tab Songs', '/songs'),
          ('Tab Settings', '/settings'),
        ])
          Expanded(
            child: TextButton(
              onPressed: () => navigateToShellTab(
                context,
                ref,
                location,
                routeLocation,
                path,
              ),
              child: Text(label),
            ),
          ),
      ],
    );
  }
}

void main() {
  testWidgets(
    'tapping Home from a featured-playlist detail pushed from Home returns to Home',
    (tester) async {
      final router = _buildTestRouter();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);

      await tester.tap(find.text('Open featured playlist'));
      await tester.pumpAndSettle();
      expect(find.text('Playlist detail'), findsOneWidget);

      await tester.tap(find.text('Tab Home'));
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);
      expect(find.text('Playlist detail'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'switching back to Discover still restores its pushed detail page',
    (tester) async {
      final router = _buildTestRouter();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tab Discover'));
      await tester.pumpAndSettle();
      expect(find.text('Discover page'), findsOneWidget);

      await tester.tap(find.text('Open playlist detail'));
      await tester.pumpAndSettle();
      expect(find.text('Playlist detail'), findsOneWidget);

      await tester.tap(find.text('Tab Home'));
      await tester.pumpAndSettle();
      expect(find.text('Home page'), findsOneWidget);

      await tester.tap(find.text('Tab Discover'));
      await tester.pumpAndSettle();
      expect(find.text('Playlist detail'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tapping Discover from a playlist detail pushed from Home goes to Discover root',
    (tester) async {
      final router = _buildTestRouter();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open featured playlist'));
      await tester.pumpAndSettle();
      expect(find.text('Playlist detail'), findsOneWidget);

      await tester.tap(find.text('Tab Discover'));
      await tester.pumpAndSettle();
      expect(find.text('Discover page'), findsOneWidget);
      expect(find.text('Playlist detail'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

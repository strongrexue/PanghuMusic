import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/features/folia/folia_smart_settings.dart';
import 'package:panghu_music/features/folia/sonnet_params_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/prism_test_environment.dart';

void main() {
  group('SmartBeatSettings defaults (blueprint DEFAULT_SMART_BEAT_SETTINGS)', () {
    test('mode off, lens tear on at strength 1', () {
      const settings = SmartBeatSettings.defaults;
      expect(settings.mode, SmartBeatMode.off);
      expect(settings.lensTearEnabled, isTrue);
      expect(settings.lensTearStrength, 1);
      expect(settings.active, isFalse);
    });

    test('only mode on is active; cached is inactive here', () {
      expect(
        const SmartBeatSettings(mode: SmartBeatMode.on).active,
        isTrue,
      );
      // No offline pipeline and no stored beat data: cached
      // behaves exactly like off in this app.
      expect(
        const SmartBeatSettings(mode: SmartBeatMode.cached).active,
        isFalse,
      );
      expect(
        const SmartBeatSettings(mode: SmartBeatMode.off).active,
        isFalse,
      );
    });
  });

  group('SmartBeatSettings JSON', () {
    test('round-trip preserves mode, switch and strength', () {
      const settings = SmartBeatSettings(
        mode: SmartBeatMode.on,
        lensTearEnabled: false,
        lensTearStrength: 1.5,
      );
      expect(SmartBeatSettings.decode(settings.encode()), settings);
    });

    test('out-of-range strength clamps to 0–2, unknown mode falls back to off', () {
      final settings = SmartBeatSettings.fromJson({
        'mode': 'maybe',
        'lensTearStrength': 99,
      });
      expect(settings.mode, SmartBeatMode.off);
      expect(settings.lensTearStrength, 2);
      expect(
        SmartBeatSettings.fromJson({'lensTearStrength': -1}).lensTearStrength,
        0,
      );
    });

    test('garbage input falls back to defaults', () {
      expect(SmartBeatSettings.decode('not json'), SmartBeatSettings.defaults);
      expect(SmartBeatSettings.decode(null), SmartBeatSettings.defaults);
      expect(
        SmartBeatSettings.fromJson(['a list']),
        SmartBeatSettings.defaults,
      );
    });
  });

  group('GyroTiltSettings defaults (blueprint useGyroSettingsStore)', () {
    test('enabled, gain 0.40x', () {
      const settings = GyroTiltSettings.defaults;
      expect(settings.enabled, isTrue);
      expect(settings.gain, 0.4);
    });

    test('round-trip and gain clamp 0.2–2.5', () {
      const settings = GyroTiltSettings(enabled: false, gain: 2.5);
      expect(GyroTiltSettings.decode(settings.encode()), settings);
      expect(GyroTiltSettings.fromJson({'gain': 99}).gain, 2.5);
      expect(GyroTiltSettings.fromJson({'gain': 0}).gain, 0.2);
      expect(GyroTiltSettings.fromJson({'gain': 'nope'}).gain, 0.4);
      expect(GyroTiltSettings.decode('not json'), GyroTiltSettings.defaults);
      expect(GyroTiltSettings.decode(null), GyroTiltSettings.defaults);
    });
  });

  group('smart settings persistence', () {
    late SharedPreferences prefs;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
    });

    tearDown(() => container.dispose());

    test('smart beat update writes JSON and reset clears the key', () async {
      final notifier = container.read(smartBeatSettingsProvider.notifier);
      expect(container.read(smartBeatSettingsProvider), SmartBeatSettings.defaults);

      await notifier.update((s) => s.copyWith(mode: SmartBeatMode.on));
      expect(container.read(smartBeatSettingsProvider).mode, SmartBeatMode.on);
      expect(prefs.getString('folia_smart_beat'), contains('"mode":"on"'));

      await notifier.resetToDefaults();
      expect(container.read(smartBeatSettingsProvider), SmartBeatSettings.defaults);
      expect(prefs.containsKey('folia_smart_beat'), isFalse);
    });

    test('gyro update writes JSON and reset clears the key', () async {
      final notifier = container.read(gyroTiltSettingsProvider.notifier);
      expect(container.read(gyroTiltSettingsProvider), GyroTiltSettings.defaults);

      await notifier.update((g) => g.copyWith(gain: 1.2));
      expect(container.read(gyroTiltSettingsProvider).gain, 1.2);
      expect(prefs.getString('folia_gyro_tilt'), contains('"gain":1.2'));

      await notifier.resetToDefaults();
      expect(container.read(gyroTiltSettingsProvider), GyroTiltSettings.defaults);
      expect(prefs.containsKey('folia_gyro_tilt'), isFalse);
    });
  });

  group('SonnetParamsSheet smart groups', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Future<void> pumpDrawer(WidgetTester tester) async {
      // Tall viewport: the drawer is a ListView and only builds
      // visible rows.
      tester.view.physicalSize = const Size(800, 4200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            builder: buildPrismTestEnvironment,
            home: const Scaffold(
              body: Align(
                alignment: Alignment.centerRight,
                child: SonnetParamsSheet(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the smart beat and gyro groups', (tester) async {
      await pumpDrawer(tester);
      // 推镜裂光随样式变，收在默认的「歌词动画」tab。
      // 「推镜裂光」既是 _Group 标题又是组内开关，故出现两次。
      expect(find.text('推镜裂光'), findsNWidgets(2));
      expect(find.text('推镜裂光强度'), findsOneWidget);
      // 智能动感 / 陀螺仪适配已移到「全局」tab。
      await tester.tap(find.text('全局'));
      await tester.pumpAndSettle();
      expect(find.text('智能动感'), findsOneWidget);
      expect(find.text('只用已分析'), findsOneWidget);
      // Cached mode has no offline pipeline: switching to it
      // shows the drawer note saying so.
      await tester.tap(find.text('只用已分析'));
      await tester.pump();
      expect(find.textContaining('等同于关闭'), findsOneWidget);
      expect(find.text('陀螺仪适配'), findsOneWidget);
      expect(find.text('镜头随手机倾斜'), findsOneWidget);
      expect(find.text('倾斜灵敏度'), findsOneWidget);
      expect(find.text('×0.40'), findsOneWidget);
      // The four per-background toggles have no counterpart here.
      expect(find.text('场景'), findsNothing);
      expect(find.text('封面粒子'), findsNothing);
      expect(find.text('音域回响'), findsNothing);
      expect(find.text('町景'), findsNothing);
    });

    testWidgets('turning smart beat on writes the mode', (tester) async {
      await pumpDrawer(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SonnetParamsSheet)),
      );
      expect(container.read(smartBeatSettingsProvider).mode, SmartBeatMode.off);
      // 模式分段控件在「全局」tab。
      await tester.tap(find.text('全局'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('开启'));
      await tester.pump();
      expect(container.read(smartBeatSettingsProvider).mode, SmartBeatMode.on);
    });
  });
}

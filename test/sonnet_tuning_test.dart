import 'package:flutter/material.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/core/storage/settings_store.dart';
import 'package:panghu_music/features/folia/sonnet_mg.dart';
import 'package:panghu_music/features/folia/sonnet_params_drawer.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';
import 'package:panghu_music/features/player/widgets/player_popup_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/prism_test_environment.dart';

void main() {
  group('SonnetTuning defaults (blueprint DEFAULT_SONNET_TUNING)', () {
    test('all 18 fields match the blueprint', () {
      const tuning = SonnetTuning.defaults;
      expect(tuning.cameraIntensity, 0.7);
      expect(tuning.typographyMotion, 1);
      expect(tuning.mgDensity, 1);
      expect(tuning.postProcessEnabled, isFalse);
      expect(tuning.postProcessGrain, 0.2);
      expect(tuning.postProcessContrast, 0);
      expect(tuning.postProcessRgbShift, 0);
      expect(tuning.postProcessLensDistortion, 0.3);
      expect(tuning.postProcessLensDispersion, 0.6);
      expect(tuning.postProcessHalftone, 0);
      expect(tuning.postProcessVignette, 0.85);
      expect(tuning.outerFrameMode, SonnetOuterFrameMode.full);
      expect(tuning.showOnlyText, isFalse);
      expect(tuning.showGuide, isTrue);
      expect(tuning.showBackgroundMg, isTrue);
      expect(tuning.showFixedGeo, isTrue);
      expect(tuning.showGiantDecorativeText, isTrue);
      expect(tuning.showBackgroundDecor, isTrue);
      expect(tuning.enableTransitions, isTrue);
    });

    test('common background defaults match the blueprint', () {
      const common = FoliaCommonBackgroundSettings.defaults;
      expect(common.disableVignette, isFalse);
      expect(common.disableGeometricBackground, isFalse);
      expect(common.useCoverColorBg, isFalse);
      expect(common.opacity, 0.75);
    });

    test('folium tunables default to identity (x1)', () {
      const tunables = SonnetTunables.defaults;
      expect(tunables.cameraScale, 1);
      expect(tunables.motionScale, 1);
      expect(tunables.breathScale, 1);
      expect(tunables.parallaxScale, 1);
      expect(tunables.mgSwimScale, 1);
      expect(tunables.driftScale, 1);
      expect(tunables.caScale, 1);
      expect(tunables.ghostScale, 1);
      expect(tunables.transitionMotionScale, 1);
      expect(tunables.transitionBlurScale, 1);
      expect(tunables.transitionGlitchScale, 1);
    });
  });

  group('SonnetTuning JSON', () {
    test('round-trip preserves every field', () {
      const tuning = SonnetTuning(
        cameraIntensity: 0.35,
        typographyMotion: 1.5,
        mgDensity: 0.5,
        postProcessEnabled: true,
        postProcessGrain: 0.8,
        postProcessContrast: 0.4,
        postProcessRgbShift: 0.1,
        postProcessLensDistortion: 1.2,
        postProcessLensDispersion: 0.9,
        postProcessHalftone: 0.7,
        postProcessVignette: 1.6,
        outerFrameMode: SonnetOuterFrameMode.frame,
        showOnlyText: true,
        showGuide: false,
        showBackgroundMg: false,
        showFixedGeo: false,
        showGiantDecorativeText: false,
        showBackgroundDecor: false,
        enableTransitions: false,
      );
      expect(SonnetTuning.decode(tuning.encode()), tuning);
      const common = FoliaCommonBackgroundSettings(
        disableVignette: true,
        disableGeometricBackground: true,
        useCoverColorBg: true,
        opacity: 0.5,
      );
      expect(
        FoliaCommonBackgroundSettings.decode(common.encode()),
        common,
      );
    });

    test('out-of-range values clamp to the blueprint ranges', () {
      final tuning = SonnetTuning.fromJson({
        'cameraIntensity': -1,
        'typographyMotion': 5,
        'mgDensity': -0.5,
        'postProcessGrain': 2,
        'postProcessVignette': -1,
        'outerFrameMode': 'bogus',
      });
      expect(tuning.cameraIntensity, 0);
      expect(tuning.typographyMotion, 2);
      expect(tuning.mgDensity, 0);
      expect(tuning.postProcessGrain, 1);
      expect(tuning.postProcessVignette, 0);
      expect(tuning.outerFrameMode, SonnetOuterFrameMode.full);
      // Untouched fields keep their defaults.
      expect(tuning.showGuide, isTrue);
      expect(tuning.postProcessLensDispersion, 0.6);
    });

    test('legacy stored JSON with the removed render keys still parses', () {      // Pre-removal stored values carried textureResolution /
      // renderScale / renderAntialias; fromJson only reads known
      // keys, so the old keys are silently ignored and the rest
      // of the stored tuning survives.
      final tuning = SonnetTuning.fromJson({
        'textureResolution': 2.5,
        'renderScale': '2',
        'renderAntialias': 'off',
        'cameraIntensity': 0.35,
        'showGuide': false,
      });
      expect(tuning.cameraIntensity, 0.35);
      expect(tuning.showGuide, isFalse);
      expect(tuning.encode(), isNot(contains('textureResolution')));
      expect(tuning.encode(), isNot(contains('renderScale')));
      expect(tuning.encode(), isNot(contains('renderAntialias')));
    });

    test('garbage input falls back to defaults', () {
      expect(SonnetTuning.decode('not json'), SonnetTuning.defaults);
      expect(SonnetTuning.decode(null), SonnetTuning.defaults);
      expect(SonnetTuning.fromJson(['a list']), SonnetTuning.defaults);
      expect(
        FoliaCommonBackgroundSettings.decode('{bad'),
        FoliaCommonBackgroundSettings.defaults,
      );
    });
  });

  group('SonnetTunables JSON', () {
    test('round-trip preserves every multiplier', () {
      const tunables = SonnetTunables(
        cameraScale: 0,
        motionScale: 2.5,
        breathScale: 0.5,
        parallaxScale: 3,
        mgSwimScale: 1.5,
        driftScale: 0.25,
        caScale: 2,
        ghostScale: 0,
        transitionMotionScale: 1.2,
        transitionBlurScale: 0.8,
        transitionGlitchScale: 2.8,
      );
      expect(SonnetTunables.decode(tunables.encode()), tunables);
    });

    test('out-of-range values clamp to 0–3', () {
      final tunables = SonnetTunables.fromJson({
        'cameraScale': 99,
        'motionScale': -1,
        'transitionGlitchScale': 'not a number',
      });
      expect(tunables.cameraScale, 3);
      expect(tunables.motionScale, 0);
      expect(tunables.transitionGlitchScale, 1);
      expect(tunables.breathScale, 1);
    });

    test('garbage input falls back to identity', () {
      expect(SonnetTunables.decode('not json'), SonnetTunables.defaults);
      expect(SonnetTunables.decode(null), SonnetTunables.defaults);
      expect(SonnetTunables.fromJson(['a list']), SonnetTunables.defaults);
    });
  });

  group('sonnetDensityLineCount (blueprint round(4 + mgDensity * 5))', () {
    test('0 → 4, 1 → 9, 2 → 14', () {
      expect(sonnetDensityLineCount(0), 4);
      expect(sonnetDensityLineCount(1), 9);
      expect(sonnetDensityLineCount(2), 14);
      expect(sonnetDensityLineCount(0.5), 7);
    });
  });

  group('SonnetTuningNotifier persistence', () {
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

    test('update writes JSON and reset clears the key', () async {
      final notifier = container.read(sonnetTuningProvider.notifier);
      expect(container.read(sonnetTuningProvider), SonnetTuning.defaults);

      await notifier.update((t) => t.copyWith(cameraIntensity: 0.35));
      expect(
        container.read(sonnetTuningProvider).cameraIntensity,
        0.35,
      );
      expect(prefs.getString('sonnet_tuning'), contains('"cameraIntensity":0.35'));

      await notifier.resetToDefaults();
      expect(container.read(sonnetTuningProvider), SonnetTuning.defaults);
      expect(prefs.containsKey('sonnet_tuning'), isFalse);
    });

    test('stored JSON hydrates on build', () async {
      const stored = SonnetTuning(
        cameraIntensity: 0.2,
        showGuide: false,
        outerFrameMode: SonnetOuterFrameMode.none,
      );
      await prefs.setString('sonnet_tuning', stored.encode());
      final fresh = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(fresh.dispose);
      expect(fresh.read(sonnetTuningProvider), stored);
    });

    test('common background update + reset', () async {
      final notifier = container.read(
        foliaCommonBackgroundProvider.notifier,
      );
      await notifier.update((c) => c.copyWith(disableVignette: true));
      expect(
        container.read(foliaCommonBackgroundProvider).disableVignette,
        isTrue,
      );
      expect(
        prefs.getString('folia_common_background'),
        contains('"disableVignette":true'),
      );
      await notifier.resetToDefaults();
      expect(
        container.read(foliaCommonBackgroundProvider),
        FoliaCommonBackgroundSettings.defaults,
      );
      expect(prefs.containsKey('folia_common_background'), isFalse);
    });

    test('tunables update writes JSON and reset clears the key', () async {
      final notifier = container.read(sonnetTunablesProvider.notifier);
      expect(container.read(sonnetTunablesProvider), SonnetTunables.defaults);

      await notifier.update((t) => t.copyWith(cameraScale: 0));
      expect(container.read(sonnetTunablesProvider).cameraScale, 0);
      expect(prefs.getString('sonnet_tunables'), contains('"cameraScale":0'));

      await notifier.resetToDefaults();
      expect(container.read(sonnetTunablesProvider), SonnetTunables.defaults);
      expect(prefs.containsKey('sonnet_tunables'), isFalse);
    });
  });

  group('SonnetParamsSheet widget', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Future<void> pumpDrawer(WidgetTester tester) async {
      // Tall viewport: the drawer is a ListView and only builds
      // visible rows — a 600px viewport leaves the later groups
      // unbuilt and unfindable.
      tester.view.physicalSize = const Size(800, 3200);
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

    testWidgets('shows all SonnetTuning groups + common background',
        (tester) async {
      await pumpDrawer(tester);
      // 默认停在「动画」tab：动态与构图 / 后处理 / 显示内容 /
      // 倍率乘子 / 推镜裂光。
      for (final title in [
        '动态与构图',
        '后处理',
        '显示内容',
        '倍率乘子',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      // 「推镜裂光」既是 _Group 标题，也是组内开关 label。
      expect(find.text('推镜裂光'), findsNWidgets(2));
      // Blueprint labels, not the tunable names.
      expect(find.text('镜头运动强度'), findsOneWidget);
      // '文字动势' appears twice: the tuning slider and the
      // motionScale multiplier in the 倍率乘子 group.
      expect(find.text('文字动势'), findsNWidgets(2));
      expect(find.text('背景短线密度'), findsOneWidget);
      expect(find.text('整体后处理滤镜'), findsOneWidget);
      expect(find.text('外层边框'), findsOneWidget);
      expect(find.text('仅显示文字'), findsOneWidget);
      expect(find.text('默认'), findsOneWidget);
      // Folium tunables (multipliers, identity x1).
      expect(find.text('镜头幅度'), findsOneWidget);
      expect(find.text('呼吸浮动'), findsOneWidget);
      expect(find.text('转场故障'), findsOneWidget);
      // 11 tunables at identity, plus typographyMotion, mgDensity
      // and the lens-tear strength — all visible on the 动画 tab.
      expect(find.text('×1.00'), findsNWidgets(14));
      // 通用背景组在「背景」tab，切过去再断言（5 tab 已换成系统胶囊分段控件）。
      await tester.tap(find.text('背景'));
      await tester.pumpAndSettle();
      for (final title in [
        '通用背景',
        '禁用暗角',
        '隐藏通用几何背景',
        '添加封面色彩',
        '叠层透明度',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
    });

    testWidgets('toggling a switch updates the tuning live', (tester) async {
      await pumpDrawer(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SonnetParamsSheet)),
      );
      expect(container.read(sonnetTuningProvider).showGuide, isTrue);
      // 开关行已改成自绘 Row（label + Switch），不再用 SwitchListTile。
      final guideSwitch = find.descendant(
        of: find
            .ancestor(
              of: find.text('轨迹线'),
              matching: find.byType(Row),
            )
            .first,
        matching: find.byType(Switch),
      );
      await tester.tap(guideSwitch);
      await tester.pump();
      expect(container.read(sonnetTuningProvider).showGuide, isFalse);
    });

    testWidgets('header does not overflow at phone-landscape width',
        (tester) async {
      // 800dp landscape phone: drawer is 300dp wide; title +
      // 默认 button must fit without a RenderFlex overflow.
      tester.view.physicalSize = const Size(500, 800);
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
      expect(find.text('商籁 · 动画'), findsOneWidget);
      expect(find.text('默认'), findsOneWidget);
    });

    testWidgets('uses the timer popup card shell without a close button', (
      tester,
    ) async {
      await pumpDrawer(tester);
      final card = tester.widget<PlayerPopupCard>(
        find.byKey(const ValueKey('folia-params-popup')),
      );
      expect(card.minWidth, 208);
      // 与定时弹窗一致：宽度走 PlayerPopupCard 默认值 304dp。
      expect(card.maxWidth, 304);
      expect(card.maxHeight, double.infinity);
      expect(card.scrollable, isFalse);
      expect(find.byType(PlayerPopupHeader), findsOneWidget);
      expect(tester.widget<Text>(find.text('商籁 · 动画')).style, isNotNull);
      expect(find.byTooltip('关闭'), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('opens from an anchored popup without a close control', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            builder: buildPrismTestEnvironment,
            home: Scaffold(
              body: Center(
                child: prism.PopupAnchor(
                  targetBuilder: (open) => FilledButton(
                    onPressed: open,
                    child: const Text('打开舞台参数'),
                  ),
                  popupBuilder: (_) => const SonnetParamsSheet(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('打开舞台参数'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('folia-params-popup')), findsOneWidget);
      expect(find.text('商籁 · 动画'), findsOneWidget);
      expect(find.text('默认'), findsOneWidget);
      expect(find.byTooltip('关闭'), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reset restores blueprint defaults', (tester) async {
      await pumpDrawer(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SonnetParamsSheet)),
      );
      await container
          .read(sonnetTuningProvider.notifier)
          .update((t) => t.copyWith(cameraIntensity: 0.1, showGuide: false));
      await tester.pump();
      expect(find.text('×0.10'), findsOneWidget);
      await tester.tap(find.text('默认'));
      await tester.pumpAndSettle();
      expect(container.read(sonnetTuningProvider), SonnetTuning.defaults);
      expect(find.text('×0.70'), findsOneWidget);
    });
  });
}

// 时计浅色主题背景反差柔化回归测试。
//
// common 背景在浅色下底色 #F5F5F4（亮度≈245），其 vignette 中心 40% 半径
// 完全透明、四角压到 0.6 黑（亮度≈130）。这层「中心近白 + 四角重暗」的
// 反差被用户看成中央白斑。paintPendoloLightVignetteSoften 只在时计舞台、
// 只在浅色主题生效：轻压中心 + 轻提四角；暗色主题必须完全跳过。
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_common_background.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/pendolo_stage.dart';

const _w = 1360.0;
const _h = 640.0;

class _Shot {
  final int width;
  final int height;
  final Uint8List rgba;
  const _Shot(this.width, this.height, this.rgba);
}

Future<_Shot> _capture(WidgetTester tester, Widget child) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: RepaintBoundary(key: key, child: SizedBox.expand(child: child)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return _Shot(image.width, image.height, bytes.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
  return shot!;
}

double _luma(_Shot shot, {required double cx, required double cy, double r = 0.08}) {
  final pr = r * shot.width;
  var sum = 0.0;
  var n = 0;
  for (var y = 0; y < shot.height; y++) {
    for (var x = 0; x < shot.width; x++) {
      final dx = x - cx * shot.width;
      final dy = y - cy * shot.height;
      if (dx * dx + dy * dy > pr * pr) continue;
      final i = (y * shot.width + x) * 4;
      sum += 0.2126 * shot.rgba[i] +
          0.7152 * shot.rgba[i + 1] +
          0.0722 * shot.rgba[i + 2];
      n++;
    }
  }
  return n == 0 ? -1 : sum / n;
}

class _SoftenPainter extends CustomPainter {
  final Color background;
  const _SoftenPainter(this.background);

  @override
  void paint(Canvas canvas, Size size) {
    paintPendoloLightVignetteSoften(canvas, size, background);
  }

  @override
  bool shouldRepaint(covariant _SoftenPainter oldDelegate) =>
      oldDelegate.background != background;
}

Widget _scene(ThemeData themeData, FoliaTheme foliaTheme, {bool soften = false}) {
  final stack = <Widget>[
    FoliaCommonBackground(
      theme: foliaTheme,
      seed: 'folia-pendolo-light-vignette-probe',
      analysis: const Stream<AudioAnalysisFrame>.empty(),
      playingNow: () => false,
    ),
  ];
  if (soften) {
    stack.add(
      CustomPaint(
        painter: _SoftenPainter(foliaTheme.background),
        child: SizedBox.expand(),
      ),
    );
  }
  return Theme(data: themeData, child: Stack(children: stack));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // 固定视口，保证圆形采样半径换算稳定。
    final binding = TestWidgetsFlutterBinding.instance;
    binding.platformDispatcher.views.single.physicalSize =
        const Size(_w, _h);
    binding.platformDispatcher.views.single.devicePixelRatio = 1.0;
  });

  testWidgets('浅色主题：柔化层压低中心、提亮四角，缩小反差', (tester) async {
    final themeData = ThemeData(brightness: Brightness.light);
    final foliaTheme = FoliaTheme(
      background: FoliaTheme.daylightBackground,
      primary: FoliaTheme.daylightPrimary,
      accent: const Color(0xFFEA580C),
    );

    final before = await _capture(tester, _scene(themeData, foliaTheme));
    final after =
        await _capture(tester, _scene(themeData, foliaTheme, soften: true));

    final beforeCentre = _luma(before, cx: 0.5, cy: 0.5);
    final afterCentre = _luma(after, cx: 0.5, cy: 0.5);
    final beforeCorner = _luma(before, cx: 0.08, cy: 0.14, r: 0.06);
    final afterCorner = _luma(after, cx: 0.08, cy: 0.14, r: 0.06);

    expect(afterCentre, lessThan(beforeCentre - 10),
        reason: '中心过亮区应被压暗');
    expect(afterCorner, greaterThan(beforeCorner + 10),
        reason: '四角暗角应被提亮');
    expect(afterCentre - afterCorner, lessThan(beforeCentre - beforeCorner - 20),
        reason: '中心与四角的反差应明显缩小');
  });

  testWidgets('暗色主题：柔化层完全跳过，像素逐字节不变', (tester) async {
    final themeData = ThemeData(brightness: Brightness.dark);
    final foliaTheme = FoliaTheme(
      background: const Color(0xFF09090B),
      primary: Colors.white,
      accent: const Color(0xFF3B82F6),
    );

    final before = await _capture(tester, _scene(themeData, foliaTheme));
    final after =
        await _capture(tester, _scene(themeData, foliaTheme, soften: true));

    expect(after.rgba, equals(before.rgba),
        reason: '暗色主题不需要柔化，绘制必须无副作用');
  });
}

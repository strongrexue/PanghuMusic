import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'folia_theme.dart';
import 'sonnet_motion.dart';

/// Sonnet (商籁) MG (motion-graphics) decorations, ported from the
/// Folia blueprint (src/components/visualizer/sonnet/entry.tsx
/// DEFAULT_SONNET_TUNING, sonnetTextViewBuilder.ts,
/// sonnetBackgroundMgVariants.ts, sonnetFixedGeoVariants.ts,
/// sonnetBackgroundDecor.ts, sonnetFrameOverlay.ts, sonnetGuides.ts).
///
/// The blueprint's defaults are all on: guides, background MG,
/// fixed geometry, giant decorative text, background decor, and the
/// full outer frame. [SonnetMgSettings] keeps the same defaults and
/// exposes one switch per layer so they can be toggled off later;
/// the stage renders each layer only when its switch is on.
///
/// Colours: FoliaTheme has background/primary/accent only. The
/// blueprint's secondary maps to [FoliaTheme.accent] and its
/// primary (white text) to [FoliaTheme.primary].
///
/// Painters draw in center-based coordinates (0, 0 = stage center),
/// translated once in paint(). The stage places them inside the
/// camera transform, so they move with the shot — except the frame
/// overlay, which is screen-fixed (the blueprint draws it on a
/// separate overlay container above the scene).

class SonnetMgSettings {
  const SonnetMgSettings({
    this.showGuide = true,
    this.showBackgroundMg = true,
    this.showFixedGeo = true,
    this.showGiantDecorativeText = true,
    this.showBackgroundDecor = true,
    this.outerFrameMode = SonnetOuterFrameMode.full,
  });

  /// DEFAULT_SONNET_TUNING: every layer true, outer frame 'full'.
  static const SonnetMgSettings blueprintDefaults = SonnetMgSettings();

  final bool showGuide;
  final bool showBackgroundMg;
  final bool showFixedGeo;
  final bool showGiantDecorativeText;
  final bool showBackgroundDecor;
  final SonnetOuterFrameMode outerFrameMode;

  bool get showFrameOverlay => outerFrameMode != SonnetOuterFrameMode.none;

  SonnetMgSettings copyWith({
    bool? showGuide,
    bool? showBackgroundMg,
    bool? showFixedGeo,
    bool? showGiantDecorativeText,
    bool? showBackgroundDecor,
    SonnetOuterFrameMode? outerFrameMode,
  }) => SonnetMgSettings(
    showGuide: showGuide ?? this.showGuide,
    showBackgroundMg: showBackgroundMg ?? this.showBackgroundMg,
    showFixedGeo: showFixedGeo ?? this.showFixedGeo,
    showGiantDecorativeText:
        showGiantDecorativeText ?? this.showGiantDecorativeText,
    showBackgroundDecor:
        showBackgroundDecor ?? this.showBackgroundDecor,
    outerFrameMode: outerFrameMode ?? this.outerFrameMode,
  );

  @override
  bool operator ==(Object other) =>
      other is SonnetMgSettings &&
      showGuide == other.showGuide &&
      showBackgroundMg == other.showBackgroundMg &&
      showFixedGeo == other.showFixedGeo &&
      showGiantDecorativeText == other.showGiantDecorativeText &&
      showBackgroundDecor == other.showBackgroundDecor &&
      outerFrameMode == other.outerFrameMode;

  @override
  int get hashCode => Object.hash(
    showGuide,
    showBackgroundMg,
    showFixedGeo,
    showGiantDecorativeText,
    showBackgroundDecor,
    outerFrameMode,
  );
}

/// 蓝本外层边框三档（SonnetTuning.outerFrameMode）：full 完全显示
/// （画框 + 主题元数据文字）、frame 仅显示框架（只画框）、none
/// 完全隐藏。元数据文字见 [sonnetOuterMetadataText]：左缘竖排的
/// `[ THEME ] <主题名>`，只在 full 档画（蓝本 sonnetSceneBuilder.ts
/// 的 showOuterMetadata）；主题描述（description）蓝本默认主题
/// 里没有，所以只画名字这一行。
enum SonnetOuterFrameMode {
  full('full'),
  frame('frame'),
  none('none');

  const SonnetOuterFrameMode(this.code);

  final String code;

  static SonnetOuterFrameMode fromCode(String? code) => values.firstWhere(
        (mode) => mode.code == code,
        orElse: () => full,
      );
}

/// Background short-line count from mgDensity (sonnetSceneBuilder.ts):
/// round(4 + mgDensity × 5) — 4 at 0, 9 at 1, 14 at 2.
int sonnetDensityLineCount(double mgDensity) => (4 + mgDensity * 5).round();

/// Scene hairlines: (sceneSeed % 6) + 4 lines (mgDensity 1 → 9).
/// (sonnetBackgroundMgVariants.ts scene hairlines).
int sonnetSceneHairlineCount(int sceneSeed) => (sceneSeed % 6) + 4 + 5;

/// Background HUD variant 0–7 (sonnetBackgroundMgVariants.ts):
/// mixSonnetSeed(seed, 0x9e3779b9) % 8.
int sonnetBackgroundHudVariant(int seed) =>
    sonnetMixSeed(seed, 0x9e3779b9) % 8;

/// Shot-level fixed geometry variant 0–7
/// (sonnetFixedGeoVariants.ts): mixSonnetSeed(seed, 0x85ebca6b) % 8.
int sonnetFixedGeoShotVariant(int seed) =>
    sonnetMixSeed(seed, 0x85ebca6b) % 8;

/// Background decor arrangement 0–5 (sonnetBackgroundDecor.ts):
/// mixSonnetSeed(seed, 0xc2b2ae35) % 6.
int sonnetBackgroundDecorVariant(int seed) =>
    sonnetMixSeed(seed, 0xc2b2ae35) % 6;

/// Text fixed-geo plan 0–6 (sonnetTextFixedGeo.ts): seed % 7.
int sonnetTextFixedGeoVariant(int seed) => seed % 7;

/// Text fixed geo is drawn only when the shot has enough words
/// (sonnetTextViewBuilder.ts: chorus ≥ 26, others ≥ 15).
int sonnetTextFixedGeoMinWords(bool isChorus) => isChorus ? 26 : 15;

/// Guide cue: lead = min(0.38, max(0.2, 0.18 + duration × 0.1)),
/// the line starts that far ahead of the word and fades by
/// start + 0.65s (sonnetGuides.ts).
double sonnetGuideLeadSeconds(double wordDurationSeconds) =>
    math.min(
      0.38,
      math.max(0.2, 0.18 + wordDurationSeconds * 0.1),
    );

/// A guide line for one word (sonnetGuides.ts): a bezier curve
/// from the stage edge to the word, with a star head, a burst of
/// small shapes at the tip, a ribbon trail and a rect spline.
class SonnetGuideSpec {
  const SonnetGuideSpec({
    required this.center,
    required this.enterX,
    required this.enterY,
    required this.fontSize,
    required this.isHero,
    required this.seed,
    required this.progress,
    required this.wordStartMs,
  });

  final Offset center;
  final double enterX;
  final double enterY;
  final double fontSize;
  final bool isHero;
  final int seed;
  final double progress;
  final int wordStartMs;
}

class SonnetGuidePainter extends CustomPainter {
  const SonnetGuidePainter({
    required this.guides,
    required this.primary,
    required this.accent,
  });

  final List<SonnetGuideSpec> guides;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (final guide in guides) {
      _paintGuide(canvas, guide, size);
    }
    canvas.restore();
  }

  void _paintGuide(Canvas canvas, SonnetGuideSpec guide, Size size) {
    if (guide.progress <= 0) return;
    final t = guide.progress.clamp(0.0, 1.0);
    final angle = math.atan2(-guide.enterY, -guide.enterX);
    final startRadius = math.sqrt(
      math.pow(size.width / 2, 2) + math.pow(size.height / 2, 2),
    );
    final endRadius = guide.fontSize * 0.75;
    final startPoint = Offset(
      math.cos(angle) * startRadius,
      math.sin(angle) * startRadius,
    );
    final endPoint = Offset(
      guide.center.dx + math.cos(angle) * endRadius,
      guide.center.dy + math.sin(angle) * endRadius,
    );
    final controlPoint = Offset(
      startPoint.dx +
          (endPoint.dx - startPoint.dx) * 0.5 +
          math.sin(angle) * guide.fontSize * 0.6,
      startPoint.dy +
          (endPoint.dy - startPoint.dy) * 0.5 -
          math.cos(angle) * guide.fontSize * 0.6,
    );
    final isHero = guide.isHero;
    final maxAlpha = isHero ? 0.95 : 0.7;
    final color = isHero ? accent : primary;

    // The line draws from 0.75 → 0.95 of progress, then fades.
    final drawProgress = t < 0.75
        ? t / 0.75
        : t < 0.95
        ? 1
        : 1 - (t - 0.95) / 0.05;
    if (drawProgress <= 0) return;
    final guideAlpha = (1 - (t * 0.65)) * maxAlpha * drawProgress;
    final paint = Paint()
      ..color = color.withValues(alpha: guideAlpha)
      ..strokeWidth = isHero ? 2 : 1
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(startPoint.dx, startPoint.dy)
      ..quadraticBezierTo(
        controlPoint.dx,
        controlPoint.dy,
        endPoint.dx,
        endPoint.dy,
      );
    canvas.drawPath(path, paint);

    // The star head appears only when the tip is reached.
    final starProgress = t < 0.75
        ? 0.0
        : t < 0.95
        ? (t - 0.75) / 0.2
        : (t - 0.95) / 0.05;
    if (starProgress > 0) {
      final starRadius = guide.fontSize * 0.35;
      final starPaint = Paint()
        ..color = color.withValues(alpha: 
          math.max(0.2, 1 - starProgress) * maxAlpha,
        )
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      _paintStar(canvas, endPoint, starRadius, starPaint);
      final burstCount = isHero ? 6 : 3;
      final burstScale = sonnetElasticOut(starProgress);
      final rng = sonnetMulberry32(guide.seed);
      for (var i = 0; i < burstCount; i++) {
        final burstAngle = rng() * 2 * math.pi;
        final burstDistance =
            rng() * guide.fontSize * 0.8 * burstScale;
        final burstSize = math.max(2.0, rng() * 6);
        canvas.drawCircle(
          Offset(
            endPoint.dx + math.cos(burstAngle) * burstDistance,
            endPoint.dy + math.sin(burstAngle) * burstDistance,
          ),
          burstSize,
          Paint()
            ..color = color.withValues(alpha: 
              (1 - starProgress) * 0.8 * maxAlpha,
            ),
        );
      }
    }

    // The ribbon trail trails behind the tip.
    final trailProgress = math.max(0, drawProgress - 0.4) * 0.5;
    if (trailProgress > 0) {
      final trailPaint = Paint()
        ..color = color.withValues(alpha: trailProgress * 0.3 * maxAlpha)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      final trailPath = Path()
        ..moveTo(startPoint.dx, startPoint.dy)
        ..quadraticBezierTo(
          controlPoint.dx,
          controlPoint.dy,
          endPoint.dx,
          endPoint.dy,
        );
      canvas.drawPath(trailPath, trailPaint);
    }

    // The rect spline: three cornered offsets around the target.
    final splineProgress = t < 0.75
        ? 0.0
        : t < 0.95
        ? (t - 0.75) / 0.2
        : 1 - (t - 0.95) / 0.05;
    if (splineProgress > 0) {
      final rect = Rect.fromCenter(
        center: guide.center,
        width: guide.fontSize * 1.5,
        height: guide.fontSize * 1.5,
      );
      final splinePaint = Paint()
        ..color = color.withValues(alpha: 
          splineProgress * 0.4 * maxAlpha,
        )
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawRect(rect, splinePaint);
    }
  }

  void _paintStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = i % 2 == 0 ? radius : radius * 0.4;
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SonnetGuidePainter oldDelegate) =>
      oldDelegate.guides != guides ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent;
}

/// Scene hairlines + the 8 HUD variants (classic-cross,
/// corner-brackets, marquee-strips, diagonal-corners,
/// dotted-columns, double-frame, ruler-frame, arc-gauge).
/// (sonnetBackgroundMgVariants.ts). The editorial grid and the
/// tableau/reveal scattered squares live here too, since the
/// blueprint draws them inside the same background MG layer
/// (sonnetBackgroundMg.ts).
class SonnetBackgroundHudPainter extends CustomPainter {
  const SonnetBackgroundHudPainter({
    required this.variant,
    required this.sceneSeed,
    required this.shotSeed,
    required this.primary,
    required this.accent,
    required this.isEditorial,
    required this.isTableauOrReveal,
    this.mgDensity = 1.0,
  });

  final int variant;
  final int sceneSeed;
  final int shotSeed;
  final Color primary;
  final Color accent;
  final bool isEditorial;
  final bool isTableauOrReveal;

  /// 蓝本 mgDensity（背景短线密度 0–2）：短线条数 =
  /// round(4 + mgDensity × 5)，0 → 4 条、1 → 9 条、2 → 14 条。
  final double mgDensity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final hairlines = sonnetSceneHairlineCount(sceneSeed);
    final rng = sonnetMulberry32(shotSeed);
    final linePaint = Paint()
      ..color = primary.withValues(alpha: 0.06)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < hairlines; i++) {
      final angle = rng() * math.pi * 2;
      final x1 = math.cos(angle) * size.width / 2;
      final y1 = math.sin(angle) * size.height / 2;
      final x2 = -x1;
      final y2 = -y1;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), linePaint);
    }

    // Blueprint density short-lines (sonnetSceneBuilder.ts): count =
    // round(4 + mgDensity × 5); positions and lengths are pure
    // functions of the scene seed; colours alternate primary/accent.
    // (Canvas is translated to the centre here, so absolute blueprint
    // coordinates shift by half the size.)
    final density = sonnetDensityLineCount(mgDensity);
    final shortPaint = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < density; i++) {
      final x = ((sceneSeed + i * 97) % 997) / 997 * size.width;
      final y = ((sceneSeed + i * 193) % 991) / 991 * size.height;
      final length = 32 + ((sceneSeed + i * 43) % 180);
      shortPaint
        ..color = (i.isEven ? primary : accent).withValues(
          alpha: 0.12 + (i % 4) * 0.04,
        )
        ..strokeWidth = i % 3 == 0 ? 2 : 1;
      canvas.drawLine(
        Offset(x - size.width / 2, y - size.height / 2),
        Offset(
          math.min(size.width, x + length) - size.width / 2,
          y - size.height / 2,
        ),
        shortPaint,
      );
    }

    final marginW = size.width * 0.05;
    final marginH = size.height * 0.05;
    final left = -size.width / 2 + marginW;
    final right = size.width / 2 - marginW;
    final top = -size.height / 2 + marginH;
    final bottom = size.height / 2 - marginH;
    final framePaint = Paint()
      ..color = primary.withValues(alpha: 0.25)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    switch (variant % 8) {
      case 0: // classic-cross
        final crossPaint = Paint()
          ..color = primary.withValues(alpha: 0.2)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(size.width / 2 - marginW, 0),
          Offset(size.width / 2, size.height / 2 - marginH),
          crossPaint,
        );
        canvas.drawLine(
          Offset(size.width / 2, 0),
          Offset(size.width / 2, size.height / 2),
          crossPaint,
        );
        canvas.drawCircle(
          const Offset(0, 0),
          size.width * 0.05,
          crossPaint,
        );
      case 1: // corner-brackets
        final bracket = size.width * 0.1;
        _drawCornerBrackets(
          canvas,
          left,
          top,
          right,
          bottom,
          bracket,
          framePaint,
        );
      case 2: // marquee-strips
        final stripPaint = Paint()
          ..color = primary.withValues(alpha: 0.2)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(left, top),
          Offset(right, top),
          stripPaint,
        );
        canvas.drawLine(
          Offset(left, bottom),
          Offset(right, bottom),
          stripPaint,
        );
      case 3: // diagonal-corners
        final cornerLength = size.width * 0.1;
        _drawDiagonalCorner(
          canvas,
          left,
          top,
          cornerLength,
          1,
          1,
          framePaint,
        );
        _drawDiagonalCorner(
          canvas,
          right,
          top,
          cornerLength,
          -1,
          1,
          framePaint,
        );
        _drawDiagonalCorner(
          canvas,
          left,
          bottom,
          cornerLength,
          1,
          -1,
          framePaint,
        );
        _drawDiagonalCorner(
          canvas,
          right,
          bottom,
          cornerLength,
          -1,
          -1,
          framePaint,
        );
      case 4: // dotted-columns
        final dotPaint = Paint()..color = primary.withValues(alpha: 0.3);
        final columns = 7;
        final rows = 7;
        for (var col = 0; col < columns; col++) {
          final x =
              -size.width * 0.2 + col * size.width * 0.0666667;
          for (var row = 0; row < rows; row++) {
            canvas.drawCircle(
              Offset(x, -size.height * 0.2 + row * size.height * 0.0666667),
              2,
              dotPaint,
            );
          }
        }
      case 5: // double-frame
        canvas.drawRect(
          Rect.fromLTRB(left, top, right, bottom),
          framePaint,
        );
        canvas.drawRect(
          Rect.fromLTRB(
            left + 8,
            top + 8,
            right - 8,
            bottom - 8,
          ),
          framePaint,
        );
      case 6: // ruler-frame
        final rulerPaint = Paint()
          ..color = primary.withValues(alpha: 0.3)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(left, top),
          Offset(right, top),
          rulerPaint,
        );
        final tickLength = 8.0;
        final ticks = (right - left) ~/ 20;
        for (var i = 0; i < ticks; i++) {
          final x = left + i * 20;
          final isLong = i % 5 == 0;
          canvas.drawLine(
            Offset(x, top),
            Offset(x, top + (isLong ? tickLength * 2 : tickLength)),
            rulerPaint,
          );
        }
      case 7: // arc-gauge (sonnetBackgroundMgVariants.ts drawArcGauge):
        // quarter-arcs in the four corners, edge node dots, and a
        // bottom semicircular gauge with a seed-fixed needle — not
        // a central arc.
        final arcR = math.min(size.width, size.height) * 0.5 * 0.11;
        final corners = <(Offset center, double start, double end)>[
          (Offset(left, top), 0, math.pi / 2),
          (Offset(right, top), math.pi / 2, math.pi),
          (Offset(right, bottom), math.pi, math.pi * 1.5),
          (Offset(left, bottom), math.pi * 1.5, math.pi * 2),
        ];
        for (var i = 0; i < corners.length; i++) {
          final (center, start, end) = corners[i];
          final outerArcPaint = Paint()
            ..color = primary.withValues(alpha: 0.5)
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke;
          final innerArcPaint = Paint()
            ..color = primary.withValues(alpha: 0.25)
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke;
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: arcR),
            start,
            math.pi / 2,
            false,
            outerArcPaint,
          );
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: arcR * 0.72),
            start,
            math.pi / 2,
            false,
            innerArcPaint,
          );
          final mid = (start + end) / 2;
          canvas.drawCircle(
            center +
                Offset(math.cos(mid) * arcR, math.sin(mid) * arcR),
            2,
            Paint()
              ..color = (i.isEven ? accent : primary).withValues(
                alpha: 0.6,
              ),
          );
        }
        // Edge node dots halfway along three sides.
        final nodePaint = Paint()
          ..color = primary.withValues(alpha: 0.45);
        canvas.drawCircle(Offset(0, top), 2, nodePaint);
        canvas.drawCircle(Offset(left, 0), 2, nodePaint);
        canvas.drawCircle(Offset(right, 0), 2, nodePaint);
        // Bottom semicircular gauge with a seed-fixed needle.
        final gaugeY = bottom + arcR * 0.4;
        final gaugeR = math.min(size.width, size.height) * 0.5 * 0.16;
        final gaugePaint = Paint()
          ..color = primary.withValues(alpha: 0.4)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        canvas.drawArc(
          Rect.fromCircle(center: Offset(0, gaugeY), radius: gaugeR),
          math.pi,
          math.pi,
          false,
          gaugePaint,
        );
        for (var i = 0; i <= 8; i++) {
          final angle = math.pi + (i / 8) * math.pi;
          final tickPaint = Paint()
            ..color = (i % 4 == 0 ? accent : primary).withValues(
              alpha: 0.45,
            )
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke;
          canvas.drawLine(
            Offset(
              math.cos(angle) * (gaugeR - 5),
              gaugeY + math.sin(angle) * (gaugeR - 5),
            ),
            Offset(
              math.cos(angle) * gaugeR,
              gaugeY + math.sin(angle) * gaugeR,
            ),
            tickPaint,
          );
        }
        final needle = math.pi + ((shotSeed % 100) / 100) * math.pi;
        canvas.drawLine(
          Offset(0, gaugeY),
          Offset(
            math.cos(needle) * (gaugeR - 8),
            gaugeY + math.sin(needle) * (gaugeR - 8),
          ),
          Paint()
            ..color = accent.withValues(alpha: 0.6)
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
        canvas.drawCircle(
          Offset(0, gaugeY),
          2.5,
          Paint()..color = primary.withValues(alpha: 0.7),
        );
    }

    if (isEditorial) {
      final gridPaint = Paint()
        ..color = primary.withValues(alpha: 0.08)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      for (var i = 1; i < 6; i++) {
        canvas.drawLine(
          Offset(-size.width * 0.42, -size.height * 0.4 + i * size.height * 0.133),
          Offset(size.width * 0.42, -size.height * 0.4 + i * size.height * 0.133),
          gridPaint,
        );
        canvas.drawLine(
          Offset(-size.width * 0.42 + i * size.width * 0.14, -size.height * 0.4),
          Offset(-size.width * 0.42 + i * size.width * 0.14, size.height * 0.4),
          gridPaint,
        );
      }
    }
    if (isTableauOrReveal) {
      final scatteredPaint = Paint()..color = primary.withValues(alpha: 0.15);
      final scatterRng = sonnetMulberry32(shotSeed + 997);
      for (var i = 0; i < 12; i++) {
        final x =
            (scatterRng() * 2 - 1) * size.width * 0.4;
        final y =
            (scatterRng() * 2 - 1) * size.height * 0.4;
        final side = 8 + scatterRng() * 16;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, y),
            width: side,
            height: side,
          ),
          scatteredPaint,
        );
      }
    }
    canvas.restore();
  }

  void _drawCornerBrackets(
    Canvas canvas,
    double left,
    double top,
    double right,
    double bottom,
    double length,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(left + length, top)
      ..lineTo(left, top)
      ..lineTo(left, top + length)
      ..moveTo(right - length, top)
      ..lineTo(right, top)
      ..lineTo(right, top + length)
      ..moveTo(left + length, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, bottom - length)
      ..moveTo(right - length, bottom)
      ..lineTo(right, bottom)
      ..lineTo(right, bottom - length);
    canvas.drawPath(path, paint);
  }

  void _drawDiagonalCorner(
    Canvas canvas,
    double x,
    double y,
    double length,
    double dx,
    double dy,
    Paint paint,
  ) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + dx * length, y),
      paint,
    );
    canvas.drawLine(
      Offset(x, y),
      Offset(x, y + dy * length),
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant SonnetBackgroundHudPainter oldDelegate,
  ) =>
      oldDelegate.variant != variant ||
      oldDelegate.sceneSeed != sceneSeed ||
      oldDelegate.shotSeed != shotSeed ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.isEditorial != isEditorial ||
      oldDelegate.isTableauOrReveal != isTableauOrReveal;
}

/// The 6 background decor arrangements (scatter, orbit,
/// edge-band, corner-clusters, constellation, twin-columns),
/// ported from sonnetBackgroundDecor.ts: each variant pairs a
/// shape palette with a seeded arrangement, so consecutive shots
/// read as clearly different ornament systems. Each particle
/// carries a size of 4 + (seed + i) % 12 px, a colour of primary
/// on even indices / accent on odd ones, and alpha
/// 0.55 + hash01(seed, i, 59) × 0.3.
///
/// Orbit (variant 1) is two concentric rings (0.36 / 0.62 × the
/// stage's short side, squashed 0.86 vertically) with the
/// particles spread evenly around them, so the ring reads as a
/// dashed circle. The blueprint places the particles once per
/// shot: the ring itself never rotates or travels along the ring
/// — "particles advance along the ring" in the blueprint comment
/// describes the even angular spread of the placement, not
/// motion. The only motion the ring gets is the whole-frame
/// camera beat punch (sonnetBeatFx.ts; the stage applies it via
/// sonnetBeatZoom / sonnetBeatRotation) plus the icon breathing,
/// which our theme has no icons for — so do not add a rotation
/// or drift to this painter.
enum SonnetDecorShape {
  square,
  diamond,
  sparkle,
  plus,
  ring,
  triangle,
  hexagon,
  bar,
  dot,
  chevron,
}

/// Shape palettes per decor variant (sonnetBackgroundDecor.ts
/// SHAPE_PALETTES).
const List<List<SonnetDecorShape>> sonnetDecorPalettes = [
  [SonnetDecorShape.square, SonnetDecorShape.diamond, SonnetDecorShape.sparkle],
  [SonnetDecorShape.ring, SonnetDecorShape.hexagon, SonnetDecorShape.dot],
  [SonnetDecorShape.bar, SonnetDecorShape.plus, SonnetDecorShape.square],
  [SonnetDecorShape.triangle, SonnetDecorShape.diamond, SonnetDecorShape.plus],
  [SonnetDecorShape.dot, SonnetDecorShape.ring, SonnetDecorShape.sparkle],
  [SonnetDecorShape.chevron, SonnetDecorShape.bar, SonnetDecorShape.hexagon],
];

/// The shape of decor particle [index] (sonnetBackgroundDecor.ts:
/// palette[(seed + i) % palette.length]).
SonnetDecorShape sonnetBackgroundDecorShape(
  int variant,
  int seed,
  int index,
) =>
    sonnetDecorPalettes[variant % 6][(seed + index) % 3];

/// Seeded position/rotation of decor particle [index] for each
/// arrangement (sonnetBackgroundDecor.ts resolvePlacement).
/// Offsets are relative to the stage centre; rotation is the
/// particle's own orientation (tangential on the orbit rings).
({Offset offset, double rotation}) sonnetBackgroundDecorPlacement(
  int variant,
  int index,
  int count,
  int seed,
  Size size,
) {
  final hw = size.width / 2;
  final hh = size.height / 2;
  final radius = math.min(size.width, size.height);
  double jitter(int salt, double range) =>
      (sonnetHash01(seed, index, salt) - 0.5) * range;
  final baseRotation = sonnetHash01(seed, index, 11) * math.pi * 2;
  switch (variant % 6) {
    case 1: {
      // Two concentric orbit rings; particles advance along the ring.
      final ring = index % 2;
      final ringRadius = radius * (0.36 + ring * 0.26);
      final angle =
          (index / count) * math.pi * 4 + jitter(13, 0.35);
      return (
        offset: Offset(
          math.cos(angle) * ringRadius,
          math.sin(angle) * ringRadius * 0.86,
        ),
        rotation: angle + math.pi / 2,
      );
    }
    case 2: {
      // Alternating top/bottom edge band.
      final side = index % 2 == 0 ? -1.0 : 1.0;
      final t = (index ~/ 2 + 0.5) / math.max(1, count ~/ 2);
      return (
        offset: Offset(
          -hw + size.width * (0.06 + 0.88 * t) + jitter(17, size.width * 0.03),
          side * hh * 0.78 + jitter(19, size.height * 0.05),
        ),
        rotation: side < 0 ? 0 : math.pi,
      );
    }
    case 3: {
      // Loose clusters anchored at the four corners.
      final corner = index % 4;
      final sx = corner % 2 == 0 ? -1.0 : 1.0;
      final sy = corner < 2 ? -1.0 : 1.0;
      return (
        offset: Offset(
          sx * hw * 0.68 + jitter(23, size.width * 0.12),
          sy * hh * 0.62 + jitter(29, size.height * 0.12),
        ),
        rotation: baseRotation,
      );
    }
    case 4: {
      // Jittered constellation grid.
      const cols = 6;
      const rows = 4;
      final col = index % cols;
      final row = (index ~/ cols) % rows;
      return (
        offset: Offset(
          -hw * 0.8 +
              (col / (cols - 1)) * hw * 1.6 +
              jitter(31, size.width * 0.06),
          -hh * 0.72 +
              (row / (rows - 1)) * hh * 1.44 +
              jitter(37, size.height * 0.06),
        ),
        rotation: baseRotation,
      );
    }
    case 5: {
      // Mirrored left/right vertical columns.
      final side = index % 2 == 0 ? -1.0 : 1.0;
      final t = (index ~/ 2 + 0.5) / math.max(1, (count + 1) ~/ 2);
      return (
        offset: Offset(
          side * hw * 0.74 + jitter(41, size.width * 0.04),
          -hh * 0.8 + t * hh * 1.6 + jitter(43, size.height * 0.05),
        ),
        rotation: side < 0 ? math.pi : 0,
      );
    }
    default: {
      // Classic uniform scatter (original behavior).
      return (
        offset: Offset(
          -hw + size.width * sonnetHash01(seed, index, 47),
          -hh + size.height * sonnetHash01(seed, index, 53),
        ),
        rotation: baseRotation,
      );
    }
  }
}

class SonnetBackgroundDecorPainter extends CustomPainter {
  const SonnetBackgroundDecorPainter({
    required this.variant,
    required this.seed,
    required this.particleCount,
    required this.primary,
    required this.accent,
  });

  final int variant;
  final int seed;
  final int particleCount;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (var i = 0; i < particleCount; i++) {
      final pSize = (4 + (seed + i) % 12).toDouble();
      final alpha = 0.55 + sonnetHash01(seed, i, 59) * 0.3;
      final color = i % 2 == 0 ? primary : accent;
      final placement = sonnetBackgroundDecorPlacement(
        variant,
        i,
        particleCount,
        seed,
        size,
      );
      canvas.save();
      canvas.translate(placement.offset.dx, placement.offset.dy);
      canvas.rotate(placement.rotation);
      _paintShape(
        canvas,
        sonnetBackgroundDecorShape(variant, seed, i),
        pSize,
        color,
        alpha,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  /// One particle glyph centred on (0, 0); [pSize] is the nominal
  /// half-size (sonnetBackgroundDecor.ts drawShape).
  void _paintShape(
    Canvas canvas,
    SonnetDecorShape shape,
    double pSize,
    Color color,
    double alpha,
  ) {
    double scaled(double factor) =>
        math.min(1.0, math.max(0.0, alpha * factor));
    Paint fill(double factor) => Paint()
      ..color = color.withValues(alpha: scaled(factor))
      ..style = PaintingStyle.fill;
    Paint stroke(double width, double factor) => Paint()
      ..color = color.withValues(alpha: scaled(factor))
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    switch (shape) {
      case SonnetDecorShape.diamond:
        canvas.drawPath(
          Path()
            ..moveTo(0, -pSize)
            ..lineTo(pSize, 0)
            ..lineTo(0, pSize)
            ..lineTo(-pSize, 0)
            ..close(),
          fill(0.85),
        );
      case SonnetDecorShape.sparkle:
        canvas.drawPath(
          Path()
            ..moveTo(0, -pSize * 1.5)
            ..quadraticBezierTo(0, 0, pSize * 1.5, 0)
            ..quadraticBezierTo(0, 0, 0, pSize * 1.5)
            ..quadraticBezierTo(0, 0, -pSize * 1.5, 0)
            ..quadraticBezierTo(0, 0, 0, -pSize * 1.5)
            ..close(),
          fill(1.2),
        );
      case SonnetDecorShape.plus:
        final arm = pSize * 0.34;
        final paint = fill(0.9);
        canvas.drawRect(
          Rect.fromLTWH(-pSize, -arm, pSize * 2, arm * 2),
          paint,
        );
        canvas.drawRect(
          Rect.fromLTWH(-arm, -pSize, arm * 2, pSize * 2),
          paint,
        );
      case SonnetDecorShape.ring:
        canvas.drawCircle(
          Offset.zero,
          pSize,
          stroke(math.max(1, pSize * 0.22), 0.9),
        );
      case SonnetDecorShape.triangle:
        canvas.drawPath(
          Path()
            ..moveTo(0, -pSize)
            ..lineTo(pSize * 0.9, pSize * 0.7)
            ..lineTo(-pSize * 0.9, pSize * 0.7)
            ..close(),
          fill(0.85),
        );
      case SonnetDecorShape.hexagon:
        final path = Path();
        for (var j = 0; j <= 6; j++) {
          final angle = (j * math.pi) / 3;
          final point = Offset(
            math.sin(angle) * pSize,
            -math.cos(angle) * pSize,
          );
          if (j == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
        canvas.drawPath(path, stroke(math.max(1, pSize * 0.16), 1.0));
      case SonnetDecorShape.bar:
        canvas.drawRect(
          Rect.fromLTWH(-pSize, -pSize * 0.18, pSize * 2, pSize * 0.36),
          fill(0.85),
        );
      case SonnetDecorShape.dot:
        canvas.drawCircle(Offset.zero, pSize * 0.34, fill(1.0));
      case SonnetDecorShape.chevron:
        canvas.drawPath(
          Path()
            ..moveTo(-pSize * 0.5, -pSize * 0.55)
            ..lineTo(pSize * 0.35, 0)
            ..lineTo(-pSize * 0.5, pSize * 0.55),
          stroke(math.max(1.5, pSize * 0.2), 1.0),
        );
      case SonnetDecorShape.square:
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: pSize,
            height: pSize,
          ),
          fill(1.0),
        );
    }
  }

  @override
  bool shouldRepaint(
    covariant SonnetBackgroundDecorPainter oldDelegate,
  ) =>
      oldDelegate.variant != variant ||
      oldDelegate.seed != seed ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent;
}

/// Entrance stagger window (sonnetAnimatedGraphics.ts
/// scheduleStagger): every stroke/fill command gets its own time
/// window inside the shot's 0..1 entrance progress. Golden-ratio
/// slots spread the start times evenly, per-command jitter varies
/// the durations, and every span is clamped so all commands
/// complete exactly at progress 1. Stroke and fill commands count
/// separately, and each hatch patch restarts its own schedule (it
/// is its own AnimatedGraphics in the blueprint).
({double delay, double span}) sonnetFixedGeoStaggerWindow(
  int index,
  bool isStroke,
) {
  const golden = 0.6180339887498949;
  final slot = (index * golden) % 1;
  final jitter = ((index * 2654435761) & 0xFFFFFFFF) / 4294967296;
  final delay = slot * (isStroke ? 0.5 : 0.45);
  final span = math.min(
    isStroke ? 0.32 + jitter * 0.26 : 0.4 + jitter * 0.25,
    1 - delay,
  );
  return (delay: delay, span: span);
}

/// One recorded fixed-geo draw command (sonnetAnimatedGraphics.ts
/// AnimatedGraphics): a path with its paint, drawn either as a
/// stroke (trimmed to the staggered length) or a fill (alpha eased
/// in over the first half of its window; rect fills wipe
/// left-to-right instead).
class SonnetFixedGeoCommand {
  const SonnetFixedGeoCommand({
    required this.path,
    required this.paint,
    required this.isStroke,
    this.wipeRect,
  });

  final Path path;
  final Paint paint;
  final bool isStroke;

  /// For rect fills: the rect to wipe left-to-right.
  final Rect? wipeRect;
}

/// A stagger group: commands sharing one stagger schedule, drawn
/// under one optional clip (the hatch mask).
typedef SonnetFixedGeoGroup = ({
  List<SonnetFixedGeoCommand> commands,
  Rect? clip,
});

/// Diagonal hatch patch clipped to a rect (sonnetFixedGeoVariants.ts
/// drawHatching): 1px lines at alpha 0.15, spacing 6 by default.
/// Each line is its own stroke command.
List<SonnetFixedGeoCommand> sonnetFixedGeoHatch(
  Color primary,
  double x,
  double y,
  double w,
  double h, [
  double spacing = 6,
]) {
  final paint = Paint()
    ..color = primary.withValues(alpha: 0.15)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final commands = <SonnetFixedGeoCommand>[];
  for (var i = -w; i < w + h; i += spacing) {
    commands.add(
      SonnetFixedGeoCommand(
        path: Path()
          ..moveTo(x + i, y)
          ..lineTo(x + i + h, y + h),
        paint: paint,
        isStroke: true,
      ),
    );
  }
  return commands;
}

/// Stagger groups for the blueprint-faithful fixed-geo variants
/// (sonnetFixedGeoVariants.ts): all 8 variants, each a small
/// off-centre composition (solid fills + hollow strokes + one
/// hatch patch) drawn with the shared entrance stagger (see
/// [SonnetFixedGeoShotPainter]).
///
/// The blueprint's accent alternates per seed: even seeds take the
/// secondary colour (our accent), odd seeds the primary. Alphas are
/// the blueprint's own (no global layer dimming: the blueprint
/// draws these at full alpha).
List<SonnetFixedGeoGroup> sonnetFixedGeoGroups({
  required int variant,
  required int seed,
  required double radius,
  required Color primary,
  required Color accent,
}) {
  final r = radius;
  final geoAccent = seed.isEven ? accent : primary;
  Paint fill(Color color, double alpha) => Paint()
    ..color = color.withValues(alpha: alpha)
    ..style = PaintingStyle.fill;
  Paint stroke(Color color, double width, double alpha) => Paint()
    ..color = color.withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;
  Path circle(Offset center, double circleRadius) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: circleRadius));
  Path rect(double x, double y, double w, double h) =>
      Path()..addRect(Rect.fromLTWH(x, y, w, h));
  Path diamond(double cx, double cy, double halfDiagonal) => Path()
    ..moveTo(cx, cy - halfDiagonal)
    ..lineTo(cx + halfDiagonal, cy)
    ..lineTo(cx, cy + halfDiagonal)
    ..lineTo(cx - halfDiagonal, cy)
    ..lineTo(cx, cy - halfDiagonal);
  Path triangle(Offset a, Offset b, Offset c) => Path()
    ..moveTo(a.dx, a.dy)
    ..lineTo(b.dx, b.dy)
    ..lineTo(c.dx, c.dy)
    ..lineTo(a.dx, a.dy);
  switch (variant % 8) {
    case 0: // classic-blocks: solid block + hollow frame + hatch patch.
      final hatchX = -r * 0.3;
      final hatchY = -r * 0.4;
      final hatchW = r * 0.4;
      final hatchH = r * 0.25;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: rect(-r * 0.4, -r * 0.2, r * 0.6, r * 0.15),
              paint: fill(primary, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(-r * 0.4, -r * 0.2, r * 0.6, r * 0.15),
            ),
            SonnetFixedGeoCommand(
              path: rect(-r * 0.1, r * 0.1, r * 0.5, r * 0.3),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 1: // twin-pillars: solid pillar + taller hollow frame + hatch strip.
      final hatchX = -r * 0.14;
      final hatchY = -r * 0.2;
      final hatchW = r * 0.12;
      final hatchH = r * 0.4;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: rect(-r * 0.34, -r * 0.28, r * 0.12, r * 0.56),
              paint: fill(geoAccent, 0.65),
              isStroke: false,
              wipeRect: Rect.fromLTWH(-r * 0.34, -r * 0.28, r * 0.12, r * 0.56),
            ),
            SonnetFixedGeoCommand(
              path: rect(
                -r * 0.34 + r * 0.035,
                -r * 0.28 + r * 0.035,
                r * 0.05,
                r * 0.49,
              ),
              paint: fill(primary, 0.35),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                -r * 0.34 + r * 0.035,
                -r * 0.28 + r * 0.035,
                r * 0.05,
                r * 0.49,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(r * 0.06, -r * 0.34, r * 0.28, r * 0.68),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: rect(
                r * 0.06 + r * 0.04,
                -r * 0.34 + r * 0.04,
                r * 0.2,
                r * 0.6,
              ),
              paint: stroke(primary, 1, 0.3),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            5,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 2: // disc-ring: small solid disc + smaller solid core +
      // off-centre hollow ring + hatch chord.
      final hatchX = r * 0.02;
      final hatchY = -r * 0.14;
      final hatchW = r * 0.24;
      final hatchH = r * 0.16;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: circle(Offset(-r * 0.2, r * 0.12), r * 0.15),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
            ),
            SonnetFixedGeoCommand(
              path: circle(Offset(-r * 0.2, r * 0.12), r * 0.06),
              paint: fill(primary, 0.5),
              isStroke: false,
            ),
            SonnetFixedGeoCommand(
              path: circle(Offset(r * 0.14, -r * 0.06), r * 0.3),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: circle(Offset(r * 0.14, -r * 0.06), r * 0.22),
              paint: stroke(primary, 1, 0.3),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            5,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 3: // diamond-pair: large hollow diamond + small solid companion + hatch.
      final direction = seed.isEven ? 1.0 : -1.0;
      final dr = r * 0.3;
      final cx = -r * 0.08 * direction;
      final sr = r * 0.11;
      final sx = r * 0.3 * direction;
      final sy = -r * 0.2;
      final hatchX = sx - sr * 0.8;
      final hatchY = r * 0.16;
      final hatchW = sr * 1.6;
      final hatchH = sr * 1.2;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: diamond(cx, 0, dr),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: diamond(cx, 0, dr * 0.7),
              paint: stroke(primary, 1, 0.3),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: diamond(sx, sy, sr),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            4,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 4: // stripe-stack: solid / hollow / thin accent stripes + hatch.
      final direction = seed.isEven ? 1.0 : -1.0;
      final hatchX = r * 0.26 * direction;
      final hatchY = -r * 0.3;
      final hatchW = r * 0.12;
      final hatchH = r * 0.6;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: rect(
                -r * 0.36 * direction - r * 0.2,
                -r * 0.26,
                r * 0.56,
                r * 0.09,
              ),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                -r * 0.36 * direction - r * 0.2,
                -r * 0.26,
                r * 0.56,
                r * 0.09,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(-r * 0.28, -r * 0.06, r * 0.56, r * 0.16),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: rect(-r * 0.2 * direction, r * 0.2, r * 0.4, r * 0.045),
              paint: fill(primary, 0.5),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                -r * 0.2 * direction,
                r * 0.2,
                r * 0.4,
                r * 0.045,
              ),
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            5,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 5: // corner-els: two thick corner Ls + hollow centre square + hatch.
      final direction = seed.isEven ? 1.0 : -1.0;
      final arm = r * 0.24;
      final thick = r * 0.07;
      final x1 = -r * 0.3 * direction;
      final y1 = -r * 0.24;
      final x2 = r * 0.3 * direction;
      final y2 = r * 0.24;
      final hatchX = -r * 0.09 * direction;
      final hatchY = r * 0.02;
      final hatchW = r * 0.16;
      final hatchH = r * 0.1;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: rect(
                x1 - (direction < 0 ? arm : 0),
                y1,
                arm,
                thick,
              ),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                x1 - (direction < 0 ? arm : 0),
                y1,
                arm,
                thick,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(
                direction < 0 ? x1 - arm : x1,
                y1,
                thick,
                arm,
              ),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                direction < 0 ? x1 - arm : x1,
                y1,
                thick,
                arm,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(
                direction < 0 ? x2 : x2 - arm,
                y2 - thick,
                arm,
                thick,
              ),
              paint: fill(primary, 0.55),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                direction < 0 ? x2 : x2 - arm,
                y2 - thick,
                arm,
                thick,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(
                direction < 0 ? x2 + arm - thick : x2 - thick,
                y2 - arm,
                thick,
                arm,
              ),
              paint: fill(primary, 0.55),
              isStroke: false,
              wipeRect: Rect.fromLTWH(
                direction < 0 ? x2 + arm - thick : x2 - thick,
                y2 - arm,
                thick,
                arm,
              ),
            ),
            SonnetFixedGeoCommand(
              path: rect(-r * 0.13, -r * 0.13, r * 0.26, r * 0.26),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            4,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 6: // twin-wedges: solid up wedge + hollow down wedge + hatch.
      final direction = seed.isEven ? 1.0 : -1.0;
      final wx = -r * 0.14 * direction;
      final hx = r * 0.16 * direction;
      final hatchX = -r * 0.3 * direction - r * 0.05;
      final hatchY = r * 0.1;
      final hatchW = r * 0.2;
      final hatchH = r * 0.18;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: triangle(
                Offset(wx, -r * 0.3),
                Offset(wx + r * 0.24, r * 0.02),
                Offset(wx - r * 0.24, r * 0.02),
              ),
              paint: fill(geoAccent, 0.6),
              isStroke: false,
            ),
            SonnetFixedGeoCommand(
              path: triangle(
                Offset(hx, r * 0.3),
                Offset(hx + r * 0.24, -r * 0.02),
                Offset(hx - r * 0.24, -r * 0.02),
              ),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: triangle(
                Offset(hx, r * 0.2),
                Offset(hx + r * 0.15, 0),
                Offset(hx - r * 0.15, 0),
              ),
              paint: stroke(primary, 1, 0.3),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            5,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    case 7: // cross-ring: solid plus mark inside a hollow ring
      // (0.3r / 0.36r) + hatch square.
      final cx = (seed % 3 - 1) * r * 0.08;
      final arm = r * 0.17;
      final thick = r * 0.075;
      final hatchX = cx + r * 0.18;
      final hatchY = r * 0.14;
      final hatchW = r * 0.16;
      final hatchH = r * 0.16;
      return [
        (
          commands: [
            SonnetFixedGeoCommand(
              path: rect(cx - arm, -thick / 2, arm * 2, thick),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(cx - arm, -thick / 2, arm * 2, thick),
            ),
            SonnetFixedGeoCommand(
              path: rect(cx - thick / 2, -arm, thick, arm * 2),
              paint: fill(geoAccent, 0.7),
              isStroke: false,
              wipeRect: Rect.fromLTWH(cx - thick / 2, -arm, thick, arm * 2),
            ),
            SonnetFixedGeoCommand(
              path: circle(Offset(cx, 0), r * 0.3),
              paint: stroke(primary, 2, 0.6),
              isStroke: true,
            ),
            SonnetFixedGeoCommand(
              path: circle(Offset(cx, 0), r * 0.36),
              paint: stroke(primary, 1, 0.25),
              isStroke: true,
            ),
          ],
          clip: null,
        ),
        (
          commands: sonnetFixedGeoHatch(
            primary,
            hatchX,
            hatchY,
            hatchW,
            hatchH,
            4,
          ),
          clip: Rect.fromLTWH(hatchX, hatchY, hatchW, hatchH),
        ),
      ];
    default:
      return const [];
  }
}

/// Shot-level fixed geometry (sonnetFixedGeoVariants.ts): all 8
/// variants (classic-blocks, twin-pillars, disc-ring,
/// diamond-pair, stripe-stack, corner-els, twin-wedges,
/// cross-ring), each a small off-centre composition (solid fills +
/// hollow strokes + one hatch patch) drawn with the shared
/// entrance stagger — see [sonnetFixedGeoGroups]. Alphas are the
/// blueprint's own per-shape values; the blueprint has no
/// chorus/verse layer dimming for this layer.
class SonnetFixedGeoShotPainter extends CustomPainter {
  const SonnetFixedGeoShotPainter({
    required this.variant,
    required this.seed,
    required this.radius,
    required this.primary,
    required this.accent,
    this.progress = 1.0,
  });

  final int variant;
  final int seed;
  final double radius;
  final Color primary;
  final Color accent;

  /// Shot entrance progress 0..1 (blueprint sonnetShotMg.ts
  /// updateTime: from the shot start to max(last word start,
  /// start + 95% of the shot duration)). Every variant grows
  /// with it through the shared stagger schedule.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (final group in sonnetFixedGeoGroups(
      variant: variant,
      seed: seed,
      radius: radius,
      primary: primary,
      accent: accent,
    )) {
      _drawStaggeredGroup(canvas, group, progress);
    }
    canvas.restore();
  }

  /// Draws one stagger group (sonnetAnimatedGraphics.ts update):
  /// each command runs in its own golden-ratio window; strokes are
  /// trimmed to the eased length, fills fade in over the first half
  /// of their window, rect fills wipe left-to-right. A command
  /// still waiting for its window draws nothing.
  void _drawStaggeredGroup(
    Canvas canvas,
    SonnetFixedGeoGroup group,
    double progress,
  ) {
    var strokeIndex = 0;
    var fillIndex = 0;
    final clip = group.clip;
    if (clip != null) {
      canvas.save();
      canvas.clipRect(clip);
    }
    for (final command in group.commands) {
      final index = command.isStroke ? strokeIndex++ : fillIndex++;
      final window = sonnetFixedGeoStaggerWindow(index, command.isStroke);
      final localRaw = ((progress - window.delay) / window.span).clamp(
        0.0,
        1.0,
      );
      if (localRaw <= 0) continue;
      // Cubic ease-out, applied locally per command.
      final local = 1 - math.pow(1 - localRaw, 3).toDouble();
      if (command.isStroke) {
        canvas.drawPath(_trimPath(command.path, local), command.paint);
      } else if (command.wipeRect != null) {
        final rect = command.wipeRect!;
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left,
            rect.top,
            rect.width * local,
            rect.height,
          ),
          command.paint,
        );
      } else {
        final alphaProgress =
            1 - math.pow(1 - math.min(1, localRaw * 2), 3).toDouble();
        canvas.drawPath(
          command.path,
          Paint()
            ..color = command.paint.color.withValues(
              alpha: command.paint.color.a * alphaProgress,
            )
            ..style = command.paint.style
            ..strokeWidth = command.paint.strokeWidth,
        );
      }
    }
    if (clip != null) canvas.restore();
  }

  /// The first [fraction] of [path] by arc length.
  Path _trimPath(Path path, double fraction) {
    final metrics = path.computeMetrics().toList();
    var total = 0.0;
    for (final metric in metrics) {
      total += metric.length;
    }
    var target = total * fraction.clamp(0.0, 1.0);
    final out = Path();
    for (final metric in metrics) {
      if (target <= 0) break;
      final length = math.min(target, metric.length);
      out.addPath(metric.extractPath(0, length), Offset.zero);
      target -= length;
    }
    return out;
  }

  @override
  bool shouldRepaint(
    covariant SonnetFixedGeoShotPainter oldDelegate,
  ) =>
      oldDelegate.variant != variant ||
      oldDelegate.seed != seed ||
      oldDelegate.radius != radius ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress;
}

/// One fixed-geometric frame around a word (sonnetTextFixedGeo.ts):
/// 7 plans — hollow straight-frame, rotated-frame,
/// orbit-crosshair, split-arches; solid orb-hatch, music-steps,
/// bent-lines. Alpha 0.4 (chorus) / 0.25 (sonnetTextFixedGeo.ts).
class SonnetTextFixedGeoSpec {
  const SonnetTextFixedGeoSpec({
    required this.center,
    required this.width,
    required this.height,
    required this.rotation,
    required this.fontSize,
    required this.variant,
    required this.seed,
    required this.isChorus,
  });

  final Offset center;
  final double width;
  final double height;
  final double rotation;
  final double fontSize;
  final int variant;
  final int seed;
  final bool isChorus;
}

class SonnetTextFixedGeoPainter extends CustomPainter {
  const SonnetTextFixedGeoPainter({
    required this.specs,
    required this.primary,
    required this.accent,
  });

  final List<SonnetTextFixedGeoSpec> specs;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (final spec in specs) {
      _paintSpec(canvas, spec);
    }
    canvas.restore();
  }

  void _paintSpec(Canvas canvas, SonnetTextFixedGeoSpec spec) {
    final alpha = (spec.isChorus ? 0.4 : 0.25) + (spec.seed % 10) * 0.03;
    final paint = Paint()
      ..color = primary.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final accentPaint = Paint()
      ..color = accent.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.translate(spec.center.dx, spec.center.dy);
    canvas.rotate(spec.rotation);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: spec.width,
      height: spec.height,
    );
    switch (spec.variant % 7) {
      case 0: // straight-frame
        canvas.drawRect(rect, paint);
      case 1: // rotated-frame
        canvas.drawRect(rect, paint);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(rect, accentPaint);
      case 2: // orbit-crosshair
        canvas.drawCircle(Offset.zero, spec.fontSize * 0.8, paint);
        canvas.drawLine(
          Offset(-spec.width / 2, 0),
          Offset(spec.width / 2, 0),
          accentPaint,
        );
        canvas.drawLine(
          Offset(0, -spec.height / 2),
          Offset(0, spec.height / 2),
          accentPaint,
        );
      case 3: // split-arches
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset.zero,
            radius: spec.fontSize * 0.8,
          ),
          -math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset.zero,
            radius: spec.fontSize * 0.6,
          ),
          0,
          math.pi,
          false,
          accentPaint,
        );
      case 4: // orb-hatch
        canvas.drawCircle(Offset.zero, spec.fontSize * 0.8, paint);
        for (var i = -3; i <= 3; i++) {
          canvas.drawLine(
            Offset(i * spec.fontSize * 0.2, -spec.fontSize * 0.8),
            Offset(i * spec.fontSize * 0.2, spec.fontSize * 0.8),
            accentPaint,
          );
        }
      case 5: // music-steps
        final stepWidth = spec.width / 4;
        for (var i = 0; i < 4; i++) {
          canvas.drawRect(
            Rect.fromLTWH(
              -spec.width / 2 + i * stepWidth,
              spec.height / 2 - (i + 1) * spec.height / 4,
              stepWidth,
              (i + 1) * spec.height / 4,
            ),
            i % 2 == 0 ? paint : accentPaint,
          );
        }
      case 6: // bent-lines
        final path = Path()
          ..moveTo(-spec.width / 2, spec.height / 2)
          ..lineTo(0, -spec.height / 2)
          ..lineTo(spec.width / 2, spec.height / 2);
        canvas.drawPath(path, paint);
        final path2 = Path()
          ..moveTo(-spec.width / 2, -spec.height / 2)
          ..lineTo(0, spec.height / 2)
          ..lineTo(spec.width / 2, -spec.height / 2);
        canvas.drawPath(path2, accentPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant SonnetTextFixedGeoPainter oldDelegate,
  ) =>
      oldDelegate.specs != specs ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent;
}

/// One traced frame around a word (sonnetTextViewBuilder.ts):
/// a rectangle traced left → top → right → bottom (clockwise,
/// top-first) plus corner ornaments growing on the elastic curve
/// (sonnetFrameDecor.ts).
class SonnetFrameDecorSpec {
  const SonnetFrameDecorSpec({
    required this.center,
    required this.width,
    required this.height,
    required this.rotation,
    required this.fontSize,
    required this.variant,
    required this.progress,
  });

  final Offset center;
  final double width;
  final double height;
  final double rotation;
  final double fontSize;
  final int variant;
  final double progress;
}

class SonnetFrameDecorPainter extends CustomPainter {
  const SonnetFrameDecorPainter({
    required this.specs,
    required this.primary,
    required this.accent,
  });

  final List<SonnetFrameDecorSpec> specs;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    for (final spec in specs) {
      _paintSpec(canvas, spec);
    }
    canvas.restore();
  }

  void _paintSpec(Canvas canvas, SonnetFrameDecorSpec spec) {
    if (spec.progress <= 0) return;
    final t = spec.progress.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(spec.center.dx, spec.center.dy);
    canvas.rotate(spec.rotation);
    final halfW = spec.width / 2;
    final halfH = spec.height / 2;
    final alpha = 0.5 * (1 - t * 0.5);
    final paint = Paint()
      ..color = primary.withValues(alpha: alpha)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final corners = <Offset>[
      Offset(-halfW, -halfH),
      Offset(halfW, -halfH),
      Offset(halfW, halfH),
      Offset(-halfW, halfH),
    ];
    final path = Path()..moveTo(corners[0].dx, corners[0].dy);
    final totalLength = 2 * (spec.width + spec.height);
    final traceLength = t * totalLength;
    var remaining = traceLength;
    for (var i = 0; i < 4; i++) {
      final start = corners[i];
      final end = corners[(i + 1) % 4];
      final edgeLength = (end - start).distance;
      if (remaining <= 0) break;
      final drawLength = math.min(remaining, edgeLength);
      final ratio = drawLength / edgeLength;
      final to = Offset(
        start.dx + (end.dx - start.dx) * ratio,
        start.dy + (end.dy - start.dy) * ratio,
      );
      path.lineTo(to.dx, to.dy);
      remaining -= drawLength;
    }
    canvas.drawPath(path, paint);

    final ornamentScale = sonnetElasticOut(t);
    final ornamentPaint = Paint()
      ..color = accent.withValues(alpha: alpha)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final cornerLength = spec.fontSize * 0.3 * ornamentScale;
    for (final corner in corners) {
      final dx = corner.dx.sign;
      final dy = corner.dy.sign;
      canvas.drawLine(
        corner,
        Offset(corner.dx + dx * cornerLength, corner.dy),
        ornamentPaint,
      );
      canvas.drawLine(
        corner,
        Offset(corner.dx, corner.dy + dy * cornerLength),
        ornamentPaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant SonnetFrameDecorPainter oldDelegate,
  ) =>
      oldDelegate.specs != specs ||
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent;
}

/// Outer-frame metadata text (sonnetSceneBuilder.ts): the theme
/// name as `[ THEME ] NAME`, upper-cased.
String sonnetOuterMetadataText(String themeName) =>
    '[ THEME ] ${themeName.toUpperCase()}';

/// Screen-fixed outer frame (sonnetFrameOverlay.ts): a corner
/// cluster top-left, a cluster bottom-right, a cross, a diamond
/// and a ✦ star. Margin max(30, 5% of the smaller side). Skipped
/// when outerFrameMode is 'none'. In 'full' mode the theme metadata
/// text ([sonnetOuterMetadataText]) is drawn vertically along the
/// left edge as well (sonnetSceneBuilder.ts: 14px bold, letter
/// spacing 4, alpha 0.2, rotated -90°, bottom-anchored at
/// (20, height - 20)); 'frame' mode draws the frame marks only.
class SonnetFrameOverlayPainter extends CustomPainter {
  const SonnetFrameOverlayPainter({
    required this.primary,
    this.showMetadata = false,
    this.metadataName = '',
  });

  final Color primary;

  /// True only in outer-frame 'full' mode (and never in
  /// showOnlyText — the stage does not build this painter then).
  final bool showMetadata;

  /// Blueprint theme name (FoliaTheme.name).
  final String metadataName;

  @override
  void paint(Canvas canvas, Size size) {
    if (showMetadata && metadataName.isNotEmpty) {
      _paintMetadata(canvas, size);
    }
    final margin = math.max(30.0, math.min(size.width, size.height) * 0.05);
    final alpha = 0.5;
    final paint = Paint()
      ..color = primary.withValues(alpha: alpha)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final small = margin * 0.3;
    final large = margin * 0.6;
    // Top-left cluster.
    canvas.drawLine(
      Offset(margin, margin + large),
      Offset(margin, margin),
      paint,
    );
    canvas.drawLine(
      Offset(margin, margin),
      Offset(margin + large, margin),
      paint,
    );
    canvas.drawLine(
      Offset(margin, margin + small),
      Offset(margin + small, margin + small),
      paint,
    );
    canvas.drawLine(
      Offset(margin + small, margin + small),
      Offset(margin + small, margin),
      paint,
    );
    // Bottom-right cluster.
    canvas.drawLine(
      Offset(size.width - margin, size.height - margin - large),
      Offset(size.width - margin, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, size.height - margin),
      Offset(size.width - margin - large, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, size.height - margin - small),
      Offset(size.width - margin - small, size.height - margin - small),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin - small, size.height - margin - small),
      Offset(size.width - margin - small, size.height - margin),
      paint,
    );
    // Cross.
    final crossX = size.width * 0.5;
    final crossY = size.height * 0.08;
    canvas.drawLine(
      Offset(crossX - small, crossY),
      Offset(crossX + small, crossY),
      paint,
    );
    canvas.drawLine(
      Offset(crossX, crossY - small),
      Offset(crossX, crossY + small),
      paint,
    );
    // Diamond.
    final diamondX = size.width * 0.08;
    final diamondY = size.height * 0.5;
    final diamondPath = Path()
      ..moveTo(diamondX, diamondY - small)
      ..lineTo(diamondX + small, diamondY)
      ..lineTo(diamondX, diamondY + small)
      ..lineTo(diamondX - small, diamondY)
      ..close();
    canvas.drawPath(diamondPath, paint);
    // Star (✦).
    final starX = size.width * 0.92;
    final starY = size.height * 0.5;
    final starPath = Path()
      ..moveTo(starX, starY - small)
      ..lineTo(starX + small * 0.3, starY - small * 0.3)
      ..lineTo(starX + small, starY)
      ..lineTo(starX + small * 0.3, starY + small * 0.3)
      ..lineTo(starX, starY + small)
      ..lineTo(starX - small * 0.3, starY + small * 0.3)
      ..lineTo(starX - small, starY)
      ..lineTo(starX - small * 0.3, starY - small * 0.3)
      ..close();
    canvas.drawPath(starPath, paint);
  }

  /// Vertical theme metadata text along the left edge.
  ///
  /// Blueprint: anchor (0, 1) at (20, height - 20), rotated -90°,
  /// so the text reads bottom-to-top inside the 20px left margin.
  /// After rotate(-π/2) local +x points up and local +y points
  /// right, so translating to (20 - textHeight, height - 20) lands
  /// the text's bottom-left anchor exactly on (20, height - 20).
  void _paintMetadata(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: sonnetOuterMetadataText(metadataName),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 4,
          color: primary.withValues(alpha: 0.2),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(
      20 - textPainter.height,
      size.height - 20,
    );
    canvas.rotate(-math.pi / 2);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant SonnetFrameOverlayPainter oldDelegate,
  ) =>
      oldDelegate.primary != primary ||
      oldDelegate.showMetadata != showMetadata ||
      oldDelegate.metadataName != metadataName;
}

/// Draws a list of hollow outline words (giant decorative text,
/// sonnetTextViewBuilder.ts). Decorations are hollow (stroke)
/// at alpha 0.2, with a soft glow of |zDepth| × fontSize × 0.12
/// (sonnetTextViewBuilder.ts). The stage renders each one with
/// the word's own style, rotated by [SonnetDecoration.rotation].
class SonnetDecorationStyle {
  const SonnetDecorationStyle({
    required this.color,
    required this.zDepthBlur,
  });

  final Color color;
  final double zDepthBlur;
}

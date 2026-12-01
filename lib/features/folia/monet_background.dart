import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Port of the canvas-only Monet background colour treatment in
/// `monetBackgroundPaint.ts` (luminance, wash endpoints/colour, post-processing).
/// Overlay painting is intentionally excluded: `monet_stage.dart` already
/// draws the gradient and the 18 streaks.

double _luminanceOf(double r, double g, double b) =>
    0.2126 * r + 0.7152 * g + 0.0722 * b;

double _clamp(double value, double min, double max) =>
    value < min ? min : (value > max ? max : value);

double _mix(double from, double to, double amount) =>
    from + (to - from) * amount;

/// Blueprint `resolveWashEndpoints`: the darker of background and primary is
/// the wash shadow, the lighter one is the highlight.
({List<int> shadow, List<int> highlight}) _resolveWashEndpoints(
  List<int> background,
  List<int> primary,
) {
  final backgroundLuminance = _luminanceOf(
    background[0].toDouble(),
    background[1].toDouble(),
    background[2].toDouble(),
  );
  final primaryLuminance = _luminanceOf(
    primary[0].toDouble(),
    primary[1].toDouble(),
    primary[2].toDouble(),
  );
  return backgroundLuminance <= primaryLuminance
      ? (shadow: background, highlight: primary)
      : (shadow: primary, highlight: background);
}

/// Blueprint `resolveWashColor`: [normalizedLuminance] is in 0..1.
List<double> _resolveWashColor(
  double normalizedLuminance,
  List<int> background,
  List<int> accent,
  List<int> primary,
) {
  final endpoints = _resolveWashEndpoints(background, primary);
  final shadow = endpoints.shadow;
  final highlight = endpoints.highlight;
  if (normalizedLuminance <= 0.55) {
    final amount = normalizedLuminance / 0.55;
    return [
      _mix(shadow[0].toDouble(), accent[0].toDouble(), amount),
      _mix(shadow[1].toDouble(), accent[1].toDouble(), amount),
      _mix(shadow[2].toDouble(), accent[2].toDouble(), amount),
    ];
  }
  final amount = (normalizedLuminance - 0.55) / 0.45;
  return [
    _mix(accent[0].toDouble(), highlight[0].toDouble(), amount),
    _mix(accent[1].toDouble(), highlight[1].toDouble(), amount),
    _mix(accent[2].toDouble(), highlight[2].toDouble(), amount),
  ];
}

/// Applies the Monet colour treatment to raw RGBA bytes in place-ish (returns
/// a new list). Channel values are 0..255 integers; alpha is preserved.
List<int> monetTreatRgbaBytes(
  List<int> rgba, {
  required List<int> background,
  required List<int> primary,
  required List<int> accent,
  double grayscale = 0,
  double saturation = 1.05,
  double wash = 0.34,
}) {
  final g = _clamp(grayscale, 0, 1);
  final s = _clamp(saturation, 0, 2);
  final w = _clamp(wash, 0, 1);
  if (g <= 0 && (s - 1).abs() < 0.001 && w <= 0) {
    return List<int>.from(rgba);
  }

  final out = List<int>.from(rgba);
  for (var i = 0; i + 3 < out.length; i += 4) {
    if (out[i + 3] == 0) continue;
    var r = out[i].toDouble();
    var gr = out[i + 1].toDouble();
    var b = out[i + 2].toDouble();

    final luminance = _luminanceOf(r, gr, b);
    if (g > 0) {
      r = _mix(r, luminance, g);
      gr = _mix(gr, luminance, g);
      b = _mix(b, luminance, g);
    }
    if ((s - 1).abs() >= 0.001) {
      final saturatedLuminance = _luminanceOf(r, gr, b);
      r = saturatedLuminance + (r - saturatedLuminance) * s;
      gr = saturatedLuminance + (gr - saturatedLuminance) * s;
      b = saturatedLuminance + (b - saturatedLuminance) * s;
    }
    if (w > 0) {
      final washColor = _resolveWashColor(
        _clamp(luminance / 255, 0, 1),
        background,
        accent,
        primary,
      );
      r = _mix(r, washColor[0], w);
      gr = _mix(gr, washColor[1], w);
      b = _mix(b, washColor[2], w);
    }

    out[i] = _clamp(r, 0, 255).round();
    out[i + 1] = _clamp(gr, 0, 255).round();
    out[i + 2] = _clamp(b, 0, 255).round();
  }
  return out;
}

/// Treats [cover]'s pixels with [monetTreatRgbaBytes] and decodes the result
/// into a new [ui.Image]. Theme colours are Flutter 0..1 floats and are
/// converted to the blueprint's 0..255 channels here.
Future<ui.Image> monetTreatCoverImage(
  ui.Image cover, {
  required Color background,
  required Color primary,
  required Color accent,
  double grayscale = 0,
  double saturation = 1.05,
  double wash = 0.34,
}) async {
  final byteData = await cover.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (byteData == null) {
    throw StateError('Failed to read raw RGBA pixels from cover image.');
  }
  final treated = monetTreatRgbaBytes(
    byteData.buffer.asUint8List(),
    background: [
      (background.r * 255).round(),
      (background.g * 255).round(),
      (background.b * 255).round(),
    ],
    primary: [
      (primary.r * 255).round(),
      (primary.g * 255).round(),
      (primary.b * 255).round(),
    ],
    accent: [
      (accent.r * 255).round(),
      (accent.g * 255).round(),
      (accent.b * 255).round(),
    ],
    grayscale: grayscale,
    saturation: saturation,
    wash: wash,
  );
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    Uint8List.fromList(treated),
    cover.width,
    cover.height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

/// Composites the full Monet background layer onto [canvas], matching
/// `MonetBackgroundLayer.tsx:232-292`. The treated cover is confined to the
/// left ~60% at low opacity with a horizontal fade and three darkening
/// gradients — this is what keeps the result from reading as the raw cover.
void paintMonetBackgroundLayer(
  ui.Canvas canvas,
  Size size, {
  required ui.Image? bgCover,
  required Color background,
  required Color primary,
  required Color accent,
  required double backgroundOverlayOpacity,
}) {
  final w = size.width;
  final h = size.height;
  final overlay = backgroundOverlayOpacity.clamp(0.0, 1.0);
  final rect = Offset.zero & size;

  // Blueprint :238-244 + :98-101: base fill + 135deg fallback gradient.
  canvas.drawRect(rect, Paint()..color = background);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: 0.22),
          background.withValues(alpha: 0.96),
          primary.withValues(alpha: 0.18),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(rect),
  );

  // Blueprint :246-272: treated cover only in left 60%, low opacity, masked
  // with a rightward fade (:250-251).
  final bg = bgCover;
  if (bg != null) {
    final paneW = w * 0.60;
    final imageOpacity = 0.3 + overlay * 0.16;
    final paneRect = Rect.fromLTWH(0, 0, paneW, h);
    final src = Rect.fromLTWH(0, 0, bg.width.toDouble(), bg.height.toDouble());
    final scale = math.max(paneW / bg.width, h / bg.height);
    final cw = bg.width * scale;
    final ch = bg.height * scale;
    final dst = Rect.fromLTWH((paneW - cw) / 2, (h - ch) / 2, cw, ch);

    canvas.saveLayer(paneRect, Paint());
    canvas.saveLayer(
      paneRect,
      Paint()..color = Color.fromRGBO(255, 255, 255, imageOpacity),
    );
    canvas.clipRect(paneRect);
    canvas.drawImageRect(bg, src, dst, Paint()..filterQuality = FilterQuality.medium);
    // Horizontal fade mask: 0%→100%, 48%→94%, 74%→46%, 100%→0.
    canvas.drawRect(
      paneRect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: const [
            Color(0xFFFFFFFF),
            Color(0xFFF0F0F0),
            Color(0xFF757575),
            Color(0x00000000),
          ],
          stops: const [0, 0.48, 0.74, 1],
        ).createShader(paneRect),
    );
    canvas.restore();
    canvas.restore();
  }

  // Canvas-layer paintMonetOverlay (monetBackgroundPaint.ts:162-191).
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: 0.08 + overlay * 0.62),
          background.withValues(alpha: 0.16 + overlay * 0.58),
          primary.withValues(alpha: 0.06 + overlay * 0.36),
        ],
        stops: const [0, 0.44, 1],
      ).createShader(rect),
  );
  // left bloom radial gradient (:170-174).
  final bloomCenter = Offset(w * 0.18, h * 0.34);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = RadialGradient(
        center: Alignment((bloomCenter.dx / w) * 2 - 1, (bloomCenter.dy / h) * 2 - 1),
        radius: (w * 0.55) / math.min(w, h),
        colors: [
          accent.withValues(alpha: overlay * 0.42),
          background.withValues(alpha: 0),
        ],
      ).createShader(rect),
  );
  // right veil (:176-180).
  final veilRect = Rect.fromLTWH(w * 0.45, 0, w * 0.55, h);
  canvas.drawRect(
    veilRect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          background.withValues(alpha: 0),
          background.withValues(alpha: 0.18 + overlay * 0.38),
        ],
      ).createShader(veilRect),
  );
  // 18 thin vertical streaks (:186-191).
  for (var i = 0; i < 18; i++) {
    final x = (i * 127) % w;
    final y = ((i * 211) % h.toInt()).toDouble() - 40;
    canvas.drawRect(
      Rect.fromLTWH(x.toDouble(), y, 1, h * 0.28),
      Paint()..color = background.withValues(alpha: 0.1 + overlay * 0.08),
    );
  }

  // Blueprint :274-279: horizontal darkening gradient.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          background.withValues(alpha: 0.14),
          background.withValues(alpha: 0.28),
          background.withValues(alpha: 0.62),
          background.withValues(alpha: 0.86),
        ],
        stops: const [0, 0.28, 0.64, 1],
      ).createShader(rect),
  );
  // Blueprint :280-287: accent radial at 18% 34%.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.64, -0.32),
        radius: 1.0,
        colors: [
          accent.withValues(alpha: 0.18),
          accent.withValues(alpha: 0),
        ],
      ).createShader(rect),
  );
  // Blueprint :102-105 + :288-291: readability gradient.
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          background.withValues(alpha: 0.18),
          background.withValues(alpha: 0.32),
          background.withValues(alpha: 0.66),
          background.withValues(alpha: 0.82),
        ],
        stops: const [0, 0.34, 0.70, 1],
      ).createShader(rect),
  );
}

/// Blueprint `paintMonetBackground` (monetBackgroundPaint.ts:198-218): paints
/// the cover cropped to a 1920x1080 canvas WITH a blur filter, then applies the
/// pixel colour treatment. The blur is what keeps the result from reading as
/// the raw cover image; `monetTreatCoverImage` alone only recolours pixels.
Future<ui.Image> monetBuildBackgroundImage(
  ui.Image cover, {
  required Color background,
  required Color primary,
  required Color accent,
  double blurPx = 6,
  double grayscale = 0,
  double saturation = 1.05,
  double wash = 0.34,
}) async {
  const canvasW = 1920;
  const canvasH = 1080;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  // Blueprint :206-207: fill the theme background beneath the blurred cover.
  canvas.drawRect(
    Rect.fromLTWH(0, 0, canvasW.toDouble(), canvasH.toDouble()),
    Paint()..color = background,
  );

  // Blueprint drawCoverCropped :39-57 + ctx.filter = blur(blurPx) :210-212.
  final iw = cover.width.toDouble();
  final ih = cover.height.toDouble();
  if (iw > 0 && ih > 0) {
    final scale = math.max(canvasW / iw, canvasH / ih);
    final dw = iw * scale;
    final dh = ih * scale;
    final dst = Rect.fromLTWH((canvasW - dw) / 2, (canvasH - dh) / 2, dw, dh);
    final paint = Paint()..filterQuality = FilterQuality.high;
    if (blurPx > 0) {
      paint.imageFilter = ui.ImageFilter.blur(
        sigmaX: blurPx,
        sigmaY: blurPx,
      );
    }
    canvas.drawImageRect(
      cover,
      Rect.fromLTWH(0, 0, iw, ih),
      dst,
      paint,
    );
  }

  final rendered = await recorder.endRecording().toImage(canvasW, canvasH);
  final byteData =
      await rendered.toByteData(format: ui.ImageByteFormat.rawRgba);
  rendered.dispose();
  if (byteData == null) {
    throw StateError('Failed to read raw RGBA pixels from monet background.');
  }

  final treated = monetTreatRgbaBytes(
    byteData.buffer.asUint8List(),
    background: [
      (background.r * 255).round(),
      (background.g * 255).round(),
      (background.b * 255).round(),
    ],
    primary: [
      (primary.r * 255).round(),
      (primary.g * 255).round(),
      (primary.b * 255).round(),
    ],
    accent: [
      (accent.r * 255).round(),
      (accent.g * 255).round(),
      (accent.b * 255).round(),
    ],
    grayscale: grayscale,
    saturation: saturation,
    wash: wash,
  );

  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    Uint8List.fromList(treated),
    canvasW,
    canvasH,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

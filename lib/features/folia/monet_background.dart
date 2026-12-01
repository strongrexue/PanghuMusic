import 'dart:async';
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

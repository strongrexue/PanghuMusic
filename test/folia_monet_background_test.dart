import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/monet_background.dart';

const _background = <int>[20, 40, 60];
const _primary = <int>[200, 180, 160];
const _accent = <int>[90, 120, 150];

double _luminance(List<int> rgb) =>
    0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];

double _mix(double from, double to, double amount) =>
    from + (to - from) * amount;

List<int> _treat(
  List<int> rgba, {
  double grayscale = 0,
  double saturation = 1,
  double wash = 0,
}) =>
    monetTreatRgbaBytes(
      rgba,
      background: _background,
      primary: _primary,
      accent: _accent,
      grayscale: grayscale,
      saturation: saturation,
      wash: wash,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('monetTreatRgbaBytes', () {
    test('grayscale=1 yields blueprint luminance and keeps alpha', () {
      final pixel = <int>[100, 150, 200, 255];
      final out = _treat(pixel, grayscale: 1);
      final expected = _luminance(pixel).round(); // 142.98 -> 143
      expect(expected, 143);
      expect(out, <int>[expected, expected, expected, 255]);
    });

    test('saturation=1 is identity; saturation=0 is fully gray', () {
      final pixel = <int>[100, 150, 200, 200];
      expect(_treat(pixel, saturation: 1), pixel);
      final gray = _treat(pixel, saturation: 0);
      final expected = _luminance(pixel).round();
      expect(gray, <int>[expected, expected, expected, 200]);
    });

    test('wash mixes the pixel toward the blueprint wash colour', () {
      const pixel = <int>[100, 150, 200, 255];
      const washAmount = 0.34;

      // Blueprint: resolveWashEndpoints(background, primary).
      // luminance(background) < luminance(primary), so shadow=background,
      // highlight=primary.
      final normalized = _luminance(pixel) / 255; // 0.560705882...
      expect(normalized, greaterThan(0.55));
      final amount = (normalized - 0.55) / 0.45;
      final washColor = [
        _mix(_accent[0].toDouble(), _primary[0].toDouble(), amount),
        _mix(_accent[1].toDouble(), _primary[1].toDouble(), amount),
        _mix(_accent[2].toDouble(), _primary[2].toDouble(), amount),
      ];
      final expected = [
        for (var i = 0; i < 3; i++)
          _mix(pixel[i].toDouble(), washColor[i], washAmount).round(),
      ];
      expect(expected, <int>[97, 140, 183]);

      final out = _treat(pixel, wash: washAmount);
      expect(out, <int>[...expected, 255]);
    });

    test('alpha is never modified, including fully transparent pixels', () {
      final rgba = <int>[
        100, 150, 200, 0, // fully transparent: skipped entirely
        10, 20, 30, 77,
        240, 130, 40, 128,
      ];
      final out = monetTreatRgbaBytes(
        rgba,
        background: _background,
        primary: _primary,
        accent: _accent,
        grayscale: 0.8,
        saturation: 0.5,
        wash: 0.7,
      );
      expect(out[3], 0);
      expect(out.first, rgba.first); // transparent pixel untouched
      expect(out[7], 77);
      expect(out[11], 128);
    });

    test('identity parameters leave every byte unchanged', () {
      final rgba = <int>[
        0, 0, 0, 0,
        12, 34, 56, 78,
        255, 128, 7, 255,
      ];
      final out = _treat(rgba, grayscale: 0, saturation: 1, wash: 0);
      expect(out, rgba);
    });
  });

  group('monetTreatCoverImage', () {
    test('decodes a treated image with identical dimensions', () async {
      final cover = await _solidImage(3, 2, const [100, 150, 200, 255]);
      final treated = await monetTreatCoverImage(
        cover,
        background: const Color(0xFF14283C), // 20,40,60
        primary: const Color(0xFFC8B4A0), // 200,180,160
        accent: const Color(0xFF5A7896), // 90,120,150
        grayscale: 1,
        saturation: 1,
        wash: 0,
      );
      expect(treated.width, 3);
      expect(treated.height, 2);
      final bytes = await treated.toByteData(format: ui.ImageByteFormat.rawRgba);
      final value = _luminance([100, 150, 200]).round();
      expect(bytes!.buffer.asUint8List().sublist(0, 4),
          <int>[value, value, value, 255]);
      cover.dispose();
      treated.dispose();
    });
  });
}

Future<ui.Image> _solidImage(int width, int height, List<int> rgba) async {
  final pixels = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    pixels.setRange(i * 4, i * 4 + 4, rgba);
  }
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

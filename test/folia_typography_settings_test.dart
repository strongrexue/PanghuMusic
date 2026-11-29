import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/sonnet_tuning.dart';

void main() {
  group('FoliaLyricsFontSettings', () {
    test('defaults match the blueprint', () {
      const s = FoliaLyricsFontSettings();
      expect(s.fontStyle, 'sans');
      expect(s.fontScale, 1.0);
      expect(s.fontWeight, isNull);
      expect(s.customFontFamily, isNull);
      expect(s.fallbackFamilies, isEmpty);
      expect(s.lyricsOpacity, 1.0);
      expect(s, FoliaLyricsFontSettings.defaults);
    });

    test('JSON round-trip', () {
      const s = FoliaLyricsFontSettings(
        fontStyle: 'serif',
        fontScale: 1.2,
        fontWeight: 700,
        customFontFamily: 'MyFont',
        fallbackFamilies: ['A', 'B'],
        lyricsOpacity: 0.5,
      );
      expect(FoliaLyricsFontSettings.decode(s.encode()), s);
    });

    test('clamps out-of-range values and falls back invalid enums', () {
      final s = FoliaLyricsFontSettings.fromJson({
        'fontStyle': 'bogus',
        'fontScale': 9.9,
        'fontWeight': 437,
        'lyricsOpacity': -1.0,
        'fallbackFamilies': ['A', 42, 'B'],
      });
      expect(s.fontStyle, 'sans');
      expect(s.fontScale, 1.4);
      expect(s.fontWeight, 440); // 437 → round to nearest 10
      expect(s.lyricsOpacity, 0.2);
      expect(s.fallbackFamilies, ['A', 'B']);
    });

    test('corrupt JSON falls back to defaults', () {
      expect(
        FoliaLyricsFontSettings.decode('{not json'),
        FoliaLyricsFontSettings.defaults,
      );
      expect(
        FoliaLyricsFontSettings.decode('[]'),
        FoliaLyricsFontSettings.defaults,
      );
    });

    test('copyWith can explicitly clear nullable fields', () {
      const s = FoliaLyricsFontSettings(
        fontWeight: 700,
        customFontFamily: 'X',
      );
      final cleared = s.copyWith(fontWeight: null, customFontFamily: null);
      expect(cleared.fontWeight, isNull);
      expect(cleared.customFontFamily, isNull);
    });
  });

  group('FoliaSubtitleSettings', () {
    test('defaults match the blueprint', () {
      const s = FoliaSubtitleSettings();
      expect(s.hidePlayerTranslationSubtitle, isFalse);
      expect(s.subtitleOverlayRows, 1);
      expect(s.subtitleContentMode, 'translation');
      expect(s.subtitleOverlayOpacity, 0.6);
      expect(s.subtitleUpcomingLyricsBlur, isTrue);
      expect(s.showHarmonySubtitle, isTrue);
      expect(s.harmonySubtitleBackground, isTrue);
      expect(s.subtitleFontInheritsLyrics, isTrue);
      expect(s.subtitleFontScale, 1.0);
      expect(s.subtitleFontStyle, 'sans');
      expect(s.subtitleFontWeight, isNull);
      expect(s.subtitleFontFamily, isNull);
      expect(s.subtitleFontFallbackFamilies, isEmpty);
      expect(s, FoliaSubtitleSettings.defaults);
    });

    test('JSON round-trip', () {
      const s = FoliaSubtitleSettings(
        hidePlayerTranslationSubtitle: true,
        subtitleOverlayRows: 3,
        subtitleContentMode: 'both',
        subtitleOverlayOpacity: 0.8,
        subtitleUpcomingLyricsBlur: false,
        showHarmonySubtitle: false,
        harmonySubtitleBackground: false,
        subtitleFontInheritsLyrics: false,
        subtitleFontScale: 1.3,
        subtitleFontStyle: 'mono',
        subtitleFontWeight: 600,
        subtitleFontFamily: 'SubFont',
        subtitleFontFallbackFamilies: ['C'],
      );
      expect(FoliaSubtitleSettings.decode(s.encode()), s);
    });

    test('clamps rows, content mode, opacity and font weight', () {
      final s = FoliaSubtitleSettings.fromJson({
        'subtitleOverlayRows': 99,
        'subtitleContentMode': 'bogus',
        'subtitleOverlayOpacity': 5.0,
        'subtitleFontScale': 0.1,
        'subtitleFontStyle': 'nope',
        'subtitleFontWeight': 5000,
      });
      expect(s.subtitleOverlayRows, 3);
      expect(s.subtitleContentMode, 'translation');
      expect(s.subtitleOverlayOpacity, 1.0);
      expect(s.subtitleFontScale, 0.85);
      expect(s.subtitleFontStyle, 'sans');
      expect(s.subtitleFontWeight, 900);
    });

    test('corrupt JSON falls back to defaults', () {
      expect(
        FoliaSubtitleSettings.decode('garbage'),
        FoliaSubtitleSettings.defaults,
      );
    });

    test('copyWith can explicitly clear nullable font fields', () {
      const s = FoliaSubtitleSettings(
        subtitleFontWeight: 700,
        subtitleFontFamily: 'X',
      );
      final cleared = s.copyWith(
        subtitleFontWeight: null,
        subtitleFontFamily: null,
      );
      expect(cleared.subtitleFontWeight, isNull);
      expect(cleared.subtitleFontFamily, isNull);
    });
  });
}

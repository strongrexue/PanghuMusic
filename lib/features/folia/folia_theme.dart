import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'folia_word_colors.dart';

/// Per-song stage theme: a [background] the lyrics sit on, a
/// [primary] for the sung text, a saturated [accent] for glows
/// and highlights, and a muted [secondaryColor] for secondary text
/// (e.g. the still style's translation line). In dark mode the
/// background is dark (the cover-derived swatch darkened) and the
/// primary is white; in light mode ([resolveForBrightness]) the
/// background is the blueprint daylight base and the primary is dark
/// ink. The song's own color rides on the accent in both modes.
///
/// [name] is the blueprint theme name (baseThemes.ts): the
/// cover-derived dark theme is "Midnight Default", the daylight
/// one "Daylight Default". The sonnet outer frame's metadata text
/// (full mode only) prints it as `[ THEME ] NAME`.
@immutable
class FoliaTheme {
  const FoliaTheme({
    required this.background,
    required this.primary,
    required this.accent,
    this.name = 'Midnight Default',
    this.wordColors = const <FoliaWordColor>[],
    this.secondaryColor = const Color(0xFF71717a),
  });

  /// Blueprint daylight base (stone-100): Folia's
  /// `DAYLIGHT_THEME.backgroundColor`
  /// (src/services/baseThemes.ts), used when the app is light.
  static const Color daylightBackground = Color(0xFFF5F5F4);

  /// Blueprint daylight ink (stone-900): Folia's
  /// `DAYLIGHT_THEME.primaryColor` (src/services/baseThemes.ts),
  /// the lyric text color on the daylight base.
  static const Color daylightPrimary = Color(0xFF1C1917);

  /// Blueprint daylight secondary (stone-700): Folia's
  /// `DAYLIGHT_THEME.secondaryColor` (src/services/baseThemes.ts),
  /// used for secondary text such as the still translation line.
  static const Color daylightSecondary = Color(0xFF44403c);

  /// Returns this theme resolved for the app's current brightness.
  /// Dark is unchanged (cover-derived dark base, white primary —
  /// the blueprint's default dark base is #09090b, zinc-950,
  /// `DEFAULT_THEME.backgroundColor`). Light swaps the base and
  /// the lyric ink to the blueprint daylight pair above and keeps
  /// the cover-derived accent, so the geometric shapes, glows and
  /// highlights keep the song's own color on the light base.
  FoliaTheme resolveForBrightness(Brightness brightness) {
    if (brightness == Brightness.dark) return this;
    return FoliaTheme(
      background: daylightBackground,
      primary: daylightPrimary,
      accent: accent,
      name: 'Daylight Default',
      wordColors: wordColors,
      secondaryColor: daylightSecondary,
    );
  }

  /// Returns a copy with the given fields replaced. Used to attach the
  /// local semantic word-colour lexicon when no per-song AI theme exists.
  FoliaTheme copyWith({
    Color? background,
    Color? primary,
    Color? accent,
    String? name,
    List<FoliaWordColor>? wordColors,
    Color? secondaryColor,
  }) =>
      FoliaTheme(
        background: background ?? this.background,
        primary: primary ?? this.primary,
        accent: accent ?? this.accent,
        name: name ?? this.name,
        wordColors: wordColors ?? this.wordColors,
        secondaryColor: secondaryColor ?? this.secondaryColor,
      );

  static const FoliaTheme fallback = FoliaTheme(
    background: Color(0xFF0D0D12),
    primary: Colors.white,
    accent: Color(0xFFFFB547),
    secondaryColor: Color(0xFF71717a),
  );

  final Color background;
  final Color primary;
  final Color accent;
  final String name;

  /// Blueprint `Theme.wordColors`: per-song keyword coloring entries.
  /// Empty by default — there is no AI/theme data source in the app yet;
  /// callers can supply entries from a future provider.
  final List<FoliaWordColor> wordColors;

  /// Blueprint `Theme.secondaryColor` (types.ts:116): muted colour for
  /// secondary text such as the still style's translation line. The
  /// blueprint has no deterministic cover-RGBA extraction, so artwork
  /// themes approximate it from the accent — see [_deriveSecondary].
  final Color secondaryColor;

  /// Maps the few colors the native extractor returns (base + accents)
  /// onto a stage theme. The precise path is [extractFoliaTheme],
  /// which reads the full cover pixels.
  factory FoliaTheme.fromArtwork({
    required Color base,
    required List<Color> accents,
  }) {
    final accent =
        accents
            .where(
              (color) =>
                  HSLColor.fromColor(color).saturation >= 0.35,
            )
            .firstOrNull ??
        fallback.accent;
    return FoliaTheme(
      background: _darken(base, 0.22),
      primary: Colors.white,
      accent: accent,
      secondaryColor: _deriveSecondary(accent),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FoliaTheme &&
      other.background == background &&
      other.primary == primary &&
      other.accent == accent &&
      other.name == name &&
      other.secondaryColor == secondaryColor &&
      _wordColorsEqual(other.wordColors, wordColors);

  @override
  int get hashCode => Object.hash(
    background,
    primary,
    accent,
    name,
    secondaryColor,
    _wordColorsHash(wordColors),
  );
}

/// Derives a stage theme from raw cover RGBA bytes (row-major, 4 bytes
/// per pixel) — the same buffer [extractLyricInk] reads, bucketed the
/// same way (4 bits per channel). The background is the most populous
/// usable swatch darkened to lightness 0.22; the accent is the most
/// saturated mid-lightness swatch, count-weighted.
FoliaTheme extractFoliaTheme(Uint8List rgba) {
  final buckets = <int, _Bucket>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 125) continue;
    final r = rgba[i];
    final g = rgba[i + 1];
    final b = rgba[i + 2];
    final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
    final bucket = buckets.putIfAbsent(key, _Bucket.new);
    bucket.count++;
    bucket.r += r;
    bucket.g += g;
    bucket.b += b;
  }
  if (buckets.isEmpty) return FoliaTheme.fallback;
  final swatches = buckets.values.map((bucket) => bucket.swatch).toList()
    ..sort((a, b) => b.count.compareTo(a.count));
  final maxCount = swatches.first.count;

  var backgroundSwatch = swatches.firstWhere(
    (swatch) => swatch.hsl.lightness <= 0.9,
    orElse: () => swatches.first,
  );
  final backgroundCandidates = swatches.where(
    (swatch) => !swatch.extreme && swatch.count >= maxCount / 2.5,
  );
  if (backgroundCandidates.isNotEmpty) {
    backgroundSwatch = backgroundCandidates.first;
  }
  final background = _darken(backgroundSwatch.color, 0.22);

  _Swatch? accentSwatch;
  var best = -1.0;
  for (final swatch in swatches) {
    final hsl = swatch.hsl;
    if (hsl.lightness < 0.3 || hsl.lightness > 0.7) continue;
    if (hsl.saturation < 0.35) continue;
    final score = 0.6 * hsl.saturation + 0.4 * (swatch.count / maxCount);
    if (score > best) {
      best = score;
      accentSwatch = swatch;
    }
  }
  accentSwatch ??= swatches
      .where((swatch) => swatch.hsl.saturation >= 0.35)
      .fold<_Swatch?>(null, (a, b) => a == null || b.count > a.count ? b : a);
  final accent = accentSwatch == null
      ? FoliaTheme.fallback.accent
      : HSLColor.fromAHSL(
          1,
          accentSwatch.hsl.hue,
          accentSwatch.hsl.saturation.clamp(0.55, 1.0).toDouble(),
          0.6,
      ).toColor();
  return FoliaTheme(
    background: background,
    primary: Colors.white,
    accent: accent,
    secondaryColor: _deriveSecondary(accent),
  );
}

/// Thin seam over the pure extraction functions; callers hold the
/// result per track.
class FoliaThemeService {
  const FoliaThemeService();

  FoliaTheme deriveFromRgba(Uint8List rgba) => extractFoliaTheme(rgba);

  FoliaTheme deriveFromArtwork({
    required Color base,
    required List<Color> accents,
  }) => FoliaTheme.fromArtwork(base: base, accents: accents);
}

/// Blueprint has no deterministic cover→secondaryColor extraction; its
/// surface-theme fallback (wallpaperSurfaceTheme.ts:198) simply lightens
/// the accent. We approximate by pulling the accent's lightness to 0.5
/// (keeping its hue/saturation), which lands near the blueprint's muted
/// grey secondary (#71717a).
Color _deriveSecondary(Color accent) {
  final hsl = HSLColor.fromColor(accent);
  return hsl.withLightness(0.5).toColor();
}

bool _wordColorsEqual(List<FoliaWordColor> a, List<FoliaWordColor> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

int _wordColorsHash(List<FoliaWordColor> colors) =>
    Object.hashAll(colors);

Color _darken(Color color, double maxLightness) {
  final hsl = HSLColor.fromColor(color);
  if (hsl.lightness <= maxLightness) return color;
  // Clamp a touch below the bound: the 8-bit RGB round-trip can add
  // ~0.002 to the lightness, which would break the guarantee.
  return hsl.withLightness(maxLightness - 0.01).toColor();
}

class _Bucket {
  int count = 0;
  int r = 0;
  int g = 0;
  int b = 0;

  _Swatch get swatch => _Swatch(
    Color.fromARGB(
      255,
      (r / count).round(),
      (g / count).round(),
      (b / count).round(),
    ),
    count,
  );
}

class _Swatch {
  _Swatch(this.color, this.count) : hsl = HSLColor.fromColor(color);
  final Color color;
  final int count;
  final HSLColor hsl;
  bool get extreme => hsl.lightness < 0.08 || hsl.lightness > 0.9;
}

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'folia_word_colors.dart';
import 'sonnet_tuning.dart';

// ---------------------------------------------------------------------------
// Public entry point (API contract — do not change signatures).
// ---------------------------------------------------------------------------

FoliaStageStyle monetStageStyle() => FoliaStageStyle(
      id: 'monet',
      label: '莫奈',
      builder: (context, stage) => MonetStageWidget(stage: stage),
    );

class MonetStageWidget extends StatefulWidget {
  const MonetStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<MonetStageWidget> createState() => _MonetStageState();
}

// ---------------------------------------------------------------------------
// Blueprint constants (verbatim from the read-only research tree).
//   src/components/visualizer/monet/entry.tsx:37          order = 90
//   src/i18n/locales/zh-CN.ts:2439                        label = 莫奈
//   monetLyricMotion.ts:5-59 / monetRailLayout.ts:34-53 / AudioOverlay.tsx:19-30
// ---------------------------------------------------------------------------

const double kMonetRailWidthFallback = 680;
const double kMonetRailHeightFallback = 340;
const double kMonetActiveGapPx = 18;
const double kMonetInactiveGapPx = 14;
const double kMonetActiveGapRatio = 0.49;
const double kMonetInactiveGapRatio = 0.38;
const int kMonetRailMinRows = 7;
const int kMonetScrollBefore = 4;
const int kMonetScrollAfter = 4;
const double kMonetFocusCenterRatio = 0.46;
const double kMonetInactiveScaleMin = 0.68;
const double kMonetInactiveScaleMax = 0.92;
const double kMonetScrollSpringStiffness = 142;
const double kMonetScrollSpringDamping = 28;
const double kMonetScrollSpringMass = 0.82;

const int kMonetBarCount = 72;
const double kMonetSpectrumRiseRate = 3.2;
const double kMonetSpectrumFallRate = 2.0;

const double kMonetLargeScreenMin = 1536;
const double kMonetLargeScreenFull = 2200;
const double kMonetLargeScreenMaxScale = 1.16;

const double kMonetFadeMs = 900;

const List<double> kMonetChorusGlowStops = <double>[
  0.14, 0.12, 0.085, 0.05, 0.022, 0.007,
];

/// Blueprint `DEFAULT_MONET_TUNING` (types.ts:1392-1407).
@immutable
class MonetTuning {
  const MonetTuning({
    this.keywordColoringEnabled = true,
    this.showDescription = true,
    this.descriptionVisibility = 'auto',
    this.showAudioVisualization = true,
    this.audioStyle = 'bar',
    this.fontScale = 1.2,
    this.portraitSource = 'cover',
    this.portraitOffsetX = 0,
    this.portraitStyle = 'square',
    this.showPortraitDragHanger = true,
    this.portraitHangerVisibility = 'auto',
    this.mirrorLayout = false,
    this.customDescription = '',
  });

  static const MonetTuning defaults = MonetTuning();

  final bool keywordColoringEnabled;
  final bool showDescription;
  final String descriptionVisibility;
  final bool showAudioVisualization;
  final String audioStyle;
  final double fontScale;
  final String portraitSource;
  final double portraitOffsetX;
  final String portraitStyle;
  final bool showPortraitDragHanger;
  final String portraitHangerVisibility;
  final bool mirrorLayout;
  final String customDescription;

  /// Blueprint tuning.ts:17-23 — clamp fontScale to [0.7, 1.5].
  double get clampedFontScale => fontScale.clamp(0.7, 1.5).toDouble();
}

/// Blueprint default background tuning (types.ts:1328-1343), flattened into
/// the fields the painter actually consumes.
@immutable
class MonetBackgroundTuning {
  const MonetBackgroundTuning({
    this.backgroundBlurPx = 6,
    this.backgroundOverlayOpacity = 0.74,
    this.backgroundGrayscale = 0,
    this.backgroundSaturation = 1.05,
    this.backgroundWash = 0.34,
  });

  static const MonetBackgroundTuning defaults = MonetBackgroundTuning();

  final double backgroundBlurPx;
  final double backgroundOverlayOpacity;
  final double backgroundGrayscale;
  final double backgroundSaturation;
  final double backgroundWash;
}

// ---------------------------------------------------------------------------
// Pure helpers — all units in SECONDS for motion functions (blueprint parity).
// ---------------------------------------------------------------------------

double monetClampProgress(double v) => v.clamp(0.0, 1.0).toDouble();

double _smoothstep(double p) {
  final x = monetClampProgress(p);
  return x * x * (3 - 2 * x);
}

double monetLuminance(Color c) =>
    0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;

/// `resolveMonetGlow` — monetLyricMotion.ts:9-22.
double monetResolveGlow(
  double time,
  double start,
  double end,
  double lineEnd,
) {
  if (time <= start) return 0;
  final rise = math.max(0.001, end - start) * 1.18;
  final peak = start + rise;
  final tail = math.max(lineEnd, end + 1.05);
  if (time <= peak) return _smoothstep((time - start) / rise);
  final remaining =
      1 - monetClampProgress((time - peak) / math.max(0.18, tail - peak));
  return _smoothstep(remaining);
}

/// A word-timing entry in SECONDS, mirroring the blueprint's grapheme timings.
@immutable
class MonetWordTimingLite {
  const MonetWordTimingLite({required this.startTime, required this.endTime});
  final double startTime;
  final double endTime;
}

/// `resolveMonetFillWidth` — monetLyricMotion.ts:25-47.
double monetResolveFillWidth(
  double time,
  double start,
  double end,
  List<double> offsets, [
  List<MonetWordTimingLite>? timings,
]) {
  if (offsets.isEmpty) return 0;
  final width = offsets.last;
  if (time <= start) return 0;
  if (time >= end) return width;

  if (timings != null && timings.isNotEmpty && offsets.length >= 2) {
    for (var i = 0; i < timings.length && i < offsets.length - 1; i++) {
      final t = timings[i];
      final ws = math.max(start, t.startTime);
      final we = math.max(ws, t.endTime);
      if (time <= we) {
        final p = monetClampProgress((time - ws) / math.max(0.001, we - ws));
        return offsets[i] + (offsets[i + 1] - offsets[i]) * p;
      }
    }
    return width;
  }

  final idx = monetClampProgress((time - start) / math.max(0.001, end - start)) *
      (offsets.length - 1);
  final lo = idx.floor().clamp(0, offsets.length - 1);
  final hi = math.min(offsets.length - 1, lo + 1);
  return offsets[lo] + (offsets[hi] - offsets[lo]) * (idx - lo);
}

enum MonetLineStatus { active, passed, waiting }

/// `resolveRailLineStatus` — monetRailLayout.ts:121-129.
MonetLineStatus monetResolveRailLineStatus(int index, int active) {
  if (index == active) return MonetLineStatus.active;
  if (active >= 0 && index < active) return MonetLineStatus.passed;
  return MonetLineStatus.waiting;
}

/// Line tone — `resolveLineTone` (monetRailLayout.ts:77-109) and
/// `resolveMonetTone` (monetLyricMotion.ts:49-59), merged.
@immutable
class MonetTone {
  const MonetTone({
    required this.opacity,
    required this.scale,
    required this.blur,
    required this.baseAlpha,
    required this.fontWeight,
    required this.zIndex,
  });

  final double opacity;
  final double scale;
  final double blur;
  final double baseAlpha;
  final int fontWeight;
  final int zIndex;

  static const MonetTone active = MonetTone(
    opacity: 1,
    scale: 1,
    blur: 0,
    baseAlpha: 0.34,
    fontWeight: 600,
    zIndex: 4,
  );
}

MonetTone monetResolveLineTone(
  MonetLineStatus status,
  int offset,
  double inactiveScale,
) {
  if (status == MonetLineStatus.active) return MonetTone.active;
  final d = math.max(offset.abs(), 1).toDouble();
  final isWaiting = status == MonetLineStatus.waiting;
  final scale =
      (inactiveScale * math.pow(0.9, d - 1)).clamp(0.68, 0.92).toDouble();
  final opacity = isWaiting
      ? (0.72 - (d - 1) * 0.18).clamp(0.36, 0.72).toDouble()
      : (0.52 - (d - 1) * 0.12).clamp(0.28, 0.52).toDouble();
  final blur = isWaiting
      ? (d <= 1 ? 0.7 : 1.8 + (d - 2) * 0.8)
      : 1.1 + (d - 1) * 0.7;
  final baseAlpha = isWaiting ? 0.46 : 0.36;
  final zIndex = isWaiting ? 3 - (d - 1) : 2 - (d - 1);
  return MonetTone(
    opacity: opacity,
    scale: scale,
    blur: blur,
    baseAlpha: baseAlpha,
    fontWeight: 500,
    zIndex: zIndex.round(),
  );
}

/// `resolveLineGap` — monetRailLayout.ts:111-119.
double monetResolveLineGap(bool activeNeighbor, double fontPx) => activeNeighbor
    ? math.max(kMonetActiveGapPx, fontPx * kMonetActiveGapRatio)
    : math.max(kMonetInactiveGapPx, fontPx * kMonetInactiveGapRatio);

/// `resolveMonetLargeScreenScale` — monetLyricsModel.ts:181-196.
double monetResolveLargeScreenScale(double containerWidth) {
  if (containerWidth <= kMonetLargeScreenMin) return 1;
  final progress = monetClampProgress(
      (containerWidth - kMonetLargeScreenMin) /
          (kMonetLargeScreenFull - kMonetLargeScreenMin));
  return 1 + (kMonetLargeScreenMaxScale - 1) * progress;
}

/// `resolveClampFontPx` — monetLyricsModel.ts:198-201.
double monetResolveClampFontPx(
  double minRem,
  double preferredVw,
  double maxRem,
  double innerWidth,
) {
  final minPx = minRem * 16;
  final maxPx = maxRem * 16;
  return math.min(maxPx, math.max(minPx, innerWidth * preferredVw / 100));
}

/// Blueprint `smoothTowards` — AudioOverlay.tsx:223-226.
double monetSmoothTowards(
  double current,
  double target,
  double dt, {
  bool rising = false,
}) {
  final rate = rising ? kMonetSpectrumRiseRate : kMonetSpectrumFallRate;
  return current + (target - current) * (1 - math.exp(-rate * dt));
}

/// `buildSpectrumAnchors` — AudioOverlay.tsx:32-47 (11 anchors).
List<double> monetBuildSpectrumAnchors(AudioBands b) {
  double c(double v) => monetClampProgress(v);
  return <double>[
    c(b.bass * 1.08),
    c(b.bass * 0.96),
    c(b.bass * 0.74 + b.lowMid * 0.26),
    c(b.lowMid),
    c(b.lowMid * 0.58 + b.mid * 0.42),
    c(b.mid),
    c(b.mid * 0.42 + b.vocal * 0.58),
    c(b.vocal),
    c(b.vocal * 0.48 + b.treble * 0.52),
    c(b.treble),
    c(b.treble * 0.82),
  ];
}

/// `sampleSpectrumProfile` — AudioOverlay.tsx:49-67.
double monetSampleSpectrumProfile(AudioBands bands, int idx) {
  final anchors = monetBuildSpectrumAnchors(bands);
  final logIndex = math.log(1 + idx * 9) / math.ln10;
  final scaled = (logIndex * 10).clamp(0.0, 10.0);
  final lo = scaled.floor().clamp(0, 10);
  final hi = math.min(10, lo + 1);
  final interp = anchors[lo] + (anchors[hi] - anchors[lo]) * (scaled - lo);
  final contour = 0.92 +
      math.sin(idx * math.pi * 3.4 - math.pi * 0.3) * 0.08 +
      math.sin(idx * math.pi * 9.2 + math.pi * 0.2) * 0.035;
  return monetClampProgress(interp * contour);
}

/// Flutter AudioBands are 0..1; blueprint raw spectrum is Uint8/255. This
/// converts to the blueprint scale (documented alignment, ×255).
List<int> monetBandsToUint8(AudioBands b) => <int>[
      (monetClampProgress(b.bass) * 255).round(),
      (monetClampProgress(b.lowMid) * 255).round(),
      (monetClampProgress(b.mid) * 255).round(),
      (monetClampProgress(b.vocal) * 255).round(),
      (monetClampProgress(b.treble) * 255).round(),
    ];

/// `smoothTowards` beat decay pulse profile — effectTracks.ts:119,140-165.
double monetDecayPulse(
  double t, {
  double tau = 0.28,
  double freq = 2.1,
  double wobble = 0.26,
}) {
  if (t < 0) return 0;
  final envelope = math.exp(-t / tau);
  return envelope * (1 - wobble + wobble * math.cos(2 * math.pi * freq * t));
}

/// Resolved beatFx for monetBrushBloom / monetKeyGlow (entry.tsx:23-36,
/// VisualizerMonet.tsx:257-268, effectTracks.ts:33,67-68).
@immutable
class MonetBeatFx {
  const MonetBeatFx({
    required this.layerScale,
    required this.glowBrightness,
    required this.brushLevel,
    required this.keyLevel,
  });
  final double layerScale;
  final double glowBrightness;
  final double brushLevel;
  final double keyLevel;
}

MonetBeatFx monetResolveBeatFx({
  required FoliaEnvelopeSnapshot env,
  double strength = 1,
  double sinceBeatSec = 0,
}) {
  // AMBIENCE {harmony:.74,pad:.18,brightness:.08}; Flutter has no harmony
  // track, so renormalize over pad+brightness (0.26).
  final brushRaw = (env.pad * 0.18 + env.brightness * 0.08) / 0.26;
  final keyRaw = env.vocalAir * 0.55 + env.brightness * 0.45;
  final pulse = monetDecayPulse(sinceBeatSec);
  final brush = monetClampProgress(brushRaw * (0.55 + 0.45 * pulse));
  final key = monetClampProgress(keyRaw * (0.55 + 0.45 * pulse));
  final layerScale = 1 + math.min(1, brush * 2.4) * 0.17 * strength;
  final brightness = 1 + math.min(1, key * 2.5) * 0.36 * strength;
  return MonetBeatFx(
    layerScale: layerScale,
    glowBrightness: brightness,
    brushLevel: brush,
    keyLevel: key,
  );
}

// ---------------------------------------------------------------------------
// Rail entries + deterministic geometry (blueprint parity).
// ---------------------------------------------------------------------------

@immutable
class MonetRailEntry {
  const MonetRailEntry({
    required this.index,
    required this.line,
    required this.offset,
    required this.status,
  });
  final int index;
  final KaraokeLyricLine line;
  final int offset;
  final MonetLineStatus status;

  String get key => '$index-${line.startMs}-${line.text}';
}

/// `buildScrollableRailEntries` — monetRailLayout.ts:131-157 (anchor ±4).
List<MonetRailEntry> monetBuildScrollableRailEntries({
  required List<KaraokeLyricLine> lines,
  required int anchor,
  required int active,
}) {
  if (lines.isEmpty) return const <MonetRailEntry>[];
  final a = anchor.clamp(0, lines.length - 1);
  final start = math.max(0, a - kMonetScrollBefore);
  final end = math.min(lines.length, a + kMonetScrollAfter + 1);
  final out = <MonetRailEntry>[];
  for (var i = start; i < end; i++) {
    out.add(MonetRailEntry(
      index: i,
      line: lines[i],
      offset: i - a,
      status: monetResolveRailLineStatus(i, active),
    ));
  }
  return out;
}

@immutable
class MonetPositionedEntry {
  const MonetPositionedEntry({
    required this.entry,
    required this.y,
    required this.scaledHeight,
    required this.visualHeight,
    required this.lineHeight,
    required this.tone,
  });
  final MonetRailEntry entry;
  final double y;
  final double scaledHeight;
  final double visualHeight;
  final double lineHeight;
  final MonetTone tone;
}

/// `buildPositionedEntries` — monetRailLayout.ts:178-235.
/// [measureVisualHeight] is injected so tests stay deterministic (no font
/// binding needed); the widget supplies a TextPainter-based implementation.
List<MonetPositionedEntry> monetBuildPositionedEntries({
  required List<MonetRailEntry> entries,
  double railWidth = 0,
  double railHeight = 0,
  required double lyricFontPx,
  required double inactiveFontPx,
  required double Function(MonetRailEntry entry, double fontPx)
      measureVisualHeight,
}) {
  if (entries.isEmpty) return const <MonetPositionedEntry>[];
  final height = railHeight > 0 ? railHeight : kMonetRailHeightFallback;
  final inactiveScale = (inactiveFontPx /
          (lyricFontPx > 0 ? lyricFontPx : 1))
      .clamp(kMonetInactiveScaleMin, kMonetInactiveScaleMax)
      .toDouble();

  final measured = <({MonetRailEntry e, MonetTone tone, double vh, double sh})>[];
  for (final e in entries) {
    final tone = monetResolveLineTone(e.status, e.offset, inactiveScale);
    final fontPx = e.status == MonetLineStatus.active
        ? lyricFontPx
        : lyricFontPx * tone.scale;
    final vh = measureVisualHeight(e, fontPx);
    measured.add((e: e, tone: tone, vh: vh, sh: vh * tone.scale));
  }

  var anchorIdx = 0;
  for (var i = 0; i < measured.length; i++) {
    if (measured[i].e.offset == 0) {
      anchorIdx = i;
      break;
    }
  }
  anchorIdx = anchorIdx.clamp(0, measured.length - 1);

  final ys = List<double>.filled(measured.length, 0);
  final focusY = height * kMonetFocusCenterRatio;
  ys[anchorIdx] = focusY - measured[anchorIdx].sh / 2;

  for (var i = anchorIdx + 1; i < measured.length; i++) {
    final prev = measured[i - 1];
    final cur = measured[i];
    final neighborActive = prev.e.status == MonetLineStatus.active ||
        cur.e.status == MonetLineStatus.active;
    ys[i] = ys[i - 1] + prev.sh + monetResolveLineGap(neighborActive, lyricFontPx);
  }
  for (var i = anchorIdx - 1; i >= 0; i--) {
    final cur = measured[i];
    final next = measured[i + 1];
    final neighborActive = cur.e.status == MonetLineStatus.active ||
        next.e.status == MonetLineStatus.active;
    ys[i] = ys[i + 1] - cur.sh - monetResolveLineGap(neighborActive, lyricFontPx);
  }

  return List<MonetPositionedEntry>.generate(measured.length, (i) {
    final m = measured[i];
    return MonetPositionedEntry(
      entry: m.e,
      y: ys[i],
      scaledHeight: m.sh,
      visualHeight: m.vh,
      lineHeight: lyricFontPx * 1.18,
      tone: m.tone,
    );
  });
}

/// `measureMonetGraphemeOffsets` — monetLyricsModel.ts:305-317.
/// Returns cumulative x-offsets of each grapheme (code point) from the left.
List<double> monetMeasureGraphemeOffsets(
  String text,
  TextStyle style,
  TextDirection direction,
) {
  final offsets = <double>[0];
  var acc = 0.0;
  for (final rune in text.runes) {
    final painter = TextPainter(
      text: TextSpan(text: String.fromCharCode(rune), style: style),
      textDirection: direction,
    )..layout();
    acc += painter.width;
    offsets.add(acc);
  }
  return offsets;
}

/// Edge softness — `resolveMonetSweepEdgeSoftness` (monetLyricsModel.ts:320-322).
double monetResolveSweepEdgeSoftness(double fontPx) =>
    math.max(math.min(fontPx * 0.45, 16), 6);

/// `resolveMonetSweepEnd` — monetLyricsModel.ts:325-331.
double monetResolveSweepEnd(
  double filledWidth,
  double fullWidth,
  double softness,
) {
  if (fullWidth <= 0) return filledWidth;
  return filledWidth + softness * monetClampProgress(filledWidth / fullWidth);
}

// ---------------------------------------------------------------------------
// Font injection (still_stage.dart:154-187).
// ---------------------------------------------------------------------------

String _monetFontFamilyForStyle(String style) {
  switch (style) {
    case 'serif':
      return 'Noto Serif CJK SC';
    case 'mono':
      return 'monospace';
    default:
      return kPlayerFontFallback.first;
  }
}

List<String> _monetFontFamilies(
  String style,
  String? customFamily,
  List<String> extra,
) {
  final ordered = <String>[
    if (customFamily != null && customFamily.isNotEmpty) customFamily,
    _monetFontFamilyForStyle(style),
    ...kPlayerFontFallback,
    ...extra,
  ];
  final seen = <String>{};
  return ordered.where((f) => seen.add(f)).toList(growable: false);
}

FontWeight _monetFontWeight(int? weight) =>
    FontWeight(weight ?? 400);

// ---------------------------------------------------------------------------
// State + painting.
// ---------------------------------------------------------------------------

class _MonetStageState extends State<MonetStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestFrame;
  ui.Image? _coverUiImage;
  ImageStream? _coverStream;
  Object? _resolvedCoverKey;

  int _lastRawMs = -1;
  int _anchorMs = 0;
  double _lastBeatImpact = 0;
  int _lastBeatAtMs = -10000;
  final List<double> _smoothBars =
      List<double>.filled(kMonetBarCount, 0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestFrame = frame;
      if (frame.beat || frame.beatImpact > _lastBeatImpact + 0.3) {
        _lastBeatAtMs = frame.positionMs;
      }
      _lastBeatImpact = frame.beatImpact;
    });
    _resolveCover();
  }

  @override
  void didUpdateWidget(covariant MonetStageWidget old) {
    super.didUpdateWidget(old);
    if (old.stage.analysis != widget.stage.analysis) {
      _analysisSub?.cancel();
      _analysisSub = widget.stage.analysis.listen((frame) {
        _latestFrame = frame;
        if (frame.beat || frame.beatImpact > _lastBeatImpact + 0.3) {
          _lastBeatAtMs = frame.positionMs;
        }
        _lastBeatImpact = frame.beatImpact;
      });
    }
    if (old.stage.coverImage != widget.stage.coverImage) _resolveCover();
  }

  void _resolveCover() {
    final provider = widget.stage.coverImage;
    if (provider == null) {
      _coverUiImage = null;
      _resolvedCoverKey = null;
      return;
    }
    if (identical(provider, _resolvedCoverKey)) return;
    _resolvedCoverKey = provider;
    _coverStream?.removeListener(_coverListener);
    final stream = provider.resolve(ImageConfiguration.empty);
    stream.addListener(_coverListener);
    _coverStream = stream;
  }

  late final ImageStreamListener _coverListener = ImageStreamListener(_onCover);

  void _onCover(ImageInfo info, bool synchronousCall) {
    if (!mounted) return;
    setState(() => _coverUiImage = info.image);
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
    }
    return widget.stage.playingNow() ? raw : _anchorMs;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    _coverStream?.removeListener(_coverListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs();
    final frame = _latestFrame;
    final bands = frame?.bands ?? const AudioBands.zero();
    final power = frame?.power ?? 0;
    final env = widget.stage.envelopeSource?.sampleAt(
          Duration(milliseconds: nowMs),
        ) ??
        FoliaEnvelopeSnapshot.zero;

    final sinceBeat = math.max(0.0, (nowMs - _lastBeatAtMs) / 1000.0);
    final beatFx = monetResolveBeatFx(env: env, sinceBeatSec: sinceBeat);
    final brightness = widget.stage.theme.resolveForBrightness(
      Theme.of(context).brightness,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 800,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 400,
        );
        return CustomPaint(
          size: size,
          painter: _MonetPainter(
            stage: widget.stage,
            theme: brightness,
            size: size,
            nowMs: nowMs,
            bands: bands,
            power: power,
            env: env,
            beatFx: beatFx,
            cover: _coverUiImage,
            smoothBars: _smoothBars,
            tickMs: DateTime.now().millisecondsSinceEpoch,
            lyricFontScale: MonetTuning(
              fontScale: widget.stage.bGroupTunings.d('monet', 'fontScale', 1.2),
            ).clampedFontScale,
            mirrorLayout:
                widget.stage.bGroupTunings.b('monet', 'mirrorLayout', false),
            keywordColoringEnabled: widget.stage.bGroupTunings.b(
                'monet', 'keywordColoringEnabled', true),
            showDescription:
                widget.stage.bGroupTunings.b('monet', 'showDescription', true),
            customDescription: widget.stage.bGroupTunings.s(
                'monet', 'customDescription', ''),
            showAudioVisualization: widget.stage.bGroupTunings.b(
                'monet', 'showAudioVisualization', true),
            audioStyle:
                widget.stage.bGroupTunings.s('monet', 'audioStyle', 'bar'),
            portraitStyle:
                widget.stage.bGroupTunings.s('monet', 'portraitStyle', 'square'),
            backgroundOverlayOpacity: widget.stage.bGroupTunings.d(
                'monet', 'backgroundOverlayOpacity', 0.74),
          ),
        );
      },
    );
  }
}

class _MonetPainter extends CustomPainter {
  _MonetPainter({
    required this.stage,
    required this.theme,
    required this.size,
    required this.nowMs,
    required this.bands,
    required this.power,
    required this.env,
    required this.beatFx,
    required this.cover,
    required this.smoothBars,
    required this.tickMs,
    required this.lyricFontScale,
    required this.mirrorLayout,
    required this.keywordColoringEnabled,
    required this.showDescription,
    required this.customDescription,
    required this.showAudioVisualization,
    required this.audioStyle,
    required this.portraitStyle,
    required this.backgroundOverlayOpacity,
  });

  final FoliaStageContext stage;
  final FoliaTheme theme;
  final Size size;
  final int nowMs;
  final AudioBands bands;
  final double power;
  final FoliaEnvelopeSnapshot env;
  final MonetBeatFx beatFx;
  final ui.Image? cover;
  final List<double> smoothBars;
  final int tickMs;
  final double lyricFontScale;
  final bool mirrorLayout;
  final bool keywordColoringEnabled;
  final bool showDescription;
  final String customDescription;
  final bool showAudioVisualization;
  final String audioStyle;
  final String portraitStyle;
  final double backgroundOverlayOpacity;

  late final FoliaLyricsFontSettings _font = stage.lyricsFont;
  late final FoliaSubtitleSettings _sub = stage.subtitleSettings;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final innerWidth = math.min(w, 1280.0);
    final large = monetResolveLargeScreenScale(w);
    final fs = lyricFontScale * _font.fontScale;
    final lyricFontPx = monetResolveClampFontPx(1.34, 2.75, 2.28, innerWidth) *
        fs *
        large;
    final inactiveFontPx =
        monetResolveClampFontPx(1.08, 2, 1.48, innerWidth) * fs * large;
    final translationFontPx =
        monetResolveClampFontPx(0.94, 1.28, 1.14, innerWidth) *
            fs *
            (_sub.subtitleFontInheritsLyrics ? _sub.subtitleFontScale : 1) *
            large;

    final families = _monetFontFamilies(
      'sans',
      _font.customFontFamily,
      _font.fallbackFamilies,
    );
    final fontFamily = families.first;

    _drawBackground(canvas, size);
    _drawFloatingDecor(canvas, size);

    final rowMax = 1520.0 * large;
    final rowWidth = math.min(w, rowMax);
    final rowLeft = (w - rowWidth) / 2;
    final textFrac = 0.58;
    final textX =
        mirrorLayout ? rowLeft + rowWidth * (1 - textFrac) : rowLeft;
    final textW = rowWidth * textFrac;
    final portraitW = math.min(rowWidth * 0.32, 430 * large);

    // Song info column.
    _drawSongInfo(canvas, textX, h * 0.10, textW, fontFamily, large);

    // Lyrics rail.
    final lyrics = stage.lyrics;
    final active = lyrics.activeIndex(Duration(milliseconds: nowMs));
    final anchor = active < 0 ? 0 : active;
    final entries = monetBuildScrollableRailEntries(
      lines: lyrics.lines,
      anchor: anchor,
      active: active,
    );
    final railTop = h * 0.20;
    final railH = h * 0.62;
    final positioned = monetBuildPositionedEntries(
      entries: entries,
      railWidth: textW,
      railHeight: railH,
      lyricFontPx: lyricFontPx,
      inactiveFontPx: inactiveFontPx,
      measureVisualHeight: (entry, fontPx) =>
          _measureVisualHeight(entry, fontPx, translationFontPx, fontFamily),
    );

    canvas.save();
    canvas.translate(textX, railTop);
    canvas.scale(beatFx.layerScale, beatFx.layerScale);
    for (final p in positioned) {
      _drawRailLine(
        canvas,
        p,
        lyricFontPx,
        translationFontPx,
        fontFamily,
        nowMs / 1000,
      );
    }
    canvas.restore();

    // Portrait column.
    final portraitX = mirrorLayout
        ? rowLeft
        : rowLeft + rowWidth - portraitW;
    _drawPortrait(canvas, portraitX, h * 0.12, portraitW, h * 0.72);

    // Description capsule.
    if (showDescription) {
      _drawDescription(canvas, textX, h * 0.90, textW, fontFamily, large);
    }

    // Spectrum overlay.
    if (showAudioVisualization && audioStyle == 'bar') {
      _drawSpectrum(canvas, size);
    }

    // Beat glow brightness approximation via a translucent wash.
    if (beatFx.glowBrightness > 1.001) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = theme.accent.withValues(
              alpha: math.min(0.12, (beatFx.glowBrightness - 1) * 0.3))
          ..blendMode = BlendMode.screen,
      );
    }
  }

  TextStyle _style(double fontPx, List<String> families,
          {FontWeight? weight, Color? color, double? height}) =>
      TextStyle(
        fontFamily: families.first,
        fontFamilyFallback: families.skip(1).toList(),
        fontSize: fontPx,
        fontWeight: weight ?? FontWeight.w400,
        color: color,
        height: height,
        leadingDistribution: TextLeadingDistribution.even,
      );

  double _measureVisualHeight(
    MonetRailEntry entry,
    double fontPx,
    double translationFontPx,
    String family,
  ) {
    final lineHeight = fontPx * 1.18;
    final families = _monetFontFamilies(
        'sans', _font.customFontFamily, _font.fallbackFamilies);
    final text = entry.line.text.isEmpty ? ' ' : entry.line.text;
    final tp = TextPainter(
      text: TextSpan(text: text, style: _style(fontPx, families)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 2000);
    final lines = math.max(1, (tp.height / lineHeight).round());
    final paddingTop = math.max(fontPx * 0.16, 8);
    final paddingBottom = math.max(fontPx * 0.34, 14);
    final translation = (entry.status == MonetLineStatus.active &&
            entry.line.translation != null &&
            entry.line.translation!.isNotEmpty)
        ? translationFontPx * 1.25 + 6
        : 0.0;
    return lines * lineHeight + paddingTop + paddingBottom + translation;
  }

  void _drawBackground(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = theme.background);
    if (cover != null) {
      final src = Rect.fromLTWH(
          0, 0, cover!.width.toDouble(), cover!.height.toDouble());
      final scale = math.max(w / cover!.width, h / cover!.height);
      final cw = cover!.width * scale;
      final ch = cover!.height * scale;
      final dst = Rect.fromLTWH((w - cw) / 2, (h - ch) / 2, cw, ch);
      canvas.save();
      canvas.clipRect(Offset.zero & size);
      canvas.drawImageRect(
          cover!, src, dst, Paint()..filterQuality = FilterQuality.medium);
      canvas.restore();
    }
    final overlay = backgroundOverlayOpacity;
    final grad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        theme.accent.withValues(alpha: 0.08 + overlay * 0.62),
        theme.background.withValues(alpha: 0.16 + overlay * 0.58),
        theme.primary.withValues(alpha: 0.06 + overlay * 0.36),
      ],
      stops: const [0, 0.44, 1],
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = grad.createShader(Offset.zero & size));
    // right veil
    canvas.drawRect(
      Rect.fromLTWH(w * 0.45, 0, w * 0.55, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            theme.background.withValues(alpha: 0),
            theme.background.withValues(alpha: 0.18 + overlay * 0.38),
          ],
        ).createShader(Rect.fromLTWH(w * 0.45, 0, w * 0.55, h)),
    );
    // 18 thin vertical streaks (monetBackgroundPaint.ts).
    for (var i = 0; i < 18; i++) {
      final x = (i * 127) % w;
      final y = ((i * 211) % h.toInt()).toDouble() - 40;
      canvas.drawRect(
        Rect.fromLTWH(x, y, 1, h * 0.28),
        Paint()..color = theme.background.withValues(alpha: 0.1 + overlay * 0.08),
      );
    }
  }

  void _drawFloatingDecor(Canvas canvas, Size size) {
    // Flutter FoliaTheme has no `lyricsIcons`, so the blueprint's particle
    // layer (MonetFloatingDecor.tsx) has no source and is intentionally omitted.
  }

  void _drawSongInfo(Canvas canvas, double x, double y, double w,
      String family, double large) {
    final lines = stage.lyrics.lines;
    if (lines.isEmpty) return;
    final title = lines.first.text;
    final primary = theme.primary;
    final secondary = theme.secondaryColor;
    final artistStyle = _style(
        math.max(16, 18 * large), _monetFontFamilies('sans', null, const []),
        weight: FontWeight.w400,
        color: primary.withValues(alpha: 0.96));
    final artistPainter = TextPainter(
      text: TextSpan(text: 'FOLIA', style: artistStyle),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w);
    artistPainter.paint(canvas, Offset(x, y));

    final titleStyle = TextStyle(
      fontFamily: family,
      fontSize: math.max(22, 28 * large),
      fontWeight: FontWeight.w700,
      color: primary,
      height: 1.06,
      shadows: const [Shadow(offset: Offset(0, 14), blurRadius: 36)],
    );
    final tp = TextPainter(
      text: TextSpan(text: title, style: titleStyle),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: w);
    tp.paint(canvas, Offset(x, y + artistStyle.fontSize! + 18));
    final albumStyle = _style(
        13, _monetFontFamilies('sans', null, const []),
        color: secondary.withValues(alpha: 0.84));
    final albumPainter = TextPainter(
      text: TextSpan(text: stage.songId, style: albumStyle),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w);
    albumPainter.paint(
        canvas, Offset(x, y + artistStyle.fontSize! + 32 + tp.height));
  }

  void _drawRailLine(
    Canvas canvas,
    MonetPositionedEntry p,
    double lyricFontPx,
    double translationFontPx,
    String family,
    double timeSec,
  ) {
    final line = p.entry.line;
    final tone = p.tone;
    if (tone.opacity <= 0.01) return;
    final status = p.entry.status;
    final fontPx = status == MonetLineStatus.active
        ? lyricFontPx
        : lyricFontPx * tone.scale;
    final families = _monetFontFamilies(
        'sans', _font.customFontFamily, _font.fallbackFamilies);
    final text = line.text.isEmpty ? ' ' : line.text;

    final start = line.startMs / 1000;
    final end = line.endMs / 1000;
    final lineEnd = end;

    // Base (dim) text.
    final baseColor = theme.primary.withValues(
        alpha: tone.baseAlpha * tone.opacity * _font.lyricsOpacity);
    final baseStyle = _style(fontPx, families,
        weight: _monetFontWeight(tone.fontWeight), color: baseColor,
        height: 1.18);
    final base = TextPainter(
      text: TextSpan(text: text, style: baseStyle),
      textDirection: TextDirection.ltr,
      maxLines: status == MonetLineStatus.active ? 14 : 2,
      ellipsis: '…',
    )..layout(maxWidth: 900);
    final lineY = p.y + math.max(fontPx * 0.16, 8);

    // Glow layer (blur/wash approximated with MaskFilter).
    final glow = monetResolveGlow(timeSec, start, end, lineEnd);
    if (glow > 0.01) {
      final haloColor = theme.accent.withValues(
          alpha: glow * 0.55 * tone.opacity * _font.lyricsOpacity);
      final haloStyle = baseStyle.copyWith(
          color: haloColor,
          shadows: [
            Shadow(
                color: haloColor,
                blurRadius: fontPx * 0.65,
                offset: Offset.zero)
          ]);
      final halo = TextPainter(
        text: TextSpan(text: text, style: haloStyle),
        textDirection: TextDirection.ltr,
        maxLines: status == MonetLineStatus.active ? 14 : 2,
        ellipsis: '…',
      )..layout(maxWidth: 900);
      halo.paint(canvas, Offset(0, lineY));
    }

    base.paint(canvas, Offset(0, lineY));

    // Sweep fill (bright, word-colored) masked by a gradient.
    final filled = monetResolveFillWidth(timeSec, start, end,
        monetMeasureGraphemeOffsets(text, baseStyle, TextDirection.ltr));
    if (filled > 0.5) {
      final brightColor = keywordColoringEnabled
          ? resolveFoliaWordColor(
              text.trim(),
              theme.wordColors,
              theme.primary,
              mode: FoliaCjkMatchMode.exact,
            )
          : theme.primary;
      final bright = Color.lerp(brightColor, theme.accent,
          status == MonetLineStatus.active ? 0 : 0.12)!;
      final brightStyle = baseStyle.copyWith(
          color: bright.withValues(alpha: tone.opacity * _font.lyricsOpacity));
      final tp = TextPainter(
        text: TextSpan(text: text, style: brightStyle),
        textDirection: TextDirection.ltr,
        maxLines: status == MonetLineStatus.active ? 14 : 2,
        ellipsis: '…',
      )..layout(maxWidth: 900);

      final fullWidth = math.min(tp.width, 900.0);
      final softness = monetResolveSweepEdgeSoftness(fontPx);
      final sweepEnd = monetResolveSweepEnd(filled, fullWidth, softness);
      final rect = Rect.fromLTWH(0, lineY - softness,
          math.min(fullWidth + softness, 900), base.height + softness * 2);
      canvas.saveLayer(rect, Paint());
      tp.paint(canvas, Offset(0, lineY));
      final solidEnd = math.max(sweepEnd - softness, 0);
      final featherStart = math.max(sweepEnd - softness * 0.55, 0);
      final featherEnd = math.max(sweepEnd, 0);
      final sweepGrad = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF000000),
          const Color(0xFF000000),
          const Color(0xEB000000),
          const Color(0x00000000),
        ],
        stops: [
          0,
          solidEnd / math.max(1, sweepEnd),
          featherStart / math.max(1, sweepEnd),
          featherEnd / math.max(1, sweepEnd),
        ],
      ).createShader(Rect.fromLTWH(0, 0, math.max(sweepEnd, 1), 1));
      canvas.drawRect(
        Rect.fromLTWH(0, rect.top, math.min(sweepEnd + softness, 900),
            rect.height),
        Paint()..shader = sweepGrad..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
    }

    // Translation (active only), matching subtitle track fade.
    if (status == MonetLineStatus.active &&
        line.translation != null &&
        line.translation!.isNotEmpty) {
      final transStyle = _style(translationFontPx,
          _monetFontFamilies('sans', null, const []),
          color: theme.secondaryColor.withValues(
              alpha: 0.68 * tone.opacity * _sub.subtitleOverlayOpacity));
      final transTp = TextPainter(
        text: TextSpan(text: line.translation, style: transStyle),
        textDirection: TextDirection.ltr,
        maxLines: _sub.subtitleOverlayRows,
        ellipsis: '…',
      )..layout(maxWidth: 900);
      transTp.paint(canvas, Offset(0, lineY + base.height + 4));
    }
  }

  void _drawPortrait(Canvas canvas, double x, double y, double w, double h) {
    if (cover == null) return;
    final square = portraitStyle == 'square';
    final rect = square
        ? Rect.fromLTWH(x, y, w, w)
        : Rect.fromLTWH(x, y, w, h);
    final scale = math.max(rect.width / cover!.width, rect.height / cover!.height);
    final crop = Rect.fromCenter(
        center: Offset(cover!.width / 2, cover!.height / 2),
        width: math.min(cover!.width.toDouble(), rect.width / scale),
        height: math.min(cover!.height.toDouble(), rect.height / scale));
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(32)));
    canvas.drawImageRect(cover!, crop,
        Rect.fromLTWH(rect.left, rect.top, rect.width, rect.height),
        Paint()..filterQuality = FilterQuality.medium);
    canvas.restore();
  }

  void _drawDescription(
      Canvas canvas, double x, double y, double w, String family, double large) {
    final desc = customDescription.isNotEmpty
        ? customDescription
        : '歌曲描述';
    final style = _style(13 * large, _monetFontFamilies('sans', null, const []),
        color: theme.primary.withValues(alpha: 0.9));
    final tp = TextPainter(
        text: TextSpan(text: '●  $desc', style: style),
        textDirection: TextDirection.ltr)
      ..layout(maxWidth: w);
    final pill = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, math.min(tp.width + 32, w), tp.height + 20),
        const Radius.circular(999));
    canvas.drawRRect(
        pill,
        Paint()
          ..color = theme.background.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill);
    canvas.drawRRect(
        pill,
        Paint()
          ..color = theme.primary.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
    tp.paint(canvas, Offset(x + 16, y + 10));
  }

  void _drawSpectrum(Canvas canvas, Size size) {
    final w = math.min(450.0, size.width * 0.55);
    final h = 40.0;
    final baseX = (size.width - w) / 2;
    final baseY = size.height - h - 8;
    final energy = math.max(0.08, monetClampProgress(power / 255));
    final gap = w / kMonetBarCount;
    final dt = 0.016;
    for (var i = 0; i < kMonetBarCount; i++) {
      final band = monetSampleSpectrumProfile(bands, i);
      final target = monetClampProgress(band);
      smoothBars[i] = monetSmoothTowards(
        smoothBars[i], target, dt,
        rising: target > smoothBars[i]);
      final envelope = math.sin(i * math.pi / (kMonetBarCount - 1));
      final wave = math.sin(i * 0.24 + tickMs * 0.004) * 0.08 +
          math.sin(i * 0.68 + tickMs * 0.0028) * 0.05;
      final pulse = (math.sin(i * 0.45 + tickMs * 0.006) * 0.5 + 0.5);
      final amplitude = energy * 0.04 + smoothBars[i] * 0.95 + wave * 0.04;
      final barH = h * math.max(0, (amplitude + pulse * 0.02) * envelope);
      canvas.drawRect(
        Rect.fromLTWH(baseX + i * gap + gap * 0.14,
            baseY + h - barH, math.max(1.35, gap * 0.34), barH),
        Paint()..color = theme.primary.withValues(alpha: 0.92),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonetPainter old) =>
      old.nowMs != nowMs ||
      old.tickMs != tickMs ||
      old.cover != cover ||
      old.bands != bands ||
      old.power != power ||
      old.lyricFontScale != lyricFontScale ||
      old.mirrorLayout != mirrorLayout ||
      old.keywordColoringEnabled != keywordColoringEnabled ||
      old.showDescription != showDescription ||
      old.customDescription != customDescription ||
      old.showAudioVisualization != showAudioVisualization ||
      old.audioStyle != audioStyle ||
      old.portraitStyle != portraitStyle ||
      old.backgroundOverlayOpacity != backgroundOverlayOpacity;
}

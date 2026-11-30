import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_semantic_colors.dart';
import 'folia_stage_registry.dart';
import 'folia_word_colors.dart';

// 花火 (hanabi) —ported from the read-only Folia blueprint
//   src/components/visualizer/hanabi/entry.tsx            (order 26, label 花火)
//   src/components/visualizer/hanabi/timeline.ts          (rise/spin/camera f(t))
//   src/components/visualizer/hanabi/mg/burstPlan.ts      (closed-form particles)
//   src/components/visualizer/hanabi/hanabiBeatFx.ts      (beat pulse scale/rotation)
//   src/components/visualizer/hanabi/hanabiSky.ts         (4-stop night sky)
//   src/i18n/locales/zh-CN.ts:2450                        (花火)
// Report: _analysis/probe_b_hanabi.md (95 lines, file:line evidence).
// Pure Dart + CustomPainter this round; no shader assets, no shared files,
// no audio-energy-driven blur radius (A-group re-raster lesson).

// ---------------------------------------------------------------------------
// Blueprint timeline.ts constants (:61-83) — pure f(t)
// ---------------------------------------------------------------------------

const double hanabiRiseBefore = 0.6;
const double hanabiRiseAfter = 0.6;
const double hanabiLaunchDuration = 0.45;
const double hanabiEnterLead = 0.4;
const double hanabiDriftPerSecond = 0.03;
const double hanabiDriftMax = 0.15;
const int hanabiSwingSharpness = 4;
const double hanabiSpinCruise = 0.2;
const double hanabiSpinCruiseTotal = 0.85;
const double hanabiSpinSwingMin = 0.6;
const double hanabiSpinSwingRange = 0.8;
const double hanabiSpinFlip = 0.2;

// ---------------------------------------------------------------------------
// Blueprint mg/burstPlan.ts constants (:80-81)
// ---------------------------------------------------------------------------

const double hanabiGolden = 0.6180339887498949;
const double hanabiGoldenAngle = 2.399963229728653;
const int hanabiMaxParticlesPerShot = 750;

/// Exit-tail window for the 退场 state (report §2 animations: 7 exit poses).
const double hanabiExitTailMs = 350;

double _hanabiClamp(double value, double min, double max) =>
    value < min ? min : value > max ? max : value;

// ---------------------------------------------------------------------------
// Pure timeline math (blueprint timeline.ts:95-124)
// ---------------------------------------------------------------------------

/// Blueprint `easeSeptic(t) = t⁴(35 + t(−84 + t(70 − 20t)))` (timeline.ts:95-98).
/// The degree-7 smootherstep: easeSeptic(0)=0, easeSeptic(1)=1, symmetric.
double hanabiEaseSeptic(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final t2 = v * v;
  final t4 = t2 * t2;
  return t4 * (35 + v * (-84 + v * (70 - 20 * v)));
}

/// Antiderivative of easeSeptic = 7t⁵ − 14t⁶ + 10t⁷ − (5/2)t⁸; normalized
/// by ×2 so it maps 0→1 (blueprint `easeSepticIntegral`, timeline.ts:107-124).
double hanabiEaseSepticIntegral(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final t2 = v * v;
  final t3 = t2 * v;
  final t5 = t3 * t2;
  final t6 = t5 * v;
  final t7 = t6 * v;
  final t8 = t7 * v;
  return 2 * (7 * t5 - 14 * t6 + 10 * t7 - 2.5 * t8);
}

/// Blueprint `easeSwing` (timeline.ts:107-124): normalized antiderivative of
/// the rounded dome (1−u²)⁴ over u∈[−1,1]; an S-curve used to fling angles at
/// shot boundaries. F(1) = 128/315.
double hanabiEaseSwing(double t) {
  final v = _hanabiClamp(t, 0, 1);
  final u = 2 * v - 1;
  final u2 = u * u;
  final u3 = u2 * u;
  final u5 = u3 * u2;
  final u7 = u5 * u2;
  final u9 = u7 * u2;
  const f1 = 128 / 315; // F(1) = 1 − 4/3 + 6/5 − 4/7 + 1/9
  final f = u - (4 / 3) * u3 + (6 / 5) * u5 - (4 / 7) * u7 + (1 / 9) * u9;
  return _hanabiClamp((f + f1) / (2 * f1), 0, 1);
}

/// Camera rise (report §3 `rise(t)`, timeline.ts:252-274): smootherstep over
/// the rise-in window; continuous at both ends.
double hanabiRise(double t) =>
    hanabiEaseSeptic(_hanabiClamp(t / hanabiRiseBefore, 0, 1));

/// Horizontal drift (timeline.ts:61-83): DRIFT_PER_SECOND capped at MAX.
double hanabiDrift(double t) =>
    math.min(hanabiDriftMax, math.max(0, t) * hanabiDriftPerSecond);

/// Camera push-in f(t) (report §3 `camera(t)`): gentle zoom over the launch.
double hanabiCameraScale(double t) =>
    1 + 0.06 * hanabiEaseSeptic(_hanabiClamp(t / hanabiLaunchDuration, 0, 1));

// ---------------------------------------------------------------------------
// Spin plan (blueprint timeline.ts:132-153,252-274)
// ---------------------------------------------------------------------------

@immutable
class HanabiSpinPlan {
  const HanabiSpinPlan({
    required this.baseAngle,
    required this.swingAngle,
    required this.cruiseRate,
    required this.flip,
    required this.duration,
  });

  final double baseAngle;
  final double swingAngle;
  final double cruiseRate;
  final double flip;
  final double duration;
}

/// `planSpin` (timeline.ts:132-153): deterministic per-shot angle编排.
HanabiSpinPlan hanabiPlanSpin({
  required double duration,
  required int seed,
  double spin = 1.0,
}) {
  final d = duration > 0 ? duration : 0.001;
  final r0 = hanabiSeededUnit(seed, 11);
  final r1 = hanabiSeededUnit(seed, 12);
  final r2 = hanabiSeededUnit(seed, 13);
  return HanabiSpinPlan(
    baseAngle: r0 * 360,
    swingAngle: (hanabiSpinSwingMin + r1 * hanabiSpinSwingRange) * 20 * spin,
    cruiseRate: hanabiSpinCruise * spin * 30,
    flip: r2 < hanabiSpinFlip ? -1.0 : 1.0,
    duration: d,
  );
}

/// World angle at time t (report §3 `spin(t)`, timeline.ts:252-274): slow
/// secular turn via easeSepticIntegral, boundary flings via easeSwing.
double hanabiSpinAt(HanabiSpinPlan plan, double t) {
  final d = plan.duration;
  final tt = _hanabiClamp(t, 0, d);
  final cruiseWindow = d * hanabiSpinCruiseTotal;
  final cruiseP = cruiseWindow > 0 ? _hanabiClamp(tt / cruiseWindow, 0, 1) : 1.0;
  final cruise = plan.cruiseRate * hanabiEaseSepticIntegral(cruiseP) * cruiseWindow.toDouble();
  final inSwing = hanabiEaseSwing(_hanabiClamp(tt / hanabiRiseBefore, 0, 1));
  final outStart = d - hanabiRiseAfter;
  final outSwing = 1 -
      hanabiEaseSwing(
        hanabiRiseAfter > 0
            ? _hanabiClamp((tt - outStart) / hanabiRiseAfter, 0, 1)
            : 1,
      );
  final swing = plan.swingAngle * inSwing * outSwing;
  return plan.baseAngle + plan.flip * (cruise + swing);
}

// ---------------------------------------------------------------------------
// Deterministic seeding (report §3: 用 FNV-1a，不用 Random())
// ---------------------------------------------------------------------------

/// FNV-1a 32-bit hash — stable across runs/platforms (no `Random()`).
int hanabiFnv1a(String text, [int seed = 0x811c9dc5]) {
  var h = seed & 0xFFFFFFFF;
  for (final unit in text.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h & 0xFFFFFFFF;
}

/// Deterministic hash → [0,1), used in place of the blueprint's seeded PRNG.
double hanabiSeededUnit(int seed, int index) {
  var h = (seed ^ (index * 0x9E3779B1)) & 0xFFFFFFFF;
  h ^= h >> 16;
  h = (h * 0x7feb352d) & 0xFFFFFFFF;
  h ^= h >> 15;
  h = (h * 0x846ca68b) & 0xFFFFFFFF;
  h ^= h >> 16;
  return (h & 0xFFFFFFFF) / 4294967296.0;
}

// ---------------------------------------------------------------------------
// Closed-form particles (blueprint mg/burstPlan.ts:8,49-50,80-81,92)
// p(τ) = p0 + v0(1−e^{−kτ})/k + vt(τ − (1−e^{−kτ})/k)
// ---------------------------------------------------------------------------

Offset hanabiParticlePosition(
  double tau,
  Offset p0,
  Offset v0,
  Offset vt,
  double k,
) {
  if (tau <= 0) return p0;
  if (k <= 1e-6) {
    // No drag: ballistic limit p0 + v0·τ + vt·τ²/2.
    return Offset(
      p0.dx + v0.dx * tau + 0.5 * vt.dx * tau * tau,
      p0.dy + v0.dy * tau + 0.5 * vt.dy * tau * tau,
    );
  }
  final decay = (1 - math.exp(-k * tau)) / k;
  final tail = tau - decay;
  return Offset(
    p0.dx + v0.dx * decay + vt.dx * tail,
    p0.dy + v0.dy * decay + vt.dy * tail,
  );
}

@immutable
class HanabiParticle {
  const HanabiParticle({
    required this.seed,
    required this.rank,
    required this.birth,
    required this.life,
    required this.origin,
    required this.velocity,
    required this.drift,
    required this.color,
    required this.radius,
    required this.asStar,
  });

  final int seed;
  final int rank;
  final double birth;
  final double life;
  final Offset origin;
  final Offset velocity;
  final Offset drift;
  final Color color;
  final double radius;
  final bool asStar;

  Offset positionAt(double tau, double drag) => hanabiParticlePosition(
        tau,
        origin,
        velocity,
        drift,
        drag,
      );
}

/// `planBurst` (burstPlan.ts:92): low-discrepancy radial/directional sampling
/// with GOLDEN / GOLDEN_ANGLE; `rank` thins by sprite-pool cap (≤750).
List<HanabiParticle> hanabiBuildBurst({
  required int seed,
  required int count,
  required Offset center,
  required Color color,
  double birth = 0,
  double life = 1.8,
  double speed = 140,
  double drag = 1.6,
}) {
  final n = count.clamp(0, hanabiMaxParticlesPerShot);
  final phase = hanabiSeededUnit(seed, 0) * math.pi * 2;
  final particles = <HanabiParticle>[];
  for (var i = 0; i < n; i++) {
    // rank-thinning is implicit: a shot never exceeds the 750 cap.
    final u = ((i + 1) * hanabiGolden) % 1.0;
    final angle = i * hanabiGoldenAngle + phase;
    final spd = speed * (0.35 + 0.65 * math.sqrt(u));
    final drift = Offset(
      (hanabiSeededUnit(seed, i + 2000) - 0.5) * 18,
      18 + hanabiSeededUnit(seed, i + 3000) * 22,
    );
    particles.add(
      HanabiParticle(
        seed: seed,
        rank: i,
        birth: birth,
        life: life,
        origin: center,
        velocity: Offset(math.cos(angle) * spd, math.sin(angle) * spd),
        drift: drift,
        color: color,
        radius: 1.6 + 2.4 * hanabiSeededUnit(seed, i + 4000),
        asStar: i % 5 == 0,
      ),
    );
  }
  return particles;
}

// ---------------------------------------------------------------------------
// Word three-state poses (report §2 catalog.ts / animations.ts:66-71)
// ---------------------------------------------------------------------------

enum HanabiWordPhase { waiting, enter, sing, exit }

HanabiWordPhase hanabiWordPhase(
  double nowMs,
  double startMs,
  double endMs,
) {
  final enterStart = startMs - hanabiEnterLead * 1000;
  if (nowMs < enterStart) return HanabiWordPhase.waiting;
  if (nowMs < startMs) return HanabiWordPhase.enter;
  if (nowMs <= endMs) return HanabiWordPhase.sing;
  return HanabiWordPhase.exit;
}

double hanabiWordPhaseProgress(
  HanabiWordPhase phase,
  double nowMs,
  double startMs,
  double endMs,
) {
  switch (phase) {
    case HanabiWordPhase.waiting:
      return 0;
    case HanabiWordPhase.enter:
      final span = hanabiEnterLead * 1000;
      return _hanabiClamp((nowMs - (startMs - span)) / span, 0, 1);
    case HanabiWordPhase.sing:
      return _hanabiClamp((nowMs - startMs) / math.max(1, endMs - startMs), 0, 1);
    case HanabiWordPhase.exit:
      return _hanabiClamp((nowMs - endMs) / hanabiExitTailMs, 0, 1);
  }
}

// ---------------------------------------------------------------------------
// Beat pulse (blueprint hanabiBeatFx.ts:95-98)
// ---------------------------------------------------------------------------

@immutable
class HanabiBeatPulse {
  const HanabiBeatPulse({required this.scale, required this.rotation});

  final double scale;
  final double rotation;
}

HanabiBeatPulse hanabiBeatPulse(
  double beatImpact,
  double downbeatImpact, {
  double kickDeg = 6,
  double sign = 1,
}) {
  final k = _hanabiClamp(beatImpact, 0, 1);
  final d = _hanabiClamp(downbeatImpact, 0, 1);
  // scale = 1 + 0.035k + 0.045d; rotation = kickDeg·π/180·k·sign
  return HanabiBeatPulse(
    scale: 1 + 0.035 * k + 0.045 * d,
    rotation: kickDeg * math.pi / 180 * k * sign,
  );
}

// ---------------------------------------------------------------------------
// 12 word color blocks (report §2 catalog.ts:844-854)
// ---------------------------------------------------------------------------

enum HanabiBlockStyle {
  none,
  tile,
  band,
  slant,
  doubleBlock,
  pill,
  split,
  ticket,
  marker,
  outline,
  glow,
  blossom,
}

HanabiBlockStyle hanabiBlockStyleFor(int index) =>
    HanabiBlockStyle.values[index % HanabiBlockStyle.values.length];

// ---------------------------------------------------------------------------
// Night sky + chorus weight (report §2 hanabiSky.ts:38-60, §3 bloom:44-65)
// ---------------------------------------------------------------------------

/// 4-stop vertical gradient: deep indigo → violet → peach-purple festival
/// glow; hue pulled 30% toward the theme accent (hanabiSky.ts:38-48,50-60).
List<Color> hanabiSkyColors(Color accent) {
  const base = <Color>[
    Color(0xFF0B0A2A), // upper deep indigo
    Color(0xFF2A1B5E), // indigo-violet
    Color(0xFF6B3A8C), // violet
    Color(0xFFE39BA8), // peach-purple festival light
  ];
  return base.map((c) => Color.lerp(c, accent, 0.30)!).toList(growable: false);
}

/// Chorus weight approximated from the shared envelope tracks (report §7).
double hanabiChorusWeight(FoliaEnvelopeSnapshot snapshot) =>
    _hanabiClamp(snapshot.energy * 0.6 + snapshot.vocals * 0.4, 0, 1);

// ---------------------------------------------------------------------------
// Style entry (API contract for the host registration)
// ---------------------------------------------------------------------------

FoliaStageStyle hanabiStageStyle() => FoliaStageStyle(
      id: 'hanabi',
      label: '花火',
      builder: (context, stage) => HanabiStageWidget(stage: stage),
    );

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class HanabiStageWidget extends StatefulWidget {
  const HanabiStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<HanabiStageWidget> createState() => _HanabiStageWidgetState();
}

class _HanabiStageWidgetState extends State<HanabiStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestFrame;
  int _anchorMs = 0;
  int _lastRawMs = -1;

  /// Sprite-pool cache: burst template per shot seed (blueprint 精灵池).
  final Map<int, List<HanabiParticle>> _burstCache = {};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestFrame = frame;
    });
  }

  @override
  void didUpdateWidget(covariant HanabiStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.lyrics != widget.stage.lyrics ||
        oldWidget.stage.songId != widget.stage.songId ||
        oldWidget.stage.bGroupTunings != widget.stage.bGroupTunings) {
      _burstCache.clear();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    super.dispose();
  }

  int _effectiveNowMs() {
    final raw = widget.stage.positionNow().inMilliseconds;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      _anchorMs = raw;
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return raw;
  }

  List<HanabiParticle> _burstFor(
    int seed,
    Offset center,
    Color color, {
    int count = 96,
  }) {
    final cached = _burstCache[seed];
    if (cached != null) return cached;
    final built = hanabiBuildBurst(
      seed: seed,
      count: count,
      center: center,
      color: color,
      birth: 0,
    );
    _burstCache[seed] = built;
    return built;
  }

  @override
  Widget build(BuildContext context) {
    final nowMs = _effectiveNowMs().toDouble();
    final size = MediaQuery.sizeOf(context);
    final w = math.max(size.width, 1).toDouble();
    final h = math.max(size.height, 1).toDouble();
    final lyrics = widget.stage.lyrics;
    final accent = widget.stage.theme.accent;
    final t = widget.stage.bGroupTunings;
    final colorMode = t.s('hanabi', 'colorMode', 'mixed');
    final textOnly = t.b('hanabi', 'textOnly', false);
    final skyOpacity = t.d('hanabi', 'sky', 0.85);
    final blockOpacity = t.d('hanabi', 'blockOpacity', 1);
    final textMotion = t.d('hanabi', 'textMotion', 1);
    final sparkAmount = t.d('hanabi', 'sparkAmount', 1);
    final glow = t.d('hanabi', 'glow', 1);
    final bloom = t.d('hanabi', 'bloom', 0.8);
    final chorusBloom = t.d('hanabi', 'chorusBloom', 1.3);

    // Base night sky (always behind the lyric layer).
    final sky = CustomPaint(
      painter: _HanabiSkyPainter(hanabiSkyColors(accent), skyOpacity),
      size: Size.infinite,
      isComplex: true,
    );
    if (lyrics.isEmpty) {
      return SizedBox.expand(child: textOnly ? const SizedBox.expand() : sky);
    }

    final index = lyrics.activeIndex(Duration(milliseconds: nowMs.toInt()));
    if (index < 0 || index >= lyrics.lines.length) {
      return SizedBox.expand(child: textOnly ? const SizedBox.expand() : sky);
    }
    final line = lyrics.lines[index];

    // Beat approximation from the shared analysis frame (report §7).
    final frame = _latestFrame;
    final beat = frame == null
        ? const HanabiBeatPulse(scale: 1, rotation: 0)
        : hanabiBeatPulse(frame.beatImpact, frame.downbeatImpact);
    final snapshot = frame == null
        ? FoliaEnvelopeSnapshot.zero
        : approximateEnvelopes(frame.bands);
    final chorus = hanabiChorusWeight(snapshot);

    // Fireworks: up to three staggered shots derived from the active line.
    final seed = hanabiFnv1a('${widget.stage.songId}|$index|${line.text}');
    final tSec = (nowMs - line.startMs) / 1000;
    final liveParticles = <_LiveParticle>[];
    const presetSparkColors = <Color>[
      Color(0xFFFFD98A),
      Color(0xFFFF8FB1),
      Color(0xFF8FD3FF),
      Color(0xFFFF6B57),
    ];
    final palette = switch (colorMode) {
      'vivid' => presetSparkColors,
      'theme' => <Color>[
        accent,
        widget.stage.theme.primary,
        widget.stage.theme.secondaryColor,
        accent,
      ],
      _ => <Color>[
        accent,
        widget.stage.theme.primary,
        const Color(0xFFFFD98A),
        const Color(0xFFFF8FB1),
      ],
    };
    for (var shot = 0; shot < 3; shot++) {
      final shotSeed = seed + shot * 7919;
      final tau = tSec - shot * 0.55;
      if (tau < 0 || tau > 2.1) continue;
      final cx = w * (0.25 + 0.25 * hanabiSeededUnit(shotSeed, 5));
      final cy = h * (0.30 + 0.14 * hanabiSeededUnit(shotSeed, 6));
      final color = palette[shotSeed % palette.length];
      final count = ((72 + shot * 12 + chorus * 24) * sparkAmount)
          .round()
          .clamp(0, hanabiMaxParticlesPerShot);
      for (final p in _burstFor(shotSeed, Offset(cx, cy), color, count: count)) {
        liveParticles.add(_LiveParticle(p, tau));
      }
    }

    // Word segmentation (逐字切分): per-word timings, else split the text.
    final words = line.words.isNotEmpty
        ? line.words
        : <KaraokeWordTiming>[
            KaraokeWordTiming(
              text: line.text,
              startMs: line.startMs,
              endMs: line.endMs,
            ),
          ];
    final chars = <({String text, int startMs, int endMs})>[];
    for (final word in words) {
      final runes = word.text.runes.toList();
      if (runes.length <= 1) {
        chars.add(
          (text: word.text, startMs: word.startMs, endMs: word.endMs),
        );
        continue;
      }
      final span = math.max(1, word.endMs - word.startMs);
      for (var i = 0; i < runes.length; i++) {
        chars.add(
          (
            text: String.fromCharCode(runes[i]),
            startMs: word.startMs + (span * i ~/ runes.length),
            endMs: word.startMs + (span * (i + 1) ~/ runes.length),
          ),
        );
      }
    }

    final semantic = semanticColorsForLyrics(line.text);
    final font = widget.stage.lyricsFont;
    final baseFont = 46.0 * font.fontScale;
    final families = <String>[
      if (font.customFontFamily != null) font.customFontFamily!,
      if (font.fontStyle == 'serif') 'serif',
      if (font.fontStyle == 'mono') 'monospace',
      ...font.fallbackFamilies,
      'sans-serif',
    ];

    final wordWidgets = <Widget>[];
    final blockSpecs = <_BlockSpec>[];
    final focusY = h * 0.62;
    final charW = math.min(baseFont * 1.15, w / math.max(chars.length, 1));
    final totalW = charW * chars.length;
    for (var i = 0; i < chars.length; i++) {
      final c = chars[i];
      final phase = hanabiWordPhase(nowMs, c.startMs.toDouble(), c.endMs.toDouble());
      if (phase == HanabiWordPhase.waiting) continue;
      final prog = hanabiWordPhaseProgress(
        phase,
        nowMs,
        c.startMs.toDouble(),
        c.endMs.toDouble(),
      );
      final motion = hanabiEaseSeptic(prog);
      final alpha = switch (phase) {
        HanabiWordPhase.enter => motion,
        HanabiWordPhase.sing => 1.0,
        HanabiWordPhase.exit => 1 - motion,
        HanabiWordPhase.waiting => 0.0,
      };
      if (alpha <= 0.01) continue;

      final color = resolveFoliaWordColor(
        c.text,
        semantic,
        widget.stage.theme.primary,
      );
      final block = hanabiBlockStyleFor(i);
      double scale = 1;
      double rotation = 0;
      double lift = 0;
      if (phase == HanabiWordPhase.enter) {
        scale = 0.55 + 0.45 * motion;
        rotation = (1 - motion) * 18;
        lift = (1 - motion) * 14;
      } else if (phase == HanabiWordPhase.sing) {
        scale = 1 + 0.06 * math.sin(prog * math.pi);
      } else if (phase == HanabiWordPhase.exit) {
        scale = 1 - 0.2 * motion;
        rotation = motion * -12;
        lift = -motion * 18;
      }
      scale = 1 + (scale - 1) * textMotion;
      rotation *= textMotion;
      lift *= textMotion;

      final left = w / 2 - totalW / 2 + i * charW;
      final top = focusY - baseFont + lift;
      if (block != HanabiBlockStyle.none) {
        blockSpecs.add(
          _BlockSpec(
            left: left,
            top: top + baseFont * 0.12,
            width: charW,
            height: baseFont * 1.05,
            color: color,
            style: block,
            alpha: alpha,
            opacity: blockOpacity,
          ),
        );
      }
      // Fixed glow blur (never scales with audio energy — A-group lesson).
      final blur = math.max(2.0, baseFont * 0.18);
      wordWidgets.add(
        Positioned(
          left: left,
          top: top,
          child: Transform.rotate(
            angle: rotation * math.pi / 180,
            alignment: Alignment.center,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: Text(
                c.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: baseFont,
                  fontWeight: FontWeight.w700,
                  color: color.withValues(alpha: alpha),
                  fontFamilyFallback: families,
                  shadows: <Shadow>[
                    Shadow(
                      color: color.withValues(alpha: 0.85 * alpha),
                      blurRadius: blur,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Bloom approximation: MaskFilter.blur + ColorFilter keeps the hue
    // (report §3/§6 — no .frag shader this round).
    // Schema defaults are bloom=0.8 / chorusBloom=1.3; the original
    // hardcoded 6 + 10 * chorus is preserved when both are at default.
    final bloomSigma =
        (6 + 10 * chorus) * (bloom / 0.8) * (chorusBloom / 1.3);

    return SizedBox.expand(
      child: Stack(
        children: <Widget>[
          if (!textOnly) sky,
          if (textOnly) ...wordWidgets else
            Transform.rotate(
              angle: beat.rotation,
              alignment: Alignment.center,
              child: Transform.scale(
                scale: beat.scale,
                alignment: Alignment.center,
                child: Stack(
                  children: <Widget>[
                    CustomPaint(
                      painter: _HanabiParticlePainter(
                        liveParticles,
                        blurSigma: bloomSigma,
                        glow: glow,
                      ),
                      size: Size.infinite,
                      isComplex: true,
                    ),
                    if (blockSpecs.isNotEmpty)
                      CustomPaint(
                        painter: _HanabiBlockPainter(blockSpecs),
                        size: Size.infinite,
                      ),
                    ...wordWidgets,
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

@immutable
class _LiveParticle {
  const _LiveParticle(this.template, this.tau);

  final HanabiParticle template;
  final double tau;
}

@immutable
class _BlockSpec {
  const _BlockSpec({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.color,
    required this.style,
    required this.alpha,
    required this.opacity,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final Color color;
  final HanabiBlockStyle style;
  final double alpha;
  final double opacity;
}

class _HanabiSkyPainter extends CustomPainter {
  const _HanabiSkyPainter(this.colors, this.opacity);

  final List<Color> colors;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors.map((c) => c.withValues(alpha: opacity)).toList(),
      stops: const <double>[0, 0.36, 0.68, 1],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = gradient.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_HanabiSkyPainter old) =>
      old.colors != colors || old.opacity != opacity;
}

class _HanabiParticlePainter extends CustomPainter {
  const _HanabiParticlePainter(
    this.particles, {
    required this.blurSigma,
    required this.glow,
  });

  final List<_LiveParticle> particles;
  final double blurSigma;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final bloom = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma)
      ..colorFilter = ColorFilter.mode(
        const Color(0xFFFFFFFF),
        BlendMode.srcATop,
      );
    for (final live in particles) {
      final p = live.template;
      final tau = live.tau;
      if (tau < 0 || tau > p.life) continue;
      final fade = 1 - _hanabiClamp(tau / p.life, 0, 1);
      final pos = p.positionAt(tau, 1.6);
      final radius = p.radius * (0.8 + 0.5 * fade);
      final alpha = fade * fade;
      final lit = _hanabiClamp(alpha * glow, 0, 1);
      if (p.asStar) {
        // Four-corner star via two crossing elongated diamonds.
        final paint = Paint()
          ..color = p.color.withValues(alpha: lit)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.4);
        _drawStar(canvas, pos, radius * 3.2, paint);
      } else {
        final shader = RadialGradient(
          colors: <Color>[
            p.color.withValues(alpha: lit),
            p.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: pos, radius: radius * 3));
        canvas.drawCircle(
          pos,
          radius * 3,
          Paint()..shader = shader,
        );
      }
      // Bloom halo pass.
      canvas.saveLayer(
        Rect.fromCircle(center: pos, radius: radius * 4),
        bloom,
      );
      canvas.drawCircle(
        pos,
        radius * 1.4,
        Paint()..color = p.color.withValues(alpha: lit * 0.5),
      );
      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.16, c.dy - r * 0.16)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + r * 0.16, c.dy + r * 0.16)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.16, c.dy + r * 0.16)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - r * 0.16, c.dy - r * 0.16)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HanabiParticlePainter old) => true;
}

class _HanabiBlockPainter extends CustomPainter {
  const _HanabiBlockPainter(this.specs);

  final List<_BlockSpec> specs;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in specs) {
      final rect = Rect.fromLTWH(s.left, s.top, s.width, s.height);
      final fill = s.color.withValues(alpha: 0.26 * s.alpha * s.opacity);
      final paint = Paint()..color = fill;
      switch (s.style) {
        case HanabiBlockStyle.none:
          break;
        case HanabiBlockStyle.tile:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            paint,
          );
          break;
        case HanabiBlockStyle.band:
          canvas.drawRect(
            Rect.fromLTWH(
              s.left,
              s.top + s.height * 0.78,
              s.width,
              s.height * 0.22,
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.slant:
          final path = Path()
            ..moveTo(s.left + s.width * 0.2, s.top)
            ..lineTo(s.left + s.width, s.top)
            ..lineTo(s.left + s.width * 0.8, s.top + s.height)
            ..lineTo(s.left, s.top + s.height)
            ..close();
          canvas.drawPath(path, paint);
          break;
        case HanabiBlockStyle.doubleBlock:
          canvas.drawRect(rect, paint);
          canvas.drawRect(
            Rect.fromLTWH(
              s.left + 2,
              s.top + s.height * 0.5,
              s.width - 4,
              s.height * 0.5 - 2,
            ),
            paint..color =
                s.color.withValues(alpha: 0.4 * s.alpha * s.opacity),
          );
          break;
        case HanabiBlockStyle.pill:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              rect,
              Radius.circular(s.height / 2),
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.split:
          canvas.drawRect(
            Rect.fromLTWH(s.left, s.top, s.width / 2 - 1, s.height),
            paint,
          );
          canvas.drawRect(
            Rect.fromLTWH(
              s.left + s.width / 2 + 1,
              s.top,
              s.width / 2 - 1,
              s.height,
            ),
            paint,
          );
          break;
        case HanabiBlockStyle.ticket:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            paint,
          );
          break;
        case HanabiBlockStyle.marker:
          canvas.drawRect(
            Rect.fromLTWH(s.left, s.top + s.height * 0.55, s.width, s.height * 0.45),
            paint,
          );
          break;
        case HanabiBlockStyle.outline:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = s.color.withValues(alpha: 0.7 * s.alpha * s.opacity),
          );
          break;
        case HanabiBlockStyle.glow:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(8)),
            Paint()
              ..color = fill
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
          break;
        case HanabiBlockStyle.blossom:
          final c = rect.center;
          canvas.drawCircle(
            c,
            math.min(s.width, s.height) * 0.5,
            paint,
          );
          break;
      }
    }
  }

  @override
  bool shouldRepaint(_HanabiBlockPainter old) => true;
}

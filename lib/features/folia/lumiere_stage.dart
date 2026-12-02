// 绘光 / Lumiere —— Folia B 组样式实现。
// 蓝本：folia-sonnet-research/src/components/visualizer/lumiere
//（catalog.ts / rigs/*.ts / program.ts / scene.ts / light/* / text/reveal.ts /
// lumiereTransitions.ts / lumiereAudio.ts）。数据表由蓝本 rig 逐条解释生成。
// 未还原项集中在文件末尾说明。
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'audio_analysis.dart';
import 'folia_envelope_approximations.dart';
import 'folia_syllable_timing.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'sonnet_tuning.dart';

// ---------------------------------------------------------------------------
// 数据层：10 族 × 10 光位 = 100
// ---------------------------------------------------------------------------

enum LumiereFamily { zenith, lattice, prism, caustic, optics, wave, botany, astral, stage, motes }

enum LumiereMood { quiet, neutral, loud }

enum LumiereTypography { horizontal, vertical, crossed }

enum LumiereGoboPattern { blinds, cross, lattice, leaves }

enum LumiereWaveMode { rings, slits, sources, airy }

enum LumiereLineArt { standard, custom, lamps, none }

const Map<LumiereFamily, String> kLumiereFamilyLabels = <LumiereFamily, String>{
  LumiereFamily.zenith: '天光',
  LumiereFamily.lattice: '百叶窗格影',
  LumiereFamily.prism: '棱镜',
  LumiereFamily.caustic: '水玻璃流动光斑',
  LumiereFamily.optics: '光路',
  LumiereFamily.wave: '同心环双缝干涉',
  LumiereFamily.botany: '叶脉',
  LumiereFamily.astral: '星象',
  LumiereFamily.stage: '追光',
  LumiereFamily.motes: '萤尘',
};

const Map<LumiereFamily, String> kLumiereFamilyLooks = <LumiereFamily, String>{
  LumiereFamily.zenith: '顶光标准画面',
  LumiereFamily.lattice: '百叶窗格影',
  LumiereFamily.prism: '彩虹分光',
  LumiereFamily.caustic: '水玻璃流动光斑',
  LumiereFamily.optics: '透镜焦点',
  LumiereFamily.wave: '同心环双缝干涉',
  LumiereFamily.botany: '金色叶脉藤蔓',
  LumiereFamily.astral: '星图轨道星座',
  LumiereFamily.stage: '舞台追光浓烟',
  LumiereFamily.motes: '烟与光尘最安静',
};

class LumiereSway {
  const LumiereSway(this.amplitude, this.period, this.phase);
  final double amplitude;
  final double period;
  final double phase;
}

class LumiereGobo {
  const LumiereGobo(this.pattern, this.frequency, this.duty, this.drift);
  final LumiereGoboPattern pattern;
  final double frequency;
  final double duty;
  final double drift;
}

class LumiereBeamSpec {
  const LumiereBeamSpec(
    this.x,
    this.y,
    this.angle,
    this.spread,
    this.width,
    this.length,
    this.softness,
    this.intensity,
    this.streaks,
    this.streakFreq,
    this.streakSpeed,
    this.core, {
    this.sway,
    this.pulse,
    this.tint,
    this.reveal,
    this.gobo,
    this.spectrum = 0,
    this.reach,
  });

  final double x;
  final double y;
  final double angle;
  final double spread;
  final double width;
  final double length;
  final double softness;
  final double intensity;
  final double streaks;
  final double streakFreq;
  final double streakSpeed;
  final double core;
  final LumiereSway? sway;
  final LumiereSway? pulse;
  final List<double>? tint;
  final double? reveal;
  final LumiereGobo? gobo;
  final double spectrum;
  final double? reach;
}

LumiereBeamSpec _b(
  double x,
  double y,
  double angle,
  double spread,
  double width,
  double length,
  double softness,
  double intensity,
  double streaks,
  double streakFreq,
  double streakSpeed,
  double core, {
  LumiereSway? sway,
  LumiereSway? pulse,
  List<double>? tint,
  double? reveal,
  LumiereGobo? gobo,
  double spectrum = 0,
  double? reach,
}) =>
    LumiereBeamSpec(x, y, angle, spread, width, length, softness, intensity, streaks,
        streakFreq, streakSpeed, core,
        sway: sway,
        pulse: pulse,
        tint: tint,
        reveal: reveal,
        gobo: gobo,
        spectrum: spectrum,
        reach: reach);

class LumiereFogSpec {
  const LumiereFogSpec({
    this.density = 1,
    this.tyndallBase = .12,
    this.scale = 2.4,
    this.driftX = .008,
    this.driftY = -.04,
    this.warp = .9,
    this.ambient = .03,
    this.octaves = 5,
  });

  final double density;
  final double tyndallBase;
  final double scale;
  final double driftX;
  final double driftY;
  final double warp;
  final double ambient;
  final int octaves;
}

LumiereFogSpec _fog({
  double density = 1,
  double tyndallBase = .12,
  double scale = 2.4,
  double driftX = .008,
  double driftY = -.04,
  double warp = .9,
  double ambient = .03,
  int octaves = 5,
}) =>
    LumiereFogSpec(
        density: density,
        tyndallBase: tyndallBase,
        scale: scale,
        driftX: driftX,
        driftY: driftY,
        warp: warp,
        ambient: ambient,
        octaves: octaves);

class LumiereGlareSpec {
  const LumiereGlareSpec({
    this.x = .5,
    this.y = 0,
    this.radius = .12,
    this.intensity = .9,
    this.streak = .45,
  });

  final double x;
  final double y;
  final double radius;
  final double intensity;
  final double streak;
}

LumiereGlareSpec _glare({
  double x = .5,
  double y = 0,
  double radius = .12,
  double intensity = .9,
  double streak = .45,
}) =>
    LumiereGlareSpec(x: x, y: y, radius: radius, intensity: intensity, streak: streak);

class LumiereCausticFloor {
  const LumiereCausticFloor(this.cx, this.cy, this.rx, this.ry, this.strength);
  final double cx;
  final double cy;
  final double rx;
  final double ry;
  final double strength;
}

class LumiereCausticSpec {
  const LumiereCausticSpec({
    this.scale = 2.2,
    this.speed = .35,
    this.inBeam = .8,
    this.floor,
  });

  final double scale;
  final double speed;
  final double inBeam;
  final LumiereCausticFloor? floor;
}

class LumiereWaveSpec {
  const LumiereWaveSpec({
    required this.mode,
    this.cx = .5,
    this.cy = .5,
    this.radius = .3,
    this.frequency = 6,
    this.speed = .3,
    this.strength = .6,
    this.separation,
    this.shield,
  });

  final LumiereWaveMode mode;
  final double cx;
  final double cy;
  final double radius;
  final double frequency;
  final double speed;
  final double strength;
  final double? separation;
  final double? shield;
}

class LumiereParticles {
  const LumiereParticles({
    this.count = 160,
    this.sizeMin = .8,
    this.sizeMax = 2.4,
    this.driftX = 0,
    this.driftY = -.01,
    this.swirl = 0,
    this.swirlPeriod = 12,
    this.twinkle = .4,
    this.ambient = .12,
    this.gain = 1,
  });

  final int count;
  final double sizeMin;
  final double sizeMax;
  final double driftX;
  final double driftY;
  final double swirl;
  final double swirlPeriod;
  final double twinkle;
  final double ambient;
  final double gain;
}

class LumiereStarfall {
  const LumiereStarfall({
    this.stars = 420,
    this.opening = 3.2,
    this.rain = 70,
    this.rainSpeed = .22,
    this.rainSpread = .35,
    this.brightness = 1,
  });

  final int stars;
  final double opening;
  final double rain;
  final double rainSpeed;
  final double rainSpread;
  final double brightness;
}

class LumiereDecay {
  const LumiereDecay(this.strength, this.delay);
  final double strength;
  final double delay;
}

class LumiereRegion {
  const LumiereRegion(this.cx, this.cy, this.w, this.h);
  final double cx;
  final double cy;
  final double w;
  final double h;
}

class LumiereCamera {
  const LumiereCamera(this.push, this.driftX, this.driftY);
  final double push;
  final double driftX;
  final double driftY;
}

class LumiereLightRig {
  const LumiereLightRig({
    required this.beams,
    this.fog,
    this.glare,
    this.caustic,
    this.wave,
  });

  final List<LumiereBeamSpec> beams;
  final LumiereFogSpec? fog;
  final LumiereGlareSpec? glare;
  final LumiereCausticSpec? caustic;
  final LumiereWaveSpec? wave;
}

LumiereLightRig _rig(
  List<LumiereBeamSpec> beams, {
  LumiereFogSpec? fog,
  LumiereGlareSpec? glare,
  LumiereCausticSpec? caustic,
  LumiereWaveSpec? wave,
}) =>
    LumiereLightRig(beams: beams, fog: fog, glare: glare, caustic: caustic, wave: wave);

class LumiereProfile {
  const LumiereProfile({
    required this.kind,
    required this.label,
    required this.family,
    required this.mood,
    required this.typography,
    required this.heroSize,
    required this.region,
    required this.camera,
    required this.artGain,
    required this.motes,
    required this.front,
    required this.lineArt,
    required this.starfall,
    required this.decay,
    required this.echoSize,
    required this.light,
  });

  final String kind;
  final String label;
  final LumiereFamily family;
  final LumiereMood mood;
  final LumiereTypography typography;
  final double heroSize;
  final LumiereRegion region;
  final LumiereCamera camera;
  final double artGain;
  final LumiereParticles motes;
  final LumiereParticles? front;
  final LumiereLineArt lineArt;
  final LumiereStarfall? starfall;
  final LumiereDecay decay;
  final double? echoSize;
  final LumiereLightRig light;
}

LumiereProfile _p(
  String kind,
  String label,
  LumiereFamily family,
  LumiereMood mood,
  LumiereTypography typography,
  double heroSize,
  LumiereRegion region,
  LumiereCamera camera,
  double artGain,
  LumiereParticles motes,
  LumiereParticles? front,
  LumiereLineArt lineArt,
  LumiereStarfall? starfall,
  LumiereDecay decay,
  double? echoSize,
  LumiereLightRig light,
) =>
    LumiereProfile(
      kind: kind,
      label: label,
      family: family,
      mood: mood,
      typography: typography,
      heroSize: heroSize,
      region: region,
      camera: camera,
      artGain: artGain,
      motes: motes,
      front: front,
      lineArt: lineArt,
      starfall: starfall,
      decay: decay,
      echoSize: echoSize,
      light: light,
    );

LumiereRegion _region(double cx, double cy, double w, double h) => LumiereRegion(cx, cy, w, h);

LumiereCamera _cam(double push, double driftX, double driftY) =>
    LumiereCamera(push, driftX, driftY);

LumiereDecay _decay(double strength, double delay) => LumiereDecay(strength, delay);

LumiereParticles _particles({
  int count = 160,
  double sizeMin = .8,
  double sizeMax = 2.4,
  double driftX = 0,
  double driftY = -.01,
  double swirl = 0,
  double swirlPeriod = 12,
  double twinkle = .4,
  double ambient = .12,
  double gain = 1,
}) =>
    LumiereParticles(
        count: count,
        sizeMin: sizeMin,
        sizeMax: sizeMax,
        driftX: driftX,
        driftY: driftY,
        swirl: swirl,
        swirlPeriod: swirlPeriod,
        twinkle: twinkle,
        ambient: ambient,
        gain: gain);

LumiereStarfall _star({
  int stars = 420,
  double opening = 3.2,
  double rain = 70,
  double rainSpeed = .22,
  double rainSpread = .35,
  double brightness = 1,
}) =>
    LumiereStarfall(
        stars: stars,
        opening: opening,
        rain: rain,
        rainSpeed: rainSpeed,
        rainSpread: rainSpread,
        brightness: brightness);

LumiereCausticFloor _floor(double cx, double cy, double rx, double ry, double strength) =>
    LumiereCausticFloor(cx, cy, rx, ry, strength);

final List<LumiereProfile> kLumiereProfiles = <LumiereProfile>[
  _p('zenith-shaft', '天井', LumiereFamily.zenith, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 70.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.32, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
        _b(0.5, -0.04, 1.5708, 0.55, 0.05, 0.42, 1.0, 0.16, 0.9, 40.0, -0.03, 0.2),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('zenith-fan', '扇光', LumiereFamily.zenith, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 110.0, rainSpeed: 0.22, rainSpread: 0.6, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.0908, 0.035, 0.012, 0.9, 0.6, 0.54, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.05, 11.0, -0.2)),
        _b(0.5, -0.04, 1.3308, 0.035, 0.012, 0.9, 0.6, 0.62, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.05, 11.0, -0.1)),
        _b(0.5, -0.04, 1.5708, 0.035, 0.012, 0.9, 0.6, 0.7, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.05, 11.0, 0.0)),
        _b(0.5, -0.04, 1.8108, 0.035, 0.012, 0.9, 0.6, 0.62, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.05, 11.0, 0.1)),
        _b(0.5, -0.04, 2.0508, 0.035, 0.012, 0.9, 0.6, 0.54, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.05, 11.0, 0.2)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('zenith-halo', '圣环', LumiereFamily.zenith, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.72, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 70.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.8, 1.2), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.07, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.42, 0.05, 0.6, 0.9, 0.24, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.2, intensity: 1.2, streak: 0.7))),
  _p('zenith-drift', '游光', LumiereFamily.zenith, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.02, 0.01, 0.0), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, null, _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.85, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.2, 9.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.2, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.2, 9.0, 0.0)),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('zenith-twin', '双柱', LumiereFamily.zenith, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.33, -0.04, 1.5708, 0.06, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.06, 12.0, 0.0)),
        _b(0.67, -0.04, 1.5708, 0.06, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.06, 12.0, 0.5)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('zenith-rain', '光雨', LumiereFamily.zenith, LumiereMood.loud, LumiereTypography.vertical, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 220.0, rainSpeed: 0.45, rainSpread: 1.4, brightness: 1.1), _decay(1.3, 0.6), null, _rig(<LumiereBeamSpec>[
        _b(0.18, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 1.7, 0.0)),
        _b(0.34, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 2.07, 0.21)),
        _b(0.5, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 2.44, 0.42)),
        _b(0.66, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 2.81, 0.63)),
        _b(0.82, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 3.18, 0.84)),
        _b(0.42, -0.04, 1.5708, 0.012, 0.01, 1.1, 0.6, 0.45, 0.7, 3.0, 0.08, 0.75, pulse: LumiereSway(0.35, 3.55, 1.05)),
      ], fog: _fog(driftY: 0.05), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45))),
  _p('zenith-well', '光井', LumiereFamily.zenith, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.05, 0.02, 1.4, 0.6, 0.8, 0.6, 7.0, 0.08, 0.9, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.7, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.6, streak: 0.45))),
  _p('zenith-crown', '冠冕', LumiereFamily.zenith, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.05, 0.0, -0.01), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 520, opening: 2.6, rain: 120.0, rainSpeed: 0.32, rainSpread: 0.5, brightness: 1.1), _decay(1.25, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.32, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
        _b(0.5, -0.04, 1.5708, 0.55, 0.05, 0.42, 1.0, 0.16, 0.9, 40.0, -0.03, 0.2),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.18, intensity: 1.3, streak: 0.8))),
  _p('zenith-descent', '垂降', LumiereFamily.zenith, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), reveal: 3.0),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.32, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3), reveal: 3.5),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('zenith-ember', '余烬', LumiereFamily.zenith, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.72, 0.62), _cam(0.02, 0.0, -0.012), 1.0, _particles(count: 320, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.035, swirl: 0.03, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.04, gain: 1.6), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, null, _decay(1.4, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.45, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), pulse: LumiereSway(0.2, 5.0, 0.0), tint: const <double>[1.0, 0.7, 0.5]),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.12, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3), tint: const <double>[1.0, 0.6, 0.4]),
      ], fog: _fog(density: 1.2, driftY: -0.05, ambient: 0.04), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.4, streak: 0.45))),
  _p('lattice-blinds', '百叶', LumiereFamily.lattice, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.1, 0.06, 0.62, 0.1, 0.34, 1.3, 0.35, 1.0, 0.25, 4.0, 0.08, 0.3, sway: LumiereSway(0.01, 17.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.blinds, 13.0, 0.52, 0.02)),
      ], fog: _fog(driftX: 0.012, driftY: -0.02), glare: _glare(x: 0.1, y: 0.06, radius: 0.16, intensity: 0.8, streak: 0.45))),
  _p('lattice-cross', '十字窗', LumiereFamily.lattice, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.4, 0.52, 0.6, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.9, 0.06, 2.44159, 0.1, 0.3, 1.3, 0.35, 0.9, 0.25, 4.0, 0.08, 0.3, sway: LumiereSway(0.01, 17.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.cross, 0.0, 0.16, 0.0)),
      ], fog: _fog(driftX: -0.008), glare: _glare(x: 0.9, y: 0.06, radius: 0.14, intensity: 0.7, streak: 0.45))),
  _p('lattice-arch', '拱窗', LumiereFamily.lattice, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 90.0, rainSpeed: 0.22, rainSpread: 0.8, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.14, -0.02, 0.95, 0.06, 0.14, 1.6, 0.35, 1.3, 0.55, 8.0, 0.08, 0.6, sway: LumiereSway(0.01, 17.0, 0.0)),
        _b(0.14, -0.02, 0.95, 0.2, 0.3, 0.9, 0.9, 0.3, 0.8, 22.0, 0.08, 0.3, sway: LumiereSway(0.01, 17.0, 0.0)),
      ], fog: _fog(density: 1.1), glare: _glare(x: 0.14, y: 0.0, radius: 0.18, intensity: 1.1, streak: 0.6))),
  _p('lattice-rose', '玫瑰窗', LumiereFamily.lattice, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.6, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 70.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.08, 1.0708, 0.035, 0.03, 1.0, 0.6, 0.5, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, -0.2)),
        _b(0.5, 0.08, 1.2708, 0.035, 0.03, 1.0, 0.6, 0.56, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, -0.1)),
        _b(0.5, 0.08, 1.4708, 0.035, 0.03, 1.0, 0.6, 0.62, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, 0.0)),
        _b(0.5, 0.08, 1.6708, 0.035, 0.03, 1.0, 0.6, 0.62, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, 0.1)),
        _b(0.5, 0.08, 1.8708, 0.035, 0.03, 1.0, 0.6, 0.56, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, 0.2)),
        _b(0.5, 0.08, 2.0708, 0.035, 0.03, 1.0, 0.6, 0.5, 0.4, 5.0, 0.08, 0.75, sway: LumiereSway(0.015, 13.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.08, radius: 0.16, intensity: 1.1, streak: 0.5))),
  _p('lattice-slit', '门缝', LumiereFamily.lattice, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.55, 0.5, 0.6, 0.64), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.1, 0.42, 0.06, 0.02, 0.012, 2.4, 0.6, 1.0, 0.3, 3.0, 0.08, 0.8, sway: LumiereSway(0.01, 15.0, 0.0)),
      ], fog: _fog(density: 0.8, ambient: 0.015), glare: _glare(x: 0.1, y: 0.42, radius: 0.08, intensity: 0.8, streak: 0.9))),
  _p('lattice-shoji', '障子', LumiereFamily.lattice, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.12, 0.1, 0.4, 0.18, 0.5, 1.3, 0.95, 0.7, 0.1, 4.0, 0.08, 0.2, sway: LumiereSway(0.01, 17.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.blinds, 10.0, 0.86, 0.0)),
      ], fog: _fog(density: 0.7, tyndallBase: 0.25), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('lattice-grille', '格栅', LumiereFamily.lattice, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.1, 0.06, 0.62, 0.12, 0.4, 1.3, 0.35, 1.0, 0.25, 4.0, 0.08, 0.3, sway: LumiereSway(0.01, 17.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.lattice, 9.0, 0.62, 0.04)),
      ], fog: _fog(driftX: 0.01), glare: _glare(x: 0.1, y: 0.06, radius: 0.14, intensity: 0.7, streak: 0.45))),
  _p('lattice-sweep', '扫窗', LumiereFamily.lattice, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.02, 0.012, 0.0), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.1, 0.06, 0.75, 0.1, 0.3, 1.3, 0.35, 1.0, 0.25, 4.0, 0.08, 0.3, sway: LumiereSway(0.32, 10.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.blinds, 11.0, 0.55, 0.05)),
      ], fog: _fog(driftX: 0.01), glare: _glare(x: 0.1, y: 0.06, radius: 0.14, intensity: 0.7, streak: 0.45))),
  _p('lattice-komorebi', '叶隙', LumiereFamily.lattice, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.54, 0.72, 0.6), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.01, driftY: 0.004, swirl: 0.03, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.8, 1.2), null, _rig(<LumiereBeamSpec>[
        _b(0.35, -0.05, 1.35, 0.2, 0.2, 1.3, 0.7, 1.0, 0.2, 7.0, 0.08, 0.3, sway: LumiereSway(0.03, 7.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.leaves, 7.0, 0.52, 0.12)),
        _b(0.72, -0.05, 1.8, 0.14, 0.12, 1.1, 0.7, 0.7, 0.2, 7.0, 0.08, 0.3, sway: LumiereSway(0.03, 8.0, 0.4), gobo: LumiereGobo(LumiereGoboPattern.leaves, 8.0, 0.55, 0.1)),
      ], fog: _fog(density: 0.9, driftX: 0.01), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('lattice-nave', '殿堂', LumiereFamily.lattice, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.56, 0.58, 0.66, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: -0.006, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 80.0, rainSpeed: 0.22, rainSpread: 1.2, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.12, -0.02, 1.1, 0.05, 0.06, 1.5, 0.5, 0.75, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.008, 19.0, 0.0)),
        _b(0.34, -0.02, 1.1, 0.05, 0.06, 1.5, 0.5, 0.75, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.008, 19.0, 0.2)),
        _b(0.56, -0.02, 1.1, 0.05, 0.06, 1.5, 0.5, 0.75, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.008, 19.0, 0.4)),
        _b(0.78, -0.02, 1.1, 0.05, 0.06, 1.5, 0.5, 0.75, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.008, 19.0, 0.6)),
      ], fog: _fog(density: 1.2, driftX: 0.006, driftY: -0.03), glare: _glare(x: 0.45, y: 0.0, radius: 0.25, intensity: 0.6, streak: 0.3))),
  _p('prism-split', '分光', LumiereFamily.prism, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.62, 0.66, 0.6, 0.44), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.36, 0.08, 0.01, 0.02, 3.0, 0.6, 0.9, 0.2, 7.0, 0.08, 0.75, reach: 0.78),
        _b(0.42, 0.4, 0.3, 0.2, 0.02, 1.1, 0.4, 1.1, 0.35, 9.0, 0.08, 0.2, sway: LumiereSway(0.03, 11.0, 0.0), spectrum: 1.0),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.42, y: 0.4, radius: 0.06, intensity: 1.0, streak: 0.3))),
  _p('prism-band', '光谱带', LumiereFamily.prism, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.56, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.05, 0.4, 0.12, 0.05, 0.16, 2.5, 0.4, 0.9, 0.25, 6.0, 0.08, 0.3, sway: LumiereSway(0.02, 14.0, 0.0), spectrum: 1.0),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('prism-fringe', '虹边', LumiereFamily.prism, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.72, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.1, 0.05, 0.8, 0.3, 0.9, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), spectrum: 0.35),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.25, 0.8, 24.0, 0.08, 0.4, sway: LumiereSway(0.012, 13.0, 0.0), spectrum: 0.5),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('prism-shard', '碎晶', LumiereFamily.prism, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.15819, 0.18098, 6.13809, 0.12, 0.01, 0.5, 0.5, 0.8, 0.3, 6.0, 0.08, 0.3, sway: LumiereSway(0.1, 9.0, 0.52145), spectrum: 1.0, reach: 0.70971),
        _b(0.43387, 0.38312, 1.50749, 0.12, 0.01, 0.5, 0.5, 0.8, 0.3, 6.0, 0.08, 0.3, sway: LumiereSway(0.1, 10.0, 0.72982), spectrum: 1.0, reach: 0.666),
        _b(0.33047, 0.22797, 4.80092, 0.12, 0.01, 0.5, 0.5, 0.8, 0.3, 6.0, 0.08, 0.3, sway: LumiereSway(0.1, 11.0, 0.19714), spectrum: 1.0, reach: 0.65552),
        _b(0.40757, 0.29662, 3.35987, 0.12, 0.01, 0.5, 0.5, 0.8, 0.3, 6.0, 0.08, 0.3, sway: LumiereSway(0.1, 12.0, 0.97795), spectrum: 1.0, reach: 0.5889),
        _b(0.32327, 0.58889, 1.19878, 0.12, 0.01, 0.5, 0.5, 0.8, 0.3, 6.0, 0.08, 0.3, sway: LumiereSway(0.1, 13.0, 0.15464), spectrum: 1.0, reach: 0.5431),
      ], fog: _fog(density: 0.9, tyndallBase: 0.12, scale: 2.4, driftX: 0.008, driftY: -0.03, warp: 0.9, ambient: 0.03), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('prism-lines', '谱线', LumiereFamily.prism, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.48, 0.72, 0.6), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.22, -0.05, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[1.0, 0.35, 0.3]),
        _b(0.36, -0.05, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.5, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[1.0, 0.8, 0.3]),
        _b(0.47, -0.05, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.8, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.5, 1.0, 0.5]),
        _b(0.61, -0.05, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.6, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.4, 0.8, 1.0]),
        _b(0.78, -0.05, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.45, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.6, 0.45, 1.0]),
      ], fog: _fog(density: 0.7, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('prism-merge', '合光', LumiereFamily.prism, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.18, 0.47, 0.09, 0.05, 0.8, 0.6, 0.8, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[1.0, 0.35, 0.3], reach: 0.72),
        _b(-0.02, 0.4, 0.1, 0.09, 0.05, 0.8, 0.6, 0.8, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.45, 1.0, 0.45], reach: 0.62),
        _b(-0.02, 0.66, -0.29, 0.09, 0.05, 0.8, 0.6, 0.8, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.4, 0.6, 1.0], reach: 0.68),
        _b(0.36, 0.46, 0.02, 0.02, 0.02, 2.0, 0.6, 1.1, 0.2, 3.0, 0.08, 0.7),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.36, y: 0.46, radius: 0.06, intensity: 1.1, streak: 0.5))),
  _p('prism-cube', '分束', LumiereFamily.prism, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.6, 0.62, 0.6, 0.44), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.34, 0.0, 0.01, 0.03, 3.0, 0.6, 0.9, 0.2, 7.0, 0.08, 0.75, reach: 0.704),
        _b(0.42, 0.34, 0.0, 0.01, 0.03, 3.0, 0.6, 0.7, 0.2, 7.0, 0.08, 0.75, spectrum: 0.3),
        _b(0.42, 0.34, 1.5708, 0.01, 0.03, 3.0, 0.6, 0.6, 0.2, 7.0, 0.08, 0.75, spectrum: 0.3),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.42, y: 0.34, radius: 0.05, intensity: 0.9, streak: 0.4))),
  _p('prism-wheel', '虹扇', LumiereFamily.prism, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.08, 0.8708, 0.18, 0.01, 1.1, 0.4, 0.8, 0.3, 8.0, 0.08, 0.2, sway: LumiereSway(0.5, 16.0, 0.0), spectrum: 1.0),
        _b(0.5, 0.08, 1.5708, 0.18, 0.01, 1.1, 0.4, 0.8, 0.3, 8.0, 0.08, 0.2, sway: LumiereSway(0.5, 16.0, 0.33333), spectrum: 1.0),
        _b(0.5, 0.08, 2.2708, 0.18, 0.01, 1.1, 0.4, 0.8, 0.3, 8.0, 0.08, 0.2, sway: LumiereSway(0.5, 16.0, 0.66667), spectrum: 1.0),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.08, radius: 0.1, intensity: 1.1, streak: 0.4))),
  _p('prism-droplet', '虹霓', LumiereFamily.prism, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.46, 0.72, 0.6), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 160.0, rainSpeed: 0.5, rainSpread: 1.6, brightness: 0.8), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 1.2, -1.5708, 0.55, 0.1, 1.1, 0.25, 0.55, 0.1, 7.0, 0.08, 0.0, spectrum: 1.0),
      ], fog: _fog(density: 0.7, driftY: 0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('prism-sweep', '扫谱', LumiereFamily.prism, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 50.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.1, 1.5708, 0.08, 0.1, 1.4, 0.4, 0.95, 0.2, 7.0, 0.08, 0.3, sway: LumiereSway(0.35, 8.0, 0.0), spectrum: 1.0),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: -0.05, radius: 0.12, intensity: 0.6, streak: 0.45))),
  _p('caustic-pool', '池底', LumiereFamily.caustic, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.46, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.22, 0.2, 1.4, 0.8, 0.8, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8, driftY: -0.015, ambient: 0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.6, streak: 0.45), caustic: LumiereCausticSpec(scale: 2.2, speed: 0.35, inBeam: 0.8, floor: _floor(0.5, 0.82, 0.42, 0.14, 0.7)))),
  _p('caustic-cup', '杯影', LumiereFamily.caustic, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.62, 0.48, 0.56, 0.64), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.05, 0.3, 0.35, 0.08, 0.18, 1.6, 0.5, 0.9, 0.3, 7.0, 0.08, 0.4),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), caustic: LumiereCausticSpec(scale: 3.2, speed: 0.25, inBeam: 0.3, floor: _floor(0.36, 0.8, 0.14, 0.07, 1.1)))),
  _p('caustic-ripple', '涟漪', LumiereFamily.caustic, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.46, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.22, 0.2, 1.4, 0.8, 0.75, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45), caustic: LumiereCausticSpec(scale: 3.0, speed: 0.5, inBeam: 0.6, floor: _floor(0.5, 0.8, 0.34, 0.1, 0.5)))),
  _p('caustic-surface', '水面', LumiereFamily.caustic, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.58, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 300, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.02, swirl: 0.03, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.2, 0.1, 1.35, 0.04, 0.05, 1.2, 0.6, 0.7, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.05, 6.0, 0.0)),
        _b(0.42, 0.1, 1.41, 0.04, 0.05, 1.2, 0.6, 0.7, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.05, 7.0, 0.2)),
        _b(0.6, 0.1, 1.47, 0.04, 0.05, 1.2, 0.6, 0.7, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.05, 8.0, 0.4)),
        _b(0.8, 0.1, 1.53, 0.04, 0.05, 1.2, 0.6, 0.7, 0.5, 6.0, 0.08, 0.5, sway: LumiereSway(0.05, 9.0, 0.6)),
      ], fog: _fog(density: 1.1, driftY: -0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), caustic: LumiereCausticSpec(scale: 2.6, speed: 0.6, inBeam: 0.9, floor: _floor(0.5, 0.06, 0.6, 0.07, 0.9)))),
  _p('caustic-ring', '戒光', LumiereFamily.caustic, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.4, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.14, 0.1, 1.4, 0.8, 0.7, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.7), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45), caustic: LumiereCausticSpec(scale: 4.0, speed: 0.2, inBeam: 0.2, floor: _floor(0.5, 0.5, 0.2, 0.36, 0.6)))),
  _p('caustic-burn', '聚点', LumiereFamily.caustic, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.66, 0.72, 0.4), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.2, 1.5708, -0.22, 0.2, 1.4, 0.5, 1.2, 0.3, 5.0, 0.08, 0.6, sway: LumiereSway(0.02, 9.0, 0.0)),
        _b(0.5, -0.1, 1.5708, 0.03, 0.22, 1.0, 0.6, 0.4, 0.4, 7.0, 0.08, 0.75, reach: 0.3),
      ], fog: _fog(density: 1.0), glare: _glare(x: 0.5, y: 0.65, radius: 0.05, intensity: 1.1, streak: 0.8))),
  _p('caustic-shimmer', '粼粼', LumiereFamily.caustic, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.5, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.05, 0.5, 0.02, 0.06, 0.5, 2.4, 0.4, 0.8, 0.2, 7.0, 0.08, 0.2, gobo: LumiereGobo(LumiereGoboPattern.blinds, 18.0, 0.35, 0.3)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), caustic: LumiereCausticSpec(scale: 1.4, speed: 0.8, inBeam: 0.6, floor: null))),
  _p('caustic-crystal', '晶影', LumiereFamily.caustic, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.58, 0.72, 0.44), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.26, 0.6708, 0.05, 0.01, 0.8, 0.5, 0.6, 0.3, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 12.0, 0.0), spectrum: 0.7),
        _b(0.5, 0.26, 1.1208, 0.05, 0.01, 0.8, 0.5, 0.6, 0.3, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 12.0, 0.15), spectrum: 0.7),
        _b(0.5, 0.26, 1.5708, 0.05, 0.01, 0.8, 0.5, 0.6, 0.3, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 12.0, 0.3), spectrum: 0.7),
        _b(0.5, 0.26, 2.0208, 0.05, 0.01, 0.8, 0.5, 0.6, 0.3, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 12.0, 0.45), spectrum: 0.7),
        _b(0.5, 0.26, 2.4708, 0.05, 0.01, 0.8, 0.5, 0.6, 0.3, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 12.0, 0.6), spectrum: 0.7),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.26, radius: 0.07, intensity: 1.0, streak: 0.5), caustic: LumiereCausticSpec(scale: 3.4, speed: 0.2, inBeam: 0.4, floor: _floor(0.5, 0.8, 0.3, 0.09, 0.5)))),
  _p('caustic-drift', '漂流', LumiereFamily.caustic, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.72, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.5, 1.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.4, 0.4, 1.4, 0.95, 1.0, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8, driftX: 0.004, driftY: 0.0, ambient: 0.03), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45), caustic: LumiereCausticSpec(scale: 1.0, speed: 0.08, inBeam: 0.8, floor: _floor(0.5, 0.5, 0.5, 0.4, 0.4)))),
  _p('caustic-storm', '骤光', LumiereFamily.caustic, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.46, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.004, swirl: 0.03, swirlPeriod: 12.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.22, 0.2, 1.4, 0.8, 1.0, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0), pulse: LumiereSway(0.35, 0.9, 0.0)),
      ], fog: _fog(density: 1.1), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.8, streak: 0.45), caustic: LumiereCausticSpec(scale: 3.0, speed: 1.3, inBeam: 1.0, floor: _floor(0.5, 0.82, 0.5, 0.14, 0.8)))),
  _p('optics-convex', '会聚', LumiereFamily.optics, LumiereMood.neutral, LumiereTypography.horizontal, 0.075, _region(0.5, 0.74, 0.72, 0.3), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.3, 0.0, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.3, 0.21961, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8),
        _b(-0.02, 0.4, 0.0, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.4, 0.0, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8),
        _b(-0.02, 0.5, 0.0, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.5, -0.21961, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.7, y: 0.4, radius: 0.05, intensity: 0.9, streak: 0.6))),
  _p('optics-concave', '发散', LumiereFamily.optics, LumiereMood.quiet, LumiereTypography.vertical, 0.075, _region(0.72, 0.56, 0.4, 0.72), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.32, 0.0, 0.004, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.32, -0.46365, 0.01, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8),
        _b(-0.02, 0.4, 0.0, 0.004, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.4, 0.0, 0.01, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8),
        _b(-0.02, 0.48, 0.0, 0.004, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8, reach: 0.724),
        _b(0.42, 0.48, 0.46365, 0.01, 0.008, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('optics-mirror', '反射', LumiereFamily.optics, LumiereMood.quiet, LumiereTypography.crossed, 0.07, _region(0.5, 0.34, 0.5, 0.36), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.12, 0.08, 0.70754, 0.004, 0.02, 3.0, 0.6, 1.0, 0.1, 3.0, 0.05, 0.8, reach: 0.82004),
        _b(0.5, 0.6, -0.70754, 0.004, 0.02, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.5, y: 0.6, radius: 0.05, intensity: 0.8, streak: 0.7))),
  _p('optics-refract', '折射', LumiereFamily.optics, LumiereMood.neutral, LumiereTypography.horizontal, 0.07, _region(0.72, 0.3, 0.44, 0.3), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.18, 0.05, 0.78763, 0.004, 0.02, 3.0, 0.6, 1.0, 0.1, 3.0, 0.05, 0.8, reach: 0.65498),
        _b(0.46, 0.5, 1.23493, 0.004, 0.02, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8),
        _b(0.46, 0.5, -0.78763, 0.004, 0.01, 3.0, 0.6, 0.3, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.46, y: 0.5, radius: 0.05, intensity: 0.8, streak: 0.8))),
  _p('optics-bench', '光具座', LumiereFamily.optics, LumiereMood.neutral, LumiereTypography.horizontal, 0.075, _region(0.5, 0.74, 0.72, 0.3), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.4, 0.0, 0.01, 0.05, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.532),
        _b(0.3, 0.4, 0.0, -0.06, 0.05, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.34),
        _b(0.5, 0.4, 0.0, 0.06, 0.02, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.34),
        _b(0.7, 0.4, 0.0, 0.004, 0.05, 3.0, 0.6, 0.7, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.5, y: 0.4, radius: 0.04, intensity: 0.7, streak: 0.6))),
  _p('optics-periscope', '潜望', LumiereFamily.optics, LumiereMood.neutral, LumiereTypography.vertical, 0.075, _region(0.62, 0.49, 0.4, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.8, 1.2), null, _rig(<LumiereBeamSpec>[
        _b(1.02, 0.14, 3.14159, 0.004, 0.02, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 1.172),
        _b(0.3, 0.14, 1.5708, 0.004, 0.02, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.72),
        _b(0.3, 0.84, 0.0, 0.004, 0.02, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.3, y: 0.14, radius: 0.04, intensity: 0.7, streak: 0.4))),
  _p('optics-fiber', '光纤', LumiereFamily.optics, LumiereMood.loud, LumiereTypography.crossed, 0.075, _region(0.46, 0.52, 0.6, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 380, opening: 3.0, rain: 60.0, rainSpeed: 0.3, rainSpread: 0.8, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.84, 0.2, -0.5, 0.3, 0.02, 0.9, 0.6, 1.2, 0.5, 9.0, 0.1, 0.6, pulse: LumiereSway(0.2, 2.3, 0.0)),
        _b(0.84, 0.2, -0.5, 0.08, 0.02, 1.2, 0.5, 0.9, 0.2, 3.0, 0.0, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.84, y: 0.2, radius: 0.07, intensity: 1.2, streak: 0.8))),
  _p('optics-pinhole', '暗箱', LumiereFamily.optics, LumiereMood.quiet, LumiereTypography.vertical, 0.07, _region(0.2, 0.52, 0.3, 0.7), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.4, 0.0, -0.19688, 0.3, 3.0, 0.4, 0.8, 0.3, 6.0, 0.05, 0.3, reach: 1.052),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.45, y: 0.4, radius: 0.03, intensity: 1.0, streak: 0.3))),
  _p('optics-telescope', '望远', LumiereFamily.optics, LumiereMood.loud, LumiereTypography.horizontal, 0.075, _region(0.5, 0.74, 0.72, 0.3), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.3, 0.0, 0.004, 0.02, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.5),
        _b(0.28, 0.3, 0.18179, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.57311),
        _b(0.72, 0.37, 0.0, 0.004, 0.02, 3.0, 0.6, 1.1, 0.1, 3.0, 0.05, 0.8),
        _b(-0.02, 0.5, 0.0, 0.004, 0.02, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.5),
        _b(0.28, 0.5, -0.18179, 0.004, 0.008, 3.0, 0.6, 0.9, 0.1, 3.0, 0.05, 0.8, reach: 0.57311),
        _b(0.72, 0.43, 0.0, 0.004, 0.02, 3.0, 0.6, 1.1, 0.1, 3.0, 0.05, 0.8),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.62, y: 0.4, radius: 0.05, intensity: 1.0, streak: 0.8))),
  _p('optics-raytrace', '追迹', LumiereFamily.optics, LumiereMood.loud, LumiereTypography.crossed, 0.075, _region(0.5, 0.74, 0.72, 0.3), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 180, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.05, 0.10644, 0.11466, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.26159),
        _b(0.2, 0.13408, 1.12578, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.57752),
        _b(0.35, 0.6373, -0.56704, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.30453),
        _b(0.5, 0.48447, -0.38649, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.27911),
        _b(0.65, 0.38679, -0.25966, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.26832),
        _b(0.8, 0.32304, 0.13824, 0.004, 0.012, 3.0, 0.6, 0.8, 0.1, 3.0, 0.05, 0.8, reach: 0.26231),
      ], fog: _fog(density: 0.9, tyndallBase: 0.2, scale: 2.4, driftX: 0.008, driftY: -0.04, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.05, y: 0.10644, radius: 0.05, intensity: 0.9, streak: 0.6))),
  _p('wave-slits', '双缝', LumiereFamily.wave, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.5, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.05, 0.04, 0.6, 0.6, 0.9, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), wave: LumiereWaveSpec(mode: LumiereWaveMode.slits, cx: 0.5, cy: 0.72, radius: 0.3, frequency: 5.0, speed: 0.4, strength: 0.55))),
  _p('wave-newton', '牛顿环', LumiereFamily.wave, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.4, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.06, 0.04, 0.6, 0.6, 0.6, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.7), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45), wave: LumiereWaveSpec(mode: LumiereWaveMode.rings, cx: 0.5, cy: 0.5, radius: 0.4, frequency: 5.0, speed: 0.3, strength: 0.5, shield: 0.75))),
  _p('wave-airy', '艾里斑', LumiereFamily.wave, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.72, 0.72, 0.36), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.05, 1.5708, 0.02, 0.01, 0.6, 0.6, 0.5, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), reach: 0.4),
      ], fog: _fog(density: 0.6), glare: _glare(x: 0.5, y: 0.4, radius: 0.04, intensity: 1.0, streak: 0.4), wave: LumiereWaveSpec(mode: LumiereWaveMode.airy, cx: 0.5, cy: 0.4, radius: 0.3, frequency: 3.0, speed: 0.0, strength: 0.7))),
  _p('wave-grating', '光栅', LumiereFamily.wave, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.7, 0.72, 0.38), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.01, 0.03, 2.0, 0.6, 0.9, 0.6, 7.0, 0.08, 0.75, reach: 0.32),
        _b(0.5, 0.3, 0.9308, 0.02, 0.02, 1.2, 0.6, 0.5, 0.2, 7.0, 0.08, 0.6, spectrum: 0.8),
        _b(0.5, 0.3, 1.2508, 0.02, 0.02, 1.2, 0.6, 0.65, 0.2, 7.0, 0.08, 0.6, spectrum: 0.8),
        _b(0.5, 0.3, 1.5708, 0.02, 0.02, 1.2, 0.6, 0.8, 0.2, 7.0, 0.08, 0.6),
        _b(0.5, 0.3, 1.8908, 0.02, 0.02, 1.2, 0.6, 0.65, 0.2, 7.0, 0.08, 0.6, spectrum: 0.8),
        _b(0.5, 0.3, 2.2108, 0.02, 0.02, 1.2, 0.6, 0.5, 0.2, 7.0, 0.08, 0.6, spectrum: 0.8),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.3, radius: 0.05, intensity: 0.9, streak: 0.6))),
  _p('wave-sources', '波叠', LumiereFamily.wave, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.15, 0.05, 0.8, 0.6, 0.4, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45), wave: LumiereWaveSpec(mode: LumiereWaveMode.sources, cx: 0.5, cy: 0.5, radius: 0.46, frequency: 4.0, speed: 1.2, strength: 0.6, separation: 0.14))),
  _p('wave-moire', '莫尔', LumiereFamily.wave, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.2, 0.3, 1.3, 0.6, 0.6, 0.0, 7.0, 0.08, 0.2, gobo: LumiereGobo(LumiereGoboPattern.blinds, 22.0, 0.5, 0.02)),
        _b(0.5, -0.04, 1.6308, 0.2, 0.3, 1.3, 0.6, 0.6, 0.0, 7.0, 0.08, 0.2, sway: LumiereSway(0.03, 14.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.blinds, 23.0, 0.5, -0.02)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.5, streak: 0.45))),
  _p('wave-film', '薄膜', LumiereFamily.wave, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.4, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.4, 0.3, 1.2, 0.95, 0.45, 0.6, 3.0, 0.2, 0.2, sway: LumiereSway(0.15, 13.0, 0.0), spectrum: 1.0),
      ], fog: _fog(density: 0.7), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), wave: LumiereWaveSpec(mode: LumiereWaveMode.rings, cx: 0.5, cy: 0.4, radius: 0.3, frequency: 1.6, speed: 0.6, strength: 0.25))),
  _p('wave-polar', '偏振', LumiereFamily.wave, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.7, 0.72, 0.36), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.36, 0.0, 0.02, 0.14, 3.0, 0.6, 0.8, 0.2, 7.0, 0.08, 0.4, reach: 0.952),
        _b(0.575, 0.36, 0.0, 0.02, 0.14, 3.0, 0.6, 0.7, 0.2, 7.0, 0.08, 0.4, pulse: LumiereSway(0.9, 6.0, 0.0)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('wave-standing', '驻波', LumiereFamily.wave, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(-0.02, 0.26, 0.0, 0.004, 0.01, 3.0, 0.6, 0.7, 0.6, 4.0, 0.08, 0.8, pulse: LumiereSway(0.6, 1.2, 0.0)),
        _b(-0.02, 0.34, 0.0, 0.004, 0.01, 3.0, 0.6, 0.7, 0.6, 4.0, 0.08, 0.8, pulse: LumiereSway(0.6, 1.2, 0.33333)),
        _b(-0.02, 0.42, 0.0, 0.004, 0.01, 3.0, 0.6, 0.7, 0.6, 4.0, 0.08, 0.8, pulse: LumiereSway(0.6, 1.2, 0.66667)),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('wave-holo', '全息', LumiereFamily.wave, LumiereMood.loud, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.4, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.3, 0.3, 1.3, 0.8, 0.8, 0.3, 7.0, 0.08, 0.3, sway: LumiereSway(0.1, 10.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.lattice, 24.0, 0.7, 0.15), spectrum: 0.8),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.6, streak: 0.45), wave: LumiereWaveSpec(mode: LumiereWaveMode.rings, cx: 0.5, cy: 0.5, radius: 0.5, frequency: 8.0, speed: 1.0, strength: 0.15))),
  _p('botany-sprout', '萌芽', LumiereFamily.botany, LumiereMood.quiet, LumiereTypography.vertical, 0.08, _region(0.5, 0.44, 0.72, 0.6), _cam(0.03, 0.0, 0.004), 1.7, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.011, driftX: -0.003, driftY: -0.012, swirl: 0.018, swirlPeriod: 11.0, twinkle: 0.55, ambient: 0.012, gain: 1.2), _particles(count: 6, sizeMin: 0.05, sizeMax: 0.12, driftX: -0.004, driftY: -0.002, swirl: 0.01, swirlPeriod: 16.0, twinkle: 0.2, ambient: 0.015, gain: 0.25), LumiereLineArt.custom, _star(stars: 300, opening: 3.6, rain: 50.0, rainSpeed: 0.16, rainSpread: 0.25, brightness: 0.85), _decay(0.75, 1.2), 0.28, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.05, 1.5708, 0.075, 0.07, 1.2, 0.7, 0.95, 0.5, 6.0, 0.06, 0.7, sway: LumiereSway(0.008, 15.0, 0.2)),
        _b(0.5, -0.05, 1.5708, 0.26, 0.0, 0.75, 0.95, 0.42, 0.85, 30.0, 0.04, 0.3),
      ], fog: _fog(density: 0.9, tyndallBase: 0.14, scale: 2.0, driftX: -0.006, driftY: -0.03, warp: 1.1, ambient: 0.025), glare: _glare(x: 0.5, y: -0.01, radius: 0.1, intensity: 0.9, streak: 0.35))),
  _p('botany-veins', '叶脉', LumiereFamily.botany, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.72, 0.72, 0.36), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.15, -0.05, 1.1, 0.12, 0.12, 1.4, 0.6, 0.9, 0.5, 6.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.15, y: -0.02, radius: 0.14, intensity: 0.8, streak: 0.45))),
  _p('botany-canopy', '林冠', LumiereFamily.botany, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 300, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.008, driftY: 0.006, swirl: 0.03, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 90.0, rainSpeed: 0.22, rainSpread: 1.2, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.25, -0.05, 1.45, 0.08, 0.08, 1.3, 0.6, 0.85, 0.5, 6.0, 0.08, 0.75, sway: LumiereSway(0.03, 6.0, 0.0), gobo: LumiereGobo(LumiereGoboPattern.leaves, 9.0, 0.5, 0.14)),
        _b(0.48, -0.05, 1.55, 0.08, 0.08, 1.3, 0.6, 0.85, 0.5, 6.0, 0.08, 0.75, sway: LumiereSway(0.03, 7.0, 0.3), gobo: LumiereGobo(LumiereGoboPattern.leaves, 9.0, 0.5, 0.14)),
        _b(0.7, -0.05, 1.65, 0.08, 0.08, 1.3, 0.6, 0.85, 0.5, 6.0, 0.08, 0.75, sway: LumiereSway(0.03, 8.0, 0.6), gobo: LumiereGobo(LumiereGoboPattern.leaves, 9.0, 0.5, 0.14)),
      ], fog: _fog(density: 1.1, driftX: 0.008), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('botany-fern', '蕨卷', LumiereFamily.botany, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.62, 0.5, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.8, 1.2), null, _rig(<LumiereBeamSpec>[
        _b(0.3, -0.04, 1.5708, 0.08, 0.05, 0.8, 0.6, 0.85, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.3, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.2, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('botany-seed', '种子', LumiereFamily.botany, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.38, 0.72, 0.4), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.04, 0.02, 1.2, 0.6, 0.8, 0.6, 7.0, 0.08, 0.9, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.7, ambient: 0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.6, streak: 0.45))),
  _p('botany-bloom', '绽放', LumiereFamily.botany, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.42, 0.26, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.0), reach: 0.45),
        _b(0.5, 0.42, 1.3072, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.16667), reach: 0.45),
        _b(0.5, 0.42, 2.3544, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.33333), reach: 0.45),
        _b(0.5, 0.42, 3.40159, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.5), reach: 0.45),
        _b(0.5, 0.42, 4.44879, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.66667), reach: 0.45),
        _b(0.5, 0.42, 5.49599, 0.12, 0.01, 0.6, 0.7, 0.55, 0.5, 7.0, 0.08, 0.4, sway: LumiereSway(0.05, 10.0, 0.83333), reach: 0.45),
      ], fog: _fog(density: 0.9), glare: _glare(x: 0.5, y: 0.42, radius: 0.1, intensity: 1.2, streak: 0.4))),
  _p('botany-vine', '藤旋', LumiereFamily.botany, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.36, 0.5, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.72, -0.04, 1.5708, 0.07, 0.05, 0.8, 0.6, 0.9, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.72, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.2, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.72, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('botany-chloro', '叶绿', LumiereFamily.botany, LumiereMood.quiet, LumiereTypography.crossed, 0.085, _region(0.5, 0.5, 0.5, 0.5), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.2, 0.3, 0.8, 0.9, 0.6, 0.6, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.7), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45), caustic: LumiereCausticSpec(scale: 6.0, speed: 0.12, inBeam: 0.3, floor: _floor(0.5, 0.45, 0.2, 0.36, 0.35)))),
  _p('botany-formula', '光合式', LumiereFamily.botany, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 220, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.012, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.32, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('botany-pollen', '花粉', LumiereFamily.botany, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.7, _particles(count: 360, sizeMin: 0.006, sizeMax: 0.022, driftX: 0.012, driftY: -0.006, swirl: 0.04, swirlPeriod: 10.0, twinkle: 0.4, ambient: 0.02, gain: 1.6), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 40.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.2, -0.05, 1.15, 0.14, 0.16, 1.5, 0.6, 1.0, 0.5, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.2, -0.04, 1.15, 0.3, 0.05, 0.6, 0.9, 0.3, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(density: 1.0, driftX: 0.012, driftY: -0.01), glare: _glare(x: 0.2, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('astral-eclipse', '日食', LumiereFamily.astral, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.7, 0.72, 0.4), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.57762, 0.37842, 0.3, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 9.0, 0.0)),
        _b(0.51802, 0.46676, 1.3472, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 10.0, 0.16667)),
        _b(0.4404, 0.42835, 2.3944, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 11.0, 0.33333)),
        _b(0.42238, 0.30158, 3.44159, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 12.0, 0.5)),
        _b(0.48198, 0.21324, 4.48879, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 13.0, 0.66667)),
        _b(0.5596, 0.25165, 5.53599, 0.14, 0.04, 0.35, 0.8, 0.7, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 14.0, 0.83333)),
      ], fog: _fog(density: 0.8, tyndallBase: 0.2, scale: 2.4, driftX: 0.004, driftY: -0.01, warp: 0.9, ambient: 0.02), glare: _glare(x: 0.55661, y: 0.24674, radius: 0.05, intensity: 1.3, streak: 0.9))),
  _p('astral-orbit', '轨道', LumiereFamily.astral, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.74, 0.72, 0.32), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.05, 0.05, 0.8, 0.6, 0.45, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), reach: 0.4),
      ], fog: _fog(density: 0.6, ambient: 0.015), glare: _glare(x: 0.5, y: 0.42, radius: 0.05, intensity: 1.0, streak: 0.5))),
  _p('astral-trail', '星轨', LumiereFamily.astral, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.36, 0.54, 0.44, 0.6), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(0.5, 1.8), null, _rig(<LumiereBeamSpec>[
        _b(0.72, -0.04, 1.5708, 0.04, 0.05, 0.8, 0.6, 0.35, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.5, ambient: 0.01), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('astral-sextant', '六分仪', LumiereFamily.astral, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.52, 0.66, 0.72, 0.4), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.85, -0.05, 2.2, 0.05, 0.03, 1.4, 0.6, 0.9, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.85, y: -0.02, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('astral-constellation', '星座', LumiereFamily.astral, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.42, 0.66, 0.6, 0.4), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.06, 0.05, 0.8, 0.6, 0.4, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.6, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.4, streak: 0.45))),
  _p('astral-corona', '日冕', LumiereFamily.astral, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.62, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.55971, 0.14955, 0.3, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 9.0, 0.0)),
        _b(0.51386, 0.21751, 1.3472, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 10.0, 0.16667)),
        _b(0.45415, 0.18796, 2.3944, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 11.0, 0.33333)),
        _b(0.44029, 0.09045, 3.44159, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 12.0, 0.5)),
        _b(0.48614, 0.02249, 4.48879, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 13.0, 0.66667)),
        _b(0.54585, 0.05204, 5.53599, 0.14, 0.04, 0.6, 0.8, 0.9, 0.7, 12.0, 0.08, 0.3, sway: LumiereSway(0.04, 14.0, 0.83333)),
      ], fog: _fog(density: 1.0, tyndallBase: 0.15, scale: 2.4, driftX: 0.004, driftY: -0.02, warp: 0.9, ambient: 0.03), glare: _glare(x: 0.5, y: 0.12, radius: 0.16, intensity: 1.3, streak: 0.7))),
  _p('astral-moon', '月光', LumiereFamily.astral, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.38, 0.54, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.82, 0.12, 2.1, 0.12, 0.08, 1.4, 0.8, 0.75, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0), tint: const <double>[0.72, 0.82, 1.0]),
      ], fog: _fog(density: 1.2, driftX: -0.01, driftY: 0.0, warp: 1.3, ambient: 0.035), glare: _glare(x: 0.82, y: 0.12, radius: 0.1, intensity: 0.8, streak: 0.2))),
  _p('astral-nebula', '星云', LumiereFamily.astral, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.4, 0.45, -0.6, 0.6, 0.1, 0.8, 1.0, 0.5, 0.6, 3.0, 0.08, 0.2, sway: LumiereSway(0.2, 20.0, 0.0), spectrum: 0.7),
        _b(0.6, 0.45, 2.4, 0.6, 0.1, 0.8, 1.0, 0.4, 0.6, 3.0, 0.08, 0.2, sway: LumiereSway(0.2, 23.0, 0.5), spectrum: 0.7),
      ], fog: _fog(density: 1.4, scale: 1.6, driftX: 0.006, driftY: 0.002, warp: 1.6, ambient: 0.06), glare: _glare(x: 0.5, y: 0.45, radius: 0.08, intensity: 0.7, streak: 0.2))),
  _p('astral-armillary', '浑天', LumiereFamily.astral, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.1), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.95, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.2, 0.85, 26.0, 0.05, 0.4, sway: LumiereSway(0.02, 17.0, 0.3)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('astral-meteor', '流星', LumiereFamily.astral, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 2.0, _particles(count: 160, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 620, opening: 3.2, rain: 60.0, rainSpeed: 0.6, rainSpread: 1.8, brightness: 1.2), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.95, -0.02, 2.5, 0.01, 0.006, 0.6, 0.6, 0.9, 0.2, 7.0, 0.08, 0.8, pulse: LumiereSway(0.7, 2.2, 0.0), reach: 0.5),
        _b(0.75, 0.03, 2.5, 0.01, 0.006, 0.6, 0.6, 0.9, 0.2, 7.0, 0.08, 0.8, pulse: LumiereSway(0.7, 2.9, 0.3), reach: 0.6),
        _b(0.55, 0.08, 2.5, 0.01, 0.006, 0.6, 0.6, 0.9, 0.2, 7.0, 0.08, 0.8, pulse: LumiereSway(0.7, 3.6, 0.6), reach: 0.7),
      ], fog: _fog(density: 0.7, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('stage-spot', '独光', LumiereFamily.stage, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.14, 0.02, 0.75315, 0.08, 0.03, 1.3, 0.55, 1.0, 0.4, 6.0, 0.08, 0.6, sway: LumiereSway(0.02, 12.0, 0.0)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.14, y: 0.02, radius: 0.08, intensity: 0.9, streak: 0.5))),
  _p('stage-cross', '交叉', LumiereFamily.stage, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.06, 0.02, 0.65432, 0.08, 0.03, 1.3, 0.55, 1.0, 0.4, 6.0, 0.08, 0.6, sway: LumiereSway(0.03, 9.0, 0.0)),
        _b(0.94, 0.02, 2.48727, 0.08, 0.03, 1.3, 0.55, 1.0, 0.4, 6.0, 0.08, 0.6, sway: LumiereSway(0.03, 9.0, 0.5)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 0.56, radius: 0.06, intensity: 0.6, streak: 0.6))),
  _p('stage-search', '探照', LumiereFamily.stage, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.44, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.15, 1.02, -1.5708, 0.035, 0.03, 1.4, 0.5, 0.8, 0.3, 5.0, 0.08, 0.6, sway: LumiereSway(0.45, 7.0, 0.0)),
        _b(0.38, 1.02, -1.5708, 0.035, 0.03, 1.4, 0.5, 0.8, 0.3, 5.0, 0.08, 0.6, sway: LumiereSway(0.45, 8.3, 0.27)),
        _b(0.62, 1.02, -1.5708, 0.035, 0.03, 1.4, 0.5, 0.8, 0.3, 5.0, 0.08, 0.6, sway: LumiereSway(0.45, 9.6, 0.54)),
        _b(0.85, 1.02, -1.5708, 0.035, 0.03, 1.4, 0.5, 0.8, 0.3, 5.0, 0.08, 0.6, sway: LumiereSway(0.45, 10.9, 0.81)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('stage-footlight', '脚光', LumiereFamily.stage, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.46, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.25, 1.03, -1.5708, 0.22, 0.08, 0.7, 0.9, 0.6, 0.4, 10.0, 0.08, 0.3, tint: const <double>[1.0, 0.8, 0.6]),
        _b(0.5, 1.03, -1.5708, 0.22, 0.08, 0.7, 0.9, 0.6, 0.4, 10.0, 0.08, 0.3, tint: const <double>[1.0, 0.8, 0.6]),
        _b(0.75, 1.03, -1.5708, 0.22, 0.08, 0.7, 0.9, 0.6, 0.4, 10.0, 0.08, 0.3, tint: const <double>[1.0, 0.8, 0.6]),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.03, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('stage-backlight', '逆光', LumiereFamily.stage, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.5, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.5, 0.5, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.0)),
        _b(0.5, 0.5, 1.5472, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.16667)),
        _b(0.5, 0.5, 2.5944, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.33333)),
        _b(0.5, 0.5, 3.64159, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.5)),
        _b(0.5, 0.5, 4.68879, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.66667)),
        _b(0.5, 0.5, 5.73599, 0.12, 0.02, 0.8, 0.7, 0.6, 0.6, 10.0, 0.08, 0.4, sway: LumiereSway(0.05, 11.0, 0.83333)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 0.5, radius: 0.22, intensity: 1.2, streak: 0.8))),
  _p('stage-pinspot', '针光', LumiereFamily.stage, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 0.02, 1.5708, 0.03, 0.01, 1.3, 0.55, 0.9, 0.4, 6.0, 0.08, 0.9),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('stage-strobe', '频闪', LumiereFamily.stage, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(1.4, 0.6), null, _rig(<LumiereBeamSpec>[
        _b(0.1, 0.02, 0.73626, 0.08, 0.03, 1.3, 0.55, 0.55, 0.4, 6.0, 0.08, 0.6, pulse: LumiereSway(0.95, 0.5, 0.0)),
        _b(0.36, 0.02, 1.20224, 0.08, 0.03, 1.3, 0.55, 0.55, 0.4, 6.0, 0.08, 0.6, pulse: LumiereSway(0.95, 0.5, 0.25)),
        _b(0.64, 0.02, 1.93936, 0.08, 0.03, 1.3, 0.55, 0.55, 0.4, 6.0, 0.08, 0.6, pulse: LumiereSway(0.95, 0.5, 0.5)),
        _b(0.9, 0.02, 2.40534, 0.08, 0.03, 1.3, 0.55, 0.55, 0.4, 6.0, 0.08, 0.6, pulse: LumiereSway(0.95, 0.5, 0.75)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 0.02, radius: 0.2, intensity: 0.6, streak: 0.4))),
  _p('stage-curtain', '幕缝', LumiereFamily.stage, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.3, 0.66), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.01, 0.04, 1.6, 0.5, 0.9, 0.3, 7.0, 0.08, 0.7),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.02), glare: _glare(x: 0.5, y: -0.02, radius: 0.08, intensity: 0.8, streak: 0.5))),
  _p('stage-laser', '激光', LumiereFamily.stage, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.4, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 200, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.lamps, null, _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 1.02, -2.1208, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.0)),
        _b(0.5, 1.02, -1.9008, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.08)),
        _b(0.5, 1.02, -1.6808, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.16)),
        _b(0.5, 1.02, -1.4608, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.24)),
        _b(0.5, 1.02, -1.2408, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.32)),
        _b(0.5, 1.02, -1.0208, 0.002, 0.004, 2.0, 0.3, 1.2, 0.0, 7.0, 0.08, 0.9, sway: LumiereSway(0.25, 4.5, 0.4)),
      ], fog: _fog(density: 1.4, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.5, y: 1.0, radius: 0.06, intensity: 1.0, streak: 0.6))),
  _p('stage-projector', '放映', LumiereFamily.stage, LumiereMood.neutral, LumiereTypography.vertical, 0.085, _region(0.62, 0.5, 0.44, 0.58), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 380, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.03, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.8), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, null, _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.12, 0.4, 0.05, 0.2, 0.02, 1.8, 0.4, 1.0, 0.5, 9.0, 0.08, 0.4, pulse: LumiereSway(0.05, 0.12, 0.0)),
      ], fog: _fog(density: 1.25, tyndallBase: 0.08, scale: 2.0, driftX: 0.01, driftY: -0.015, warp: 1.1, ambient: 0.035), glare: _glare(x: 0.12, y: 0.4, radius: 0.05, intensity: 1.0, streak: 0.4))),
  _p('motes-dust', '浮尘', LumiereFamily.motes, LumiereMood.quiet, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 420, sizeMin: 0.003, sizeMax: 0.012, driftX: 0.002, driftY: -0.004, swirl: 0.035, swirlPeriod: 14.0, twinkle: 0.5, ambient: 0.015, gain: 1.6), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.7, 1.4), null, _rig(<LumiereBeamSpec>[
        _b(0.15, -0.05, 1.05, 0.1, 0.1, 1.5, 0.6, 0.8, 0.4, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8, ambient: 0.015), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-firefly', '萤火', LumiereFamily.motes, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 90, sizeMin: 0.008, sizeMax: 0.022, driftX: 0.003, driftY: -0.003, swirl: 0.06, swirlPeriod: 11.0, twinkle: 0.9, ambient: 0.55, gain: 0.8), _particles(count: 14, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.7, ambient: 0.12, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.05, 0.05, 0.8, 0.6, 0.15, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.6, ambient: 0.02), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-smoke', '烟缕', LumiereFamily.motes, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 140, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(-0.05, 0.55, -0.08, 0.18, 0.3, 1.6, 0.7, 0.42, 0.2, 7.0, 0.08, 0.3),
      ], fog: _fog(density: 1.5, tyndallBase: 0.05, scale: 1.8, driftX: 0.004, driftY: -0.06, warp: 1.8, ambient: 0.05), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-embers', '飞烬', LumiereFamily.motes, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.44, 0.72, 0.46), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 380, sizeMin: 0.003, sizeMax: 0.01, driftX: 0.004, driftY: -0.07, swirl: 0.03, swirlPeriod: 5.0, twinkle: 0.8, ambient: 0.1, gain: 1.8), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.4, 0.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, 1.05, -1.5708, 0.35, 0.3, 0.6, 0.9, 0.8, 0.6, 8.0, 0.08, 0.3, pulse: LumiereSway(0.2, 1.3, 0.0), tint: const <double>[1.0, 0.55, 0.3]),
      ], fog: _fog(density: 1.1, driftY: -0.05), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-snow', '光雪', LumiereFamily.motes, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.5, 0.5, 0.5, 0.62), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 460, sizeMin: 0.003, sizeMax: 0.012, driftX: 0.003, driftY: 0.035, swirl: 0.02, swirlPeriod: 8.0, twinkle: 0.3, ambient: 0.15, gain: 1.0), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 60.0, rainSpeed: 0.12, rainSpread: 1.8, brightness: 0.7), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.2, 0.2, 0.8, 0.9, 0.5, 0.6, 7.0, 0.08, 0.3, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8, driftY: 0.01), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-bokeh', '散景', LumiereFamily.motes, LumiereMood.neutral, LumiereTypography.horizontal, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 120, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 34, sizeMin: 0.06, sizeMax: 0.2, driftX: 0.008, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.3, ambient: 0.1, gain: 0.5), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.0, 1.0), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.6, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(density: 0.8), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-mist', '晨雾', LumiereFamily.motes, LumiereMood.quiet, LumiereTypography.vertical, 0.085, _region(0.36, 0.42, 0.44, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 120, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.01, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.custom, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(0.6, 1.6), null, _rig(<LumiereBeamSpec>[
        _b(0.7, 0.62, -2.8, 0.5, 0.3, 1.2, 1.0, 0.55, 0.3, 7.0, 0.08, 0.2),
      ], fog: _fog(density: 1.5, tyndallBase: 0.1, scale: 1.2, driftX: 0.02, driftY: 0.0, warp: 0.6, ambient: 0.05), glare: _glare(x: 0.7, y: 0.62, radius: 0.16, intensity: 0.5, streak: 0.08))),
  _p('motes-swarm', '光群', LumiereFamily.motes, LumiereMood.loud, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 460, sizeMin: 0.003, sizeMax: 0.012, driftX: 0.0, driftY: 0.0, swirl: 0.14, swirlPeriod: 6.0, twinkle: 0.6, ambient: 0.08, gain: 1.6), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.3, 0.7), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.8, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
        _b(0.5, -0.04, 1.5708, 0.3, 0.05, 0.6, 0.9, 0.25, 0.8, 24.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-dissolve', '化尘', LumiereFamily.motes, LumiereMood.neutral, LumiereTypography.crossed, 0.085, _region(0.5, 0.54, 0.72, 0.5), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 380, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.02, swirl: 0.04, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.5), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 420, opening: 3.2, rain: 30.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(2.2, 0.3), null, _rig(<LumiereBeamSpec>[
        _b(0.5, -0.04, 1.5708, 0.09, 0.05, 0.8, 0.6, 0.7, 0.6, 7.0, 0.08, 0.75, sway: LumiereSway(0.012, 13.0, 0.0)),
      ], fog: _fog(), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
  _p('motes-aurora', '极光', LumiereFamily.motes, LumiereMood.loud, LumiereTypography.horizontal, 0.085, _region(0.5, 0.62, 0.72, 0.4), _cam(0.035, 0.0, -0.006), 1.0, _particles(count: 260, sizeMin: 0.004, sizeMax: 0.013, driftX: 0.004, driftY: -0.01, swirl: 0.02, swirlPeriod: 9.0, twinkle: 0.5, ambient: 0.015, gain: 1.3), _particles(count: 9, sizeMin: 0.05, sizeMax: 0.15, driftX: 0.006, driftY: -0.002, swirl: 0.012, swirlPeriod: 14.0, twinkle: 0.2, ambient: 0.02, gain: 0.3), LumiereLineArt.standard, _star(stars: 560, opening: 3.2, rain: 20.0, rainSpeed: 0.22, rainSpread: 0.35, brightness: 1.0), _decay(1.2, 0.8), null, _rig(<LumiereBeamSpec>[
        _b(0.2, -0.1, 1.6708, 0.06, 0.16, 0.7, 0.8, 0.7, 0.9, 30.0, 0.3, 0.2, sway: LumiereSway(0.12, 8.0, 0.0), tint: const <double>[0.6, 1.0, 0.8], spectrum: 0.5),
        _b(0.4, -0.1, 1.6708, 0.06, 0.16, 0.7, 0.8, 0.7, 0.9, 30.0, 0.3, 0.2, sway: LumiereSway(0.12, 9.7, 0.2), tint: const <double>[0.6, 1.0, 0.8], spectrum: 0.5),
        _b(0.6, -0.1, 1.6708, 0.06, 0.16, 0.7, 0.8, 0.7, 0.9, 30.0, 0.3, 0.2, sway: LumiereSway(0.12, 11.4, 0.4), tint: const <double>[0.6, 1.0, 0.8], spectrum: 0.5),
        _b(0.8, -0.1, 1.6708, 0.06, 0.16, 0.7, 0.8, 0.7, 0.9, 30.0, 0.3, 0.2, sway: LumiereSway(0.12, 13.1, 0.6), tint: const <double>[0.6, 1.0, 0.8], spectrum: 0.5),
      ], fog: _fog(density: 0.9, ambient: 0.03), glare: _glare(x: 0.5, y: 0.0, radius: 0.12, intensity: 0.9, streak: 0.45))),
];

LumiereProfile lumiereProfileOf(String kind) {
  for (final LumiereProfile p in kLumiereProfiles) {
    if (p.kind == kind) return p;
  }
  return kLumiereProfiles.first;
}

List<LumiereProfile> lumiereFamilyProfiles(LumiereFamily family) =>
    kLumiereProfiles.where((LumiereProfile p) => p.family == family).toList(growable: false);

// ---------------------------------------------------------------------------
// 节目层：镜头规划 / 选角 / 转场
// ---------------------------------------------------------------------------

class LumiereParams {
  const LumiereParams({
    this.maxShotDuration = 7,
    this.maxLinesPerShot = 2,
    this.longLine = 3.6,
    this.bridgeGap = 4,
  });

  final double maxShotDuration;
  final int maxLinesPerShot;
  final double longLine;
  final double bridgeGap;
}

const LumiereParams kLumiereParams = LumiereParams();
const int kLumiereRecent = 3;
const List<LumiereFamily> kLumiereBridgeFamilies = <LumiereFamily>[
  LumiereFamily.motes,
  LumiereFamily.astral,
  LumiereFamily.zenith,
];

List<LumiereMood>? lumiereMoodsForEnergy(double energy) {
  if (energy < .33) return const <LumiereMood>[LumiereMood.quiet, LumiereMood.neutral];
  if (energy < .66) return null;
  return const <LumiereMood>[LumiereMood.neutral, LumiereMood.loud];
}

const Map<String, List<LumiereMood>> kLumiereMoodsByKind = <String, List<LumiereMood>>{
  'chorus': <LumiereMood>[LumiereMood.loud, LumiereMood.neutral],
  'lift': <LumiereMood>[LumiereMood.loud, LumiereMood.neutral],
  'verse': <LumiereMood>[LumiereMood.quiet, LumiereMood.neutral],
  'breath': <LumiereMood>[LumiereMood.quiet, LumiereMood.neutral],
  'outro': <LumiereMood>[LumiereMood.quiet],
};

class LumiereLine {
  const LumiereLine({
    required this.index,
    required this.start,
    required this.end,
    required this.text,
    this.words = const <KaraokeWordTiming>[],
  });

  final int index;
  final double start;
  final double end;
  final String text;
  final List<KaraokeWordTiming> words;

  double get duration => math.max(0, end - start);
}

List<LumiereLine> lumiereLinesFrom(KaraokeLyrics lyrics) {
  final List<LumiereLine> out = <LumiereLine>[];
  for (int i = 0; i < lyrics.lines.length; i++) {
    final KaraokeLyricLine line = lyrics.lines[i];
    if (line.text.trim().isEmpty) continue;
    out.add(LumiereLine(
      index: i,
      start: line.startMs / 1000.0,
      end: line.endMs / 1000.0,
      text: line.text,
      words: line.words,
    ));
  }
  return out;
}

class LumiereParagraph {
  const LumiereParagraph({
    required this.index,
    required this.start,
    required this.end,
    required this.lines,
  });

  final int index;
  final double start;
  final double end;
  final List<LumiereLine> lines;
}

/// 蓝本的段落来自歌曲结构分析；这里用行间静默切段（>= [gap] 秒视为新段），
/// 属于近似（见文件末尾未还原项）。
List<LumiereParagraph> lumiereParagraphs(List<LumiereLine> lines, {double gap = 1.6}) {
  final List<LumiereParagraph> out = <LumiereParagraph>[];
  List<LumiereLine> current = <LumiereLine>[];
  void flush() {
    if (current.isEmpty) return;
    out.add(LumiereParagraph(
      index: out.length,
      start: current.first.start,
      end: current.map((LumiereLine l) => l.end).reduce(math.max),
      lines: List<LumiereLine>.unmodifiable(current),
    ));
    current = <LumiereLine>[];
  }

  for (final LumiereLine line in lines) {
    if (current.isNotEmpty && line.start - current.last.end >= gap) flush();
    current.add(line);
  }
  flush();
  return out;
}

/// 短行两两合组（蓝本 program.ts groupLines）。
List<List<LumiereLine>> lumiereGroupLines(
  List<LumiereLine> lines, {
  LumiereParams params = kLumiereParams,
}) {
  final List<List<LumiereLine>> out = <List<LumiereLine>>[];
  List<LumiereLine> group = <LumiereLine>[];
  for (final LumiereLine line in lines) {
    if (group.isEmpty) {
      group.add(line);
      continue;
    }
    final bool lastLong = group.length == 1 && group.first.duration >= params.longLine;
    final bool canMerge = !lastLong &&
        line.duration < params.longLine &&
        group.length < params.maxLinesPerShot &&
        line.end - group.first.start <= params.maxShotDuration;
    if (canMerge) {
      group.add(line);
    } else {
      out.add(List<LumiereLine>.unmodifiable(group));
      group = <LumiereLine>[line];
    }
  }
  if (group.isNotEmpty) out.add(List<LumiereLine>.unmodifiable(group));
  return out;
}

class LumiereShot {
  LumiereShot({
    required this.index,
    required this.paragraphIndex,
    required this.start,
    required this.end,
    required this.lines,
    required this.bridge,
  });

  final int index;
  final int paragraphIndex;
  final double start;
  final double end;
  final List<LumiereLine> lines;
  final bool bridge;
  LumiereProfile? profile;
  LumiereTransition? transition;

  double get duration => math.max(.05, end - start);
}

List<LumiereShot> lumierePlanShots(
  List<LumiereParagraph> paragraphs, {
  LumiereParams params = kLumiereParams,
}) {
  final List<LumiereShot> out = <LumiereShot>[];
  for (int pi = 0; pi < paragraphs.length; pi++) {
    final LumiereParagraph paragraph = paragraphs[pi];
    // 段尾用下一段起点，段间长静默才能落成间奏镜头。
    final double paragraphNext = pi + 1 < paragraphs.length
        ? math.max(paragraph.end, paragraphs[pi + 1].start)
        : paragraph.end;
    final List<List<LumiereLine>> groups = lumiereGroupLines(paragraph.lines, params: params);
    if (groups.isEmpty) {
      if (paragraph.end - paragraph.start > 0) {
        out.add(LumiereShot(
          index: out.length,
          paragraphIndex: paragraph.index,
          start: paragraph.start,
          end: paragraph.end,
          lines: const <LumiereLine>[],
          bridge: true,
        ));
      }
      continue;
    }
    for (int g = 0; g < groups.length; g++) {
      final List<LumiereLine> group = groups[g];
      final double start = g == 0 ? math.min(paragraph.start, group.first.start) : group.first.start;
      final double lyricEnd = group.map((LumiereLine l) => l.end).reduce(math.max);
      final double nextStart =
          g + 1 < groups.length ? groups[g + 1].first.start : paragraphNext;
      if (nextStart - lyricEnd >= params.bridgeGap) {
        final double end = lyricEnd + .6;
        out.add(LumiereShot(
          index: out.length,
          paragraphIndex: paragraph.index,
          start: start,
          end: end,
          lines: group,
          bridge: false,
        ));
        out.add(LumiereShot(
          index: out.length,
          paragraphIndex: paragraph.index,
          start: end,
          end: nextStart,
          lines: const <LumiereLine>[],
          bridge: true,
        ));
      } else {
        out.add(LumiereShot(
          index: out.length,
          paragraphIndex: paragraph.index,
          start: start,
          end: math.max(nextStart, lyricEnd),
          lines: group,
          bridge: false,
        ));
      }
    }
  }
  return out;
}

/// 确定性随机（蓝本 createVisualizerRng：FNV-1a 种子 + mulberry32）。
class LumiereRng {
  LumiereRng(String seed) : _state = _fnv1a(seed);

  int _state;

  static int _fnv1a(String seed) {
    int hash = 0x811c9dc5;
    for (final int unit in seed.codeUnits) {
      hash ^= unit & 0xff;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash == 0 ? 0x9e3779b9 : hash;
  }

  static int _imul(int a, int b) => (a * b) & 0xffffffff;

  double next() {
    _state = (_state + 0x6d2b79f5) & 0xffffffff;
    int t = _imul(_state ^ (_state >>> 15), 1 | _state);
    t = ((t + _imul(t ^ (t >>> 7), 61 | t)) & 0xffffffff) ^ t;
    t &= 0xffffffff;
    return ((t ^ (t >>> 14)) & 0xffffffff) / 4294967296.0;
  }
}

/// 选角（蓝本 program.ts castShot）。[recent] 为最近已用光位（新→旧）。
LumiereProfile lumiereCastShot({
  required String seed,
  required int paragraphIndex,
  required double energy,
  List<LumiereProfile> recent = const <LumiereProfile>[],
  String? lineKind,
  List<LumiereProfile>? pool,
}) {
  final List<LumiereProfile> all = pool ?? kLumiereProfiles;
  final List<LumiereMood>? moods = kLumiereMoodsByKind[lineKind] ?? lumiereMoodsForEnergy(energy);
  List<LumiereProfile> candidates = all;
  if (moods == null) {
    candidates = candidates
        .where((LumiereProfile p) =>
            kLumiereBridgeFamilies.contains(p.family) && p.mood != LumiereMood.loud)
        .toList();
  } else {
    candidates = candidates.where((LumiereProfile p) => moods.contains(p.mood)).toList();
  }
  final List<String> recentKinds =
      recent.take(kLumiereRecent).map((LumiereProfile p) => p.kind).toList();
  final List<LumiereProfile> fresh =
      candidates.where((LumiereProfile p) => !recentKinds.contains(p.kind)).toList();
  if (fresh.isNotEmpty) candidates = fresh;
  if (candidates.length > kLumiereRecent && recent.isNotEmpty) {
    final LumiereFamily lastFamily = recent.first.family;
    final List<LumiereProfile> offFamily =
        candidates.where((LumiereProfile p) => p.family != lastFamily).toList();
    if (offFamily.isNotEmpty) candidates = offFamily;
  }
  if (candidates.isEmpty) candidates = all;
  final LumiereRng rng = LumiereRng('$seed:$paragraphIndex:cast');
  return candidates[(rng.next() * candidates.length).floor().clamp(0, candidates.length - 1)];
}

enum LumiereTransitionKind { lightsOut, flareCut, focusPull }

const List<LumiereTransitionKind> kLumiereTransitionKinds = <LumiereTransitionKind>[
  LumiereTransitionKind.lightsOut,
  LumiereTransitionKind.flareCut,
  LumiereTransitionKind.focusPull,
];

class LumiereTransition {
  const LumiereTransition({required this.kind, required this.start, required this.duration});

  final LumiereTransitionKind kind;
  final double start;
  final double duration;

  double get end => start + duration;
}

double lumiereTransitionDuration(LumiereTransitionKind kind, double gap) {
  if (kind == LumiereTransitionKind.focusPull) {
    return math.max(.6, math.min(.35, gap * .5));
  }
  return math.max(1.1, math.min(.5, gap * .6));
}

double lumiereTransitionEnterClamp(LumiereTransitionKind kind) {
  if (kind == LumiereTransitionKind.focusPull) return .3;
  return .4;
}

LumiereTransitionKind lumiereChooseTransition(
  String seed,
  int paragraphIndex,
  LumiereTransitionKind? previous,
) {
  final List<LumiereTransitionKind> choices = kLumiereTransitionKinds
      .where((LumiereTransitionKind k) => k != previous)
      .toList(growable: false);
  int hash = 0;
  for (final int unit in '$seed:$paragraphIndex:transition'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return choices[hash.abs() % choices.length];
}

class LumiereTransitionFrame {
  const LumiereTransitionFrame({required this.alpha, required this.scale, required this.blur});

  final double alpha;
  final double scale;
  final double blur;
}

double _smoothStep01(double t) {
  final double x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

double _easeInOutCubic(double t) {
  final double x = t.clamp(0.0, 1.0);
  return x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3).toDouble() / 2;
}

LumiereTransitionFrame lumiereResolveTransitionFrame(LumiereTransitionKind kind, double progress) {
  final double p = progress.clamp(0.0, 1.0);
  final double near = 1 - _smoothStep01(p);
  switch (kind) {
    case LumiereTransitionKind.lightsOut:
      return LumiereTransitionFrame(alpha: 1 - near, scale: 1, blur: 0);
    case LumiereTransitionKind.flareCut:
      return LumiereTransitionFrame(
        alpha: 1 - .35 * near * near,
        scale: 1 + .03 * near,
        blur: 7 * near * near,
      );
    case LumiereTransitionKind.focusPull:
      return LumiereTransitionFrame(
        alpha: 1,
        scale: 1 + .015 * near,
        blur: 12 * near,
      );
  }
}

// ---------------------------------------------------------------------------
// 音频：一阶低通（蓝本 lumiereAudio.ts）
// ---------------------------------------------------------------------------

const double kLumiereAttack = .06;
const double kLumiereRelease = .25;

class LumiereAudioSmoother {
  double bass = 0;
  double treble = 0;
  double power = 0;
  int? _lastMs;

  void reset() {
    bass = 0;
    treble = 0;
    power = 0;
    _lastMs = null;
  }

  static double _norm(double value) {
    if (!value.isFinite || value <= 0) return 0;
    if (value <= 1) return value;
    final double scaled = value / 255.0;
    return scaled > 1 ? 1 : scaled;
  }

  static double _approach(double current, double target, double dt) {
    final double tau = target > current ? kLumiereAttack : kLumiereRelease;
    final double step = 1 - math.exp(-math.max(0, dt) / tau);
    return current + (target - current) * step;
  }

  /// [nowMs] 与蓝本一致按毫秒推进；首帧 dt 记为 1 秒以直接落到目标值。
  void sample(
    FoliaEnvelopeSnapshot? snapshot, {
    required int nowMs,
    required bool paused,
  }) {
    if (paused || snapshot == null) {
      bass = 0;
      treble = 0;
      power = 0;
      _lastMs = nowMs;
      return;
    }
    final double dt = _lastMs == null || nowMs <= _lastMs!
        ? 1.0
        : math.min(.1, (nowMs - _lastMs!) / 1000.0);
    _lastMs = nowMs;
    bass = _approach(bass, _norm(snapshot.bass), dt);
    treble = _approach(treble, _norm(snapshot.brightness), dt);
    power = _approach(power, _norm(snapshot.energy), dt);
  }
}

double lumiereAudioLift(double bass) => 1 + .15 * math.pow(math.max(0, bass), 1.5).toDouble();

double lumiereOscillate(LumiereSway? sway, double time) {
  if (sway == null) return 0;
  final double period = math.max(sway.period, .001);
  return sway.amplitude * math.sin((time / period + sway.phase) * math.pi * 2);
}

// ---------------------------------------------------------------------------
// 场景层：转场 / 增益 / 光束解析（蓝本 scene.ts + light/rig.ts）
// ---------------------------------------------------------------------------

const double kLumiereHandoff = .9;
const double kLumiereGlareMove = 1.6;
const int kLumiereMaxBeams = 6;
const List<double> kLumiereUnlitCool = <double>[.62, .68, .8];
const List<double> kLumiereChampagne = <double>[1, .86, .62];

List<double> _mix3(List<double> a, List<double> b, double t) {
  final double k = t.clamp(0.0, 1.0);
  return <double>[
    a[0] + (b[0] - a[0]) * k,
    a[1] + (b[1] - a[1]) * k,
    a[2] + (b[2] - a[2]) * k,
  ];
}

List<double> _normalizePeak(List<double> c) {
  final double peak = math.max(c[0], math.max(c[1], c[2]));
  if (peak <= 1e-4) return c;
  return <double>[c[0] / peak, c[1] / peak, c[2] / peak];
}

List<double> _rgbOf(Color color) => <double>[color.r, color.g, color.b];

class LumierePalette {
  LumierePalette({
    required this.light,
    required this.lit,
    required this.unlit,
    required this.glare,
  });

  final List<double> light;
  final List<double> lit;
  final List<double> unlit;
  final List<double> glare;

  static LumierePalette fromTheme(FoliaTheme theme, {double themeMix = .3}) {
    final List<double> accent = _rgbOf(theme.accent);
    final List<double> primary = _rgbOf(theme.primary);
    final List<double> secondary = _rgbOf(theme.secondaryColor);
    final List<double> light = _normalizePeak(
      _mix3(_mix3(kLumiereChampagne, accent, .18), accent, themeMix),
    );
    final List<double> warmLit = _mix3(light, const <double>[1, 1, 1], .2);
    final List<double> glowPrimary = _mix3(primary, const <double>[1, 1, 1], .2);
    final List<double> glowSecondary = _mix3(secondary, const <double>[1, 1, 1], .2);
    return LumierePalette(
      light: light,
      lit: _mix3(warmLit, glowPrimary, themeMix),
      unlit: _mix3(
        _mix3(light, kLumiereUnlitCool, .55),
        _mix3(glowSecondary, kLumiereUnlitCool, .35),
        themeMix,
      ),
      glare: _mix3(_mix3(light, accent, .35), const <double>[1, 1, 1], .1),
    );
  }
}

class LumiereResolvedBeam {
  LumiereResolvedBeam({
    required this.ox,
    required this.oy,
    required this.dx,
    required this.dy,
    required this.halfWidth,
    required this.tanSpread,
    required this.softness,
    required this.length,
    required this.intensity,
    required this.streaks,
    required this.streakFreq,
    required this.streakPhase,
    required this.color,
    required this.core,
    required this.goboPattern,
    required this.goboFrequency,
    required this.goboDuty,
    required this.goboPhase,
    required this.spectrum,
    required this.reach,
  });

  final double ox;
  final double oy;
  final double dx;
  final double dy;
  final double halfWidth;
  final double tanSpread;
  final double softness;
  final double length;
  final double intensity;
  final double streaks;
  final double streakFreq;
  final double streakPhase;
  final List<double> color;
  final double core;
  final int goboPattern;
  final double goboFrequency;
  final double goboDuty;
  final double goboPhase;
  final double spectrum;
  final double reach;
}

const Map<LumiereGoboPattern, int> kLumiereGoboIds = <LumiereGoboPattern, int>{
  LumiereGoboPattern.blinds: 1,
  LumiereGoboPattern.cross: 2,
  LumiereGoboPattern.lattice: 3,
  LumiereGoboPattern.leaves: 4,
};

const Map<LumiereWaveMode, int> kLumiereWaveIds = <LumiereWaveMode, int>{
  LumiereWaveMode.rings: 1,
  LumiereWaveMode.slits: 2,
  LumiereWaveMode.sources: 3,
  LumiereWaveMode.airy: 4,
};

double lumiereRevealFactor(LumiereBeamSpec beam, double? local) {
  if (beam.reveal == null || local == null) return 1;
  final double reveal = math.max(beam.reveal!, 1e-3);
  return .06 + .94 * _smoothStep01(local / reveal);
}

List<LumiereResolvedBeam> lumiereResolveBeams(
  LumiereLightRig rig, {
  required double aspect,
  required double time,
  double? local,
  required double driveIntensity,
  required double driveBass,
  required List<double> lightColor,
}) {
  final List<LumiereResolvedBeam> out = <LumiereResolvedBeam>[];
  for (final LumiereBeamSpec beam in rig.beams) {
    final double sway = lumiereOscillate(beam.sway, time);
    final double angle = beam.angle + sway;
    final double pulse = beam.pulse == null ? 1 : 1 + lumiereOscillate(beam.pulse, time);
    final double intensity =
        beam.intensity * pulse * driveIntensity * lumiereAudioLift(driveBass);
    if (intensity <= 0) continue;
    final List<double> tint = beam.tint ?? const <double>[1, 1, 1];
    final LumiereGobo? gobo = beam.gobo;
    out.add(LumiereResolvedBeam(
      ox: beam.x * aspect,
      oy: beam.y,
      dx: math.cos(angle),
      dy: math.sin(angle),
      halfWidth: beam.width / 2,
      tanSpread: math.tan(beam.spread),
      softness: beam.softness,
      length: beam.length * lumiereRevealFactor(beam, local),
      intensity: intensity,
      streaks: beam.streaks,
      streakFreq: beam.streakFreq,
      streakPhase: time * beam.streakSpeed,
      color: <double>[
        tint[0] * lightColor[0],
        tint[1] * lightColor[1],
        tint[2] * lightColor[2],
      ],
      core: beam.core,
      goboPattern: gobo == null ? 0 : (kLumiereGoboIds[gobo.pattern] ?? 0),
      goboFrequency: gobo?.frequency ?? 0,
      goboDuty: gobo?.duty ?? .5,
      goboPhase: gobo == null ? 0 : gobo.drift * time,
      spectrum: beam.spectrum,
      reach: beam.reach ?? 0,
    ));
  }
  out.sort((LumiereResolvedBeam a, LumiereResolvedBeam b) => b.intensity.compareTo(a.intensity));
  return out;
}

class LumiereShotState {
  const LumiereShotState({
    required this.index,
    required this.paragraphIndex,
    required this.local,
    required this.sinceShot,
    required this.intensity,
    required this.enter,
    required this.exit,
    required this.ignite,
    required this.boost,
    required this.handoff,
    required this.glareK,
    required this.fogScale,
    required this.glareScale,
    required this.duration,
  });

  final int index;
  final int paragraphIndex;
  final double local;
  final double sinceShot;
  final double intensity;
  final double enter;
  final double exit;
  final double ignite;
  final double boost;
  final double handoff;
  final double glareK;
  final double fogScale;
  final double glareScale;
  final double duration;
}

LumiereShotState lumiereShotState({
  required LumiereShot shot,
  required double time,
  required double audioPower,
  required double audioBass,
  required double fogDensity,
  required double response,
  required bool opening,
  required double ignition,
  double boost = 0,
  double burstCap = .45,
}) {
  final double local = time - shot.start;
  final double sinceShot = math.max(0, local);
  final double enter = opening
      ? _smoothStep01((local - ignition + .4) / 1.6)
      : 1;
  final double ignite = opening && local >= ignition ? 1.8 * math.exp(-(local - ignition) / .35) : 0;
  final double clampedBoost = math.min(boost, burstCap);
  final LumiereTransition? transition = shot.transition;
  final double exit = transition == null
      ? 1
      : 1 - _smoothStep01((time - transition.start) / math.max(transition.duration, .05));
  final double intensity = enter * exit;
  final double handoff = shot.index > 0 ? _smoothStep01(sinceShot / kLumiereHandoff) : 1;
  final double glareK = shot.index > 0 ? _easeInOutCubic(sinceShot / kLumiereGlareMove) : 1;
  final double fogScale = fogDensity *
      (1 + clampedBoost * .5) *
      (1 + .2 * math.min(1, audioPower * response));
  final double glareScale = intensity * (1 + clampedBoost * 1.5 + ignite);
  return LumiereShotState(
    index: shot.index,
    paragraphIndex: shot.paragraphIndex,
    local: local,
    sinceShot: sinceShot,
    intensity: intensity,
    enter: enter,
    exit: exit,
    ignite: ignite,
    boost: clampedBoost,
    handoff: handoff,
    glareK: glareK,
    fogScale: fogScale,
    glareScale: glareScale,
    duration: shot.duration,
  );
}

// ---------------------------------------------------------------------------
// 文字层：逐字时间 / 点亮 / 闪光（蓝本 text/reveal.ts）
// ---------------------------------------------------------------------------

class LumiereGlyphTiming {
  const LumiereGlyphTiming(this.start, this.end);
  final double start;
  final double end;
}

List<LumiereGlyphTiming> lumiereBuildGlyphTimings(LumiereLine line) {
  final List<LumiereGlyphTiming> out = <LumiereGlyphTiming>[];
  void add(String text, int startMs, int endMs) {
    for (final FoliaSyllable syllable in syllablesForWord(text, startMs, endMs)) {
      out.add(LumiereGlyphTiming(syllable.startMs / 1000.0, syllable.endMs / 1000.0));
    }
  }

  if (line.words.isEmpty) {
    add(line.text, (line.start * 1000).round(), (line.end * 1000).round());
    return out;
  }
  for (final KaraokeWordTiming word in line.words) {
    add(word.text, word.startMs, word.endMs);
  }
  return out;
}

double lumiereGlyphProgress(double time, LumiereGlyphTiming timing) {
  final double span = math.max(timing.end - timing.start, .08);
  return ((time - timing.start) / span).clamp(0.0, 1.0);
}

double lumiereFlashEnvelope(double age) {
  if (age <= 0) return 0;
  if (age < .15) return _smoothStep01(age / .15);
  return math.exp(-(age - .15) / .5);
}


// ---------------------------------------------------------------------------
// 渲染层：单 pass 光场 + 逐字歌词 + 粒子 / 取景框
// ---------------------------------------------------------------------------

const String _kLumiereShaderAsset = 'shaders/lumiere_light_field.frag';

// 每束 6 个 vec4；uniform 起始偏移见 shaders/lumiere_light_field.frag:23-27。
const int _kLumiereBeamBase = 66;
const int _kLumiereBeamStride = 24;

Color _lumiereColor(List<double> rgb, {double alpha = 1}) => Color.fromARGB(
      (alpha.clamp(0.0, 1.0) * 255).round(),
      (rgb[0].clamp(0.0, 1.0) * 255).round(),
      (rgb[1].clamp(0.0, 1.0) * 255).round(),
      (rgb[2].clamp(0.0, 1.0) * 255).round(),
    );

/// One frame's worth of scene values, already resolved from profile + audio.
class LumiereSceneFrame {
  const LumiereSceneFrame({
    required this.width,
    required this.height,
    required this.time,
    required this.alpha,
    required this.fog,
    required this.fogScale,
    required this.glare,
    required this.glareScale,
    required this.caustic,
    required this.wave,
    required this.textRegion,
    required this.shield,
    required this.lightColor,
    required this.glareColor,
    required this.beams,
  });

  final double width;
  final double height;
  final double time;
  final double alpha;
  final LumiereFogSpec fog;
  final double fogScale;
  final LumiereGlareSpec glare;
  final double glareScale;
  final LumiereCausticSpec? caustic;
  final LumiereWaveSpec? wave;
  final LumiereRegion textRegion;
  final double shield;
  final List<double> lightColor;
  final List<double> glareColor;
  final List<LumiereResolvedBeam> beams;
}

/// Fills the 210 floats of `shaders/lumiere_light_field.frag` in declaration
/// order (flat offsets, tight packing).
void lumiereApplyUniforms(ui.FragmentShader shader, LumiereSceneFrame f) {
  void v4(int at, double a, double b, double c, double d) {
    shader.setFloat(at, a);
    shader.setFloat(at + 1, b);
    shader.setFloat(at + 2, c);
    shader.setFloat(at + 3, d);
  }

  // uSize / uFrame
  shader.setFloat(0, f.width);
  shader.setFloat(1, f.height);
  v4(2, f.width, f.height, f.time, f.beams.length.toDouble());
  // uScene
  v4(6, f.alpha, 0, 0, 0);
  // uFogA / uFogB / uFogColor
  v4(10, f.fog.density, f.fog.tyndallBase, f.fog.scale, f.fog.warp);
  v4(14, f.fog.driftX, f.fog.driftY, f.fog.ambient * f.fogScale, f.fog.octaves.toDouble());
  v4(18, f.lightColor[0], f.lightColor[1], f.lightColor[2], 1);
  // uGlare / uGlareB / uGlareColor
  v4(22, f.glare.x, f.glare.y, f.glare.radius, f.glare.intensity * f.glareScale);
  v4(26, f.glare.streak, 0, 0, 0);
  v4(30, f.glareColor[0], f.glareColor[1], f.glareColor[2], 1);
  // uDark: Folia 恒为 0（蓝本在暗场里给底色，这里由画布自己铺）
  v4(34, 0, 0, 0, 0);

  final LumiereCausticSpec? caustic = f.caustic;
  v4(
    38,
    caustic?.scale ?? 0,
    caustic?.speed ?? 0,
    caustic?.inBeam ?? 0,
    caustic == null ? 0 : 1,
  );
  final LumiereCausticFloor? floor = caustic?.floor;
  v4(42, floor?.cx ?? 0, floor?.cy ?? 0, floor?.rx ?? 0, floor?.ry ?? 0);
  v4(46, floor?.strength ?? 0, 0, 0, 0);

  final LumiereWaveSpec? wave = f.wave;
  v4(
    50,
    wave == null ? 0 : (kLumiereWaveIds[wave.mode] ?? 0).toDouble(),
    wave?.frequency ?? 0,
    wave?.speed ?? 0,
    wave?.strength ?? 0,
  );
  v4(
    54,
    wave?.cx ?? .5,
    wave?.cy ?? .5,
    wave?.radius ?? 0,
    wave?.separation ?? 0,
  );
  // uShield: 文字区中心 + 半宽半高（shader 里归一化后 smoothstep）
  v4(
    58,
    f.textRegion.cx,
    f.textRegion.cy,
    f.textRegion.w * .5,
    f.textRegion.h * .5,
  );
  v4(62, f.shield, 0, 0, 0);

  for (int i = 0; i < kLumiereMaxBeams; i++) {
    final int base = _kLumiereBeamBase + i * _kLumiereBeamStride;
    if (i >= f.beams.length) {
      for (int k = 0; k < _kLumiereBeamStride; k++) {
        shader.setFloat(base + k, 0);
      }
      continue;
    }
    final LumiereResolvedBeam beam = f.beams[i];
    v4(base, beam.ox, beam.oy, beam.dx, beam.dy);
    v4(base + 4, beam.halfWidth, beam.tanSpread, beam.softness, beam.length);
    v4(base + 8, beam.intensity, beam.streaks, beam.streakFreq, beam.streakPhase);
    v4(base + 12, beam.color[0], beam.color[1], beam.color[2], beam.core);
    v4(base + 16, beam.goboPattern.toDouble(), beam.goboFrequency, beam.goboDuty, beam.goboPhase);
    v4(base + 20, beam.spectrum, beam.reach, 0, 0);
  }
}

/// A laid-out lyric glyph: two cached painters (unlit / lit) plus its origin.
class LumiereGlyphBox {
  const LumiereGlyphBox({
    required this.unlit,
    required this.lit,
    required this.offset,
    required this.progress,
    required this.flash,
    required this.size,
  });

  final TextPainter unlit;
  final TextPainter lit;
  final Offset offset;
  final double progress;
  final double flash;
  final Size size;
}

// 蓝本 lumiereDarkField.ts 的常量。
// 暗场颜色 = 主题背景色 × 0.06；亮主题（亮度 > 0.18）alpha 保底 0.94。
const double _kLumiereDarkFieldShade = 0.06;
const double _kLumiereBrightBackgroundLuminance = 0.18;
const double _kLumiereBrightDarkFieldFloor = 0.94;

/// 蓝本默认 darkField（DEFAULT_LUMIERE_SCENE_TUNING.darkField）。
const double _kLumiereDarkFieldDefault = 0.75;

/// 蓝本 resolveLumiereDarkField 的等价物。
/// 颜色 = 主题背景色 × 0.06；亮主题 alpha 取 max(darkField, 0.94)，
/// 暗主题 alpha = darkField。亮度用蓝本的线性加权和
/// （0.2126R + 0.7152G + 0.0722B），不是 Flutter 的 computeLuminance。
({Color color, double alpha}) lumiereDarkField(
  Color background,
  double darkField,
) {
  final double r = background.r;
  final double g = background.g;
  final double b = background.b;
  final double luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final Color color = Color.fromARGB(
    255,
    (r * _kLumiereDarkFieldShade * 255).round(),
    (g * _kLumiereDarkFieldShade * 255).round(),
    (b * _kLumiereDarkFieldShade * 255).round(),
  );
  final double alpha = luminance > _kLumiereBrightBackgroundLuminance
      ? math.max(darkField, _kLumiereBrightDarkFieldFloor)
      : darkField;
  return (color: color, alpha: alpha);
}

class LumiereStagePainter extends CustomPainter {
  LumiereStagePainter({
    required this.program,
    required this.frame,
    required this.profile,
    required this.palette,
    required this.glyphs,
    required this.backdrop,
    required this.intensity,
    required this.time,
    this.darkField = _kLumiereDarkFieldDefault,
  });

  final ui.FragmentProgram? program;
  final LumiereSceneFrame frame;
  final LumiereProfile profile;
  final LumierePalette palette;
  final List<LumiereGlyphBox> glyphs;
  final Color backdrop;
  final double intensity;
  final double time;
  final double darkField;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // 1) 暗场底：蓝本 lumiereDarkField.ts 的 resolveLumiereDarkField。
    // 主题背景色 × 0.06，亮主题 alpha 保底 0.94（lumisynth 的
    // 「绘光始终在暗场里」）。之前直接用主题背景当底，浅色模式下
    // #F5F5F4 的浅底把光束 / 取景框 / 线稿 / 粒子全洗掉，舞台
    // 只剩灰渐变 + 大字（A 有光、B 无光就是这么来的）。
    final ({Color color, double alpha}) field =
        lumiereDarkField(backdrop, darkField);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          <Color>[
            Color.alphaBlend(
              field.color.withValues(alpha: field.alpha),
              const Color(0xFF000000),
            ),
            const Color(0xFF05060A),
          ],
        ),
    );

    // 2) 光场：单 pass fragment shader（不可用时退回程序化光束）
    final ui.FragmentProgram? shaderProgram = program;
    if (shaderProgram != null) {
      final ui.FragmentShader shader = shaderProgram.fragmentShader();
      lumiereApplyUniforms(shader, frame);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = shader
          ..blendMode = BlendMode.plus,
      );
    } else {
      _paintBeamFallback(canvas, size);
    }

    // 3) 光尘 / 前景粒子（dot / bokeh / streak 的近似）
    _paintParticles(canvas, size, profile.motes, .55);
    final LumiereParticles? front = profile.front;
    if (front != null) _paintParticles(canvas, size, front, .8);

    // 4) 取景框与量角器光环（路径绘制）
    _paintFrame(canvas, size);

    // 5) 歌词逐字
    _paintGlyphs(canvas, size);
  }

  void _paintBeamFallback(Canvas canvas, Size size) {
    final double h = size.height;
    final Paint paint = Paint()..blendMode = BlendMode.plus;
    for (final LumiereResolvedBeam beam in frame.beams) {
      final double len = beam.length * h;
      if (len <= 0 || beam.intensity <= 0) continue;
      final Offset origin = Offset(beam.ox * frame.height, beam.oy * frame.height);
      final Offset tip = origin + Offset(beam.dx, beam.dy) * len;
      final double halfWidth = math.max(beam.halfWidth * h + beam.tanSpread * len, 1.5);
      final Offset normal = Offset(-beam.dy, beam.dx);
      final Path path = Path()
        ..moveTo(origin.dx + normal.dx * halfWidth, origin.dy + normal.dy * halfWidth)
        ..lineTo(tip.dx + normal.dx * halfWidth * 1.8, tip.dy + normal.dy * halfWidth * 1.8)
        ..lineTo(tip.dx - normal.dx * halfWidth * 1.8, tip.dy - normal.dy * halfWidth * 1.8)
        ..lineTo(origin.dx - normal.dx * halfWidth, origin.dy - normal.dy * halfWidth)
        ..close();
      final Color color = _lumiereColor(beam.color, alpha: .55);
      paint.shader = ui.Gradient.linear(
        origin,
        tip,
        <Color>[color, color.withValues(alpha: 0)],
      );
      canvas.drawPath(path, paint);
    }
  }

  void _paintParticles(Canvas canvas, Size size, LumiereParticles spec, double baseAlpha) {
    if (spec.count <= 0) return;
    final int count = math.min(spec.count, 96);
    final Paint paint = Paint();
    for (int i = 0; i < count; i++) {
      final double seedX = _lumiereHash(i * 2.17 + .5);
      final double seedY = _lumiereHash(i * 5.31 + 1.7);
      final double twinkle = .35 + .65 * _lumiereHash(i * 9.73 + time * spec.twinkle);
      double x = (seedX + spec.driftX * time) % 1.0;
      double y = (seedY + spec.driftY * time) % 1.0;
      if (x < 0) x += 1;
      if (y < 0) y += 1;
      if (spec.swirl > 0) {
        final double angle = time / math.max(spec.swirlPeriod, .001) * math.pi * 2 + seedX * 6.28;
        x += math.cos(angle) * spec.swirl;
        y += math.sin(angle) * spec.swirl;
      }
      final double radius = (spec.sizeMin + (spec.sizeMax - spec.sizeMin) * _lumiereHash(i * 3.77)) *
          size.height * .0018;
      final double alpha = (spec.ambient + baseAlpha * .25) * twinkle * spec.gain;
      paint.color = _lumiereColor(palette.light, alpha: alpha.clamp(0.0, 1.0) * intensity);
      canvas.drawCircle(Offset(x * size.width, y * size.height), math.max(radius, .4), paint);
    }
  }

  void _paintFrame(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _lumiereColor(palette.light, alpha: .10 * intensity);
    final double inset = size.shortestSide * .06;
    canvas.drawRect(rect.deflate(inset), line);

    // 量角器光环：只在光学/衍射族出现（蓝本 protractorHalo）。
    final bool halo = profile.family == LumiereFamily.optics ||
        profile.family == LumiereFamily.wave ||
        profile.family == LumiereFamily.astral;
    if (!halo) return;
    final Offset center = Offset(size.width * profile.region.cx, size.height * profile.region.cy);
    final double radius = size.shortestSide * .26;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _lumiereColor(palette.light, alpha: .18 * intensity);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -.2, math.pi * 1.4, false, arc);
    for (int i = 0; i <= 24; i++) {
      final double a = -.2 + math.pi * 1.4 * i / 24;
      final double len = i % 6 == 0 ? 7 : 3.5;
      canvas.drawLine(
        center + Offset(math.cos(a), math.sin(a)) * radius,
        center + Offset(math.cos(a), math.sin(a)) * (radius + len),
        arc,
      );
    }
  }

  void _paintGlyphs(Canvas canvas, Size size) {
    // bloom：蓝本是 4 级降采样阈值模糊，这里用一次 ImageFilter.blur 叠加近似。
    final List<LumiereGlyphBox> litGlyphs = glyphs
        .where((LumiereGlyphBox g) => g.progress > 0)
        .toList(growable: false);
    if (litGlyphs.isNotEmpty && intensity > 0) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()
          ..blendMode = BlendMode.plus
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: math.max(1.2, size.shortestSide * .006),
            sigmaY: math.max(1.2, size.shortestSide * .006),
            tileMode: TileMode.decal,
          ),
      );
      for (final LumiereGlyphBox glyph in litGlyphs) {
        glyph.lit.paint(canvas, glyph.offset);
      }
      canvas.restore();
    }

    for (final LumiereGlyphBox glyph in glyphs) {
      glyph.unlit.paint(canvas, glyph.offset);
      if (glyph.progress <= 0) continue;
      if (glyph.progress >= 1) {
        glyph.lit.paint(canvas, glyph.offset);
        continue;
      }
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(glyph.offset.dx, glyph.offset.dy, glyph.size.width * glyph.progress, glyph.size.height),
      );
      glyph.lit.paint(canvas, glyph.offset);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant LumiereStagePainter oldDelegate) => true;
}

double _lumiereHash(double x) {
  final double v = math.sin(x * 127.1) * 43758.5453;
  return v - v.floor();
}


// ---------------------------------------------------------------------------
// 舞台 widget：时钟 / 音频平滑 / 镜头调度 / 逐字布局缓存
// ---------------------------------------------------------------------------

class LumiereStageWidget extends StatefulWidget {
  const LumiereStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<LumiereStageWidget> createState() => _LumiereStageState();
}

/// One line's laid-out glyphs. Built once per (line, size, font) and reused.
class _LumiereLineLayout {
  _LumiereLineLayout({
    required this.unlit,
    required this.lit,
    required this.offsets,
    required this.sizes,
    required this.timings,
    required this.box,
  });

  final List<TextPainter> unlit;
  final List<TextPainter> lit;
  final List<Offset> offsets;
  final List<Size> sizes;
  final List<LumiereGlyphTiming> timings;
  final Size box;
}

class _LumiereStageState extends State<LumiereStageWidget>
    with SingleTickerProviderStateMixin {
  // 进程内只加载一次；后端不支持时保持 null，绘制退回程序化光束。
  static ui.FragmentProgram? _programCache;

  ui.FragmentProgram? _program;
  bool _loadRequested = false;

  StreamSubscription<AudioAnalysisFrame>? _analysisSub;
  AudioAnalysisFrame? _latestAnalysis;
  final LumiereAudioSmoother _audio = LumiereAudioSmoother();

  late final Ticker _ticker;

  static const int _maxBackwardJumpMs = 1500;
  int _anchorMs = 0;
  int _anchorWallMs = 0;
  int _lastRawMs = -1;
  int? _pendingBackwardRawMs;

  // 节目单缓存（歌词对象或抽屉调参变化时重建）。
  KaraokeLyrics? _cachedLyrics;
  String _cachedPlanKey = '';
  List<LumiereShot> _shots = const <LumiereShot>[];
  final Map<String, _LumiereLineLayout> _layoutCache =
      <String, _LumiereLineLayout>{};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    _ticker.start();
    _analysisSub = widget.stage.analysis.listen((frame) {
      _latestAnalysis = frame;
    });
    _ensureProgram();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _analysisSub?.cancel();
    for (final _LumiereLineLayout layout in _layoutCache.values) {
      for (final TextPainter p in layout.unlit) {
        p.dispose();
      }
      for (final TextPainter p in layout.lit) {
        p.dispose();
      }
    }
    _layoutCache.clear();
    super.dispose();
  }

  void _ensureProgram() {
    if (_program != null || _loadRequested) return;
    final ui.FragmentProgram? cached = _programCache;
    if (cached != null) {
      _program = cached;
      return;
    }
    _loadRequested = true;
    unawaited(_loadProgram());
  }

  Future<void> _loadProgram() async {
    try {
      final ui.FragmentProgram program =
          await ui.FragmentProgram.fromAsset(_kLumiereShaderAsset);
      _programCache = program;
      if (mounted) setState(() => _program = program);
    } catch (_) {
      // 该后端没有运行时着色器（如 GLES）：光场退回程序化光束。
    }
  }

  int _effectiveNowMs() {
    final int raw = widget.stage.positionNow().inMilliseconds;
    final int wall = DateTime.now().millisecondsSinceEpoch;
    if (raw != _lastRawMs) {
      _lastRawMs = raw;
      final int backwardJump = _anchorMs - raw;
      if (backwardJump <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (_pendingBackwardRawMs == null) {
        _pendingBackwardRawMs = raw;
      } else if (raw >= _pendingBackwardRawMs! &&
          raw - _pendingBackwardRawMs! <= _maxBackwardJumpMs) {
        _anchorMs = raw;
        _anchorWallMs = wall;
        _pendingBackwardRawMs = null;
      } else if (raw > _anchorMs) {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      } else {
        _pendingBackwardRawMs = null;
        _anchorMs = raw;
        _anchorWallMs = wall;
      }
    }
    if (!widget.stage.playingNow()) return _anchorMs;
    return _anchorMs + (wall - _anchorWallMs);
  }

  // 节目单：段落 → 镜头 → 光位 / 转场，全部用确定性种子。
  void _ensurePlan(KaraokeLyrics lyrics) {
    final t = widget.stage.bGroupTunings;
    final maxShotDuration = t.d('lumiere', 'maxShotDuration', 7.0);
    final maxLinesPerShot = t.d('lumiere', 'maxLinesPerShot', 2.0).round();
    final longLine = t.d('lumiere', 'longLine', 3.6);
    final bridgeGap = t.d('lumiere', 'bridgeGap', 4.0);
    final planKey = '$maxShotDuration|$maxLinesPerShot|$longLine|$bridgeGap';
    if (identical(_cachedLyrics, lyrics) &&
        _cachedPlanKey == planKey &&
        _shots.isNotEmpty) {
      return;
    }
    _cachedLyrics = lyrics;
    _cachedPlanKey = planKey;
    for (final _LumiereLineLayout layout in _layoutCache.values) {
      for (final TextPainter p in layout.unlit) {
        p.dispose();
      }
      for (final TextPainter p in layout.lit) {
        p.dispose();
      }
    }
    _layoutCache.clear();

    final List<LumiereLine> lines = lumiereLinesFrom(lyrics);
    final List<LumiereParagraph> paragraphs = lumiereParagraphs(lines);
    final List<LumiereShot> shots = lumierePlanShots(
      paragraphs,
      params: LumiereParams(
        maxShotDuration: maxShotDuration,
        maxLinesPerShot: maxLinesPerShot,
        longLine: longLine,
        bridgeGap: bridgeGap,
      ),
    );
    final String seed = widget.stage.songId;
    final double energy = _latestAnalysis?.bands.bass ?? 0;
    final List<LumiereProfile> recent = <LumiereProfile>[];
    LumiereTransitionKind? previousKind;
    for (int i = 0; i < shots.length; i++) {
      final LumiereShot shot = shots[i];
      shot.profile = lumiereCastShot(
        seed: seed,
        paragraphIndex: shot.paragraphIndex,
        energy: energy,
        recent: List<LumiereProfile>.unmodifiable(recent),
        pool: shot.bridge
            ? kLumiereProfiles
                .where((LumiereProfile p) =>
                    kLumiereBridgeFamilies.contains(p.family))
                .toList(growable: false)
            : null,
      );
      if (i > 0) {
        final LumiereShot prev = shots[i - 1];
        final double gap = shot.start - prev.end;
        final LumiereTransitionKind kind =
            lumiereChooseTransition(seed, shot.paragraphIndex, previousKind);
        final double duration = lumiereTransitionDuration(kind, gap);
        shot.transition = LumiereTransition(
          kind: kind,
          start: math.max(prev.end, shot.start - duration),
          duration: duration,
        );
        previousKind = kind;
      }
      recent.add(shot.profile!);
      if (recent.length > kLumiereRecent) recent.removeAt(0);
    }
    _shots = shots;
  }

  LumiereShot _shotAt(double time) {
    LumiereShot current = _shots.first;
    for (final LumiereShot shot in _shots) {
      if (shot.start <= time) {
        current = shot;
      } else {
        break;
      }
    }
    return current;
  }

  TextStyle _baseStyle(double fontSize, List<double> color, double opacity) {
    final FoliaLyricsFontSettings font = widget.stage.lyricsFont;
    final List<String> families = _lumiereFontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    return TextStyle(
      fontSize: fontSize * font.fontScale,
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: font.fontWeight == null
          ? FontWeight.w500
          : FontWeight(font.fontWeight!),
      height: 1.12,
      letterSpacing: fontSize * .04,
      color: _lumiereColor(color, alpha: opacity * font.lyricsOpacity),
    );
  }

  List<FoliaSyllable> _syllables(LumiereLine line) {
    if (line.words.isEmpty) {
      return syllablesForWord(
        line.text,
        (line.start * 1000).round(),
        (line.end * 1000).round(),
      );
    }
    final List<FoliaSyllable> out = <FoliaSyllable>[];
    for (final KaraokeWordTiming word in line.words) {
      out.addAll(syllablesForWord(word.text, word.startMs, word.endMs));
    }
    return out;
  }

  _LumiereLineLayout _layoutLine(
    LumiereLine line,
    double fontSize,
    double maxWidth,
    LumierePalette palette,
  ) {
    final String key =
        '${line.index}|${line.text}|${fontSize.toStringAsFixed(2)}|${maxWidth.round()}';
    final _LumiereLineLayout? cached = _layoutCache[key];
    if (cached != null) return cached;

    final List<FoliaSyllable> syllables = _syllables(line);
    final List<LumiereGlyphTiming> timings = lumiereBuildGlyphTimings(line);
    final List<TextPainter> unlit = <TextPainter>[];
    final List<TextPainter> lit = <TextPainter>[];
    final List<Offset> offsets = <Offset>[];
    final List<Size> sizes = <Size>[];

    double x = 0;
    double y = 0;
    double rowHeight = 0;
    double widest = 0;
    for (int i = 0; i < syllables.length; i++) {
      final String text = syllables[i].text;
      final TextPainter a = TextPainter(
        text: TextSpan(
          text: text,
          style: _baseStyle(fontSize, palette.unlit, .62),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final TextPainter b = TextPainter(
        text: TextSpan(
          text: text,
          style: _baseStyle(fontSize, palette.lit, 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final Size size = Size(a.width, math.max(a.height, b.height));
      if (x > 0 && x + size.width > maxWidth) {
        x = 0;
        y += rowHeight;
        rowHeight = 0;
      }
      offsets.add(Offset(x, y));
      sizes.add(size);
      rowHeight = math.max(rowHeight, size.height);
      x += size.width;
      widest = math.max(widest, x);
      unlit.add(a);
      lit.add(b);
      if (i >= timings.length) break;
    }

    final _LumiereLineLayout layout = _LumiereLineLayout(
      unlit: unlit,
      lit: lit,
      offsets: offsets,
      sizes: sizes,
      timings: timings,
      box: Size(widest, y + rowHeight),
    );
    _layoutCache[key] = layout;
    return layout;
  }

  List<LumiereGlyphBox> _buildGlyphs(
    List<LumiereLine> lines,
    double time,
    double fontSize,
    double maxWidth,
    LumierePalette palette,
    Offset center,
    double transitionBlur,
  ) {
    final List<_LumiereLineLayout> layouts = <_LumiereLineLayout>[];
    double totalHeight = 0;
    for (final LumiereLine line in lines) {
      final _LumiereLineLayout layout =
          _layoutLine(line, fontSize, maxWidth, palette);
      layouts.add(layout);
      totalHeight += layout.box.height + fontSize * .28;
    }
    final List<LumiereGlyphBox> out = <LumiereGlyphBox>[];
    double top = center.dy - totalHeight * .5;
    for (int li = 0; li < lines.length; li++) {
      final _LumiereLineLayout layout = layouts[li];
      final double left = center.dx - layout.box.width * .5;
      for (int gi = 0; gi < layout.offsets.length; gi++) {
        final LumiereGlyphTiming? timing =
            gi < layout.timings.length ? layout.timings[gi] : null;
        final double progress = timing == null
            ? (time >= lines[li].start ? 1 : 0)
            : lumiereGlyphProgress(time, timing);
        final double flash = timing == null
            ? 0
            : lumiereFlashEnvelope(time - timing.end) * (progress >= 1 ? 1 : 0);
        out.add(LumiereGlyphBox(
          unlit: layout.unlit[gi],
          lit: layout.lit[gi],
          offset: Offset(left + layout.offsets[gi].dx, top + layout.offsets[gi].dy),
          progress: progress,
          flash: flash,
          size: layout.sizes[gi],
        ));
      }
      top += layout.box.height + fontSize * .28;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final int nowMs = _effectiveNowMs();
    final double time = nowMs / 1000.0;
    final KaraokeLyrics lyrics = widget.stage.lyrics;
    if (lyrics.lines.isEmpty) return const SizedBox.shrink();

    _ensurePlan(lyrics);
    if (_shots.isEmpty) return const SizedBox.shrink();

    final FoliaTheme theme =
        widget.stage.theme.resolveForBrightness(Theme.of(context).brightness);
    final LumierePalette palette = LumierePalette.fromTheme(theme);

    final FoliaEnvelopeSnapshot? envelope =
        widget.stage.envelopeSource?.sampleAt(Duration(milliseconds: nowMs));
    _audio.sample(
      envelope,
      nowMs: nowMs,
      paused: !widget.stage.playingNow(),
    );

    final LumiereShot shot = _shotAt(time);
    final LumiereProfile profile = shot.profile ?? kLumiereProfiles.first;
    final bool opening = identical(shot, _shots.first);
    final LumiereShotState state = lumiereShotState(
      shot: shot,
      time: time,
      audioPower: _audio.power,
      audioBass: _audio.bass,
      fogDensity: profile.light.fog?.density ?? 1,
      response: .5,
      opening: opening,
      ignition: profile.starfall?.opening ?? 3.2,
      boost: math.min(.45, _audio.bass * .3),
    );

    LumiereTransitionFrame? transitionFrame;
    final LumiereTransition? transition = shot.transition;
    if (transition != null) {
      final double progress =
          (time - transition.start) / math.max(transition.duration, .05);
      if (progress >= 0 && progress <= 1) {
        transitionFrame =
            lumiereResolveTransitionFrame(transition.kind, progress.clamp(0.0, 1.0));
      }
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 800.0;
        final double height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 420.0;
        final double aspect = width / math.max(height, 1);

        final List<LumiereResolvedBeam> beams = lumiereResolveBeams(
          profile.light,
          aspect: aspect,
          time: state.local,
          local: state.local,
          driveIntensity: state.intensity * state.handoff,
          driveBass: _audio.bass,
          lightColor: palette.light,
        );

        final LumiereSceneFrame frame = LumiereSceneFrame(
          width: width,
          height: height,
          time: state.local,
          alpha: transitionFrame?.alpha ?? 1,
          fog: profile.light.fog ?? LumiereFogSpec(),
          fogScale: state.fogScale,
          glare: profile.light.glare ?? LumiereGlareSpec(),
          glareScale: state.glareScale,
          caustic: profile.light.caustic,
          wave: profile.light.wave,
          textRegion: profile.region,
          shield: .35,
          lightColor: palette.light,
          glareColor: palette.glare,
          beams: beams,
        );

        final double fontSize =
            (height * profile.heroSize * 1.9).clamp(16.0, 108.0);
        final Offset center = Offset(
          width * profile.region.cx,
          height * profile.region.cy,
        );
        final List<LumiereGlyphBox> glyphs = _buildGlyphs(
          shot.lines,
          time,
          fontSize,
          width * profile.region.w,
          palette,
          center,
          transitionFrame?.blur ?? 0,
        );

        return RepaintBoundary(
          child: CustomPaint(
            painter: LumiereStagePainter(
              program: _program,
              frame: frame,
              profile: profile,
              palette: palette,
              glyphs: glyphs,
              backdrop: theme.background,
              intensity: state.intensity,
              time: state.local,
              darkField: widget.stage.bGroupTunings.d(
                'lumiere',
                'darkField',
                _kLumiereDarkFieldDefault,
              ),
            ),
            size: Size(width, height),
          ),
        );
      },
    );
  }
}

String _lumiereFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first;
}

List<String> _lumiereFontFamilies(
  String style,
  String? customFamily,
  List<String> extraFallbacks,
) {
  final List<String> families = <String>[];
  void add(String? family) {
    if (family == null || family.isEmpty) return;
    if (!families.contains(family)) families.add(family);
  }

  add(customFamily);
  add(_lumiereFontFamilyForStyle(style));
  for (final String family in kPlayerFontFallback) {
    add(family);
  }
  for (final String family in extraFallbacks) {
    add(family);
  }
  return families;
}

/// Registers the lumiere stage style with the Folia registry.
FoliaStageStyle lumiereStageStyle() => FoliaStageStyle(
      id: 'lumiere',
      label: '绘光',
      builder: (BuildContext context, FoliaStageContext stage) =>
          LumiereStageWidget(stage: stage),
    );

// ---------------------------------------------------------------------------
// 未还原项（与蓝本对照，明确不做 1:1 的地方）
// ---------------------------------------------------------------------------
// 1. 多级 GPU bloom：蓝本用 4 级降采样 + 阈值模糊；这里用一次
//    ImageFilter.blur 叠加近似（见 _paintGlyphs 的 bloom 段）。
// 2. Pixi 精灵批处理：粒子用 Canvas 逐点 radialGradient 近似，数量上限 96。
// 3. 贝塞尔飞行 / 崩解 / 片尾卡：未实现。
// 4. lineArt 图形（standard / lamps / scatteredSparks 等）：数据层保留 id，
//    渲染层只画取景框与量角器光环。
// 5. 歌曲结构分段：蓝本按 section 分段，这里用行间静默（lumiereParagraphs）
//    近似。

import 'package:flutter/material.dart';

import 'audio_analysis.dart';
import 'hanabi_effects.dart' as effects;

// 花火(Hanabi) 合成边界层 —— 全局时间/音频 → 四层 frame。
// 蓝本权威：createHanabiPixiRuntime.ts:326-455（applyBeatPulse / applyScreenBloom / readBeatSource）。
//
// 设计原则（HANABI_REDO_MATRIX.md §合成管线）：
//   - beat 脉冲与 bloom 只属于 sceneLayer；sky/credits/overlay 是兄弟层，绝不被缩放。
//   - 门控原样复刻 :398-405（staticMode/textOnly/ready/strength<=0）与 :435-455 的 strength 归零。
//   - 幅度用 hanabi_effects.dart:254-281 的正确 1.6°（不是 stage 旧的 6°）。
//   - shot camera（timeline.ts:281-306 连续函数）单独经 hanabiShotCameraFrame 提供，
//     作用于 per-shot stage，而不是 raw beat。
//
// 本文件不 import hanabi_stage.dart（避免循环）；主会话在 stage 里只用这里的 frame。

/// sceneLayer 一帧的变换 + bloom 强度（蓝本 applyBeatPulse/applyScreenBloom 输出）。
@immutable
class HanabiSceneFrame {
  const HanabiSceneFrame({
    this.scale = 1,
    this.rotation = 0,
    this.bloomStrength = 0,
  });

  final double scale;
  final double rotation;
  final double bloomStrength;

  @override
  bool operator ==(Object other) =>
      other is HanabiSceneFrame &&
      other.scale == scale &&
      other.rotation == rotation &&
      other.bloomStrength == bloomStrength;

  @override
  int get hashCode => Object.hash(scale, rotation, bloomStrength);
}

/// 全局合成帧：sceneLayer 单独持有 beat/bloom，其余层不受影响。
@immutable
class HanabiCompositionFrame {
  const HanabiCompositionFrame({
    required this.scene,
    this.beatActive = false,
  });

  final HanabiSceneFrame scene;

  /// 本帧 beat 门控是否通过（调试/测试用）。
  final bool beatActive;

  @override
  bool operator ==(Object other) =>
      other is HanabiCompositionFrame &&
      other.scene == scene &&
      other.beatActive == beatActive;

  @override
  int get hashCode => Object.hash(scene, beatActive);
}

double _clamp01(double v) =>
    v.isFinite ? (v < 0 ? 0.0 : (v > 1 ? 1.0 : v)) : 0.0;

/// 解析全局合成帧。
///
/// [beatStrength] 对应蓝本 getBeatEffectStrength(BEAT_EFFECT_IDS.hanabiBeatPulse)。
/// 当 [textOnly]/[staticMode] 为真或 [beatStrength]<=0 时，beat 原样归零
/// （scale=1, rotation=0）——这是"没歌词也不该乱跳"的门控核心：
/// 无歌词并非门控条件（蓝本整首歌推进），真正要防的是无门控的大幅度 raw 抖动；
/// 这里把幅度固定为 1.6° 并在 strength<=0 时彻底归零。
HanabiCompositionFrame resolveHanabiComposition({
  required AudioAnalysisFrame? audio,
  required bool textOnly,
  required bool staticMode,
  required double beatStrength,
  required double baseGlow,
  required double chorusBloom,
  required double chorusWeight,
  double rotationSign = 1,
}) {
  final beatGate = !textOnly && !staticMode && beatStrength > 0;

  double scale = 1;
  double rotation = 0;
  if (beatGate && audio != null) {
    // rescaleBeatEnvelope 近似：包络按 strength 线性缩放（蓝本 :449-450）。
    final k = _clamp01(audio.beatImpact) * beatStrength;
    final d = _clamp01(audio.downbeatImpact) * beatStrength;
    final pulse = effects.sampleHanabiBeatPulse(
      k,
      d,
      rotationSign: rotationSign,
    );
    scale = pulse.scale;
    rotation = pulse.rotation;
  }

  // bloom 只属于 sceneLayer；strength<=0.01 时蓝本摘掉 filter（:412-414）。
  final bloom = effects.hanabiBloomStrength(
    bloom: baseGlow,
    chorusBloom: chorusBloom,
    weight: chorusWeight,
  );

  return HanabiCompositionFrame(
    scene: HanabiSceneFrame(
      scale: scale,
      rotation: rotation,
      bloomStrength: bloom <= 0.01 ? 0 : bloom,
    ),
    beatActive: beatGate,
  );
}

/// per-shot 连续相机（timeline.ts:281-306），作用于 shaders/stage 层，
/// 不是 raw beat。转发 hanabi_program.dart 的 hanabiShotCamera 结果，
/// 这里只做 unit 归一化的位移换算（offset 是视口分数）。
({double scale, double rotation, double dx, double dy}) hanabiShotCameraFrame({
  required double scale,
  required double rotation,
  required Offset offsetFraction,
  required double unit,
}) {
  return (
    scale: scale,
    rotation: rotation,
    dx: offsetFraction.dx * unit,
    dy: offsetFraction.dy * unit,
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/hanabi_composition.dart';

void main() {
  AudioAnalysisFrame frame({
    double beat = 0,
    double downbeat = 0,
  }) {
    return AudioAnalysisFrame(
      bands: AudioBands(bass: 0, lowMid: 0, mid: 0, vocal: 0, treble: 0),
      power: 0,
      beat: beat > 0,
      beatImpact: beat,
      positionMs: 0,
      downbeat: downbeat > 0,
      downbeatImpact: downbeat,
    );
  }

  test('beat 幅度固定 1.6°：满拍时 rotation 不超过约 0.028 弧度', () {
    final f = resolveHanabiComposition(
      audio: frame(beat: 1),
      textOnly: false,
      staticMode: false,
      beatStrength: 1,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    // 1.6° = 0.0279 rad，远小于旧的 6° = 0.1047 rad。
    expect(f.scene.rotation.abs(), lessThan(0.03));
    expect(f.scene.scale, greaterThan(1));
  });

  test('textOnly 门控：beat 归零，scale=1/rotation=0', () {
    final f = resolveHanabiComposition(
      audio: frame(beat: 1, downbeat: 1),
      textOnly: true,
      staticMode: false,
      beatStrength: 1,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    expect(f.scene.scale, 1);
    expect(f.scene.rotation, 0);
    expect(f.beatActive, isFalse);
  });

  test('staticMode 门控：beat 归零', () {
    final f = resolveHanabiComposition(
      audio: frame(beat: 1),
      textOnly: false,
      staticMode: true,
      beatStrength: 1,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    expect(f.scene.scale, 1);
    expect(f.scene.rotation, 0);
    expect(f.beatActive, isFalse);
  });

  test('beatStrength<=0 门控：beat 彻底归零（strength<=0 蓝本原样）', () {
    final f = resolveHanabiComposition(
      audio: frame(beat: 1),
      textOnly: false,
      staticMode: false,
      beatStrength: 0,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    expect(f.scene.scale, 1);
    expect(f.scene.rotation, 0);
    expect(f.beatActive, isFalse);
  });

  test('audio 为空：无 beat，scale=1/rotation=0', () {
    final f = resolveHanabiComposition(
      audio: null,
      textOnly: false,
      staticMode: false,
      beatStrength: 1,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    expect(f.scene.scale, 1);
    expect(f.scene.rotation, 0);
  });

  test('strength 线性缩放包络：半强度 rotation 约满强度的一半', () {
    final full = resolveHanabiComposition(
      audio: frame(beat: 1),
      textOnly: false,
      staticMode: false,
      beatStrength: 1,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    final half = resolveHanabiComposition(
      audio: frame(beat: 1),
      textOnly: false,
      staticMode: false,
      beatStrength: 0.5,
      baseGlow: 0,
      chorusBloom: 0,
      chorusWeight: 0,
    );
    expect(half.scene.rotation.abs(), lessThan(full.scene.rotation.abs()));
  });

  test('shot camera frame：offset 视口分数换算为像素', () {
    final f = hanabiShotCameraFrame(
      scale: 1.02,
      rotation: 0.01,
      offsetFraction: const Offset(0.03, -0.04),
      unit: 1000,
    );
    expect(f.dx, closeTo(30, 1e-6));
    expect(f.dy, closeTo(-40, 1e-6));
    expect(f.scale, 1.02);
    expect(f.rotation, 0.01);
  });
}

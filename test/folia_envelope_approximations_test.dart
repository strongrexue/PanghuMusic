import 'package:flutter_test/flutter_test.dart';

import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';

void main() {
  AudioBands bands({
    double bass = 0,
    double lowMid = 0,
    double mid = 0,
    double vocal = 0,
    double treble = 0,
  }) {
    return AudioBands(
      bass: bass,
      lowMid: lowMid,
      mid: mid,
      vocal: vocal,
      treble: treble,
    );
  }

  void expectAllIn01(FoliaEnvelopeSnapshot s) {
    for (final v in [
      s.drums,
      s.bass,
      s.vocals,
      s.other,
      s.energy,
      s.kick,
      s.snare,
      s.hat,
      s.vocalAir,
      s.brightness,
      s.vocalBody,
      s.pad,
    ]) {
      expect(v, inInclusiveRange(0, 1), reason: '值应在 0..1: $v');
      expect(v.isNaN, isFalse);
    }
  }

  group('approximateEnvelopes', () {
    test('全 0 频段 → 全 0 近似轨', () {
      final s = approximateEnvelopes(const AudioBands.zero());
      expect(s.drums, 0);
      expect(s.bass, 0);
      expect(s.vocals, 0);
      expect(s.other, 0);
      expect(s.energy, 0);
      expect(s.kick, 0);
      expect(s.snare, 0);
      expect(s.hat, 0);
      expect(s.vocalAir, 0);
      expect(s.brightness, 0);
      expect(s.vocalBody, 0);
      expect(s.pad, 0);
    });

    test('全 1 频段 → 合理值且全部 0..1', () {
      final s = approximateEnvelopes(
        bands(bass: 1, lowMid: 1, mid: 1, vocal: 1, treble: 1),
      );
      expectAllIn01(s);
      // 全 1 时每条主要轨都应被点亮到较高值。
      expect(s.bass, 1);
      expect(s.vocals, 1);
      expect(s.energy, greaterThan(0.9));
      expect(s.drums, greaterThan(0.9));
      expect(s.kick, 1);
      expect(s.hat, 1);
    });

    test('单频段突出 → 对应轨升高', () {
      final bassOnly = approximateEnvelopes(bands(bass: 1));
      expect(bassOnly.bass, 1);
      expect(bassOnly.kick, greaterThan(0.5));
      expect(bassOnly.vocals, 0);
      expect(bassOnly.hat, 0);

      final vocalOnly = approximateEnvelopes(bands(vocal: 1));
      expect(vocalOnly.vocals, 1);
      expect(vocalOnly.vocalAir, greaterThan(0.5));
      expect(vocalOnly.brightness, greaterThan(0));
      expect(vocalOnly.bass, 0);

      final trebleOnly = approximateEnvelopes(bands(treble: 1));
      expect(trebleOnly.hat, 1);
      expect(trebleOnly.brightness, greaterThan(0.5));
      expect(trebleOnly.vocals, 0);

      final midOnly = approximateEnvelopes(bands(mid: 1));
      expect(midOnly.snare, greaterThan(0.4));
      expect(midOnly.other, greaterThan(0.4));
      expect(midOnly.bass, 0);
    });

    test('组合系数不会溢出，输出始终 clamp 0..1', () {
      // 每个频段都取满，且人为超出 1 的输入也应被 clamp。
      final s = approximateEnvelopes(
        bands(bass: 1.5, lowMid: 1.5, mid: 1.5, vocal: 1.5, treble: 1.5),
      );
      expectAllIn01(s);
      expect(s.energy, 1);
      expect(s.drums, 1);

      final negative = approximateEnvelopes(
        bands(bass: -1, lowMid: -1, mid: -1, vocal: -1, treble: -1),
      );
      expectAllIn01(negative);
      expect(negative.energy, 0);
      expect(negative.drums, 0);
    });

    test('zero 常量全为 0', () {
      expectAllIn01(FoliaEnvelopeSnapshot.zero);
      expect(FoliaEnvelopeSnapshot.zero.bass, 0);
      expect(FoliaEnvelopeSnapshot.zero.vocals, 0);
    });
  });

  group('FoliaApproxEnvelopeSource', () {
    test('sampleAt 可用（固定 bands）', () {
      final source = FoliaApproxEnvelopeSource.fixed(
        bands(bass: 0.8, vocal: 0.6),
      );
      final a = source.sampleAt(Duration.zero);
      final b = source.sampleAt(const Duration(seconds: 10));
      expect(a.bass, closeTo(0.8, 1e-9));
      expect(a.vocals, closeTo(0.6, 1e-9));
      expectAllIn01(a);
      // 近似源无时间曲线，任意位置采样结果一致。
      expect(b.bass, a.bass);
      expect(b.vocals, a.vocals);
    });

    test('sampleAt 读取动态 bandsNow', () {
      var current = const AudioBands.zero();
      final source = FoliaApproxEnvelopeSource(() => current);
      expect(source.sampleAt(Duration.zero).energy, 0);
      current = bands(bass: 1, lowMid: 1, mid: 1, vocal: 1, treble: 1);
      expect(source.sampleAt(Duration.zero).energy, greaterThan(0.9));
    });
  });
}

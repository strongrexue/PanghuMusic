/// FFT 频段「近似包络轨」数据源与可替换接口。
///
/// 蓝本（folia-sonnet-research）的 envelopes 是原生插件对本地音频预分析后
/// 落盘的 25fps 一维曲线（18 条轨，Float32Array，能量类按 97 分位归一到
/// 0..1）。目标工程目前只有 BASS FFT1024（~12Hz）轮询得到的 5 个频段能量
/// [AudioBands]，纯 Dart 无法做真分轨，因此这里用 5 频段线性组合**近似**
/// 出蓝本消费所需的关键轨，并全部标注为近似。
///
/// 未来若接入真分轨数据（预分析 JSON / SCNet 四轨），只要实现
/// [FoliaEnvelopeSource] 即可无缝替换 [FoliaApproxEnvelopeSource]，消费方
/// 通过统一的 [FoliaEnvelopeSource.sampleAt] 采样，无需改动（对齐蓝本
/// beatFxLive.ts:513-539 的统一采样方式）。
///
/// 纯 Dart：零新依赖、无网络、无 IO。
library;

import 'audio_analysis.dart';

/// 一帧近似包络轨。所有字段均由 [AudioBands] 线性组合派生，取值 0..1。
/// 每条轨都是**近似**值，不是真分轨分析结果。
class FoliaEnvelopeSnapshot {
  const FoliaEnvelopeSnapshot({
    required this.drums,
    required this.bass,
    required this.vocals,
    required this.other,
    required this.energy,
    required this.kick,
    required this.snare,
    required this.hat,
    required this.vocalAir,
    required this.brightness,
    required this.vocalBody,
    required this.pad,
  });

  /// 全零快照，便于占位 / 静音帧。
  static const FoliaEnvelopeSnapshot zero = FoliaEnvelopeSnapshot(
    drums: 0,
    bass: 0,
    vocals: 0,
    other: 0,
    energy: 0,
    kick: 0,
    snare: 0,
    hat: 0,
    vocalAir: 0,
    brightness: 0,
    vocalBody: 0,
    pad: 0,
  );

  /// 鼓组整体能量（**近似**）：由 kick/snare/hat 派生。
  final double drums;

  /// 贝斯轨（**近似**）：≈ bands.bass。
  final double bass;

  /// 人声轨（**近似**）：≈ bands.vocal。
  final double vocals;

  /// 其它轨（**近似**）：人声/鼓/贝斯之外的中高频残余能量。
  final double other;

  /// 总能量（**近似**）：五频段加权和。
  final double energy;

  /// 底鼓（**近似**）：bass 低频瞬态为主，少量 lowMid。
  final double kick;

  /// 军鼓（**近似**）：lowMid + mid 中频冲击。
  final double snare;

  /// 踩镲（**近似**）：≈ bands.treble 高频。
  final double hat;

  /// 人声空气感（**近似**）：vocal 高频 + treble。
  final double vocalAir;

  /// 明亮度（**近似**）：treble 为主，少量 vocal。
  final double brightness;

  /// 人声厚度/本体（**近似**）：lowMid + mid + vocal。
  final double vocalBody;

  /// 铺底 pad（**近似**）：lowMid + mid 持续中低频，少量 treble。
  final double pad;
}

// ---- 线性组合系数（集中在此便于调参）------------------------------------

// bass / vocals：直接取对应频段。
const double _kBass = 1.0;
const double _kVocals = 1.0;

// kick：低频瞬态。
const double _kKickBass = 0.90;
const double _kKickLowMid = 0.15;

// snare：中频冲击。
const double _kSnareLowMid = 0.50;
const double _kSnareMid = 0.50;

// hat：高频。
const double _kHatTreble = 1.0;

// drums：由上面三条子轨合成。
const double _kDrumsKick = 0.60;
const double _kDrumsSnare = 0.40;
const double _kDrumsHat = 0.25;

// vocalAir / brightness。
const double _kVocalAirVocal = 0.55;
const double _kVocalAirTreble = 0.45;
const double _kBrightnessTreble = 0.85;
const double _kBrightnessVocal = 0.15;

// vocalBody / pad / other。
const double _kVocalBodyLowMid = 0.35;
const double _kVocalBodyMid = 0.35;
const double _kVocalBodyVocal = 0.30;
const double _kPadLowMid = 0.50;
const double _kPadMid = 0.30;
const double _kPadTreble = 0.20;
const double _kOtherMid = 0.55;
const double _kOtherLowMid = 0.25;
const double _kOtherTreble = 0.20;

// energy：五频段加权和（权重和为 1）。
const double _kEnergyBass = 0.30;
const double _kEnergyLowMid = 0.10;
const double _kEnergyMid = 0.15;
const double _kEnergyVocal = 0.30;
const double _kEnergyTreble = 0.15;

double _clamp01(double v) => v.clamp(0.0, 1.0).toDouble();

/// 从现有 5 频段线性组合派生一帧近似包络轨。所有输出 clamp 到 0..1。
FoliaEnvelopeSnapshot approximateEnvelopes(AudioBands bands) {
  final bass = _clamp01(bands.bass * _kBass);
  final vocals = _clamp01(bands.vocal * _kVocals);

  final kick = _clamp01(bands.bass * _kKickBass + bands.lowMid * _kKickLowMid);
  final snare = _clamp01(bands.lowMid * _kSnareLowMid + bands.mid * _kSnareMid);
  final hat = _clamp01(bands.treble * _kHatTreble);
  final drums = _clamp01(
    kick * _kDrumsKick + snare * _kDrumsSnare + hat * _kDrumsHat,
  );

  final vocalAir = _clamp01(
    bands.vocal * _kVocalAirVocal + bands.treble * _kVocalAirTreble,
  );
  final brightness = _clamp01(
    bands.treble * _kBrightnessTreble + bands.vocal * _kBrightnessVocal,
  );
  final vocalBody = _clamp01(
    bands.lowMid * _kVocalBodyLowMid +
        bands.mid * _kVocalBodyMid +
        bands.vocal * _kVocalBodyVocal,
  );
  final pad = _clamp01(
    bands.lowMid * _kPadLowMid + bands.mid * _kPadMid + bands.treble * _kPadTreble,
  );
  final other = _clamp01(
    bands.mid * _kOtherMid +
        bands.lowMid * _kOtherLowMid +
        bands.treble * _kOtherTreble,
  );
  final energy = _clamp01(
    bands.bass * _kEnergyBass +
        bands.lowMid * _kEnergyLowMid +
        bands.mid * _kEnergyMid +
        bands.vocal * _kEnergyVocal +
        bands.treble * _kEnergyTreble,
  );

  return FoliaEnvelopeSnapshot(
    drums: drums,
    bass: bass,
    vocals: vocals,
    other: other,
    energy: energy,
    kick: kick,
    snare: snare,
    hat: hat,
    vocalAir: vocalAir,
    brightness: brightness,
    vocalBody: vocalBody,
    pad: pad,
  );
}

/// 统一的包络采样接口，对齐蓝本 beatFxLive.ts:513-539 的
/// `sampleAt(position)` 消费方式。
///
/// 近似实现见 [FoliaApproxEnvelopeSource]；未来真分轨数据（预分析 JSON /
/// SCNet 四轨落盘的 25fps 曲线）可实现本接口，在 [sampleAt] 中按 [position]
/// 取对应曲线点并归一，替换默认源即可，消费方无需改动。
abstract class FoliaEnvelopeSource {
  /// 取 [position] 时刻的一帧包络快照（0..1）。
  FoliaEnvelopeSnapshot sampleAt(Duration position);
}

/// 默认近似源：基于当前 [AudioBands] 派生，不保留时间维度曲线。
///
/// 由于近似源没有预分析数据，[sampleAt] 忽略 [position]，直接对最新的
/// bands 做 [approximateEnvelopes]；消费方每帧更新 bands 后采样即可。
class FoliaApproxEnvelopeSource implements FoliaEnvelopeSource {
  /// [bandsNow] 返回当前帧的频段能量，便于每帧采样时取到最新值。
  FoliaApproxEnvelopeSource(this._bandsNow);

  /// 用固定 bands 构造（适合测试 / 静态源）。
  FoliaApproxEnvelopeSource.fixed(AudioBands bands)
      : _bandsNow = (() => bands);

  final AudioBands Function() _bandsNow;

  @override
  FoliaEnvelopeSnapshot sampleAt(Duration position) {
    return approximateEnvelopes(_bandsNow());
  }
}

/*
 * PanghuMusic iOS —— 均衡器 biquad 级联 + 母带限幅。
 *
 * 为什么不用 BASS_FX：
 *   Android 端用 BASS_FX 的 BASS_BFX_BQF 实现均衡器，但 un4seen 并未提供
 *   BASS_FX 的 iOS 包。这里用 BASS 的自定义 DSP（BASS_ChannelSetDSP）自己实现
 *   同等语义的 biquad 级联，参数（滤波器类型 / 频率 / 增益 / Q）与 Dart 侧
 *   BassEqualizerBand 一一对应，因此 lib/ 不需要任何改动。
 *
 * 系数采用 RBJ Audio EQ Cookbook 公式，与 BASS_FX 的 BQF 实现同源。
 * 本文件还暴露了与 md3Music ViperMasterChain 等价的 headroom 预衰减、
 * 15ms 参数交叉淡化、256 帧 lookahead 峰值限幅 + 软削波，以及限幅后的
 * 独立线性增益级（响度归一）。全部默认旁路，零新增依赖。
 */

#ifndef PANGHU_BIQUAD_H
#define PANGHU_BIQUAD_H

#ifdef __cplusplus
extern "C" {
#endif

/* 与 Dart 侧 BassBiquadFilter 枚举顺序保持一致。 */
typedef enum {
    PANGHU_FILTER_PEAKING = 0,
    PANGHU_FILTER_LOW_SHELF = 1,
    PANGHU_FILTER_HIGH_SHELF = 2,
    PANGHU_FILTER_LOW_PASS = 3,
    PANGHU_FILTER_HIGH_PASS = 4
} PanghuFilterType;

typedef struct {
    int type;         /* PanghuFilterType */
    double frequencyHz;
    double gainDb;
    double q;
} PanghuBiquadBand;

typedef struct PanghuBiquadChain PanghuBiquadChain;
typedef struct PanghuLimiter PanghuLimiter;

/* 至少能容纳 Dart 侧允许的 32 段。 */
#define PANGHU_MAX_BIQUAD_BANDS 32
/* 限幅器上限：iOS 输出最多 2 声道，留 8 个足够；lookahead 上限 2048 帧。 */
#define PANGHU_LIMITER_MAX_CHANNELS 8
#define PANGHU_LIMITER_MAX_LOOKAHEAD 2048

PanghuBiquadChain *panghu_biquad_chain_create(double sampleRate);
void panghu_biquad_chain_destroy(PanghuBiquadChain *chain);

/*
 * 线程安全：可从任意线程调用。新配置先暂存，由音频线程在下一个 DSP 回调里
 * 生效，避免在音频线程做浮点运算以外的重活。生效时对新旧频段/增益做
 * 15ms（0.015 秒）线性交叉淡化，消除点击声。
 */
void panghu_biquad_chain_configure(PanghuBiquadChain *chain,
                                     double inputGainDb,
                                     double outputGainDb,
                                     const PanghuBiquadBand *bands,
                                     int bandCount);

/*
 * biquad 链输出后的预衰减（单位 dB，钳到 [-24, 0]，默认 0 = 无影响）。
 * 线程安全，下一次 process 时随其它参数一起 15ms 淡化。
 */
void panghu_biquad_chain_set_headroom(PanghuBiquadChain *chain, double headroomDb);

/* 清空滤波器历史，用于 seek / 换曲后避免残留尾音。 */
void panghu_biquad_chain_reset(PanghuBiquadChain *chain);

/* 就地处理交错（interleaved）float32 采样。 */
void panghu_biquad_chain_process(PanghuBiquadChain *chain,
                                   float *buffer,
                                   unsigned long frames,
                                   unsigned int channels);

/*
 * lookahead 峰值限幅 + 软削波。语义对齐 md3Music ViperMasterChain：
 *   - 环形缓冲 lookahead 帧（默认 256，可配置）；
 *   - 全声道共用一条增益包络，attack 快（1 - 1e-6^(1/lookahead)），
 *     release = exp(-1/(releaseSeconds*sampleRate))；
 *   - 峰值超过 ceiling 时目标增益 = ceiling / peak；
 *   - 输出软削波 knee（默认 0.95，指数曲线，天花板 1.0）。
 * enabled=0 时逐样本透传（忽略 lookahead 延迟）。
 */
PanghuLimiter *panghu_limiter_create(double sampleRate);
void panghu_limiter_destroy(PanghuLimiter *limiter);

void panghu_limiter_configure(PanghuLimiter *limiter,
                               int enabled,               /* 0/1 */
                               double ceilingDb,          /* 默认 0dB -> 1.0 */
                               double releaseSeconds,     /* 默认 0.1 */
                               int lookaheadFrames,       /* 默认 256，钳到 [1,2048] */
                               double softKnee);          /* 默认 0.95，钳到 [0,1] */

/*
 * 限幅（含软削波）之后的独立线性增益，用于响度归一，与 EQ 的 outputGainDb
 * 分离。默认 1.0；线程安全，下一次 process 生效。
 */
void panghu_limiter_set_output_gain(PanghuLimiter *limiter, double linearGain);

/* 清空延迟线与包络，用于 seek / 换曲。 */
void panghu_limiter_reset(PanghuLimiter *limiter);

/* 就地处理交错 float32 采样，应在 panghu_biquad_chain_process 之后调用。 */
void panghu_limiter_process(PanghuLimiter *limiter,
                             float *buffer,
                             unsigned long frames,
                             unsigned int channels);

#ifdef __cplusplus
}
#endif

#endif /* PANGHU_BIQUAD_H */

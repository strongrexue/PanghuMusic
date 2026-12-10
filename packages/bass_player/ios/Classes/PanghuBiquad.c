#include "PanghuBiquad.h"

#include <math.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

#define PANGHU_TRANSITION_SECONDS 0.015

typedef struct {
    double b0, b1, b2, a1, a2;
    /* 每声道两级直接 II 型状态。iOS 输出最多 2 声道，留 2 个够用。 */
    double z1[2];
    double z2[2];
} PanghuBiquad;

typedef struct {
    int type;
    double frequencyHz;
    double gainDb;
    double q;
} PanghuBiquadSpec;

struct PanghuBiquadChain {
    double sampleRate;

    double inputGain;  /* 线性 */
    double outputGain; /* 线性 */
    int bandCount;
    PanghuBiquad bands[PANGHU_MAX_BIQUAD_BANDS];

    /* 15ms 交叉淡化：旧一套 bank / 增益与当前 bank / 增益并行处理同一输入。 */
    double fadeFromInputGain;
    double fadeFromOutputGain;
    int fadeFromCount;
    PanghuBiquad fadeFromBands[PANGHU_MAX_BIQUAD_BANDS];
    int fadeTotal;
    int fadeDone;

    /* headroom 预衰减：独立的逐帧线性斜坡，默认 1.0。 */
    double headroomFrom;
    double headroomTo;
    double headroomCurrent;
    int headroomTotal;
    int headroomDone;

    /* 暂存区：configure 写入，process 消费。 */
    pthread_mutex_t lock;
    int hasPending;
    double pendingInputGain;
    double pendingOutputGain;
    int pendingCount;
    PanghuBiquadSpec pending[PANGHU_MAX_BIQUAD_BANDS];
};

struct PanghuLimiter {
    double sampleRate;
    int enabled;
    double ceiling;
    double releaseCoeff;
    double attackCoeff;
    int lookahead;
    double softKnee;

    /* 输出增益（响度归一）：15ms 线性斜坡，默认 1.0。 */
    double gainFrom;
    double gainTo;
    double gainCurrent;
    int gainTotal;
    int gainDone;

    pthread_mutex_t lock;
    int hasPending;
    int pendingEnabled;
    double pendingCeiling;
    double pendingRelease;
    int pendingLookahead;
    double pendingKnee;

    int channels;
    float ring[PANGHU_LIMITER_MAX_CHANNELS][PANGHU_LIMITER_MAX_LOOKAHEAD];
    float slotPeak[PANGHU_LIMITER_MAX_LOOKAHEAD];
    int deque[PANGHU_LIMITER_MAX_LOOKAHEAD];
    int dequeHead, dequeCount;
    int tail, ringFill;
    float env;
    float preFrame[PANGHU_LIMITER_MAX_CHANNELS];
};

static double db_to_linear(double db) { return pow(10.0, db / 20.0); }

static int fade_frames(double sampleRate) {
    int frames = (int)llrint(PANGHU_TRANSITION_SECONDS * (sampleRate > 0.0 ? sampleRate : 44100.0));
    return frames > 1 ? frames : 1;
}

/* RBJ Audio EQ Cookbook。返回 0 表示该段参数非法（静默跳过而不是中断整条链）。 */
static int compute_coefficients(const PanghuBiquadSpec *spec,
                                 double sampleRate,
                                 PanghuBiquad *out) {
    if (sampleRate <= 0.0) return 0;
    if (!(spec->frequencyHz > 0.0)) return 0;

    /* 频率必须落在 (0, Nyquist) 内，越界会让 tan/alpha 失去意义。 */
    double nyquist = sampleRate * 0.5;
    double f0 = spec->frequencyHz;
    if (f0 >= nyquist) f0 = nyquist * 0.9999;
    if (f0 <= 0.0) f0 = 1.0;

    double q = spec->q;
    if (!(q > 0.0)) q = 0.707;
    if (q > 100.0) q = 100.0;

    double w0 = 2.0 * M_PI * f0 / sampleRate;
    double cosw0 = cos(w0);
    double sinw0 = sin(w0);

    double b0, b1, b2, a0, a1, a2;

    switch (spec->type) {
        case PANGHU_FILTER_LOW_PASS: {
            double alpha = sinw0 / (2.0 * q);
            b0 = (1.0 - cosw0) * 0.5;
            b1 = 1.0 - cosw0;
            b2 = (1.0 - cosw0) * 0.5;
            a0 = 1.0 + alpha;
            a1 = -2.0 * cosw0;
            a2 = 1.0 - alpha;
            break;
        }
        case PANGHU_FILTER_HIGH_PASS: {
            double alpha = sinw0 / (2.0 * q);
            b0 = (1.0 + cosw0) * 0.5;
            b1 = -(1.0 + cosw0);
            b2 = (1.0 + cosw0) * 0.5;
            a0 = 1.0 + alpha;
            a1 = -2.0 * cosw0;
            a2 = 1.0 - alpha;
            break;
        }
        case PANGHU_FILTER_LOW_SHELF: {
            double A = pow(10.0, spec->gainDb / 40.0);
            double sqrtA = sqrt(A);
            /* BASS_FX 的 shelf 用 Q 作为斜率 S；保持一致。 */
            double S = q;
            double alpha = sinw0 * 0.5 * sqrt((A + 1.0 / A) * (1.0 / S - 1.0) + 2.0);
            b0 = A * ((A + 1.0) - (A - 1.0) * cosw0 + 2.0 * sqrtA * alpha);
            b1 = 2.0 * A * ((A - 1.0) - (A + 1.0) * cosw0);
            b2 = A * ((A + 1.0) - (A - 1.0) * cosw0 - 2.0 * sqrtA * alpha);
            a0 = (A + 1.0) + (A - 1.0) * cosw0 + 2.0 * sqrtA * alpha;
            a1 = -2.0 * ((A - 1.0) + (A + 1.0) * cosw0);
            a2 = (A + 1.0) + (A - 1.0) * cosw0 - 2.0 * sqrtA * alpha;
            break;
        }
        case PANGHU_FILTER_HIGH_SHELF: {
            double A = pow(10.0, spec->gainDb / 40.0);
            double sqrtA = sqrt(A);
            double S = q;
            double alpha = sinw0 * 0.5 * sqrt((A + 1.0 / A) * (1.0 / S - 1.0) + 2.0);
            b0 = A * ((A + 1.0) + (A - 1.0) * cosw0 + 2.0 * sqrtA * alpha);
            b1 = -2.0 * A * ((A - 1.0) + (A + 1.0) * cosw0);
            b2 = A * ((A + 1.0) - (A - 1.0) * cosw0 - 2.0 * sqrtA * alpha);
            a0 = (A + 1.0) - (A - 1.0) * cosw0 + 2.0 * sqrtA * alpha;
            a1 = 2.0 * ((A - 1.0) - (A + 1.0) * cosw0);
            a2 = (A + 1.0) - (A - 1.0) * cosw0 - 2.0 * sqrtA * alpha;
            break;
        }
        case PANGHU_FILTER_PEAKING:
        default: {
            double A = pow(10.0, spec->gainDb / 40.0);
            double alpha = sinw0 / (2.0 * q);
            b0 = 1.0 + alpha * A;
            b1 = -2.0 * cosw0;
            b2 = 1.0 - alpha * A;
            a0 = 1.0 + alpha / A;
            a1 = -2.0 * cosw0;
            a2 = 1.0 - alpha / A;
            break;
        }
    }

    if (!isfinite(a0) || fabs(a0) < 1e-12) return 0;

    out->b0 = b0 / a0;
    out->b1 = b1 / a0;
    out->b2 = b2 / a0;
    out->a1 = a1 / a0;
    out->a2 = a2 / a0;
    return 1;
}

static void reset_state(PanghuBiquad *band) {
    band->z1[0] = band->z1[1] = 0.0;
    band->z2[0] = band->z2[1] = 0.0;
}

PanghuBiquadChain *panghu_biquad_chain_create(double sampleRate) {
    PanghuBiquadChain *chain = calloc(1, sizeof(PanghuBiquadChain));
    if (chain == NULL) return NULL;
    chain->sampleRate = (sampleRate > 0.0) ? sampleRate : 44100.0;
    chain->inputGain = 1.0;
    chain->outputGain = 1.0;
    chain->headroomFrom = chain->headroomTo = chain->headroomCurrent = 1.0;
    chain->bandCount = 0;
    pthread_mutex_init(&chain->lock, NULL);
    return chain;
}

void panghu_biquad_chain_destroy(PanghuBiquadChain *chain) {
    if (chain == NULL) return;
    pthread_mutex_destroy(&chain->lock);
    free(chain);
}

void panghu_biquad_chain_configure(PanghuBiquadChain *chain,
                                     double inputGainDb,
                                     double outputGainDb,
                                     const PanghuBiquadBand *bands,
                                     int bandCount) {
    if (chain == NULL) return;
    if (bandCount < 0) bandCount = 0;
    if (bandCount > PANGHU_MAX_BIQUAD_BANDS) bandCount = PANGHU_MAX_BIQUAD_BANDS;

    pthread_mutex_lock(&chain->lock);
    chain->pendingInputGain = db_to_linear(inputGainDb);
    chain->pendingOutputGain = db_to_linear(outputGainDb);
    chain->pendingCount = bandCount;
    for (int i = 0; i < bandCount; i++) {
        if (bands == NULL) break;
        chain->pending[i].type = bands[i].type;
        chain->pending[i].frequencyHz = bands[i].frequencyHz;
        chain->pending[i].gainDb = bands[i].gainDb;
        chain->pending[i].q = bands[i].q;
    }
    chain->hasPending = 1;
    pthread_mutex_unlock(&chain->lock);
}

void panghu_biquad_chain_set_headroom(PanghuBiquadChain *chain, double headroomDb) {
    if (chain == NULL) return;
    if (!isfinite(headroomDb)) headroomDb = 0.0;
    if (headroomDb > 0.0) headroomDb = 0.0;
    if (headroomDb < -24.0) headroomDb = -24.0;
    double target = db_to_linear(headroomDb);
    pthread_mutex_lock(&chain->lock);
    /* 从当前插值点起坡，避免连续调整时跳变。 */
    double current = chain->headroomCurrent;
    if (chain->headroomTotal > 0 && chain->headroomDone < chain->headroomTotal) {
        double t = (double)(chain->headroomDone + 1) / chain->headroomTotal;
        current = chain->headroomFrom + (chain->headroomTo - chain->headroomFrom) * t;
    }
    chain->headroomFrom = current;
    chain->headroomTo = target;
    chain->headroomTotal = fade_frames(chain->sampleRate);
    chain->headroomDone = 0;
    pthread_mutex_unlock(&chain->lock);
}

void panghu_biquad_chain_reset(PanghuBiquadChain *chain) {
    if (chain == NULL) return;
    pthread_mutex_lock(&chain->lock);
    for (int i = 0; i < chain->bandCount; i++) reset_state(&chain->bands[i]);
    for (int i = 0; i < chain->fadeFromCount; i++) reset_state(&chain->fadeFromBands[i]);
    chain->fadeTotal = chain->fadeDone = 0;
    chain->headroomFrom = chain->headroomTo = chain->headroomCurrent = 1.0;
    chain->headroomTotal = chain->headroomDone = 0;
    pthread_mutex_unlock(&chain->lock);
}

/* 只在音频线程调用：把 pending 切成新 bank，并把旧 bank 留在 fadeFrom 里。 */
static void apply_pending(PanghuBiquadChain *chain) {
    pthread_mutex_lock(&chain->lock);
    if (chain->hasPending) {
        /* 上一次淡化尚未走完时直接提交目标（对齐 md3 commitFade）。 */
        chain->fadeTotal = 0;
        chain->fadeDone = 0;

        PanghuBiquad next[PANGHU_MAX_BIQUAD_BANDS];
        int count = 0;
        for (int i = 0; i < chain->pendingCount; i++) {
            PanghuBiquad candidate;
            memset(&candidate, 0, sizeof(candidate));
            if (!compute_coefficients(&chain->pending[i], chain->sampleRate, &candidate)) continue;
            next[count++] = candidate;
        }

        memcpy(chain->fadeFromBands, chain->bands, sizeof(chain->bands));
        chain->fadeFromCount = chain->bandCount;
        chain->fadeFromInputGain = chain->inputGain;
        chain->fadeFromOutputGain = chain->outputGain;

        memcpy(chain->bands, next, sizeof(next));
        chain->bandCount = count;
        chain->inputGain = chain->pendingInputGain;
        chain->outputGain = chain->pendingOutputGain;
        chain->fadeTotal = fade_frames(chain->sampleRate);
        chain->fadeDone = 0;
        chain->hasPending = 0;
    }
    pthread_mutex_unlock(&chain->lock);
}

static double run_row(const PanghuBiquad *bands, int count, unsigned int ch, double sample) {
    for (int b = 0; b < count; b++) {
        const PanghuBiquad *band = &bands[b];
        double out = band->b0 * sample + band->z1[ch];
        ((PanghuBiquad *)band)->z1[ch] = band->b1 * sample - band->a1 * out + band->z2[ch];
        ((PanghuBiquad *)band)->z2[ch] = band->b2 * sample - band->a2 * out;
        sample = out;
    }
    return sample;
}

void panghu_biquad_chain_process(PanghuBiquadChain *chain,
                                   float *buffer,
                                   unsigned long frames,
                                   unsigned int channels) {
    if (chain == NULL || buffer == NULL || frames == 0 || channels == 0) return;

    apply_pending(chain);

    if (channels > 2) channels = 2;
    const int fading = chain->fadeTotal > 0 && chain->fadeDone < chain->fadeTotal;
    const int hasGain =
        fabs(chain->inputGain - 1.0) > 1e-9 || fabs(chain->outputGain - 1.0) > 1e-9;
    const int hasHeadroom =
        chain->headroomTotal > 0 && chain->headroomDone < chain->headroomTotal;
    if (chain->bandCount == 0 && chain->fadeFromCount == 0 && !hasGain && !fading && !hasHeadroom) {
        return;
    }

    for (unsigned long frame = 0; frame < frames; frame++) {
        double t = fading ? (double)(chain->fadeDone + 1) / chain->fadeTotal : 1.0;
        double ig = chain->inputGain + (chain->fadeFromInputGain - chain->inputGain) * (1.0 - t);
        double og = chain->outputGain + (chain->fadeFromOutputGain - chain->outputGain) * (1.0 - t);
        if (!fading) { ig = chain->inputGain; og = chain->outputGain; }

        double hr = chain->headroomCurrent;
        if (hasHeadroom) {
            hr = chain->headroomFrom +
                 (chain->headroomTo - chain->headroomFrom) *
                     (double)(chain->headroomDone + 1) / chain->headroomTotal;
        }
        chain->headroomCurrent = hr;

        for (unsigned int ch = 0; ch < channels; ch++) {
            unsigned long index = frame * channels + ch;
            double sample = (double)buffer[index] * ig;

            if (fading) {
                double y0 = run_row(chain->bands, chain->bandCount, ch, sample);
                double y1 = run_row(chain->fadeFromBands, chain->fadeFromCount, ch, sample);
                sample = y0 + (y1 - y0) * (1.0 - t);
            } else {
                sample = run_row(chain->bands, chain->bandCount, ch, sample);
            }

            sample *= og * hr;

            if (!isfinite(sample)) sample = 0.0;
            if (sample > 4.0) sample = 4.0;
            if (sample < -4.0) sample = -4.0;

            buffer[index] = (float)sample;
        }

        if (fading && ++chain->fadeDone >= chain->fadeTotal) {
            chain->fadeTotal = chain->fadeDone = 0;
            chain->fadeFromCount = 0;
        }
        if (hasHeadroom && ++chain->headroomDone >= chain->headroomTotal) {
            chain->headroomDone = chain->headroomTotal = 0;
            chain->headroomCurrent = chain->headroomTo;
        }
    }
}

/* ---------------- 限幅器（md3Music ViperMasterChain 等价物） ---------------- */

PanghuLimiter *panghu_limiter_create(double sampleRate) {
    PanghuLimiter *limiter = calloc(1, sizeof(PanghuLimiter));
    if (limiter == NULL) return NULL;
    double sr = (sampleRate > 0.0) ? sampleRate : 44100.0;
    limiter->sampleRate = sr;
    limiter->enabled = 0;
    limiter->ceiling = 1.0;
    limiter->softKnee = 0.95;
    limiter->lookahead = 256;
    limiter->attackCoeff = (float)(1.0 - pow(1e-6, 1.0 / 256.0));
    limiter->releaseCoeff = (float)exp(-1.0 / (0.1 * sr));
    limiter->gainFrom = limiter->gainTo = limiter->gainCurrent = 1.0;
    limiter->env = 1.0f;
    limiter->channels = 0;
    pthread_mutex_init(&limiter->lock, NULL);
    return limiter;
}

void panghu_limiter_destroy(PanghuLimiter *limiter) {
    if (limiter == NULL) return;
    pthread_mutex_destroy(&limiter->lock);
    free(limiter);
}

void panghu_limiter_configure(PanghuLimiter *limiter,
                               int enabled,
                               double ceilingDb,
                               double releaseSeconds,
                               int lookaheadFrames,
                               double softKnee) {
    if (limiter == NULL) return;
    if (!isfinite(ceilingDb)) ceilingDb = 0.0;
    if (!isfinite(releaseSeconds)) releaseSeconds = 0.1;
    if (!isfinite(softKnee)) softKnee = 0.95;
    if (releaseSeconds < 0.001) releaseSeconds = 0.001;
    if (releaseSeconds > 10.0) releaseSeconds = 10.0;
    if (lookaheadFrames < 1) lookaheadFrames = 256;
    if (lookaheadFrames > PANGHU_LIMITER_MAX_LOOKAHEAD) lookaheadFrames = PANGHU_LIMITER_MAX_LOOKAHEAD;
    if (softKnee < 0.0) softKnee = 0.0;
    if (softKnee > 1.0) softKnee = 1.0;

    pthread_mutex_lock(&limiter->lock);
    limiter->pendingEnabled = enabled ? 1 : 0;
    limiter->pendingCeiling = db_to_linear(ceilingDb);
    limiter->pendingRelease = releaseSeconds;
    limiter->pendingLookahead = lookaheadFrames;
    limiter->pendingKnee = softKnee;
    limiter->hasPending = 1;
    pthread_mutex_unlock(&limiter->lock);
}

void panghu_limiter_set_output_gain(PanghuLimiter *limiter, double linearGain) {
    if (limiter == NULL) return;
    if (!isfinite(linearGain)) linearGain = 1.0;
    if (linearGain < 0.0) linearGain = 0.0;
    if (linearGain > 3.0) linearGain = 3.0;
    pthread_mutex_lock(&limiter->lock);
    double current = limiter->gainCurrent;
    if (limiter->gainTotal > 0 && limiter->gainDone < limiter->gainTotal) {
        double t = (double)(limiter->gainDone + 1) / limiter->gainTotal;
        current = limiter->gainFrom + (limiter->gainTo - limiter->gainFrom) * t;
    }
    limiter->gainFrom = current;
    limiter->gainTo = linearGain;
    limiter->gainTotal = fade_frames(limiter->sampleRate);
    limiter->gainDone = 0;
    pthread_mutex_unlock(&limiter->lock);
}

void panghu_limiter_reset(PanghuLimiter *limiter) {
    if (limiter == NULL) return;
    pthread_mutex_lock(&limiter->lock);
    limiter->dequeHead = limiter->dequeCount = 0;
    limiter->tail = limiter->ringFill = 0;
    limiter->env = 1.0f;
    limiter->gainFrom = limiter->gainTo = limiter->gainCurrent = 1.0;
    limiter->gainTotal = limiter->gainDone = 0;
    pthread_mutex_unlock(&limiter->lock);
}

/* knee 0.95 软削波（对齐 EchoMusic / md3Music soft_limit_sample）。 */
static float soft_limit(float x, float knee) {
    float m = fabsf(x);
    if (m <= knee) return x;
    float range = 1.0f - knee;
    float limited;
    if (range <= 1e-6f) {
        limited = 1.0f;
    } else {
        limited = knee + range * (1.0f - (float)exp(-(double)(m - knee) / range));
        if (limited > 1.0f) limited = 1.0f;
    }
    return x < 0.0f ? -limited : limited;
}

/* 弹出最老帧：联动峰值包络 -> 软削波 -> 独立输出增益，写入 out[pos..]。 */
static void emit_oldest(PanghuLimiter *limiter, float *out, unsigned long pos,
                        double gain, unsigned int channels) {
    int lookahead = limiter->lookahead;
    float peak = limiter->dequeCount > 0 ? limiter->slotPeak[limiter->deque[limiter->dequeHead]] : 0.0f;
    float target = peak > limiter->ceiling ? limiter->ceiling / peak : 1.0f;
    limiter->env = target < limiter->env
        ? (float)(limiter->env + (target - limiter->env) * limiter->attackCoeff)
        : (float)(limiter->env + (target - limiter->env) * limiter->releaseCoeff);

    int slot = limiter->tail;
    if (limiter->dequeCount > 0 && limiter->deque[limiter->dequeHead] == slot) {
        limiter->dequeHead = (limiter->dequeHead + 1) % lookahead;
        limiter->dequeCount--;
    }
    limiter->tail = (limiter->tail + 1) % lookahead;
    limiter->ringFill--;

    for (unsigned int c = 0; c < channels; c++) {
        float v = soft_limit(limiter->ring[c][slot] * limiter->env, (float)limiter->softKnee);
        v = (float)((double)v * gain);
        if (v > 1.0f) v = 1.0f;
        if (v < -1.0f) v = -1.0f;
        out[pos + c] = v;
    }
}

static void push_frame(PanghuLimiter *limiter, unsigned int channels) {
    int lookahead = limiter->lookahead;
    int slot = (limiter->tail + limiter->ringFill) % lookahead;
    float max = 0.0f;
    for (unsigned int c = 0; c < channels; c++) {
        float x = limiter->preFrame[c];
        if (!isfinite(x)) x = 0.0f;
        limiter->ring[c][slot] = x;
        float a = fabsf(x);
        if (a > max) max = a;
    }
    limiter->slotPeak[slot] = max;
    while (limiter->dequeCount > 0 &&
           limiter->slotPeak[limiter->deque[(limiter->dequeHead + limiter->dequeCount - 1) % lookahead]] <= max) {
        limiter->dequeCount--;
    }
    limiter->deque[(limiter->dequeHead + limiter->dequeCount) % lookahead] = slot;
    limiter->dequeCount++;
    limiter->ringFill++;
}

void panghu_limiter_process(PanghuLimiter *limiter,
                             float *buffer,
                             unsigned long frames,
                             unsigned int channels) {
    if (limiter == NULL || buffer == NULL || frames == 0 || channels == 0) return;
    if (channels > PANGHU_LIMITER_MAX_CHANNELS) channels = PANGHU_LIMITER_MAX_CHANNELS;

    pthread_mutex_lock(&limiter->lock);
    if (limiter->hasPending) {
        int changed = limiter->pendingLookahead != limiter->lookahead ||
                      (limiter->pendingEnabled != limiter->enabled && limiter->pendingEnabled);
        limiter->enabled = limiter->pendingEnabled;
        limiter->ceiling = limiter->pendingCeiling;
        limiter->softKnee = limiter->pendingKnee;
        limiter->lookahead = limiter->pendingLookahead;
        limiter->attackCoeff = (float)(1.0 - pow(1e-6, 1.0 / limiter->lookahead));
        limiter->releaseCoeff = (float)exp(-1.0 / (limiter->pendingRelease * limiter->sampleRate));
        limiter->hasPending = 0;
        if (changed) {
            limiter->dequeHead = limiter->dequeCount = 0;
            limiter->tail = limiter->ringFill = 0;
            limiter->env = 1.0f;
        }
    }
    pthread_mutex_unlock(&limiter->lock);

    if (limiter->channels != (int)channels) {
        limiter->channels = (int)channels;
        limiter->dequeHead = limiter->dequeCount = 0;
        limiter->tail = limiter->ringFill = 0;
        limiter->env = 1.0f;
    }

    unsigned long outPos = 0;
    for (unsigned long frame = 0; frame < frames; frame++) {
        double gain = limiter->gainCurrent;
        if (limiter->gainTotal > 0 && limiter->gainDone < limiter->gainTotal) {
            gain = limiter->gainFrom +
                   (limiter->gainTo - limiter->gainFrom) *
                       (double)(limiter->gainDone + 1) / limiter->gainTotal;
            limiter->gainCurrent = gain;
            limiter->gainDone++;
            if (limiter->gainDone >= limiter->gainTotal) {
                limiter->gainTotal = 0;
                limiter->gainCurrent = limiter->gainTo;
            }
        }

        unsigned long base = frame * channels;
        for (unsigned int c = 0; c < channels; c++) limiter->preFrame[c] = buffer[base + c];

        if (!limiter->enabled) {
            /* 限幅旁路，但响度归一独立级仍然生效。 */
            for (unsigned int c = 0; c < channels; c++) {
                double v = (double)buffer[base + c] * gain;
                if (v > 1.0) v = 1.0;
                if (v < -1.0) v = -1.0;
                buffer[base + c] = (float)v;
            }
            continue;
        }

        if (limiter->ringFill == limiter->lookahead) {
            emit_oldest(limiter, buffer, outPos, gain, channels);
            outPos += channels;
        }
        push_frame(limiter, channels);
    }
    /* 尾帧留在环形缓冲里，下一次 process 继续放；EOS 尾音按 md3 的 drainTail
       语义由调用方在结束时读取（BASS DSP 回调不能追加输出帧，故不在此扩展）。 */
}

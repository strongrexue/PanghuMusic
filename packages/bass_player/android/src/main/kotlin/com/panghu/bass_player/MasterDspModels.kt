package com.panghu.bass_player

import kotlin.math.max
import kotlin.math.min

/** 常量集中，便于注入与校验（对齐 md3 ViperMasterChain）。 */
internal object BassDspConfig {
    const val DEFAULT_HEADROOM_DB = -3.0
    const val MIN_HEADROOM_DB = -24.0
    const val MAX_HEADROOM_DB = 24.0
    const val LOOKAHEAD_FRAMES = 256
    const val SOFT_KNEE = 0.95f
    const val HEADROOM_PRIORITY = -90 // EQ 输出（-100）之后
    const val LIMITER_PRIORITY = -110 // 链末限幅（在 headroom 之后）
    const val LOUDNESS_PRIORITY = -120 // 最终归一化增益
    const val RAMP_STEP_MS = 5L
    const val FADE_MS = 15L
}

/** 纯数据配置 + 纯函数工具：无 Android / BASS 依赖，便于 JVM 单元测试。 */
internal object MasterDspMath {
    const val MIN_NORMALIZATION_DB = -40.0
    val maxNormalizationDb: Double = 20.0 * kotlin.math.log10(3.0) // ≈ +9.54 dB（线性 3×）

    fun dbToLinear(db: Double): Double = Math.pow(10.0, db / 20.0)
    fun clamp(value: Double, minValue: Double, maxValue: Double): Double =
        max(minValue, min(maxValue, value))

    /** dBFS → BASS_BFX_COMPRESSOR2 阈值（[-60,0]，极限限幅取 0 dBFS）。 */
    fun limiterThresholdDb(ceilingDb: Double): Float =
        clamp(ceilingDb, -60.0, 0.0).toFloat()

    /** release 秒 → BASS_BFX_COMPRESSOR2 毫秒（[0.01,5000]）。 */
    fun releaseMs(releaseSeconds: Double): Float =
        clamp(releaseSeconds * 1000.0, 0.01, 5000.0).toFloat()

    /** 软削波：knee 以下直通，以上一阶指数逼近 1.0（对齐 md3 ViperMasterChain.softLimit）。 */
    fun softLimit(x: Float, knee: Float = 0.95f): Float {
        val m = kotlin.math.abs(x)
        if (m.isNaN() || m.isInfinite() || m <= knee) {
            return if (!x.isNaN() && !x.isInfinite()) x else 0f
        }
        val range = 1f - knee
        val limited = knee + range * (1.0 - Math.exp(-((m - knee) / range).toDouble())).toFloat()
        return (if (x < 0) -limited else limited).coerceIn(-1f, 1f)
    }

    /** 15ms 线性淡化：从起点到目标等分 steps 步，末步必为目标值（纯函数）。 */
    fun fadeSteps(fromGain: Float, targetGain: Float, steps: Int): List<Float> {
        if (steps <= 1) return listOf(targetGain)
        val count = max(2, steps)
        return (1..count).map { fromGain + (targetGain - fromGain) * it / count.toFloat() }
    }
}

internal data class MasterLimiterConfig(
    val enabled: Boolean = false,
    val thresholdDb: Double = 0.0,
    val releaseSeconds: Double = 0.1,
    val lookaheadFrames: Int = BassDspConfig.LOOKAHEAD_FRAMES,
    val softKnee: Float = BassDspConfig.SOFT_KNEE,
) {
    companion object {
        val DISABLED = MasterLimiterConfig()
    }
}

internal data class LoudnessNormalizationConfig(
    val enabled: Boolean = false,
    val targetDb: Double = 0.0,
    val minDb: Double = MasterDspMath.MIN_NORMALIZATION_DB,
    val maxDb: Double = MasterDspMath.maxNormalizationDb,
) {
    companion object {
        val DISABLED = LoudnessNormalizationConfig()
    }
}

internal enum class GlobalEffect {
    EQUALIZER, MASTER_LIMITER, LOUDNESS_NORMALIZATION;

    companion object {
        fun fromWire(value: String?): GlobalEffect? = when (value) {
            "equalizer", "eq" -> EQUALIZER
            "masterLimiter", "limiter" -> MASTER_LIMITER
            "loudnessNormalization", "loudness", "normalization" -> LOUDNESS_NORMALIZATION
            else -> null
        }
    }
}

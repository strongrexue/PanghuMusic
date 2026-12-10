package com.panghu.bass_player

import com.un4seen.bass.BASS
import com.un4seen.bass.BASS_FX
import java.util.concurrent.CopyOnWriteArrayList

/**
 * md3 风格母带 DSP：BASS_FX BQF EQ（已有）+ 新增 headroom / lookahead 限幅 / 响度归一。
 *
 * 参考 md3Music 的 ViperMasterChain / ViperMasterProcessor / NormalizationGainAudioSink：
 * - headroom 默认 -3dB，EQ 后固定预衰减，防止提升段削波；
 * - lookahead 256 帧、release 0.1s：BASS_FX 无原生 lookahead/软削波/峰值包络，
 *   故用 COMPRESSOR2 在 DSP 链末尾做近似限幅，softLimit 暴露为纯函数供上层/测试使用；
 *   比 md3 逐样本单调队列峰值检测精度低（无真实预读，attack 只能做到 0.01ms）；
 * - 响度归一：BASS 只有 FX 级 BFX_VOLUME，无 AudioSink PCM 回调，故退化为动态增益
 *   （dB→线性，钳 [-40,+9.54]），主/辅播放器由静态广播覆盖；精度与 PCM 就地缩放不同：
 *   FX 作用于解码后 float 样本，不改输入 buffer、不返回重试，故无重复缩放风险。
 * - 15ms 参数淡化：Handler 每 5ms 阶梯设置 VOLUME FX，禁止突变。
 *
 * 平台优先级：BASS DSP 回调在 BASSLib Java 中有 DSPPROC，但部分 native 构建缺失
 * BASS_ChannelSetDSP 符号；为避免运行时 UnsatisfiedLinkError，全部用已验证可用的 BASS_FX FX。
 */
internal class BassMasterDsp(
    private val channelProvider: () -> Int,
    private val scheduleRamp: (() -> Unit) -> Unit,
) {
    private data class FxRef(val channel: Int, val handle: Int)

    private var headroomFx: FxRef? = null
    private var limiterFx: FxRef? = null
    private var normalizationFx: FxRef? = null

    @Volatile private var limiter = MasterLimiterConfig.DISABLED
    @Volatile private var normalization = LoudnessNormalizationConfig.DISABLED
    private var headroomDb = BassDspConfig.DEFAULT_HEADROOM_DB
    @Volatile private var headroomGain = MasterDspMath.dbToLinear(BassDspConfig.DEFAULT_HEADROOM_DB).toFloat()
    @Volatile private var normalizationGain = 1f

    /** ramp 状态防抖：同一节点连续调用时取消旧阶梯。 */
    private var headroomRampGeneration = 0
    private var normalizationRampGeneration = 0

    companion object {
        /** 静态实例表（主/辅播放器各一），对齐 md3 ViperMasterProcessor 广播。 */
        private val instances = CopyOnWriteArrayList<BassMasterDsp>()

        fun broadcastEqualizer(params: Map<*, *>) {
            val headroomDb = finite(params["headroomDb"], BassDspConfig.DEFAULT_HEADROOM_DB)
                .coerceIn(BassDspConfig.MIN_HEADROOM_DB, BassDspConfig.MAX_HEADROOM_DB)
            for (dsp in instances) {
                dsp.setHeadroomDb(headroomDb)
            }
        }

        fun broadcastMasterLimiter(params: Map<*, *>) {
            val config = parseLimiter(params)
            for (dsp in instances) dsp.setLimiter(config)
        }

        fun broadcastLoudnessNormalization(params: Map<*, *>) {
            val config = parseNormalization(params)
            for (dsp in instances) dsp.setNormalization(config)
        }

        fun parseLimiter(params: Map<*, *>): MasterLimiterConfig = MasterLimiterConfig(
            enabled = params["enabled"] == true,
            thresholdDb = finite(params["thresholdDb"], 0.0).coerceIn(-60.0, 0.0),
            releaseSeconds = finite(
                params["release"] ?: params["releaseSeconds"],
                0.1,
            ).coerceIn(0.00001, 5.0),
            lookaheadFrames = (params["lookaheadFrames"] as? Number)?.toInt()?.coerceIn(0, 4096)
                ?: BassDspConfig.LOOKAHEAD_FRAMES,
            softKnee = finite(params["softKnee"], BassDspConfig.SOFT_KNEE.toDouble())
                .toFloat().coerceIn(0.5f, 1f),
        )

        fun parseNormalization(params: Map<*, *>): LoudnessNormalizationConfig {
            val rawMin = finite(params["minDb"], MasterDspMath.MIN_NORMALIZATION_DB)
            val rawMax = finite(params["maxDb"], MasterDspMath.maxNormalizationDb)
            val min = minOf(rawMin, rawMax)
            val max = maxOf(rawMin, rawMax)
            val target = finite(params["targetDb"], 0.0)
            return LoudnessNormalizationConfig(
                enabled = params["enabled"] == true,
                targetDb = target.coerceIn(min, max),
                minDb = min,
                maxDb = max,
            )
        }

        private fun finite(value: Any?, fallback: Double): Double {
            val number = (value as? Number)?.toDouble() ?: fallback
            return if (number.isFinite()) number else fallback
        }
    }

    init {
        instances.addIfAbsent(this)
    }

    fun close() {
        instances.remove(this)
        headroomRampGeneration++
        normalizationRampGeneration++
        detach(headroomFx, "headroom")
        detach(limiterFx, "limiter")
        detach(normalizationFx, "normalization")
        headroomFx = null
        limiterFx = null
        normalizationFx = null
    }

    /** 每次 load 后调用，重挂 FX 到新 stream（headroom 常开，其余按开关）。 */
    fun attachToCurrentChannel() {
        val channel = channelProvider()
        // close() 在换曲时注销过，load 后重新登记，保证静态广播持续可达。
        instances.addIfAbsent(this)
        if (channel == 0) return
        ensureHeadroom(channel)
        applyLimiterState(channel)
        applyNormalizationState(channel)
    }

    fun setHeadroomDb(db: Double) {
        headroomDb = db.coerceIn(BassDspConfig.MIN_HEADROOM_DB, BassDspConfig.MAX_HEADROOM_DB)
        val channel = channelProvider()
        if (channel == 0) return
        val handle = ensureHeadroom(channel)
        rampGain(handle, headroomGain, MasterDspMath.dbToLinear(headroomDb).toFloat(), true)
    }

    fun setLimiter(config: MasterLimiterConfig) {
        limiter = config
        val channel = channelProvider()
        if (channel == 0) return
        applyLimiterState(channel)
    }

    fun setNormalization(config: LoudnessNormalizationConfig) {
        normalization = config
        val channel = channelProvider()
        if (channel == 0) return
        applyNormalizationState(channel)
    }

    private fun applyLimiterState(channel: Int) {
        if (limiter.enabled) {
            applyLimiter(ensureLimiter(channel))
        } else {
            detach(limiterFx, "limiter")
            limiterFx = null
        }
    }

    private fun applyNormalizationState(channel: Int) {
        if (!normalization.enabled) {
            detach(normalizationFx, "normalization")
            normalizationFx = null
            return
        }
        val handle = ensureNormalization(channel)
        rampGain(handle, normalizationGain, MasterDspMath.dbToLinear(normalization.targetDb).toFloat(), false)
    }

    private fun ensureHeadroom(channel: Int): Int {
        headroomFx?.let { if (it.channel == channel) return it.handle }
        detach(headroomFx, "headroom")
        val handle = attachVolume(channel, BassDspConfig.HEADROOM_PRIORITY, "headroom")
        headroomFx = FxRef(channel, handle)
        // 初始值与 EQ 的 outputGain（默认 0dB）分离：headroom 独立 -3dB，不叠加进 setGain 的 outputGain。
        headroomGain = MasterDspMath.dbToLinear(headroomDb).toFloat()
        setGain(handle, headroomGain, "headroom")
        return handle
    }

    private fun ensureLimiter(channel: Int): Int {
        limiterFx?.let { if (it.channel == channel) return it.handle }
        detach(limiterFx, "limiter")
        val handle = BASS.BASS_ChannelSetFX(channel, BASS_FX.BASS_FX_BFX_COMPRESSOR2, BassDspConfig.LIMITER_PRIORITY)
        if (handle == 0) fail("attach limiter")
        limiterFx = FxRef(channel, handle)
        applyLimiter(handle)
        return handle
    }

    private fun applyLimiter(handle: Int) {
        val config = limiter
        val params = BASS_FX.BASS_BFX_COMPRESSOR2().apply {
            fGain = 0f
            fThreshold = MasterDspMath.limiterThresholdDb(config.thresholdDb)
            // 接近 ∞:1 硬限幅；BASS_FX 无 lookahead 参数，取最快 attack 让增益尽快跟随峰值，
            // lookaheadFrames 仅作为配置/文档保留（无真实预读缓冲）。
            fRatio = 100f
            fAttack = 0.01f
            fRelease = MasterDspMath.releaseMs(config.releaseSeconds)
            lChannel = BASS_FX.BASS_BFX_CHANNONE
        }
        if (!BASS.BASS_FXSetParameters(handle, params)) fail("configure limiter")
    }

    private fun ensureNormalization(channel: Int): Int {
        normalizationFx?.let { if (it.channel == channel) return it.handle }
        detach(normalizationFx, "normalization")
        val handle = attachVolume(channel, BassDspConfig.LOUDNESS_PRIORITY, "normalization")
        normalizationFx = FxRef(channel, handle)
        // 默认 1.0（旁路）；开启动作由 rampGain 15ms 过渡。
        normalizationGain = MasterDspMath.dbToLinear(normalization.targetDb).toFloat()
        setGain(handle, normalizationGain, "normalization")
        return handle
    }

    private fun attachVolume(channel: Int, priority: Int, label: String): Int {
        val handle = BASS.BASS_ChannelSetFX(channel, BASS_FX.BASS_FX_BFX_VOLUME, priority)
        if (handle == 0) fail("attach $label")
        return handle
    }

    /** 音量阶梯淡化：15ms / 5ms 共 3 步，末步落目标；rampGeneration 防串扰。 */
    private fun rampGain(handle: Int, from: Float, target: Float, isHeadroom: Boolean) {
        if (handle == 0) return
        val generation = if (isHeadroom) ++headroomRampGeneration else ++normalizationRampGeneration
        val steps = MasterDspMath.fadeSteps(from, target, (BassDspConfig.FADE_MS / BassDspConfig.RAMP_STEP_MS).toInt())
        steps.forEachIndexed { index, value ->
            // 第一拍立即落下当前值，后续每 RAMP_STEP_MS 一步，整体覆盖 FADE_MS。
            if (index == 0) applyRampStep(handle, generation, value, isHeadroom)
            else scheduleRamp { applyRampStep(handle, generation, value, isHeadroom) }
        }
    }

    private fun applyRampStep(handle: Int, generation: Int, value: Float, isHeadroom: Boolean) {
        val current = if (isHeadroom) headroomRampGeneration else normalizationRampGeneration
        if (generation == current) {
            setGain(handle, value, if (isHeadroom) "headroom" else "normalization")
            if (isHeadroom) headroomGain = value else normalizationGain = value
        }
    }

    private fun setGain(handle: Int, gain: Float, label: String) {
        val params = BASS_FX.BASS_BFX_VOLUME().apply {
            lChannel = BASS_FX.BASS_BFX_CHANNONE
            fVolume = gain
        }
        if (!BASS.BASS_FXSetParameters(handle, params)) fail("configure $label")
    }

    private fun fail(operation: String): Nothing {
        val code = BASS.BASS_ErrorGetCode()
        // 用通用异常由 MethodChannel 的 Throwable 兜底分支统一返回错误。
        throw IllegalStateException("BASS DSP $operation failed (code=$code)")
    }

    private fun detach(ref: FxRef?, label: String) {
        if (ref == null) return
        if (!BASS.BASS_ChannelRemoveFX(ref.channel, ref.handle)) {
            android.util.Log.w("PanghuBassDsp", "Unable to detach $label, bassCode=${BASS.BASS_ErrorGetCode()}")
        }
    }

}


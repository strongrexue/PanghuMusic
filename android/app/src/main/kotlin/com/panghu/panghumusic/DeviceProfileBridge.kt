package com.panghu.panghumusic

import android.app.ActivityManager
import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

private const val DEVICE_PROFILE_CHANNEL = "panghu_music/device_profile"

class DeviceProfileBridge(context: Context, messenger: BinaryMessenger) {
    private val appContext = context.applicationContext

    init {
        MethodChannel(messenger, DEVICE_PROFILE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "shouldReduceEffects") {
                result.success(shouldReduceEffects(appContext))
            } else {
                result.notImplemented()
            }
        }
    }

    private fun shouldReduceEffects(context: Context): Boolean = runCatching {
        if (context.packageManager.hasSystemFeature("android.hardware.type.automotive")) {
            return@runCatching true
        }
        val characteristics = runCatching {
            Class.forName("android.os.SystemProperties")
                .getMethod("get", String::class.java)
                .invoke(null, "ro.build.characteristics") as? String
        }.getOrNull().orEmpty()
        if (characteristics.contains("car", ignoreCase = true)) {
            return@runCatching true
        }
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        activityManager?.isLowRamDevice == true
    }.getOrDefault(false)
}

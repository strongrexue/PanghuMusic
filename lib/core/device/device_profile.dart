import 'dart:io';

import 'package:flutter/services.dart';

/// Runtime device capability signal used to degrade expensive visual effects.
class DeviceProfile {
  static const _channel = MethodChannel('panghu_music/device_profile');

  static bool reduceEffects = false;

  static Future<void> detect() async {
    try {
      if (!Platform.isAndroid) return;
      final result = await _channel.invokeMethod<bool>('shouldReduceEffects');
      reduceEffects = result ?? false;
    } catch (_) {
      reduceEffects = false;
    }
  }
}

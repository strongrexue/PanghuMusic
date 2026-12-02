// PanghuMusic iOS —— Apple Music 流插件。
//
// Dart 侧直接用 FFI 调 Temari 静态库（符号链进主程序，
// DynamicLibrary.process() 取），不走 MethodChannel，
// 这里只做 Flutter 插件注册，让 podspec 的 Temari.xcframework 能链进应用。
// Android 仍走 `cy_shine_music/apple_music_stream` MethodChannel（Kotlin 实现）。
// Windows 同样走 Dart FFI（temari.dll）。
import Flutter

public final class AppleMusicStreamPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    // No method channel: the Dart FFI layer loads Temari directly.
  }
}

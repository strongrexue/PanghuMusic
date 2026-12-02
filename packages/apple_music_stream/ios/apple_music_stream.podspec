Pod::Spec.new do |s|
  s.name             = 'apple_music_stream'
  s.version          = '0.1.0'
  s.summary          = 'Apple Music HLS sample decryption and seekable M4A streams for BASS.'
  s.description      = <<-DESC
iOS 侧 Apple Music 流：Dart FFI 直调 Temari（`Temari.framework/Temari`），
复用 Windows 端的纯 Dart 实现（HLS 清单解析、MP4 重建、本地回环服务）。
Android 仍走 MethodChannel（Kotlin 实现）。
                       DESC
  s.homepage         = 'https://github.com/KevinllBin/PanghuMusic'
  s.license          = { :type => 'MIT' }
  s.author           = { 'PanghuMusic iOS port' => 'noreply@localhost' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.0'

  # Temari 二进制不入库：由 tool/build_temari_ios.sh 在 pod install 之前从
  # temari/（vendored Rust 源码，SyngUp/Temari 0.3.1）现编成 Temari.xcframework 填入。
  # 缺失时直接给出可操作的中文报错，而不是让编译在别处以晦涩信息失败。
  frameworks = Dir.glob(File.join(__dir__, 'Frameworks', '*.xcframework'))
  if frameworks.empty?
    raise <<-MSG

[apple_music_stream] 未找到 Temari iOS 二进制。

  请先在项目根目录执行：
      bash tool/build_temari_ios.sh

  该脚本会从 packages/apple_music_stream/temari/（SyngUp/Temari 0.3.1 源码）
  编译 aarch64-apple-ios 与 aarch64-apple-ios-sim 两个切片，打包成
  Temari.xcframework。

    MSG
  end
  s.vendored_frameworks = 'Frameworks/*.xcframework'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    # 显式给出 xcframework 的搜索路径与链接参数（与 bass_player 同款做法）：
    # CocoaPods 的 vendored_frameworks 在「Flutter Podfile（use_frameworks!）
    # + 本地 path 插件」组合下可能只把资源纳入 embed，不生成 -framework 链接
    # 参数；Dart 的 DynamicLibrary.open('Temari.framework/Temari') 运行时会
    # 因找不到镜像而失败。两项同时给上最稳。
    'FRAMEWORK_SEARCH_PATHS' => '$(inherited) "$(PODS_TARGET_SRCROOT)/Frameworks"',
    'OTHER_LDFLAGS' => '$(inherited) -framework Temari'
  }
end

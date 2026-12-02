Pod::Spec.new do |s|
  s.name             = 'apple_music_stream'
  s.version          = '0.1.0'
  s.summary          = 'Apple Music HLS sample decryption and seekable M4A streams for BASS.'
  s.description      = <<-DESC
iOS 侧 Apple Music 流：Dart FFI 直调 Temari 静态库（符号链进主程序，
`DynamicLibrary.process()` 取），复用 Windows 端的纯 Dart 实现
（HLS 清单解析、MP4 重建、本地回环服务）。Android 仍走 MethodChannel
（Kotlin 实现）。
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
  }

  # Temari 是静态库（libtemari.a 在 xcframework 里），不是动态 framework：
  # 不要再给 -framework Temari（没有这个 framework，链接会报找不到）。
  # 另外，三个 FFI 符号只在 Dart 运行时经 DynamicLibrary.process() 动态查找，
  # 链接期没有任何静态引用，链接器会把它们当成无用符号直接丢掉；
  # -u 强制最终链接把这三个符号从 libtemari.a 里拉进主程序二进制。
  # 这项必须落在用户目标（Runner）上，pod 自身的静态归档环节用不上它。
  # 用 -Wl,-u,_SYM 而非多个 -u：Xcode 合并 OTHER_LDFLAGS 会按 token 去重，
  # 重复的 -u 被折叠成一个，后面的符号变成裸参数被 ld 当成文件名
  # （报 No such file or directory: '_tmpl_xxx'）。-Wl, 前缀让三个 token
  # 各不相同，clang 仍会把它们展开成独立的 ld -u symbol 参数。
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '$(inherited) -Wl,-u,_tmpl_from_json -Wl,-u,_decrypt_sample_ffi -Wl,-u,_tmpl_destroy'
  }
end

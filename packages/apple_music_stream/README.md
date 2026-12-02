# Apple Music stream bridge

Uses the user's IKUN card to fetch per-track Temari templates, reads HLS byte
ranges, decrypts samples locally, and exposes a seekable M4A on `127.0.0.1` for
the existing BASS player and download service. The card is never part of the
loopback URL, CDN requests, persisted track metadata, or error diagnostics.

Each caller owns a session. Release cancels pending preparation, closes sample
decryptors and drops the bounded (24 MiB) fragment cache. The virtual MP4 has a
complete sample index, so a seek can fetch its target fragment immediately.
The bridge works in a Flutter engine without an Android Activity.

## Upstream sources

The MP4 parsing, sample reconstruction, indexing, virtual reader, JNI adapter
and Temari binaries are adapted from [ikunshare/kunyin](https://github.com/ikunshare/kunyin)
at commit `a76f2f353be1508bc92ac68654a27885709c0dbe`. See `LICENSE.kunyin`.
`libtemari.so` binaries are copied unchanged from that commit's
`app/src/main/jniLibs/<ABI>/libtemari.so`. Their Rust source and build script are
under `app/src/main/cpp/temari` at the same commit; the original project is
[WorldObservationLog/Temari](https://github.com/WorldObservationLog/Temari).
See `LICENSE.temari`. All four upstream ABIs are included for release CI;
local APK builds follow the app's requested target platform.

## iOS

iOS 没有预编译的 Temari 二进制：`Temari.xcframework` 由
`tool/build_temari_ios.sh` 在构建时从 `temari/`（vendored Rust 源码，
SyngUp/Temari 0.3.1 @ 85c6762）现编（`aarch64-apple-ios` + `aarch64-apple-ios-sim`
两个切片），`ios/apple_music_stream.podspec` 以 `vendored_frameworks` 引用，
缺失时 pod install 直接报中文错。Dart 侧复用 Windows 端的纯 Dart FFI 实现
（`lib/src/ffi_stream.dart` + `lib/src/ffi_temari.dart`），通过
`DynamicLibrary.open('Temari.framework/Temari')` 加载；Android 仍走
MethodChannel（Kotlin 实现）。

## Verification

The JVM tests exercise HLS key rotation and HTTP byte ranges. The live test is
opt-in and requires the `appleMusicTestCardFile` and `appleMusicTestOutputDir`
Gradle properties. Host JNI libraries built from the same sources can be
selected with `appleNativeTestDir`. No credentials or templates are stored in
test fixtures. Normal tests skip live service access.

# Temari Rust 源码（iOS 构建用）

Apple Music FairPlay SAMPLE-AES 解密库，纯 std、零第三方依赖，编译为 cdylib，
导出 `tmpl_from_json` / `decrypt_sample_ffi` / `tmpl_destroy`（见上游 FFI.md）。

- 上游：https://github.com/SyngUp/Temari（原 WorldObservationLog/Temari）
- 版本：0.3.1，commit `85c6762`（master，2026-12-02 拉取）
- 本目录文件与上游该 commit 逐字节一致，未改动（`Cargo.toml` / `Cargo.lock` /
  `rust-toolchain.toml` / `LICENSE` / `src/*.rs`）。

用途：iOS 端没有预编译的 Temari 二进制，CI 在 macOS runner 上用
`tool/build_temari_ios.sh` 现编 `aarch64-apple-ios` + `aarch64-apple-ios-sim`
两个切片，打包成 `Temari.xcframework` 供 `ios/apple_music_stream.podspec`
引用。Android 的 `libtemari.so` 与 Windows 的 `temari.dll` 仍是各自的预编译
二进制（见包 README 的 Upstream sources），与这里的源码版本不一定相同；
三端共用同一套 FFI 签名与模板 JSON 格式（`ctx`/`state` base64 + `rcx`/`rax`/
`rdx`/`r9`/`rbp` 十六进制），Dart 侧原样透传模板，不做版本区分。

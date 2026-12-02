#!/usr/bin/env bash
# 从 vendored Rust 源码现编 Temari iOS 二进制，打包成 xcframework。
#
# 为什么在构建时现编而不是入库：
#   Temari 是 Rust 静态库（SyngUp/Temari 0.3.1，源码在
#   packages/apple_music_stream/temari/），iOS 需要 aarch64-apple-ios（真机）
#   与 aarch64-apple-ios-sim（模拟器）两个切片；预编译二进制不入库，
#   构建时从源码现编，与 BASS 二进制构建时下载的思路一致。
#
# 为什么是静态库而不是动态库：
#   App 的 Podfile（Flutter 默认）用 `use_frameworks! :linkage => :static`，
#   CocoaPods 拒绝安装含动态库的 vendored xcframework（"can only have one
#   kind of libraries"）。编成静态库（libtemari.a）后与静态链接一致，
#   Dart 侧经 DynamicLibrary.process() 取符号。
#
# 用法：
#   bash tool/build_temari_ios.sh            # 编到 packages/apple_music_stream/ios/Frameworks/
#   FORCE=1 bash tool/build_temari_ios.sh    # 强制重编（默认源码未变时跳过）
#
# 要求：macOS + Xcode（iOS SDK）+ 网络（首次装 rustup 工具链）。
# 产物：packages/apple_music_stream/ios/Frameworks/Temari.xcframework
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CRATE="$ROOT/packages/apple_music_stream/temari"
OUT="$ROOT/packages/apple_music_stream/ios/Frameworks"
XCF="$OUT/Temari.xcframework"

# 源码未变且产物已存在就跳过（CI 每次都是干净检出，一定会编）。
if [ "${FORCE:-0}" != "1" ] && [ -d "$XCF" ]; then
  if ! find "$CRATE" -type f -newer "$XCF/Info.plist" -print -quit | grep -q .; then
    echo "[skip] Temari.xcframework 已是最新（源码未变）。强制重编：FORCE=1 bash tool/build_temari_ios.sh"
    exit 0
  fi
fi

# cargo 不存在就装 rustup；vendored 的 rust-toolchain.toml 会让 cargo
# 在首次运行时自动装 1.97.1 工具链。
if ! command -v cargo >/dev/null 2>&1; then
  if [ -f "$HOME/.cargo/bin/cargo" ]; then
    export PATH="$HOME/.cargo/bin:$PATH"
  else
    echo "[fetch] 安装 rustup ..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
      | sh -s -- -y --default-toolchain none --profile minimal
    export PATH="$HOME/.cargo/bin:$PATH"
  fi
fi

# rustup 按当前目录向上找 rust-toolchain.toml，--manifest-path 不算。
# 不 cd 进去就用 runner 默认 1.100.0，产出的 object LLVM 23 太新，
# Xcode 26.6 的 nm/ld 报 Unknown attribute kind (105)。
cd "$CRATE"

# vendored Cargo.toml 开了 lto=true，rustc 会把 object 写成 LLVM bitcode；
# Xcode 26.6 自带的 nm/ld（LLVM 21）读不了 1.97.1（LLVM 22）产的新 attribute
# （Unknown attribute kind 105），静态库在 Xcode 链接阶段会失败。
# 这里用 cargo 的环境变量覆盖 profile 设置，不改 vendored 源码。
export CARGO_PROFILE_RELEASE_LTO=off

rustup target add aarch64-apple-ios aarch64-apple-ios-sim

for target in aarch64-apple-ios aarch64-apple-ios-sim; do
  echo "[build] $target ..."
  # --crate-type staticlib 覆盖 vendored Cargo.toml 里的 ["rlib", "cdylib"]，
  # 不改 vendored 源码；只产出 libtemari.a（静态库）。
  cargo rustc --release --target "$target" \
    --manifest-path "$CRATE/Cargo.toml" --crate-type staticlib
done

DEVICE="$CRATE/target/aarch64-apple-ios/release/libtemari.a"
SIM="$CRATE/target/aarch64-apple-ios-sim/release/libtemari.a"
for lib in "$DEVICE" "$SIM"; do
  [ -f "$lib" ] || { echo "[error] 未生成 $lib"; exit 1; }
done

# 导出的三个 FFI 符号必须齐全，缺了 Dart 侧 DynamicLibrary.process() 的
# lookupFunction 当场就找不到符号。nm 对 .a 静态库同样适用。
for lib in "$DEVICE" "$SIM"; do
  for sym in tmpl_from_json decrypt_sample_ffi tmpl_destroy; do
    if ! nm -gU "$lib" | grep -q " _${sym}\$"; then
      echo "[error] $lib 缺少符号 $sym"
      exit 1
    fi
  done
done

mkdir -p "$OUT"
rm -rf "$XCF"
xcodebuild -create-xcframework \
  -library "$DEVICE" \
  -library "$SIM" \
  -output "$XCF"

echo
echo "[done] $XCF"
find "$XCF" -name '*.a' | sed 's/^/       /'
echo "[done] 现在可以执行: cd <项目根> && flutter pub get && (cd ios && pod install)"

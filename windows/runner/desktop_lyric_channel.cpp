#include "desktop_lyric_channel.h"

#include <flutter/encodable_value.h>

#include <cstdint>
#include <functional>
#include <string>
#include <utility>
#include <variant>

#include "debug_log.h"
#include "desktop_lyric_window.h"

namespace {

using EncodableValue = flutter::EncodableValue;
using EncodableMap = flutter::EncodableMap;
using EncodableList = flutter::EncodableList;

std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) return std::wstring();
  const int size = ::MultiByteToWideChar(CP_UTF8, 0, utf8.data(),
                                         static_cast<int>(utf8.size()), nullptr,
                                         0);
  if (size <= 0) return std::wstring();
  std::wstring result(static_cast<size_t>(size), L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, utf8.data(), static_cast<int>(utf8.size()),
                        result.data(), size);
  return result;
}

std::string MapString(const EncodableMap& map, const std::string& key) {
  const auto it = map.find(EncodableValue(key));
  if (it == map.end() || !std::holds_alternative<std::string>(it->second)) {
    return std::string();
  }
  return std::get<std::string>(it->second);
}

int MapInt(const EncodableMap& map, const std::string& key, int fallback = 0) {
  const auto it = map.find(EncodableValue(key));
  if (it == map.end()) return fallback;
  if (std::holds_alternative<std::int32_t>(it->second)) {
    return std::get<std::int32_t>(it->second);
  }
  if (std::holds_alternative<std::int64_t>(it->second)) {
    return static_cast<int>(std::get<std::int64_t>(it->second));
  }
  if (std::holds_alternative<double>(it->second)) {
    return static_cast<int>(std::get<double>(it->second));
  }
  return fallback;
}

bool MapBool(const EncodableMap& map, const std::string& key) {
  const auto it = map.find(EncodableValue(key));
  return it != map.end() && std::holds_alternative<bool>(it->second) &&
         std::get<bool>(it->second);
}

double MapDouble(const EncodableMap& map, const std::string& key,
                 double fallback) {
  const auto it = map.find(EncodableValue(key));
  if (it == map.end()) return fallback;
  if (std::holds_alternative<double>(it->second)) {
    return std::get<double>(it->second);
  }
  if (std::holds_alternative<std::int32_t>(it->second)) {
    return static_cast<double>(std::get<std::int32_t>(it->second));
  }
  return fallback;
}

}  // namespace

DesktopLyricChannel::DesktopLyricChannel(flutter::BinaryMessenger* messenger)
    : channel_(std::make_unique<flutter::MethodChannel<EncodableValue>>(
          messenger, "panghu_music/desktop_lyric",
          &flutter::StandardMethodCodec::GetInstance())) {
  DebugLog("DesktopLyricChannel constructed");
  DesktopLyricWindow::Instance().SetLockedCallback([this](bool locked) {
    SendEvent(locked ? "lyricsLocked" : "lyricsUnlocked");
  });
  channel_->SetMethodCallHandler(
      [this](const MethodCall& call, std::unique_ptr<MethodResult> result) {
        HandleMethodCall(call, std::move(result));
      });
}

DesktopLyricChannel::~DesktopLyricChannel() {
  channel_->SetMethodCallHandler(nullptr);
  DesktopLyricWindow::Instance().SetLockedCallback(nullptr);
}

void DesktopLyricChannel::SetWindowDarkCallback(
    std::function<void(bool dark)> callback) {
  window_dark_callback_ = std::move(callback);
}

void DesktopLyricChannel::SendEvent(const std::string& event,
                                    flutter::EncodableMap args) {
  channel_->InvokeMethod(
      event, std::make_unique<flutter::EncodableValue>(std::move(args)));
}

void DesktopLyricChannel::HandleMethodCall(const MethodCall& call,
                                           std::unique_ptr<MethodResult> result) {
  const std::string& method = call.method_name();
  DebugLog("HandleMethodCall: %s", method.c_str());
  if (method == "initialize") {
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "show") {
    DesktopLyricWindow::Instance().Show();
    DebugLog("show handled, IsVisible=%d",
             DesktopLyricWindow::Instance().IsVisible() ? 1 : 0);
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "hide") {
    DesktopLyricWindow::Instance().Hide();
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "setWindowDark") {
    const bool dark = call.arguments() != nullptr &&
                      std::holds_alternative<bool>(*call.arguments()) &&
                      std::get<bool>(*call.arguments());
    DebugLog("setWindowDark dark=%d callback=%d", dark ? 1 : 0,
             window_dark_callback_ ? 1 : 0);
    if (window_dark_callback_) {
      window_dark_callback_(dark);
    }
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "updateProgress") {
    if (call.arguments() == nullptr ||
        !std::holds_alternative<EncodableMap>(*call.arguments())) {
      result->Error("INVALID_ARGS", "updateProgress expects a map");
      return;
    }
    const auto map = std::get<EncodableMap>(*call.arguments());
    const int position_ms = MapInt(map, "positionMs");
    const bool playing = MapBool(map, "playing");
    DesktopLyricWindow::Instance().UpdateProgress(position_ms, playing);
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "setPlaying") {
    const bool playing = call.arguments() != nullptr &&
                         std::holds_alternative<bool>(*call.arguments()) &&
                         std::get<bool>(*call.arguments());
    DesktopLyricWindow::Instance().SetPlaying(playing);
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "setLocked") {
    const bool locked = call.arguments() != nullptr &&
                        std::holds_alternative<bool>(*call.arguments()) &&
                        std::get<bool>(*call.arguments());
    DesktopLyricWindow::Instance().SetLocked(locked);
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "setBackdropAlpha") {
    int alpha = 0xC0;
    if (call.arguments() != nullptr &&
        std::holds_alternative<EncodableMap>(*call.arguments())) {
      alpha = MapInt(std::get<EncodableMap>(*call.arguments()), "alpha", 0xC0);
    }
    DesktopLyricWindow::Instance().SetBackdropAlpha(alpha);
    result->Success(EncodableValue(true));
    return;
  }
  if (method == "update") {
    if (call.arguments() == nullptr ||
        !std::holds_alternative<EncodableMap>(*call.arguments())) {
      result->Error("INVALID_ARGS", "update expects a map");
      return;
    }
    const auto map = std::get<EncodableMap>(*call.arguments());
    DesktopLyricWindow::Snapshot snapshot;
    snapshot.text = Utf8ToWide(MapString(map, "text"));
    snapshot.translation = Utf8ToWide(MapString(map, "translation"));
    snapshot.roman = Utf8ToWide(MapString(map, "roman"));
    snapshot.line_start_ms = MapInt(map, "lineStartMs");
    snapshot.position_ms = MapInt(map, "positionMs");
    snapshot.playing = MapBool(map, "playing");
    snapshot.seed_argb = static_cast<std::uint32_t>(MapInt(map, "seedArgb", -1));
    snapshot.font_size = static_cast<float>(MapDouble(map, "fontSize", 32.0));

    const auto words_it = map.find(EncodableValue(std::string("words")));
    if (words_it != map.end() &&
        std::holds_alternative<EncodableList>(words_it->second)) {
      for (const EncodableValue& entry :
           std::get<EncodableList>(words_it->second)) {
        if (!std::holds_alternative<EncodableMap>(entry)) continue;
        const auto& word_map = std::get<EncodableMap>(entry);
        DesktopLyricWindow::Word word;
        word.text = Utf8ToWide(MapString(word_map, "t"));
        word.start_ms = MapInt(word_map, "start");
        word.end_ms = MapInt(word_map, "end");
        if (!word.text.empty()) snapshot.words.push_back(std::move(word));
      }
    }
    DebugLog("update text_wide_len=%zu words=%zu playing=%d pos=%d",
             snapshot.text.size(), snapshot.words.size(),
             snapshot.playing ? 1 : 0, snapshot.position_ms);
    DesktopLyricWindow::Instance().SetSnapshot(snapshot);
    result->Success(EncodableValue(true));
    return;
  }
  DebugLog("NotImplemented: %s", method.c_str());
  result->NotImplemented();
}

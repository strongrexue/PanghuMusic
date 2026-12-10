#include "flutter_window.h"

#include <cstdint>
#include <optional>

#include "flutter/generated_plugin_registrant.h"

#include "desktop_lyric_channel.h"
#include "desktop_lyric_window.h"
#include "system_tray.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  // Native desktop-lyric overlay: register our method channel on the same
  // engine (like the other Panghu channels) and bring up the layered window.
  desktop_lyric_channel_ = std::make_unique<DesktopLyricChannel>(
      flutter_controller_->engine()->messenger());
  // Let Dart drive the title bar's dark/light mode to match the in-app theme.
  desktop_lyric_channel_->SetWindowDarkCallback(
      [this](bool dark) { ApplyDarkMode(dark); });
  DesktopLyricWindow::Instance().Create(::GetModuleHandle(nullptr));

  // System tray: closing the main window hides it; the tray menu restores it
  // or exits. Desktop lyric toggle lives in the same menu.
  SystemTray::Callbacks callbacks;
  callbacks.on_restore = [this]() { RestoreFromTray(); };
  callbacks.on_exit = [this]() { QuitFromTray(); };
  callbacks.on_toggle_lyrics = [this](bool visible) {
    if (desktop_lyric_channel_) {
      desktop_lyric_channel_->SendEvent(visible ? "lyricsShown" : "lyricsHidden");
    }
  };
  callbacks.on_play_pause = [this]() {
    if (desktop_lyric_channel_) desktop_lyric_channel_->SendEvent("trayPlayPause");
  };
  callbacks.on_next = [this]() {
    if (desktop_lyric_channel_) desktop_lyric_channel_->SendEvent("trayNext");
  };
  callbacks.on_previous = [this]() {
    if (desktop_lyric_channel_) desktop_lyric_channel_->SendEvent("trayPrevious");
  };
  callbacks.on_click_through = [this](bool enabled) {
    if (desktop_lyric_channel_) {
      desktop_lyric_channel_->SendEvent(enabled ? "lyricsClickThrough"
                                                : "lyricsClickThroughOff");
    }
  };
  callbacks.on_set_backdrop_alpha = [this](int alpha) {
    if (desktop_lyric_channel_) {
      desktop_lyric_channel_->SendEvent(
          "traySetBackdropAlpha",
          flutter::EncodableMap{
              {flutter::EncodableValue("alpha"),
               flutter::EncodableValue(static_cast<int32_t>(alpha))}});
    }
  };
  SystemTray::Instance().Create(::GetModuleHandle(nullptr), callbacks);

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  SystemTray::Instance().Destroy();
  desktop_lyric_channel_.reset();
  DesktopLyricWindow::Instance().Destroy();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::RestoreFromTray() {
  HWND hwnd = GetHandle();
  if (hwnd != nullptr) {
    // SW_RESTORE also un-minimizes a window that was minimized to the taskbar;
    // SW_SHOW does not. It still reveals a window hidden to the tray.
    ::ShowWindow(hwnd, SW_RESTORE);
    ::SetForegroundWindow(hwnd);
  }
}

void FlutterWindow::QuitFromTray() {
  HWND hwnd = GetHandle();
  if (hwnd != nullptr) {
    ::PostMessageW(hwnd, WM_CLOSE, 0x5048, 0);
  }
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_CLOSE:
      // Hide to tray instead of closing the app. WM_CLOSE from QuitFromTray
      // carries a marker so the exit action can still tear the app down.
      if (wparam == 0x5048) {
        return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
      }
      ::ShowWindow(hwnd, SW_HIDE);
      return 0;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

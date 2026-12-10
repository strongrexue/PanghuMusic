#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <shobjidl.h>
#include <windows.h>

#include <string>

#include "desktop_lyric_window.h"
#include "flutter_window.h"
#include "utils.h"

namespace {

// Hotkey that toggles true click-through, e.g. "Ctrl+Alt+L". Registered at
// startup; if another app already owns it, registration silently fails and the
// tray menu remains the guaranteed escape hatch.
constexpr wchar_t kClickThroughHotkey[] = L"Ctrl+Alt+L";
constexpr int kClickThroughHotkeyId = 1;

struct HotkeySpec {
  UINT modifiers = 0;
  UINT key = 0;
  bool valid = false;
};

HotkeySpec ParseHotkey(const wchar_t* text) {
  HotkeySpec spec;
  if (text == nullptr) return spec;
  std::wstring rest(text);
  size_t start = 0;
  while (start <= rest.size()) {
    const size_t end = rest.find(L'+', start);
    std::wstring token = rest.substr(start, end == std::wstring::npos
                                                ? std::wstring::npos
                                                : end - start);
    // trim whitespace
    const size_t a = token.find_first_not_of(L" \t");
    const size_t b = token.find_last_not_of(L" \t");
    token = (a == std::wstring::npos) ? std::wstring()
                                      : token.substr(a, b - a + 1);
    if (!token.empty()) {
      if (token == L"Ctrl" || token == L"CTRL" || token == L"Control") {
        spec.modifiers |= MOD_CONTROL;
      } else if (token == L"Alt" || token == L"ALT") {
        spec.modifiers |= MOD_ALT;
      } else if (token == L"Shift" || token == L"SHIFT") {
        spec.modifiers |= MOD_SHIFT;
      } else if (token == L"Win" || token == L"WIN" || token == L"Super") {
        spec.modifiers |= MOD_WIN;
      } else if (token.size() == 1 && token[0] >= L'A' && token[0] <= L'Z') {
        spec.key = static_cast<UINT>(token[0]);
      } else if (token.size() == 1 && token[0] >= L'0' && token[0] <= L'9') {
        spec.key = static_cast<UINT>(token[0]);
      } else if (token.size() == 2 && (token[0] == L'F' || token[0] == L'f') &&
                 token[1] >= L'1' && token[1] <= L'9') {
        spec.key = VK_F1 + (token[1] - L'1');
      } else {
        spec.valid = false;
        return spec;
      }
    }
    if (end == std::wstring::npos) break;
    start = end + 1;
  }
  spec.valid = spec.key != 0 && spec.modifiers != 0;
  return spec;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Stable app identity for taskbar / jump lists / tray, before any UI.
  static constexpr wchar_t kAppUserModelId[] = L"Panghu.Music.Desktop";
  ::SetCurrentProcessExplicitAppUserModelID(kAppUserModelId);

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1500, 900);
  if (!window.Create(L"\u80d6\u864e\u97f3\u4e50", origin, size)) {
    return EXIT_FAILURE;
  }

  // Center on the primary monitor's work area (physical pixels, not DPI-scaled).
  HWND hwnd = window.GetHandle();
  if (hwnd != nullptr) {
    RECT rect;
    if (::GetWindowRect(hwnd, &rect)) {
      const int width = rect.right - rect.left;
      const int height = rect.bottom - rect.top;
      HMONITOR monitor = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      MONITORINFO info{};
      info.cbSize = sizeof(info);
      if (::GetMonitorInfo(monitor, &info)) {
        const RECT& work = info.rcWork;
        const int x = work.left + (work.right - work.left - width) / 2;
        const int y = work.top + (work.bottom - work.top - height) / 2;
        ::SetWindowPos(hwnd, nullptr, x, y, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER);
      }
    }
  }

  window.SetQuitOnClose(true);

  // Drive the desktop-lyric overlay's local sweep interpolation at ~60fps.
  // Render() is a no-op while the overlay is hidden (or before the first
  // lyric snapshot), so this adds no work when desktop lyrics are inactive.
  if (hwnd != nullptr) {
    ::SetTimer(hwnd, 1, 16, nullptr);
  }

  const HotkeySpec hotkey = ParseHotkey(kClickThroughHotkey);
  if (hotkey.valid && hwnd != nullptr) {
    if (!::RegisterHotKey(hwnd, kClickThroughHotkeyId, hotkey.modifiers,
                          hotkey.key)) {
      // Owned by another app; the tray menu toggle still works.
    }
  }

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    if (msg.message == WM_HOTKEY && msg.wParam == kClickThroughHotkeyId) {
      DesktopLyricWindow::Instance().ToggleClickThrough();
      continue;
    }
    if (msg.message == WM_TIMER && msg.wParam == 1) {
      DesktopLyricWindow::Instance().Render();
    }
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  if (hotkey.valid && hwnd != nullptr) {
    ::UnregisterHotKey(hwnd, kClickThroughHotkeyId);
  }
  ::CoUninitialize();
  return EXIT_SUCCESS;
}

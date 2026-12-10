#include "system_tray.h"

#include <shellapi.h>

#include <cmath>
#include <cstring>

#include "desktop_lyric_window.h"
#include "resource.h"

namespace {

constexpr wchar_t kHelperClassName[] = L"PanghuSystemTrayHelper";
constexpr UINT kTrayMessage = WM_APP + 1;
constexpr UINT kMenuRestore = 1;
constexpr UINT kMenuToggleLyrics = 2;
constexpr UINT kMenuExit = 3;
constexpr UINT kMenuClickThrough = 4;
constexpr UINT kMenuPrevious = 5;
constexpr UINT kMenuPlayPause = 6;
constexpr UINT kMenuNext = 7;
constexpr UINT kMenuAlphaBase = 10;  // + 0..4 for 0/25/50/75/100 percent
constexpr int kAlphaSteps[] = {0, 64, 128, 192, 255};

// Stable tray-icon identity. Windows 11 remembers per-icon visibility in
// HKCU\Control Panel\NotifyIconSettings; without a GUID the icon is re-created
// on every rebuild and the user's "show icon" choice is lost. This GUID is a
// permanent contract -- never change it in a future version.
static constexpr GUID kTrayIconGuid = {
    0xE657C1A8, 0x65D9, 0x427C, {0x89, 0x77, 0xC8, 0x93, 0xAF, 0xDB, 0x2A, 0x8E}};

}  // namespace

SystemTray& SystemTray::Instance() {
  static SystemTray instance;
  return instance;
}

SystemTray::~SystemTray() { Destroy(); }

bool SystemTray::Create(HINSTANCE instance, const Callbacks& callbacks) {
  if (helper_hwnd_ != nullptr) return true;
  instance_ = instance;
  callbacks_ = callbacks;

  WNDCLASSEXW wc{};
  wc.cbSize = sizeof(wc);
  wc.style = CS_DBLCLKS;  // deliver WM_LBUTTONDBLCLK for double-click restore
  wc.hInstance = instance_;
  wc.lpszClassName = kHelperClassName;
  wc.lpfnWndProc = &SystemTray::HelperWndProc;
  if (::RegisterClassExW(&wc) == 0 && ::GetLastError() != ERROR_ALREADY_EXISTS) {
    return false;
  }

  helper_hwnd_ = ::CreateWindowExW(0, kHelperClassName, L"", WS_OVERLAPPEDWINDOW,
                                   CW_USEDEFAULT, CW_USEDEFAULT, 0, 0, nullptr,
                                   nullptr, instance_, nullptr);
  if (helper_hwnd_ == nullptr) return false;

  NOTIFYICONDATAW nid{};
  nid.cbSize = sizeof(nid);
  nid.hWnd = helper_hwnd_;
  nid.uID = 1;
  nid.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP | NIF_GUID;
  nid.guidItem = kTrayIconGuid;
  nid.uCallbackMessage = kTrayMessage;
  nid.hIcon = static_cast<HICON>(::LoadImageW(
      instance_, MAKEINTRESOURCE(IDI_APP_ICON), IMAGE_ICON, 16, 16, 0));
  ::wcscpy_s(nid.szTip, L"\u80d6\u864e\u97f3\u4e50");
  icon_added_ = ::Shell_NotifyIconW(NIM_ADD, &nid) != FALSE;
  return icon_added_;
}

void SystemTray::Destroy() {
  if (icon_added_) {
    NOTIFYICONDATAW nid{};
    nid.cbSize = sizeof(nid);
    nid.hWnd = helper_hwnd_;
    nid.uID = 1;
    nid.uFlags = NIF_GUID;
    nid.guidItem = kTrayIconGuid;
    ::Shell_NotifyIconW(NIM_DELETE, &nid);
    icon_added_ = false;
  }
  if (helper_hwnd_ != nullptr) {
    ::DestroyWindow(helper_hwnd_);
    helper_hwnd_ = nullptr;
  }
}

void SystemTray::Restore() {
  if (callbacks_.on_restore) callbacks_.on_restore();
}

void SystemTray::ShowMenu() {
  POINT cursor{};
  if (!::GetCursorPos(&cursor)) return;
  HMENU menu = ::CreatePopupMenu();
  auto& lyric = DesktopLyricWindow::Instance();
  ::AppendMenuW(menu, MF_STRING, kMenuRestore, L"\u663e\u793a\u4e3b\u7a97\u53e3");
  ::AppendMenuW(menu, MF_STRING, kMenuPrevious, L"\u4e0a\u4e00\u9996");
  ::AppendMenuW(menu, MF_STRING, kMenuPlayPause, L"\u64ad\u653e/\u6682\u505c");
  ::AppendMenuW(menu, MF_STRING, kMenuNext, L"\u4e0b\u4e00\u9996");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING | (lyric.IsVisible() ? MF_CHECKED : MF_UNCHECKED),
                kMenuToggleLyrics, L"\u684c\u9762\u6b4c\u8bcd");
  ::AppendMenuW(menu, MF_STRING | (lyric.IsClickThrough() ? MF_CHECKED
                                                          : MF_UNCHECKED),
                kMenuClickThrough, L"\u7a7f\u900f\u70b9\u51fb (Ctrl+Alt+L)");
  // Backing-opacity submenu. Labels are \u escaped: MSVC rejects literal
  // non-ASCII characters in this source file.
  HMENU alphaMenu = ::CreatePopupMenu();
  const wchar_t* alphaLabels[] = {
      L"0% (\u53ea\u6709\u6587\u5b57)", L"25%", L"50%",
      L"75% (\u9ed8\u8ba4)", L"100%",
  };
  const int currentAlpha = lyric.BackdropAlpha();
  for (int i = 0; i < 5; ++i) {
    ::AppendMenuW(alphaMenu,
                  MF_STRING | (std::abs(currentAlpha - kAlphaSteps[i]) <= 32
                                   ? MF_CHECKED
                                   : MF_UNCHECKED),
                  kMenuAlphaBase + i, alphaLabels[i]);
  }
  ::AppendMenuW(menu, MF_POPUP, reinterpret_cast<UINT_PTR>(alphaMenu),
                L"\u5e95\u677f\u4e0d\u900f\u660e\u5ea6");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuExit, L"\u9000\u51fa");

  // Make the helper the foreground window so the menu dismisses on outside click.
  ::SetForegroundWindow(helper_hwnd_);
  UINT selected = ::TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NOANIMATION, cursor.x,
      cursor.y, 0, helper_hwnd_, nullptr);
  ::DestroyMenu(menu);
  ::PostMessageW(helper_hwnd_, WM_NULL, 0, 0);

  switch (selected) {
    case kMenuRestore:
      Restore();
      break;
    case kMenuToggleLyrics: {
      if (lyric.IsVisible()) {
        lyric.Hide();
      } else {
        lyric.Show();
      }
      if (callbacks_.on_toggle_lyrics) {
        callbacks_.on_toggle_lyrics(lyric.IsVisible());
      }
      break;
    }
    case kMenuClickThrough: {
      const bool enabled = lyric.ToggleClickThrough();
      if (callbacks_.on_click_through) callbacks_.on_click_through(enabled);
      break;
    }
    case kMenuPrevious:
      if (callbacks_.on_previous) callbacks_.on_previous();
      break;
    case kMenuPlayPause:
      if (callbacks_.on_play_pause) callbacks_.on_play_pause();
      break;
    case kMenuNext:
      if (callbacks_.on_next) callbacks_.on_next();
      break;
    case kMenuAlphaBase:
    case kMenuAlphaBase + 1:
    case kMenuAlphaBase + 2:
    case kMenuAlphaBase + 3:
    case kMenuAlphaBase + 4: {
      const int alpha = kAlphaSteps[selected - kMenuAlphaBase];
      lyric.SetBackdropAlpha(alpha);
      if (callbacks_.on_set_backdrop_alpha) {
        callbacks_.on_set_backdrop_alpha(alpha);
      }
      break;
    }
    case kMenuExit:
      if (callbacks_.on_exit) callbacks_.on_exit();
      break;
    default:
      break;
  }
}

LRESULT SystemTray::HelperWndProc(HWND hwnd, UINT message, WPARAM wparam,
                                   LPARAM lparam) {
  auto& tray = Instance();
  switch (message) {
    case kTrayMessage:
      if (wparam == 1 && lparam == WM_RBUTTONUP) {
        tray.ShowMenu();
      } else if (wparam == 1 &&
                 (lparam == WM_LBUTTONUP || lparam == WM_LBUTTONDBLCLK)) {
        // Single or double click on the tray icon restores the main window.
        tray.Restore();
      }
      return 0;
    case WM_DESTROY:
      return 0;
    default:
      return ::DefWindowProcW(hwnd, message, wparam, lparam);
  }
}

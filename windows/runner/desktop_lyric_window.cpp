#include "desktop_lyric_window.h"

#include <windowsx.h>

#include "debug_log.h"

#include <algorithm>
#include <cmath>

namespace {

constexpr wchar_t kWindowClassName[] = L"PanghuDesktopLyric";
constexpr wchar_t kRegistryPath[] =
    L"Software\\PanghuMusic\\DesktopLyric";
constexpr int kDefaultWidth = 1100;
constexpr int kDefaultHeight = 132;
// Position is persisted as a fraction (0..kRatioScale) of the monitor work
// area so it adapts to any screen resolution instead of going off-screen.
constexpr int kRatioScale = 10000;
constexpr int kPaddingX = 24;
constexpr int kPaddingY = 8;
constexpr int kTranslationFontSize = 18;
// Layered-window colour key: every pixel painted as this exact RGB becomes
// fully transparent. RGB(1,0,1) cannot collide with theme ink or panel colours.
constexpr COLORREF kColorKey = RGB(1, 0, 1);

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

Gdiplus::Color SeedInk(std::uint32_t seed_argb) {
  const int r = static_cast<int>((seed_argb >> 16) & 0xFF);
  const int g = static_cast<int>((seed_argb >> 8) & 0xFF);
  const int b = static_cast<int>(seed_argb & 0xFF);
  // Over a dark backing panel the ink should be near-white with a hint of the
  // theme seed, so it stays legible against the translucent background.
  const auto lift = [](int channel) {
    return static_cast<BYTE>(channel + (255 - channel) * 0.85);
  };
  return Gdiplus::Color(255, lift(r), lift(g), lift(b));
}

}  // namespace

DesktopLyricWindow& DesktopLyricWindow::Instance() {
  static DesktopLyricWindow instance;
  return instance;
}

DesktopLyricWindow::~DesktopLyricWindow() { Destroy(); }

bool DesktopLyricWindow::Create(HINSTANCE instance) {
  if (hwnd_ != nullptr) return true;

  instance_ = instance;

  Gdiplus::GdiplusStartupInput startup_input;
  const Gdiplus::Status status =
      Gdiplus::GdiplusStartup(&gdiplus_token_, &startup_input, nullptr);
  if (status != Gdiplus::Ok) return false;
  ::QueryPerformanceFrequency(&qpc_frequency_);

  WNDCLASSEXW wc{};
  wc.cbSize = sizeof(wc);
  wc.lpfnWndProc = &DesktopLyricWindow::WndProc;
  wc.hInstance = instance_;
  wc.lpszClassName = kWindowClassName;
  if (::RegisterClassExW(&wc) == 0 && ::GetLastError() != ERROR_ALREADY_EXISTS) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }

  // Layered top-most window with a colour key. Everything painted as
  // kColorKey is transparent, so only the lyric text remains visible. No
  // per-pixel alpha (UpdateLayeredWindow) - that route produced an invisible
  // window on the user's machine.
  hwnd_ = ::CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW,
      kWindowClassName, L"", WS_POPUP, 0, 0, kDefaultWidth, kDefaultHeight,
      nullptr, nullptr, instance_, nullptr);
  if (hwnd_ == nullptr) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }
  if (!::SetLayeredWindowAttributes(hwnd_, kColorKey, 0, LWA_COLORKEY)) {
    DebugLog("SetLayeredWindowAttributes FAILED err=%lu", ::GetLastError());
  }
  width_ = kDefaultWidth;
  height_ = kDefaultHeight;

  HMONITOR monitor = ::MonitorFromWindow(hwnd_, MONITOR_DEFAULTTONEAREST);
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  ::GetMonitorInfo(monitor, &info);
  const RECT& work = info.rcWork;
  const int work_w = work.right - work.left;
  const int work_h = work.bottom - work.top;

  const bool loaded = LoadPosition(work, work_w, work_h);
  if (!loaded) {
    // First run (or missing/legacy-absolute registry value): centre at bottom.
    origin_x_ = work.left + (work_w - width_) / 2;
    origin_y_ = work.bottom - height_ - 48;
    SavePosition(work, work_w, work_h);
  }
  // Clamp as a safety net (multi-monitor moves, taskbar resize, etc.).
  origin_x_ = std::clamp(origin_x_, static_cast<int>(work.left),
                         std::max(static_cast<int>(work.left),
                                  static_cast<int>(work.right) - width_));
  origin_y_ = std::clamp(origin_y_, static_cast<int>(work.top),
                         std::max(static_cast<int>(work.top),
                                  static_cast<int>(work.bottom) - height_));
  ::SetWindowPos(hwnd_, nullptr, origin_x_, origin_y_, width_, height_,
                 SWP_NOZORDER | SWP_NOACTIVATE);
  DebugLog("Create ok hwnd=%p origin=(%d,%d) size=(%d,%d)", hwnd_, origin_x_,
           origin_y_, width_, height_);
  return true;
}

bool DesktopLyricWindow::LoadPosition(const RECT& work, int work_w,
                                      int work_h) {
  HKEY key = nullptr;
  if (::RegOpenKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, KEY_READ, &key) !=
      ERROR_SUCCESS) {
    return false;
  }
  DWORD rx = 0;
  DWORD ry = 0;
  DWORD type = REG_DWORD;
  DWORD size = sizeof(DWORD);
  bool has_ratio =
      ::RegQueryValueExW(key, L"RelX", nullptr, &type,
                         reinterpret_cast<LPBYTE>(&rx), &size) == ERROR_SUCCESS &&
      type == REG_DWORD &&
      ::RegQueryValueExW(key, L"RelY", nullptr, &type,
                         reinterpret_cast<LPBYTE>(&ry), &size) == ERROR_SUCCESS &&
      type == REG_DWORD;
  bool migrated = false;
  if (!has_ratio && work_w > 0 && work_h > 0) {
    // One-time migration from the legacy absolute OriginX/OriginY values so a
    // user who placed the overlay before this version does not lose its spot.
    DWORD ax = 0;
    DWORD ay = 0;
    if (::RegQueryValueExW(key, L"OriginX", nullptr, &type,
                           reinterpret_cast<LPBYTE>(&ax), &size) == ERROR_SUCCESS &&
        type == REG_DWORD &&
        ::RegQueryValueExW(key, L"OriginY", nullptr, &type,
                           reinterpret_cast<LPBYTE>(&ay), &size) == ERROR_SUCCESS &&
        type == REG_DWORD) {
      const long long mx =
          static_cast<long long>(static_cast<int>(ax) - work.left) *
          kRatioScale / work_w;
      const long long my =
          static_cast<long long>(static_cast<int>(ay) - work.top) *
          kRatioScale / work_h;
      rx = static_cast<DWORD>(std::clamp<long long>(mx, 0, kRatioScale));
      ry = static_cast<DWORD>(std::clamp<long long>(my, 0, kRatioScale));
      has_ratio = true;
      migrated = true;
    }
  }
  ::RegCloseKey(key);
  if (!has_ratio || work_w <= 0 || work_h <= 0) {
    return false;
  }
  origin_x_ = work.left +
              static_cast<int>(static_cast<long long>(rx) * work_w / kRatioScale);
  origin_y_ = work.top +
              static_cast<int>(static_cast<long long>(ry) * work_h / kRatioScale);
  if (migrated) {
    SavePosition(work, work_w, work_h);
  }
  return true;
}

void DesktopLyricWindow::SavePosition(const RECT& work, int work_w,
                                      int work_h) const {
  if (work_w <= 0 || work_h <= 0) {
    return;
  }
  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, nullptr,
                        REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &key,
                        nullptr) != ERROR_SUCCESS) {
    return;
  }
  const auto to_ratio = [](int value, int origin, int span) -> DWORD {
    const long long r =
        static_cast<long long>(value - origin) * kRatioScale / span;
    return static_cast<DWORD>(std::clamp<long long>(r, 0, kRatioScale));
  };
  const DWORD rx = to_ratio(origin_x_, work.left, work_w);
  const DWORD ry = to_ratio(origin_y_, work.top, work_h);
  ::RegSetValueExW(key, L"RelX", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&rx), sizeof(rx));
  ::RegSetValueExW(key, L"RelY", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&ry), sizeof(ry));
  ::RegCloseKey(key);
}

void DesktopLyricWindow::Show() {
  visible_ = true;
  DebugLog("Show called hwnd=%p", hwnd_);
  if (hwnd_ == nullptr) return;
  // UpdateLayeredWindow only paints the layered bitmap; the window itself must
  // be WS_VISIBLE to actually appear on screen.
  const BOOL shown = ::ShowWindow(hwnd_, SW_SHOWNA);
  DebugLog("ShowWindow(SW_SHOWNA) prevVisible=%d IsWindowVisible=%d", shown,
           ::IsWindowVisible(hwnd_) ? 1 : 0);
  Render();
}

void DesktopLyricWindow::Hide() {
  visible_ = false;
  if (hwnd_ == nullptr) return;
  ::ShowWindow(hwnd_, SW_HIDE);
}

void DesktopLyricWindow::SetSnapshot(const Snapshot& snapshot) {
  snapshot_ = snapshot;
  has_snapshot_ = true;
  ::QueryPerformanceCounter(&anchor_qpc_);
  if (visible_) Render();
}

int DesktopLyricWindow::CurrentPositionMs() const {
  if (!has_snapshot_ || !snapshot_.playing || qpc_frequency_.QuadPart == 0) {
    return snapshot_.position_ms;
  }
  LARGE_INTEGER now{};
  ::QueryPerformanceCounter(&now);
  const double elapsed_ms =
      static_cast<double>(now.QuadPart - anchor_qpc_.QuadPart) * 1000.0 /
      static_cast<double>(qpc_frequency_.QuadPart);
  return snapshot_.position_ms + static_cast<int>(elapsed_ms);
}

void DesktopLyricWindow::Render() {
  if (hwnd_ == nullptr || !visible_) return;

  // Paint into the layered window's DC. Background is the colour key, so it
  // composites fully transparent; only the lyric glyphs remain on screen.
  HDC window_dc = ::GetDC(hwnd_);
  if (window_dc == nullptr) return;
  Gdiplus::Graphics graphics(window_dc);
  graphics.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
  graphics.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAliasGridFit);

  // Fill the whole surface with the colour key so it becomes transparent.
  {
    // RGB(1,0,1) -> R=1, G=0, B=1 (kept as literals to avoid C4310 on the
    // GetRValue macro when the key is a compile-time constant).
    Gdiplus::SolidBrush backdrop(Gdiplus::Color(255, 1, 0, 1));
    Gdiplus::RectF bg(0, 0, static_cast<Gdiplus::REAL>(width_),
                      static_cast<Gdiplus::REAL>(height_));
    graphics.FillRectangle(&backdrop, bg);
  }

  const std::wstring& text =
      has_snapshot_ && !snapshot_.text.empty() ? snapshot_.text : L" PanghuMusic";
  const float font_size = has_snapshot_ && snapshot_.font_size > 0
                              ? snapshot_.font_size
                              : 32.0f;
  const Gdiplus::Color ink =
      has_snapshot_ ? SeedInk(snapshot_.seed_argb) : Gdiplus::Color(255, 255, 255, 255);

  Gdiplus::FontFamily family(L"Microsoft YaHei");
  Gdiplus::Font font(&family, font_size, Gdiplus::FontStyleBold,
                     Gdiplus::UnitPixel);
  // Under LWA_COLORKEY every glyph must be fully opaque: semi-transparent
  // strokes blend toward the key colour and get clipped into ragged edges.
  // Unsung words use a dim solid grey; sung words use the bright theme ink.
  Gdiplus::SolidBrush base_brush(Gdiplus::Color(255, 130, 130, 136));
  Gdiplus::SolidBrush ink_brush(ink);
  Gdiplus::StringFormat format;
  format.SetAlignment(Gdiplus::StringAlignmentCenter);
  format.SetLineAlignment(Gdiplus::StringAlignmentCenter);
  Gdiplus::RectF rect(static_cast<Gdiplus::REAL>(kPaddingX),
                      static_cast<Gdiplus::REAL>(kPaddingY),
                      static_cast<Gdiplus::REAL>(width_ - 2 * kPaddingX),
                      static_cast<Gdiplus::REAL>(height_ - 2 * kPaddingY));

  const int position_ms = CurrentPositionMs();
  if (!has_snapshot_ || snapshot_.words.empty()) {
    // Whole-line progress sweep for lyrics without per-word timestamps.
    double progress = 0.0;
    if (has_snapshot_ && snapshot_.line_start_ms > 0) {
      const int span = std::max(1, snapshot_.position_ms - snapshot_.line_start_ms);
      progress = std::clamp(
          static_cast<double>(position_ms - snapshot_.line_start_ms) / span,
          0.0, 1.0);
    }
    const int rune_count = static_cast<int>(text.size());
    const int lit = static_cast<int>(std::floor(progress * rune_count));
    if (lit > 0) {
      graphics.DrawString(text.substr(0, lit).c_str(), lit, &font, rect,
                          &format, &ink_brush);
    }
    if (lit < rune_count) {
      const std::wstring tail = text.substr(lit);
      graphics.DrawString(tail.c_str(), static_cast<int>(tail.size()), &font,
                          rect, &format, &base_brush);
    }
  } else {
    // Per-word sweep: highlight words whose time has been reached, dim the
    // rest. Words are laid out left-to-right with a simple measuring pass.
    float x = (width_ - static_cast<float>(kPaddingX)) * 0.5f;
    // Measure total width so the row is centred.
    float total = 0.0f;
    for (const Word& word : snapshot_.words) {
      Gdiplus::RectF bounds;
      graphics.MeasureString(word.text.c_str(),
                             static_cast<int>(word.text.size()), &font,
                             Gdiplus::PointF(0, 0), &format, &bounds);
      total += bounds.Width;
    }
    x = static_cast<float>(width_ - total) * 0.5f;
    for (const Word& word : snapshot_.words) {
      Gdiplus::RectF bounds;
      graphics.MeasureString(word.text.c_str(),
                             static_cast<int>(word.text.size()), &font,
                             Gdiplus::PointF(0, 0), &format, &bounds);
      const bool lit = position_ms >= word.start_ms;
      Gdiplus::SolidBrush brush(lit ? ink : Gdiplus::Color(255, 130, 130, 136));
      Gdiplus::RectF word_rect(x, static_cast<Gdiplus::REAL>(kPaddingY),
                               bounds.Width,
                               static_cast<Gdiplus::REAL>(height_ - 2 * kPaddingY));
      graphics.DrawString(word.text.c_str(),
                          static_cast<int>(word.text.size()), &font, word_rect,
                          &format, &brush);
      x += bounds.Width;
    }
  }

  // Translation / romanization line beneath the main lyric.
  const std::wstring& sub = has_snapshot_ && !snapshot_.translation.empty()
                                ? snapshot_.translation
                                : snapshot_.roman;
  if (!sub.empty()) {
    Gdiplus::Font sub_font(&family, static_cast<Gdiplus::REAL>(kTranslationFontSize),
                           Gdiplus::FontStyleRegular, Gdiplus::UnitPixel);
    Gdiplus::SolidBrush sub_brush(Gdiplus::Color(255, 150, 150, 156));
    Gdiplus::RectF sub_rect(static_cast<Gdiplus::REAL>(kPaddingX),
                            static_cast<Gdiplus::REAL>(height_ - 34),
                            static_cast<Gdiplus::REAL>(width_ - 2 * kPaddingX),
                            28.0f);
    graphics.DrawString(sub.c_str(), static_cast<int>(sub.size()), &sub_font,
                        sub_rect, &format, &sub_brush);
  }

  ::ReleaseDC(hwnd_, window_dc);
}

void DesktopLyricWindow::SetCtrlDraggable(bool enabled) {
  if (ctrl_draggable_ == enabled) return;
  ctrl_draggable_ = enabled;
  if (hwnd_ == nullptr) return;
  if (enabled) {
    // Temporarily drop click-through so the window can receive mouse input.
    ::SetWindowLongPtrW(hwnd_, GWL_EXSTYLE,
                        ::GetWindowLongPtrW(hwnd_, GWL_EXSTYLE) &
                            ~static_cast<LONG_PTR>(WS_EX_TRANSPARENT));
  } else {
    dragging_ = false;
    ::SetWindowLongPtrW(hwnd_, GWL_EXSTYLE,
                        ::GetWindowLongPtrW(hwnd_, GWL_EXSTYLE) |
                            WS_EX_TRANSPARENT);
  }
}

void DesktopLyricWindow::Destroy() {
  if (hwnd_ != nullptr) {
    ::DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
  if (gdiplus_token_ != 0) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
  }
}

LRESULT DesktopLyricWindow::WndProc(HWND hwnd, UINT message, WPARAM wparam,
                                     LPARAM lparam) {
  auto& self = Instance();
  switch (message) {
    case WM_ERASEBKGND:
      // We repaint the whole surface in Render(); don't let DefWindowProc
      // wipe it with the default background brush.
      return 1;
    case WM_PAINT: {
      PAINTSTRUCT ps;
      ::BeginPaint(hwnd, &ps);
      ::EndPaint(hwnd, &ps);
      self.Render();
      return 0;
    }
    case WM_NCHITTEST:
      // Click-through unless Ctrl is held for dragging.
      return self.ctrl_draggable_ ? HTCLIENT : HTTRANSPARENT;
    case WM_LBUTTONDOWN:
      if (!self.ctrl_draggable_) break;
      self.dragging_ = true;
      self.drag_dx_ = GET_X_LPARAM(lparam);
      self.drag_dy_ = GET_Y_LPARAM(lparam);
      ::SetCapture(hwnd);
      return 0;
    case WM_MOUSEMOVE:
      if (!self.dragging_) break;
      {
        POINT cursor;
        ::GetCursorPos(&cursor);
        self.origin_x_ = cursor.x - self.drag_dx_;
        self.origin_y_ = cursor.y - self.drag_dy_;
        ::SetWindowPos(hwnd, nullptr, self.origin_x_, self.origin_y_, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
        self.Render();
      }
      return 0;
    case WM_LBUTTONUP:
      if (!self.dragging_) break;
      self.dragging_ = false;
      ::ReleaseCapture();
      {
        HMONITOR mon = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
        MONITORINFO mi{};
        mi.cbSize = sizeof(mi);
        if (::GetMonitorInfo(mon, &mi)) {
          const RECT& w = mi.rcWork;
          self.SavePosition(w, w.right - w.left, w.bottom - w.top);
        }
      }
      return 0;
    case WM_DESTROY:
      return 0;
    default:
      break;
  }
  return ::DefWindowProcW(hwnd, message, wparam, lparam);
}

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
constexpr int kPaddingX = 24;

// Colour-key transparency: every pixel equal to this colour becomes fully
// transparent. It is chosen to be impossible for theme ink or panels to hit.
constexpr COLORREF kColorKey = RGB(1, 0, 1);
constexpr int kCaptionFontSize = 22;
constexpr int kCapsuleHeight = 76;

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

// Theme seed colour, used directly as the "primary" accent like the mini
// player does. Lifted toward white a little so it stays legible on any wallpaper.
Gdiplus::Color SeedInk(std::uint32_t seed_argb) {
  const int r = static_cast<int>((seed_argb >> 16) & 0xFF);
  const int g = static_cast<int>((seed_argb >> 8) & 0xFF);
  const int b = static_cast<int>(seed_argb & 0xFF);
  const auto lift = [](int channel) {
    return static_cast<BYTE>(channel + (255 - channel) * 0.35);
  };
  return Gdiplus::Color(255, lift(r), lift(g), lift(b));
}

// Mini-player palette: capsule surface, outline, and secondary ink.
Gdiplus::Color CapsuleFill(bool dark) {
  return dark ? Gdiplus::Color(255, 38, 38, 42)
              : Gdiplus::Color(255, 244, 244, 247);
}
Gdiplus::Color CapsuleOutline(bool dark) {
  return dark ? Gdiplus::Color(255, 72, 72, 78)
              : Gdiplus::Color(255, 198, 198, 204);
}
Gdiplus::Color SecondaryInk(bool dark) {
  return dark ? Gdiplus::Color(255, 200, 200, 206)
              : Gdiplus::Color(255, 78, 78, 84);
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

  // Layered window with a colour key. Unlike per-pixel alpha (which kept
  // producing an invisible window here), LWA_COLORKEY is a simple, robust
  // "this one colour is transparent" mask that the DWM composites reliably.
  hwnd_ = ::CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW |
          WS_EX_TRANSPARENT,
      kWindowClassName, L"", WS_POPUP, 0, 0, kDefaultWidth, kDefaultHeight,
      nullptr, nullptr, instance_, nullptr);
  if (hwnd_ == nullptr) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }
  width_ = kDefaultWidth;
  height_ = kDefaultHeight;

  if (!::SetLayeredWindowAttributes(hwnd_, kColorKey, 0, LWA_COLORKEY)) {
    DebugLog("SetLayeredWindowAttributes FAILED err=%lu", ::GetLastError());
  }

  LoadPosition();
  if (origin_x_ == 0 && origin_y_ == 0) {
    HMONITOR monitor = ::MonitorFromWindow(hwnd_, MONITOR_DEFAULTTONEAREST);
    MONITORINFO info{};
    info.cbSize = sizeof(info);
    if (::GetMonitorInfo(monitor, &info)) {
      const RECT& work = info.rcWork;
      origin_x_ = work.left + (work.right - work.left - width_) / 2;
      origin_y_ = work.bottom - height_ - 48;
    }
  }
  ::SetWindowPos(hwnd_, nullptr, origin_x_, origin_y_, width_, height_,
                 SWP_NOZORDER | SWP_NOACTIVATE);
  DebugLog("Create ok hwnd=%p origin=(%d,%d) size=(%d,%d) layered=colorkey",
           hwnd_, origin_x_, origin_y_, width_, height_);
  return true;
}

void DesktopLyricWindow::LoadPosition() {
  HKEY key = nullptr;
  if (::RegOpenKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, KEY_READ, &key) !=
      ERROR_SUCCESS) {
    return;
  }
  DWORD x = 0;
  DWORD y = 0;
  DWORD type = REG_DWORD;
  DWORD size = sizeof(DWORD);
  const bool ok =
      ::RegQueryValueExW(key, L"OriginX", nullptr, &type,
                         reinterpret_cast<LPBYTE>(&x), &size) == ERROR_SUCCESS &&
      type == REG_DWORD &&
      ::RegQueryValueExW(key, L"OriginY", nullptr, &type,
                         reinterpret_cast<LPBYTE>(&y), &size) == ERROR_SUCCESS &&
      type == REG_DWORD;
  ::RegCloseKey(key);
  if (ok) {
    origin_x_ = static_cast<int>(x);
    origin_y_ = static_cast<int>(y);
  }
}

void DesktopLyricWindow::SavePosition() const {
  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, nullptr,
                        REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &key,
                        nullptr) != ERROR_SUCCESS) {
    return;
  }
  const DWORD x = static_cast<DWORD>(origin_x_);
  const DWORD y = static_cast<DWORD>(origin_y_);
  ::RegSetValueExW(key, L"OriginX", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&x), sizeof(x));
  ::RegSetValueExW(key, L"OriginY", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&y), sizeof(y));
  ::RegCloseKey(key);
}

void DesktopLyricWindow::Show() {
  visible_ = true;
  DebugLog("Show called hwnd=%p", hwnd_);
  if (hwnd_ == nullptr) return;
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

void DesktopLyricWindow::SetDarkMode(bool dark) {
  if (dark_mode_ == dark) return;
  dark_mode_ = dark;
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

  HDC window_dc = ::GetDC(hwnd_);
  if (window_dc == nullptr) return;
  Gdiplus::Graphics graphics(window_dc);
  graphics.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
  graphics.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAlias);

  // Clear every pixel to the colour key. The DWM makes exactly this colour
  // transparent, so only what we paint afterwards remains visible.
  graphics.Clear(Gdiplus::Color(255, 1, 0, 1));

  const std::wstring& text =
      has_snapshot_ && !snapshot_.text.empty() ? snapshot_.text : L" PanghuMusic";
  const Gdiplus::Color ink =
      has_snapshot_ ? SeedInk(snapshot_.seed_argb)
                    : Gdiplus::Color(255, 245, 245, 245);
  Gdiplus::FontFamily family(L"Microsoft YaHei");
  const int position_ms = CurrentPositionMs();
  const bool interactive = ctrl_draggable_;

  // Capsule panel only in interactive (Ctrl held) mode. Click-through mode
  // paints lyric text and nothing else -- the rest of the window is transparent.
  if (interactive) {
    const int radius = kCapsuleHeight / 2;
    const int cap_w = kDefaultWidth / 2;
    const int cap_x = (width_ - cap_w) / 2;
    const int cap_y = (height_ - kCapsuleHeight) / 2;

    // Pill-shaped capsule: two end arcs joined into one closed path.
    Gdiplus::GraphicsPath path;
    path.AddArc(cap_x, cap_y, kCapsuleHeight, kCapsuleHeight, 90, 180);
    path.AddArc(cap_x + cap_w - kCapsuleHeight, cap_y, kCapsuleHeight,
                kCapsuleHeight, 270, 180);
    path.CloseFigure();
    Gdiplus::SolidBrush fill(CapsuleFill(dark_mode_));
    graphics.FillPath(&fill, &path);
    Gdiplus::Pen outline(CapsuleOutline(dark_mode_), 1.0f);
    graphics.DrawPath(&outline, &path);

    // Bottom progress line in the theme primary colour, like the mini bar.
    double progress = 0.0;
    if (has_snapshot_ && snapshot_.line_start_ms > 0) {
      const int span = std::max(1, snapshot_.position_ms - snapshot_.line_start_ms);
      progress = std::clamp(
          static_cast<double>(position_ms - snapshot_.line_start_ms) / span,
          0.0, 1.0);
    }
    if (progress > 0.0) {
      Gdiplus::Pen progress_pen(ink, 2.4f);
      const int progress_x = cap_x + radius +
          static_cast<int>((cap_w - 2 * radius) * progress);
      graphics.DrawLine(&progress_pen, cap_x + radius,
                        cap_y + kCapsuleHeight - 2,
                        progress_x, cap_y + kCapsuleHeight - 2);
    }
  }

  const float font_size = interactive
                              ? static_cast<float>(kCaptionFontSize)
                              : (has_snapshot_ && snapshot_.font_size > 0
                                     ? snapshot_.font_size
                                     : 32.0f);
  Gdiplus::Font font(&family, font_size, Gdiplus::FontStyleBold,
                     Gdiplus::UnitPixel);
  const Gdiplus::Color dim = interactive
                                 ? SecondaryInk(dark_mode_)
                                 : Gdiplus::Color(255, (ink.GetR() * 3) / 5,
                                                  (ink.GetG() * 3) / 5,
                                                  (ink.GetB() * 3) / 5);
  Gdiplus::SolidBrush ink_brush(ink);
  Gdiplus::SolidBrush dim_brush(dim);
  Gdiplus::StringFormat format;
  format.SetAlignment(Gdiplus::StringAlignmentCenter);
  format.SetLineAlignment(Gdiplus::StringAlignmentCenter);

  const int cap_w = kDefaultWidth / 2;
  const int cap_x = (width_ - cap_w) / 2;
  Gdiplus::RectF rect(interactive ? static_cast<Gdiplus::REAL>(cap_x + 24)
                                  : static_cast<Gdiplus::REAL>(kPaddingX),
                      interactive ? static_cast<Gdiplus::REAL>((height_ - kCapsuleHeight) / 2 + 8)
                                  : static_cast<Gdiplus::REAL>(8),
                      interactive ? static_cast<Gdiplus::REAL>(cap_w - 48)
                                  : static_cast<Gdiplus::REAL>(width_ - 2 * kPaddingX),
                      interactive ? static_cast<Gdiplus::REAL>(kCapsuleHeight - 20)
                                  : static_cast<Gdiplus::REAL>(height_ - 16));

  if (!has_snapshot_ || snapshot_.words.empty()) {
    // Whole-line progressive sweep for lyrics without per-word timestamps.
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
                          rect, &format, &dim_brush);
    }
  } else {
    // Per-word colouring: reached words use the theme accent, the rest dim.
    float total = 0.0f;
    for (const Word& word : snapshot_.words) {
      Gdiplus::RectF bounds;
      graphics.MeasureString(word.text.c_str(),
                             static_cast<int>(word.text.size()), &font,
                             Gdiplus::PointF(0, 0), &format, &bounds);
      total += bounds.Width;
    }
    float x = rect.X + (rect.Width - total) * 0.5f;
    for (const Word& word : snapshot_.words) {
      Gdiplus::RectF bounds;
      graphics.MeasureString(word.text.c_str(),
                             static_cast<int>(word.text.size()), &font,
                             Gdiplus::PointF(0, 0), &format, &bounds);
      const bool lit = position_ms >= word.start_ms;
      Gdiplus::RectF word_rect(x, rect.Y, bounds.Width, rect.Height);
      graphics.DrawString(word.text.c_str(),
                          static_cast<int>(word.text.size()), &font, word_rect,
                          &format, lit ? &ink_brush : &dim_brush);
      x += bounds.Width;
    }
  }

  ::ReleaseDC(hwnd_, window_dc);
}

void DesktopLyricWindow::SetCtrlDraggable(bool enabled) {
  if (ctrl_draggable_ == enabled) return;
  ctrl_draggable_ = enabled;
  if (hwnd_ == nullptr) return;
  if (enabled) {
    ::SetWindowLongPtrW(hwnd_, GWL_EXSTYLE,
                        ::GetWindowLongPtrW(hwnd_, GWL_EXSTYLE) &
                            ~static_cast<LONG_PTR>(WS_EX_TRANSPARENT));
  } else {
    dragging_ = false;
    ::SetWindowLongPtrW(hwnd_, GWL_EXSTYLE,
                        ::GetWindowLongPtrW(hwnd_, GWL_EXSTYLE) |
                            WS_EX_TRANSPARENT);
  }
  if (visible_) Render();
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
      return 1;
    case WM_PAINT: {
      PAINTSTRUCT ps;
      ::BeginPaint(hwnd, &ps);
      ::EndPaint(hwnd, &ps);
      self.Render();
      return 0;
    }
    case WM_NCHITTEST:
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
      self.SavePosition();
      return 0;
    case WM_DESTROY:
      return 0;
    default:
      break;
  }
  return ::DefWindowProcW(hwnd, message, wparam, lparam);
}

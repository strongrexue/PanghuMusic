#include "desktop_lyric_window.h"

#include <windowsx.h>

#include "debug_log.h"

#include <algorithm>
#include <cmath>
#include <cstring>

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
constexpr int kDragThreshold = 4;
// GDI writes RGB onto a 32bpp DIB but leaves alpha untouched. A unique marker
// lets us tell "GDI touched this pixel" from the untouched transparent area.
constexpr std::uint32_t kDrawMarker = 0x00010203u;
// Pixels filled with a semi-transparent backing panel already carry alpha.
constexpr std::uint32_t kBackdropAlpha = 0xC0;

Gdiplus::Color SeedInk(std::uint32_t seed_argb) {
  const int r = static_cast<int>((seed_argb >> 16) & 0xFF);
  const int g = static_cast<int>((seed_argb >> 8) & 0xFF);
  const int b = static_cast<int>(seed_argb & 0xFF);
  const auto lift = [](int channel) {
    return static_cast<BYTE>(channel + (255 - channel) * 0.85);
  };
  return Gdiplus::Color(255, lift(r), lift(g), lift(b));
}

// Clear every pixel to the marker with alpha=0 (fully transparent).
void ClearToMarker(std::uint32_t* pixels, int width, int height) {
  if (pixels == nullptr) return;
  const std::uint32_t total = static_cast<std::uint32_t>(width) * height;
  for (std::uint32_t i = 0; i < total; ++i) pixels[i] = kDrawMarker;
}

// Promote GDI-painted glyph pixels to opaque alpha, but keep pixels that were
// explicitly written by the translucent backing panel (alpha already set).
void PromoteDrawnPixels(std::uint32_t* pixels, int width, int height) {
  if (pixels == nullptr) return;
  const std::uint32_t total = static_cast<std::uint32_t>(width) * height;
  for (std::uint32_t i = 0; i < total; ++i) {
    const std::uint32_t px = pixels[i];
    if ((px >> 24) != 0) continue;
    if ((px & 0x00FFFFFFu) == kDrawMarker) continue;
    pixels[i] = 0xFF000000u | (px & 0x00FFFFFFu);
  }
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
  wc.style = CS_DBLCLKS;
  if (::RegisterClassExW(&wc) == 0 && ::GetLastError() != ERROR_ALREADY_EXISTS) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }

  // Layered top-most tool window. No WS_EX_NOACTIVATE: it suppresses mouse
  // messages; WS_EX_TOOLWINDOW already keeps it out of the taskbar/Alt-Tab.
  hwnd_ = ::CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW,
      kWindowClassName, L"", WS_POPUP, 0, 0, kDefaultWidth, kDefaultHeight,
      nullptr, nullptr, instance_, nullptr);
  if (hwnd_ == nullptr) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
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
    origin_x_ = work.left + (work_w - width_) / 2;
    origin_y_ = work.bottom - height_ - 48;
    SavePosition(work, work_w, work_h);
  }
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

bool DesktopLyricWindow::EnsureBitmap(int width, int height) {
  if (width <= 0 || height <= 0) return false;
  if (mem_dc_ != nullptr && pixels_ != nullptr && width == bitmap_w_ &&
      height == bitmap_h_) {
    return true;
  }
  ReleaseBitmap();

  BITMAPINFO info{};
  info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
  info.bmiHeader.biWidth = width;
  // Negative height means top-down DIB, so pixel rows match screen Y order.
  info.bmiHeader.biHeight = -height;
  info.bmiHeader.biPlanes = 1;
  info.bmiHeader.biBitCount = 32;
  info.bmiHeader.biCompression = BI_RGB;

  void* bits = nullptr;
  HDC screen = ::GetDC(nullptr);
  mem_dc_ = ::CreateCompatibleDC(screen);
  if (screen != nullptr) ::ReleaseDC(nullptr, screen);
  if (mem_dc_ == nullptr) return false;

  mem_bmp_ = ::CreateDIBSection(mem_dc_, &info, DIB_RGB_COLORS, &bits, nullptr,
                                0);
  if (mem_bmp_ == nullptr || bits == nullptr) {
    ReleaseBitmap();
    return false;
  }
  mem_bmp_old_ = ::SelectObject(mem_dc_, mem_bmp_);
  pixels_ = static_cast<std::uint32_t*>(bits);
  bitmap_w_ = width;
  bitmap_h_ = height;
  return true;
}

void DesktopLyricWindow::ReleaseBitmap() {
  if (mem_dc_ != nullptr) {
    if (mem_bmp_old_ != nullptr) ::SelectObject(mem_dc_, mem_bmp_old_);
    if (mem_bmp_ != nullptr) ::DeleteObject(mem_bmp_);
    ::DeleteDC(mem_dc_);
  }
  mem_dc_ = nullptr;
  mem_bmp_ = nullptr;
  mem_bmp_old_ = nullptr;
  pixels_ = nullptr;
  bitmap_w_ = 0;
  bitmap_h_ = 0;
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

void DesktopLyricWindow::UpdateProgress(int position_ms, bool playing) {
  if (!has_snapshot_) return;
  const int estimated = CurrentPositionMs();
  const int correction = position_ms - estimated;
  // Filtering small jitter prevents a lit word jumping backward on every
  // Dart position tick; large jumps (seek / track change) apply immediately.
  if (playing == snapshot_.playing && correction >= -750 && correction <= 120) {
    return;
  }
  snapshot_.position_ms = position_ms;
  snapshot_.playing = playing;
  ::QueryPerformanceCounter(&anchor_qpc_);
  if (visible_) Render();
}

void DesktopLyricWindow::SetPlaying(bool playing) {
  if (!has_snapshot_ || playing == snapshot_.playing) return;
  snapshot_.position_ms = CurrentPositionMs();
  snapshot_.playing = playing;
  ::QueryPerformanceCounter(&anchor_qpc_);
  if (visible_) Render();
}

void DesktopLyricWindow::SetLocked(bool locked) {
  if (locked_ == locked) return;
  locked_ = locked;
  if (locked) {
    dragging_ = false;
    pressed_ = false;
  }
  DebugLog("SetLocked locked=%d", locked_ ? 1 : 0);
}

void DesktopLyricWindow::SetLockedCallback(LockedCallback callback) {
  locked_callback_ = callback;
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
  if (!EnsureBitmap(width_, height_)) return;

  ClearToMarker(pixels_, width_, height_);

  Gdiplus::Graphics graphics(mem_dc_);
  graphics.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
  graphics.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAliasGridFit);
  // Translucent dark rounded backing panel. Its ARGB alpha is written directly;
  // PromoteDrawnPixels below preserves it because alpha is already non-zero.
  {
    Gdiplus::SolidBrush backdrop(
        Gdiplus::Color(kBackdropAlpha, 12, 12, 14));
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
      graphics.DrawString(text.c_str(), lit, &font, rect, &format, &ink_brush);
    }
    if (lit < rune_count) {
      const std::wstring tail = text.substr(lit);
      graphics.DrawString(tail.c_str(), static_cast<int>(tail.size()), &font,
                          rect, &format, &base_brush);
    }
  } else {
    // Per-word sweep: highlight words whose time has been reached, dim the
    // rest. Words are laid out left-to-right with a simple measuring pass.
    float total = 0.0f;
    for (const Word& word : snapshot_.words) {
      Gdiplus::RectF bounds;
      graphics.MeasureString(word.text.c_str(),
                             static_cast<int>(word.text.size()), &font,
                             Gdiplus::PointF(0, 0), &format, &bounds);
      total += bounds.Width;
    }
    float x = static_cast<float>(width_ - total) * 0.5f;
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

  // GDI batches drawing; read back the DIB only after it is flushed.
  ::GdiFlush();
  PromoteDrawnPixels(pixels_, width_, height_);

  // UpdateLayeredWindow needs a SCREEN DC, and ptDst must be the window's
  // screen rect (client rect origin is always 0,0 and would move the window).
  RECT window_rect{};
  ::GetWindowRect(hwnd_, &window_rect);
  HDC screen_dc = ::GetDC(nullptr);
  POINT dst{window_rect.left, window_rect.top};
  SIZE size{width_, height_};
  POINT src{0, 0};
  BLENDFUNCTION blend{};
  blend.BlendOp = AC_SRC_OVER;
  blend.SourceConstantAlpha = 255;
  blend.AlphaFormat = AC_SRC_ALPHA;
  const BOOL ok = ::UpdateLayeredWindow(hwnd_, screen_dc, &dst, &size, mem_dc_,
                                        &src, 0, &blend, ULW_ALPHA);
  if (!ok) {
    DebugLog("UpdateLayeredWindow FAILED err=%lu", ::GetLastError());
  }
  if (screen_dc != nullptr) ::ReleaseDC(nullptr, screen_dc);
}

void DesktopLyricWindow::Destroy() {
  if (hwnd_ != nullptr) {
    ::DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
  ReleaseBitmap();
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
      // Always report client area so mouse messages reach the window.
      return HTCLIENT;
    case WM_LBUTTONDOWN:
      if (self.locked_) break;
      self.pressed_ = true;
      self.drag_dx_ = GET_X_LPARAM(lparam);
      self.drag_dy_ = GET_Y_LPARAM(lparam);
      self.press_x_ = self.drag_dx_;
      self.press_y_ = self.drag_dy_;
      ::SetCapture(hwnd);
      return 0;
    case WM_LBUTTONDBLCLK:
      // Escape hatch: a locked window cannot be dragged, so double-click
      // toggles the lock and reports it to Dart for persistence.
      self.locked_ = !self.locked_;
      self.pressed_ = false;
      DebugLog("WM_LBUTTONDBLCLK locked=%d", self.locked_ ? 1 : 0);
      if (self.locked_callback_) self.locked_callback_(self.locked_);
      return 0;
    case WM_MOUSEMOVE:
      if (!self.pressed_) break;
      {
        const int dx = GET_X_LPARAM(lparam) - self.press_x_;
        const int dy = GET_Y_LPARAM(lparam) - self.press_y_;
        const long long distance2 = static_cast<long long>(dx) * dx +
                                   static_cast<long long>(dy) * dy;
        const long long threshold2 =
            static_cast<long long>(kDragThreshold) * kDragThreshold;
        if (!self.dragging_ && distance2 > threshold2) {
          self.dragging_ = true;
        }
        if (!self.dragging_) break;
        POINT cursor;
        ::GetCursorPos(&cursor);
        self.origin_x_ = cursor.x - self.drag_dx_;
        self.origin_y_ = cursor.y - self.drag_dy_;
        ::SetWindowPos(hwnd, nullptr, self.origin_x_, self.origin_y_, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
      }
      return 0;
    case WM_LBUTTONUP:
      if (!self.pressed_) break;
      self.pressed_ = false;
      if (::GetCapture() == hwnd) ::ReleaseCapture();
      if (!self.dragging_) break;
      self.dragging_ = false;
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

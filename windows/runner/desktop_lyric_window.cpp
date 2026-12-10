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
constexpr int kMinWidth = 360;
constexpr int kMinHeight = 72;
constexpr int kResizeBorder = 8;  // hit-test band on every edge/corner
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
constexpr int kDefaultBackdropAlpha = 0xC0;

void AddRoundedRect(Gdiplus::GraphicsPath* path, const Gdiplus::RectF& rect,
                    float radius) {
  const float r = std::min(radius, std::min(rect.Width, rect.Height) * 0.5f);
  path->AddArc(rect.X, rect.Y, 2 * r, 2 * r, 180, 90);
  path->AddArc(rect.X + rect.Width - 2 * r, rect.Y, 2 * r, 2 * r, 270, 90);
  path->AddArc(rect.X + rect.Width - 2 * r, rect.Y + rect.Height - 2 * r,
               2 * r, 2 * r, 0, 90);
  path->AddArc(rect.X, rect.Y + rect.Height - 2 * r, 2 * r, 2 * r, 90, 90);
  path->CloseFigure();
}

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

  // Restore user-tuned size and backing opacity before the window is sized.
  width_ = kDefaultWidth;
  height_ = kDefaultHeight;
  backdrop_alpha_ = kDefaultBackdropAlpha;
  {
    HKEY key = nullptr;
    if (::RegOpenKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, KEY_READ, &key) ==
        ERROR_SUCCESS) {
      DWORD type = REG_DWORD;
      DWORD size = sizeof(DWORD);
      DWORD value = 0;
      if (::RegQueryValueExW(key, L"Width", nullptr, &type,
                             reinterpret_cast<LPBYTE>(&value), &size) ==
              ERROR_SUCCESS &&
          type == REG_DWORD) {
        width_ = std::clamp(static_cast<int>(value), kMinWidth, 4096);
      }
      size = sizeof(DWORD);
      value = 0;
      if (::RegQueryValueExW(key, L"Height", nullptr, &type,
                             reinterpret_cast<LPBYTE>(&value), &size) ==
              ERROR_SUCCESS &&
          type == REG_DWORD) {
        height_ = std::clamp(static_cast<int>(value), kMinHeight, 1024);
      }
      size = sizeof(DWORD);
      value = 0;
      if (::RegQueryValueExW(key, L"BackdropAlpha", nullptr, &type,
                             reinterpret_cast<LPBYTE>(&value), &size) ==
              ERROR_SUCCESS &&
          type == REG_DWORD) {
        backdrop_alpha_ = std::clamp(static_cast<int>(value), 0, 255);
      }
      size = sizeof(DWORD);
      value = 0;
      if (::RegQueryValueExW(key, L"ClickThrough", nullptr, &type,
                             reinterpret_cast<LPBYTE>(&value), &size) ==
              ERROR_SUCCESS &&
          type == REG_DWORD) {
        click_through_ = value != 0;
      }
      ::RegCloseKey(key);
    }
  }

  // Layered top-most tool window. No WS_EX_NOACTIVATE: it suppresses mouse
  // messages; WS_EX_TOOLWINDOW already keeps it out of the taskbar/Alt-Tab.
  // WS_EX_TRANSPARENT is added at creation only when the user left the overlay
  // click-through last session; the tray menu / hotkey can always toggle it.
  const DWORD ex_style = WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW |
                         (click_through_ ? WS_EX_TRANSPARENT : 0);
  hwnd_ = ::CreateWindowExW(
      ex_style, kWindowClassName, L"", WS_POPUP, 0, 0, width_, height_,
      nullptr, nullptr, instance_, nullptr);
  if (hwnd_ == nullptr) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }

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
  // Keep at least a visible strip in the work area, matching the drag clamp
  // and Show()'s reachability test. Clamping the whole rectangle inside caused
  // a restored (partly off-screen) position to jump every launch.
  origin_x_ = std::clamp(origin_x_, static_cast<int>(work.left) - width_ + 80,
                         std::max(static_cast<int>(work.left),
                                  static_cast<int>(work.right) - 80));
  origin_y_ = std::clamp(origin_y_, static_cast<int>(work.top) - height_ + 40,
                         std::max(static_cast<int>(work.top),
                                  static_cast<int>(work.bottom) - 40));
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
  const DWORD width = static_cast<DWORD>(width_);
  const DWORD height = static_cast<DWORD>(height_);
  ::RegSetValueExW(key, L"Width", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&width), sizeof(width));
  ::RegSetValueExW(key, L"Height", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&height), sizeof(height));
  const DWORD alpha = static_cast<DWORD>(backdrop_alpha_);
  ::RegSetValueExW(key, L"BackdropAlpha", 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&alpha), sizeof(alpha));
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
  // Escape hatch: recentre only when the whole overlay is unreachable (no
  // substantial overlap with the work area). A partly off-screen position is
  // intentional and must be preserved across restarts, so it is NOT recentred.
  HMONITOR monitor = ::MonitorFromWindow(hwnd_, MONITOR_DEFAULTTONEAREST);
  MONITORINFO info{};
  info.cbSize = sizeof(info);
  if (::GetMonitorInfo(monitor, &info)) {
    const RECT& work = info.rcWork;
    const bool reachable =
        origin_x_ + 80 > work.left && origin_x_ < work.right - 80 &&
        origin_y_ + 40 > work.top && origin_y_ < work.bottom - 40;
    if (!reachable) {
      origin_x_ = work.left + (work.right - work.left - width_) / 2;
      origin_y_ = work.bottom - height_ - 48;
      ::SetWindowPos(hwnd_, nullptr, origin_x_, origin_y_, 0, 0,
                     SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
      SavePosition(work, work.right - work.left, work.bottom - work.top);
      DebugLog("Show recentred off-screen overlay to (%d,%d)", origin_x_,
               origin_y_);
    }
  }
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

void DesktopLyricWindow::SetClickThrough(bool enabled) {
  if (click_through_ == enabled) return;
  click_through_ = enabled;
  if (hwnd_ != nullptr) {
    const LONG_PTR style = ::GetWindowLongPtrW(hwnd_, GWL_EXSTYLE);
    const LONG_PTR wanted = static_cast<LONG_PTR>(WS_EX_TRANSPARENT);
    ::SetWindowLongPtrW(hwnd_, GWL_EXSTYLE,
                        enabled ? (style | wanted) : (style & ~wanted));
  }
  if (enabled) {
    dragging_ = false;
    resizing_ = false;
    pressed_ = false;
  }
  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, nullptr,
                        REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &key,
                        nullptr) == ERROR_SUCCESS) {
    const DWORD value = enabled ? 1 : 0;
    ::RegSetValueExW(key, L"ClickThrough", 0, REG_DWORD,
                     reinterpret_cast<const BYTE*>(&value), sizeof(value));
    ::RegCloseKey(key);
  }
  DebugLog("SetClickThrough enabled=%d", enabled ? 1 : 0);
}

bool DesktopLyricWindow::ToggleClickThrough() {
  SetClickThrough(!click_through_);
  return click_through_;
}

void DesktopLyricWindow::SetBackdropAlpha(int alpha) {
  const int next = std::clamp(alpha, 0, 255);
  if (backdrop_alpha_ == next) return;
  backdrop_alpha_ = next;
  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kRegistryPath, 0, nullptr,
                        REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &key,
                        nullptr) == ERROR_SUCCESS) {
    const DWORD value = static_cast<DWORD>(backdrop_alpha_);
    ::RegSetValueExW(key, L"BackdropAlpha", 0, REG_DWORD,
                     reinterpret_cast<const BYTE*>(&value), sizeof(value));
    ::RegCloseKey(key);
  }
  if (visible_) Render();
  DebugLog("SetBackdropAlpha alpha=%d", backdrop_alpha_);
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

int DesktopLyricWindow::ResizeEdgeAt(POINT screen_point) const {
  RECT rc{};
  if (hwnd_ == nullptr || !::GetWindowRect(hwnd_, &rc)) return 0;
  const int lx = screen_point.x - rc.left;
  const int ly = screen_point.y - rc.top;
  const int w = static_cast<int>(rc.right) - static_cast<int>(rc.left);
  const int h = static_cast<int>(rc.bottom) - static_cast<int>(rc.top);
  int edge = 0;
  if (lx <= kResizeBorder) edge |= 1;
  if (lx >= w - kResizeBorder) edge |= 2;
  if (ly <= kResizeBorder) edge |= 4;
  if (ly >= h - kResizeBorder) edge |= 8;
  return edge;
}

void DesktopLyricWindow::Render() {
  if (hwnd_ == nullptr || !visible_) return;
  if (!EnsureBitmap(width_, height_)) return;

  ClearToMarker(pixels_, width_, height_);

  Gdiplus::Graphics graphics(mem_dc_);
  graphics.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
  graphics.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAliasGridFit);
  // Capsule backing panel: large rounded rectangle with a thin outline, like
  // the in-app mini player bar. ARGB alpha is written directly and preserved by
  // PromoteDrawnPixels below. Alpha 0 skips the panel entirely (text only).
  Gdiplus::RectF bg(0, 0, static_cast<Gdiplus::REAL>(width_),
                    static_cast<Gdiplus::REAL>(height_));
  // Full pill shape: radius = half the height so both ends are semicircles.
  const float pill_radius =
      std::min(static_cast<float>(height_), static_cast<float>(width_)) / 2.0f;
  if (backdrop_alpha_ > 0) {
    Gdiplus::GraphicsPath path;
    AddRoundedRect(&path, bg, pill_radius);
    Gdiplus::SolidBrush backdrop(
        Gdiplus::Color(static_cast<BYTE>(backdrop_alpha_), 12, 12, 14));
    graphics.FillPath(&backdrop, &path);
    Gdiplus::Pen outline(Gdiplus::Color(
        static_cast<BYTE>(backdrop_alpha_), 130, 130, 136), 1.0f);
    graphics.DrawPath(&outline, &path);
  }

  const std::wstring& text =
      has_snapshot_ && !snapshot_.text.empty() ? snapshot_.text : L" PanghuMusic";
  // Size is driven by the user's lyric-size setting: the font only grows with
  // the frame, never shrinks below the setting, so a short pill still shows
  // large text without stretching the frame out of proportion. A height cap
  // keeps big text from overflowing the pill.
  const float height_scale = std::max(
      1.0f, static_cast<float>(height_) / static_cast<float>(kDefaultHeight));
  const float requested_font =
      has_snapshot_ && snapshot_.font_size > 0 ? snapshot_.font_size : 28.0f;
  const float usable_height = static_cast<float>(height_ - 2 * kPaddingY);
  const float font_size =
      std::min(requested_font * height_scale, usable_height * 0.78f);
  const float sub_font_size =
      std::min(static_cast<float>(kTranslationFontSize) * height_scale,
               usable_height * 0.5f);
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
  // Keep text inside the pill's straight middle, clear of the round ends.
  const float text_inset = pill_radius * 0.55f;
  Gdiplus::RectF rect(static_cast<Gdiplus::REAL>(kPaddingX + text_inset),
                      static_cast<Gdiplus::REAL>(kPaddingY),
                      static_cast<Gdiplus::REAL>(width_ - 2 * kPaddingX - 2 * text_inset),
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
    Gdiplus::Font sub_font(&family, sub_font_size,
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
      // True click-through: let every mouse event fall to the window below.
      if (self.click_through_) return HTTRANSPARENT;
      // Otherwise always report client area so mouse messages reach us; the
      // resize edges are handled in WM_LBUTTONDOWN via GetCursorPos.
      return HTCLIENT;
    case WM_SETCURSOR: {
      // WM_NCHITTEST is forced to HTCLIENT, so Windows never shows resize
      // cursors on its own. Pick one explicitly from the pointer position.
      if (self.click_through_ || self.locked_) break;
      POINT cursor{};
      if (!::GetCursorPos(&cursor)) break;
      const int edge = self.ResizeEdgeAt(cursor);
      LPCWSTR id = nullptr;
      switch (edge) {
        case 1: case 2: id = IDC_SIZEWE; break;  // left / right edge
        case 4: case 8: id = IDC_SIZENS; break;  // top / bottom edge
        case 5: case 10: id = IDC_SIZENWSE; break;  // TL / BR corner
        case 6: case 9: id = IDC_SIZENESW; break;  // TR / BL corner
        default: break;
      }
      if (id != nullptr) {
        ::SetCursor(::LoadCursorW(nullptr, id));
        return TRUE;
      }
      break;
    }
    case WM_LBUTTONDOWN:
      if (self.locked_) break;
      self.pressed_ = true;
      self.dragging_ = false;
      self.resizing_ = false;
      self.press_x_ = GET_X_LPARAM(lparam);
      self.press_y_ = GET_Y_LPARAM(lparam);
      {
        POINT cursor{};
        ::GetCursorPos(&cursor);
        const int edge = self.ResizeEdgeAt(cursor);
        self.resize_edge_ = edge;
        self.resizing_ = edge != 0;
        self.press_width_ = self.width_;
        self.press_height_ = self.height_;
        self.press_screen_x_ = cursor.x;
        self.press_screen_y_ = cursor.y;
        self.press_origin_x_ = self.origin_x_;
        self.press_origin_y_ = self.origin_y_;
        self.drag_dx_ = self.press_x_;
        self.drag_dy_ = self.press_y_;
      }
      ::SetCapture(hwnd);
      return 0;
    case WM_LBUTTONDBLCLK:
      // Escape hatch: a locked window cannot be dragged, so double-click
      // toggles the lock and reports it to Dart for persistence. Double-click
      // is unreachable while click-through is on (HTTRANSPARENT), which is why
      // the tray menu / hotkey remain the guaranteed escape hatch.
      if (self.click_through_) break;
      self.locked_ = !self.locked_;
      self.pressed_ = false;
      DebugLog("WM_LBUTTONDBLCLK locked=%d", self.locked_ ? 1 : 0);
      if (self.locked_callback_) self.locked_callback_(self.locked_);
      return 0;
    case WM_MOUSEMOVE:
      if (!self.pressed_) break;
      {
        POINT cursor;
        ::GetCursorPos(&cursor);
        const int move_x = cursor.x - self.press_screen_x_;
        const int move_y = cursor.y - self.press_screen_y_;
        if (self.resizing_) {
          // Use the origin captured on mouse-down, never the live origin_:
          // rewriting origin_ each move made left/top resizing drift away.
          int x = self.press_origin_x_;
          int y = self.press_origin_y_;
          int w = self.press_width_;
          int h = self.press_height_;
          if (self.resize_edge_ & 1) {
            w = std::max(kMinWidth, self.press_width_ - move_x);
            x = self.press_origin_x_ + self.press_width_ - w;
          }
          if (self.resize_edge_ & 2) {
            w = std::max(kMinWidth, self.press_width_ + move_x);
          }
          if (self.resize_edge_ & 4) {
            h = std::max(kMinHeight, self.press_height_ - move_y);
            y = self.press_origin_y_ + self.press_height_ - h;
          }
          if (self.resize_edge_ & 8) {
            h = std::max(kMinHeight, self.press_height_ + move_y);
          }
          // Clamp the whole rectangle inside the work area so resizing can
          // never push any edge off-screen.
          HMONITOR mon = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
          MONITORINFO mi{};
          mi.cbSize = sizeof(mi);
          if (::GetMonitorInfo(mon, &mi)) {
            const RECT& wk = mi.rcWork;
            const int max_w = std::max(kMinWidth,
                                       static_cast<int>(wk.right) - static_cast<int>(wk.left));
            const int max_h = std::max(kMinHeight,
                                       static_cast<int>(wk.bottom) - static_cast<int>(wk.top));
            w = std::min(w, max_w);
            h = std::min(h, max_h);
            x = std::clamp(x, static_cast<int>(wk.left),
                           std::max(static_cast<int>(wk.left),
                                    static_cast<int>(wk.right) - w));
            y = std::clamp(y, static_cast<int>(wk.top),
                           std::max(static_cast<int>(wk.top),
                                    static_cast<int>(wk.bottom) - h));
            // Left/top edges may have moved x/y; keep the opposite edge fixed.
            if (self.resize_edge_ & 1) {
              w = std::max(kMinWidth,
                           self.press_origin_x_ + self.press_width_ - x);
            }
            if (self.resize_edge_ & 4) {
              h = std::max(kMinHeight,
                           self.press_origin_y_ + self.press_height_ - y);
            }
          }
          self.origin_x_ = x;
          self.origin_y_ = y;
          self.width_ = w;
          self.height_ = h;
          ::SetWindowPos(hwnd, nullptr, x, y, w, h,
                         SWP_NOZORDER | SWP_NOACTIVATE);
          if (self.visible_) self.Render();
        } else {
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
          // Keep the overlay reachable: never let it leave the current work
          // area entirely (at least part of it stays on screen).
          HMONITOR mon = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
          MONITORINFO mi{};
          mi.cbSize = sizeof(mi);
          int new_x = cursor.x - self.drag_dx_;
          int new_y = cursor.y - self.drag_dy_;
          if (::GetMonitorInfo(mon, &mi)) {
            const RECT& w = mi.rcWork;
            new_x = std::clamp(new_x, static_cast<int>(w.left) - self.width_ + 80,
                               static_cast<int>(w.right) - 80);
            new_y = std::clamp(new_y, static_cast<int>(w.top) - self.height_ + 40,
                               static_cast<int>(w.bottom) - 40);
          }
          self.origin_x_ = new_x;
          self.origin_y_ = new_y;
          ::SetWindowPos(hwnd, nullptr, self.origin_x_, self.origin_y_, 0, 0,
                         SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
        }
      }
      return 0;
    case WM_LBUTTONUP:
      if (!self.pressed_) break;
      self.pressed_ = false;
      if (::GetCapture() == hwnd) ::ReleaseCapture();
      if (!self.dragging_ && !self.resizing_) break;
      self.dragging_ = false;
      self.resizing_ = false;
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

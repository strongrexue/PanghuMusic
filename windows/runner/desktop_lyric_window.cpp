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
constexpr int kPaddingY = 8;
constexpr int kTranslationFontSize = 18;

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

  hwnd_ = ::CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TRANSPARENT | WS_EX_TOPMOST | WS_EX_NOACTIVATE |
          WS_EX_TOOLWINDOW,
      kWindowClassName, L"", WS_POPUP, 0, 0, kDefaultWidth, kDefaultHeight,
      nullptr, nullptr, instance_, nullptr);
  if (hwnd_ == nullptr) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
    return false;
  }
  width_ = kDefaultWidth;
  height_ = kDefaultHeight;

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
  DebugLog("Create ok hwnd=%p origin=(%d,%d) size=(%d,%d)", hwnd_, origin_x_,
           origin_y_, width_, height_);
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

  // UpdateLayeredWindow with AC_SRC_ALPHA needs a real 32bpp DIB whose pixels
  // are premultiplied. GDI+'s Bitmap::GetHBITMAP flattens the alpha channel,
  // which makes the whole layered window invisible. Draw straight into a
  // DIB section we own so the alpha survives.
  BITMAPINFO bmi{};
  bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
  bmi.bmiHeader.biWidth = width_;
  bmi.bmiHeader.biHeight = -height_;  // top-down rows
  bmi.bmiHeader.biPlanes = 1;
  bmi.bmiHeader.biBitCount = 32;
  bmi.bmiHeader.biCompression = BI_RGB;
  void* bits = nullptr;
  HDC screen_dc = ::GetDC(nullptr);
  HBITMAP hbitmap = ::CreateDIBSection(screen_dc, &bmi, DIB_RGB_COLORS, &bits,
                                       nullptr, 0);
  if (hbitmap == nullptr || bits == nullptr) {
    DebugLog("CreateDIBSection FAILED err=%lu", ::GetLastError());
    ::ReleaseDC(nullptr, screen_dc);
    return;
  }
  const int stride = width_ * 4;
  Gdiplus::Bitmap bitmap(width_, height_, stride, PixelFormat32bppARGB,
                         static_cast<BYTE*>(bits));
  Gdiplus::Graphics graphics(&bitmap);
  graphics.SetSmoothingMode(Gdiplus::SmoothingModeHighQuality);
  graphics.SetTextRenderingHint(Gdiplus::TextRenderingHintAntiAliasGridFit);
  graphics.Clear(Gdiplus::Color(0, 0, 0, 0));

  // Dark backing panel so the lyric text stays legible on any wallpaper.
  {
    Gdiplus::SolidBrush backdrop(Gdiplus::Color(215, 16, 16, 20));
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
  Gdiplus::SolidBrush base_brush(Gdiplus::Color(
      120, ink.GetR(), ink.GetG(), ink.GetB()));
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
      Gdiplus::SolidBrush brush(lit ? ink : Gdiplus::Color(120, ink.GetR(),
                                                           ink.GetG(),
                                                           ink.GetB()));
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
    Gdiplus::SolidBrush sub_brush(Gdiplus::Color(150, ink.GetR(), ink.GetG(),
                                                 ink.GetB()));
    Gdiplus::RectF sub_rect(static_cast<Gdiplus::REAL>(kPaddingX),
                            static_cast<Gdiplus::REAL>(height_ - 34),
                            static_cast<Gdiplus::REAL>(width_ - 2 * kPaddingX),
                            28.0f);
    graphics.DrawString(sub.c_str(), static_cast<int>(sub.size()), &sub_font,
                        sub_rect, &format, &sub_brush);
  }

  // GDI+ writes straight (un-premultiplied) ARGB. AC_SRC_ALPHA requires the
  // colour channels to be premultiplied by alpha, otherwise the compositor
  // discards them. Premultiply in place before handing the DIB to the DC.
  auto* px = static_cast<BYTE*>(bits);
  for (int i = 0; i < width_ * height_; ++i) {
    BYTE a = px[i * 4 + 3];
    px[i * 4 + 0] = static_cast<BYTE>(px[i * 4 + 0] * a / 255);
    px[i * 4 + 1] = static_cast<BYTE>(px[i * 4 + 1] * a / 255);
    px[i * 4 + 2] = static_cast<BYTE>(px[i * 4 + 2] * a / 255);
  }

  {
    static int sample_count = 0;
    if (sample_count < 3) {
      const int idx = (height_ / 2) * stride + (width_ / 2) * 4 + 3;
      DebugLog("bitmap center alpha=%d (expect ~215 for backdrop)",
               px[idx]);
      ++sample_count;
    }
  }

  HDC memory_dc = ::CreateCompatibleDC(screen_dc);
  HGDIOBJ old_bitmap = ::SelectObject(memory_dc, hbitmap);

  POINT origin{origin_x_, origin_y_};
  SIZE size{width_, height_};
  BLENDFUNCTION blend{};
  blend.BlendOp = AC_SRC_OVER;
  blend.SourceConstantAlpha = 255;
  blend.AlphaFormat = AC_SRC_ALPHA;
  const BOOL ulw_ok = ::UpdateLayeredWindow(
      hwnd_, screen_dc, &origin, &size, memory_dc, nullptr, 0, &blend,
      ULW_ALPHA);
  {
    static int log_count = 0;
    if (log_count < 6 || !ulw_ok) {
      DebugLog("UpdateLayeredWindow ok=%d origin=(%d,%d) size=(%d,%d) err=%lu",
               ulw_ok, origin.x, origin.y, size.cx, size.cy,
               ::GetLastError());
      ++log_count;
    }
  }

  ::SelectObject(memory_dc, old_bitmap);
  ::DeleteDC(memory_dc);
  ::ReleaseDC(nullptr, screen_dc);
  ::DeleteObject(hbitmap);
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
      self.SavePosition();
      return 0;
    case WM_DESTROY:
      return 0;
    default:
      break;
  }
  return ::DefWindowProcW(hwnd, message, wparam, lparam);
}

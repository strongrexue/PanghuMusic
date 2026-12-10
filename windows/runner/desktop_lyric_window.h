#ifndef RUNNER_DESKTOP_LYRIC_WINDOW_H_
#define RUNNER_DESKTOP_LYRIC_WINDOW_H_

#include <windows.h>
#include <gdiplus.h>

#include <cstdint>
#include <functional>
#include <string>
#include <vector>

// Always-on-top layered window that renders desktop lyrics on Windows.
// Singleton: the native channel and the app message loop reach the same
// instance to update text and drive frames. Dart pushes a snapshot on
// track/line/theme changes; this class interpolates the sweep locally with
// QueryPerformanceCounter and redraws every message-loop turn.
class DesktopLyricWindow {
 public:
  struct Word {
    std::wstring text;
    int start_ms = 0;
    int end_ms = 0;
  };

  struct Snapshot {
    std::wstring text;
    std::wstring translation;
    std::wstring roman;
    std::vector<Word> words;
    int line_start_ms = 0;
    int position_ms = 0;
    bool playing = false;
    std::uint32_t seed_argb = 0xFFFFFFFF;
    float font_size = 32.0f;
  };

  // Called with true/false when the user double-clicks the overlay, so Dart
  // can persist the locked state.
  using LockedCallback = std::function<void(bool locked)>;

  static DesktopLyricWindow& Instance();

  DesktopLyricWindow(const DesktopLyricWindow&) = delete;
  DesktopLyricWindow& operator=(const DesktopLyricWindow&) = delete;

  bool Create(HINSTANCE instance);
  void Show();
  void Hide();
  bool IsVisible() const { return visible_; }

  // Replaces the rendered snapshot and anchors interpolation at "now".
  void SetSnapshot(const Snapshot& snapshot);

  // Lightweight progress/playback updates. Keep the existing text/words and
  // only re-anchor the local QPC clock. Filtering small jitter avoids a
  // highlighted word jumping backward on every Dart position tick.
  void UpdateProgress(int position_ms, bool playing);
  void SetPlaying(bool playing);

  // Locked only blocks dragging; the window still accepts mouse input.
  void SetLocked(bool locked);
  bool IsLocked() const { return locked_; }
  void SetLockedCallback(LockedCallback callback);

  // True click-through: WS_EX_TRANSPARENT + HTTRANSPARENT let every mouse
  // event fall through to the window below. Escape hatch is the tray menu or
  // the global hotkey, both of which call ToggleClickThrough().
  void SetClickThrough(bool enabled);
  bool IsClickThrough() const { return click_through_; }
  bool ToggleClickThrough();

  // Opacity (0..255) of the rounded backing panel. 0 hides the panel.
  void SetBackdropAlpha(int alpha);
  int BackdropAlpha() const { return backdrop_alpha_; }

  // Redraws the layered window. Safe to call every message-loop turn.
  void Render();

  void Destroy();

 private:
  DesktopLyricWindow() = default;
  ~DesktopLyricWindow();

  static LRESULT CALLBACK WndProc(HWND hwnd, UINT message, WPARAM wparam,
                                   LPARAM lparam);

  // Current playback position in ms, interpolated from the last snapshot.
  int CurrentPositionMs() const;

  // Which resize edge/corner the screen point falls on (bitmask 1=L 2=R
  // 4=T 8=B). Shared by hit-testing, drag start and cursor feedback.
  int ResizeEdgeAt(POINT screen_point) const;

  // Persist the overlay origin as a fraction of the monitor work area so it
  // adapts when the screen resolution changes.
  bool LoadPosition(const RECT& work, int work_w, int work_h);
  void SavePosition(const RECT& work, int work_w, int work_h) const;

  // 32bpp ARGB DIBSection used as the UpdateLayeredWindow source.
  bool EnsureBitmap(int width, int height);
  void ReleaseBitmap();

  HWND hwnd_ = nullptr;
  HINSTANCE instance_ = nullptr;
  ULONG_PTR gdiplus_token_ = 0;
  Snapshot snapshot_;
  bool has_snapshot_ = false;
  LARGE_INTEGER anchor_qpc_{};
  LARGE_INTEGER qpc_frequency_{};
  bool visible_ = false;
  int origin_x_ = 0;
  int origin_y_ = 0;
  int width_ = 0;
  int height_ = 0;

  HDC mem_dc_ = nullptr;
  HBITMAP mem_bmp_ = nullptr;
  HGDIOBJ mem_bmp_old_ = nullptr;
  std::uint32_t* pixels_ = nullptr;
  int bitmap_w_ = 0;
  int bitmap_h_ = 0;

  bool locked_ = false;
  LockedCallback locked_callback_;
  bool click_through_ = false;
  int backdrop_alpha_ = 0xC0;

  bool dragging_ = false;
  bool resizing_ = false;
  int resize_edge_ = 0;  // bitmask: 1=left 2=right 4=top 8=bottom
  bool pressed_ = false;
  int drag_dx_ = 0;
  int drag_dy_ = 0;
  int press_x_ = 0;
  int press_y_ = 0;
  int press_width_ = 0;
  int press_height_ = 0;
  int press_screen_x_ = 0;
  int press_screen_y_ = 0;
  // Origin captured on mouse-down. Resize math must use these instead of the
  // live origin_ (which is rewritten each move) to avoid cumulative drift.
  int press_origin_x_ = 0;
  int press_origin_y_ = 0;
};

#endif  // RUNNER_DESKTOP_LYRIC_WINDOW_H_

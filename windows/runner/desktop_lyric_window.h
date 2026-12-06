#ifndef RUNNER_DESKTOP_LYRIC_WINDOW_H_
#define RUNNER_DESKTOP_LYRIC_WINDOW_H_

#include <windows.h>
#include <gdiplus.h>

#include <cstdint>
#include <string>
#include <vector>

// A click-through, always-on-top layered window that renders desktop lyrics.
// Singleton: the native channel and the app message loop reach the same
// instance to update text and drive frames. Dart pushes a snapshot on
// track/line/play/theme changes; this class interpolates the sweep locally with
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

  static DesktopLyricWindow& Instance();

  DesktopLyricWindow(const DesktopLyricWindow&) = delete;
  DesktopLyricWindow& operator=(const DesktopLyricWindow&) = delete;

  bool Create(HINSTANCE instance);
  void Show();
  void Hide();
  bool IsVisible() const { return visible_; }

  // Replaces the rendered snapshot and anchors interpolation at "now".
  void SetSnapshot(const Snapshot& snapshot);

  // Redraws the layered window. Safe to call every message-loop turn.
  void Render();

  // While Ctrl is held the overlay drops click-through so it can be dragged.
  void SetCtrlDraggable(bool enabled);

  void Destroy();

 private:
  DesktopLyricWindow() = default;
  ~DesktopLyricWindow();

  static LRESULT CALLBACK WndProc(HWND hwnd, UINT message, WPARAM wparam,
                                  LPARAM lparam);

  // Current playback position in ms, interpolated from the last snapshot.
  int CurrentPositionMs() const;

  // Persist the overlay origin as a fraction of the monitor work area so it
  // adapts when the screen resolution changes.
  bool LoadPosition(const RECT& work, int work_w, int work_h);
  void SavePosition(const RECT& work, int work_w, int work_h) const;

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
  bool ctrl_draggable_ = false;
  bool dragging_ = false;
  int drag_dx_ = 0;
  int drag_dy_ = 0;
};

#endif  // RUNNER_DESKTOP_LYRIC_WINDOW_H_

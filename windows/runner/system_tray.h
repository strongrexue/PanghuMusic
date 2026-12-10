#ifndef RUNNER_SYSTEM_TRAY_H_
#define RUNNER_SYSTEM_TRAY_H_

#include <windows.h>

#include <functional>

// Win32 shell notification icon ("system tray") with a popup menu. Uses only
// the Windows SDK (shell32) so it adds no third-party dependency. A small
// hidden helper window receives the tray callbacks and owns the menu.
class SystemTray {
 public:
  struct Callbacks {
    std::function<void()> on_restore;
    std::function<void(bool)> on_toggle_lyrics;  // argument: now visible
    std::function<void()> on_exit;
    std::function<void()> on_play_pause;
    std::function<void()> on_next;
    std::function<void()> on_previous;
    std::function<void(bool)> on_click_through;  // argument: now enabled
    std::function<void(int)> on_set_backdrop_alpha;  // argument: 0..255
  };

  static SystemTray& Instance();

  bool Create(HINSTANCE instance, const Callbacks& callbacks);
  void Destroy();

  SystemTray(const SystemTray&) = delete;
  SystemTray& operator=(const SystemTray&) = delete;

 private:
  SystemTray() = default;
  ~SystemTray();

  static LRESULT CALLBACK HelperWndProc(HWND hwnd, UINT message, WPARAM wparam,
                                         LPARAM lparam);
  void ShowMenu();
  void Restore();

  HINSTANCE instance_ = nullptr;
  HWND helper_hwnd_ = nullptr;
  bool icon_added_ = false;
  Callbacks callbacks_;
};

#endif  // RUNNER_SYSTEM_TRAY_H_

#include "include/music_source_runtime/music_source_runtime_plugin.h"

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <queue>
#include <string>

#include <windows.h>

#include <flutter/plugin_registrar_windows.h>

#include "music_source_bridge.h"

namespace panghu {
namespace {

// Private window message used to wake the platform thread to run queued
// UI tasks. WM_APP range is reserved for application-private messages.
constexpr UINT kRunUiTaskMessage = WM_APP + 0x4D53;  // 'MS'

// Posts closures to the Flutter platform thread through the top-level
// window. The music-source script thread must never call the engine
// directly: BinaryMessenger/MethodResult calls made from a non-platform
// thread race the UI thread and crash the process (heap corruption, no
// log, no Dart exception). This mirrors Android (mainHandler.post) and
// iOS (DispatchQueue.main.async).
//
// Tasks are queued under a mutex and delivered with kRunUiTaskMessage.
// The queue is also drained opportunistically on any top-level window
// message, so a task posted before the HWND is known is still delivered
// on the next message instead of being lost.
class UiTaskDispatcher : public std::enable_shared_from_this<UiTaskDispatcher> {
 public:
  explicit UiTaskDispatcher(flutter::PluginRegistrarWindows* registrar)
      : registrar_(registrar) {
    if (auto* view = registrar_->GetView()) {
      hwnd_ = view->GetNativeWindow();
    }
  }

  UiTaskDispatcher(const UiTaskDispatcher&) = delete;
  UiTaskDispatcher& operator=(const UiTaskDispatcher&) = delete;

  // Registers the window-proc delegate. Must be called after the
  // dispatcher is owned by a shared_ptr (the delegate captures a weak
  // pointer so it can never dangle).
  void Start() {
    std::weak_ptr<UiTaskDispatcher> weak = shared_from_this();
    delegate_id_ = registrar_->RegisterTopLevelWindowProcDelegate(
        [weak](HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
          auto self = weak.lock();
          if (!self) return std::optional<LRESULT>();
          return self->OnWindowProc(hwnd, message, wparam, lparam);
        });
  }

  // Unregisters the delegate. Called from the plugin destructor, before
  // the bridges are destroyed.
  void Stop() {
    if (delegate_id_ >= 0) {
      registrar_->UnregisterTopLevelWindowProcDelegate(delegate_id_);
      delegate_id_ = -1;
    }
  }

  void Post(std::function<void()> task) {
    {
      std::lock_guard<std::mutex> lock(mutex_);
      queue_.push(std::move(task));
    }
    HWND hwnd = hwnd_.load(std::memory_order_acquire);
    if (hwnd != nullptr) {
      PostMessage(hwnd, kRunUiTaskMessage, 0, 0);
    }
    // Without an HWND the task stays queued until the next top-level
    // window message drains it in OnWindowProc.
  }

 private:
  std::optional<LRESULT> OnWindowProc(HWND hwnd, UINT message, WPARAM wparam,
                                      LPARAM lparam) {
    if (hwnd_.load(std::memory_order_acquire) == nullptr && hwnd != nullptr) {
      hwnd_.store(hwnd, std::memory_order_release);
    }
    Drain();
    if (message == kRunUiTaskMessage) {
      return 0;  // Consume only our own message.
    }
    return std::nullopt;
  }

  void Drain() {
    std::queue<std::function<void()>> pending;
    {
      std::lock_guard<std::mutex> lock(mutex_);
      pending.swap(queue_);
    }
    while (!pending.empty()) {
      pending.front()();
      pending.pop();
    }
  }

  flutter::PluginRegistrarWindows* registrar_;  // Not owned.
  std::atomic<HWND> hwnd_{nullptr};
  std::mutex mutex_;
  std::queue<std::function<void()>> queue_;
  int delegate_id_ = -1;
};

}  // namespace

class MusicSourceRuntimePlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar) {
    auto plugin = std::make_unique<MusicSourceRuntimePlugin>();

    plugin->dispatcher_ = std::make_shared<UiTaskDispatcher>(registrar);
    plugin->dispatcher_->Start();

    // Both bridges share one dispatcher. The weak capture drops tasks if
    // the plugin is already gone (engine shutdown); it never runs engine
    // calls on the script thread.
    std::weak_ptr<UiTaskDispatcher> weak = plugin->dispatcher_;
    auto ui_task = [weak](std::function<void()> task) {
      if (auto dispatcher = weak.lock()) {
        dispatcher->Post(std::move(task));
      }
    };

    // Main runtime and the update-check runtime are two independent bridges,
    // each with its own JS runtime, mirroring the Android/iOS plugins.
    plugin->main_bridge_ = std::make_unique<MusicSourceBridge>(
        registrar->messenger(), "panghu_music/music_source_runtime",
        ui_task);
    plugin->update_bridge_ = std::make_unique<MusicSourceBridge>(
        registrar->messenger(), "panghu_music/music_source_update_runtime",
        ui_task);

    registrar->AddPlugin(std::move(plugin));
  }

  MusicSourceRuntimePlugin() = default;

  ~MusicSourceRuntimePlugin() override {
    // Unregister first so the registrar never calls into the dispatcher
    // after it is destroyed. Member destruction then tears down the
    // bridges (declared after dispatcher_) before the dispatcher itself.
    if (dispatcher_) dispatcher_->Stop();
  }

 private:
  // Declared first: destroyed last, after both bridges.
  std::shared_ptr<UiTaskDispatcher> dispatcher_;
  std::unique_ptr<MusicSourceBridge> main_bridge_;
  std::unique_ptr<MusicSourceBridge> update_bridge_;
};

}  // namespace panghu

void MusicSourceRuntimePluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  panghu::MusicSourceRuntimePlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}

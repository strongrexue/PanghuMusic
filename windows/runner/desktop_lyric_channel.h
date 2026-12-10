#ifndef RUNNER_DESKTOP_LYRIC_CHANNEL_H_
#define RUNNER_DESKTOP_LYRIC_CHANNEL_H_

#include <flutter/binary_messenger.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <functional>
#include <memory>
#include <string>

// Method-channel bridge between Dart (desktop_lyric_service.dart) and the
// native layered lyric window. All calls are answered on the calling thread.
class DesktopLyricChannel {
 public:
  using MethodCall = flutter::MethodCall<flutter::EncodableValue>;
  using MethodResult = flutter::MethodResult<flutter::EncodableValue>;

  explicit DesktopLyricChannel(flutter::BinaryMessenger* messenger);
  ~DesktopLyricChannel();

  // Sends an unsolicited event (e.g. tray toggle) back to Dart, with an
  // optional argument map for events that carry a value (e.g. opacity).
  void SendEvent(const std::string& event,
                 flutter::EncodableMap args = flutter::EncodableMap());

  // Called when Dart asks the host window to switch its title bar between
  // dark and light. The owner (FlutterWindow) injects the actual DWM call.
  void SetWindowDarkCallback(std::function<void(bool dark)> callback);

 private:
  void HandleMethodCall(const MethodCall& call,
                        std::unique_ptr<MethodResult> result);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  std::function<void(bool dark)> window_dark_callback_;
};

#endif  // RUNNER_DESKTOP_LYRIC_CHANNEL_H_

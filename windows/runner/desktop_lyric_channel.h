#ifndef RUNNER_DESKTOP_LYRIC_CHANNEL_H_
#define RUNNER_DESKTOP_LYRIC_CHANNEL_H_

#include <flutter/binary_messenger.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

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

  // Sends an unsolicited event (e.g. tray toggle) back to Dart.
  void SendEvent(const std::string& event);

 private:
  void HandleMethodCall(const MethodCall& call,
                        std::unique_ptr<MethodResult> result);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

#endif  // RUNNER_DESKTOP_LYRIC_CHANNEL_H_

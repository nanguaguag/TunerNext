#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <atomic>
#include <functional>
#include <memory>

#include "metronome_output.h"
#include "win32_window.h"

// A window that hosts the Flutter view and native Windows platform channels.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  static constexpr UINT kUiCallbackMessage = WM_APP + 101;

  void SetupPlatformChannels();
  void PostToUiThread(std::function<void()> callback);

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  std::shared_ptr<std::atomic<bool>> alive_ =
      std::make_shared<std::atomic<bool>>(false);
  std::unique_ptr<WinMetronomeOutput> metronome_output_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      metronome_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      transport_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      platform_channel_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_

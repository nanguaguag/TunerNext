#include "flutter_window.h"

#include <dwmapi.h>
#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include <optional>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "flutter/generated_plugin_registrant.h"

namespace {

bool ExtractFloatPcm(const flutter::EncodableValue* args,
                     std::vector<float>* out_pcm) {
  if (args == nullptr) return false;
  if (const auto* direct = std::get_if<std::vector<float>>(args)) {
    *out_pcm = *direct;
    return true;
  }
  if (const auto* list = std::get_if<flutter::EncodableList>(args)) {
    if (!list->empty()) {
      if (const auto* first = std::get_if<std::vector<float>>(&list->front())) {
        *out_pcm = *first;
        return true;
      }
    }
  }
  return false;
}

bool ExtractIntArg(const flutter::EncodableValue* args, int* out_value) {
  if (args == nullptr) return false;
  if (const auto* v32 = std::get_if<int32_t>(args)) {
    *out_value = *v32;
    return true;
  }
  if (const auto* v64 = std::get_if<int64_t>(args)) {
    *out_value = static_cast<int>(*v64);
    return true;
  }
  return false;
}

std::optional<int64_t> QueryWindowsAccentColorArgb() {
  DWORD color = 0;
  BOOL opaque = FALSE;
  if (SUCCEEDED(::DwmGetColorizationColor(&color, &opaque))) {
    // Force full alpha so Material 3 seed color derivation uses the true RGB.
    const uint32_t argb = 0xFF000000u | (color & 0x00FFFFFFu);
    return static_cast<int64_t>(argb);
  }
  return std::nullopt;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  alive_->store(true, std::memory_order_release);
  SetupPlatformChannels();
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::PostToUiThread(std::function<void()> callback) {
  HWND hwnd = GetHandle();
  if (hwnd == nullptr || !alive_->load(std::memory_order_acquire)) {
    return;
  }
  auto* heap_fn = new std::function<void()>(std::move(callback));
  if (!::PostMessage(hwnd, kUiCallbackMessage, 0,
                     reinterpret_cast<LPARAM>(heap_fn))) {
    delete heap_fn;
  }
}

void FlutterWindow::SetupPlatformChannels() {
  auto* messenger = flutter_controller_->engine()->messenger();

  metronome_output_ = std::make_unique<WinMetronomeOutput>(
      [this](std::function<void()> fn) { PostToUiThread(std::move(fn)); });

  metronome_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "de.moekadu.tuner/metronome",
          &flutter::StandardMethodCodec::GetInstance());

  metronome_channel_->SetMethodCallHandler(
      [this](
          const flutter::MethodCall<flutter::EncodableValue>& call,
          std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
              result) {
        const std::string& method = call.method_name();
        if (method == "open") {
          int sample_rate = 0;
          if (!ExtractIntArg(call.arguments(), &sample_rate) ||
              sample_rate <= 0) {
            result->Error("metronome_audio", "Invalid sample rate");
            return;
          }
          auto shared_result = std::shared_ptr<
              flutter::MethodResult<flutter::EncodableValue>>(
              std::move(result));
          metronome_output_->Open(
              sample_rate, [shared_result](bool ok, const std::string& error) {
                if (ok) {
                  shared_result->Success();
                } else {
                  shared_result->Error("metronome_audio", error);
                }
              });
          return;
        }

        if (method == "write") {
          std::vector<float> pcm;
          if (!ExtractFloatPcm(call.arguments(), &pcm)) {
            result->Error("metronome_audio", "Expected Float32List PCM block");
            return;
          }
          auto shared_result = std::shared_ptr<
              flutter::MethodResult<flutter::EncodableValue>>(
              std::move(result));
          metronome_output_->Write(
              std::move(pcm),
              [shared_result](std::optional<int64_t> head,
                              const std::string& error) {
                if (!error.empty()) {
                  shared_result->Error("metronome_audio", error);
                } else if (head.has_value()) {
                  shared_result->Success(flutter::EncodableValue(*head));
                } else {
                  shared_result->Success();
                }
              });
          return;
        }

        if (method == "close") {
          metronome_output_->Close();
          result->Success();
          return;
        }

        if (method == "info") {
          flutter::EncodableMap info;
          info[flutter::EncodableValue("vibrator")] =
              flutter::EncodableValue(false);
          info[flutter::EncodableValue("queuedMs")] =
              flutter::EncodableValue(metronome_output_->QueuedMs());
          info[flutter::EncodableValue("audioApi")] =
              flutter::EncodableValue("WASAPI");
#ifdef FLUTTER_VERSION
          info[flutter::EncodableValue("version")] =
              flutter::EncodableValue(std::string(FLUTTER_VERSION));
#endif
          result->Success(flutter::EncodableValue(info));
          return;
        }

        result->NotImplemented();
      });

  transport_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "de.moekadu.tuner/transport",
          &flutter::StandardMethodCodec::GetInstance());

  transport_channel_->SetMethodCallHandler(
      [this](
          const flutter::MethodCall<flutter::EncodableValue>& call,
          std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
              result) {
        const std::string& method = call.method_name();
        if (method == "source" || method == "translations") {
          const wchar_t* url =
              (method == "source")
                  ? L"https://codeberg.org/thetwom/metronome"
                  : L"https://translate.codeberg.org/projects/metronome";
          HINSTANCE res =
              ::ShellExecuteW(GetHandle(), L"open", url, nullptr, nullptr,
                              SW_SHOWNORMAL);
          bool opened = reinterpret_cast<INT_PTR>(res) > 32;
          result->Success(flutter::EncodableValue(opened));
          return;
        }
        if (method == "begin") {
          result->Success(flutter::EncodableValue(true));
          return;
        }
        if (method == "metadata" || method == "end") {
          result->Success();
          return;
        }
        result->NotImplemented();
      });

  platform_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "de.moekadu.tuner/platform",
          &flutter::StandardMethodCodec::GetInstance());

  platform_channel_->SetMethodCallHandler(
      [this](
          const flutter::MethodCall<flutter::EncodableValue>& call,
          std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
              result) {
        const std::string& method = call.method_name();
        if (method == "setDisplayOnLockScreen") {
          result->Success();
          return;
        }
        if (method == "getSystemAccentColor") {
          auto color = QueryWindowsAccentColorArgb();
          if (color.has_value()) {
            result->Success(flutter::EncodableValue(*color));
          } else {
            result->Success();
          }
          return;
        }
        if (method == "decodeAudioFile" || method == "decodeMetronomeSound") {
          const auto* args =
              std::get_if<flutter::EncodableMap>(call.arguments());
          if (args == nullptr) {
            result->Error("INVALID_ARGS", "Audio file path is required");
            return;
          }
          auto it = args->find(flutter::EncodableValue("path"));
          if (it == args->end()) {
            result->Error("INVALID_ARGS", "Audio file path is required");
            return;
          }
          const auto* path = std::get_if<std::string>(&it->second);
          if (path == nullptr || path->empty()) {
            result->Error("INVALID_ARGS", "Audio file path is required");
            return;
          }

          const std::string path_copy = *path;
          const bool sound_clip = (method == "decodeMetronomeSound");
          auto shared_result = std::shared_ptr<
              flutter::MethodResult<flutter::EncodableValue>>(
              std::move(result));
          auto alive = alive_;
          HWND hwnd = GetHandle();
          std::thread([hwnd, alive, path_copy, sound_clip, shared_result]() {
            int sample_rate = 0;
            std::vector<uint8_t> pcm16;
            std::string error;
            bool ok = DecodeAudioFileMediaFoundation(
                path_copy, sound_clip, &sample_rate, &pcm16, &error);
            if (hwnd == nullptr || !alive->load(std::memory_order_acquire)) {
              return;
            }
            auto* heap_fn = new std::function<void()>(
                [shared_result, ok, sample_rate, pcm = std::move(pcm16),
                 err = std::move(error)]() mutable {
                  if (ok) {
                    flutter::EncodableMap payload;
                    payload[flutter::EncodableValue("sampleRate")] =
                        flutter::EncodableValue(sample_rate);
                    payload[flutter::EncodableValue("pcm16Bytes")] =
                        flutter::EncodableValue(std::move(pcm));
                    shared_result->Success(flutter::EncodableValue(payload));
                  } else {
                    shared_result->Error("DECODE_ERROR", err);
                  }
                });
            if (!::PostMessage(hwnd, kUiCallbackMessage, 0,
                               reinterpret_cast<LPARAM>(heap_fn))) {
              delete heap_fn;
            }
          }).detach();
          return;
        }

        // shareFile and getInitialOpenFile intentionally fall back to
        // FilePicker.saveFile and CLI launch args on Windows.
        result->NotImplemented();
      });
}

void FlutterWindow::OnDestroy() {
  alive_->store(false, std::memory_order_release);
  if (metronome_channel_) {
    metronome_channel_->SetMethodCallHandler(nullptr);
    metronome_channel_ = nullptr;
  }
  if (transport_channel_) {
    transport_channel_->SetMethodCallHandler(nullptr);
    transport_channel_ = nullptr;
  }
  if (platform_channel_) {
    platform_channel_->SetMethodCallHandler(nullptr);
    platform_channel_ = nullptr;
  }
  if (metronome_output_) {
    metronome_output_->Close();
    metronome_output_ = nullptr;
  }
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == kUiCallbackMessage) {
    auto* heap_fn = reinterpret_cast<std::function<void()>*>(lparam);
    if (heap_fn != nullptr) {
      if (alive_->load(std::memory_order_acquire)) {
        (*heap_fn)();
      }
      delete heap_fn;
    }
    return 0;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

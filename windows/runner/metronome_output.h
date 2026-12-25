#ifndef RUNNER_METRONOME_OUTPUT_H_
#define RUNNER_METRONOME_OUTPUT_H_

#include <windows.h>

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>
#include <vector>

struct IMMDeviceEnumerator;
struct IMMDevice;
struct IAudioClient;
struct IAudioRenderClient;

// Low-latency Windows WASAPI streaming mono Float32 PCM sink.
// All blocking WASAPI operations execute on a dedicated worker thread;
// completions are marshaled back to the caller via |ui_dispatch|.
class WinMetronomeOutput {
 public:
  using UiDispatch = std::function<void(std::function<void()>)>;
  using OpenCallback = std::function<void(bool ok, const std::string& error)>;
  using WriteCallback = std::function<void(std::optional<int64_t> head,
                                           const std::string& error)>;

  explicit WinMetronomeOutput(UiDispatch ui_dispatch);
  ~WinMetronomeOutput();

  WinMetronomeOutput(const WinMetronomeOutput&) = delete;
  WinMetronomeOutput& operator=(const WinMetronomeOutput&) = delete;

  void Open(int sample_rate, OpenCallback callback);
  void Write(std::vector<float> pcm, WriteCallback callback);
  void Close();
  int QueuedMs() const { return queued_ms_.load(std::memory_order_relaxed); }

 private:
  enum class CommandKind { kOpen, kWrite, kClose, kShutdown };

  struct Command {
    CommandKind kind = CommandKind::kClose;
    uint64_t generation = 0;
    int sample_rate = 48000;
    std::vector<float> pcm;
    OpenCallback open_cb;
    WriteCallback write_cb;
  };

  void WorkerLoop();
  bool OpenWasapi(int sample_rate, std::string* error_out);
  std::optional<int64_t> WriteWasapi(const std::vector<float>& pcm,
                                     uint64_t generation,
                                     std::string* error_out);
  void CloseWasapi();

  UiDispatch ui_dispatch_;
  HANDLE stop_event_ = nullptr;
  HANDLE audio_event_ = nullptr;

  mutable std::mutex mutex_;
  std::condition_variable cv_;
  std::deque<Command> queue_;
  std::atomic<uint64_t> generation_{0};
  std::atomic<int> queued_ms_{0};
  bool shutting_down_ = false;

  // Owned exclusively by WorkerLoop:
  IMMDeviceEnumerator* enumerator_ = nullptr;
  IMMDevice* device_ = nullptr;
  IAudioClient* audio_client_ = nullptr;
  IAudioRenderClient* render_client_ = nullptr;
  UINT32 buffer_frame_count_ = 0;
  int sample_rate_ = 48000;
  int64_t frames_written_ = 0;
  int64_t last_head_ = 0;
  bool started_ = false;

  std::thread worker_;
};

// Decodes a local audio file into 16-bit little-endian mono PCM using Windows
// Media Foundation. When |sound_clip| is true, stops shortly after 5 seconds so
// Dart can detect truncation cleanly.
bool DecodeAudioFileMediaFoundation(const std::string& utf8_path,
                                    bool sound_clip,
                                    int* out_sample_rate,
                                    std::vector<uint8_t>* out_pcm16,
                                    std::string* out_error);

#endif  // RUNNER_METRONOME_OUTPUT_H_

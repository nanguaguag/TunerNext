#ifndef RUNNER_METRONOME_OUTPUT_H_
#define RUNNER_METRONOME_OUTPUT_H_

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <functional>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

struct pa_simple;

// Streaming mono Float32 PCM sink backed by PulseAudio/PipeWire (libpulse-simple).
// Blocking writes run on a dedicated worker thread so the GTK main loop stays responsive.
class LinuxMetronomeOutput {
 public:
  using OpenCallback = std::function<void(bool ok, const std::string& error)>;
  using WriteCallback = std::function<void(bool has_head,
                                           int64_t head,
                                           const std::string& error)>;

  LinuxMetronomeOutput();
  ~LinuxMetronomeOutput();

  LinuxMetronomeOutput(const LinuxMetronomeOutput&) = delete;
  LinuxMetronomeOutput& operator=(const LinuxMetronomeOutput&) = delete;

  void Open(int sample_rate, OpenCallback callback);
  void Write(std::vector<float> pcm, WriteCallback callback);
  void Close();
  int QueuedMs() const { return queued_ms_.load(std::memory_order_relaxed); }
  const char* AudioApiName() const;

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
  bool OpenStream(int sample_rate, std::string* error_out);
  bool WriteStream(const std::vector<float>& pcm,
                   uint64_t generation,
                   bool* out_has_head,
                   int64_t* out_head,
                   std::string* error_out);
  void CloseStream();

  mutable std::mutex mutex_;
  std::condition_variable cv_;
  std::deque<Command> queue_;
  std::atomic<uint64_t> generation_{0};
  std::atomic<int> queued_ms_{0};
  bool shutting_down_ = false;

  pa_simple* pa_ = nullptr;
  int sample_rate_ = 48000;
  int64_t frames_written_ = 0;
  int64_t last_head_ = 0;

  std::thread worker_;
};

#endif  // RUNNER_METRONOME_OUTPUT_H_

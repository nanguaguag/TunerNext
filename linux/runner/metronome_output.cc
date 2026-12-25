#include "metronome_output.h"

#include <algorithm>
#include <utility>

#ifdef HAVE_PULSE_SIMPLE
#include <pulse/error.h>
#include <pulse/simple.h>
#endif

LinuxMetronomeOutput::LinuxMetronomeOutput() {
  worker_ = std::thread(&LinuxMetronomeOutput::WorkerLoop, this);
}

LinuxMetronomeOutput::~LinuxMetronomeOutput() {
  {
    std::lock_guard<std::mutex> lock(mutex_);
    shutting_down_ = true;
    generation_.fetch_add(1, std::memory_order_acq_rel);
    queue_.clear();
    Command cmd;
    cmd.kind = CommandKind::kShutdown;
    queue_.push_back(std::move(cmd));
  }
  cv_.notify_all();
  if (worker_.joinable()) {
    worker_.join();
  }
}

const char* LinuxMetronomeOutput::AudioApiName() const {
#ifdef HAVE_PULSE_SIMPLE
  return "PulseAudio";
#else
  return "Unavailable";
#endif
}

void LinuxMetronomeOutput::Open(int sample_rate, OpenCallback callback) {
  uint64_t next_gen = generation_.fetch_add(1, std::memory_order_acq_rel) + 1;
  std::vector<WriteCallback> cancelled_writes;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (shutting_down_) {
      if (callback) {
        callback(false, "Metronome output disposed");
      }
      return;
    }
    for (auto& pending : queue_) {
      if (pending.kind == CommandKind::kWrite && pending.write_cb) {
        cancelled_writes.push_back(std::move(pending.write_cb));
      }
    }
    queue_.clear();
    Command cmd;
    cmd.kind = CommandKind::kOpen;
    cmd.generation = next_gen;
    cmd.sample_rate = sample_rate;
    cmd.open_cb = std::move(callback);
    queue_.push_back(std::move(cmd));
  }
  for (auto& cb : cancelled_writes) {
    cb(false, 0, "");
  }
  cv_.notify_one();
}

void LinuxMetronomeOutput::Write(std::vector<float> pcm,
                                 WriteCallback callback) {
  uint64_t cur_gen = generation_.load(std::memory_order_acquire);
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (shutting_down_) {
      if (callback) {
        callback(false, 0, "");
      }
      return;
    }
    Command cmd;
    cmd.kind = CommandKind::kWrite;
    cmd.generation = cur_gen;
    cmd.pcm = std::move(pcm);
    cmd.write_cb = std::move(callback);
    queue_.push_back(std::move(cmd));
  }
  cv_.notify_one();
}

void LinuxMetronomeOutput::Close() {
  uint64_t next_gen = generation_.fetch_add(1, std::memory_order_acq_rel) + 1;
  queued_ms_.store(0, std::memory_order_relaxed);
  std::vector<WriteCallback> cancelled_writes;
  std::vector<OpenCallback> cancelled_opens;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    for (auto& pending : queue_) {
      if (pending.kind == CommandKind::kWrite && pending.write_cb) {
        cancelled_writes.push_back(std::move(pending.write_cb));
      } else if (pending.kind == CommandKind::kOpen && pending.open_cb) {
        cancelled_opens.push_back(std::move(pending.open_cb));
      }
    }
    queue_.clear();
    if (!shutting_down_) {
      Command cmd;
      cmd.kind = CommandKind::kClose;
      cmd.generation = next_gen;
      queue_.push_back(std::move(cmd));
    }
  }
  for (auto& cb : cancelled_writes) {
    cb(false, 0, "");
  }
  for (auto& cb : cancelled_opens) {
    cb(false, "Metronome stream closed");
  }
  cv_.notify_one();
}

void LinuxMetronomeOutput::WorkerLoop() {
  while (true) {
    Command cmd;
    {
      std::unique_lock<std::mutex> lock(mutex_);
      cv_.wait(lock, [this]() { return !queue_.empty(); });
      cmd = std::move(queue_.front());
      queue_.pop_front();
    }

    if (cmd.kind == CommandKind::kShutdown) {
      CloseStream();
      break;
    }

    if (cmd.kind == CommandKind::kClose) {
      CloseStream();
      continue;
    }

    if (cmd.kind == CommandKind::kOpen) {
      CloseStream();
      if (cmd.generation != generation_.load(std::memory_order_acquire)) {
        if (cmd.open_cb) {
          cmd.open_cb(false, "Metronome stream superseded");
        }
        continue;
      }
      std::string error;
      bool ok = OpenStream(cmd.sample_rate, &error);
      if (cmd.open_cb) {
        cmd.open_cb(ok, error);
      }
      continue;
    }

    if (cmd.kind == CommandKind::kWrite) {
      if (cmd.generation != generation_.load(std::memory_order_acquire) ||
          pa_ == nullptr) {
        if (cmd.write_cb) {
          cmd.write_cb(false, 0, "");
        }
        continue;
      }
      bool has_head = false;
      int64_t head = 0;
      std::string error;
      WriteStream(cmd.pcm, cmd.generation, &has_head, &head, &error);
      if (!error.empty()) {
        CloseStream();
      }
      if (cmd.write_cb) {
        cmd.write_cb(has_head, head, error);
      }
    }
  }
}

bool LinuxMetronomeOutput::OpenStream(int sample_rate, std::string* error_out) {
  if (sample_rate <= 0) {
    *error_out = "Invalid sample rate";
    return false;
  }
#ifdef HAVE_PULSE_SIMPLE
  pa_sample_spec spec;
  spec.format = PA_SAMPLE_FLOAT32LE;
  spec.rate = static_cast<uint32_t>(sample_rate);
  spec.channels = 1;

  // Target ~60 ms playback buffer matching Android and macOS.
  const uint32_t target_bytes =
      static_cast<uint32_t>(sample_rate) * sizeof(float) * 60u / 1000u;
  pa_buffer_attr attr;
  attr.maxlength = target_bytes * 2u;
  attr.tlength = target_bytes;
  attr.prebuf = static_cast<uint32_t>(-1);
  attr.minreq = static_cast<uint32_t>(-1);
  attr.fragsize = static_cast<uint32_t>(-1);

  int pa_error = 0;
  pa_ = pa_simple_new(nullptr, "tunerNext", PA_STREAM_PLAYBACK, nullptr,
                      "Metronome", &spec, nullptr, &attr, &pa_error);
  if (pa_ == nullptr) {
    const char* msg = pa_strerror(pa_error);
    *error_out = msg != nullptr ? std::string(msg)
                                : std::string("PulseAudio stream open failed");
    return false;
  }
  sample_rate_ = sample_rate;
  frames_written_ = 0;
  last_head_ = 0;
  queued_ms_.store(0, std::memory_order_relaxed);
  return true;
#else
  sample_rate_ = sample_rate;
  *error_out = "PulseAudio output unavailable (libpulse-simple not linked)";
  return false;
#endif
}

bool LinuxMetronomeOutput::WriteStream(const std::vector<float>& pcm,
                                       uint64_t generation,
                                       bool* out_has_head,
                                       int64_t* out_head,
                                       std::string* error_out) {
  *out_has_head = false;
  *out_head = 0;
#ifdef HAVE_PULSE_SIMPLE
  if (pa_ == nullptr ||
      generation != generation_.load(std::memory_order_acquire)) {
    return false;
  }
  if (!pcm.empty()) {
    int pa_error = 0;
    if (pa_simple_write(pa_, pcm.data(), pcm.size() * sizeof(float),
                        &pa_error) < 0) {
      const char* msg = pa_strerror(pa_error);
      *error_out = msg != nullptr ? std::string(msg)
                                  : std::string("PulseAudio write failed");
      return false;
    }
    frames_written_ += static_cast<int64_t>(pcm.size());
  }
  if (generation != generation_.load(std::memory_order_acquire)) {
    return false;
  }

  int pa_error = 0;
  pa_usec_t latency_us = pa_simple_get_latency(pa_, &pa_error);
  int64_t queued_frames = 0;
  if (latency_us != static_cast<pa_usec_t>(-1)) {
    queued_frames = static_cast<int64_t>(
        (static_cast<uint64_t>(latency_us) *
         static_cast<uint64_t>(sample_rate_)) /
        1000000ULL);
    if (queued_frames > frames_written_) {
      queued_frames = frames_written_;
    }
  }

  const int64_t head = std::max(last_head_, frames_written_ - queued_frames);
  last_head_ = head;
  const int queued_ms = static_cast<int>(
      (queued_frames * 1000) / static_cast<int64_t>(sample_rate_));
  queued_ms_.store(queued_ms, std::memory_order_relaxed);
  *out_has_head = true;
  *out_head = head;
  return true;
#else
  (void)pcm;
  (void)generation;
  *error_out = "PulseAudio output unavailable";
  return false;
#endif
}

void LinuxMetronomeOutput::CloseStream() {
#ifdef HAVE_PULSE_SIMPLE
  if (pa_ != nullptr) {
    int pa_error = 0;
    pa_simple_flush(pa_, &pa_error);
    pa_simple_free(pa_);
    pa_ = nullptr;
  }
#endif
  frames_written_ = 0;
  last_head_ = 0;
  queued_ms_.store(0, std::memory_order_relaxed);
}

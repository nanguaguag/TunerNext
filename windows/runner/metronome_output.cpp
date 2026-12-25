#include "metronome_output.h"

#include <audioclient.h>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>
#include <mmdeviceapi.h>
#include <mmreg.h>

#include <algorithm>
#include <cstdio>
#include <cstring>

namespace {

constexpr size_t kMaxDecodedPcmBytes = 128u * 1024u * 1024u;

template <typename T>
void SafeRelease(T*& ptr) {
  if (ptr != nullptr) {
    ptr->Release();
    ptr = nullptr;
  }
}

std::wstring Utf16FromUtf8(const std::string& utf8) {
  if (utf8.empty()) return std::wstring();
  int needed = ::MultiByteToWideChar(
      CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
      static_cast<int>(utf8.size()), nullptr, 0);
  if (needed <= 0) return std::wstring();
  std::wstring wide(static_cast<size_t>(needed), L'\0');
  int written = ::MultiByteToWideChar(
      CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
      static_cast<int>(utf8.size()), wide.data(), needed);
  if (written <= 0) return std::wstring();
  return wide;
}

std::string FormatHResult(const char* prefix, HRESULT hr) {
  char buf[96];
  snprintf(buf, sizeof(buf), "%s (HRESULT 0x%08lx)", prefix,
           static_cast<unsigned long>(hr));
  return std::string(buf);
}

}  // namespace

WinMetronomeOutput::WinMetronomeOutput(UiDispatch ui_dispatch)
    : ui_dispatch_(std::move(ui_dispatch)) {
  stop_event_ = ::CreateEventW(nullptr, TRUE, FALSE, nullptr);
  audio_event_ = ::CreateEventW(nullptr, FALSE, FALSE, nullptr);
  worker_ = std::thread(&WinMetronomeOutput::WorkerLoop, this);
}

WinMetronomeOutput::~WinMetronomeOutput() {
  {
    std::lock_guard<std::mutex> lock(mutex_);
    shutting_down_ = true;
    generation_.fetch_add(1, std::memory_order_acq_rel);
    if (stop_event_ != nullptr) {
      ::SetEvent(stop_event_);
    }
    queue_.clear();
    Command cmd;
    cmd.kind = CommandKind::kShutdown;
    queue_.push_back(std::move(cmd));
  }
  cv_.notify_all();
  if (worker_.joinable()) {
    worker_.join();
  }
  if (stop_event_ != nullptr) {
    ::CloseHandle(stop_event_);
    stop_event_ = nullptr;
  }
  if (audio_event_ != nullptr) {
    ::CloseHandle(audio_event_);
    audio_event_ = nullptr;
  }
}

void WinMetronomeOutput::Open(int sample_rate, OpenCallback callback) {
  uint64_t next_gen = generation_.fetch_add(1, std::memory_order_acq_rel) + 1;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (shutting_down_) {
      if (callback) {
        ui_dispatch_([cb = std::move(callback)]() {
          cb(false, "Metronome output disposed");
        });
      }
      return;
    }
    if (stop_event_ != nullptr) {
      ::SetEvent(stop_event_);
    }
    // Cancel any stale pending writes before opening a new stream.
    for (auto& pending : queue_) {
      if (pending.kind == CommandKind::kWrite && pending.write_cb) {
        auto cb = std::move(pending.write_cb);
        ui_dispatch_([fn = std::move(cb)]() { fn(std::nullopt, ""); });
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
  cv_.notify_one();
}

void WinMetronomeOutput::Write(std::vector<float> pcm, WriteCallback callback) {
  uint64_t cur_gen = generation_.load(std::memory_order_acquire);
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (shutting_down_) {
      if (callback) {
        ui_dispatch_([cb = std::move(callback)]() { cb(std::nullopt, ""); });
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

void WinMetronomeOutput::Close() {
  uint64_t next_gen = generation_.fetch_add(1, std::memory_order_acq_rel) + 1;
  queued_ms_.store(0, std::memory_order_relaxed);
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (stop_event_ != nullptr) {
      ::SetEvent(stop_event_);
    }
    for (auto& pending : queue_) {
      if (pending.kind == CommandKind::kWrite && pending.write_cb) {
        auto cb = std::move(pending.write_cb);
        ui_dispatch_([fn = std::move(cb)]() { fn(std::nullopt, ""); });
      } else if (pending.kind == CommandKind::kOpen && pending.open_cb) {
        auto cb = std::move(pending.open_cb);
        ui_dispatch_(
            [fn = std::move(cb)]() { fn(false, "Metronome stream closed"); });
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
  cv_.notify_one();
}

void WinMetronomeOutput::WorkerLoop() {
  HRESULT com_hr = ::CoInitializeEx(nullptr, COINIT_MULTITHREADED);
  bool com_inited = SUCCEEDED(com_hr);

  while (true) {
    Command cmd;
    {
      std::unique_lock<std::mutex> lock(mutex_);
      cv_.wait(lock, [this]() { return !queue_.empty(); });
      cmd = std::move(queue_.front());
      queue_.pop_front();
    }

    if (cmd.kind == CommandKind::kShutdown) {
      CloseWasapi();
      break;
    }

    if (cmd.kind == CommandKind::kClose) {
      CloseWasapi();
      continue;
    }

    if (cmd.kind == CommandKind::kOpen) {
      CloseWasapi();
      if (cmd.generation != generation_.load(std::memory_order_acquire)) {
        if (cmd.open_cb) {
          ui_dispatch_([cb = std::move(cmd.open_cb)]() {
            cb(false, "Metronome stream superseded");
          });
        }
        continue;
      }
      if (stop_event_ != nullptr) {
        ::ResetEvent(stop_event_);
      }
      std::string error;
      bool ok = OpenWasapi(cmd.sample_rate, &error);
      if (cmd.open_cb) {
        ui_dispatch_([cb = std::move(cmd.open_cb), ok,
                      err = std::move(error)]() { cb(ok, err); });
      }
      continue;
    }

    if (cmd.kind == CommandKind::kWrite) {
      if (cmd.generation != generation_.load(std::memory_order_acquire) ||
          audio_client_ == nullptr || render_client_ == nullptr) {
        if (cmd.write_cb) {
          ui_dispatch_(
              [cb = std::move(cmd.write_cb)]() { cb(std::nullopt, ""); });
        }
        continue;
      }
      std::string error;
      auto head = WriteWasapi(cmd.pcm, cmd.generation, &error);
      if (!error.empty()) {
        CloseWasapi();
      }
      if (cmd.write_cb) {
        ui_dispatch_([cb = std::move(cmd.write_cb), head,
                      err = std::move(error)]() { cb(head, err); });
      }
    }
  }

  if (com_inited) {
    ::CoUninitialize();
  }
}

bool WinMetronomeOutput::OpenWasapi(int sample_rate, std::string* error_out) {
  if (sample_rate <= 0) {
    *error_out = "Invalid sample rate";
    return false;
  }

  HRESULT hr = ::CoCreateInstance(
      __uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
      __uuidof(IMMDeviceEnumerator), reinterpret_cast<void**>(&enumerator_));
  if (FAILED(hr)) {
    *error_out = FormatHResult("CoCreateInstance(MMDeviceEnumerator) failed", hr);
    CloseWasapi();
    return false;
  }

  hr = enumerator_->GetDefaultAudioEndpoint(eRender, eConsole, &device_);
  if (FAILED(hr)) {
    *error_out = FormatHResult("No default audio output device", hr);
    CloseWasapi();
    return false;
  }

  hr = device_->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                         reinterpret_cast<void**>(&audio_client_));
  if (FAILED(hr)) {
    *error_out = FormatHResult("IAudioClient activation failed", hr);
    CloseWasapi();
    return false;
  }

  WAVEFORMATEX wfx{};
  wfx.wFormatTag = WAVE_FORMAT_IEEE_FLOAT;
  wfx.nChannels = 1;
  wfx.nSamplesPerSec = static_cast<DWORD>(sample_rate);
  wfx.wBitsPerSample = 32;
  wfx.nBlockAlign =
      static_cast<WORD>((wfx.nChannels * wfx.wBitsPerSample) / 8);
  wfx.nAvgBytesPerSec = wfx.nSamplesPerSec * wfx.nBlockAlign;
  wfx.cbSize = 0;

  // 60 ms shared buffer with OS sample-rate/channel conversion and event callback.
  const REFERENCE_TIME buffer_duration = 60 * 10000;
  const DWORD stream_flags = AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM |
                             AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY |
                             AUDCLNT_STREAMFLAGS_EVENTCALLBACK;

  hr = audio_client_->Initialize(AUDCLNT_SHAREMODE_SHARED, stream_flags,
                                 buffer_duration, 0, &wfx, nullptr);
  if (FAILED(hr)) {
    *error_out = FormatHResult("IAudioClient::Initialize failed", hr);
    CloseWasapi();
    return false;
  }

  hr = audio_client_->SetEventHandle(audio_event_);
  if (FAILED(hr)) {
    *error_out = FormatHResult("IAudioClient::SetEventHandle failed", hr);
    CloseWasapi();
    return false;
  }

  hr = audio_client_->GetBufferSize(&buffer_frame_count_);
  if (FAILED(hr) || buffer_frame_count_ == 0) {
    *error_out = FormatHResult("IAudioClient::GetBufferSize failed", hr);
    CloseWasapi();
    return false;
  }

  hr = audio_client_->GetService(__uuidof(IAudioRenderClient),
                                 reinterpret_cast<void**>(&render_client_));
  if (FAILED(hr)) {
    *error_out = FormatHResult("GetService(IAudioRenderClient) failed", hr);
    CloseWasapi();
    return false;
  }

  sample_rate_ = sample_rate;
  frames_written_ = 0;
  last_head_ = 0;
  started_ = false;
  queued_ms_.store(0, std::memory_order_relaxed);
  return true;
}

std::optional<int64_t> WinMetronomeOutput::WriteWasapi(
    const std::vector<float>& pcm, uint64_t generation,
    std::string* error_out) {
  size_t offset = 0;
  const size_t total = pcm.size();

  while (offset < total) {
    if (generation != generation_.load(std::memory_order_acquire)) {
      return std::nullopt;
    }

    UINT32 padding = 0;
    HRESULT hr = audio_client_->GetCurrentPadding(&padding);
    if (FAILED(hr)) {
      *error_out = FormatHResult("GetCurrentPadding failed", hr);
      return std::nullopt;
    }

    UINT32 available =
        padding < buffer_frame_count_ ? (buffer_frame_count_ - padding) : 0;
    if (available == 0) {
      if (!started_) {
        hr = audio_client_->Start();
        if (FAILED(hr)) {
          *error_out = FormatHResult("IAudioClient::Start failed", hr);
          return std::nullopt;
        }
        started_ = true;
      }
      HANDLE handles[2] = {stop_event_, audio_event_};
      DWORD wait_res = ::WaitForMultipleObjects(2, handles, FALSE, 50);
      if (wait_res == WAIT_OBJECT_0 ||
          generation != generation_.load(std::memory_order_acquire)) {
        return std::nullopt;
      }
      continue;
    }

    const UINT32 remaining = static_cast<UINT32>(total - offset);
    const UINT32 to_write = std::min(available, remaining);

    BYTE* data = nullptr;
    hr = render_client_->GetBuffer(to_write, &data);
    if (FAILED(hr)) {
      *error_out = FormatHResult("IAudioRenderClient::GetBuffer failed", hr);
      return std::nullopt;
    }

    std::memcpy(data, pcm.data() + offset,
                static_cast<size_t>(to_write) * sizeof(float));

    hr = render_client_->ReleaseBuffer(to_write, 0);
    if (FAILED(hr)) {
      *error_out =
          FormatHResult("IAudioRenderClient::ReleaseBuffer failed", hr);
      return std::nullopt;
    }

    offset += to_write;
    frames_written_ += static_cast<int64_t>(to_write);

    if (!started_) {
      hr = audio_client_->Start();
      if (FAILED(hr)) {
        *error_out = FormatHResult("IAudioClient::Start failed", hr);
        return std::nullopt;
      }
      started_ = true;
    }
  }

  UINT32 padding = 0;
  HRESULT hr = audio_client_->GetCurrentPadding(&padding);
  if (FAILED(hr)) {
    *error_out = FormatHResult("GetCurrentPadding failed", hr);
    return std::nullopt;
  }

  const int64_t queued_frames =
      std::min(frames_written_, static_cast<int64_t>(padding));
  const int64_t head = std::max(last_head_, frames_written_ - queued_frames);
  last_head_ = head;
  const int queued_ms =
      static_cast<int>((queued_frames * 1000) / static_cast<int64_t>(sample_rate_));
  queued_ms_.store(queued_ms, std::memory_order_relaxed);
  return head;
}

void WinMetronomeOutput::CloseWasapi() {
  if (audio_client_ != nullptr) {
    if (started_) {
      audio_client_->Stop();
    }
    audio_client_->Reset();
  }
  started_ = false;
  buffer_frame_count_ = 0;
  frames_written_ = 0;
  last_head_ = 0;
  queued_ms_.store(0, std::memory_order_relaxed);
  SafeRelease(render_client_);
  SafeRelease(audio_client_);
  SafeRelease(device_);
  SafeRelease(enumerator_);
}

bool DecodeAudioFileMediaFoundation(const std::string& utf8_path,
                                    bool sound_clip,
                                    int* out_sample_rate,
                                    std::vector<uint8_t>* out_pcm16,
                                    std::string* out_error) {
  std::wstring wide_path = Utf16FromUtf8(utf8_path);
  if (wide_path.empty()) {
    *out_error = "Invalid UTF-8 audio file path";
    return false;
  }

  HRESULT com_hr = ::CoInitializeEx(nullptr, COINIT_MULTITHREADED);
  bool com_inited = SUCCEEDED(com_hr);
  bool mf_started = false;
  IMFSourceReader* reader = nullptr;
  IMFMediaType* partial_type = nullptr;
  IMFMediaType* actual_type = nullptr;

  auto cleanup = [&]() {
    SafeRelease(actual_type);
    SafeRelease(partial_type);
    SafeRelease(reader);
    if (mf_started) {
      ::MFShutdown();
    }
    if (com_inited) {
      ::CoUninitialize();
    }
  };

  HRESULT hr = ::MFStartup(MF_VERSION, MFSTARTUP_LITE);
  if (FAILED(hr)) {
    *out_error = FormatHResult("MFStartup failed", hr);
    cleanup();
    return false;
  }
  mf_started = true;

  hr = ::MFCreateSourceReaderFromURL(wide_path.c_str(), nullptr, &reader);
  if (FAILED(hr)) {
    *out_error = FormatHResult("MFCreateSourceReaderFromURL failed", hr);
    cleanup();
    return false;
  }

  reader->SetStreamSelection(static_cast<DWORD>(MF_SOURCE_READER_ALL_STREAMS),
                             FALSE);
  hr = reader->SetStreamSelection(
      static_cast<DWORD>(MF_SOURCE_READER_FIRST_AUDIO_STREAM), TRUE);
  if (FAILED(hr)) {
    *out_error = FormatHResult("No audio stream found", hr);
    cleanup();
    return false;
  }

  hr = ::MFCreateMediaType(&partial_type);
  if (FAILED(hr)) {
    *out_error = FormatHResult("MFCreateMediaType failed", hr);
    cleanup();
    return false;
  }
  partial_type->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Audio);
  partial_type->SetGUID(MF_MT_SUBTYPE, MFAudioFormat_PCM);
  partial_type->SetUINT32(MF_MT_AUDIO_NUM_CHANNELS, 1);
  partial_type->SetUINT32(MF_MT_AUDIO_BITS_PER_SAMPLE, 16);

  hr = reader->SetCurrentMediaType(
      static_cast<DWORD>(MF_SOURCE_READER_FIRST_AUDIO_STREAM), nullptr,
      partial_type);
  if (FAILED(hr)) {
    *out_error = FormatHResult("SetCurrentMediaType(PCM16 mono) failed", hr);
    cleanup();
    return false;
  }

  hr = reader->GetCurrentMediaType(
      static_cast<DWORD>(MF_SOURCE_READER_FIRST_AUDIO_STREAM), &actual_type);
  if (FAILED(hr)) {
    *out_error = FormatHResult("GetCurrentMediaType failed", hr);
    cleanup();
    return false;
  }

  UINT32 sample_rate = 44100;
  UINT32 channels = 1;
  actual_type->GetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, &sample_rate);
  actual_type->GetUINT32(MF_MT_AUDIO_NUM_CHANNELS, &channels);
  if (sample_rate == 0) sample_rate = 44100;
  if (channels == 0) channels = 1;

  out_pcm16->clear();
  const size_t clip_cutoff_bytes = static_cast<size_t>(sample_rate) * 5u * 2u;

  while (true) {
    DWORD flags = 0;
    IMFSample* sample = nullptr;
    hr = reader->ReadSample(
        static_cast<DWORD>(MF_SOURCE_READER_FIRST_AUDIO_STREAM), 0, nullptr,
        &flags, nullptr, &sample);
    if (FAILED(hr)) {
      SafeRelease(sample);
      *out_error = FormatHResult("IMFSourceReader::ReadSample failed", hr);
      cleanup();
      return false;
    }
    if ((flags & MF_SOURCE_READERF_CURRENTMEDIATYPECHANGED) != 0) {
      SafeRelease(actual_type);
      if (SUCCEEDED(reader->GetCurrentMediaType(
              static_cast<DWORD>(MF_SOURCE_READER_FIRST_AUDIO_STREAM),
              &actual_type))) {
        actual_type->GetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, &sample_rate);
        actual_type->GetUINT32(MF_MT_AUDIO_NUM_CHANNELS, &channels);
        if (channels == 0) channels = 1;
      }
    }
    if (sample != nullptr) {
      IMFMediaBuffer* buffer = nullptr;
      hr = sample->ConvertToContiguousBuffer(&buffer);
      if (SUCCEEDED(hr) && buffer != nullptr) {
        BYTE* raw = nullptr;
        DWORD current_len = 0;
        if (SUCCEEDED(buffer->Lock(&raw, nullptr, &current_len)) &&
            raw != nullptr && current_len > 0) {
          if (channels == 1) {
            if (out_pcm16->size() + current_len > kMaxDecodedPcmBytes) {
              buffer->Unlock();
              SafeRelease(buffer);
              SafeRelease(sample);
              *out_error = "Decoded PCM exceeds 128 MiB";
              cleanup();
              return false;
            }
            out_pcm16->insert(out_pcm16->end(), raw, raw + current_len);
          } else {
            const size_t frame_bytes = static_cast<size_t>(channels) * 2u;
            const size_t frames = static_cast<size_t>(current_len) / frame_bytes;
            if (out_pcm16->size() + frames * 2u > kMaxDecodedPcmBytes) {
              buffer->Unlock();
              SafeRelease(buffer);
              SafeRelease(sample);
              *out_error = "Decoded PCM exceeds 128 MiB";
              cleanup();
              return false;
            }
            const auto* src = reinterpret_cast<const int16_t*>(raw);
            for (size_t f = 0; f < frames; ++f) {
              int32_t sum = 0;
              for (UINT32 c = 0; c < channels; ++c) {
                sum += src[f * channels + c];
              }
              int32_t avg = sum / static_cast<int32_t>(channels);
              int16_t clamped = static_cast<int16_t>(
                  std::max<int32_t>(-32768, std::min<int32_t>(32767, avg)));
              uint8_t lo = static_cast<uint8_t>(clamped & 0xFF);
              uint8_t hi = static_cast<uint8_t>((clamped >> 8) & 0xFF);
              out_pcm16->push_back(lo);
              out_pcm16->push_back(hi);
            }
          }
          buffer->Unlock();
        }
        SafeRelease(buffer);
      }
      SafeRelease(sample);
    }

    if (sound_clip && out_pcm16->size() > clip_cutoff_bytes) {
      break;
    }
    if ((flags & MF_SOURCE_READERF_ENDOFSTREAM) != 0) {
      break;
    }
  }

  *out_sample_rate = static_cast<int>(sample_rate);
  cleanup();
  return true;
}

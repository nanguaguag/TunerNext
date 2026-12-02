# Tuner Flutter 重构迁移进度追踪 (Migration Status)

> **当前基线**: Kotlin `feature/advanced-pitch-algorithms` (`d570fa9`) -> Flutter `main` (`v1.0.0` / `tunerNext`)

> **分支说明（2026-12-02）**: Flutter 主开发分支为 `main`。原 `feature/rollback` 已重命名为 `main`，原探索 `main` 已归档为 `archive/deprecated-main`；不要创建同名旧分支。当前修复提交直接进入 `main`。
> **最新实测验证**: `dart format --output=none --set-exit-if-changed .` (0 变更) · `flutter analyze` (0 issues) · `flutter test -r compact` (**696/696** 通过) · `flutter build apk --release --split-per-abi` & `flutter build macos --debug` (成功) · GitHub CI & Release Bot (`.github/workflows/ci.yml`, `.github/workflows/release.yml`) 已就绪

---

## 1. 功能覆盖率概览 (截至 Task D 收官)

- **85 项基线功能清查结果**:
  - `VERIFIED`: **85 / 85** (100%) — 主调音环路、DSP 多引擎（含 pYIN HMM、`Harmonics`、`InharmonicityDetector`）、19 种律制 / EDO / Scala / 延展调音、自定义乐器与矢量图标、Gonville 五线谱、时域示波器 (`OscilloscopePlot`)、原生系统分享 (`ShareHelper`)、偏好设置、外设热插拔、采样率协商、静音看门狗、16 语种 ARB 与 `H/B` 地域记谱均已实装并验证。
  - `PARTIAL`: **0 / 85**
  - `DEFERRED`: **0 / 85**（[deferred_features_backlog.md](file:///Users/huzongyao/flutterProjects/tuner_flutter/docs/deferred_features_backlog.md) 全部 8 项已清零）

---

## 2. 分阶段重构里程碑实录

### 第一期：基础脚手架与核心后端 (Stage 1 – 8, 已归档基线)
- 完成 Flutter Clean Architecture 目录搭建、`dart:typed_data` 高性能 FFT / 自相关 / MPM / TWM / Classic DSP 管道、`AudioRingBuffer`、独立 `AudioProcessingIsolate`、乐理模型、五线谱与 M3 UI 骨架。

### 第二期：2026-11-28 ~ 2026-11-30 白盒审计与切片 A–F 修复
1. **Task B — 调用链核实与死代码清理**:
   - 删除未接入的孤立/屏蔽文件：`ring_buffer.dart`、`outlier_removing_smoother.dart`、`tuner_scaffold.dart`、`staff_clef.dart`、`ui/tuning/frequency_plot.dart`、`ui/tuning/correlation_plot.dart`。
   - 将 `SpectrumPlot` 与 `AutocorrelationPlot` 设为唯一实装绘图组件，消除每帧无用 `LineCoordinates` 分配。
2. **Slice A – E (历史修复已验证；原分支 `feature/rollback` 后改名为 `main`)**:
   - **Slice A/B**: 修复 `AppPreferences.save()` 串行队列、FFT 非原地覆盖、TWM 倍频惩罚、MPM 清晰度与 Jacbosen/Vocoder、频谱与自相关物理刻度。
   - **Slice C**: 修复横竖屏紧凑溢出、五线谱双音高显示、快捷栏弹窗与乐器切换同步。
   - **Slice D**: 补齐 4 种 Gonville SVG 谱号、升降调号按钮、真实调音引擎闭环与视口跟随逻辑。
   - **Slice E**: 分离 `rootNote`/`referenceNote`、移植 49 微分音修饰符及 `NoteNamesEDOGenerator`/`NoteNamesChainOfFifthsGenerator`、修复 `.scl`/`.st`/自定义乐器编辑器与持久化。
3. **Slice F1 — 空壳设置接线、主题与完整重置**:
   - `pitchHistoryNumFaultyValues` 经 `CentsPitchSmoother` -> `TunerDspPipeline` -> `AudioProcessingIsolate` 全链打通；新增 `twmInharmonicity` 滑块。
   - 接入 OLED Pure Black、系统动态取色 (`getSystemAccentColor`)、Android 锁屏显示 (`setDisplayOnLockScreen`) 与全量重置 (`resetAllSettings`)。
4. **Slice F2 — 离线分析 Isolate 化与解码加固**:
   - `OfflineAudioAnalyzer.analyze` 迁入 `Isolate.run` 并默认跳过全量每帧频谱保存；修复 `AudioAnalysisScreen` 双时钟竞争、`assets/` 路径劫持与律制/延展调音/自定义乐器全接线；`AudioFileLoader` 增加偏移切片、魔数检查与 100 MB 上限。
5. **Slice F3 — 平台音频韧性与看门狗**:
   - `MicrophoneAudioSource` 与 `AudioPipelineCoordinator` 实现采样率多级协商 (`[preferred, 48000, 44100, 22050]`)、Android `AudioDeviceCallback` 外设热插拔重连、`permission_handler` 永久拒绝引导设置、`pcm16BytesToFloat32` 去直流偏置选项与全零静音看门狗 (`HardwareMutedBanner`)。
6. **Slice F4 — 16 语种真本地化与 H/B 地域记谱**:
   - `NotePrintOptions` 支持 `languageCode` 在 `NotationType.standard` 下实现德/捷/匈/乌 `H/B`（及波兰 `H/H♭`、罗马尼亚 `do-re-mi-si`）。
   - 清零 UI（主/科学屏、设置页、离线分析页、切片 E 全编辑器与弹窗）硬编码字符串，15 份非英语 ARB 全部补齐 580 词条真翻译，`flutter gen-l10n` 零警告。
7. **Slice F5 — 文档实况同步 (`1b5ab4e`)**:
   - 核实并重写 `feature_matrix.md` 与 `migration_status.md`，经脚本确认 `lib/*.dart` 虚构路径为 **0**。

### 第三期：Task D — Deferred Backlog 全量补齐 (已完成并全部通过门禁)
1. **Task D1 (`3b57c60`) — `PitchAlgorithm.pyin` 完整概率 YIN + Viterbi HMM 解码**:
   - 实现 $O(N \log N)$ FFT YIN 差分 + CMNDF + Beta(2,18) 先验候选 + 连续帧流式 Viterbi 状态转移路径解码 (`lib/dsp/pitch/pyin_pitch_detector.dart`)，正式接入 `TunerDspPipeline` 调度路径 (`test/unit/pyin_pitch_detector_test.dart`)。
2. **Task D2–D3 (`8b9dfeb`) — `Harmonics` 追踪、`InharmonicityDetector` 自动拟合与频谱谐波叠加**:
   - 实现对数能量高斯插值峰追踪 (`lib/dsp/pitch/harmonics.dart`) 与加权最小二乘琴弦刚度系数 $B$ 估测器 (`lib/dsp/pitch/inharmonicity_detector.dart`)，复用 `PitchSignalQuality` Hann 复数频谱低开销输出实时 `harmonicFrequencies` 与 `estimatedInharmonicity` (`TunerDspPipeline` -> `AudioAnalysisResult` -> `TunerController` -> `SpectrumPlot` / `ScientificTunerScreen`，`test/unit/harmonics_and_inharmonicity_test.dart`)。
3. **Task D4 (`98b8a70`) — `OscilloscopePlot` 实时示波器与原生系统分享 (`ShareHelper`)**:
   - 实现带上升沿过零触发与自适应幅值缩放的 `OscilloscopePlot` (`lib/ui/plot/oscilloscope_plot.dart`) 并可在科学页与 `AutocorrelationPlot` 间平滑切换。
   - 新增 `ShareHelper` (`lib/core/share/share_helper.dart`) + Android `MainActivity.kt` `FileProvider` `Intent.ACTION_SEND` + 桌面端保存降级回退，接入 `.wav`、`.scl`、`.st` 与乐器 `.txt` 一键分享，16 语种 ARB 补齐对应词条 (`test/widget/oscilloscope_plot_test.dart`, `test/unit/share_helper_test.dart`)。

---

## 3. 已核实存在且接入主调用链的核心模块索引

| 分层 | 已验证核心文件 (100% 存在且在调用链内) |
| :--- | :--- |
| **Core & Data** | `lib/core/constants/acoustic_constants.dart`, `lib/core/share/share_helper.dart`, `lib/core/theme/tuner_theme.dart`, `lib/core/theme/tuner_colors.dart`, `lib/data/preferences/app_preferences.dart` |
| **Domain (乐理/律制/乐器)** | `lib/domain/models/musical_note.dart`, `lib/domain/models/note_print_options.dart`, `lib/domain/models/dsp_enums.dart`, `lib/domain/models/tuning_state.dart`, `lib/domain/models/tuning_target.dart`, `lib/domain/tuning/frequency_to_note_converter.dart`, `lib/domain/tuning/musical_scale_frequencies.dart`, `lib/domain/tuning/tuning_math.dart`, `lib/domain/temperaments/*.dart`, `lib/domain/scala/*.dart`, `lib/domain/stretch_tuning/*.dart`, `lib/domain/instruments/*.dart` |
| **DSP 引擎** | `lib/dsp/fft/fft.dart`, `lib/dsp/fft/frequency_spectrum.dart`, `lib/dsp/windowing/windowing.dart`, `lib/dsp/correlation/auto_correlation.dart`, `lib/dsp/correlation/correlation.dart`, `lib/dsp/pitch/pitch_detector_interface.dart`, `lib/dsp/pitch/classic_pitch_detector.dart`, `lib/dsp/pitch/mcleod_pitch_method.dart`, `lib/dsp/pitch/two_way_mismatch.dart`, `lib/dsp/pitch/pyin_pitch_detector.dart`, `lib/dsp/pitch/harmonics.dart`, `lib/dsp/pitch/inharmonicity_detector.dart`, `lib/dsp/pitch/accurate_spectrum_peak.dart`, `lib/dsp/pitch/polynomial_fit.dart`, `lib/dsp/filters/acoustic_weighting.dart`, `lib/dsp/filters/cents_pitch_smoother.dart`, `lib/dsp/filters/pitch_signal_quality.dart`, `lib/dsp/filters/pitch_temporal_filter.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/dsp/analysis/offline_audio_analyzer.dart` |
| **Audio 管道** | `lib/audio/audio_source_interface.dart`, `lib/audio/microphone_audio_source.dart`, `lib/audio/mock_audio_source.dart`, `lib/audio/audio_ring_buffer.dart`, `lib/audio/audio_messages.dart`, `lib/audio/audio_processing_isolate.dart`, `lib/audio/audio_pipeline_coordinator.dart`, `lib/audio/audio_file_loader.dart`, `lib/audio/wave_writer.dart`, `lib/audio/wav_export_helper.dart` |
| **State & L10N** | `lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/l10n/app_localizations.dart` |
| **UI 视图** | `lib/main.dart`, `lib/ui/screens/*.dart`, `lib/ui/dialogs/*.dart`, `lib/ui/instruments/*.dart`, `lib/ui/plot/*.dart`, `lib/ui/preferences/*.dart`, `lib/ui/staff/*.dart`, `lib/ui/stretchtuning/*.dart`, `lib/ui/temperaments/*.dart`, `lib/ui/tuning/*.dart`, `lib/ui/common/*.dart`, `lib/ui/widgets/tuning_indicator_banner.dart` |

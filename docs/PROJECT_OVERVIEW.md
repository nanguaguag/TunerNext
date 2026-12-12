# tunerNext (`tuner_flutter`) 项目全景与基础设施说明（AI 上下文基线）

> **用途说明**: 本文档是 `tunerNext`（仓库目录 `tuner_flutter`）的单一事实来源（Single Source of Truth）全景说明，旨在让开发者或 AI 助手在仅阅读本文档后，即可完整掌握本项目的定位、技术栈、架构分层、核心基础设施、原生通道、测试体系与 CI/CD 现状。所有路径与符号均以当前代码库实况为准。

---

## 1. 项目定位与上游溯源

- **项目名称**: `tunerNext`（包名 `tuner_flutter`，Android `applicationId` 与通道命名空间沿用 `de.moekadu.tuner` 系体系）
- **当前版本**: `1.0.1+2`（[pubspec.yaml](file:///Users/huzongyao/flutterProjects/tuner_flutter/pubspec.yaml)，Release Tag `v1.0.1`）
- **主开发分支**: `main`（历史探索分支已归档于 `archive/deprecated-main`）
- **开源协议**: GNU General Public License v3.0（[COPYING](file:///Users/huzongyao/flutterProjects/tuner_flutter/COPYING)）
- **上游与重构基线**:
  - 原始上游项目: [`thetwom/Tuner`](https://codeberg.org/thetwom/Tuner)（Android Kotlin 开源高精度调音器）
  - 重构参考基线: 基于 `daniel-freiermuth/Tuner` fork 版本（本地只读基线分支 `feature/advanced-pitch-algorithms`，commit `d570fa9`）进行渐进式跨平台重构。
- **目标平台**: Android、iOS、macOS、Windows、Linux（全平台 Flutter + Material Design 3）。

---

## 2. 技术栈与关键依赖

- **SDK 环境**: Flutter `3.44.6` (stable) / Dart `^3.12.2`
- **状态管理**: `flutter_riverpod ^3.4.3`
- **本地持久化**: `shared_preferences ^2.5.6`
- **音频采集与播放**: `record ^7.1.2`、`audioplayers ^6.8.1`、`permission_handler ^13.0.2`
- **文件与渲染**: `file_picker ^13.3.2`、`path_provider ^2.1.6`、`flutter_svg ^2.3.2`、`wakelock_plus ^1.8.2`、`equatable ^3.0.0`、`intl ^0.20.2`
- **关键依赖锁定 (`dependency_overrides`)**:
  - `android_file_picker: 2.1.3` 与 `record_android: 2.2.0`（规避 `2.2.2` / `2.3.0` 在 Android Release `:compileReleaseKotlin` 阶段的编译失败）。

---

## 3. 工程目录与 Clean Architecture 分层

```text
tuner_flutter/
├── lib/
│   ├── main.dart                     # 应用入口、ProviderScope、动态 M3 主题、平台文件打开桥接
│   ├── core/                         # 全局常量、主题、分享与外部文件导入桥接
│   ├── data/preferences/             # SharedPreferences 序列化与串行写队列
│   ├── domain/                       # 纯 Dart 乐理、律制、Scala、延展调音与乐器模型
│   ├── dsp/                          # 纯 Dart 高精度音频信号处理与多引擎音高检测
│   ├── audio/                        # 平台音频采集、Isolate 隔离、环形缓冲与文件解码/导出
│   ├── state/                        # Riverpod 状态定义与主控制器
│   ├── l10n/                         # 16 语种 ARB 词条与 flutter gen-l10n 生成代码
│   └── ui/                           # Material 3 页面、对话框、Canvas 实时绘图与五线谱
├── android/ | ios/ | macos/ | windows/ | linux/   # 五端原生工程与 Platform Channel 实现
├── assets/fonts/gonville.otf         # Simon Tatham Gonville 音乐矢量字体
├── test/                             # unit / widget / integration / regression（755 项测试）
├── .github/workflows/                # ci.yml（全端验证构建）与 release.yml（Tag 自动发布）
└── docs/                             # 架构、算法规格、功能矩阵与审计文档
```

---

## 4. 核心基础设施详解

### 4.1 实时音频采集与 Isolate 多线程管道 (`lib/audio/`)

为避免 DSP 运算阻塞 UI 线程，实时音频采用 **主线程采集 + 后台 Isolate 运算 + 环形缓冲** 架构：

1. **总协调器 ([audio_pipeline_coordinator.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart))**:
   - `AudioPipelineCoordinator` 串联 `AudioSource`、`AudioProcessingIsolate` 与 10 秒容量的 `AudioRingBuffer`（[audio_ring_buffer.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_ring_buffer.dart)）。
   - **静音看门狗与分析卡顿检测**: 连续全零采样超过阈值（默认 3 秒）触发 `isHardwareMuted` 硬件静音告警；超过 `analysisStallTimeout`（5 秒）无分析结果回传时记录告警状态。
   - **双流分发**: 同时向外部提供完整 `analysisStream` 与节流/UI 消费的 `uiAnalysisStream`，并实时维护 `WaveWriter`（[wave_writer.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/wave_writer.dart)）的最近 $N$ 秒 WAV 录制缓冲。
2. **音频输入源 ([microphone_audio_source.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/microphone_audio_source.dart), [mock_audio_source.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/mock_audio_source.dart))**:
   - **采样率多级协商**: 优先尝试目标采样率，依次回退 `[preferred, 48000, 44100, 22050]`。
   - **Android 外设热插拔**: 监听 `EventChannel('de.moekadu.tuner/audio_route')`，在耳机/USB 麦克风插拔切换时自动重连音频流。
   - **PCM 解码**: `pcm16BytesToFloat32` 支持去直流偏置（DC offset removal）与安全边界归一化。
   - **权限引导**: 集成 `PermissionService`（`permission_handler`），支持永久拒绝权限时的系统设置引导。
3. **后台运算隔离 ([audio_processing_isolate.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart), [audio_messages.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_messages.dart))**:
   - 通过双向 `SendPort`/`ReceivePort` 传递 `Float32List` PCM 帧、运行时配置更新（算法、窗函数、灵敏度、平滑阶数、TWM 谐波/非谐性参数等）与 `AudioAnalysisResult`。
   - 具备**背压丢帧统计 (`droppedSampleCount`)**，防止高负载下消息队列堆积导致延迟雪崩。

### 4.2 离线音频分析与多格式解码基础设施

- **多格式文件加载 ([audio_file_loader.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_file_loader.dart))**:
  - 针对非 WAV 压缩格式（M4A / AAC / MP3 / FLAC / OGG），优先通过 `MethodChannel('de.moekadu.tuner/platform')` 的 `decodeAudioFile` 调用原生解码器：
    - Android: `MediaExtractor` + `MediaCodec`（见 [MainActivity.kt](file:///Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt)）
    - iOS / macOS: `AVAssetReader`（见 [AppDelegate.swift](file:///Users/huzongyao/flutterProjects/tuner_flutter/ios/Runner/AppDelegate.swift) 与 [MainFlutterWindow.swift](file:///Users/huzongyao/flutterProjects/tuner_flutter/macos/Runner/MainFlutterWindow.swift)）
  - 若原生解码不可用或失败，自动回退至纯 Dart WAV/PCM 解析（含魔数检查、字节偏移切片与 100 MB 体积上限保护）。
- **离线批量分析 ([offline_audio_analyzer.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart))**:
  - 使用 `Isolate.run` 在后台一次性完成整段音频的逐帧音高提取、预算控制与取消机制，避免阻塞主线程与每帧频谱冗余内存占用。
- **WAV 导出 ([wav_export_helper.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/wav_export_helper.dart))**:
  - 将 `AudioRingBuffer` 中的最近录音编码为标准 RIFF/WAV 字节流，对接系统保存或原生分享。

### 4.3 DSP 音高检测与声学分析管线 (`lib/dsp/`)

核心入口为 [tuner_dsp_pipeline.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart) 中的 `TunerDspPipeline`，处理链路如下：

```text
Input PCM (Float32List)
  │
  ▼  [Finite Check / DC Removal / AC RMS Check] ──(静音)──> TunerPipelineResult.silence
  │
  ▼  [Windowing: Hann / Hamming / Rectangular] + [FFT (radix-2) & PowerSpectrum]
  │
  ▼  [Acoustic Weighting: Flat / A / C / Z] + [PitchSignalQuality]
  │
  ├─► ClassicPitchDetector (FFT 谱峰 + 自相关验证)
  ├─► McLeodPitchMethod (MPM NSDF + 清晰度阈值 + 峰值比例)
  ├─► TwoWayMismatch (TWM 谐波匹配 + 倍频惩罚 + Fletcher 非谐性系数 B)
  ├─► PyinPitchDetector (O(N log N) FFT YIN 差分 + CMNDF + Beta(2,18) 先验 + Viterbi HMM)
  └─► Hybrid (多引擎融合 + MPM 低音回退 + TWM 覆盖/混合 + 两帧 Phase Vocoder 亚 bin 细化)
  │
  ▼  [AccurateSpectrumPeak (Jacobsen 插值)] + [Harmonics 追踪] + [InharmonicityDetector 刚度拟合]
  │
  ▼  [PitchTemporalFilter (选择性中值滤波 + 八度跳变门限)] -> [CentsPitchSmoother]
  │
  ▼  TunerPipelineResult (rawFrequency, smoothedFrequency, harmonicFrequencies, estimatedInharmonicity, ...)
```

### 4.4 乐理、律制、Scala、延展调音与乐器领域模型 (`lib/domain/`)

所有领域逻辑为纯 Dart 实现，不依赖 Flutter UI：

- **音符与记谱 (`lib/domain/models/`)**:
  - [musical_note.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/models/musical_note.dart) 与 [note_print_options.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/models/note_print_options.dart)：支持升降号偏好（`preferFlat`）、`NotationType`（Standard / Solfege / Helmholtz 等）、科学/亥姆霍兹八度记法，以及依据 `languageCode` 自动适配德/捷/匈/乌 `H/B`、波兰 `H/H♭`、罗马尼亚 `do-re-mi-si` 等地域记谱。
  - [frequency_to_note_converter.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/tuning/frequency_to_note_converter.dart)：结合 `referenceFrequency`、`referenceNote`、`rootNote`、`Temperament` 与 `StretchTuning` 完成频率与音分偏差的双向高精度换算。
- **律制系统 (`lib/domain/temperaments/`)**:
  - 内置 19 种预定义律制（[predefined_temperament.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/temperaments/predefined_temperament.dart)）：12-EDO、Pythagorean、Pure / Quarter-Comma / Third-Comma Meantone、Werckmeister III–VI、Kirnberger I–III、Vallotti、Young I/II、Neidhardt 等，支持 `EqualTemperament`、`ChainOfFifthsTemperament`、`RationalTemperament` 与 `CustomTemperament`（含 49 种微分音修饰符及 EDO/五度链音名生成器）。
- **Scala 兼容 (`lib/domain/scala/`)**:
  - 完整支持 `.scl`（[scala_parser.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/scala_parser.dart) / [scala_serializer.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/scala_serializer.dart)）导入导出与 `.kbm` 键盘映射解析（[keyboard_mapping.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/keyboard_mapping.dart)）。
- **延展调音 (`lib/domain/stretch_tuning/`)**:
  - 支持多段频偏曲线插值（`StretchTuning`）、预置延展调音及 `.st` 文件导入导出（[stretch_tuning_io.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/stretch_tuning/stretch_tuning_io.dart)）。
- **乐器系统 (`lib/domain/instruments/`)**:
  - 内置吉他、贝斯、尤克里里、小提琴、中提琴、大提琴、低音提琴等预置乐器（[predefined_instruments.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/instruments/predefined_instruments.dart)），支持自定义乐器、7 种专属矢量图标（[instrument_icons.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/instruments/instrument_icons.dart)）、弦音自动目标识别（[target_note_auto_detection.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/instruments/target_note_auto_detection.dart)）及 `.txt` 批量导入导出（[instrument_io.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/instruments/instrument_io.dart)）。

### 4.5 状态管理与本地持久化 (`lib/state/`, `lib/data/`)

- **全局状态 ([tuner_state.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_state.dart), [tuner_controller.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart))**:
  - `TunerController`（Riverpod `Notifier`）统一管理实时音高、目标弦/音符、自定义乐器/律制/延展调音列表、音频管道生命周期与偏好同步。
- **持久化 ([app_preferences.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/data/preferences/app_preferences.dart))**:
  - 使用串行写入队列避免并发写丢失；覆盖全部 DSP 参数、UI 布局、主题（OLED Pure Black、系统动态取色 `getSystemAccentColor`）、锁屏常亮/显示与全量重置（`resetAllSettings`）。

### 4.6 UI、Canvas 高性能绘图与 Gonville 五线谱 (`lib/ui/`)

- **主页面**:
  - [instrument_tuner_screen.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/instrument_tuner_screen.dart)：乐器调音主屏（弦序滚轮、音高历史曲线、五线谱、调音指示条、快捷设置栏）。
  - [scientific_tuner_screen.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/scientific_tuner_screen.dart)：科学调音工作站（实时频谱 + 谐波/刚度标注、自相关图 / 时域示波器切换、音高历史、五线谱四面板自由配置）。
  - [audio_analysis_screen.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart)：离线音频导入、播放与静音冻结频谱/音高时间轴回放。
  - 其他页面：`InstrumentsScreen` / `InstrumentEditorScreen`、`TemperamentEditorScreen`、`StretchTuningOverviewScreen` / `StretchTuningEditorScreen`、`PreferencesScreen`、`NotationScreen`、`AboutScreen`。
- **Canvas 绘图 (`lib/ui/plot/`, `lib/ui/tuning/`)**:
  - `SpectrumPlot`、`AutocorrelationPlot`、`OscilloscopePlot`、`StaticPitchTimelinePlot`、`PitchHistory` 均基于 `CustomPainter` + `GestureBasedViewport`（支持双指缩放/平移、指数刻度与间距配置）。
- **Gonville 五线谱 (`lib/ui/staff/`)**:
  - [note_staff_painter.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart) 使用 `assets/fonts/gonville.otf` 精确渲染高音/低音/中音/次中音 4 种谱号、14 种调号（升降号对齐至 `+164.8/308` 基线）以及目标音符与实测音符的双重对比。

### 4.7 原生平台通道、分享与文件导入

| 通道名 | 类型 | 主要方法 / 事件 | 涉及端 |
| :--- | :--- | :--- | :--- |
| `de.moekadu.tuner/platform` | `MethodChannel` | `setDisplayOnLockScreen`、`getSystemAccentColor`、`getInitialOpenFile`、`shareFile`、`decodeAudioFile` | Android / iOS / macOS |
| `de.moekadu.tuner/opened_file` | `EventChannel` | 外部通过系统“打开方式 / 分享”传入 `.scl` / `.st` / 乐器 `.txt` 文件流 | Android |
| `de.moekadu.tuner/audio_route` | `EventChannel` | `AudioDeviceCallback` 音频外设热插拔事件 | Android |

- **跨平台分享 ([share_helper.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/core/share/share_helper.dart))**: 移动端调用原生 `shareFile`（Android 使用 `FileProvider` `Intent.ACTION_SEND`，iOS/macOS 使用系统分享面板），桌面端自动降级为 `FilePicker.saveFile` 本地保存。

### 4.8 国际化、主题与全平台图标

- **国际化 (`lib/l10n/`)**: 完整支持 **16 种语言**（`en`, `zh`, `de`, `ja`, `fr`, `es`, `it`, `pt`, `ru`, `pl`, `cs`, `hu`, `ro`, `sv`, `uk`, `vi`），通过 `flutter gen-l10n` 生成。
- **主题 ([tuner_theme.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/core/theme/tuner_theme.dart), [tuner_colors.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/core/theme/tuner_colors.dart))**: Material Design 3 浅色/深色/OLED 纯黑、动态取色及语义化调音状态色。
- **全平台应用图标**:
  - Android: `mipmap-anydpi-v26` 自适应双层图标（`background` + `foreground` + `monochrome`）及 `mdpi`–`xxxhdpi` 传统/圆形图标。
  - iOS: 不透明 8-bit sRGB `AppIcon.appiconset`（15 种尺寸）。
  - macOS: 符合 HIG 规范的 `824x824` 圆角矩形 + 投影 `AppIcon.appiconset`。
  - Windows: 7 层多分辨率 `windows/runner/resources/app_icon.ico`。

---

## 5. 测试门禁与 CI/CD 流水线

- **测试套件 (`test/`)**: 共 123 个测试文件（覆盖 `unit/`、`widget/`、`integration/`、`regression/`），当前 **755 项测试 100% 通过**。
- **三道本地质量门禁**:
  1. `dart format --output=none --set-exit-if-changed .`
  2. `flutter analyze`
  3. `flutter test`
- **GitHub Actions**:
  - [ci.yml](file:///Users/huzongyao/flutterProjects/tuner_flutter/.github/workflows/ci.yml): `verify`（格式 + 静态分析 + 测试）+ 五端构建检查（`build-android`, `build-ios`, `build-macos`, `build-windows`, `build-linux`）。
  - [release.yml](file:///Users/huzongyao/flutterProjects/tuner_flutter/.github/workflows/release.yml): 推送 `v*` Tag 自动触发 `verify`、`resolve-tag`、多端打包（Android APK/AAB、macOS、Windows、Linux）与 `publish-release`（读取 `docs/release-notes/<tag>.md`）。

---

## 6. 核心开发约束（摘自 [AGENTS.md](file:///Users/huzongyao/flutterProjects/tuner_flutter/AGENTS.md)）

1. **Code is Ground Truth**: 严禁仅凭旧文档假定功能状态，一切以实际调用链与测试证据为准。
2. **Progressive Single-Slice**: 每次只推进一个边界清晰、可独立验证的功能切片。
3. **Zero Contamination**: 严禁修改原 Kotlin 参考仓库。
4. **No Compromises**: 严禁通过放宽断言、删除测试或屏蔽静态分析来通过门禁。

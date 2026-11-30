# Tuner Flutter 全代码白盒审计报告

> **审计对象**: `/Users/huzongyao/flutterProjects/tuner_flutter`（分支 `feature/rollback`，HEAD `c10d361`）  
> **对照基线（严格只读）**: `/Users/huzongyao/flutterProjects/Tuner`（分支 `feature/advanced-pitch-algorithms`，HEAD `d570fa9`）  
> **审计范围**: `lib/` 全部 **117 个非生成 Dart 源文件（27,050 行）** 100% 逐行阅读 + 16 份 ARB 本地化文件 + Android/iOS/macOS 平台配置 + `docs/feature_matrix.md` / `docs/migration_status.md` 声称核验。

---

## 一、审计基线与总体结论

### 1.1 初始基线三道门禁现状（审计起点 `c10d361`）
- **`dart format --output=none --set-exit-if-changed .`**: 通过（234 文件，0 变更）
- **`flutter analyze`**: 通过（`No issues found!`）
- **`flutter test -r compact`**: 通过（**589/589** 全部通过）

### 1.2 核心定性结论
尽管静态检查与 589 项自动化测试全部绿灯，但全行白盒审计暴露出一个严重的系统性问题：**大量模块仅在单元测试层面孤立存在，未接入生产调用链，或以硬编码/占位符/降级兜底的方式绕过了真实逻辑**。

| 审计维度 | P0 致命 | P1 严重 | P2 中等 | P3 轻微 | 核心症状 |
|---|---:|---:|---:|---:|---|
| 虚假完成度 / 死代码 / 假国际化 | 7 | 4 | 2 | — | 17 文件不可达、29 个文档虚构路径、6 项空壳设置、14 语种大面积未译 |
| 底层 DSP 与音高检测引擎 | 5 | 6 | 4 | 3 | 滤波链反相造尖峰、低音 E1/B0 盲区、Hann 旁瓣污染 TWM、强制未计权 TWM 覆盖 MPM |
| 音频管道 / Isolate / 硬件 IO | 4 | 7 | 6 | 4 | 权限错误订阅前被丢弃、后台未释放原生麦克风、任意设置改动清空环形缓冲、每帧 8 次 FFT |
| 乐理 / 律制 / Scala / 延展调音 | 4 | 7 | 7 | 4 | 基准音非第 4 八度全音域错八度、缺 44 个微分音修饰符、`.scl` 音名错位 1 阶、无德语 `H/B` |
| 五线谱引擎 (`lib/ui/staff/`) | 2 | 5 | 6 | 4 | 异名同音重拼后符头画错线位、附加线并集乱画到两列、主页 `chromaticAsStaff` 完全未接 |
| 主屏 / 示波器 / 状态 / 设置 / 编辑器 | 8 | 14 | 13 | 6 | 科学模式目标音写死 A4、主屏容差写死 5¢、WAV 导出直接丢弃字节、律制/延展编辑丢失或不可达 |

---

## 二、“声称已完成，实际缺失/空壳/不可达”专项清单

### 2.1 从 `lib/main.dart` 出发 100% 不可达的 17 个死文件
- 琴弦自动检测与去重: `lib/domain/instruments/target_note_auto_detection.dart`, `lib/domain/instruments/sorted_and_distinct_instrument_strings.dart`
- Scala (`.scl`/`.kbm`) 与自定义律制: `lib/domain/scala/scala_parser.dart`, `lib/domain/scala/scala_serializer.dart`, `lib/domain/scala/scala_scale.dart`, `lib/domain/scala/scala_note_helper.dart`, `lib/domain/scala/keyboard_mapping.dart`, `lib/domain/temperaments/custom_temperament.dart`
- 律制编辑器 UI: `lib/ui/screens/temperament_editor_screen.dart`, `lib/ui/temperaments/number_of_notes_dialog.dart`, `lib/ui/temperaments/temperament_table_line.dart`
- Jacobsen / Phase Vocoder / 离群平滑器 / 频谱类: `lib/dsp/pitch/accurate_spectrum_peak.dart`, `lib/dsp/fft/frequency_spectrum.dart`, `lib/dsp/filters/outlier_removing_smoother.dart`
- 其他孤立文件: `lib/ui/common/tuner_scaffold.dart`, `lib/ui/staff/staff_clef.dart`, `lib/audio/ring_buffer.dart`
- 事实屏蔽文件: `lib/ui/tuning/frequency_plot.dart` (514行) 与 `lib/ui/tuning/correlation_plot.dart` (475行) 在实时科学模式下被 `SpectrumPlot`/`AutocorrelationPlot` 完全屏蔽。

### 2.2 声称 `VERIFIED` 但实际缺失或空壳的功能项
- **UI-07 时域示波器**: `lib/ui/plot/oscilloscope_plot.dart` 与对应测试根本不存在；科学页无时域波形图。
- **UI-12 / PLAT-03 WAV 导出与分享**: `lib/main.dart:380-392` 仅弹 SnackBar 后丢弃 `Uint8List`，`share_helper.dart` 不存在。
- **PREF-04 调式主音 Root Note**: `root_note_dialog.dart` 不存在；误将 `referenceNote` (A4) 当 `rootNote` 传递。
- **PREF-06 / DSP-08,09,12**: `hybridJacobsen` 回退 `classic`、`pyin` 回退 `mpm`、`pYIN` 与 `Inharmonicity` 均未实现。
- **PREF-07/11/14/17/20 等 6 项空壳设置**: `windowingFunction`, `pitchHistoryDuration`, `pitchHistoryNumFaultyValues`, `chromaticAsStaff`, `displayOnLockScreen` 无效；主屏 `toleranceInCents` 写死 5；Pure Black OLED 未接线。
- **I18N-01 / I18N-02**: 477 个词条中 `it/ja/pt/ru/vi` 各 325 条未译（英文原文），其余 9 语种 149–222 条未译；`NotationType.standard` 等同 `international`，缺德语/北欧 `H/B`。
- **AUDIO-05/06 & PLAT-02**: 无外设热插拔监听；`pcm16BytesToFloat32` 无去直流；无静音麦克风检测且 `permission_handler` 零使用。
- **文档虚构路径**: `docs/feature_matrix.md` 引用了 29 个不存在的 `.dart` 文件路径。

### 2.3 调用链核实表（2026-11-30 复核与处置决议）

> 基于 `92aa94c`（切片 A–E 完成后）对 `lib/` 与 `docs/feature_matrix.md` 逐项 `grep` 与调用链复核，明确每项当前真实状态及处置结论：

| 核实对象 | 初始审计结论 | 切片 A–E 后真实调用链核实 | 处置决策与结果 |
|---|---|---|---|
| `lib/domain/instruments/target_note_auto_detection.dart` | 不可达死文件 | 已接入 `TunerController._targetDetector` 与 `InstrumentTunerScreen._targetDetector` | **保留（已接入）** |
| `lib/domain/instruments/sorted_and_distinct_instrument_strings.dart` | 不可达死文件 | 由 `TargetNoteAutoDetection` 消费 | **保留（已接入）** |
| `lib/domain/scala/scala_parser.dart`, `scala_serializer.dart`, `scala_scale.dart`, `scala_note_helper.dart` | 不可达死文件 | 已接入 `TunerController`（导入/导出/持久化）与 `TemperamentDialog` / `TemperamentEditorScreen` | **保留（已接入）** |
| `lib/domain/scala/keyboard_mapping.dart` | 不可达死文件 | 由 `ScalaParser` / `ScalaSerializer` 接入调用链，覆盖 `.kbm` 解析与序列化单测 | **保留（领域已接入，`.kbm` 独立 UI 导入延后）** |
| `lib/domain/temperaments/custom_temperament.dart` | 不可达死文件 | 已接入 `TunerController`、`TemperamentDialog`、`TemperamentEditorScreen` | **保留（已接入）** |
| `lib/ui/screens/temperament_editor_screen.dart`, `number_of_notes_dialog.dart`, `temperament_table_line.dart` | 不可达死文件 | 已接入 `TemperamentDialog` 创建/编辑自定义律制 | **保留（已接入）** |
| `lib/dsp/pitch/accurate_spectrum_peak.dart`, `lib/dsp/fft/frequency_spectrum.dart` | 不可达死文件 | 已在切片 B 接入 `TunerDspPipeline._refineWithJacobsen`（`hybridJacobsen` 路径） | **保留（已接入）** |
| `lib/audio/ring_buffer.dart` | 不可达死文件 | 仅 1 行 `export 'audio_ring_buffer.dart';`，全仓零引用 | **已删除** |
| `lib/dsp/filters/outlier_removing_smoother.dart` | 不可达死文件 | 已被 `CentsPitchSmoother` 取代，全仓无生产引用 | **已删除**（含孤立单测） |
| `lib/ui/common/tuner_scaffold.dart` | 不可达死文件 | 主屏/科学屏各自实现定制 `Scaffold`，全仓无生产引用 | **已删除**（含孤立单测） |
| `lib/ui/staff/staff_clef.dart` | 不可达死文件 | 仅封装 `StaffPositions` 常量/方法，与 `staff_models.dart` 重复 | **已合并至 `staff_models.dart` 并删除原文件** |
| `lib/ui/tuning/frequency_plot.dart` (514行), `correlation_plot.dart` (475行) | 被屏蔽文件 | `AudioPipelineCoordinator` 恒定输出原始频谱/自相关缓冲，`SpectrumPlot`/`AutocorrelationPlot` 完全屏蔽二者的实时分支；`TunerController` 每帧仍浪费构建 `LineCoordinates` | **已删除（989 行）**；统一由 `SpectrumPlot`（补齐 `harmonicFrequencies`）与 `AutocorrelationPlot` 渲染，移除 `TunerController` 冗余转换 |
| `UI-07` 时域示波器 (`oscilloscope_plot.dart`) | 声称 VERIFIED 实缺失 | 切片 F 时仍未实现并登记延后；Task D4 已补齐并接入科学页 | **已实现（Task D4）** |
| `UI-12 / PLAT-03` 导出与分享 (`share_helper.dart`) | 声称 VERIFIED 实缺失 | WAV 落盘于切片 C 实现；原生系统分享于 Task D4 补齐 | **已实现（Slice C + Task D4）** |
| `PREF-04` 调式主音 (`root_note_dialog.dart`) | 声称 VERIFIED 实缺失 | 已于切片 E 实现 `lib/ui/dialogs/root_note_dialog.dart` 并接入设置/律制弹窗 | **已接入** |
| `PREF-06 / DSP-08,09,12` (`pYIN`, `Inharmonicity`) | 声称 VERIFIED 实缺失 | `hybridJacobsen`（切片 B）；`pYIN` HMM（Task D1）与 `InharmonicityDetector`（Task D2）均已补齐 | **已实现（Slice B + Task D1–D2）** |
| `PREF-07/11/14/17/20` 等空壳设置 | 6 项无效 | `windowingFunction`（DSP 已通）、`pitchHistoryDuration`/`toleranceInCents`（切片 C）、`stretchTuning`（切片 E）、`chromaticAsStaff`（切片 D）已接入；`pitchHistoryNumFaultyValues`/`displayOnLockScreen`/`twmInharmonicity` UI/Pure Black OLED/动态取色/完整重置仍未接线 | **纳入切片 F1 修复** |
| `I18N-01 / I18N-02` | 大面积未译/缺 H/B | 经脚本统计 477 词条中 `it/ja/pt/ru/vi` 与英文相同 404 条，其余 9 语种相同 206–293 条；`NotationType.standard` 仍无德/捷/匈/波 `H/B` | **纳入切片 F4 修复** |
| `AUDIO-05/06 & PLAT-02` | 缺热插拔/看门狗/权限 | `permission_handler` 零使用、无热插拔/采样率回退、无全静音看门狗、`pcm16BytesToFloat32` 无去直流选项 | **纳入切片 F3 修复** |
| `docs/feature_matrix.md` 虚构路径 | 引用 29 个不存在路径 | 经脚本扫描 58 个 `lib/*.dart` 引用中仍有 **23 个路径不存在** | **纳入切片 F5 重写剔除** |

---

## 三、分切片修复追踪清单 (Checklist)

> **修复原则**: 每次推进一个边界清晰的功能切片，修复并补充严格测试，三道门禁 100% 通过后勾选 `[x]` 并记录验证证据。

### 切片 A：音频采集生命周期、错误传播、环形缓冲与 Isolate 稳定性（已完成并通过全量门禁）
- [x] **[AUD-P0-1]** `MicrophoneAudioSource` 权限拒绝/硬件错误在 `AudioPipelineCoordinator` 订阅广播流前被丢弃、生产异常静默降级为假 440Hz `MockAudioSource`、错误未传至 State/UI —— 已在 `AudioPipelineCoordinator.start()` 提前挂接 `sampleStream`/`stateStream` 监听、移除生产假 Mock 回退并新增 `errorStream`/`lastError`，经 `TunerController.startAudioPipeline` 接入 `TunerAppState.audioError` 并在主屏/科学屏通过 `AudioErrorBanner` 展示及提供 `retryAudioPipeline` 重试 (`lib/audio/audio_pipeline_coordinator.dart`, `lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/ui/common/audio_error_banner.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/main.dart`)
- [x] **[AUD-P0-2]** `MicrophoneAudioSource.resume()` 预先将状态置为 `recording` 导致 `catch -> start()` 成为死代码，中断恢复后永久假死 —— 已修正为 `_driver.resume()` 成功后才切换 `recording`，失败先清理订阅并置回 `idle` 再调用 `start()` (`lib/audio/microphone_audio_source.dart`)
- [x] **[AUD-P0-3]** 退至后台仅调用 `record.pause()` 未释放 Android `AudioRecord` / iOS `AVAudioSession`（BUG-07 回归），且 macOS `inactive` 失焦即误暂停 —— `RecordPluginMicrophoneDriver.pause()` 已改为停止底层录音硬件释放独占与指示灯，桌面端（macOS/Windows/Linux）`AppLifecycleState.inactive` 不再暂停采集 (`lib/audio/microphone_audio_source.dart`)
- [x] **[AUD-P0-4]** `AudioProcessingIsolate.start()` 缺少 `onError`/`onExit`、并发启动防重入锁及启动期 `dispose()` 唤醒导致永久挂起 —— 已补齐 `_isStarting` 重入复用、`onError`/`onExit` 端口监听及 `dispose()` 安全完成 `_readyCompleter` (`lib/audio/audio_processing_isolate.dart`)
- [x] **[AUD-P1-1]** 任意非窗口偏好变更（如切换 `#/♭`、主题）均发送 `windowSize` 导致 Worker 清空环形缓冲并重建全部 FFT/相关/MPM/TWM 实例 —— Coordinator 改为增量对比仅传变更参数，Worker 仅在 `windowSize != currentWindowSize` 且合法 2 次幂时才重建缓冲与管线 (`lib/audio/audio_pipeline_coordinator.dart`, `lib/audio/audio_processing_isolate.dart`)
- [x] **[AUD-P1-4]** `AudioRingBuffer.clear()` 未重置快照有效样本计数，导致 `getLatestSnapshot()` 返回清除前旧音频 —— 已引入独立 `_validSnapshotSamples` 并在 `clear()` 归零 (`lib/audio/audio_ring_buffer.dart`)
- [x] **[AUD-P1-5]** `ConfigureDspMessage` 缺少异常捕获与幂等校验，异常输入直接杀死后台 Isolate —— 已包裹 `try/catch` 并将非法 `windowSize` 转为 `WorkerErrorMessage` 维持 Worker 存活 (`lib/audio/audio_processing_isolate.dart`)
- [x] **[AUD-P1-6]** 原生音频流 `onDone` 意外结束时 `AudioPipelineCoordinator` 未感知，维持假 `isRunning == true` —— Coordinator 已监听 `stateStream`，流意外退回 `idle` 时立即停机并报告 `MicrophoneUnavailableError` (`lib/audio/audio_pipeline_coordinator.dart`)
- [x] **[AUD-P2-1-part]** `waveWriterDuration <= 0` 时仍持续写入 10s WAV 环形缓冲 —— Coordinator 依据 `_waveWriterDuration > 0` 门控写入并在禁用时清空缓冲 (`lib/audio/audio_pipeline_coordinator.dart`)
- [x] **[AUD-P2-2]** `AudioProcessingIsolate._dispatchResult` 节流使用墙钟 `DateTime.now()` 且吞掉静音切换尾帧 —— 已改用单调 `Stopwatch` 且首帧及 `isSilence` 状态跳变直通放行 (`lib/audio/audio_processing_isolate.dart`)
- [x] **[AUD-P2-3]** `stride` 下限写死 `128` 破坏 `windowSize = 128/256/512` 重叠率 —— 已改为 `.clamp(1, preferences.windowSize)` (`lib/audio/audio_pipeline_coordinator.dart`)
- [x] **[AUD-P2-4]** `MicrophoneAudioSource.start()` 缺少并发防重入及 `await` 后 `_isDisposed` 复检（死后复活） —— 已补齐 `_isStarting` 防重入及全异步等待点 `_isDisposed` 复检 (`lib/audio/microphone_audio_source.dart`)
- [x] **[AUD-P3-1]** `AudioRingBuffer.write` / `writeInt16` 当 `toWrite > capacity` 时绕过 `allowOverwriteOnOverflow == false` 且 `peek()` 缺参数校验 —— 已调整溢出策略判断顺序并补齐 `windowSize`/`offset` 防御 (`lib/audio/audio_ring_buffer.dart`)

---

### 切片 B：底层 DSP 引擎与音高算法数学修复（已完成核心数学与管线修复，pYIN HMM / 自动非谐性估计已诚实延后）
- [x] **[DSP-P0-1]** `OctaveJumpGate`、`PitchMedianFilter` 与 `CentsPitchSmoother` 观测/滤波源不同步，将 2 帧瞬态八度毛刺反相放大为 3 帧假八度跳峰 —— `CentsPitchSmoother` 新增 `effectiveCents` 与门控连续观测分离，`TunerDspPipeline` 改为传入 `centsFromLast(freq, freq)` (`lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/dsp/filters/cents_pitch_smoother.dart`, `test/regression/slice_b_dsp_fixes_test.dart`)
- [x] **[DSP-P0-2]** 默认 `frameSize = 2048` 存在 43.07 Hz 低频硬盲区且 `_signalQuality.periodicity()` 误杀 TWM 识别出的贝斯 E1 (41.2 Hz)、五弦贝斯 B0 (30.9 Hz) 与钢琴 A0 (27.5 Hz) —— `McLeodPitchDetector` 修正 `acScale = r0 / sumSq` 的 McLeod 精确重叠递推并扩展至 `0.75 * N`，`PitchSignalQuality` 新增 `lowFrequencyPeriodicity` (`0.80 * N` / 门槛 `0.72` / 平坦度 `<= 0.25`)，`TunerDspPipeline` 为 TWM 增加亚瑞利极限（`< 2.5 * sr / N`）低音回补 (`lib/dsp/pitch/mcleod_pitch_method.dart`, `lib/dsp/filters/pitch_signal_quality.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`)
- [x] **[DSP-P0-3]** Hann 窗第一旁瓣 (`0.0267 > 0.02`) 穿透 `TwoWayMismatchDetector.extractPeaks` 阈值与 `1.5*df` 抑制半径，每个谐波额外分裂 2 个假峰 —— `extractPeaks` 新增 Hann/Hamming 第一旁瓣抑制（`dist < 5.8*df && amp <= 0.04*existing`，邻峰合并 `< 2.5*df`）并剔除 DC bin 0 (`lib/dsp/pitch/two_way_mismatch.dart`, `test/regression/slice_b_dsp_fixes_test.dart`)
- [x] **[DSP-P0-4]** `useSpectralRefinement = true` 在 `>=400 Hz` 强制用未计权 TWM 覆盖 MPM/Classic，且 `periodicity(2T) == 1.0` 允许 TWM 次八度错误反向篡改正确的 MPM 基频 —— 频谱精修传入激活 `_weighting`、区分高音区 (`>=400 Hz` 仅在主估计 `>=350 Hz` 或主周期弱且 TWM 置信度更高时覆盖)、200–400 Hz 平滑过渡、80–200 Hz 干扰稳频，彻底保护小提琴 G3 (196 Hz) 不被强 5 次谐波误跳 B4 (`lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `test/regression/slice_b_dsp_fixes_test.dart`, `test/regression/high_pitch_harmonics_test.dart`)
- [x] **[DSP-P0-5]** `PitchAlgorithm.hybridJacobsen` 与 `PitchAlgorithm.pyin` 为未实现空壳，`AccurateSpectrumPeakFrequency` 与 `FrequencySpectrum` 死代码 —— `hybridJacobsen` 已在 `TunerDspPipeline._refineWithJacobsen` 接入无窗矩形 DFT + `AccurateSpectrumPeakFrequency(useJacobsen: true)`（附弱基频/越界保护）；**诚实延后说明**: `PitchAlgorithm.pyin` Viterbi/HMM 解码与 `InharmonicityDetector` 自动非谐性估计仍在后续算法切片实现，当前 `pyin` 明确回退 MPM (`lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `test/regression/slice_b_dsp_fixes_test.dart`)
- [x] **[DSP-P1-1]** A/C 声学计权被 TWM 忽略、被未计权 `periodicity()` 推翻、且 `Correlation` 频域加权产生零填充振铃及 `-69 dB` 低音衰减 —— `TwoWayMismatchDetector.extractPeaks` 接入 `weighting`、`PitchSignalQuality` 新增 `weightedPeriodicity`（与非计权取 `max` 消除 50 Hz 交流声误杀 G3）、`Correlation` 缓存频域平方权重表 (`lib/dsp/pitch/two_way_mismatch.dart`, `lib/dsp/filters/pitch_signal_quality.dart`, `lib/dsp/correlation/correlation.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`)
- [x] **[DSP-P1-2]** `TwoWayMismatchDetector` 抛物线 `denom.abs()` 反向爬山、候选未计非谐性 `B`、`_supportsMissingFundamental` 误跳过 `n=1`、次谐波惩罚压制真基频、DC bin 0 污染 `maxAmp` —— 修复缺基频匹配首项、候选公式引入 `B`、互质谐波支撑豁免次谐波惩罚、拒绝非凹抛物线插值 (`denom > 1e-9`) 与直流去偏 (`lib/dsp/pitch/two_way_mismatch.dart`)
- [x] **[DSP-P1-3]** 默认 `sensitivity = 50` (`-45 dBFS` 过严门限) 与 `AcousticConstants` 漂移 —— 默认灵敏度提升至 `70`（兼顾弱拉弦响应与声学噪声门），同步默认偏好测试 (`lib/data/preferences/app_preferences.dart`, `test/unit/app_preferences_test.dart`, `test/unit/dsp_parameters_preferences_test.dart`)
- [x] **[DSP-P1-4]** `WindowingFunction` 用户设置未接入 DSP 管线与 Worker Isolate —— 已打通 `AudioPipelineCoordinator` -> `ConfigureDspMessage` -> `AudioProcessingIsolate` -> `TunerDspPipeline.setWindowingFunction` -> `TwoWayMismatchDetector(windowType:)` (`lib/audio/audio_messages.dart`, `lib/audio/audio_processing_isolate.dart`, `lib/audio/audio_pipeline_coordinator.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/main.dart`)
- [x] **[DSP-P1-5]** `McLeodPitchDetector` 未按正瓣重置 `crossedZero` 隔离 Key-Maximum、近似 NSDF 分母、独立调用 DC 偏置失灵 —— 已补齐独立去直流、逐正瓣最大峰值隔离与尺度无关 NSDF 能量递推 (`lib/dsp/pitch/mcleod_pitch_method.dart`)
- [x] **[DSP-P1-6 / P2-1..4 / P3]** `Correlation.computeSpectrum` 为 TWM/显示频谱跳过冗余 IFFT；实时 Isolate 与离线分析清零显示频谱/自相关 DC bin 0；`ClassicPitchDetector` 独立去直流与次谐波lag钳位；`TunerDspPipeline.setSmootherOrder` 原子替换；`FFT(1)` 抛 `ArgumentError`；`OfflineAudioAnalyzer.getFrameAt` 最近帧匹配与复用缓冲 (`lib/dsp/correlation/correlation.dart`, `lib/dsp/fft/fft.dart`, `lib/dsp/pitch/classic_pitch_detector.dart`, `lib/dsp/analysis/offline_audio_analyzer.dart`, `lib/audio/audio_processing_isolate.dart`, `lib/main.dart`；注：`OfflineAudioAnalyzer` Isolate 异步化留待切片 F)

---

### 切片 C：主屏、科学示波屏、WAV 真实导出与绘图组件接线纠偏（已完成并通过全量门禁；待扩展功能统一归档于 [deferred_features_backlog.md](deferred_features_backlog.md)）
- [x] **[UI-P0-1 / DOM-P0-4]** 将 `TargetNoteAutoDetection` 与 `SortedAndDistinctInstrumentStrings` 真正接入 `InstrumentTunerScreen` 自动定弦逻辑 —— `TunerController` 与 `InstrumentTunerScreen` 均已构建并缓存 `TargetNoteAutoDetection`（非半音模式按真实琴弦集合与迟滞区自动选弦，不再退化为纯十二平均律最近半音）(`lib/state/tuner_controller.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `test/regression/slice_c_ui_and_wiring_test.dart`)
- [x] **[UI-P0-2]** 修复科学模式 `targetNote`/`targetFrequency` 写死为 `referenceNote` (A4=440 Hz) 的问题 —— `TunerAppState` 新增真实追踪字段 `targetNote` / `targetFrequency` / `sampleRate` / `frameSeq`，`TunerController._onAudioAnalysisResult` 实时按当前乐器+音高推进动态目标音与目标频率并传递至 `ScientificTunerScreen` (`lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/main.dart`)
- [x] **[UI-P0-3]** 修复 `InstrumentTunerScreen` 与 `TuningIndicatorBanner` 容差写死 `5 ¢` 忽略 `preferences.toleranceInCents` —— 主屏、`TuningIndicatorBanner`（含 `_CentMeterBar` 中心绿区宽度）、`FrequencyToNoteConverter` 与 `PitchHistory` 已全链打通 `preferences.toleranceInCents` (`lib/main.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/widgets/tuning_indicator_banner.dart`)
- [x] **[UI-P0-4]** 消除 `didUpdateWidget` 无条件向 `PitchHistoryState` 重复灌入样本与同步 `setState`，消除 `TunerApp` 根部无 `.select()` 全树每帧重建 —— `TunerApp` 改为 `.select()` 仅订阅 `themeMode`/`language`；主屏与科学页通过 `frameSeq` 去重推送且主屏在 `didUpdateWidget` 消除同步 `setState` (`lib/main.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/scientific_tuner_screen.dart`)
- [x] **[UI-P0-5]** 实现真实 WAV 文件导出/保存/分享（不再丢弃 `Uint8List`），修复 `WaveWriter` 多声道 `fact` 块样本数 —— `WaveWriter.encodeWavBytes` 修正 `data.length ~/ numChannels` 与参数校验；新增 `WavExportHelper` 基于 `FilePicker.saveFile` 实现真实 WAV 落盘（区分保存/取消/空缓冲/异常反馈）；系统分享面板等扩展已登记至 [deferred_features_backlog.md](deferred_features_backlog.md) (`lib/audio/wave_writer.dart`, `lib/audio/wav_export_helper.dart`, `lib/main.dart`, `test/regression/slice_c_ui_and_wiring_test.dart`)
- [x] **[UI-P0-6]** 修复 `ScientificTunerScreen` 中 `SpectrumPlot`/`AutocorrelationPlot` 静态死坐标轴与手势缩放、`waveformStrokeWidth` 与非科学模式 `LineCoordinates` 浪费 —— `TunerController` 仅在 `scientificMode` 下生成 `LineCoordinates`；`SpectrumPlot`/`AutocorrelationPlot` 已绑定 `GestureBasedViewPort` 支持横轴缩放拖拽与动态网格刻度并接入 `waveformStrokeWidth`/`sampleRate`；可选独立时域示波器卡片已登记至 [deferred_features_backlog.md](deferred_features_backlog.md) (`lib/state/tuner_controller.dart`, `lib/ui/plot/spectrum_plot.dart`, `lib/ui/plot/autocorrelation_plot.dart`, `lib/ui/screens/scientific_tuner_screen.dart`)
- [x] **[UI-P1-2..3]** 缓存 `ScientificTunerScreen._cachedConverter` 防止每帧摧毁 `PitchHistory` 迟滞；接入 `pitchHistoryDuration` 计算真实环形历史容量 —— 主屏与科学页均接入 `PitchHistoryState.computePitchHistorySize(durationSeconds, sampleRate, windowSize, overlap)` 并在参数变化时动态 `resize` (`lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/scientific_tuner_screen.dart`)
- [x] **[UI-P1-6]** 修复 `PitchHistory` 裁剪溢出 (`clipRect` 前绘制)、macOS 触控板指数缩放爆炸、缩放后拖拽速度比例、`shouldRepaint` 漏检、微音程 EDO 跨度与断线阈值 —— 全项已修复并在 `31-EDO` 与触控板缩放回归用例验证 (`lib/ui/tuning/pitch_history.dart`, `test/regression/slice_c_ui_and_wiring_test.dart`)
- [x] **[UI-P1-7]** 修复 `InstrumentTunerScreen` 切乐器不重置 `_lockedStringKey`、半音模式可锁音与横屏分栏布局 —— 切乐器清零 `_isLocked`/`_lockedStringKey`，半音模式支持锁音，宽度 `>=600 && height >=420` 横屏启用左栏（横幅+弦列表）右栏（全高音高历史）自适应布局 (`lib/ui/screens/instrument_tuner_screen.dart`)
- [x] **[UI-P1-9 / P2-3]** 修复 `Strings` 弦粗细按列表下标而非音高、补 `ScrollCenterIcon`/`ScrollNextIcon` 琴弦前景层、修复窄屏 `.clamp()` 崩溃与 `GestureBasedViewPort` Y 限位及负 X 问题 —— `Strings` 改为按真实 `midiNumber` 计算弦径，补全 Kotlin 双层矢量琴弦箭头图标，修复 `_CentMeterBar` 窄屏 `.clamp()` 崩溃与 `GestureBasedViewPort` XY 双向安全限位 (`lib/ui/instruments/strings.dart`, `lib/ui/instruments/scroll_icons.dart`, `lib/ui/widgets/tuning_indicator_banner.dart`, `lib/ui/plot/gesture_based_viewport.dart`)

---

### 切片 D：五线谱引擎 (`lib/ui/staff/`) 专项修复（已完成并通过全量门禁）
- [x] **[STAFF-P0-1]** `NoteStaffPainter` 使用重拼后的 `spelledTarget.note`/`spelledCurrent.note` 计算 `staffPosition` —— 已将 `staffPosition` 输入由原始 `target`/`current` 改为重拼后的 `spelledTarget.note` / `spelledCurrent.note` (`lib/ui/staff/note_staff_painter.dart`, `test/regression/slice_d_staff_engine_test.dart`)
- [x] **[STAFF-P0-2]** 修复 `SvgPathParser` 在 `Z`/`z` 后遇数字陷入死循环 —— `Z`/`z` 后清空 `lastCommand` 并在循环底部兜底推进索引，杜绝死循环 (`lib/ui/staff/svg_path_parser.dart`, `test/regression/slice_d_staff_engine_test.dart`)
- [x] **[STAFF-P1-1]** `InstrumentTunerScreen` 接入 `chromaticAsStaff` 开关展示五线谱 —— 当开启 `chromaticAsStaff` 且处于半音模式时，主屏在竖屏/分栏横屏均挂载真实交互式 `NoteStaff` 并传通 `showStaffTargetNote`、`showStaffCurrentNote`、`preferFlat`、`NotePrintOptions` 与 `temperamentSize` (`lib/ui/screens/instrument_tuner_screen.dart`, `lib/main.dart`, `test/regression/slice_d_staff_engine_test.dart`)
- [x] **[STAFF-P1-2]** 分列独立绘制目标音与实测音附加线，消除跨列幽灵线 —— 移除并集跨列绘制，`targetLedgers` 与 `currentLedgers` 各自仅在所属音符列绘制 (`lib/ui/staff/note_staff_painter.dart`, `test/regression/slice_d_staff_engine_test.dart`)
- [x] **[STAFF-P1-3..5 / P2]** 接入 `preferFlat` 与 `NotePrintOptions`；补齐 `shouldRepaint`；持久化 `staffClef` 与 `keySignature`；分音处理 `octaveMark`、裁切防重叠、非 12 音隐藏调号、谱号按钮改用真实矢量图标、修复 `_switchEnharmonic` 跨 C/B 八度偏移并缓存谱号 `Path` —— 全项已修复；`AppPreferences` 与 `TunerController` 已持久化并同步 `staffClef`/`keySignature`；`NoteStaff` 谱号按钮与菜单均替换为实时绘制 Gonville 矢量 `_ClefVectorIcon`；`_switchEnharmonic` 按 `midiNumber` 对齐跨越 C/B 边界 (`lib/ui/staff/note_staff.dart`, `lib/ui/staff/note_staff_painter.dart`, `lib/ui/staff/staff_models.dart`, `lib/data/preferences/app_preferences.dart`, `lib/state/tuner_controller.dart`, `lib/ui/screens/scientific_tuner_screen.dart`)

---

### 切片 E：乐理、86 种律制、基准音、延展调音与编辑器全闭环（已完成并通过全量门禁）
- [x] **[DOM-P0-1]** 修复 `FrequencyToNoteConverter` 当 `referenceNote.octave != template.octave` 时的全音域八度与频率错位 —— 引入 `_referenceAdjustedOctave`、模板 `octaveSwitchIndex` 跨八度翻折及主/异名同音 `octaveOffset` 对齐；`A3=220Hz` 或异主音移调后 `C5`/`C4` 与全音域索引 100% 精确往返 (`lib/domain/tuning/frequency_to_note_converter.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart`)
- [x] **[PREF-P0-7]** 彻底分离 `rootNote` 与 `referenceNote`，新增 `RootNoteDialog` 与持久化 —— `AppPreferences`/`TunerAppState`/`TunerController` 新增并持久化 `rootNote`（不再误拿 `referenceNote` 当律制主音），新增 1:1 `RootNoteDialog`（含音程表与五度圈实时预览）并在设置页、`TemperamentDialog` 及 `main.dart` 全链打通 (`lib/data/preferences/app_preferences.dart`, `lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/ui/dialogs/root_note_dialog.dart`, `lib/ui/dialogs/temperament_dialog.dart`, `lib/ui/screens/preferences_screen.dart`, `lib/main.dart`)
- [x] **[DOM-P0-2]** 移植 `NoteNamesEDOGenerator`、`NoteNamesForChainOfFifths` 及完整微分音 `NoteModifier` —— 保持索引 0..4 向后兼容并扩充至 49 个微音程升降修饰符，补齐 `MusicalNote.octaveOffset`/`enharmonicOctaveOffset`、`NoteNamesEDOGenerator`（5–72 EDO 全音名唯一）与 `NoteNamesChainOfFifthsGenerator`（彻底解决 15 音扩展 1/4 音差中庸律 `D♯`/`E♭` 碰撞），同步升级 `NotePrintOptions` 与 `NoteStaffPainter` (`lib/domain/models/musical_note.dart`, `lib/domain/models/note_print_options.dart`, `lib/ui/staff/note_staff_painter.dart`, `lib/domain/temperaments/note_names_edo_generator.dart`, `lib/domain/temperaments/note_names_chain_of_fifths_generator.dart`, `lib/domain/temperaments/equal_temperament.dart`, `lib/domain/temperaments/chain_of_fifths_temperament.dart`, `lib/domain/temperaments/rational_temperament.dart`, `lib/domain/temperaments/predefined_temperament.dart`)
- [x] **[DOM-P0-3 / P1-3..4]** 修复 `CustomTemperament`/`ScalaScale` `.scl` 音名错位 1 阶、`ScalaNoteHelper` UTF-16 代理对截断与 `+1` 八度偏移、补齐 `ScalaParser` 空描述行与非法比率拦截，并将 `TemperamentEditorScreen` + `.scl` 导入导出持久化接入 `TemperamentDialog` 与 `TunerController` —— `ScalaScale.scaleDegreeNotes` 修复 0 阶归位、`ScalaNoteHelper` 按 token 长度切片修复 `𝄪`/`𝄫` 代理对并区分 `+1` 相对八度、`TemperamentEditorScreen` 保存自定音名且 `TemperamentDialog` + `TunerController` 完成创建/编辑/删除/`.scl` 导入导出与 `SharedPreferences` 持久化闭环 (`lib/domain/scala/scala_parser.dart`, `lib/domain/scala/scala_note_helper.dart`, `lib/domain/scala/scala_scale.dart`, `lib/domain/temperaments/custom_temperament.dart`, `lib/ui/screens/temperament_editor_screen.dart`, `lib/ui/temperaments/temperament_table_line.dart`, `lib/ui/dialogs/temperament_dialog.dart`, `lib/state/tuner_controller.dart`)
- [x] **[DOM-P1-7]** 暴露 `ChainOfFifthsTemperament.circleOfFifths` 数据并在 `TemperamentInfoDialog` 渲染真实五度圈表与音程比表 —— 修复 `circleOfFifths` 生成映射并通过链式比值数学一致性校验，在详情弹窗展示 12 五度音差公式表及带音名/音分/分数的全音阶音程表 (`lib/domain/temperaments/chain_of_fifths_temperament.dart`, `lib/domain/temperaments/fifth_modification.dart`, `lib/ui/dialogs/temperament_info_dialog.dart`)
- [x] **[UI-P1-1]** 修复 `ReferenceNoteDialog` 确认按钮误标为“解锁”、动态实时测频、八度 0–8 崩溃与等音丢失 —— 确认按钮改用 `l10n?.done`、支持 0–8 全八度下拉、`fromMidiNumber` 保留异名同音并接入 `preferFlat`/`NotePrintOptions` 及 `ValueListenable`/Riverpod `Consumer` 实时测频更新 (`lib/ui/dialogs/reference_note_dialog.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/preferences_screen.dart`, `lib/main.dart`)
- [x] **[PREF-P0-6 / ST-P0..P1]** 持久化 `currentStretchTuning` 与 `customStretchTunings`（含 `StretchTuningIO`），打通设置页延展调音入口，修复 `StretchTuningGraph` 无界缩放 `Infinity.round()` 崩溃与 10 万 `TextPainter` 冻屏，修复 `ModifyStretchTuningLineDialog` 的 `NaN`/`Infinity`/重复频率校验，补全删除激活曲线回退、`didUpdateWidget` 与 FAB 遮挡问题 (`lib/domain/stretch_tuning/stretch_tuning_io.dart`, `lib/domain/stretch_tuning/predefined_stretch_tunings.dart`, `lib/ui/stretchtuning/stretch_tuning_graph.dart`, `lib/ui/stretchtuning/modify_stretch_tuning_line_dialog.dart`, `lib/ui/stretchtuning/stretch_tuning_table.dart`, `lib/ui/screens/stretch_tuning_editor_screen.dart`, `lib/ui/screens/stretch_tuning_overview_screen.dart`, `lib/ui/screens/preferences_screen.dart`, `lib/state/tuner_controller.dart`)
- [x] **[INST-P1]** 修复 `InstrumentEditorScreen` 移动端溢出与升降号选弦高亮、`InstrumentIO` 的 `isChromatic` 与 Kotlin 导入 `enharmonicModifier` 兼容问题、以及 `InstrumentsScreen` `.txt`/自定义导入导出、`didUpdateWidget` 与 ID 精确选中高亮 (`lib/ui/instruments/instrument_editor_screen.dart`, `lib/domain/instruments/instrument_io.dart`, `lib/ui/instruments/instruments_screen.dart`)

---

### 切片 F：空壳设置清理、离线分析、平台完善与 16 语种真本地化
- [x] **[PREF-P0-5 / P1-4,6,8]** 接入 `windowingFunction`、`pitchHistoryDuration`、`pitchHistoryNumFaultyValues`、`displayOnLockScreen`、`twmInharmonicity` UI 滑块、Pure Black OLED 与动态取色、完整重置默认设置、以及实时频谱/自相关图响应 `waveformStrokeWidth` —— `CentsPitchSmoother` 与 `TunerDspPipeline` 接入 `numFaultyValues`（经 `ConfigureDspMessage`/`AudioProcessingIsolate`/`AudioPipelineCoordinator`/`OfflineAudioAnalyzer` 全链透传）；`PreferencesScreen` 补齐 `twmInharmonicity` 滑块；`AppearanceDialog` 与 `TunerTheme` 接入 `pureBlack` OLED 纯黑与 `useSystemColor` 动态取色（Android `MainActivity` MethodChannel `getSystemAccentColor`）；`TunerController` 接入 Android 锁屏显示 `setDisplayOnLockScreen` 与完整 `resetAllSettings`（含 `rootNote` 与自定义列表清理）(`lib/dsp/filters/cents_pitch_smoother.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/audio/audio_messages.dart`, `lib/audio/audio_processing_isolate.dart`, `lib/audio/audio_pipeline_coordinator.dart`, `lib/data/preferences/app_preferences.dart`, `lib/core/theme/tuner_theme.dart`, `lib/ui/preferences/preference_dialogs.dart`, `lib/ui/screens/preferences_screen.dart`, `lib/state/tuner_controller.dart`, `lib/main.dart`, `android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt`, `test/regression/slice_f1_shell_settings_test.dart`)
- [x] **[AUD-P1-3 / UI-P0-6]** 将 `OfflineAudioAnalyzer` 移入 `Isolate.run` 消除主线程阻塞与 1MB/s 内存浪费，修复 `AudioAnalysisScreen` 双时钟打架、`assets/` 路径劫持、固定 12-EDO 440Hz 与自定义乐器缺失，修复 `AudioFileLoader` 非 WAV 提示、字节偏移与文件体积上限 —— `OfflineAudioAnalyzer.analyze` 已迁入 `Isolate.run` 并支持 `includeSpectra: false` 免除每帧 FFT/自相关分配；`AudioAnalysisScreen` 修复 `AudioPlayer` 单时钟驱动、取消 `contains('assets/')` 劫持、打通当前律制/基准音/延展调音/容差/记谱法/自定义乐器与 `TargetNoteAutoDetection`；`AudioFileLoader` 修正 `loadFromAsset` 偏移切片、魔数检测与 100MB 上限 (`lib/dsp/analysis/offline_audio_analyzer.dart`, `lib/ui/screens/audio_analysis_screen.dart`, `lib/audio/audio_file_loader.dart`, `lib/main.dart`, `test/regression/slice_f2_offline_analysis_test.dart`)
- [x] **[AUD-P1-7]** 补齐外设热插拔检测与采样率协商/回退（或清晰降级处理） —— `MicrophoneAudioSource` 实现采样率协商回退链 (`[44100, 48000, 22050]`)、外设插拔无缝重连（Android `AudioDeviceCallback` EventChannel + `listInputDeviceIds` / `deviceChangeStream`）、`permission_handler` 永久拒绝检测与 `openAppSettings()` 引导入口、`pcm16BytesToFloat32` 去直流选项；`AudioPipelineCoordinator` 与主/科学屏接入协商采样率热更与全零静音看门狗 (`HardwareMutedBanner`) (`lib/audio/microphone_audio_source.dart`, `lib/audio/audio_pipeline_coordinator.dart`, `lib/ui/common/audio_error_banner.dart`, `lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/main.dart`, `android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt`, `test/regression/slice_f3_audio_platform_test.dart`)
- [x] **[I18N-P1 / P2]** 实现德语/捷克/匈牙利/波兰 `NotationType.standard` 地域 `H/B` 记谱；消除 UI 硬编码英文/中文（顶栏、离线分析页、编辑器、弹窗、设置副标题原始枚举键）；逐语种核对补齐 14 语种 ARB 真实翻译 —— `NotePrintOptions` 新增 `languageCode` 并在 `TunerAppState.notePrintOptions`/`PreferencesScreen` 全链透传，德/捷/匈/乌标准记谱映射 `B->H` 与 `B♭->B`（波兰 `B->H`/`B♭->H♭`，罗马尼亚 `do-re-mi-si`）；清理 `main.dart`、主/科学调音屏、离线分析页、设置页与全部切片 E 对话框/编辑器硬编码英文；15 份非英语 ARB 100% 补齐 580 词条真翻译且 `flutter gen-l10n` 零警告 (`lib/domain/models/note_print_options.dart`, `lib/state/tuner_state.dart`, `lib/main.dart`, `lib/ui/screens/preferences_screen.dart`, `lib/ui/preferences/preference_dialogs.dart`, `lib/ui/preferences/notation_screen.dart`, `lib/ui/screens/audio_analysis_screen.dart`, `lib/ui/dialogs/*.dart`, `lib/ui/instruments/*.dart`, `lib/ui/stretchtuning/*.dart`, `lib/ui/temperaments/*.dart`, `lib/l10n/app_*.arb`, `test/regression/slice_f4_i18n_hb_test.dart`)
- [x] **[DOC]** 根据最终代码实况更新 `docs/feature_matrix.md` 与 `docs/migration_status.md`，剔除全部虚构文件路径并保证文档与代码 100% 一致 —— 重写 [docs/feature_matrix.md](docs/feature_matrix.md) 与 [docs/migration_status.md](docs/migration_status.md) 为实况真相表（79 `VERIFIED` / 2 `PARTIAL` / 4 `DEFERRED`），经脚本扫描核实两者 `lib/*.dart` 虚构路径均已清零（0 缺失） (`docs/feature_matrix.md`, `docs/migration_status.md`)

---

### Task D：Backlog 延后功能全量补齐收官（已完成并通过全量门禁，692/692 全绿）
- [x] **[TASK-D1]** 实现 `PitchAlgorithm.pyin` 完整概率 YIN（FFT YIN + CMNDF + Beta(2,18) 先验候选 + 连续流式 Viterbi HMM）并接入 `TunerDspPipeline` (`lib/dsp/pitch/pyin_pitch_detector.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `test/unit/pyin_pitch_detector_test.dart`, commit `3b57c60`)
- [x] **[TASK-D2 & D3]** 实现 `Harmonics` 泛音峰追踪（对数能量高斯插值去偏）与 `InharmonicityDetector` Fletcher 刚度系数 $B$ 加权拟合，复用 `PitchSignalQuality` Hann 复数频谱经 `TunerDspPipeline` -> `AudioAnalysisResult` -> `TunerController` -> `SpectrumPlot`/`ScientificTunerScreen` 全链输出实时 `harmonicFrequencies` 与 `estimatedInharmonicity` (`lib/dsp/pitch/harmonics.dart`, `lib/dsp/pitch/inharmonicity_detector.dart`, `lib/dsp/filters/pitch_signal_quality.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/audio/audio_messages.dart`, `lib/state/tuner_state.dart`, `lib/state/tuner_controller.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/main.dart`, `test/unit/harmonics_and_inharmonicity_test.dart`, commit `8b9dfeb`)
- [x] **[TASK-D4]** 实现 `OscilloscopePlot` 实时时域示波器（上升沿过零触发、自适应缩放、$T_0$ 标记）与原生跨平台分享 `ShareHelper`（Android `FileProvider` `Intent.ACTION_SEND` + 桌面保存回退，16 语种 ARB 补齐并接入 `.wav`/`.scl`/`.st`/`.txt` 分享入口）(`lib/ui/plot/oscilloscope_plot.dart`, `lib/core/share/share_helper.dart`, `android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/file_paths.xml`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/ui/dialogs/temperament_dialog.dart`, `lib/ui/instruments/instruments_screen.dart`, `lib/ui/screens/stretch_tuning_overview_screen.dart`, `lib/main.dart`, `test/widget/oscilloscope_plot_test.dart`, `test/unit/share_helper_test.dart`, commit `98b8a70`)

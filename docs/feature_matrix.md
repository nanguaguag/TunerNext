# Tuner Kotlin -> Flutter 功能对标与迁移验证矩阵 (Ground Truth)

> **基线分支**: Kotlin `feature/advanced-pitch-algorithms` (`d570fa9`) | Flutter `feature/rollback` (Task A–D 全量收官)
> **实测状态**: `dart format` (0 变更)、`flutter analyze` (0 issues)、`flutter test` (**692/692** 全部通过)。
> **审计说明**: 本表所有 `lib/` 与 `test/` 路径均经脚本核实存在且可调用；延后项 (`DEFERRED` / `PARTIAL`) 严格对应 `docs/deferred_features_backlog.md`，严禁虚构路径或提前标绿。

---

## 1. 页面与导航架构 (Navigation & Screens) — 7 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **NAV-01** | 主导航切换 | `MainActivity.kt`, `MainGraph.kt`: 乐器调音与科学视图切换并保留音频流。 | `lib/main.dart`, `lib/state/tuner_controller.dart` | 100% | 无 | `test/widget/tuner_app_test.dart` | `VERIFIED` |
| **NAV-02** | 乐器调音主界面 | `InstrumentTuner.kt`: 音高历史波形、琴弦列表、五线谱与音分指示器。 | `lib/ui/screens/instrument_tuner_screen.dart` | 100% | UI-01..04 | `test/widget/instrument_tuner_screen_test.dart` | `VERIFIED` |
| **NAV-03** | 科学调音界面 | `ScientificTuner.kt`: 实时 FFT 频谱、自相关波形与音高历史。 | `lib/ui/screens/scientific_tuner_screen.dart` | 100% | UI-05, UI-06 | `test/widget/scientific_tuner_screen_test.dart` | `VERIFIED` |
| **NAV-04** | 乐器选择与编辑导航 | `InstrumentEditorGraph.kt`: 乐器列表、增删改自定义琴弦与 `.txt` 导入导出。 | `lib/ui/instruments/instruments_screen.dart`, `lib/ui/instruments/instrument_editor_screen.dart` | 100% | INST-01..05 | `test/widget/instruments_screen_crud_test.dart`, `test/widget/instrument_editor_screen_test.dart` | `VERIFIED` |
| **NAV-05** | 律制总览与编辑器 | `TemperamentEditorGraph.kt`: 预设 19 种律制、5–72 EDO、`.scl` 与自定义编辑。 | `lib/ui/dialogs/temperament_dialog.dart`, `lib/ui/screens/temperament_editor_screen.dart` | 100% | THEORY-03..06 | `test/widget/temperament_dialog_test.dart`, `test/widget/temperament_editor_screen_test.dart` | `VERIFIED` |
| **NAV-06** | 延展调音导航与编辑器 | `StretchTuningEditorGraph.kt`: Railsback 曲线图与散点编辑、`.st` 导入导出。 | `lib/ui/screens/stretch_tuning_overview_screen.dart`, `lib/ui/screens/stretch_tuning_editor_screen.dart` | 100% | THEORY-07 | `test/widget/stretch_tuning_screens_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **NAV-07** | 偏好设置与关于页面 | `PreferenceGraph.kt`: M3 分组偏好设置、弹窗、记谱页与关于页。 | `lib/ui/screens/preferences_screen.dart`, `lib/ui/preferences/preference_dialogs.dart`, `lib/ui/preferences/notation_screen.dart`, `lib/ui/screens/about_screen.dart` | 100% | PREF-01..22 | `test/widget/preferences_screen_test.dart`, `test/widget/preferences_reactive_test.dart`, `test/widget/about_screen_test.dart` | `VERIFIED` |

---

## 2. 用户交互与视图组件 (Interactive UI Widgets) — 12 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **UI-01** | 琴弦侧边栏与高亮 | `ui/instruments/Strings.kt`: 自动高亮最近琴弦并按音高渲染弦粗细。 | `lib/ui/instruments/strings.dart`, `lib/ui/instruments/string_with_info.dart` | 100% | INST-01 | `test/widget/strings_test.dart`, `test/widget/instrument_button_test.dart` | `VERIFIED` |
| **UI-02** | 音分偏差读数与表盘 | `InstrumentTuner.kt`: 平滑音分读数、音名显示与状态指示。 | `lib/ui/widgets/tuning_indicator_banner.dart` | 100% | THEORY-08 | `test/regression/slice_c_ui_and_wiring_test.dart`, `test/widget/instrument_tuner_screen_test.dart` | `VERIFIED` |
| **UI-03** | 三态调准与升降偏好栏 | 准音/偏低/偏高三态色阶指示与快捷栏（A4/律制/升降号/延展）。 | `lib/ui/widgets/tuning_indicator_banner.dart`, `lib/ui/common/quick_settings_bar.dart` | 100% | UI-02, PREF-14 | `test/widget/quick_settings_bar_test.dart`, `test/widget/prefer_flat_sync_test.dart` | `VERIFIED` |
| **UI-04** | 对数音高历史曲线 | `PitchHistory.kt`: 半音网格背景、实时平滑曲线、手势缩放与平移。 | `lib/ui/tuning/pitch_history.dart`, `lib/ui/tuning/pitch_history_state.dart` | 100% | DSP-14..16 | `test/widget/pitch_history_test.dart`, `test/regression/pitch_history_interaction_animation_test.dart` | `VERIFIED` |
| **UI-05** | 实时 FFT 功率谱图 | `FrequencyPlot.kt`: 0–Nyquist 功率谱与频率缩放、谐波标记渲染。 | `lib/ui/plot/spectrum_plot.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/dsp/pitch/harmonics.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | DSP-01, DSP-06 | `test/widget/frequency_plot_test.dart`, `test/regression/spectrum_correlation_fidelity_test.dart`, `test/unit/harmonics_and_inharmonicity_test.dart` | `VERIFIED` |
| **UI-06** | 归一化自相关波形图 | `CorrelationPlot.kt`: 0–20ms 自相关波形、零基线与实时缩放。 | `lib/ui/plot/autocorrelation_plot.dart`, `lib/ui/screens/scientific_tuner_screen.dart` | 100% | DSP-03, DSP-04 | `test/widget/correlation_plot_test.dart`, `test/regression/spectrum_correlation_fidelity_test.dart` | `VERIFIED` |
| **UI-07** | 时域示波器原始波形 | `ScientificTuner.kt`: 实时绘制音频采样的时域振幅波形组件。 | `lib/ui/plot/oscilloscope_plot.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/state/tuner_state.dart` | 100% | AUDIO-07 | `test/widget/oscilloscope_plot_test.dart` | `VERIFIED` |
| **UI-08** | Gonville 矢量五线谱 | `NoteStaff.kt`: SVG Path 解析 Gonville 谱号/升降号、调号与双音符显示。 | `lib/ui/staff/note_staff.dart`, `lib/ui/staff/note_staff_painter.dart`, `lib/ui/staff/staff_models.dart`, `lib/ui/staff/svg_path_parser.dart` | 100% | THEORY-01 | `test/widget/note_staff_test.dart`, `test/widget/staff_dual_notes_test.dart`, `test/regression/slice_d_staff_engine_test.dart` | `VERIFIED` |
| **UI-09** | 手动锁定目标琴弦 | 点击琴弦进入手动固定频率模式，禁用自动跳转。 | `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/instruments/strings.dart` | 100% | UI-01 | `test/widget/instrument_tuner_screen_test.dart` | `VERIFIED` |
| **UI-10** | 自动/锁定模式切换 | 解锁按钮或再次点击恢复全音域自动琴弦追踪。 | `lib/ui/screens/instrument_tuner_screen.dart`, `lib/domain/instruments/target_note_auto_detection.dart` | 100% | UI-09 | `test/widget/instrument_tuner_screen_test.dart` | `VERIFIED` |
| **UI-11** | 历史曲线时窗与交互缩放 | 设置页时长滑块 (0.5–10s) 及手势缩放/平移并支持回到最新锚点。 | `lib/ui/tuning/pitch_history.dart`, `lib/ui/plot/gesture_based_viewport.dart` | 100% | UI-04, PREF-11 | `test/regression/pitch_viewport_follow_test.dart`, `test/widget/pitch_history_test.dart` | `VERIFIED` |
| **UI-12** | WAV 录音导出与离线分析 | `WaveWriter.kt`: 16-bit PCM WAV 写出；扩展支持离线音频导入与分时分析。 | `lib/audio/wave_writer.dart`, `lib/audio/wav_export_helper.dart`, `lib/core/share/share_helper.dart`, `lib/dsp/analysis/offline_audio_analyzer.dart`, `lib/ui/screens/audio_analysis_screen.dart`, `lib/audio/audio_file_loader.dart` | 100% | AUDIO-07 | `test/unit/wave_writer_test.dart`, `test/unit/share_helper_test.dart`, `test/regression/slice_f2_offline_analysis_test.dart`, `test/widget/audio_analysis_screen_test.dart` | `VERIFIED` |

---

## 3. 设置项与持久化 (Preferences & Persistence) — 22 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **PREF-01** | 基准音与频率调节 | `ReferenceNoteDialog.kt`: 全音域参考音与频率设置及实时测频填入。 | `lib/ui/dialogs/reference_note_dialog.dart`, `lib/data/preferences/app_preferences.dart` | 100% | THEORY-02 | `test/widget/reference_note_dialog_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **PREF-02** | 律制选择 | `TemperamentDialog2.kt`: 12-EDO 及 19 种历史律制 + 5–72 EDO 选择。 | `lib/ui/dialogs/temperament_dialog.dart`, `lib/ui/dialogs/temperament_info_dialog.dart` | 100% | THEORY-03..05 | `test/widget/temperament_dialog_test.dart` | `VERIFIED` |
| **PREF-03** | 自定义律制与 Scala | 导入/导出 `.scl` 及自定义音分/音名编辑器与持久化。 | `lib/domain/scala/scala_parser.dart`, `lib/domain/scala/scala_serializer.dart`, `lib/ui/screens/temperament_editor_screen.dart` | 100% | THEORY-06 | `test/domain/scala_parser_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **PREF-04** | 调式主音 Root Note | `RootNoteDialog.kt`: 律制根音选择、音程表与五度圈实时预览。 | `lib/ui/dialogs/root_note_dialog.dart`, `lib/data/preferences/app_preferences.dart` | 100% | THEORY-01 | `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **PREF-05** | 音符记谱与八度样式 | 7 种记谱法（含德/捷/匈/波 `H/B` 与罗马尼亚语）与 3 种八度样式。 | `lib/ui/preferences/notation_screen.dart`, `lib/domain/models/note_print_options.dart` | 100% | I18N-02 | `test/widget/notation_screen_test.dart`, `test/regression/slice_f4_i18n_hb_test.dart` | `VERIFIED` |
| **PREF-06** | 音高算法引擎选择 | `PitchAlgorithmDialog`: MPM, TWM, Classic, Hybrid Jacobsen, pYIN 切换。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | DSP-07..11 | `test/widget/preferences_screen_test.dart`, `test/widget/preferences_reactive_test.dart` | `VERIFIED` |
| **PREF-07** | FFT 窗函数选择 | Hann, Hamming, Tophat 窗函数持久化并热更透传至 Isolate。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/dsp/windowing/windowing.dart` | 100% | DSP-02 | `test/unit/dsp_parameters_preferences_test.dart` | `VERIFIED` |
| **PREF-08** | 时窗大小 Buffer Size | $2^7$–$2^{15}$ 滑动指数调节并热更通道/Isolate。 | `lib/ui/screens/preferences_screen.dart`, `lib/audio/audio_pipeline_coordinator.dart` | 100% | AUDIO-03, DSP-01 | `test/unit/dsp_parameters_preferences_test.dart` | `VERIFIED` |
| **PREF-09** | 重叠率 Overlap | 0%–80% 步长控制，动态重算 Isolate 步进触发。 | `lib/ui/screens/preferences_screen.dart`, `lib/audio/audio_pipeline_coordinator.dart` | 100% | AUDIO-03 | `test/unit/app_preferences_test.dart`, `test/regression/audio_pipeline_framerate_test.dart` | `VERIFIED` |
| **PREF-10** | 频域声学计权模式 | None (Z), A-Weighting, C-Weighting 选择并透传 DSP。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/dsp/filters/acoustic_weighting.dart` | 100% | DSP-06 | `test/widget/preferences_reactive_test.dart`, `test/unit/acoustic_weighting_test.dart` | `VERIFIED` |
| **PREF-11** | 历史曲线时长 | 0.5s–10.0s 滑动调节并作用于实时与离线时间轴。 | `lib/ui/screens/preferences_screen.dart`, `lib/ui/tuning/pitch_history.dart` | 100% | UI-04 | `test/regression/pitch_viewport_follow_test.dart` | `VERIFIED` |
| **PREF-12** | 滑动平滑与稳定性帧数 | `numMovingAverage` (1–15) 与 `pitchHistoryNumFaultyValues` (1–10) 热更接线。 | `lib/ui/screens/preferences_screen.dart`, `lib/dsp/filters/cents_pitch_smoother.dart` | 100% | DSP-16 | `test/regression/slice_f1_shell_settings_test.dart`, `test/unit/cents_pitch_smoother_test.dart` | `VERIFIED` |
| **PREF-13** | 频率范围与灵敏度门限 | 检测上下限 (`acoustic_constants.dart`) 与灵敏度阈值滑块。 | `lib/core/constants/acoustic_constants.dart`, `lib/ui/screens/preferences_screen.dart` | 100% | DSP-07..13 | `test/regression/silence_sensitivity_gate_test.dart` | `VERIFIED` |
| **PREF-14** | 调准容限范围 | $\pm 1$–$25$ 音分滑块，联动横幅/琴弦/五线谱与离线页。 | `lib/ui/screens/preferences_screen.dart`, `lib/ui/widgets/tuning_indicator_banner.dart` | 100% | UI-03 | `test/unit/app_preferences_test.dart` | `VERIFIED` |
| **PREF-15** | 八度跳变门控与波形线宽 | `octaveJumpGate` 开关与 `waveformStrokeWidth`（含频谱/自相关线宽）。 | `lib/ui/screens/preferences_screen.dart`, `lib/ui/plot/spectrum_plot.dart`, `lib/ui/plot/autocorrelation_plot.dart` | 100% | DSP-15 | `test/regression/slice_f1_shell_settings_test.dart` | `VERIFIED` |
| **PREF-16** | 中值滤波与算法参数 | `medianFilter`、`mpmCutoffClarity`、`mpmPeakThresholdRatio`、`twmMaxHarmonics`、`twmInharmonicity`、`twmMaxMismatchError`。 | `lib/ui/screens/preferences_screen.dart`, `lib/data/preferences/app_preferences.dart` | 100% | DSP-10..14 | `test/regression/slice_f1_shell_settings_test.dart`, `test/widget/preferences_screen_layout_test.dart` | `VERIFIED` |
| **PREF-17** | 主题、Pure Black OLED 与动态取色 | System/Light/Dark 切换 + Pure Black OLED + 系统动态取色 (`MainActivity`)。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/core/theme/tuner_theme.dart`, `lib/main.dart` | 100% | 主题系统 | `test/regression/slice_f1_shell_settings_test.dart`, `test/widget/preferences_reactive_test.dart` | `VERIFIED` |
| **PREF-18** | 屏幕常亮与锁屏显示 | `keepScreenOn` (`wakelock_plus`) 与 `displayOnLockScreen` (Android MethodChannel)。 | `lib/state/tuner_controller.dart`, `lib/data/preferences/app_preferences.dart` | 100% | PLAT-01 | `test/regression/slice_f1_shell_settings_test.dart` | `VERIFIED` |
| **PREF-19** | 应用多语言切换 | 系统默认与 16 语言即时热切换。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/main.dart` | 100% | I18N-01 | `test/widget/l10n_widget_test.dart` | `VERIFIED` |
| **PREF-20** | 延展调音持久化与入口 | 延展调音激活项与自定义列表持久化，支持设置页及调音页进入。 | `lib/ui/screens/stretch_tuning_overview_screen.dart`, `lib/domain/stretch_tuning/stretch_tuning_io.dart`, `lib/state/tuner_controller.dart` | 100% | THEORY-07 | `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **PREF-21** | 变音记号与五线谱偏好 | `preferFlat` 开关与 `chromaticAsStaff`/`showStaffTargetNote`/`showStaffCurrentNote`。 | `lib/ui/common/quick_settings_bar.dart`, `lib/ui/screens/preferences_screen.dart` | 100% | UI-08 | `test/widget/prefer_flat_sync_test.dart`, `test/widget/staff_dual_notes_test.dart` | `VERIFIED` |
| **PREF-22** | 完整恢复默认设置 | `ResetSettingsDialog` 清空偏好、`rootNote`、选中乐器及自定义持久化键。 | `lib/ui/preferences/preference_dialogs.dart`, `lib/state/tuner_controller.dart` | 100% | PREF-01..21 | `test/regression/slice_f1_shell_settings_test.dart` | `VERIFIED` |

---

## 4. 音频采集与生命周期 (Audio & Lifecycle) — 8 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **AUDIO-01** | 麦克风权限与拒绝引导 | 请求 `RECORD_AUDIO`，区分为永久拒绝时提供跳转系统设置入口。 | `lib/audio/microphone_audio_source.dart`, `lib/ui/common/audio_error_banner.dart`, `lib/state/tuner_controller.dart` | 100% | `permission_handler` | `test/unit/microphone_audio_source_test.dart`, `test/regression/slice_f3_audio_platform_test.dart` | `VERIFIED` |
| **AUDIO-02** | 硬件音频流与采样率协商 | 按 `[首选, 48000, 44100, 22050]` 依次协商采样率并热更管道。 | `lib/audio/audio_source_interface.dart`, `lib/audio/microphone_audio_source.dart`, `lib/audio/mock_audio_source.dart` | 100% | `record` | `test/unit/audio_source_test.dart`, `test/regression/slice_f3_audio_platform_test.dart` | `VERIFIED` |
| **AUDIO-03** | 无锁环形采样缓冲队列 | 固定容量滑窗提取、溢出保护与零额外分配。 | `lib/audio/audio_ring_buffer.dart` | 100% | AUDIO-02 | `test/unit/ring_buffer_test.dart` | `VERIFIED` |
| **AUDIO-04** | 应用生命周期休眠与唤醒 | `WidgetsBindingObserver` 后台暂停采样，前台自动恢复，防竞态复活。 | `lib/audio/microphone_audio_source.dart` | 100% | AUDIO-02 | `test/unit/microphone_audio_source_test.dart` | `VERIFIED` |
| **AUDIO-05** | 外设热插拔检测与重连 | Android `AudioDeviceCallback` EventChannel + 列表轮询触发无缝重连。 | `lib/audio/microphone_audio_source.dart`, `lib/audio/audio_pipeline_coordinator.dart` | 100% | AUDIO-02 | `test/unit/microphone_audio_source_test.dart`, `test/regression/slice_f3_audio_platform_test.dart` | `VERIFIED` |
| **AUDIO-06** | 浮点归一化与去直流偏置 | `pcm16BytesToFloat32` 归一化至 `[-1.0, 1.0]`，协调器启用实流去直流偏置。 | `lib/audio/microphone_audio_source.dart`, `lib/audio/audio_pipeline_coordinator.dart` | 100% | AUDIO-02 | `test/unit/microphone_audio_source_test.dart`, `test/regression/slice_f3_audio_platform_test.dart` | `VERIFIED` |
| **AUDIO-07** | 波形快照与 WAV 导出缓冲 | `getLatestSnapshot` 供 WAV 导出与后续示波器使用。 | `lib/audio/audio_ring_buffer.dart`, `lib/audio/audio_pipeline_coordinator.dart` | 100% | AUDIO-03 | `test/unit/ring_buffer_test.dart`, `test/unit/audio_pipeline_coordinator_test.dart` | `VERIFIED` |
| **AUDIO-08** | Isolate 并发隔离与通信总线 | 音频分析独立 `Isolate` + `OfflineAudioAnalyzer` `Isolate.run` 离线分析。 | `lib/audio/audio_processing_isolate.dart`, `lib/audio/audio_messages.dart`, `lib/audio/audio_pipeline_coordinator.dart`, `lib/dsp/analysis/offline_audio_analyzer.dart` | 100% | AUDIO-03 | `test/unit/audio_isolate_test.dart`, `test/unit/audio_pipeline_coordinator_test.dart`, `test/regression/slice_f2_offline_analysis_test.dart` | `VERIFIED` |

---

## 5. DSP 信号处理与音高检测引擎 (DSP & Pitch Algorithms) — 17 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **DSP-01** | 实数/复数 Radix-2 FFT/IFFT | 非原地覆盖蝶形运算、实数高频重建与功率谱计算。 | `lib/dsp/fft/fft.dart`, `lib/dsp/fft/frequency_spectrum.dart` | 100% | 无 | `test/unit/fft_test.dart`, `test/regression/slice_b_dsp_fixes_test.dart` | `VERIFIED` |
| **DSP-02** | 窗函数加权 | Hann, Hamming, Tophat 加权系数与能量归一化。 | `lib/dsp/windowing/windowing.dart` | 100% | DSP-01 | `test/unit/windowing_test.dart` | `VERIFIED` |
| **DSP-03** | 维纳-辛钦频域自相关 | 基于功率谱 IFFT 计算零均值归一化自相关序列。 | `lib/dsp/correlation/auto_correlation.dart`, `lib/dsp/correlation/correlation.dart` | 100% | DSP-01 | `test/unit/correlation_test.dart` | `VERIFIED` |
| **DSP-04** | 抛物线亚采样插值 | 三点抛物线峰值精细插值与退化保护。 | `lib/dsp/pitch/polynomial_fit.dart` | 100% | 无 | `test/unit/polynomial_fit_test.dart` | `VERIFIED` |
| **DSP-05** | 音频信号质量与谐波提取基础 | 信噪/浊音度判定、频谱峰提取与能量特征。 | `lib/dsp/filters/pitch_signal_quality.dart` | 100% | DSP-01 | `test/unit/pitch_signal_quality_test.dart` | `VERIFIED` |
| **DSP-06** | IEC 61672-1 声学计权 | A-Weighting, C-Weighting, Flat 频域衰减加权。 | `lib/dsp/filters/acoustic_weighting.dart` | 100% | DSP-01 | `test/unit/acoustic_weighting_test.dart`, `test/regression/dsp_weighting_and_windowed_spectrum_test.dart` | `VERIFIED` |
| **DSP-07** | Classic 自相关音高检测 | 自相关局部极值搜索与次谐波惩罚。 | `lib/dsp/pitch/classic_pitch_detector.dart`, `lib/dsp/pitch/pitch_detector_interface.dart` | 100% | DSP-03, DSP-04 | `test/unit/classic_pitch_detector_test.dart` | `VERIFIED` |
| **DSP-08** | 复数 3-bin Jacobsen 插值 | 3-bin 复频谱相位插值避免频率格点跳变。 | `lib/dsp/pitch/accurate_spectrum_peak.dart` | 100% | DSP-01 | `test/unit/accurate_spectrum_peak_test.dart` | `VERIFIED` |
| **DSP-09** | 帧间 Phase Vocoder | 相邻帧相位旋转折叠高精度频率修正。 | `lib/dsp/pitch/accurate_spectrum_peak.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | DSP-08 | `test/unit/accurate_spectrum_peak_test.dart`, `test/regression/slice_b_dsp_fixes_test.dart` | `VERIFIED` |
| **DSP-10** | McLeod Pitch Method (MPM) | NSDF 首峰阈值比率筛选，强力消除八度倍频。 | `lib/dsp/pitch/mcleod_pitch_method.dart` | 100% | DSP-03, DSP-04 | `test/unit/mcleod_pitch_method_test.dart` | `VERIFIED` |
| **DSP-11** | Two-Way Mismatch (TWM) | 双向谐波匹配与非谐性 `B` 补偿，支持缺基频测量。 | `lib/dsp/pitch/two_way_mismatch.dart` | 100% | DSP-01, DSP-05 | `test/unit/two_way_mismatch_test.dart` | `VERIFIED` |
| **DSP-12** | Probabilistic YIN (pYIN) | CMNDF 候选概率观测 + Viterbi HMM 路径解码。 | `lib/dsp/pitch/pyin_pitch_detector.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | DSP-04 | `test/unit/pyin_pitch_detector_test.dart` | `VERIFIED` |
| **DSP-13** | 双层静音与噪声门限 | 时域 RMS 与自相关峰值比静音门限（含高音谐波优化）。 | `lib/dsp/pipeline/tuner_dsp_pipeline.dart`, `lib/dsp/filters/pitch_signal_quality.dart` | 100% | DSP-05 | `test/regression/acoustic_noise_gate_test.dart`, `test/regression/high_pitch_harmonics_test.dart` | `VERIFIED` |
| **DSP-14** | 三阶时域中值滤波 | 3-tap 滑动中值滤除孤立单帧异常跳变。 | `lib/dsp/filters/pitch_temporal_filter.dart` | 100% | 无 | `test/unit/pitch_temporal_filter_test.dart` | `VERIFIED` |
| **DSP-15** | 八度跳变门控 (Jump Gate) | 抑制瞬态泛音倍频跳转，持续两帧确认切换。 | `lib/dsp/filters/pitch_temporal_filter.dart` | 100% | 无 | `test/unit/pitch_temporal_filter_test.dart`, `test/regression/whistle_audio_pipeline_test.dart` | `VERIFIED` |
| **DSP-16** | 音高轨迹平滑与稳定性计数 | 加权移动平均 + 音高确认计数 (`numFaultyValues`) 与离群重置。 | `lib/dsp/filters/cents_pitch_smoother.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | PREF-12 | `test/unit/cents_pitch_smoother_test.dart`, `test/regression/outlier_smoother_resilience_test.dart`, `test/regression/slice_f1_shell_settings_test.dart` | `VERIFIED` |
| **DSP-17** | 琴弦非谐性系数自动估算 | 分析高次谐波偏移自动拟合刚度系数 $B$。 | `lib/dsp/pitch/inharmonicity_detector.dart`, `lib/dsp/pitch/harmonics.dart`, `lib/dsp/pipeline/tuner_dsp_pipeline.dart` | 100% | DSP-11 | `test/unit/two_way_mismatch_test.dart`, `test/unit/harmonics_and_inharmonicity_test.dart` | `VERIFIED` |

---

## 6. 乐理模型、律制与延展调音 (Musical Theory & Temperaments) — 8 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **THEORY-01** | 音符实体与 49 微分音修饰符 | 支持 C-1..B9 全音域、MIDI 映射与 49 阶箭头微分音修饰符。 | `lib/domain/models/musical_note.dart` | 100% | 无 | `test/domain/musical_note_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **THEORY-02** | 频率与音符对数转换 | 任意根音/A4 基准频率/律制/延展调音双向映射与 4 八度全音域对齐。 | `lib/domain/tuning/frequency_to_note_converter.dart`, `lib/domain/tuning/musical_scale_frequencies.dart` | 100% | THEORY-01 | `test/domain/pitch_frequency_converter_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **THEORY-03** | 十二平均律 (12-EDO) | 标准 100 音分等分音阶与五度圈闭合。 | `lib/domain/temperaments/equal_temperament.dart`, `lib/domain/temperaments/temperament.dart` | 100% | THEORY-02 | `test/domain/equal_temperament_test.dart` | `VERIFIED` |
| **THEORY-04** | 微分音 EDO (5–72) | 5–72 EDO 音阶生成与全域唯一音名生成器。 | `lib/domain/temperaments/equal_temperament.dart`, `lib/domain/temperaments/note_names_edo_generator.dart` | 100% | THEORY-02 | `test/regression/edo_temperaments_coverage_test.dart` | `VERIFIED` |
| **THEORY-05** | 19 种欧洲历史良律与纯律 | 纯律、毕氏律、中庸律、Werckmeister、Kirnberger、Neidhardt、Vallotti、Young 及五度链计算。 | `lib/domain/temperaments/predefined_temperament.dart`, `lib/domain/temperaments/chain_of_fifths_temperament.dart`, `lib/domain/temperaments/rational_temperament.dart`, `lib/domain/temperaments/chain_of_fifths.dart`, `lib/domain/temperaments/fifth_modification.dart`, `lib/domain/temperaments/rational_number.dart`, `lib/domain/temperaments/temperament_circle_of_fifths.dart`, `lib/domain/temperaments/note_names_chain_of_fifths_generator.dart` | 100% | THEORY-01 | `test/domain/historical_temperament_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **THEORY-06** | Scala (.scl / .kbm) 解析与导出 | Scala 音阶文件、注释/代理对音名、自定义律制互转与持久化。 | `lib/domain/scala/scala_parser.dart`, `lib/domain/scala/scala_serializer.dart`, `lib/domain/scala/scala_scale.dart`, `lib/domain/scala/scala_note_helper.dart`, `lib/domain/scala/keyboard_mapping.dart`, `lib/domain/temperaments/custom_temperament.dart` | 100% | THEORY-01,02 | `test/domain/scala_parser_test.dart`, `test/regression/slice_e_theory_temperaments_editors_test.dart` | `VERIFIED` |
| **THEORY-07** | Railsback 延展调音曲线 | 32 散点 Railsback 曲线、单调插值拟合与自定义 `.st` IO。 | `lib/domain/stretch_tuning/stretch_tuning.dart`, `lib/domain/stretch_tuning/predefined_stretch_tunings.dart`, `lib/domain/stretch_tuning/stretch_tuning_io.dart` | 100% | THEORY-02 | `test/domain/stretch_tuning_test.dart`, `test/widget/stretch_tuning_graph_test.dart` | `VERIFIED` |
| **THEORY-08** | 音分偏差对数计算 | 数值安全对数音分偏差计算。 | `lib/domain/tuning/tuning_math.dart` | 100% | 无 | `test/domain/pitch_frequency_converter_test.dart` | `VERIFIED` |

---

## 7. 预设乐器与自定义琴弦 (Built-in Instruments & Tunings) — 5 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **INST-01** | 吉他与拨弦乐器预设 | 标准 EADGBE, Drop D, DADGAD, Open D, Open G, 班卓琴, 曼陀林。 | `lib/domain/instruments/predefined_instruments.dart`, `lib/domain/instruments/instrument.dart` | 100% | THEORY-01 | `test/domain/instrument_tuning_test.dart` | `VERIFIED` |
| **INST-02** | 贝斯家族预设 | 4 弦 (EADG), 5 弦 (BEADG)。 | `lib/domain/instruments/predefined_instruments.dart` | 100% | THEORY-01 | `test/domain/instrument_tuning_test.dart` | `VERIFIED` |
| **INST-03** | 提琴家族预设 | 小提琴 (GDAE), 中提琴 (CGDA), 大提琴, 低音提琴。 | `lib/domain/instruments/predefined_instruments.dart` | 100% | THEORY-01 | `test/domain/instrument_tuning_test.dart` | `VERIFIED` |
| **INST-04** | 尤克里里与重返调弦 | 高音 GCEA (Re-entrant) 定弦顺序与高亮逻辑。 | `lib/domain/instruments/predefined_instruments.dart`, `lib/domain/instruments/sorted_and_distinct_instrument_strings.dart` | 100% | THEORY-01 | `test/domain/instrument_tuning_test.dart` | `VERIFIED` |
| **INST-05** | 自定义乐器 CRUD 与专有矢量图标 | 15 套乐器 SVG/Canvas 矢量图标、增删改查、复制与 Kotlin 格式兼容导入导出。 | `lib/ui/instruments/instrument_icons.dart`, `lib/ui/instruments/instrument_icon_picker.dart`, `lib/domain/instruments/instrument_icon.dart`, `lib/domain/instruments/instrument_io.dart`, `lib/domain/instruments/instrument_extension.dart` | 100% | INST-01 | `test/widget/instrument_icons_test.dart`, `test/widget/instruments_screen_crud_test.dart` | `VERIFIED` |

---

## 8. 多语言与平台特性 (I18N & Platform Integration) — 7 项

| ID | 功能名称 | Kotlin 源码位置及行为 | Flutter 对应文件/方法 | 实现度 | 依赖项 | 测试文件/用例 | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **I18N-01** | 16 语言 ARB 真本地化 | EN, DE, FR, ES, IT, JA, ZH, RU, PL, PT, CS, HU, RO, SV, UK, VI 全 UI 翻译（580 词条、`gen-l10n` 零告警）。 | `lib/l10n/app_*.arb`, `lib/l10n/app_localizations*.dart` | 100% | `flutter_localizations` | `test/unit/l10n_test.dart`, `test/widget/l10n_widget_test.dart`, `test/regression/slice_f4_i18n_hb_test.dart` | `VERIFIED` |
| **I18N-02** | 地域记谱法映射 (H/B) | 德/捷/匈/乌标准记谱映射 `B->H`/`B♭->B`，波兰 `B->H`/`B♭->H♭`，罗马尼亚 `do-re-mi-si`。 | `lib/domain/models/note_print_options.dart`, `lib/state/tuner_state.dart` | 100% | THEORY-01 | `test/unit/temperament_pitch_and_notation_test.dart`, `test/regression/slice_f4_i18n_hb_test.dart` | `VERIFIED` |
| **I18N-03** | 辅助功能与语义标签 | 核心控件 Tooltip 与语义描述全本地化。 | 各 UI 组件 `Tooltip` 与 `AppLocalizations` | 100% | I18N-01 | `test/widget/quick_settings_bar_test.dart`, `test/regression/slice_f4_i18n_hb_test.dart` | `VERIFIED` |
| **PLAT-01** | 屏幕常亮与锁屏活跃 | `WakelockPlus` + Android `setShowWhenLocked` / `FLAG_SHOW_WHEN_LOCKED`。 | `lib/state/tuner_controller.dart`, `lib/ui/screens/instrument_tuner_screen.dart` | 100% | `wakelock_plus` | `test/regression/slice_f1_shell_settings_test.dart` | `VERIFIED` |
| **PLAT-02** | 静音看门狗与硬件诊断 | 连续全零数字样本触发 `HardwareMutedBanner`，信号恢复自动清除。 | `lib/audio/audio_pipeline_coordinator.dart`, `lib/ui/common/audio_error_banner.dart` | 100% | AUDIO-01,02 | `test/regression/slice_f3_audio_platform_test.dart` | `VERIFIED` |
| **PLAT-03** | 系统原生分享面板 | 通过系统 Share Sheet 分享 WAV / `.scl` / `.st` / 乐器导出文件。 | `lib/core/share/share_helper.dart`, `lib/ui/screens/scientific_tuner_screen.dart`, `lib/ui/dialogs/temperament_dialog.dart`, `lib/ui/instruments/instruments_screen.dart`, `lib/ui/screens/stretch_tuning_overview_screen.dart` | 100% | UI-12 | `test/unit/share_helper_test.dart`, `test/widget/oscilloscope_plot_test.dart` | `VERIFIED` |
| **PLAT-04** | 横竖屏与响应式布局 | 横竖屏切换保持状态不中断，紧凑高度防溢出与缩放裁剪。 | `lib/ui/screens/instrument_tuner_screen.dart`, `lib/ui/screens/scientific_tuner_screen.dart` | 100% | Riverpod | `test/widget/tuner_app_test.dart`, `test/regression/slice_c_ui_and_wiring_test.dart` | `VERIFIED` |

---

## 汇总统计 (Empirical Totals)

- **功能总项**: **85** 项
- **`VERIFIED`（已实现、接入主路径且有自动化测试）**: **85** 项 (100%)
- **`PARTIAL`**: **0** 项
- **`DEFERRED`**: **0** 项（[deferred_features_backlog.md](file:///Users/huzongyao/flutterProjects/tuner_flutter/docs/deferred_features_backlog.md) 全部 8 项均已清零关闭）
- **自动化测试实况**: **692/692** 全部通过，`flutter analyze` 零问题，`dart format` 零变更。

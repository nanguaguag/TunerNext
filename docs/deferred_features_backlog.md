# Tuner Flutter 待实现与增强功能清单 (Deferred Features Backlog — 已清零关闭)

> **状态更新 (2026-11-30)**: 随着 Slices A–F 全量修复完成及 Task D (D1–D4) 收官，本清单全部 **8/8 项**已完整实现、接入主调用链并通过三道门禁（**692/692** 全量测试通过、`flutter analyze` 零问题、`dart format` 零变更）。

---

## 一、底层 DSP 与高级音高算法

1. **`PitchAlgorithm.pyin` — 完整概率 YIN 与 Viterbi HMM 解码** — **[DONE (`3b57c60`)]**
   - 实现文件：[pyin_pitch_detector.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/pyin_pitch_detector.dart)、[tuner_dsp_pipeline.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart)。
   - 验证测试：[pyin_pitch_detector_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/unit/pyin_pitch_detector_test.dart)（FFT YIN 对标 $O(N^2)$ 参考精度 `1e-3`、CMNDF/Beta 先验候选、连续流式 Viterbi 抗倍频跳转、噪声拒绝）。

2. **`InharmonicityDetector` — 钢琴与粗弦非谐性系数 $B$ 自动估测器** — **[DONE (`8b9dfeb`)]**
   - 实现文件：[inharmonicity_detector.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/inharmonicity_detector.dart)、[tuner_dsp_pipeline.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart)。
   - 验证测试：[harmonics_and_inharmonicity_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/unit/harmonics_and_inharmonicity_test.dart)（1:1 Kotlin `computeInharmonicity` 与加权线性回归精准反推 $B = 4 \times 10^{-4}$ / $5 \times 10^{-4}$）。

3. **`Harmonics` — 实时谐波峰追踪并驱动频谱泛音标注** — **[DONE (`8b9dfeb`)]**
   - 实现文件：[harmonics.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/harmonics.dart)、[pitch_signal_quality.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/filters/pitch_signal_quality.dart)、[audio_messages.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_messages.dart)、[tuner_controller.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart)、[spectrum_plot.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/plot/spectrum_plot.dart)。
   - 验证测试：[harmonics_and_inharmonicity_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/unit/harmonics_and_inharmonicity_test.dart)。

---

## 二、音频硬件驱动与平台增强

4. **音频外设热插拔监听与采样率自适应协商 (`AUDIO-05` / `AUD-P1-7`)** — **[DONE (`8b81b4a`, Slice F3)]**
   - 实现文件：[microphone_audio_source.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/microphone_audio_source.dart)、[audio_pipeline_coordinator.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart)、[MainActivity.kt](file:///Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt)。
   - 验证测试：[slice_f3_audio_platform_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f3_audio_platform_test.dart)。

5. **全静音麦克风看门狗与显式系统权限引导 (`PLAT-02`)** — **[DONE (`8b81b4a`, Slice F3)]**
   - 实现文件：[audio_pipeline_coordinator.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart)、[audio_error_banner.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/common/audio_error_banner.dart) (`HardwareMutedBanner`)。
   - 验证测试：[slice_f3_audio_platform_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f3_audio_platform_test.dart)。

6. **`OfflineAudioAnalyzer` 后台 Isolate 异步化 (`AUD-P1-3`)** — **[DONE (`940ddd0`, Slice F2)]**
   - 实现文件：[offline_audio_analyzer.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart)、[audio_analysis_screen.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart)。
   - 验证测试：[slice_f2_offline_analysis_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f2_offline_analysis_test.dart)。

---

## 三、科学示波可视化与系统分享

7. **独立时域示波器卡片 (`UI-07` — `oscilloscope_plot.dart`)** — **[DONE (`98b8a70`, Task D4)]**
   - 实现文件：[oscilloscope_plot.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/plot/oscilloscope_plot.dart)、[scientific_tuner_screen.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/scientific_tuner_screen.dart)、[main.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart)。
   - 验证测试：[oscilloscope_plot_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/widget/oscilloscope_plot_test.dart)。

8. **系统原生分享面板接入 (`PLAT-03` — `ShareHelper`)** — **[DONE (`98b8a70`, Task D4)]**
   - 实现文件：[share_helper.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/lib/core/share/share_helper.dart)、[MainActivity.kt](file:///Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt) (`FileProvider` + `Intent.ACTION_SEND`)、[AndroidManifest.xml](file:///Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/AndroidManifest.xml)、[file_paths.xml](file:///Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/res/xml/file_paths.xml)，接入 `.wav`/`.scl`/`.st`/`.txt` 导出旁分享入口。
   - 验证测试：[share_helper_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/unit/share_helper_test.dart)、[oscilloscope_plot_test.dart](file:///Users/huzongyao/flutterProjects/tuner_flutter/test/widget/oscilloscope_plot_test.dart)。

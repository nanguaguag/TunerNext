# Tuner Flutter 待实现与增强功能清单 (Deferred Features Backlog)

> **定位**: 记录白盒审计及分切片重构过程中识别出的**尚待实现或故意延后的独立功能特性**，待 Slices A–F 全量既有缺陷清零、代码结构整洁稳定后统一设计并高质量补全。

---

## 一、底层 DSP 与高级音高算法

1. **`PitchAlgorithm.pyin` — 完整概率 YIN 与 Viterbi HMM 解码**
   - **现状**: `TunerDspPipeline` 当前明确回退至 `McLeodPitchDetector`（已在 `docs/whitebox_audit_report_2026-11-28.md` 诚实标注）。
   - **目标实现**: 实现 CMNDF（累计均值归一化差分函数）+ Beta 先验概率分布候选生成 + 状态转移矩阵与 Viterbi / HMM 全局最优路径解码，显著提升揉弦、颤音与弱泛音长音的连续性。

2. **`InharmonicityDetector` — 钢琴与粗弦非谐性系数 $B$ 自动估测器**
   - **现状**: `TwoWayMismatchDetector` 的候选公式 $f_n = n f_0 \sqrt{1 + B n^2}$ 与 `AppPreferences.twmInharmonicity` 参数在数学上已修正就绪（UI 滑块将在 Slice F 接入），但缺少从实测泛音偏移自动反推 $B$ 的在线估测模块。
   - **目标实现**: 利用 TWM 匹配泛音序列通过加权线性回归自动拟合非谐性系数 $B$，并在检测到大琴弦拉伸响应时主动辅助大钢琴/巴松管低音定音。

3. **`Harmonics` — 实时谐波峰追踪并驱动频谱泛音标注**
   - **现状**: `TunerAppState.harmonicFrequencies` 已在状态与 `FrequencyPlot` 接口中预留，但 `AudioProcessingIsolate` 与 `TunerController` 尚未向该字段填充实时谐波坐标。
   - **目标实现**: 在 Worker Isolate 低开销地输出已匹配的前 $K$ 阶有效谐波频率列表并在科学频谱图中叠加交互式标注。

---

## 二、音频硬件驱动与平台增强

4. **音频外设热插拔监听与采样率自适应协商 (`AUDIO-05` / `AUD-P1-7`)**
   - **现状**: 蓝牙耳机/USB 声卡/有线耳麦插拔切换时，尚无统一的路由变更重协商机制，也缺少非 44.1 kHz 设备自动回退协商链（`[48000, 44100, 22050]`）。
   - **目标实现**: 接入平台音频路由事件监听并在设备切换时平滑重建 `AudioRecorder` 与自适应更新采样率。

5. **全静音麦克风看门狗与显式系统权限引导 (`PLAT-02`)**
   - **现状**: 已通过 Slice A 捕获录音开启失败与流中断错误并在 UI 展示重连横幅，但“麦克风权限已授但硬件静音开关打开 / 连续全零帧”尚无超时告警；`pubspec.yaml` 中 `permission_handler` 仍未介入主动引导跳转系统设置页。
   - **目标实现**: 增加连续零样本看门狗提示，并在永久拒绝权限时调起 `openAppSettings()`。

6. **`OfflineAudioAnalyzer` 后台 Isolate 异步化 (`AUD-P1-3`)**
   - **现状**: 切片 B 已修正 `getFrameAt` 最近帧匹配与复用缓冲分配；整文件批量 FFT 仍将在切片 F 中迁入 `Isolate.run` 以免长音频解析短暂卡顿 UI。

---

## 三、科学示波可视化与系统分享

7. **可选独立时域示波器卡片 (`UI-07` — `oscilloscope_plot.dart`)**
   - **现状**: Kotlin 上游基线 `ScientificTuner` 为四格布局（频谱图、自相关图、音高历史、五线谱），当前均已对齐存在；作为扩展增强项，后续可为科学页提供可切换的实时时域PCM示波图 (`oscilloscope_plot.dart`)。

8. **系统原生分享面板接入 (`share_plus`)**
   - **现状**: 切片 C 已修复 `WaveWriter` 多声道 `fact` 块样本数并打通基于 `FilePicker.saveFile` 的真实 `.wav` 文件落盘保存。
   - **目标实现**: 评估引入系统分享面板以便一键将导出的 `.wav`、`.scl` 或自定义乐器配置发送至第三方应用。

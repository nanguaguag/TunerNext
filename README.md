<div align="center">
  <img src="docs/assets/tunernext_icon.png" alt="tunerNext Icon" width="128" height="128" />
  <h1>tunerNext</h1>
  <p><strong>高精度跨平台声学乐器调音器与科学频谱分析工作站</strong></p>
  <p>基于 Flutter & Material Design 3 构建 · 对标并超越开源项目 <a href="https://codeberg.org/thetwom/Tuner">Tuner</a>（基于 daniel-freiermuth fork 版本重构）</p>

  <p>
    <a href="https://github.com/nanguaguag/TunerNext/releases/tag/v1.0.1">
      <img src="https://img.shields.io/badge/release-v1.0.1-10B981?style=flat-square" alt="Release v1.0.1" />
    </a>
    <img src="https://img.shields.io/badge/Flutter-3.44.6-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.44.6" />
    <img src="https://img.shields.io/badge/Dart-3.12.2-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.12.2" />
    <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux%20%7C%20iOS-475569?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/Flutter%20tests-908%20passed-059669?style=flat-square" alt="908 Flutter tests passed at 5569f2f" />
    <a href="COPYING">
      <img src="https://img.shields.io/badge/License-GPLv3-blue?style=flat-square" alt="License GPLv3" />
    </a>
  </p>
</div>

---

## ✨ 核心特性 (Features)

### 1. 五引擎高精度实时 DSP 音高检测
- **独立音频 Isolate 流水线**（`AudioProcessingIsolate`）：毫秒级低延迟采集与分析隔离，主线程 UI 恒定流畅。
- **五大音高检测算法自由切换**：
  - **MPM (McLeod Pitch Method)**：归一化平方差分函数（NSDF）与正瓣极值追踪，适合日常弦乐与管乐。
  - **TWM (Two-Way Mismatch)**：双向谐波失配算法，支持低音**缺基频**还原与琴弦刚度非谐性补偿。
  - **pYIN + Viterbi HMM**：$O(N\log N)$ FFT YIN + CMNDF + Beta(2,18) 先验概率候选 + 流式 Viterbi 状态转移解码，有效抑制颤音与揉弦八度跳变。
  - **Hybrid Jacobsen / Phase-Vocoder**：结合复数频谱相位差分的亚采样分辨率精修。
  - **Classic**：传统自相关峰值基准引擎。
- **实时泛音追踪与非谐性自动估算**：`Harmonics` 对数能量高斯插值提取多阶泛音并在频谱图叠加标线，`InharmonicityDetector` 实时加权线性回归估算 Fletcher 琴弦刚度系数 $B$。
- **声学计权与抗干扰门限**：支持 A / C / 无计权、Hanning / Hamming / Blackman / Rectangular 窗函数、3 阶选择性中值滤波、八度跳变门控、静音看门狗（`HardwareMutedBanner`）与可选去直流偏置。

### 2. 完备乐理体系：86+ 律制、Scala 与延展调音
- **12-EDO 与微分音 EDO**：内置标准 12 平均律及 **5–72 EDO** 全音阶唯一音名生成（含 49 阶箭头微分音修饰符）。
- **19 种历史律制与纯律**：毕达哥拉斯律、纯律、1/4 音差中庸律、Werckmeister III–VI、Kirnberger I–III、Neidhardt、Vallotti、Young 等，支持任意调式主音（`RootNoteDialog`）与五度圈公式表查看。
- **Scala (`.scl` / `.kbm`) 与自定义律制编辑器**：支持导入/编辑/导出/分享标准 Scala `.scl` 文件（含 UTF-16 代理对与相对八度解析）。
- **Railsback 延展调音 (`.st`)**：支持 32 控制点单调插值延展调音曲线、交互式散点缩放编辑与 `.st` 文件导入导出。
- **独立基准音校准**：任意八度（0–8）基准音与基准频率（内置 `440 / 442 / 415 / 432 Hz` 预设及“使用当前检测基频”一键填充）。

### 3. 双模式视图与科学工作站
- **乐器调音主屏 (`InstrumentTunerScreen`)**：
  - 内置吉他、贝斯、尤克里里、小/中/大/低音提琴、班卓琴、曼陀林等预设 + 自定义乐器 CRUD（15 套专属矢量图标与 `.txt` 导入导出）。
  - 自动选弦（带迟滞防抖）与点击单弦锁定模式；半音模式下支持同步展示五线谱。
- **科学调音屏 (`ScientificTunerScreen`)**：
  - **实时 FFT 功率谱**（支持手势缩放/平移、泛音虚线标注、实时估测刚度 $B$ 显示）。
  - **归一化自相关 $R_{xx}(\tau)$ 与时域示波器 (`OscilloscopePlot`) 一键切换**（上升沿过零触发锁定、$V_{pp}$ 读数、$T_0$ 周期标线）。
  - **对数音高历史轨迹**（支持 0.5–10 秒动态时窗与自适应缩放）。
  - **Gonville 矢量五线谱**（大谱表 / 高音 / 次中音 / 低音谱号、±7 升降调号与音高微偏浮动渲染）。
- **离线多格式音频分析 (`AudioAnalysisScreen`)**：
  - 基于 `Isolate.run` 异步分析导入音频，支持 **WAV、MP3、AAC、M4A、FLAC、OGG** 等格式（macOS/iOS 原生 `AVAssetReader`，Android 原生 `MediaExtractor + MediaCodec`，纯 Dart WAV 零依赖解码）。
  - 支持音频播放器同步进度条拖动、切弦与算法重分析。
- **一键导出与原生分享**：支持录制并保存 WAV 音频快照（可配 0–10 秒缓冲），并在 Android (`FileProvider`)、macOS (`NSSharingServicePicker`)、iOS (`UIActivityViewController`) 与桌面端提供 WAV / `.scl` / `.st` / `.txt` 分享。

### 4. 多语言与 Material Design 3
- 主分支提供 **19 种基础语言、20 个语言区域选项**，支持简体中文、English、Deutsch、Français、Español、Italiano、Português、日本語、Русский、Українська、Čeština、Magyar、Polski、Română、Svenska、Tiếng Việt、Nederlands、Slovenčina 和 Türkçe。巴西葡语复用通用葡语译文，另有 5 条节拍器文案单独翻译。
- 标准记谱下自动适配德/捷/匈/乌 `H / B`、波兰 `H / H♭` 与罗马尼亚 `do-re-mi-si` 地域记谱习惯。
- 支持浅色、深色、**Pure Black OLED** 与系统动态取色（Android 12+）。

### 5. Android 节拍器（主分支）

节拍器在 `v1.0.1` 之后加入 `main`。从主分支构建 Android 应用后，点底部的「节拍器」即可开始练习。其他平台保留原调音界面。

- **循环练习**支持多行节奏、休止符、三连音和五连音。可组合随机静音、音量、按循环变速、自动停止、点按定速和秒表六种效果。
- 在**场景库**保存、切换和分享练习，或导入原版场景文件。在「设置 → 音色」可新建**音色库**，逐项试听和调节音量、振动时长。
- **后台播放**支持系统媒体控制、节拍动画和振动反馈。返回调音页会停止播放并恢复此前运行的麦克风采集。

查看[六阶段迁移记录](docs/metronome_migration.md)和[Android 真机验收报告](docs/metronome_device_verification.md)，了解原版对照结果、蓝牙播放和待测项目。

---

## 📖 如何使用 (Usage)

1. **快速调音**：打开应用后默认进入乐器调音页。顶部横幅显示实时音高与音分偏差（绿色表示准音）；点击右侧琴弦可手动锁定目标弦，再次点击解锁。
2. **更换乐器与快捷调参**：底栏快捷按钮依次可调整 **基准音与基准频率**、**律制与主音**、**升降号偏好 (`♯`/`♭`)**、**延展调音**；右上角音符列表图标可管理与新建自定义乐器。
3. **进入科学分析模式**：点击顶部栏示波器/科学视图图标，可同时观察频谱谐波、自相关/时域示波图、音高曲线与五线谱；支持导出与分享当前 WAV 缓冲切片。
4. **离线音频分析**：在顶部栏点击音频文件图标，选择本地 WAV / AAC / M4A / MP3 / FLAC / OGG 文件即可进行全曲离线音高分析与分段回放。
5. 在 Android 上练习**按循环变速**时，先打开「节拍器」，在「节奏」中编辑并保存循环。点「添加效果 → 更改 bpm」，设定每次增减的 BPM、循环间隔和目标速度，确认后播放。点「场景」可保存这组练习。

---

## 🏗️ 工程结构 (Architecture)

```text
tuner_flutter/
├── .github/workflows/       # CI 门禁与 v* Tag 全平台自动发版 Bot
├── lib/
│   ├── core/                # 声学常量、M3 主题、跨平台 ShareHelper
│   ├── domain/              # 纯 Dart 乐理模型、86+ 律制、Scala、延展调音与乐器实体
│   ├── dsp/                 # FFT、窗函数、自相关、MPM/TWM/pYIN/Classic/Jacobsen、Harmonics、InharmonicityDetector
│   ├── audio/               # 环形缓冲、Isolate 管道、麦克风驱动、热插拔/看门狗、多格式 AudioFileLoader
│   ├── data/                # SharedPreferences 持久化
│   ├── state/               # Riverpod 状态管理控制器
│   ├── l10n/                # 20 个 locale 的 ARB 与自动生成本地化代码
│   └── ui/                  # M3 界面、Gonville 五线谱、交互式绘图、编辑器与弹窗
├── test/                    # 单元测试、Widget 交互测试与回归测试
├── integration_test/        # Android 节拍器设备集成测试
└── docs/                    # 架构、DSP 数学规格书、85 项功能核验矩阵与交接文档
```

---

## 🛠️ 编译与安装 (Build & Install)

### 环境要求
- **Flutter SDK**: `3.44.6` (Dart `3.12.2`)
- **Android**: JDK 17 + Android SDK
- **macOS / iOS**: Xcode + CocoaPods
- **Linux**: `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `libgstreamer1.0-dev`, `libgstreamer-plugins-base1.0-dev`, `libasound2-dev`, `libpulse-dev`
- **Windows**: Visual Studio 2022 (Desktop development with C++)

### 本地构建命令

```bash
# 1. 拉取依赖并生成多语言代码
flutter pub get
flutter gen-l10n

# 2. 运行质量门禁（格式化 + 静态分析 + Flutter 测试）
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test -r compact

# 3. 编译各平台 Release 产物
flutter build apk --release --split-per-abi   # Android 分架构 APK (arm64-v8a / armeabi-v7a / x86_64)
flutter build macos --release                 # macOS .app
flutter build windows --release               # Windows x64 Release
flutter build linux --release                 # Linux x64 Bundle
```

### 自动发版 (Release Bot)
仓库配置了 [release.yml](.github/workflows/release.yml)：推送 `v*` 标签（例如 `git tag -a v1.0.0 -m "Release v1.0.0" && git push origin v1.0.0`）后，GitHub Actions 会先运行质量门禁，随后并行打包 **Android Split-ABI APK / AAB**、**macOS `.dmg` & `.zip`**、**Windows `.zip`** 与 **Linux `.tar.gz`** 及 `SHA256SUMS.txt` 并自动发布 GitHub Release。

---

## 📋 TODO / Roadmap

- [ ] **Scala `.kbm` 键盘映射编辑器 UI**：目前底层 `KeyboardMapping` 已完整实现解析与转换，后续在律制编辑器中开放可视化 `.kbm` 映射配置入口。
- [ ] **Linux 桌面安装包封装**：补充 `.desktop` 图标集成与 AppImage / Flatpak 分发脚本。
- [ ] **真实乐器录音基准数据集**：针对钢琴低音（非谐性）、小提琴揉弦与管乐多声部录制公开基准音频库并建立自动化评测报告。
- [ ] **iOS TestFlight / App Store 签名流水线**：在 Release Bot 中接入 Apple 证书签名与上传。

---

## 📄 开源协议与致谢 (License & Acknowledgments)

- 本项目遵循 [GNU General Public License v3.0 (COPYING)](COPYING) 开源。
- 核心声学理论、Gonville 谱号字体与原始 UI 设计致敬开源项目 [thetwom/Tuner](https://codeberg.org/thetwom/Tuner)（含 `daniel-freiermuth` fork 扩展）。
- Android 节拍器参考 Michael Moessner 的 [Metronome](https://codeberg.org/thetwom/metronome) 6.2.0，沿用其打击乐采样和矢量图标，详见[迁移与资源来源记录](docs/metronome_migration.md)。

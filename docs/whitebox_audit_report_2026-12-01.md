# Tuner Flutter 白盒审计报告

审计日期为 2026-12-01。当前 Flutter 工作区通过格式检查、静态分析和全部 701 项仓库测试。另有 9 项临时探针验证了 10 个具体行为，包括 48 kHz 下默认窗长的 B0 检测盲区、示波器与音高跨帧错配、非法 Scala 音阶激活抛错、五线谱谱位和音名冲突。共记录 32 项发现，包括 9 项 P1、22 项 P2 和 1 项 P3。功能矩阵的全量 `VERIFIED` 声明需要按生产调用链和平台证据重新核定。

优先处理用户数据和测量正确性。恢复设置会删除自定义乐器、律制和延展曲线，确认文本只描述设置恢复。科学模式在首个分析帧前把吉他 E2 目标配成 440 Hz。Phase Vocoder 有单元测试，实时 Hybrid 入口只传入一帧频谱。

## 审计基线与验证范围

| 对象 | 核实结果 |
| --- | --- |
| Kotlin 对照 | `/Users/huzongyao/flutterProjects/Tuner` 的 `master`，提交 `0274e70`。只读检查 Compose、资源及 JNI／C++ pitchfinder 调用链。历史 `d570fa9` 分支属于旧矩阵的对照版本。 |
| 当前 Flutter 应用 | `/Users/huzongyao/flutterProjects/tuner_flutter` 的 `main`，提交 `f65ee8b`，`v1.0.0` 指向该提交。Git reflog 记录 `feature/rollback` 在 `1b9dd32` 改名为 `main`。本报告针对实际工作区，含原有 47 个已跟踪文件改动和 2 个未跟踪文件。 |
| 历史 Flutter 脚手架 | `e58c406` 是当前 HEAD 的祖先。该快照的首页为静态 M3 占位页，10 个生产 Dart 文件和 2 个测试文件。该提交单独导出到临时目录验证。 |
| 检查口径 | 对跟踪及未忽略文件做全量清点，对 Dart 代码做静态分析及入口文件可达性检查。逐段追踪应用入口、实时与离线音频、乐理、编辑器、五线谱、原生桥接和发布链的风险路径。生成代码、原生脚手架、历史文档和二进制资产按结构与引用核查。全量人工逐行签核、原生平台实机、声卡时延及双端像素对照仍缺证据。 |

脚手架没有本文涉及的产品调用链。其 4 项测试覆盖音符实体和 M3 应用挂载。当前应用的格式与静态分析覆盖包括生成文件在内的源码。生产 Dart 按文件级 import/export 从 `lib/main.dart` 可达 139/139，方法级调用仍需逐项验证。 [脚手架入口](#历史脚手架) · [当前应用入口](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:31) · [旧矩阵基线](/Users/huzongyao/flutterProjects/tuner_flutter/docs/feature_matrix.md:3)

### 三道门禁

| 命令 | 当前工作区 | `e58c406` 临时副本 |
| --- | --- | --- |
| `dart format --output=none --set-exit-if-changed .` | 通过，250 文件，0 变更 | 通过，12 文件，0 变更 |
| `flutter analyze` | 通过，0 issue | 通过，0 issue |
| `flutter test` | 通过，701/701 | 通过，4/4，使用 compact reporter |

环境为 Flutter 3.44.6、Dart 3.12.2。临时探针使用 `flutter test --reporter expanded <临时测试路径>`，9/9 通过。它们断言当前行为以复现缺陷，仓库测试和精度容限未被改写。Kotlin 的 HEAD 和工作区状态在审计前后相同，Flutter 已有改动的二进制 diff 哈希一致。本次交付为审计报告。

### 源码范围

| 工作区类别 | 文件 | 文本行数 |
| --- | ---: | ---: |
| 入口、状态、设置、主题及分享 | 8 | 3,087 |
| 音频采集、录音、解码、Isolate | 10 | 3,735 |
| DSP、音高及离线分析 | 20 | 5,163 |
| 乐理、乐器、Scala、律制及延展调音 | 35 | 6,906 |
| UI、绘图、编辑器与五线谱 | 49 | 16,657 |
| ARB 与生成本地化 Dart | 33 | 46,263 |
| Dart 测试及测试支持 | 109 | 19,434 |
| Dart 审计工具 | 2 | 159 |
| Android、iOS、macOS、Windows、Linux 文本文件 | 90 | 5,412 |
| CI 与发布工作流 | 2 | 293 |

生产手写 Dart 共 122 文件、35,548 行，含 4 个五线谱文件共 1,622 行。计数包含空行和注释，包含已有未跟踪的 UI 回归测试。初始工作区内容 SHA-256 为 `ca9a1666fa5181e09912244848022d8d6055f4e97dcbf836b872cce01fbe477d`，计算方法为按路径排序，对各文件取 SHA-256，再对逐条 `路径 + NUL + SHA-256 + 换行` 求 SHA-256。

## 发现分级

P1 表示可导致用户数据丢失、错误调音结果或关键功能中断。P2 表示特定工作流、兼容性或性能受影响。P3 表示文档计数、文案或较局部的体验问题。标注「复现」的发现有临时自动化证据。「源码」表示行为由调用链或缺失入口直接得出。「风险」表示触发概率或影响仍需要指定环境实测。

## 实时音频与平台

### A01 · P1 · 复现 · 示波器读取了另一个分析窗的波形

worker 先写完整 PCM chunk，再逐个读取 DSP 分析窗。每个结果都从写指针读取同一份最新快照。探针一次送入 4,096 样本，前 2,048 为 440 Hz，后 2,048 为零。第一帧报告 440.064 Hz，第二帧静音，两帧的 1,024 点波形却都为零。频谱和相关来自当前分析窗，示波器来自 chunk 末尾。应让快照随分析窗携带同一采样区间，并验证一块数据产出多个结果时的对齐。 [worker 读取与快照](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:110) · [环形缓冲](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_ring_buffer.dart:195) · [科学页的波形与周期标线](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/scientific_tuner_screen.dart:468)

### A02 · P1 · 源码 · 采样率切换保留了旧采样率的分析数据

热插拔可以重新打开录音源并改用其他采样率。协调器重建了导出缓冲，活跃 worker 在只改变采样率时仅替换相关数据的时间坐标。旧环形缓冲与检测器历史仍会沿用，新旧 PCM 可落在同一分析窗，旧结果也可能由 UI 按新采样率解释。同速切换同样缺少跨设备的 DSP 分段。现有回归验证采样率字段和启动协商，下一步验收应检查跨设备前后帧的采样区间及结果标签。 [热插拔重连](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/microphone_audio_source.dart:340) · [协调器切换](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart:121) · [worker 重配分支](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:318) · [UI 状态写入](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:357) · [现有回归](/Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f3_audio_platform_test.dart:104)

### A03 · P1 · 源码 · worker 故障只写日志，界面仍可能显示录音运行中

协调器订阅 worker 的错误流后只调用 `debugPrint`。麦克风仍为 recording 时，worker 错误、意外退出与分析停更都缺少通往 UI 错误状态的路径。应验证录音继续但 worker 退出、配置失败、持续无帧三种用例，并给出可以重试的错误状态。 [协调器错误订阅](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart:195) · [worker 错误与退出监听](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:487) · [控制器错误监听](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:267)

### A04 · P2 · 风险 · GUI 流量与 DSP 帧率始终绑定

协调器在两种主屏都要求频谱、波形快照、自相关，把未限速结果转发给状态层。即使关闭科学页的图表，worker 仍复制实波形、自相关值、时间坐标和频谱数组，并额外做绘图用 FFT／相关。PCM 通过 `SendPort` 发送，当前路径无在途上限或样本位置回执。较短窗与高重叠、CPU 降频或低端设备上需要测 P95/P99 处理耗时、结果延迟、消息积压和丢样。固定容量 ring buffer 只限制该缓冲区容量。 [强制输出及转发](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart:200) · [worker 每帧输出](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:128) · [发送 PCM](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:600) · [主屏订阅整份状态](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:406)

### A05 · P2 · 源码 · 小块去直流影响录音波形和静音判定

生产协调器固定 `removeDcOffset: true`，驱动在每个平台 chunk 分别减去均值，清零看门狗和 WAV 导出都消费经处理的样本。每块为非零常量的输入会变为一串零，分块边界也会改变低频波形。DSP 分析帧内另做一次去直流。README 中的「可选」没有对应的用户入口，`Vpp` 读数对应归一化 PCM 幅度。应将原始数字静音、采集数据和检测滤波的语义落实到不同阶段。 [PCM 转换](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/microphone_audio_source.dart:45) · [生产配置与看门狗](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_pipeline_coordinator.dart:251) · [分析窗去直流](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/filters/pitch_signal_quality.dart:38) · [示波器幅差](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/plot/oscilloscope_plot.dart:108)

### A06 · P2 · 源码 · 系统文件关联导入路径缺失

Kotlin `master` 注册文本文件打开，`onNewIntent` 走 URI 读取并路由乐器、律制及延展数据。Flutter Android manifest 的 Activity 只注册 launcher 入口，`text/plain` 声明出现在 `queries`。Flutter 的三个文件选择器与导入解析已接线，系统文件管理器「用 Tuner 打开」的入口缺失。 [Kotlin manifest](/Users/huzongyao/flutterProjects/Tuner/app/src/main/AndroidManifest.xml:23) · [Kotlin Intent 分派](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/MainActivity.kt:242) · [Flutter manifest](/Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/AndroidManifest.xml:12) · [应用内 Scala 导入](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/dialogs/temperament_dialog.dart:189)

### A07 · P2 · 源码 · 非 WAV 解码与分享能力随平台而变

Android 走 MediaCodec，Apple 走 AVAssetReader。Windows 和 Linux runner 的压缩格式解码依赖环境中的 `ffmpeg`，打包流程无该运行时。Apple 或 Android 原生通道返回常规解码错误时，Dart 提前抛错，后面的工具回退不会处理该错误。验证格式应按容器和编码组合记录，尤其 OGG。分享在 Windows 和 Linux 回落保存对话框。现有通道注入和 macOS 主机转码测试覆盖不了上述五个平台的原生解码和分享。 [Dart 解码分派](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_file_loader.dart:392) · [Android 解码](/Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt:186) · [Apple 解码](/Users/huzongyao/flutterProjects/tuner_flutter/macos/Runner/MainFlutterWindow.swift:144) · [分享回退](/Users/huzongyao/flutterProjects/tuner_flutter/lib/core/share/share_helper.dart:125) · [桌面发布包](/Users/huzongyao/flutterProjects/tuner_flutter/.github/workflows/release.yml:117)

## DSP、音高与离线分析

### D01 · P1 · 复现 · 48 kHz 默认窗长下的 B0 盲区

用 2,048 样本、48,000 Hz、幅度 0.5、灵敏度 100 的 30.867706 Hz 正弦分别驱动五种模式，五者全部输出 `rawFrequency=0`、`isSilence=true`。这也是 48 kHz 离线素材走默认设置的条件，实时首选采样率为 44.1 kHz，48 kHz 属于可协商回退。B0 每周期约 1,555 样本，pYIN 半窗搜索达不到该 lag。通用周期门限的绝对上限为 0.8N，使同配置的 A0 和 16 Hz 候选必然超界。设置应展示随采样率、窗长、算法变化的有效范围。保留原有精度门限，并以低音组、有无基频及噪声组建立回归。 [窗长设置](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/preferences_screen.dart:615) · [初始窗长](/Users/huzongyao/flutterProjects/tuner_flutter/lib/data/preferences/app_preferences.dart:308) · [采样率回退](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/microphone_audio_source.dart:372) · [pYIN lag 约束](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/pyin_pitch_detector.dart:296) · [DSP 周期门限](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart:669)

### D02 · P2 · 源码 · Phase Vocoder 未进入实时或离线 Hybrid 路径

实际选择 Hybrid 时先运行 Classic，再把当前矩形窗频谱传给 Jacobsen helper。后者只有拿到两帧频谱和非零时间差才会算相位。现有相位单测正是自行构造两谱，应用处理路径没有对应实参。Kotlin `master` 的 C++ pitchfinder 把上一帧频谱和两帧样本起点差传入谐波精修。恢复该能力时，需要处理丢帧、静音和采样率切换。 [Flutter Hybrid 调用](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart:428) · [相位分支](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/accurate_spectrum_peak.dart:70) · [相位单测](/Users/huzongyao/flutterProjects/tuner_flutter/test/unit/accurate_spectrum_peak_test.dart:47) · [Kotlin 基线 C++ 调用](/Users/huzongyao/flutterProjects/Tuner/app/src/main/cpp/pitchfinder/src/pitch_finder.cpp:343)

### D03 · P2 · 源码 · 引擎选择是混合策略，输出标签隐去实际来源

非 TWM 的有效候选默认再次运行 TWM，再依频段、周期性和谐波一致性接受替换或混合。TWM 本身允许低频 MPM 回退，结果的 `algorithm` 始终写选择项。估算刚度 `B` 会显示在科学页，TWM 参数来自偏好，拟合值未反馈到 TWM。引擎对照、延迟和误差报告需要同时保存候选来源、融合原因与最终估算。 [MPM 回退](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart:525) · [频谱融合](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pitch/two_way_mismatch.dart:477) · [替换与回报](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart:565) · [刚度测量输出](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/pipeline/tuner_dsp_pipeline.dart:723)

### D04 · P2 · 复现 · 短片可成功打开但没有分析数据

在 48 kHz 输入 1,024 个 440 Hz 样本，并将分析窗设为 2,048，分析器返回 0.021333 秒和空帧列表。只枚举整窗的循环也舍弃普通录音结尾不足一窗的余量。查询最后一帧后，页面可以继续在时间轴上展示最后有效帧。应定义短文件和结尾时的时间语义，并在界面区分「没有足够样本」和「检测为静音」。 [整窗循环](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart:210) · [帧查询](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart:65) · [离线页时刻更新](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart:222)

### D05 · P2 · 源码 · 文件播放失败时进度继续走

播放器源未准备好或 `play` 抛错时，页面会启用 50 ms 定时器，继续显示在播放并移动游标。解码可行但播放器不支持同一个编码时，即触发这种无声播放。另有帧时刻以窗起点标记的偏移，默认 2,048／48 kHz 下窗中点晚约 21.3 ms。保留可用的无声分析浏览，播放状态应明确反馈播放器失败，瞬态同步应以可测的样本时刻验证。 [源初始化](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart:198) · [播放定时器回退](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart:324) · [离线时标](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart:222)

### D06 · P2 · 源码与风险 · 离线资源预算和解码截断缺失

100 MiB 预检针对输入文件大小。Android 和 Apple 原生解码循环使用 128 MiB PCM 上限，达到上限的片段仍可能作为成功返回。文件解码、Flutter channel 字节、浮点样本和分析结果均有整段驻留，离线进度弹窗无任务取消。主页面与重分析都关闭 `includeSpectra`，默认分析 API 则逐帧额外保存频谱和自相关。按 2,048 点、步幅 512、48 kHz，单是这两数组就约 1.2 MiB/s。应分别验证压缩长录音、截断提示与 CPU／内存预算。 [文件大小检查](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_file_loader.dart:358) · [Android PCM 限额](/Users/huzongyao/flutterProjects/tuner_flutter/android/app/src/main/kotlin/de/moekadu/tuner_flutter/MainActivity.kt:223) · [Apple PCM 限额](/Users/huzongyao/flutterProjects/tuner_flutter/macos/Runner/MainFlutterWindow.swift:175) · [默认分析 API](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart:110) · [应用入口覆盖](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:317) · [重分析覆盖](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/audio_analysis_screen.dart:413)

## 乐理、律制与用户数据

### T01 · P1 · 复现 · Scala 导入验证推迟到激活

`Descending\n3\n700.0\n100.0\n2/1\n` 可由 parser 解析成功，控制器导入后返回一项，随后激活抛 `ArgumentError`。严格递增检查在频率表构建时才运行。普通文件导入 UI 先把新项目加入弹窗列表，再调用全局控制器回调。异常时保留局部列表变动，且应用代码在重建频率表之前调用偏好写入。应在具有多项文件输入时先做完整的可激活验证，并覆盖无状态变化、重启恢复和正常有效音阶。 [解析与接收](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/scala_parser.dart:172) · [导入 UI](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/dialogs/temperament_dialog.dart:216) · [控制器激活](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:741) · [递增检查](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/tuning/musical_scale_frequencies.dart:181)

### T02 · P1 · 源码 · 同名对象可被恢复成不同的律制或延展曲线

自定义律制匹配优先遍历自定义列表并按名字或缩写取首项，激活偏好存名字，重新加载时重新生成 ID。延展曲线也以名称恢复。在自定义项同名、缩写重名或与预设冲突时，当前选择可能在下次偏好变更或重启后被解析成另一个对象。应以稳定身份保存选择并测试旧名字迁移。 [律制恢复与 ID](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:436) · [名称匹配](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/temperaments/predefined_temperament.dart:582) · [延展名称匹配](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/stretch_tuning/predefined_stretch_tunings.dart:107) · [偏好变更重新解析](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:149)

### T03 · P1 · 源码 · 恢复设置删除三类用户资产，确认信息未列出

应用入口将恢复设置连到控制器，删除自定义乐器、律制、延展曲线的存储键。确认文案只说明恢复出厂默认和不可撤销。Kotlin 对照入口重置一般偏好和当前音阶，默认音阶写入路径保留自定义库。现有 Flutter 测试明确断言自定义列表被清空，测试绿灯恰好确认了删除行为。应核定设置恢复的用户数据边界，并在相应确认中具体说明。 [Flutter 复位写入](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:217) · [确认文本](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/preferences/preference_dialogs.dart:654) · [中文资源](/Users/huzongyao/flutterProjects/tuner_flutter/lib/l10n/app_zh.arb:385) · [复位回归](/Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f1_shell_settings_test.dart:233) · [Kotlin 复位入口](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/navigation/PreferenceGraph.kt:112) · [Kotlin 当前音阶复位](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/temperaments/TemperamentResources.kt:401)

### T04 · P2 · 源码 · .kbm 仅具备结构解析及序列化

`parseKbm` 与 `serializeKbm` 有领域代码及测试。生产 UI 只导入 `.scl`。活动频率转换不接收 `KeyboardMapping`，映射中的参考频率、MIDI 范围、跳键和周期音级不会影响调音。该解析还会以顺序度数填补缺失映射行和不可解析值。README 路线图已列出 UI 缺失，功能矩阵应收窄到仓库实际提供的行为。 [KBM 解析](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/scala_parser.dart:310) · [映射实体](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/scala/keyboard_mapping.dart:39) · [应用频率转换器](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:91) · [应用导入 UI](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/dialogs/temperament_dialog.dart:189)

### T05 · P2 · 复现 · 延展列表更新与活动曲线之间存在双重写入

对同一 ID 的活动曲线，仅调用 `setCustomStretchTunings` 替换列表，探针得到列表末点 13¢、活动曲线末点仍为 3¢。正常编辑页额外调用 `onSelectStretchTuning(updated)`，当前主 UI 因此会重新激活曲线。缺陷限于控制器更新入口及只通知列表的调用方，常规编辑流程未复现滞留。应以单个状态操作更新列表、活动曲线和转换器，并覆盖活动项改名与删除。 [控制器列表更新](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:886) · [正常编辑页补充回调](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/stretch_tuning_overview_screen.dart:101)

### T06 · P2 · 源码 · 延展导入绕过编辑器的单调性校验

编辑器按 `isMonotonic` 控制保存，但文件解析直接构造曲线，导入页也未检查其可激活性。输入频率乱序、重复或修正后倒序会破坏插值或在全音域构建时失败。手工编辑和导入需要共用有序、有限、正频率和修正后单调性的验证。 [导入解析](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/stretch_tuning/stretch_tuning_io.dart:83) · [导入页](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/stretch_tuning_overview_screen.dart:160) · [编辑门禁](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/stretch_tuning_editor_screen.dart:159) · [实际激活](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:868)

## 五线谱与可访问性

### S01 · P1 · 复现 · 谱位计算忽略八度偏移

`staffPosition` 直接取 `note.octave`。两个实际八度同为 5 的 C 音，`C4 + octaveOffset=1` 和 `C5 + offset=0`，所得谱位相差 7 个线间步。生成器实际会产生含偏移的音符。影响音头、附加线和超出谱区时的 8va/8vb。此前修复的异名同音重拼与附加线分列已经在 painter 接线，八度偏移仍需单独修复。 [谱位与八度折叠](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/staff_models.dart:225) · [生成器写入偏移](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/temperaments/note_names_chain_of_fifths_generator.dart:146) · [painter 使用谱位](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart:241)

### S02 · P2 · 复现 · 调号选定 D♭，文字又显示 C♯

在五个降号、偏好升号的组合下，`spellNote` 选中 D♭4，之后 `formatNote(preferFlat: false)` 再翻回 C♯4。文本、调号和五线谱位置需要共用同一个已定拼写，只做区域记谱和八度格式转换。 [调号音名选择](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/staff_models.dart:192) · [painter 标签](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart:364) · [格式化时再次改音名](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/models/note_print_options.dart:226)

### S03 · P2 · 源码 · 弦目标偏差移动了检测音自己的谱位

科学页同时将 `detectedNote` 和相对于目标弦的 `centsDeviation` 传入五线谱。painter 已把音头放在检测音本身的谱位，又用目标弦偏差移动最多 120¢。例如 E2 是最接近的吉他目标弦而实际音高精确落在 E♭2 时，E♭2 音头仍会按相对 E2 的 −100¢ 额外移动。音头微调应基于检测音自身对应的频率，调音状态仍可使用目标弦偏差。 [控制器两种音符及偏差](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_controller.dart:324) · [科学页参数](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:417) · [音头移动](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart:383)

### S04 · P2 · 复现与源码 · 谱号英文、画布文本和语义覆盖有缺口

中文 Widget 探针实际展开下拉后出现 `Grand Staff` 和 `Bass Clef`。画布还使用固定 13px 的文字和英文 `Target:`，`CustomPaint` 缺少动态音符、音分偏差语义。小尺寸、高文字缩放与屏幕阅读器需要单独验收，现有 Widget 测试确认控件与 painter 状态。 [谱号名称](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/staff_models.dart:101) · [谱号菜单](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff.dart:238) · [画布布局](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff.dart:67) · [目标文字及字号](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart:364) · [固定画布字号](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/staff/note_staff_painter.dart:479)

## UI、设置与 Kotlin 对照

### U01 · P1 · 复现 · 启动状态把 E2 目标配为 440 Hz

默认吉他第一根弦是 E2，初始状态的 `targetFrequency` 却直接复制 A4 参考频率。关闭采集的控制器探针输出 `E2 at 440.0 Hz`，标准 E2 应约 82.407 Hz。科学页频谱、相关和历史直接使用该频率，首帧前或麦克风无权限时可长时间展示错误目标。初始化、切换制式与目标显示应共享同一个目标频率模型。 [初始状态](/Users/huzongyao/flutterProjects/tuner_flutter/lib/state/tuner_state.dart:54) · [科学页目标传递](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:405) · [各图使用目标](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/scientific_tuner_screen.dart:450)

### U02 · P2 · 源码 · 基准音选择固定为 MIDI 十二音

Flutter 两个入口都复用按八度创建 12 个 MIDI 候选的对话框。Kotlin 基准音选择器以当前 `MusicalScale` 的索引范围取音，还提供变更律制后适配参考音的流程。在 Flutter 选用 19-EDO 或命名 Scala 后，额外音级不在基准音候选里，名称未命中时转换器可能退到音阶第 0 级。应以活动音阶实际音级构建选择器。 [Flutter 候选构建](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/dialogs/reference_note_dialog.dart:78) · [设置入口](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/preferences_screen.dart:201) · [索引回退](/Users/huzongyao/flutterProjects/tuner_flutter/lib/domain/tuning/frequency_to_note_converter.dart:155) · [Kotlin 参考音索引](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/ui/preferences/ReferenceNoteDialog.kt:150) · [Kotlin 律制切换](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/navigation/MainGraph.kt:283)

### U03 · P2 · 复现 · 直接确认会舍入基准频率输入

保存的 440.045 Hz 打开对话框后，输入框值为 `440.0`。直接确认会解析该文本并写回，约丢失 0.177¢。这是编辑值本身的精度损失。显示格式和用于写回的值应独立。 [输入初始化与提交](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/dialogs/reference_note_dialog.dart:62) · [首页写入回调](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:214)

### U04 · P2 · 源码 · 乐器管理缺少 Kotlin 的多选操作与撤销删除

Flutter 有乐器单项 CRUD、复制、图标选择及文件分享，菜单提供整组导出。Kotlin 编辑列表有多选状态、选中集分享和删除、删除后撤销。两端已有专属乐器图形，仍需按控件和资源逐项做视觉验收。 [Flutter 操作列表](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/instruments/instruments_screen.dart:263) · [Flutter 单项操作](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/instruments/instruments_screen.dart:361) · [Kotlin 多选操作](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/ui/instruments/Instruments.kt:147) · [Kotlin 撤销](/Users/huzongyao/flutterProjects/Tuner/app/src/main/java/de/moekadu/tuner/ui/common/EditableList.kt:467)

### U05 · P2 · 源码 · 频谱功率为逐帧相对值

live worker 和离线默认图谱对每一帧分别做 min/max 归一。两个频率相同、幅值不同的帧几乎都能把峰画到 1，科学图无法据此比较绝对强度或跨帧动态。标题只标「频谱」，产品说明使用「功率谱」时应写清相对归一化与刻度含义。频谱默认窗口上限 4 kHz，自相关默认窗口 25 ms。低于 40 Hz 的周期标记在默认自相关视窗之外。 [实时频谱归一化](/Users/huzongyao/flutterProjects/tuner_flutter/lib/audio/audio_processing_isolate.dart:174) · [离线频谱归一化](/Users/huzongyao/flutterProjects/tuner_flutter/lib/dsp/analysis/offline_audio_analyzer.dart:241) · [科学页默认窗口](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/scientific_tuner_screen.dart:450)

### U06 · P3 · 源码 · 同一设置在手机存在不同导航形态

手机设置列表的基准音使用全页子设置，主屏快捷栏用 `showDialog` 打开同一对象。相同操作在返回方式、可用空间、键盘及旋转行为上有差异。新增 UI 回归覆盖 Appearance 的手机和桌面入口、科学页图表重排及错误按钮，尚未覆盖快捷栏与设置页同一功能的对照。 [设置入口](/Users/huzongyao/flutterProjects/tuner_flutter/lib/ui/screens/preferences_screen.dart:201) · [快捷入口](/Users/huzongyao/flutterProjects/tuner_flutter/lib/main.dart:190) · [已有 UI 回归](/Users/huzongyao/flutterProjects/tuner_flutter/test/regression/ui_ux_batch2_test.dart:119)

## 功能声明和交付证据

### R01 · P2 · 源码 · 功能矩阵的行数和验证结论失真

机器统计 86 个功能行，86 个标记 `VERIFIED`，总表写 85。公开声明中，帧间相位精修、Scala 键盘映射、完整延展／律制状态、全语种 UI、全平台分享和精准测量存在上述缺口。扫描提到的具体源码和测试路径可解析。文件存在与文件级可达无法验证功能级执行。 [矩阵汇总](/Users/huzongyao/flutterProjects/tuner_flutter/docs/feature_matrix.md:151) · [相位声明](/Users/huzongyao/flutterProjects/tuner_flutter/docs/feature_matrix.md:98) · [Scala 声明](/Users/huzongyao/flutterProjects/tuner_flutter/docs/feature_matrix.md:119) · [平台与语言声明](/Users/huzongyao/flutterProjects/tuner_flutter/docs/feature_matrix.md:137)

### R02 · P2 · 源码 · 语言资源齐全，界面仍存在未翻译文本

当前各语种 ARB 均包含英文模板的 589 个消息键。另计与英文字符完全相同的值，15 个非英文 ARB 各有 87–146 个，包含产品名、单位和共享符号，不能直接当作漏译数。S04 已通过中文 Widget 证实实际英文界面项。“全 UI 翻译”应按渲染结果、富文本和 painter 标签验收。 [ARB 英文模板](/Users/huzongyao/flutterProjects/tuner_flutter/lib/l10n/app_en.arb) · [中文资源](/Users/huzongyao/flutterProjects/tuner_flutter/lib/l10n/app_zh.arb) · [本地化测试](/Users/huzongyao/flutterProjects/tuner_flutter/test/regression/slice_f4_i18n_hb_test.dart:159)

### R03 · P2 · 源码 · 发布平台证据和 Android 签名需单列

CI 和发布配置覆盖 Android、macOS、Windows、Linux 构建。Android release 配置使用 debug signing，文档列出的 iOS 客户端没有对应 CI 构建门禁或已签名发布产物。主机 `flutter test` 的 701 次通过不能用于原生编解码、热插拔、权限、设置跳转和分享平台验收。 [CI 工作流](/Users/huzongyao/flutterProjects/tuner_flutter/.github/workflows/ci.yml:21) · [发布平台](/Users/huzongyao/flutterProjects/tuner_flutter/.github/workflows/release.yml:175) · [Android release signing](/Users/huzongyao/flutterProjects/tuner_flutter/android/app/build.gradle.kts:28) · [README 支持平台](/Users/huzongyao/flutterProjects/tuner_flutter/README.md:10)

### 声明复核索引

| 功能区域 | 当前调用链与已有证据 | 发现或待验证 |
| --- | --- | --- |
| NAV-01–07 | 两个主屏与设置、乐器、律制、延展编辑页面均有实际路由。当前工作区另有手机与桌面子设置测试。 | A06、T01、U04、U06 |
| UI-01–12 | 双主屏、琴弦锁定、历史曲线、实时三种图和 WAV 导出均有实际入口。历史跟随与切换有 Widget 回归。 | A01、D04、D05、S01–S04、U01、U05 |
| PREF-01–22 | 基准、律制、主题、窗口与平滑、偏好持久化、OLED、锁屏通道、复位等有设置或主屏入口。频率范围来自 DSP 范围与实时配置。 | D01、T02、T03、T05、U02、U03、U06。锁屏需 Android 真机。 |
| AUDIO-01–08 | PCM16、权限分支、采样率回退、环缓冲、后台暂停和 worker 接线均能追踪。 | A01–A05。仓库测试模拟输入设备，真实设备切换、过载及长时间运行仍待量测。 |
| DSP-01–17 | FFT、相关、窗函数、插值、各音高模式、噪声门、平滑和非谐性都有实现及自动化覆盖。 | D01–D03。DSP-09 的帧间分支由单元测试调用。 |
| THEORY-01–08 | 预定义律制、音名、音分换算、延展和 Scala 音阶参与实际频率转换。 | T01、T02、T04–T06、U02。KBM 未参与实际转换。 |
| INST-01–05 | 现有乐器预设、专属图形、编辑和文件互通均有入口或测试。 | U04。系统文件关联见 A06。 |
| I18N-01–03、PLAT-01–04 | 16 套本地化委托、H/B 映射、系统桥接、分享回退与方向布局均有代码或 Widget 证据。 | A05、A07、S04、R02、R03。需进一步覆盖读屏、文字放大、原生系统行为。 |

## 可复现证据

下表记录临时探针输入与观察值。各探针经过格式化，从当前 Flutter 工程根目录运行，未加入仓库测试集。

| 探针 | 最小输入与观察 |
| --- | --- |
| A01 分帧波形 | worker 设 48 kHz、窗长和步幅均为 2,048、快照 1,024。一次送两个窗 `[440 Hz 正弦, 全零]`。第一帧 440.064268 Hz，第二帧静音，两个快照均为 1,024 个零。 |
| D01 B0 | `Float32List.fromList(List.generate(2048, (i) => 0.5 * sin(2*pi*30.8677063285*i/48000)))`。对五个枚举分别新建 pipeline，灵敏度 100，全部返回 0 Hz／静音。 |
| D04 短文件 | `OfflineAudioAnalyzer.analyze` 输入 1,024 个 48 kHz 样本，`includeSpectra: false`，默认 2,048 窗。时长 0.0213333333 s，`frames.length == 0`。 |
| T01 无序 Scala | 文件内容依次为 `Descending`、`3`、`700.0`、`100.0`、`2/1`。解析成功，控制器导入 1 项，对该对象调用 `setCurrentTemperament` 抛出 `ArgumentError`。 |
| T05 延展更新 | 对同 ID 的自定义活动项用 `setCustomStretchTunings` 替换原列表。末点从 3¢ 改为 13¢，列表与活动值分别是 13¢ 和 3¢。 |
| S01、S02 谱位及文字 | `C4 + octaveOffset=1` 与 C5 的谱位相差 7。对 C♯4/D♭4 设置五降号和偏好升号，`spellNote` 得 D♭4，`formatNote` 得 C♯4。 |
| S04 谱号菜单 | 将 Widget locale 设为 `zh` 并点击谱号菜单。菜单项出现 `Grand Staff` 与 `Bass Clef`。 |
| U01 初始科学目标 | 用空 SharedPreferences 初始化状态，`startAudio: false`。目标 MIDI 40、显示频率 440 Hz。 |
| U03 基准输入 | Widget 以 `initialFrequency: 440.045` 打开。输入框控制器值为 `440.0`，音级选择器提供 12 个候选。 |

## 后续实施顺序

1. 先做一个用户数据保护切片，解决恢复设置的自定义库删除边界，并测试复位后重启的行为。非法 Scala 导入及稳定 ID 各自独立提交。
2. 以一块 PCM 产出多个窗口的回归修复音频遥测对齐，再单独处理采样率切换和 worker 故障传播。低音覆盖用不放宽的误差阈值验证，分开记录 44.1／48 kHz、窗口、噪声、纯音和缺基频。
3. 先统一五线谱有效八度和音符拼写，再单独处理基准音选择器和科学默认目标。跨端视觉与交互验收覆盖窄屏、横屏、长翻译、字号放大及读屏。
4. 以通过调用链和原生设备验证的范围更新矩阵与 README。独立补上 Android 正式签名、平台编解码和部署验证。

### 分支状态补记（2026-12-02）

初始审计时当前分支名为 `main`。审计修复期间误创建了同名旧分支 `feature/rollback`；现已将其提交并入 `main` 后删除该本地分支。旧探索分支仍为 `archive/deprecated-main`。后续修复直接在 `main` 进行。

### 历史脚手架

`git show e58c406:lib/main.dart` 的第 22–35 行只创建一个带调音图标和 “Phase 2: Architectural Foundation Ready” 文本的页面。历史快照通过三道门禁只能证明当时的骨架和 4 个测试。本文所有当前产品发现均以 `main` 工作区为依据。

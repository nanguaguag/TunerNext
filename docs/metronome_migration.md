# Android 节拍器迁移与验收记录

2026-12-24，Android 节拍器六阶段代码随[提交 `5569f2f`](https://github.com/nanguaguag/TunerNext/commit/5569f2f68e9b976d27bd85c8dc1f5b4b55a15426) 推送到 `main`，并完成模拟器对照和[首轮真机验收](metronome_device_verification.md)。本次迁移以 [Metronome](https://codeberg.org/thetwom/metronome) 6.2.0（`50e6f99`）为只读参考，起点为 tuner_flutter 的 `3c02e9a`。节拍器功能在 `v1.0.1` 标签之后加入。

下表汇总当前状态。各阶段正文按当时的测试环境和结果保留，早期的「未在真机安装」仅适用于对应构建。

| 阶段 | 原版代码入口 | 交付及独立验收 |
| --- | --- | --- |
| 1 前台编辑并循环练习（已交付） | MetronomeScreen、WidgetVisualTicks、WidgetSpeed、WidgetRhythm、RhythmDialog、NoteDatabase、FlattenedNoteLists、TapInEvaluator | Android 根导航进入节拍器，释放调音麦克风，编辑多行节奏、试听、保存、调整速度与拍点、播放并回到调音。用 PCM 测试验证时序、叠音、休止与变速，用 Widget 测试验证入口、编辑、取消、持久化与生命周期。 |
| 2 练习效果链（已交付） | MixerEffectList、WidgetAddEffect、各 Effect 和 Dialog、C++ Effects | 保留效果顺序、启停、增删与参数。覆盖随机静音、音量、按循环变速、自动停止、点按启动、秒表。用固定随机输入、拍数和时间边界验证输出与 UI。 |
| 3 场景库（已交付） | Scene、SceneList、SceneIO、ScenesScreen、WidgetScene、SceneControls | 保存和另存、加载与切换、重命名、排序、多选、删除撤销、归档、导入导出与分享。用原版文件双向往返，覆盖损坏文件和重复标识。 |
| 4 自定义音色库（已交付） | SoundBankScreen、SoundBankEditor、SoundRecord、AudioDecoder、WaveIO | 音色库管理、内置音、静音、正弦波、外部音频解码与试听、音量和振动时长。验证持久化、重采样及缺失文件降级。 |
| 5 系统播放与反馈（已交付） | PlayerService、MetronomePlayer、PlayerController、VibratingNote、SettingsDataStore、PreferencesScreen | Android 媒体会话、前台服务、通知控制、音频焦点、断连保护、振动和视觉延迟，以及常亮、锁屏显示、外观、语言和重置。模拟器覆盖息屏与模拟来电。真机覆盖蓝牙后台播放、系统暂停与恢复、振动请求及麦克风交接。耳机断连仍待实测。 |
| 6 全量对照（代码、模拟器对照与首轮真机验收完成） | MainGraph、PreferenceGraph、UIDataStore、WidgetManager、原版 mixer tests | 核对 25 条页面与弹窗路由的横竖屏表现，修复读屏、旋转输入、布局、配置恢复和播放中断问题。验证归档互通、一小时数字时序和 AudioTrack 排队时长。物理输出延迟与长期抖动仍待测量。 |

节拍器使用宿主主题和语言，Android 以外的平台保留原调音界面。第 1 阶段的前台播放限制已在第 5 阶段解除。Android 正式练习可在后台和息屏时继续，切回调音时停止。冷启动恢复上次保存的练习参数，不自动开声。与原版 Oboe 的时延和抖动须单独实测，不能由 PCM 数学测试推断。

## 第 1 阶段交接

第 1 阶段接入了 Android 前台练习流程。以下保留当时的功能与验收记录。

1. 在底部打开「节拍器」。首次进入采用四分音符、100 BPM 和木块音。转动速度轮、点按箭头、输入 BPM 或连续点按定速都可以调速。点击等号左侧的音符可切换每拍的时值。设置中可调整步长、范围、灵敏度和拍点显示。
2. 点「节奏」打开全屏编辑器。选择打击乐音色或休止符，设置音量、四分到十六分音符以及普通、三连或五连音。长按进入多选，拖动音符调整位置。可以增删音符和整行，撤销删行或重置。
3. 编辑器播放按钮使用当前草稿，保存后替换练习节奏，关闭或系统返回时丢弃草稿。各行同时起拍，较短的行等待最长行结束后一起循环。播放时可以直接调速。返回「调音」时仅恢复进入前运行的采集管道。

### 代码与验证

- `lib/main.dart` → `PracticeTabs` → `MetronomeScreen`、`RhythmEditor` → `MetronomeController`。练习参数、布局和已保存的节奏写入 `metronome.practice.v1`。宿主提供的 16 种语言各有 42 条节拍器文案。
- `MetronomePlayer` 在 Dart isolate 中调用 `MetronomeMixer`。起音按绝对采样帧取整。每块 960 帧的浮点单声道 PCM 经 MethodChannel 送到 Android `MetronomeOutput`，由 AudioTrack 播放并返回播放头位置。显示更新受设备播放头报告频率影响。
- `test/unit/metronome_test.dart` 和 `test/widget/metronome_test.dart` 共 15 项通过。覆盖点按防抖与重置、分数帧边界、叠音、休止、实时变速、音色解码、横竖屏、拖动、多选音量、320 × 568 屏幕删行撤销、播放指针、配置损坏恢复、后台停止与播放失败重试。
- `integration_test/metronome_test.dart` 在 API 34 模拟器通过。用独立包名 `de.moekadu.tuner_flutter.metrocheck` 运行同一份 Dart 和 Kotlin 代码，模拟麦克风输入，使用实际调音 DSP 和 Android AudioTrack。检查播放头推进、编辑中改变节奏和取消、快速启停、Tab 切换和系统返回。另在模拟器核对了主界面和多选编辑器的深色模式截图。
- 本次 `dart format --output=none --set-exit-if-changed .` 检查 279 个文件，无需格式化。`flutter analyze` 无问题，`flutter test` 全部 770 项通过。`flutter build apk --debug --no-pub` 使用原工程包名构建成功，APK 中的 55 个 SVG 与 7 个 WAV 已逐个核对。

真机未允许安装独立测试包，未替换原有应用。尚未实测真机录音恢复、扬声器或蓝牙听感、音频延迟及长时间抖动。截图仅用于复核上述界面，完整的视觉对照留在第 6 阶段。

## 第 2 阶段第一项 · 随机静音

在「节拍器」底部点「添加效果」→「随机静音」。默认静音概率 50%，从第 1 次循环开始。滑块每次调节 5%，范围 0% 到 100%。起始循环须为 1 到 2147483647 的整数。确认后点卡片可修改参数，开关控制启用状态，右侧菜单可折叠、展开、移动或删除。可以添加多个效果，横屏时卡片按顺序排入较短的一列。

快速验收时可将概率设为 100%，起始循环设为 3，再开始播放。前两轮有声，徽标依次显示 2 和 1。第 3 轮起徽标变成圆点，后续音符静音，节奏指针继续运行。关闭开关后下一个尚未混音的音符恢复发声。每轮按最长的节奏行计算，同拍多行的音符独立判定。单音试听不受影响。

### 调用链与状态

- 对照原版 `AddWidgetDialog`、`RandomMuteDialog`、`WidgetRandomMute`、`WidgetContainer`、`RandomMuteEffect` 和 C++ `Effects.cpp`、`MetronomeMixer.cpp`。Flutter 从 `AddEffectButton` 和 `RandomMuteCard` 进入 `MetronomeController`，经 `Score.mutes` 把按卡片排序的效果传给 `MetronomePlayer` 的混音 isolate。
- `MetronomeMixer` 在音符起音时决定是否加入混音，保留此前发声的尾音。后续效果跳过已静音的音符。播放中新增或重新启用的效果从下一个参与处理的音符所在轮起算。修改已有参数保留起算轮。播放头按实际输出帧消费循环边界，参数变化和删除无需等待下一次起音才更新徽标。
- `metronome.practice.v1` 新增 `mutes`，支持旧版没有效果的配置。保存效果标识、开关、参数、面板顺序和折叠状态。重新播放从头计数。宿主的 16 种语言各有 51 条节拍器文案。

### 验收记录

- 新增 6 项混音单测和 5 项 Widget 测试。覆盖固定随机输入、同拍音符、跨块起音、最长行循环、效果叠加、重新启用、试听和尾音、播放头滞后时修改及删除、旧配置、取消与输入校验、窄屏长数字、横屏键盘和多卡片恢复。
- API 34 只读模拟器使用独立包名 `de.moekadu.tuner_flutter.metrocheck` 运行 `integration_test/metronome_test.dart` 通过。真实 AudioTrack 播放中添加效果，检查倒计时归零、快速关开重置、关闭后清除状态，以及调速、节奏编辑、调音切换与快速启停。麦克风输入为模拟信号。另在模拟器复核中文深色模式的效果选择、参数弹窗、展开和折叠卡片、开关与横屏双列。
- `dart format --output=none --set-exit-if-changed .` 检查 282 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 781 项通过，`git diff --check` 通过。
- `flutter build apk --debug --no-pub` 成功。产物位于 `build/app/outputs/flutter-apk/app-debug.apk`，包名为 `de.moekadu.tuner_flutter`。核对了调试内核中的随机静音入口，57 个 SVG 的路径与 7 个 WAV 均对应原版资源，APK 内文件与工作区一致。构建工具提示 SDK XML 读取器支持至版本 3，遇到版本 4，未阻塞构建。

## 第 2 阶段第二项 · 音量

在「节拍器」点「添加效果」→「音量」，直接添加一张已开启、音量为 100% 的卡片。拖动卡片滑块可实时调整音量。点标题打开编辑弹窗，确认才应用修改，取消或返回保留原值。关闭开关后，卡片上的滑块停用，可以在弹窗中预设下次启用的音量。右侧菜单支持折叠、展开、移动与删除，折叠后仍显示百分比。

原版 `MainGraph.kt` 直接添加音量效果，`WidgetVolume.kt` 与 `VolumeEffectDialog.kt` 分别负责实时调节和确认式编辑。Flutter 两处共用连续滑块，只有显示百分比时才取整。原版 `MetronomePlayer.kt` 的 `volumeScaling()` 将已启用的音量值相乘，`MetronomeMixer.cpp` 的 `mix_audio` 在混音时应用系数。两张 50% 的卡片会让每个音符的振幅变为原来的 25%，不改动节奏编辑器里的单音音量。

`VolumeCard` → `MetronomeController.volumeScaling` → `MetronomePlayer.setVolume` → `MetronomeMixer.render`。拖动滑块只向音频 isolate 发送一个数值，每块 PCM 都会对已发声的尾音和新音符应用当前系数。单音试听也使用这个系数。音量降到零仍推进节拍与随机静音计数。配置沿用 `metronome.practice.v1`，新增可选的 `volumes`，与随机静音共用效果编号和面板顺序。

### 验收记录

- `test/unit/volume_effect_test.dart` 的 5 项测试覆盖小数精度、无效参数、多卡片连乘、叠音限幅前的增益、跨块尾音、零音量时的随机静音与单音试听。
- `test/widget/metronome_test.dart` 新增 4 项交互测试，覆盖直接添加、拖动、百分比宽度、弹窗取消和确认、开关、折叠、排序、删除、恢复与随机静音共存。
- `integration_test/metronome_test.dart` 在 API 34 只读模拟器上通过。使用独立包名 `de.moekadu.tuner_flutter.metrocheck`，已核对副本的 Dart、Kotlin 和集成测试源码与主工程一致。通过界面在播放中添加音量卡片，调至 50% 后归零，确认 AudioTrack 播放头继续推进，随机静音状态保持，关闭音量效果后总增益恢复为 1。切回调音时使用模拟麦克风输入。
- 在独立副本中临时记录写入 AudioTrack 的 PCM 峰值。用 60 BPM、四分音符木块音，每拍统计 48000 帧。两张卡片从 100% 开始，依次将第一张调至 50%、第二张调至 50%、第二张归零、停用第二张、删除第一张。连续六拍实测相对峰值为 `[1, 0.5, 0.25, 0, 0.5, 1]`，与预期完全一致。测量代码未进入主工程。该结果只覆盖数字信号，未测真机扬声器和蓝牙输出。
- 16 种语言各有 53 条节拍器文案。模拟器另行验证了中文深色模式的添加入口、弹窗确认、折叠后的百分比、停用后的滑块和横屏双列，并复核四张截图。
- `dart format --output=none --set-exit-if-changed .` 检查 287 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 790 项通过，`git diff --check` 通过。
- 主工程 `flutter build apk --debug --no-pub` 成功。已核对调试内核中的音量入口、弹窗及增益符号，57 个 SVG 和 7 个 WAV 与工作区一致，矢量路径及音频内容与源仓库一致。构建仍有 SDK XML 版本 3 与 4 的兼容提示。
- 本次调试包为 `build/app/outputs/flutter-apk/app-debug.apk`，包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `b71377e31a2054a81413df5ea33a92bb708d70fb75501a0e1c27f09cde372325`。未替换手机上的应用。

## 第 2 阶段第三项 · 速度变化

在「节拍器」点「添加效果」→「更改 bpm」。调节量为正时加速，为负时减速。默认每次循环增加一个全局步长，目标为设置中的最高速度。可以用逗号或小数点输入小数。循环间隔必须为 1 到 2147483647 的整数。调节量与全局步长不匹配、目标超出范围时会提示，仍可确认。点卡片可编辑，开关可停用，菜单支持折叠、移动和删除。

快速验收可用初始的单个四分音符，将速度设为 100 BPM，调节量设为 −5，每 4 次循环调节一次，目标为 95 BPM。前四拍的徽标从 4 递减到 1，第五拍起速度轮显示 95 BPM 并出现到限图标。勾选「到达限制后停止播放」时，再以 95 BPM 播完四拍后停止。未勾选时保持 95 BPM。再次播放从当前速度重新计数。

### 调用链与边界

- 对照上游 `50e6f99` 的 `AddWidgetDialog`、`ModifySpeedEffectDialog`、`WidgetModifyBpm`、`OboeMetronomeAdapter`、`Effects.cpp` 和 `MetronomeMixer.cpp`。该版本只在新循环起点变速，循环中保持匀速。图标使用原版 `ic_ramp` 和 `ic_limit_reached`，转换 SVG 时移除了 `ic_ramp` 路径中的重复空指令 `l`。
- `AddEffectButton` 和 `SpeedEffectCard` 通过 `MetronomeController` 将 `Score.speeds` 按卡片顺序传入 `MetronomePlayer`。配置沿用 `metronome.practice.v1`，新增可选的 `speeds`。保留参数、启停、排序、折叠和最后播放到的速度。单音试听跳过变速和停播。
- `MetronomeMixer` 按最长节奏行计算循环，休止与静音仍计数。每个效果从启用后实际处理的第一个音符所在循环起算。编辑与排序沿用上次变速的循环，关闭再开启则重计。到限停播时不再触发新音符，已有尾音播放完毕后关闭 AudioTrack。
- 先将目标限制在全局范围内。目标落在两个可用步长之间时，加速取不超过目标的最高一档，减速取不低于目标的最低一档。调节量为零或目标与变速方向相反时不改变速度。原版 C++ 使用带符号的步长计算容差，负步长在目标处可能判定为越界。Flutter 直接比较量化后的速度和可达目标，减速也能正确停播。
- 调速时保留循环边界的小数帧，速度轮、拍点、节奏指针和徽标按 AudioTrack 播放头切换。手动调速带版本号，旧播放报告不会覆盖新指令。编辑节奏或效果也不会把预先混好的速度退回到界面旧值。修改全局速度范围时使用确认当下的速度。

### 验收记录

- `test/unit/speed_effect_test.dart` 新增 9 项测试，覆盖步长与目标、升降速、按最长行计数、效果顺序、休止、跨块计时、延迟播放头、手动调速、停播与尾音。其中连续 300 次起音逐帧核对，使用八分音符为拍单位、十六分三连音和每块 733 帧。
- `test/widget/metronome_test.dart` 新增 6 项交互测试，覆盖默认值、错误与提示、确认和取消、实时速度、到限徽标、修改全局范围、禁用和删除、横屏键盘、窄屏十位数倒计时及混合卡片恢复。16 种语言各有 65 条节拍器文案。
- 在 API 34 只读模拟器的独立包 `de.moekadu.tuner_flutter.metrocheck` 中运行 `integration_test/metronome_test.dart`。通过界面在播放中添加效果，从 101 BPM 经 111 BPM 到达并保持 121 BPM，编辑为减速至 101 BPM 后自动停止，随后重新播放并切回调音。麦克风输入为模拟信号。
- 另在临时副本记录送入 AudioTrack 的木块音 PCM，复核中文深色模式下的效果选择、参数弹窗、倒计时和到限状态。上述 100 → 95 BPM 示例以首次起音为零点，48 kHz 下实测起音帧为 `[0, 28800, 57600, 86400, 115200, 145516, 175832, 206147]`，逐个与理论值相符，没有第九次起音。测量代码未进入主工程。
- 最后一次模拟器集成测试通过，副本的 Dart、Kotlin 和集成测试文件均与主工程一致。`dart format --output=none --set-exit-if-changed .` 检查 290 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 805 项通过，`git diff --check` 通过。
- 主工程 `flutter build apk --debug --no-pub` 成功。核对了调试内核中的速度卡片、设置与混音符号，APK 内 59 个 SVG 和 7 个 WAV 与工作区一致。包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `de3ec29c13c4285213aa5d8190131b3540bff3101a7d2f5e1785d744a0837d3c`。未在真机安装。

## 第 2 阶段第四项 · 自动停止

在「节拍器」点「添加效果」→「停止播放」。数字输入框自动获得焦点，默认 16 次循环。可清空重填，范围为 1 到 2147483647。确认后可点卡片修改次数，也可通过开关停用，通过菜单折叠、展开、移动或删除。折叠后仍显示「停止播放」标题和播放中的剩余次数。

快速验收时，在第一行放两个四分音符，第二行放一个四分音符。将停止前的循环数设为 3。每两拍计一次循环，徽标依次显示 3、2、1，六拍后停止。再次播放从 3 重新计数。若同时启用多张停止卡片或速度变化的到限停播，先满足的停止条件生效。

### 调用链与边界

- 对照上游 `50e6f99` 的 `AddWidgetDialog`、`StopPlaybackEffectDialog`、`WidgetStopPlayback`、`StopPlaybackEffect` 和 `Effects.cpp` 中的 `StopNotelistEffect`。原版以 `Long` 保存参数，弹窗用 `toIntOrNull` 校验。图标取自 `ic_stop.xml`。随机静音和停止播放共用正整数输入框与倒计时布局。
- `StopPlaybackCard` → `MetronomeController` → `Score.stops` → `MetronomePlayer` → `MetronomeMixer`。配置沿用 `metronome.practice.v1`，新增可选的 `stops`。只保存参数、启停、顺序与折叠状态，重新播放不沿用上一次的剩余次数。
- 每张卡片从启用后首次处理音符的所在循环起算。休止、随机静音和零音量仍计数，单音试听不计。修改次数或移动卡片时保留起始循环。与原版一致，若修改时目标边界已经过去，不会补停。可把次数延长到未来的边界，或关闭再开启以重新计数。
- 混音器在目标循环结束时阻止下一次起音和变速，保留已发声的尾音。倒计时按 AudioTrack 播放头更新，抵达停止帧时显示 0，节奏指针停在上一拍。尾音播放完毕后清除播放状态。

### 验收记录

- `test/unit/stop_playback_test.dart` 新增 9 项测试，覆盖上下限与序列化、最长行、休止、静音、零增益、单音试听、跨块尾音、多卡片、播放中增删改与快速关开、过期目标、手动调速、节奏修改和变速停播竞争。
- `test/widget/metronome_test.dart` 新增 5 项测试，覆盖自动聚焦、清空和输入校验、确认和取消、开关和编辑、倒计时归零、折叠、移动、删除、混合效果恢复、窄屏十位数徽标和横屏键盘。
- API 34 只读模拟器通过 `integration_test/metronome_test.dart`。使用独立包名 `de.moekadu.tuner_flutter.metrocheck`，模拟麦克风输入。通过界面添加停止效果，核对 AudioTrack 播放头报告的倒计时为 `[3, 2, 1, 0]`，单音循环只经过拍号 `[0, 1, 2]`，再次播放从 3 重新计数，停用后可继续播放并切回调音。
- 在临时副本中按上面的双行节奏播放 3 次，每轮加 20 BPM，目标为 180 BPM。三轮实际使用 100、120、140 BPM。以首个非零样本为零点，送入 AudioTrack 的 48 kHz PCM 起音帧为 `[0, 28800, 57600, 81600, 105600, 126171]`，逐个符合理论值。没有第七次起音，停播后保持 140 BPM。已复核中文深色模式的弹窗、播放中和停止后界面。测量代码未进入主工程。
- `dart format --output=none --set-exit-if-changed .` 检查 294 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 819 项通过，`git diff --check` 通过。16 种语言各有 68 条节拍器文案。
- 主工程 `flutter build apk --debug --no-pub` 成功。核对了调试内核中的停止卡片、参数弹窗和混音符号，60 个 SVG 和 7 个 WAV 均与工作区一致。包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `ddb117d853322475a5b108da763fdafcf54398d91b4154926664a7851da7ab33`。构建仍有 SDK XML 读取器版本 3 与 4 的兼容提示，未在真机安装。

## 第 2 阶段第五项 · 点按启动

在「节拍器」底部点「添加效果」→「点按定速」，直接加入一张点按卡片。默认只定速，在卡片右上角的「设置」中开启「自动开始」即可指定启动次数，默认 3 次。有效范围为 1 到 2147483647。关闭自动开始时沿用上次确认的次数。卡片可以独立添加、移动、删除，速度轮的点按区仍然只负责定速。

以 500 毫秒间隔连续点按 3 次。前两次依次提示还需 2 次和 1 次，第 3 次按下时以 120 BPM 启动。再继续点按可以校准下一拍。播放中开始的一组点按只调速和对拍，中途手动停止也不会触发自动重播。

- 对照 `AddWidgetDialog`、`WidgetTapIn`、`TapInDialog` 和 `TapInEvaluator`。沿用原版 `touch_triple_24px` 图标和主题第三色。上游设置弹窗误用「随机静音」标题，Flutter 版显示「点按定速」。
- `TapInCard` → `TapTempo` → `MetronomeController` → `MetronomePlayer`。每张卡片独立记录按下时刻，忽略不足 50 毫秒的抖动。估速保留最近 100 次采样，启动计数单独累计，超过 100 的设置也能生效。间隔突变或超时后重新计数。
- 需要多次点按时，倒数第二次按下会预载音色、启动混音 isolate 并打开 AudioTrack。最后一次按下才发送当前节奏和速度，从第 0 帧开始混音。超时、删除卡片、切回调音或应用进入后台都会取消待启动的播放。已开始播放的音轨不受点按计时器影响。
- `test/unit/tap_in_test.dart` 和 `test/widget/metronome_test.dart` 覆盖输入校验、取消、保留次数、单次启动、按下即启动、超时边界、继续校准、多卡片顺序、切换标签及后台恢复。该项完成时全量 825 项测试通过。

## 第 2 阶段第六项 · 秒表

点「添加效果」→「秒表」，默认显示秒数，每秒更新一次。点卡片可分别选择「显示时间」「以小节计数」「以节拍计数」。时间间隔从 0.1 秒到 1.0 秒，每档 0.1 秒。折叠后优先显示秒数，关闭时间时可显示拍数。停用卡片只隐藏读数，重新启用时继续显示本次播放的进度。

- 对照 `WidgetStopwatch`、`StopwatchEffectDialog`、`MetronomePlayer` 和 `PlayerControllerExtensions.setCurrentBeat`。沿用 `timer_24px` 图标。时间按播放头帧数向下取整到所选间隔。第一拍显示 1，第一轮小节号显示 0。每轮按最长节奏行计算，行内按当前每拍时值计数。最后一拍不足整拍时，下一轮首拍仍独立计数。
- `MetronomeMixer` 在混音时间线上记录拍点。AudioTrack 的播放头到达对应帧后，`Playhead.reading` 经 `MetronomeController.reading` 更新 `StopwatchCard`。静音、休止和零音量继续计时。停止后保留最后读数，尾音和单音试听不会额外计拍。再次开始播放时清零。
- 两种新卡片的参数和位置存入 `metronome.practice.v1`，新增可选字段 `tapIns` 和 `stopwatches`。旧配置可继续加载。点按历史、待启动状态和秒表读数不写入磁盘。编辑和移动这两种卡片不会重排正在播放的音符。
- `test/unit/stopwatch_effect_test.dart` 的 8 项测试覆盖间隔取整、分数帧、非整拍小节、休止、改变每拍时值、在线修改节奏、点按对拍和变速停播。`test/widget/metronome_test.dart` 覆盖勾选项、滑块、确认与取消、折叠优先级、窄屏长数字、多卡片恢复和停播后读数。联动测试还发现重复使用同一不可变音符会造成预览组件键冲突，现仅在拖动排序时使用音符身份作为键。

## 第 2 阶段联动验收

1. 在 API 34 只读模拟器用独立包名 `de.moekadu.tuner_flutter.metrocheck` 运行 `integration_test/metronome_test.dart`。原有调音与节拍器切换流程、六种效果联合播放流程均通过。前者使用模拟麦克风，后者由 Android AudioTrack 实际报告播放位置。
2. 两行节奏分别放两个和一个四分音符。点按 3 次以 120 BPM 启动，音量 50%，每轮加 30 BPM，第三轮起 100% 静音，三轮后停止。播放头依次报告 120、150、180 BPM，静音倒计时为 `[2, 1, 0]`，停播倒计时为 `[3, 2, 1, 0]`。三轮共 118400 帧，秒表以 0.1 秒为单位显示 2.4 秒、小节号 2、共 6 拍。
3. 在临时副本记录送入 AudioTrack 的 PCM。预热后放弃启动的那次写入 0 帧。正式播放中以第一个非零样本为起点，四次可闻起音相对帧为 `[0, 24000, 48000, 67200]`。音符音量为 0.01，双行叠音和单音的峰值分别为 0.01 与 0.005。最后两拍无声，计拍继续。已核对中文深色模式的效果列表、两个弹窗、播放中和停播后界面。测量代码只存在于临时副本。

### 阶段结束检查

- `dart format --output=none --set-exit-if-changed .` 检查 300 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 838 项通过，`git diff --check` 通过。另有 2 项 Android 集成测试通过。
- 16 种语言均有 82 条节拍器文案。两个新 SVG 的路径与原版 VectorDrawable 一致。主工程 `flutter build apk --debug --no-pub` 构建成功，APK 内 62 个 SVG 和 7 个 WAV 与工作区逐个一致。包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `21deb98a2077818551bbb014ae09b8e23d53bda11f32f30d31f39d82778f6dbd`。

## 第 3 阶段 · 场景库

### 用户流程

- 从「节拍器」的「场景」卡片保存当前练习，点卡片进入列表。已关联场景时，菜单提供「新建」「保存」「另存为」。新建解除关联并保留当前练习。速度、拍单位、节奏或效果有改动时，标题变为斜体并带星号。单独移动场景卡片、折叠面板或更换视觉样式不触发星号。
- 点列表行载入场景。停止时保持静音，播放中切换或重选会从目标节奏的第一拍重新开始。底部可切换上一项、下一项、播放和暂停。详细视图显示拍单位、速度、多行谱和播放位置，紧凑视图保留名称与速度。场景页的节拍动画可跟随主页面，也可单独设置。
- 行菜单支持重命名、复制和删除。长按进入多选，向上或向下移动会保持选中项的相对顺序。返回键优先退出多选。顶部菜单可删除、分享或保存选中项，未选中时作用于全部场景。删除后可撤销，期间新导入的场景和其他场景上的修改会保留。
- 原版的归档操作对应「保存场景到文件」，默认文件名为 `metronome.txt`。从文件加载会追加场景，重复导入分配新的本地标识。分享通过 Android 系统面板提供 `metronome-scenes.txt`。从其他应用打开或分享场景文件也可以导入。冷启动进入场景库时等到返回调音页才启动麦克风。

### 状态与文件边界

- `MetronomeScreen` 和 `ScenesScreen` 共用 `MetronomeController`。保存时由 `snapshot()` 捕获 `PracticeSnapshot`，包含多行节奏、BPM、拍单位、六种效果及面板布局。命名对话框打开后继续变速不改变已捕获的快照。场景库、关联标识、当前未保存的练习和列表显示偏好一起写入 `metronome.practice.v1`，旧配置可继续读取。
- `selectScene` 使旧播放回调和未完成的点按序列失效，经 `_restore` 重建面板与效果，再按之前的播放状态启动 `MetronomePlayer`。导入时分别保留原版混音顺序和面板顺序。速度上下限和步长沿用当前全局设置，例如步长为 1 时载入 123.5 BPM 会按原版规则取到 124 BPM，归档内的原值仍然保留。
- `SceneFiles` 负责系统文件选择、保存和分享。`IncomingTextFile` 识别 Android 打开文件事件中的场景头，`PracticeTabsState.importScenes` 复用当前场景库。文件选择器和外部打开使用同一套 `SceneIO`。解析完整文件后才追加，损坏的后续条目不会导致前半部分被导入。导入期间如正在编辑节奏，保留编辑页。
- 导出采用 Metronome 6.2.0 的 50 字符版本头、UTF-8 JSON 和三位小数音量。可读取 5.x 起的 Scene2 结构，也有 3.x、4.x 定宽记录测试。按效果类型和出现次序重建外部标识关联，覆盖有符号 64 位标识和重复标识。对损坏的音符时值和越界音量采取整份拒绝，原版部分字段会回退到默认值。外部打开沿用宿主 2 MiB 限制。

### 验收记录

1. `test/unit/metronome_scene_io_test.dart` 7 项、`test/widget/metronome_scenes_test.dart` 13 项，另在 `test/widget/incoming_file_import_test.dart` 增加冷启动、运行中重复导入、损坏文件、编辑中导入和返回导航测试。覆盖六种效果、九种时值、六种鼓音和休止符、重复标识、旧格式、快照隔离、播放切换、中文窄屏菜单和撤销。
2. 用上游 `50e6f99` 的 Kotlin `SceneIO`、Scene、音符和效果类在 JVM 生成 `test/fixtures/metronome/scenes-6.2.0.txt`。Flutter 读入并导出，Kotlin 读取导出文件并生成 `scenes-6.2.0-roundtrip.txt`，Flutter 再次导出与首次导出逐字节相同。JVM 验证保留了原版组件的序列化字段，省略 Compose 绘制和 Android 界面依赖，未运行完整上游 Android 应用。
3. Android API 34 只读模拟器使用独立包名 `de.moekadu.tuner_flutter.metrocheck`，3 项集成测试全部通过。新增用例从保存对话框进入场景库，验证 AudioTrack 播放头从 100 切换至 150 BPM，目标节奏从第 0 拍开始，倒计时依次为 3、2、1、0，结束后位置标记消失。
4. 模拟器复核了中文深色界面、冷启动 ACTION_VIEW、运行中 ACTION_SEND、重启恢复、系统文件选择器保存和回读。选中两项生成的下载文件、系统分享附件和 Dart 导出逐字节相同，Kotlin 成功读回 2 个场景和 6 个效果。系统分享面板打开后取消，未向外发送。真机和第三方接收端尚未测试。
5. `dart format --output=none --set-exit-if-changed .` 检查 308 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 859 项通过，`git diff --check` 通过。16 种语言均有 103 条节拍器文案，新增 12 个 SVG 的路径与原版一致。主工程调试 APK 构建成功，包内 74 个 SVG 和 7 个 WAV 与工作区逐个一致。包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `929a31233b73ecf997804406ac3c0c72827e87d897b070cc1b8170334b00902c`。

## 第 4 阶段 · 自定义音色库

### 用户流程

- 在「节拍器 → 设置 → 音色」查看当前音色库。点按一行立即选用。内置「打击乐器」和「正弦波」只读，可从右侧复制。右下角加号以打击乐器为起点新建音色库。新建或复制后仍保留之前的选择，编辑当前库并保存会更新正在使用的音色。
- 自定义库支持改名、编辑、复制、删除、撤销和长按多选排序。顶部删除操作针对所选库，未选择时针对全部自定义库。删除当前库后回到默认打击乐器。撤销会保留期间新建的库和后续主动选择。预设与自定义分组可分别折叠。
- 编辑器提供底鼓、军鼓、鼓棒、木块、响棒、踩镲和休止七个位置。每行可打开音频文件、选择六种内置音之一、配置正弦波或设为休止。正弦波频率为 20 至 20000 Hz，时长大于 0 秒且不超过 2 秒。每行的音量和振动时长分别保存，更换来源时沿用这两个值。振动时长以毫秒计，设备振动由第 5 阶段接入。
- 每行播放按钮可试听未保存的音色，再点停止。试听使用该位置的音量，跳过练习效果。正在练习时开始试听会停止练习，避免两个音频输出同时写入。返回放弃草稿。音色库为所有场景共享，切换场景不会更换音色库。

### 数据、解码与播放

- `SoundBankPreference` → `SoundBanksScreen` → `SoundBankEditor` → `SoundLibrary`。独立的 `metronome.sounds.v1` 保存自定义库、选用标识和分组状态。两个内置库的频率、时长、映射和默认振动时长取自上游 `SoundsDataStore` 和 `SoundBank`。音色选择和场景快照独立保存。
- `SoundFiles` 通过系统文件选择器取得音频，`AudioFileLoader.decodeMetronomeSound` 调用 Android `MediaExtractor` 和 `MediaCodec`，支持本地路径和内容 URI。声道取平均，解码到超过 5 秒时提前结束，保留超出边界的信息用于提示截短。原有调音器离线分析仍可读取完整音频。
- `SoundSamples.prepare` 在独立 isolate 中将前 5 秒内的样本转换为 48 kHz。采用加窗 sinc 插值，降采样时先限带，按原版规则向上取整输出帧数。使用宿主 `WaveWriter` 写入应用私有目录 `imported-sounds` 的单声道浮点 WAV。只保存相对文件标识，原始文件移走后仍可播放。复制共享同一文件，退出编辑器清理放弃的导入，离开库页面后再清理没有引用且已过撤销窗口的样本。
- `SoundLibrary` 缓存内置样本。正弦波采用原版 2 ms 起音和 20 ms 收尾的余弦包络。文件加载失败时提示受影响的音符，并将该位置静音，其余位置继续播放。切换时整组样本准备好后才通过 `MetronomePlayer.setBank` 发送到混音 isolate，过期读取会被丢弃。`MetronomeMixer` 仅对后续起音使用新映射，保持已有尾音、节拍和效果计数。

### 验收记录

1. `test/unit/metronome_sound_test.dart` 11 项测试覆盖七个位置、参数边界、包络、采样点数、抗混叠、截短边界、文件损坏、快照恢复、复制共享、撤销和切换竞态。`test/widget/metronome_sounds_test.dart` 9 项覆盖设置入口、列表和编辑器操作、试听、取消导入、中文窄屏与横屏键盘。
2. Android API 34 只读模拟器使用独立包名 `de.moekadu.tuner_flutter.metrocheck`。通过系统选择器打开由原版鼓棒样本转换并补静音至 6 秒的 44.1 kHz 双声道 FLAC。编辑器提示截短至 5 秒，私有文件实测为 48 kHz、单声道、32 位浮点、240000 帧。与 FFmpeg 独立转换结果的样本相关系数为 0.999999986，此数值仅针对该测试样本。
3. 在模拟器试听后保存文件映射、50% 音量、125 ms 振动时长和另一位置的 440 Hz 正弦波。强制停止应用并重启后检查选中项和参数。临时移走私有样本时界面指出底鼓加载失败，放回文件并再次选择后恢复。未在真机测试，未测量扬声器、蓝牙延迟或振动效果。
4. `integration_test/metronome_test.dart` 的 4 项 Android 测试全部通过。新增用例逐样本核对 Android 解码的鼓棒 WAV，验证删除原始文件后仍可试听、实际播放中切换音色库保持播放头连续、私有文件缺失时仅对应位置降级。
5. `dart format --output=none --set-exit-if-changed .` 检查 316 个文件，0 个变更。`flutter analyze` 无问题，`flutter test` 全部 879 项通过，`git diff --check` 通过。16 种语言各有 121 条节拍器文案，6 个新增 SVG 路径与原版一致。主工程 `flutter build apk --debug --no-pub` 构建成功，包内 80 个 SVG 和 7 个 WAV 与工作区一致。包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `7a5f4c42ebea515b366504444291ab4171fd87dbeb34032beb77d8359d3a65b9`。

## 第 5 阶段 · 系统播放与反馈

### 用户流程

- 从「节拍器」开始练习，回到桌面或关闭屏幕时继续播放。系统媒体控件显示当前速度，可暂停、继续或停止，点通知可返回应用。暂停后再次播放沿用当前速度，从节奏第一拍重新开始。系统暂停的会话最多保留 10 分钟。单音试听和点按预热不启动媒体服务。
- 临时失去音频焦点时暂停，重新取得焦点后恢复。用户主动暂停后不会因焦点变化自动开声。永久失去焦点、当前耳机断连或收到 Android 音频即将外放的广播时停止。切回「调音」或从最近任务移除应用也会结束会话。
- 在「节拍器 → 设置」调整「视觉效果延迟」。有振动硬件时可开启「播放音符时振动」，再调整「振动力度」和「振动延迟」。两项延迟各自可调 −200 至 +200 ms，负值提前，正值延后，默认均为 0。振动默认关闭，力度范围为 0% 至 100%，默认 50%。参数在播放中生效，保存在 `metronome.practice.v1` 的 `feedback` 中，不随场景切换或导出。
- 语言、外观、保持屏幕打开和锁屏上显示与调音页共用 `AppPreferences`。在节拍器设置中确认重置会恢复外观、屏幕选项、反馈、速度范围和步长，并选用默认打击乐器。常亮按原版重置为关闭，宿主首次启动的默认值仍为开启。保留语言、练习节奏、效果、场景、自定义音色库及调音校准。「关于」展示版本、采样率、AudioTrack、播放时的排队时长和上游链接。排队时长仅表示尚未消费的 PCM 数据量。

### 播放与反馈调用链

- `PracticeTabs` → `MetronomeController` → `MetronomeTransport` → `MetronomeService`。原版使用 Media3，移植版使用 Android 自带的 MediaSession、MediaStyle 通知和非导出的 mediaPlayback 前台服务。服务负责媒体命令、音频焦点和播放期间的局部唤醒锁，播放编号用于忽略旧命令。Flutter 混音 isolate 仍经 `MetronomeOutput` 写入唯一的 AudioTrack。后台降低界面更新频率，保留速度变化和自动停止。播放依赖当前 Flutter 引擎，进程被终止后不会自动重启。
- `MetronomeRoute` 根据 AudioTrack 当前输出和设备移除回调跟踪有线、USB、蓝牙及助听器等路由。来电暂停期间保留上一次输出设备标识，以便识别通话中拔下耳机的情形。停止时清除振动、通知、会话、音频焦点及唤醒锁，关闭输出。
- `MetronomeMixer` 在随机静音判定后报告实际起音。`FeedbackPlan` 合并同帧音符，按单音音量合计振幅，按当前音色库中最长的有效振动时长乘以 `3^((力度百分数 − 50) / 50)`，最多振动至下一次起音间隔的一半。试听跳过练习延迟，振动最长 2 秒。
- `MetronomePlayer` 按提前量预混音，延后时保留末尾所需的播放时间。首拍不能早于播放开始。视觉位置从 AudioTrack 播放头与混音历史计算，改变延迟无需重播音频。`MetronomeVibrator` 在触发前复查播放头，丢弃过期脉冲，关闭输出时取消待执行的振动。

### 验收记录

1. `test/unit/metronome_feedback_test.dart` 新增 5 项测试，覆盖配置兼容、强度换算、半间隔上限、同时起音、试听、静音、变速、停播和反向调节延迟。`test/widget/metronome_test.dart` 新增 3 项交互测试，覆盖后台播放、过期命令、焦点请求失败与重试、调音交接、滑块边界、硬件能力、持久化、关于、外观、语言和重置范围。
2. `MetronomeRouteTest` 的 2 项 Android JUnit 测试通过，覆盖蓝牙和有线输出回落到扬声器、切换耳机及中断期间移除设备。API 34 只读模拟器用独立包名 `de.moekadu.tuner_flutter.metrocheck` 运行 `integration_test/metronome_test.dart`，5 项全部通过。新增用例覆盖播放中切换延迟上下限、自动停止和快速重新取得播放权限。
3. 模拟器系统交互脚本验证了回到桌面、通知栏暂停与恢复、媒体键、息屏、点通知返回、模拟 GSM 来电响铃与接听暂停、挂断恢复、系统停止和移除最近任务。播放时观察到 1 个 AudioTrack，暂停时为 0，停止和移除任务后服务、会话、焦点与唤醒锁均释放。木块音设为力度 71%、延迟 −76 ms 时，息屏期间系统记录的振动指令时长为 79 ms。该记录无法证明物理振动与声音之间的实际偏移。
4. 首次与 Android 构建及模拟器并行运行时，已有的 `test/regression/audio_pipeline_framerate_test.dart:29` 在 250 ms 内收到 2 帧，低于至少 10 帧的要求。结束其他构建并关闭模拟器后，原测试连续独立通过 3 次，随后完整重跑通过。未修改测试或放宽断言，首次失败原因尚未确定。
5. 最终 `dart format --output=none --set-exit-if-changed .` 检查 320 个文件，0 个变更。`flutter analyze` 无问题，`flutter test -r expanded` 全部 887 项通过，`git diff --check` 通过。本地证据保存在 `build/metronome-system-check/`，含 `gates.log`、`gates-under-load.log`、`framerate-*.log`、`routes-final.log`、`it.log`、`system-final.log`、`screen-off.log` 和 `package.log`。
6. 主工程调试 APK 构建成功，已核对服务属性、权限、通知图标、88 个 SVG、7 个 WAV 和 16 种语言各 133 条节拍器文案。产物为 `build/app/outputs/flutter-apk/app-debug.apk`，包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `8e9b03f839fde026327e02c8964947cb143963b0069d013557a72746ef1cb931`。

### 验证边界与后续工作

第 5 阶段仅使用模拟器，未设置安全锁或建立真实耳机输出路由。后续[真机验收](metronome_device_verification.md)补测了蓝牙播放、媒体控制和真实麦克风恢复，并列出尚待实测的项目。

## 第 6 阶段 · 全量对照

以 Metronome 6.2.0（`50e6f99`）为基准。对照范围为 `MainGraph.kt` 中 15 条和 `PreferenceGraph.kt` 中 10 条实际注册的页面与弹窗。未计入导航分组、注释掉的旧实现和系统文件选择器。Flutter 从 `PracticeTabs` 进入，表中的入口均位于 `lib/ui/metronome/`。

### 页面与弹窗

两端均在 Android API 34 模拟器以英文深色模式采集。每行含竖屏 1080 × 2400 和横屏 2400 × 1080 两组，共 50 组、100 张原图。打开本地 `build/metronome-audit/index.html` 可按页面切换方向并点开原图。离线副本为同目录的 `metronome-comparison.zip`，解压后打开其中的 `index.html`。截图、日志和压缩包均属于本地构建产物，清理 build 目录会删除它们。

| 上游路由（省略 Route 或 DialogRoute） | Flutter 入口 | 核对项 |
| --- | --- | --- |
| Metronome | `MetronomeScreen` | 主面板、播放、速度轮、节奏、效果排序与横屏双列 |
| Scenes | `ScenesScreen` | 当前场景、多选、谱面、上下首、播放与拍点菜单 |
| BeatDurationType | `showBeatNote` | 四分、八分、十六分音符与选中状态 |
| Bpm | `showBpmDialog` | 速度输入、步长、校验、键盘和确认 |
| TickBarStyle | `showTickStyle` | 练习页和场景页独立设置，场景可跟随主屏 |
| SpeedWheelSensitivity | `showSensitivity` | 每厘米步数、滑动和读屏单位 |
| Rhythm | `RhythmEditor` | 时值、连音、行与音符、拖动、多选、音量、试听与保存 |
| SceneName | `showSceneName` | 首次保存、另存、重命名、取消和键盘 |
| AddWidget | `AddEffectButton` | 六种效果的图标、顺序与添加方式 |
| RandomMute | `editMuteDialog` | 静音概率、起始循环、边界和取消 |
| ModifySpeedEffect | `editSpeedDialog` | 增减速、周期、目标、步长提示与到限停播 |
| StopPlaybackEffect | `editStopDialog` | 循环数、非法输入、倒计时与横屏键盘 |
| VolumeEffect | `VolumeCard._edit` | 卡片实时调节、弹窗确认和开关 |
| TapInEffect | `editTapInDialog` | 点按次数、自动启动和预热 |
| StopwatchEffect | `editStopwatchDialog` | 新建、修改、计时、间隔、小节与拍数 |
| Preferences | `TempoSettings` | 音色、常亮、锁屏、视觉延迟、振动能力和速度 |
| Appearance | `_TempoSettingsState._appearance` | 跟随系统、亮色、暗色、纯黑与系统配色 |
| Language | `_TempoSettingsState._language` | 系统默认、上游语言顺序、宿主扩展语言和重启恢复 |
| Reset | `_TempoSettingsState._reset` | 确认、取消与保留练习、场景、自定义库、调音校准 |
| About | `_TempoSettingsState._about` | 版本、许可、采样率、音频接口、播放队列与来源链接 |
| Range | `showBpmDialog(limits: true)` | 速度上下限、大小关系和当前速度约束 |
| SoundBank | `SoundBanksScreen` | 分组、复制、选择、排序和删除撤销 |
| SoundBankEditor | `SoundBankEditor` | 七行谱面、四种来源、试听、音量与振动时长 |
| BuiltInSound | `_chooseRecord` | 六种打击乐、当前选择和取消 |
| SineSound | `_SoundDialog` | 频率、时长、边界与确认 |

路由顺序、截图数量、方向、唯一性与 SHA-256 均已核对。无头浏览器复验了页面跳转、方向切换、原图链接和 100 张缩略图加载。部分未受修复影响的截图沿用本阶段较早的采集结果。两端的场景内容、滚动位置和软键盘状态不完全相同，以上检查不代表像素一致。证据见 `compare-final.log`、`screens.sha256`、`screens-final.log` 和 `browser-final.log`。

### 对照后修复

- **旋转和输入。** 保留卡片子树和已打开的弹窗，适配窄屏、安全区、大字号与横屏键盘。旋转前键盘可见、焦点未变、弹窗仍在最上层且应用已恢复时，`_MetroDialog` 在一秒内最多请求一次恢复键盘。手动收起后再旋转保持隐藏。Widget 测试覆盖光标、草稿和确认操作，模拟器复查了速度、场景命名与自动停止输入框。
- **编辑与读屏。** 节奏编辑器的竖向音量浮标保持正向，拖动时不再被滚动区域裁掉。恢复音色编辑的七行谱面，区分槽位与所选音色。秒表新建和编辑共用草稿，确认后才分配新标识。音符提供读屏左右移动操作，拍单位、点按、菜单和滑块报告具体目标及单位。场景的当前选中状态与批量勾选分开。验证覆盖 Widget 语义操作和部分 Android 无障碍节点，未做真人 TalkBack 全流程体验。
- **语言。** 节拍器菜单先列系统默认和原版 12 个语言选项，再列宿主其他选项。新增荷兰语、斯洛伐克语、土耳其语和巴西葡语区域选项，并验证区域标签、持久化和斯洛伐克语 H/B 音名。19 种基础语言共 20 个 locale，每个均可解析 135 条节拍器文案。`pt_BR` 单独覆盖 5 条，生成类继承葡语，生成器提示的 731 条未单独翻译的文案由葡语提供。新增翻译尚未经过母语审校。
- **异常恢复与兼容。** `MetronomeController.load` 先完整校验场景集合，再恢复练习草稿。草稿损坏时保留有效场景，重新保存后仍可读取。列表显示偏好损坏时使用默认值，保留有效的场景和音色库。损坏的归档仍整份拒绝。使用 `test/fixtures/metronome/` 的 6.2.0 夹具复核往返，Kotlin `SceneIO` 成功读回 2 个场景和 6 个效果。旧版定宽记录、重复标识和截断文件由 `test/unit/metronome_scene_io_test.dart` 覆盖。
- **播放中断。** 一次模拟器集成测试失去前台后出现 AudioTrack 播放头读取异常，未捕获原异常的精确线程时序。另用 6 秒静音阻塞写入并按 HOME，在旧实现复现 `PCM write failed (0)`。`MainActivity.onStop` 经 `MetronomeOutput` 关闭仅前台使用的输出，`MetronomeWriter` 允许暂停打断写入，由最后一个使用者释放资源。Dart 收到取消结果后结束写入，活动输出的真实错误仍会报告。修复后模拟器连续三次中断、回前台和重新打开均通过，每次队列清零，重新写入后播放头均推进至 13056 帧。后台正式练习仍由媒体服务管理。

交互回归集中在 `test/widget/metronome_test.dart`、`metronome_scenes_test.dart` 和 `metronome_sounds_test.dart`。本地证据包括 `ime-5.log`、`capture8.log`、`a11y-4.log`、`drag-2.log`、`language-order-3.log`、`storage.log`、`interop.log`、`it-interrupted.log`、`interrupt-before.log` 和 `interrupt-final.log`。

### 节拍和输出测量

| 验证层次 | 方法与结果 | 适用范围 |
| --- | --- | --- |
| Dart 混音 | `test/unit/metronome_timing_test.dart` 以 48 kHz、137.125 BPM、每块 960 帧模拟一小时。双行节奏混合三连和五连音，用独立整数时钟逐帧核对 172800000 帧。23509 个起音位置与幅度全部符合预期，间隙无多余脉冲，指针列、小节和拍数与时钟一致。 | 此用例相对取整后的理论采样位置偏差为 0 帧。未测量设备时钟。 |
| Android 播放头 | `MetronomeWriterTest` 模拟超过 2³² 帧，经过符号位变化与 32 位计数回绕，返回位置连续，固定 960 帧积压始终报告为 20 ms，关闭后为 0。 | 模拟计数器边界，未在设备上持续播放 25 小时。 |
| API 34 模拟器 | `integration_test/metronome_test.dart` 向 AudioTrack 写入 1500 块静音，每块 960 帧。耗时 29970 ms，首次观察到播放头前进为 73 ms，末次位置 1438336 / 1440000 帧。排队时长最小 20 ms、中位 56 ms、P95 为 88 ms、最大 90 ms，关闭后归零。 | 每次写入后以已写帧数减去播放头位置换算，抽查原生队列报告。该值不含下游设备延迟，不能用于推断扬声器出声时间或与 Oboe 的时延差。 |

### 验收结果与边界

1. `dart format --output=none --set-exit-if-changed .` 检查 330 个文件，0 个变更，包含本地审计探针。`flutter analyze` 零问题，`flutter test -r expanded` 908 项全部通过，`git diff --check` 通过。首次门禁发现临时探针的格式与文件名问题，修正后完整重跑，未屏蔽分析。详见 `gates.log` 与 `clock-final.log`。
2. Android JUnit 共 6 项通过，其中路由 2 项、写入与生命周期 4 项。API 34 模拟器独立包 `de.moekadu.tuner_flutter.metroaudit` 的 6 项集成测试全部通过。已比对主工程与审计副本的 Dart、Android 主源码、集成测试和节拍器资源。详见 `junit-long-run.log`、两个 JUnit XML 和 `it-final.log`。
3. 主工程 `flutter build apk --debug --no-pub` 构建成功，产物为 `build/app/outputs/flutter-apk/app-debug.apk`，包名 `de.moekadu.tuner_flutter`，版本 `1.0.1+2`，SHA-256 为 `e40acd414dfc3816ca8831a6ddff9bc11e927a53569a5a3cedc641deb1f264cf`。已核对 88 个 SVG、7 个 WAV、4 个通知图标、Flutter 内核、Android DEX、权限与媒体服务。矢量路径只规范化了原版 `ic_ramp` 的重复空指令。Android 构建仍有 Kotlin 插件版本兼容和 Gradle 弃用提示。详见 `apk.log`、`package.log` 和 `package-recheck.log`。
4. 上游测试在 `git archive` 临时副本运行。JVM 全量编译因 `FFTTest.kt`、`ResamplerTest.kt` 引用缺失的 resampler 失败，仅在副本隔离这两个文件后其余 4 项通过。C++ 在主机连续三轮均为 19/21，通过 Android arm64 NDK 在模拟器复现了两个失败。`FifoQueue.Threaded` 的 `c > 0` 断言失败，`MetronomeCallbackHandlerTest.Test` 锁定已销毁的互斥量时中止。Flutter 使用独立的混音和写入实现。详见 `kotlin-subset.log`、`kotlin-isolated.log`、`ctest-1.log` 至 `ctest-3.log`、`ndk.log` 和 `ndk-rest.log`。
5. **保留的差异。** Flutter 沿用宿主底部导航和主题。部分文案、单位位置、滑块轨道及紧凑窗口操作栏布局有差异。原版点按启动设置误用随机静音标题，Flutter 使用点按启动标题。音色编辑另外保留逐行试听、音量和振动时长。横屏键盘打开时优先保留输入与确认操作。

### 提交与首轮真机验收（2026-12-24）

提交 `5569f2f` 推送后已核对远端 `main` 与本地提交一致。从该提交导出独立测试副本，在 Android 13（API 33）真机上保留原应用并安装测试包。完整安装信息、首次失败与复测过程、队列数据和待测清单见[首轮真机验收报告](metronome_device_verification.md)。

- [仓库集成测试](../integration_test/metronome_test.dart)在真机上 6/6 通过，调音输入使用模拟信号。独立副本另有 4 项临时补测通过，涵盖后台媒体控制、真实麦克风、播放队列复测及中文界面。
- 蓝牙 A2DP 输出为 48 kHz，退到桌面后播放位置从第 2 拍推进到第 6 拍。系统暂停、恢复和最终停止后，活动 AudioTrack 数依次为 0、1、0。44.1 kHz 麦克风在切回「调音」和系统返回后均恢复采集。
- 两轮真机静音写入的队列中位数分别为 405 ms 和 105 ms，差异原因未确定。实际出声延迟、长期抖动、扬声器听感、振动手感与同步、耳机断连、真实来电、安全锁屏及 TalkBack 全流程仍待实测。

## 来源

节奏和点按逻辑参照 Michael Moessner 的 Metronome。assets/metronome 下的 48 kHz 单声道 WAV 来自 app/src/main/res/raw，SVG 按 res/drawable 中对应的 VectorDrawable 路径转换。保留 GPLv3 授权，见仓库根目录 COPYING。

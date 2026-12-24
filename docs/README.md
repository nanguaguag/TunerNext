# `docs/` 文档索引

本目录包含 `tunerNext` (`tuner_flutter`) 的项目全景说明、架构设计、算法规格、迁移追踪与历史审计记录。

## 1. AI 与新人必读（首选入口）
- [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md) — **项目全景与基础设施总览**（单一事实来源，涵盖技术栈、目录分层、DSP/音频/Isolate/领域模型/UI/原生通道/测试/CI-CD 全貌）。
- [README.md](../README.md)（仓库根目录）— 项目对外介绍与快速概览。

## 2. 架构与声学算法规格
- [architecture.md](architecture.md) — Clean Architecture 模块划分与数据流设计。
- [algorithm_specification.md](algorithm_specification.md) — 核心 DSP 算法数学规格（FFT、MPM、TWM 等）。
- [acoustic_dsp_design.md](acoustic_dsp_design.md) — 声学滤波、窗函数与管道设计细节。
- [cents_smoothing.md](cents_smoothing.md) — 音分平滑与异常值抑制设计。
- [high_pitch_harmonics.md](high_pitch_harmonics.md) — 高音区泛音与非谐性处理分析。
- [pitch_viewport_validation.md](pitch_viewport_validation.md) — 音高历史视口跟随与缩放验证。
- [ui_architecture_and_reconstruction_plan.md](ui_architecture_and_reconstruction_plan.md) — Material Design 3 UI 架构规划。
- [decisions.md](decisions.md) — 架构与技术决策记录（ADR）。

## 3. 迁移状态、功能矩阵与发布记录
- [Android 节拍器迁移与验收记录](metronome_migration.md) — 六阶段功能、使用步骤、25 条路由的横竖屏对照、数字时序测试与已知差异。
- [Android 节拍器首轮真机验收](metronome_device_verification.md) — `5569f2f` 的蓝牙后台播放、麦克风切换、中文交互、AudioTrack 队列数据与后续测试。
- [migration_status.md](migration_status.md) — Kotlin -> Flutter 渐进式重构里程碑追踪。
- [feature_matrix.md](feature_matrix.md) — 85 项基线功能覆盖度核实矩阵。
- [platform_verification.md](platform_verification.md) — 多平台编译与运行验证记录。
- [known_issues.md](known_issues.md) — 已知声学与平台边界问题记录。
- [deferred_features_backlog.md](deferred_features_backlog.md) — 历史延后功能清单（已清零关闭）。
- [session_handoff.md](session_handoff.md) — 阶段性会话交接备忘录。
- [release-notes/v1.0.1.md](release-notes/v1.0.1.md) — 版本发布说明。

## 4. 历史审计与规划档案（仅供参考）
- [audit_and_migration_plan.md](audit_and_migration_plan.md) — 初期 Kotlin 源代码审计与迁移白皮书。
- [code_quality_and_bug_audit_report.md](code_quality_and_bug_audit_report.md) — 早期代码质量与缺陷审计。
- [audit_report_2026-11-05.md](audit_report_2026-11-05.md) — 2026-11-05 审计报告。
- [whitebox_audit_report_2026-11-28.md](whitebox_audit_report_2026-11-28.md) — 2026-11-28 白盒审计报告。
- [whitebox_audit_report_2026-12-01.md](whitebox_audit_report_2026-12-01.md) — 2026-12-01 白盒审计报告。

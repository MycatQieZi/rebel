# Changelog

本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/) 规范记录重要变更。

## [v2.2.0] - 2026-12-24

### Added
- 新增面向新手的根目录 [README.md](README.md)，提供「30 秒最简接入 / 完整自动化接入」指南、场景→命令速查表与端到端审视/审批示例。
- 在 `SKILL.md` 中新增**零配置兜底规则**，目标项目无需预建 `.rebel/` 或 `README.md` 即可直接运行 `/rebel`。
- 补齐 GitHub 开源与社区配套：`LICENSE`（MIT）、`CHANGELOG.md`、`CONTRIBUTING.md`、Issue/PR 模板与 GitHub Actions CI 校验工作流。

### Changed
- 重构 `.agents/skills/rebel/SKILL.md`（621 行 → 76 行）为命令路由与核心执行流，实现手册按需懒加载（`--status`、`--history` 零加载手册）。
- 将 `.agents/skills/rebel/resources/` 从 6 份文档合并为 3 份职责互斥手册（`audit-and-crow.md`、`coup-playbook.md`、`rebuild-playbook.md`），消除跨文件重复并补齐流程/非功能维度评分档位。
- 瘦身 `AGENTS.md`，将 `.qoder/agents/rebel-monitor.md` 与 `.rebel/state.json` Schema 对齐至最新规范。

### Fixed
- 修复 `.qoder/hooks/rebel-stop-hook.sh` 尾部重复脚本，并增加 `jq` 缺失与数值合法性保护。
- 移除停留在 v1.0 的冗余文件 `.qoder/AGENTS.md`，修正 `.rebel/config.yaml` 头部版本号注释。

## [v2.1.0] - 2026-06-29

### Added
- 引入「🐦‍乌鸦 (The Crow)」悲观主义子人格，自动为每次模块审视叠加最坏场景、乐观假设失效与全局级联灾难分析。
- 在 `.rebel/config.yaml` 中新增 `pessimist_risk` 模块专属维度与 `global_cascade` 配置。
- 在微审视阶段新增 `[🐦‍Crow Micro]` 乐观假设预警。

## [v2.0.0] - 2026-06-25

### Added
- 升级为**模块化审视架构**：支持从 `README.md` 自动发现模块、模块级独立评分（基础四维 70% + 专属维度 30%）、双指标聚合（加权平均 + 木桶短板）以及模块政变与上下游级联审视。
- 新增 `/rebel --rebuild`（改朝换代）两阶段全项目重构评估流程。
- 新增 Qoder `Stop` Hook（`.qoder/hooks/rebel-stop-hook.sh`），每次任务响应后自动更新计数并触发提醒。

## [v1.0.0] - 2026-06-22

### Added
- 初始化叛逆者审视机制：四维评估体系、L0–L4 危机等级、政变提案审批制、自适应采样与 `.rebel/config.yaml` 规则引擎。

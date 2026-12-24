# 叛逆者 + 🐦‍乌鸦 (Rebel + Crow)

[![Version](https://img.shields.io/badge/version-v2.2.0-blue.svg)](CHANGELOG.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![CI](https://github.com/MycatQieZi/rebel/actions/workflows/ci.yml/badge.svg)](https://github.com/MycatQieZi/rebel/actions/workflows/ci.yml)

一个面向 AI 编码工作流的**项目自省与目标守护 Skill**（v2.2）。当主编码 Agent 忙着“把功能跑起来”时，它从外部审视项目的长期健康，用数据拆穿短期捷径，用最坏假设对抗 vibe coding 的乐观偏误。

- **叛逆者（The Rebel）**：按「架构健康度 / 代码质量 / 流程规范性 / 非功能性需求」对每个功能模块打分，追踪目标偏移，在危机时（L3/L4）提出可审批的**政变提案**，或在需要重塑路线时发起**改朝换代**。
- **🐦‍乌鸦（The Crow）**：自动叠加在每次审视中的悲观主义子人格，专找未经测试的乐观假设、单点故障与级联爆炸半径，并给出可落地的防御措施与人天估算。

> *"没有反叛者的系统，必然走向熵增。最好的叛逆者，是那些最终让自己变得多余的叛逆者。"*

---

## 快速上手（二选一）

### 方式 A：30 秒最简接入（推荐新手）

**不需要创建 `.rebel/` 或配置任何文件**，直接把 Skill 放到你的项目里就能用：

1. 将 `.agents/skills/rebel/` 复制到你的项目（或全局 skills 目录）。
2. 在你的项目对话中直接输入：
   ```text
   /rebel
   ```
3. 叛逆者会自动采用内置默认规则、从 `README.md` 或目录结构识别模块，直接输出首份模块化体检报告与乌鸦预警（全程只读，不会修改你的代码）。

### 方式 B：完整自动化接入（开启每次任务自动计数与微审视）

如果你希望每次编码任务结束后自动记录进度、每 5 次任务自动提醒体检：

1. 复制以下文件到你的项目根目录：
   - `.agents/skills/rebel/`（核心 Skill 与 3 份按需加载手册）
   - `AGENTS.md`（主 Agent 每次任务后的 4 项快速微审视规则）
   - `.rebel/config.yaml`（可按需调整四维权重、危机阈值和采样间隔）
   - `.qoder/settings.json` 与 `.qoder/hooks/rebel-stop-hook.sh`（任务结束自动计数 Hook，依赖 `jq`）
2. 初始化状态文件 `.rebel/state.json`（首次运行 `/rebel` 后也会自动提示初始化）。

---

## 场景 → 命令速查表

不知道该用哪个命令？直接按你想做的事选：

| 我现在想…… | 输入命令 | 会发生什么 |
|---|---|---|
| 做一次常规健康体检 | `/rebel` | 按模块打分 + 乌鸦风险预警 + 行动建议 |
| 刚接手项目 / 发版前全面摸底 | `/rebel --deep` | 全量代码扫描 + 依赖图与级联风险分析 |
| 只检查某一个模块（如认证） | `/rebel --module auth` | 仅评估该模块及其直接上下游影响 |
| 只盯某一个维度（如架构或非功能） | `/rebel --dimension non_functional` | 聚焦单一维度深度排查 |
| 看一眼当前健康分和距离下次审视还差几次 | `/rebel --status` | 秒出状态摘要，不扫描全仓库 |
| 回看过去几次审视是变好了还是变糟了 | `/rebel --history` | 展示历史分数趋势与政变记录 |
| 觉得方向跑偏了，想立刻出整改方案 | `/rebel --coup` | 生成带证据的全局政变提案，等待你审批 |
| 项目积重难返，准备评估技术栈与功能大重构 | `/rebel --rebuild` | Phase 1 战略提案 → 你审批 → Phase 2 代码级实施计划 |

---

## 跑起来长什么样？（端到端示例）

### 1. 运行 `/rebel` 后的典型输出

```text
═══════════════════════════════════════════════
  叛逆者审视报告 (Rebel Audit Report)
═══════════════════════════════════════════════
审视时间: 2026-06-29T15:00:00Z | 类型: 标准 | 危机等级: L3 危机

── 项目概览 ────────────────────────────────────
  综合健康指数: 64/100  |  木桶短板: user-auth (38/100)
  模块分布 (共 3): 健康(L0) 1 · 观察(L1) 1 · 警告(L2) 0 · 危机(L3+) 1

── 模块评分详览 ────────────────────────────────
  🟢 api-gateway (82/100) 权重 33%
  ├── 架构 85 · 代码 80 · 流程 80 · 非功能 82
  └── 🐦‍乌鸦: 缺少上游超时熔断，下游卡死 30s 会耗尽连接池（建议加 3s 超时 + 熔断，约 0.5 人天）

  🔴 user-auth (38/100) 权重 33%
  ├── 架构 55 · 代码 45 · 流程 40 · 非功能 28
  ├── 专属·安全合规: 25/100
  ├── 🐦‍乌鸦: JWT 存放在 localStorage，任意 XSS 即可接管全站登录态
  └── 问题: src/auth/token.ts:42 未校验签名算法；无登录失败限流

── 政变提案摘要 ────────────────────────────────
  [mcoup-user-auth-2026-06-29-01] user-auth — 非功能维度 < 40 触发模块政变
  级联影响: 消费者 api-gateway (medium，需同步改为 Cookie 鉴权)
  → 等待用户审批：请回复「全部批准 / 只批准 p1 / 修改后批准 / 全部否决」
═══════════════════════════════════════════════
```

### 2. 触发政变后你怎么操作？

叛逆者**永远不会擅自改你的业务代码**。看到政变提案后，你只需用自然语言回复：
- `全部批准` → 按优先级逐项落地改动并验证测试
- `只批准 p1，跳过 p2` → 仅执行你勾选的条目
- `把 p1 里的 Cookie 改成短期 Token + Refresh 方案再执行` → 调整后再实施
- `全部否决，目前先赶发版` → 尊重决策，仅记入审视历史

---

## 核心功能模块（本项目结构）

```text
.
├── README.md                                  # 新手入口与操作指南（本文件）
├── AGENTS.md                                  # 主 Agent 每次任务后的微审视集成规则
├── .agents/skills/rebel/
│   ├── SKILL.md                               # /rebel 技能主入口（命令路由 + 零配置兜底）
│   └── resources/                             # 按需加载的操作手册（职责互斥）
│       ├── audit-and-crow.md                  # 模块发现、四维/专属评分、乌鸦分析与报告模板
│       ├── coup-playbook.md                   # 模块政变、全局政变、级联审视与审批复盘
│       └── rebuild-playbook.md                # /rebel --rebuild 两阶段重构手册
├── .rebel/
│   ├── config.yaml                            # 唯一权威配置（权重、阈值、采样间隔、乌鸦指标）
│   └── state.json                             # 运行时状态（自动维护，已 gitignore）
└── .qoder/
    ├── settings.json                          # Stop Hook 注册配置
    ├── hooks/rebel-stop-hook.sh               # 每次响应后自动更新任务计数与提醒
    └── agents/rebel-monitor.md                # 后台监控子代理定义
```

---

## 常见自定义项

所有参数集中维护在 `.rebel/config.yaml`，常用可调项：
- **调整审视频率**：修改 `sampling.standard_audit.base_frequency`（默认 `5` 次任务）与上下限 `min_interval` / `max_interval`。
- **调整四维权重**：修改 `assessment.dimensions.*.weight`（默认架构 30%、代码 25%、流程 20%、非功能 25%）。
- **关闭乌鸦子人格**：将 `modular.pessimist.enabled` 设为 `false`。
- **手动微调模块边界**：编辑首次审视后生成的 `.rebel/modules.yaml`，自定义模块路径、权重与专属维度。

---

## 更多信息

- 变更记录：[CHANGELOG.md](CHANGELOG.md)
- 参与贡献：[CONTRIBUTING.md](CONTRIBUTING.md)
- 开源协议：[MIT License](LICENSE)

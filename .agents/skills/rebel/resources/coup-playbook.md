# 叛逆者政变执行手册 (Coup Playbook)

本手册定义政变从触发、提案编写、级联分析到审批执行与复盘的完整操作规范。所有代码与配置修改必须严格遵守**提案审批制**。

---

## 一、触发条件与政变类型

### 1.1 触发矩阵
| 场景 | 触发条件 | 级别 | 动作 |
|---|---|---|---|
| 单模块危机 | 任一基础维度 `< 40` 或专属维度 `< 30` | L3 | 自动生成**模块政变**（含级联审视） |
| 安全/数据危机 | 确认安全漏洞、数据丢失风险或核心功能不可用 | L4 | 立即生成**紧急模块政变** |
| 多模块危机 | `≥ 2` 个模块同时处于 L3/L4，或目标偏移 >60% | L3+ | 自动升级为**全局政变** |
| 手动触发 | 用户执行 `/rebel --coup` 或明确要求重审方向 | — | 生成**全局政变提案** |

### 1.2 五种政变提案类型
| `type` | 适用场景 | 典型行动 |
|---|---|---|
| `goal_realignment` | 目标严重偏移 | 校准核心目标声明，清理或隔离偏离代码 |
| `memory_repair` | 记忆/文档与代码矛盾 | 标记过时条目，更新错误说明，补齐缺失上下文 |
| `architecture_adjustment` | 模块腐化、循环依赖 | 拆分上帝模块、理顺依赖方向、抽离公共接口 |
| `process_correction` | 编码与提交流程松懈 | 恢复 linter/CI 校验、对齐规范文档 |
| `tech_debt_clearance` | FIXME/HACK 堆积、缺测试 | 分批清算高危债务、替换临时方案、补全回归测试 |

---

## 二、级联审视（模块政变必填）

触发模块政变时，在生成提案前必须对直接上下游（深度 = 1）做快速影响评估：
1. 从 `.rebel/modules.yaml` 读取该模块的 `depended_by`（消费者）与 `dependencies`（提供者）。
2. **消费者检查**：本次模块内改动是否破坏对外接口/数据格式？给出影响等级（`high/medium/low`）与适配建议。
3. **提供者检查**：修复本模块是否依赖上游配合改动？记录依赖约束。
4. 汇总受影响模块清单，写入提案的 `cascade_impact`。

---

## 三、提案编写规范与 YAML 模板

### 3.1 质量底线
- **证据先行**：每条诊断必须附 2–5 条具体证据（`文件路径:行号`、`commit hash` 或统计指标），拒绝"感觉方向不对"类模糊描述。
- **行动可执行**：每条 `actions` 必须具体到文件、模块或命令，按 `critical > high > medium > low` 排序。

### 3.2 模块政变提案模板（单模块 L3/L4）
```yaml
module_coup_proposal:
  id: "mcoup-<module>-YYYY-MM-DD-01"
  target_module: "<module_id>"
  module_crisis_level: 3 # 3 或 4
  timestamp: "<ISO 8601>"

  diagnosis:
    base_dimensions: { architecture_health: 0, code_quality: 0, process_compliance: 0, non_functional: 0 }
    extra_dimensions: [{ name: "<name>", score: 0 }]
    specific_issues:
      - severity: "critical" # critical | high
        dimension: "<dimension>"
        description: "<具体技术诊断>"
        evidence: ["<path:line>", "<指标或 commit>"]

  cascade_impact:
    consumers: [{ module: "<id>", impact: "high|medium|low", reason: "<原因>", suggested_action: "<适配建议>" }]
    providers: [{ module: "<id>", impact: "high|medium|low", reason: "<原因>" }]

  proposals:
    - id: "p1"
      type: "architecture_adjustment"
      scope: "module_only"
      description: "<调整方案>"
      actions: ["<具体操作1>", "<具体操作2>"]
      cascade_actions: [{ module: "<消费者>", action: "<适配操作>" }]
      priority: "critical"
      estimated_effort: "<工时估算>"
```

### 3.3 全局政变提案模板（多模块 L3+ 或 `--coup`）
```yaml
rebel_coup_proposal:
  id: "coup-YYYY-MM-DD-01"
  crisis_level: 3 # 3 或 4
  timestamp: "<ISO 8601>"

  diagnosis:
    - dimension: "<dimension>"
      severity: "critical"
      description: "<跨模块问题诊断>"
      evidence: ["<证据1>", "<证据2>"]

  impact:
    affected_modules: ["<module_a>", "<module_b>"]
    risk_if_ignored: "<忽视后果>"
    estimated_fix_effort: "low|medium|high"

  proposals:
    - id: "p1"
      type: "goal_realignment"
      description: "<统筹方案>"
      actions: ["<行动1>", "<行动2>"]
      priority: "critical"
      estimated_impact: "<预期改善>"
```

---

## 四、展示、审批与执行清单

### 4.1 展示与审批
按 **问题全景 → 证据诊断 → 提案方案 → 影响评估** 顺序展示，并明确给出 4 个选项由用户决定：
- `全部批准`（`approve_all`）
- `选择性批准`（`approve_selective`，如“批准 p1、p3，跳过 p2”）
- `修改后批准`（`modify_and_approve`）
- `全部否决`（`reject_all`，接受决策并保留历史记录）

### 4.2 执行检查清单
- **执行前**：确认用户已明确批准具体提案 ID；按优先级排序；确认 git 工作区状态可回滚。
- **执行中**：仅改动获批提案范围内的代码；每完成一项即跑测试/验证；不做顺手搭车重构。
- **执行后**：验证整体效果；更新 `.rebel/state.json`；将复盘写入 `.rebel/mcoup-history/` 或 `.rebel/coup-history/`。

---

## 五、政变复盘模板

```yaml
coup_retrospective:
  coup_id: "<提案ID>"
  execution_time: "<ISO 8601>"
  outcome: "success|partial_success|failure"
  executed_proposals:
    - id: "p1"
      status: "completed|failed|skipped"
      actual_changes: "<实际改动摘要>"
  effectiveness_assessment:
    before_score: 0
    after_score: 0
    improvement: "+0"
  lessons_learned: ["<经验教训>"]
  future_prevention: ["<后续防复发机制>"]
```

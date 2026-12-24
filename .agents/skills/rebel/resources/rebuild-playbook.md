# 改朝换代执行手册 (Rebuild Playbook)

本手册为 `/rebel --rebuild` 的唯一权威操作规范。改朝换代是**纯手动触发**的全局重建评估（不受危机等级限制），采用 **Phase 1 战略提案 → 用户审批 → Phase 2 战术计划** 两阶段流程。

---

## 一、定位与适用时机

| 维度 | 政变（Coup） | 改朝换代（Rebuild） |
|---|---|---|
| 触发方式 | 自动（L3/L4）或 `--coup` | **仅手动** `/rebel --rebuild` |
| 核心视角 | 从问题出发，局部止血修复 | 从目标出发，重塑技术路线与功能边界 |
| 收尾要求 | 更新分数与复盘 | **完成后必须执行 `/rebel` 重建基线** |

- **适合使用**：多核心依赖过时停维；实现与核心目标严重脱节；功能严重膨胀重叠；原型升级生产级；修补成本已高于重建。
- **不适合使用**：刚启动的新项目；紧急线上止血期；仅 1–2 个局部问题（应走政变）。

---

## 二、Phase 1：战略重构提案（必须经用户审批）

按以下 4 步调研并产出单一 `rebuild_proposal`：

### Step 1: 目标重塑 (`goal_reestablishment`)
1. 从 `README.md`、`AGENTS.md` 及项目历史提取核心目标。
2. 逐项比对当前模块/功能，计算目标匹配度（`>=90%` 聚焦 / `70–89%` 轻度扩展 / `50–69%` 明显偏移 / `<50%` 严重偏移）。
3. 将偏离项归因为「扩展需求 / 方向偏移 / 临时方案」，给出聚焦或更新目标声明的建议。

### Step 2: 技术选型审计 (`tech_stack_audit`)
按 `.rebel/config.yaml` 的 5 大类别盘点（编程语言 25%、核心框架 25%、数据库存储 20%、基础设施 15%、关键依赖 15%）：
- 每项评估：适配度（1–10）、维护状态、安全状态、社区支持、迁移成本（天/周/月）。
- 给出唯一动作建议：**保留 / 升级 / 替换 / 移除**，对替换项说明迁移收益与风险。

### Step 3: 功能累积审计 (`feature_audit`)
优先引用最近一次 `/rebel` 的模块评分结果，扫描全部入口点（API/CLI/事件）并按决策树做四分类：

```text
功能是否仍被使用？
├── 是 → 实现质量良好？ ── 是 → ✅ 保留 (keep)
│                      └── 否 → 🔄 重构 (refactor)
└── 否 → 是否有重叠替代功能？ ── 是 → 🔀 合并 (merge)
                            └── 否 → 🗑️ 废弃 (deprecate)
```
每项必须写清理由、影响面与预估人天。

### Step 4: 重构路线图 (`roadmap`)
遵循 **渐进交付、风险前置、基础依赖优先、首阶段快速见效** 四原则：
- 按 Phase 拆解，每阶段写清：目标、任务清单、前置依赖、预估周期、风险与缓解、回滚方案（如功能分支）、验收条件。

### Phase 1 输出模板（YAML）
```yaml
rebuild_proposal:
  id: "rebuild-YYYY-MM-DD-01"
  type: "strategic"
  status: "pending_approval"

  goal_reestablishment:
    declared_goals: ["<核心目标1>", "<核心目标2>"]
    alignment: { matched: "75%", deviated: "25%" }
    deviation_analysis:
      - feature: "<功能名>"
        reason: "<扩展需求|方向偏移|临时方案>"
        recommendation: "<保留归类|移除|独立>"

  tech_stack_audit:
    current_stack:
      - category: "language|framework|database|infrastructure|dependencies"
        name: "<技术名>"
        fitness_score: 8 # 1-10
        pros: ["<优势>"]
        cons: ["<劣势>"]
        recommendation: "保留|升级|替换|移除"
    migration_suggestions:
      - from: "<旧技术>"
        to: "<新技术>"
        reason: "<原因>"
        impact: "low|medium|high"
        estimated_effort: "<预估工时>"
    summary: { keep: 0, upgrade: 0, replace: 0, remove: 0 }

  feature_audit:
    total_features: 0
    keep: [{ feature: "<名称>", reason: "<理由>" }]
    refactor: [{ feature: "<名称>", reason: "<理由>", effort: "<人天>" }]
    deprecate: [{ feature: "<名称>", reason: "<理由>" }]
    merge: [{ features: ["A", "B"], into: "<新名称>", reason: "<理由>" }]

  roadmap:
    phases:
      - phase: 1
        name: "<阶段名>"
        goal: "<目标>"
        tasks: ["<任务1>", "<任务2>"]
        dependencies: []
        estimated_weeks: 1
        risks: ["<风险>"]
        success_criteria: "<验收条件>"
    total_estimated_weeks: 0
    rollback_plan: "<回滚策略>"

  approval:
    goal_reestablishment: "pending"
    tech_stack_audit: "pending"
    feature_audit: "pending"
    roadmap: "pending"
```

**审批规则**：用户可对四个子报告**全部批准 / 逐项选择性批准 / 修改后批准 / 全部否决**。至少一项获批后才进入 Phase 2。

---

## 三、Phase 2：战术实施计划（Phase 1 获批后展开）

仅针对已批准的阶段细化到代码级交付清单：

1. **文件级变更清单**：明确 `新建 / 修改 / 删除 / 移动` 文件路径及原因。
2. **接口迁移对照表**：`旧接口 → 新接口 + 兼容期策略`。
3. **数据迁移方案**（如涉及存储）：现状 schema、目标 schema、迁移与回滚脚本、在线/停机/双写策略、完整性校验。
4. **依赖变更清单**：新增、升级、移除的包及版本约束。
5. **测试策略**：回归测试范围、新增单测/集成测、性能基准对比。

---

## 四、执行与收尾检查清单

执行时保持小步 commit，每阶段结束运行测试并执行一次 `/rebel` 检查进展。全部完成后逐项核对：

- [ ] 已批准的 Phase 任务全部落地，回归与新增测试全部通过
- [ ] 标记废弃的死代码与冗余依赖已清理
- [ ] `README.md` 与关键接口文档已同步更新
- [ ] 已执行 `/rebel` 标准审视，建立新的健康基线与模块声明

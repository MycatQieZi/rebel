# 贡献指南 (Contributing)

欢迎为「叛逆者 + 🐦‍乌鸦」提交改进！无论是优化审视规则、补充行业专属维度，还是改进新手体验，都非常欢迎。

## 贡献原则

1. **保持单一事实来源（SSOT）**：权重、阈值与采样规则只定义在 `.rebel/config.yaml`，不要在多个 Markdown 中重复抄写。
2. **保持按需加载与精炼**：`SKILL.md` 仅做人格准则、路由与核心流程；详细操作分别维护在 `.agents/skills/rebel/resources/` 对应的 3 份手册中。
3. **坚持只读审视与提案审批制**：任何审视流程都不应直接修改用户业务代码。

## 常见贡献方向

- 为特定领域（如嵌入式、数据管道、AI 应用）补充模块专属维度示例
- 扩充 `audit-and-crow.md` 中的常见乐观假设清单与边界检查模式
- 改进 `.qoder/hooks/rebel-stop-hook.sh` 对更多环境/终端的兼容性
- 分享你在真实项目中使用 `/rebel` 的效果与改进建议

## 提交前本地检查

```bash
# 1. 检查 Hook 语法
bash -n .qoder/hooks/rebel-stop-hook.sh

# 2. 校验 JSON 配置合法性
jq empty .qoder/settings.json

# 3. 确认 SKILL.md 引用的手册均存在
for f in audit-and-crow.md coup-playbook.md rebuild-playbook.md; do
  test -f ".agents/skills/rebel/resources/$f"
done
```

## 提交规范

使用 [Conventional Commits](https://www.conventionalcommits.org/zh-hans/) 风格，提交信息建议采用中文清晰描述变更原因与范围，例如：

- `feat(rebel): 新增 AI 应用模块专属维度模板`
- `fix(hook): 修复无 git 仓库环境下路径解析问题`
- `docs(readme): 补充 --module 参数实战示例`

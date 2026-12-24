#!/bin/bash
# Rebel Stop Hook - 叛逆者任务完成钩子
# 在每次 Agent 完成响应后自动更新 .rebel/state.json，并在达到审视间隔时提示用户

# 缺少 jq 时安全跳过，避免阻塞主对话
if ! command -v jq >/dev/null 2>&1; then
  exit 0
fi

# 从 stdin 读取 Qoder 传入的 JSON
INPUT_JSON=$(cat)

# 防止无限循环
STOP_HOOK_ACTIVE=$(echo "$INPUT_JSON" | jq -r '.stop_hook_active // false' 2>/dev/null)
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

# 定位项目根目录与状态文件
PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || echo "$PWD")"
REBEL_STATE="$PROJECT_DIR/.rebel/state.json"

if [ ! -f "$REBEL_STATE" ]; then
  exit 0
fi

# 读取当前计数与审视间隔
TASK_COUNTER=$(jq -r '.task_counter // 0' "$REBEL_STATE" 2>/dev/null)
AUDIT_INTERVAL=$(jq -r '.standard_audit_interval // 5' "$REBEL_STATE" 2>/dev/null)

# 校验数值合法性
case "$TASK_COUNTER" in ''|*[!0-9]*) TASK_COUNTER=0 ;; esac
case "$AUDIT_INTERVAL" in ''|*[!0-9]*|0) AUDIT_INTERVAL=5 ;; esac

NEW_COUNTER=$((TASK_COUNTER + 1))
CURRENT_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

SHOULD_AUDIT="false"
if [ "$NEW_COUNTER" -ge "$AUDIT_INTERVAL" ]; then
  SHOULD_AUDIT="true"
  NEW_COUNTER=0
fi

# 原子更新 state.json
if jq --argjson counter "$NEW_COUNTER" \
      --arg time "$CURRENT_TIME" \
      '.task_counter = $counter | .last_micro_audit = $time' \
      "$REBEL_STATE" > "$REBEL_STATE.tmp"; then
  mv "$REBEL_STATE.tmp" "$REBEL_STATE"
else
  rm -f "$REBEL_STATE.tmp"
  exit 0
fi

# 达到间隔时输出提示到 stderr（不阻断 Agent 退出）
if [ "$SHOULD_AUDIT" = "true" ]; then
  echo "[Rebel] 已完成 ${AUDIT_INTERVAL} 次任务，建议执行 /rebel 进行标准审视" >&2
fi

exit 0

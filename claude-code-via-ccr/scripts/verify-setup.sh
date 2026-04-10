#!/usr/bin/env bash
set -euo pipefail

echo "=== Claude Code via CCR Setup Verification ==="

# 1. Claude Code
echo "[1] Claude Code CLI"
if command -v claude >/dev/null 2>&1; then
  claude --version
else
  echo "FAIL: claude CLI not found. Install @anthropic-ai/claude-code."
  exit 1
fi

# 2. CCR
echo "[2] Claude Code Router (CCR)"
if command -v ccr >/dev/null 2>&1; then
  ccr --version
else
  echo "FAIL: ccr CLI not found. Install claude-code-router."
  exit 1
fi

# 3. CCR configs
echo "[3] CCR config files"
if [ -f ~/.claude-code-router/config.json ] && [ -f ~/.claude-code-router/config-router.json ]; then
  echo "OK: both CCR config files present"
  grep -q 'qwen3.6-plus' ~/.claude-code-router/config.json || { echo "WARN: config.json may not be set to qwen3.6-plus"; }
  grep -q 'qwen3.6-plus' ~/.claude-code-router/config-router.json || { echo "WARN: config-router.json may not be set to qwen3.6-plus"; }
else
  echo "FAIL: missing ~/.claude-code-router/config.json or config-router.json"
  exit 1
fi

# 4. CCR endpoint
echo "[4] CCR endpoint health"
if curl -sS --max-time 5 http://127.0.0.1:3456/health >/dev/null 2>&1; then
  HEALTH=$(curl -sS http://127.0.0.1:3456/health)
  echo "$HEALTH"
  if echo "$HEALTH" | grep -q '"bailian":true'; then
    echo "OK: bailian provider healthy"
  else
    echo "WARN: bailian provider not healthy or not present"
  fi
else
  echo "WARN: CCR endpoint not reachable. Is ccr start running?"
fi

# 5. Basic chat via CCR
echo "[5] Basic chat via CCR endpoint"
RESP=$(curl -sS --max-time 15 http://127.0.0.1:3456/v1/messages \
  -H "content-type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "x-api-key: any" \
  --data '{"model":"qwen3.6-plus","max_tokens":32,"messages":[{"role":"user","content":"Reply with exactly: OK"}]}' 2>/dev/null || true)
if [ -n "$RESP" ] && echo "$RESP" | grep -q 'qwen3.6-plus'; then
  echo "OK: endpoint returns qwen3.6-plus"
else
  echo "WARN: endpoint did not return expected response"
fi

# 6. Wrapper script
echo "[6] Wrapper script"
WRAPPER="/home/trader/bin/claude-via-ccr"
if [ -x "$WRAPPER" ]; then
  echo "OK: $WRAPPER exists and is executable"
else
  echo "FAIL: $WRAPPER not found or not executable"
  exit 1
fi

# 7. Codex Plugin
echo "[7] Codex Plugin for Claude Code"
if claude plugin list 2>/dev/null | grep -q 'codex@openai-codex'; then
  echo "OK: codex@openai-codex installed"
else
  echo "WARN: Codex Plugin not installed. Run: claude plugin install codex@openai-codex"
fi

# 8. gstack
echo "[8] gstack"
if [ -d ~/.claude/skills/gstack ] && [ -f ~/.claude/skills/gstack/SKILL.md ]; then
  echo "OK: gstack skill directory present"
else
  echo "WARN: gstack not installed. Clone and run setup in ~/.claude/skills/gstack."
fi

echo "=== Verification complete ==="
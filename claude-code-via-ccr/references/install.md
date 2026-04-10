# Installation Guide — Claude Code via CCR

Audience: OpenClaw/OpenCloud-style environments. Intended to be shared with other users.

## 1. Architecture

- Claude Code is the operator UI.
- Claude Code Router (CCR) routes Anthropic-style API calls to DashScope/Bailian qwen3.6-plus.
- A local wrapper script `claude-via-ccr` launches Claude Code with CCR routing.
- Codex Plugin provides `/codex:review` and `/codex:rescue` inside Claude Code.
- gstack provides `/office-hours`, `/autoplan`, `/review`, `/qa`, `/ship` inside Claude Code.

This is not a native ACP backend. It is a routed local Claude Code session.

## 2. Prerequisites

- Node.js 18+ (recommended: 22)
- Claude Code CLI installed and working
- CCR installed globally: `npm install -g claude-code-router`
- DashScope/Bailian API key with qwen3.6-plus access
- Git
- Bun v1.0+ (for gstack)

## 3. Install Claude Code

If Claude Code is not already installed:

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```

If you see the native installer warning, follow the instructions:

```bash
claude install
```

## 4. Install CCR

```bash
npm install -g claude-code-router
ccr --version
```

CCR GitHub: https://github.com/fanzhang16/claude-code-router

## 5. Configure CCR for qwen3.6-plus

Create or update two config files:

- `~/.claude-code-router/config.json`
- `~/.claude-code-router/config-router.json`

Both must use the same model and endpoint.

Minimal config:

```json
{
  "server": {
    "port": 3456,
    "host": "127.0.0.1"
  },
  "routing": {
    "rules": {
      "default": {
        "provider": "bailian",
        "model": "qwen3.6-plus"
      }
    },
    "defaultProvider": "bailian",
    "providers": {
      "bailian": {
        "type": "openai",
        "endpoint": "https://coding.dashscope.aliyuncs.com/v1/chat/completions",
        "authentication": {
          "type": "bearer",
          "credentials": {
            "apiKey": "YOUR_DASHSCOPE_KEY"
          }
        },
        "settings": {
          "categoryMappings": {
            "default": true
          },
          "models": ["qwen3.6-plus"],
          "defaultModel": "qwen3.6-plus"
        }
      }
    }
  },
  "debug": {
    "enabled": false,
    "logLevel": "info"
  },
  "hooks": []
}
```

Replace `YOUR_DASHSCOPE_KEY` with a valid Bailian/DashScope key.

## 6. Start CCR

```bash
ccr start
```

Verify:

```bash
curl -sS http://127.0.0.1:3456/health
curl -sS http://127.0.0.1:3456/v1/messages \
  -H "content-type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "x-api-key: any" \
  --data '{"model":"qwen3.6-plus","max_tokens":32,"messages":[{"role":"user","content":"OK"}]}'
```

Expected: response with `"model":"qwen3.6-plus"`.

## 7. Install the local wrapper

Create `/home/trader/bin/claude-via-ccr` (adjust path for your environment):

```bash
#!/usr/bin/env bash
set -e
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
command -v nvm >/dev/null 2>&1 && nvm use 22 >/dev/null 2>&1 || true
exec ccr code -c "$HOME/.claude-code-router/config-router.json" "$@"
```

Make it executable:

```bash
chmod +x /home/trader/bin/claude-via-ccr
```

Test:

```bash
/home/trader/bin/claude-via-ccr --help
```

## 8. Install Codex Plugin for Claude Code

Add the OpenAI Codex marketplace:

```bash
claude plugin marketplace add openai/codex-plugin-cc
```

Install the plugin:

```bash
claude plugin install codex@openai-codex
```

Reload plugins if in an existing Claude Code session:

```text
/reload-plugins
```

Verify:

```bash
claude plugin list
```

Expected: `codex@openai-codex` enabled.

Codex Plugin GitHub: https://github.com/openai/codex-plugin-cc

Codex Plugin provides:

- `/codex:setup`
- `/codex:review`
- `/codex:adversarial-review`
- `/codex:rescue`
- `/codex:status`
- `/codex:result`

## 9. Install gstack

Clone into the Claude Code skills directory:

```bash
git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack
cd ~/.claude/skills/gstack
./setup
```

Verify:

```bash
ls ~/.claude/skills/gstack/SKILL.md
```

gstack GitHub: https://github.com/garrytan/gstack

gstack provides:

- `/office-hours`
- `/autoplan`
- `/review`
- `/qa`
- `/ship`
- `/cso`

## 10. Verify the full stack

Run the skill’s verification script:

```bash
bash scripts/verify-setup.sh
```

Or manually:

```bash
curl -sS http://127.0.0.1:3456/health
claude plugin list
ls ~/.claude/skills/gstack/SKILL.md
```

Then launch the routed Claude Code:

```bash
/home/trader/bin/claude-via-ccr
```

Inside Claude Code, confirm slash commands are discovered:

- `/codex:setup`
- `/codex:review`
- `/office-hours`

## 11. Known pitfalls

### Membership 402 with plain `claude`

Claude Code v2.x performs a membership/benefits check before making API calls. Even with `ANTHROPIC_BASE_URL` pointing to CCR and `ANTHROPIC_API_KEY` set, `claude -p` returns a 402 membership error.

Workaround:

- Do not use `claude -p` for this route.
- Always launch via the wrapper: `/home/trader/bin/claude-via-ccr`.

### Thinking/extended thinking via CCR

CCR does not translate Anthropic `thinking` to DashScope `enable_thinking`. If you need reasoning content:

- Call DashScope directly with `enable_thinking: true`.
- Or contribute a translation layer to CCR.

### Two CCR configs drift

Both `config.json` and `config-router.json` must stay aligned. If one drifts, the live router may serve different behavior than `ccr code`.

Keep them identical for model, endpoint, and key.

### Expired DashScope key

If the key is expired, CCR health may still show `bailian: true` until a request actually hits the endpoint.

Verify with a live request:

```bash
curl -sS http://127.0.0.1:3456/v1/messages ...
```

### Plugin not discovered

If plugins are installed but slash commands do not show:

- Run `/reload-plugins` inside Claude Code.
- Or restart Claude Code.
- Check `claude plugin list` shows the plugin enabled.

### gstack skills not discovered

If gstack is installed but slash commands do not show:

- Confirm `~/.claude/skills/gstack/SKILL.md` exists.
- Run `cd ~/.claude/skills/gstack && ./setup`.
- Restart Claude Code.
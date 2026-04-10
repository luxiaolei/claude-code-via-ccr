# Usage Guide — Claude Code via CCR in OpenClaw

Audience: OpenClaw/OpenCloud agents and operators.

## 1. Default operating loop

The recommended workflow is:

1. **Plan / build with gstack**
   - Use `/office-hours` or `/autoplan` for framing.
   - Do implementation work with Claude Code guided by gstack patterns.
2. **Review with Codex Plugin**
   - Run `/codex:review` after a meaningful build tranche.
   - Use `/codex:adversarial-review` for pressure testing before merge.
3. **Iterate on findings**
   - Fix issues in Claude Code.
   - Re-run `/codex:review` until clean enough.
4. **Finish with QA / ship**
   - Use gstack tools such as `/qa` and `/ship`.

Do not default to Codex Plugin as the main builder for normal development. It is primarily a review and rescue tool.

## 2. Role split

- **gstack**: overall development workflow, planning, QA, ship
- **Codex Plugin**: review, adversarial review, targeted rescue

## 3. Prompt contract for OpenClaw agents

When instructing another agent to use this route, use explicit wording:

```text
Use Claude Code via CCR (Qwen 3.6 Plus).
Launch /home/trader/bin/claude-via-ccr in a PTY.
Do not use plain claude.
Do not use ACP agentId claude for this route.
```

For review workflows:

```text
Use Claude Code via CCR (Qwen 3.6 Plus).
Launch /home/trader/bin/claude-via-ccr in a PTY.
Do the build flow with gstack, then run /codex:review.
Iterate on findings and review again.
```

For rescue tasks:

```text
Use Claude Code via CCR (Qwen 3.6 Plus).
Launch /home/trader/bin/claude-via-ccr in a PTY.
Inside Claude Code, use /codex:rescue to handle the task.
```

## 4. Raw proxy usage

If the task only needs the routed model and not the Claude Code UI or plugins:

Call the CCR endpoint directly:

```text
POST http://127.0.0.1:3456/v1/messages
Headers:
  content-type: application/json
  anthropic-version: 2023-06-01
  x-api-key: any
Body: Anthropic-style messages payload with model: qwen3.6-plus
```

Do not launch Claude Code for pure proxy usage.

## 5. When to use ACP instead

If the task requires native ACP semantics (for example Codex via ACP backend), use:

```text
Use ACP, agentId: codex.
```

Do not mix ACP and CCR descriptions. Treat them as separate routes.

## 6. Common slash commands

Inside the routed Claude Code session:

| Command | Purpose |
|---------|---------|
| `/office-hours` | Product framing and planning (gstack) |
| `/autoplan` | Generate a plan from framing (gstack) |
| `/review` | gstack review |
| `/qa` | QA test a URL (gstack) |
| `/ship` | Ship the branch (gstack) |
| `/codex:review` | Codex Plugin review |
| `/codex:adversarial-review` | Codex Plugin pressure testing |
| `/codex:rescue` | Hand a task to Codex (background) |
| `/codex:status` | Check background Codex jobs |
| `/codex:result` | Get the result of a finished Codex job |

## 7. Integration with OpenClaw agent configs

Add a section in the agent’s AGENTS.md or TOOLS.md:

```markdown
## Claude Code via CCR

Canonical entrypoint:
  command: /home/trader/bin/claude-via-ccr
  route: CCR -> DashScope/Bailian -> qwen3.6-plus

Rules:
  - Do not use plain claude for this route.
  - Do not describe this route as ACP.
  - Launch in PTY when Claude Code UI is needed.
  - Call the raw CCR endpoint when only model proxy is needed.
```

This ensures other agents follow the same contract.

## 8. Verification before use

Before instructing agents, verify:

```bash
curl -sS http://127.0.0.1:3456/health
claude plugin list
ls ~/.claude/skills/gstack/SKILL.md
/home/trader/bin/claude-via-ccr --help
```

All checks should pass.
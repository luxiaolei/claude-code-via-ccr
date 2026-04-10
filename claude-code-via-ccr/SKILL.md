---
name: claude-code-via-ccr
description: Install and operate Claude Code through Claude Code Router (CCR) inside OpenClaw/OpenCloud-style agent environments, using DashScope/Bailian qwen3.6-plus as the routed model backend, Codex Plugin for review, and gstack for day-to-day development workflows. Use when setting up a shared Claude Code via CCR path, teaching agents how to launch the routed Claude Code session instead of plain claude, documenting the correct installation sequence, or running the default develop, review, and iterate loop.
---

# Claude Code via CCR

## Overview

Use this skill to set up and operate a routed **Claude Code** workflow where:

- **Claude Code UI** stays the operator surface
- **CCR** routes model traffic to **DashScope/Bailian `qwen3.6-plus`**
- **Codex Plugin** is used mainly for **review**
- **gstack** is used for **planning, development, QA, and multi-agent execution**

Read `references/install.md` before first install or migration. Read `references/usage.md` when wiring other OpenClaw agents to this route.

## Critical architecture rule

Treat this as a **Claude Code + CCR route**, not as a native ACP backend.

- Do **not** tell agents to use `runtime: "acp"` with `agentId: "claude"` for this path.
- Do **not** describe this path as “ACP Claude Code” unless you explicitly explain that the working implementation is a routed local Claude Code session, not protocol-level ACP compatibility.
- Do **not** use plain `claude` when the goal is to avoid Anthropic membership checks.
- Launch the local wrapper in a PTY: `/home/trader/bin/claude-via-ccr`

If the user truly needs native ACP semantics, use ACP separately, for example Codex via `agentId: "codex"`.

## Quick start

1. Follow `references/install.md` in order.
2. Run `scripts/verify-setup.sh` after installation.
3. Launch Claude Code through CCR:

```bash
/home/trader/bin/claude-via-ccr
```

4. Inside Claude Code, use:

```text
/office-hours
/autoplan
/codex:review --background
/codex:status
/codex:result
/qa
/ship
```

## Installation workflow

Follow this order exactly:

1. Install or verify Claude Code.
2. Install CCR and configure `qwen3.6-plus` in **both** CCR config files.
3. Install the local wrapper script `claude-via-ccr`.
4. Install Codex Plugin for Claude Code.
5. Install gstack into `~/.claude/skills/gstack` and run its setup.
6. Verify the CCR endpoint, plugin registration, and gstack discovery.

See `references/install.md` for the full commands and pitfalls.

## Operating workflow

Use this default loop:

1. **Plan / build with gstack**
   - Use `/office-hours` or `/autoplan` for framing.
   - Do normal implementation work with gstack-guided Claude Code sessions.
2. **Review with Codex Plugin**
   - Run `/codex:review` after a meaningful build tranche.
   - Use `/codex:adversarial-review` for pressure testing before merge or release.
3. **Iterate on findings**
   - Fix issues in Claude Code.
   - Re-run `/codex:review` until clean enough for the next gate.
4. **Finish with QA / ship**
   - Use gstack tools such as `/qa` and `/ship` when appropriate.

Default role split:

- **gstack**: overall development workflow, planning, implementation rhythm, QA, ship
- **Codex Plugin**: review-first second opinion, branch review, targeted rescue when needed

Do not default to Codex Plugin as the main builder when the requested workflow is “normal day-to-day development.”

## Prompt contract for other OpenClaw agents

When another agent should use this route, tell it explicitly:

```text
Use Claude Code via CCR (Qwen 3.6 Plus).
Launch /home/trader/bin/claude-via-ccr in a PTY.
Do not use plain claude.
Do not use ACP agentId claude for this route.
```

When the task needs Codex review inside the routed Claude Code session, say:

```text
Use Claude Code via CCR (Qwen 3.6 Plus).
Launch /home/trader/bin/claude-via-ccr in a PTY.
Do the build flow with gstack, then run /codex:review.
Iterate on findings and review again.
```

When the task only needs the routed model proxy and not the Claude Code UI, call the raw CCR endpoint directly instead of launching Claude Code.

## What to verify before declaring success

Check all of the following:

- `ccr start` or the live router comes up cleanly
- `http://127.0.0.1:3456/health` reports `bailian: true`
- `POST /v1/messages` returns a response from `qwen3.6-plus`
- `claude plugin list` shows `codex@openai-codex`
- `~/.claude/skills/gstack` exists and `./setup` finishes cleanly
- launching `/home/trader/bin/claude-via-ccr` shows slash command discovery for `/codex:*` and `/office-hours`

Use `scripts/verify-setup.sh` for the repeatable local checks.

## Bundled resources

- `references/install.md`: full install, migration, and pitfall guide
- `references/usage.md`: OpenClaw usage patterns and prompt templates
- `scripts/verify-setup.sh`: local validation script for CCR, plugin, and gstack state

# Paseo Life Harness

A personal AI assistant & agentic engineering harness built on **Paseo**, **Tailscale**, **Local LLM (Mac mini + MacBook Air auto-join cluster)**, **Matt Pocock's Skills (`mattskill`)**, **Lauren Tan's `p-stack`**, and **`lhs-v/Ah` (Paper Observatory)**.

> **Public vs. Private Separation**
> This repository contains **only reusable structure, templates, workflows, and sanitized infrastructure scripts**.
> All personal goals, work proposals, private ideas, Tailscale IPs, and API keys live in separate **Private** repositories (`hq`, `work-hub`, `personal-hub`) so private data can never leak into public commits.

---

## Architecture

```text
Paseo Sidebar (Projects on Mac mini)
├── hq            (Private) — Control tower: Annual/Quarterly/Monthly/Weekly/Daily goals, DASHBOARD, inbox
├── ah            (App)     — Paper Observatory (lhs-v/Ah) + MCP connector for automatic paper capture
├── work-hub      (Private) — Doc-first work proposals, ADRs, weekly reports
└── personal-hub  (Private) — Idea backlog, lightweight MVP briefs, devlogs
```

### Multi-Model Routing (Paseo Agent Profiles)

| Profile | Provider / Model | When to use |
|---|---|---|
| `main-neon` | Antigravity / `Gemini 4 Neon` | Main orchestrator, planning, goal alignment, proposals, medium coding |
| `blocker-astra` | Codex / `gpt-6.3-astra` | Stuck/blocked problems, RCA, hardest architecture & debugging (`/paseo-advisor`, `/paseo-committee`) |
| `medium-sol` | Codex / `gpt-6.2-sol` | Medium implementation, refactoring, tests, independent code review |
| `fast-hydrogen` | Antigravity / `Gemini 4 Hydrogen` | Simple implementation, boilerplate, docs, daily briefing |
| `fast-terra` | Codex / `gpt-6.1-terra` | Small code edits, utility scripts, quick test fixes |
| `local-quick` | OpenCode / `Qwen3.8-27B-Uncensored` (Local) | Trivial edits, inbox triage, formatting, local-only zero-cost tasks |

### Coding Pipeline (`mattskill` + `p-stack`)
1. **Design & Decompose (`mattskill`)**: `/grill-me` → `/domain-modeling` → `/to-spec` → `/to-tickets`
2. **Implement & Verify (`p-stack`)**: `/poteto-mode` (restate → reproduce → TDD → `/unslop` → proof of work)

### Local LLM Cluster (Mac mini + MacBook Air Auto-Join)
- Both Macs run `ollama` with `orcarouter/Qwen3.8-27B-Uncensored:latest`.
- Mac mini runs **LiteLLM Proxy** (`least-busy` + 30s automatic failover) fronted to OpenCode (`http://127.0.0.1:4000/v1`).
- MacBook Air runs [ollama-home-guard.sh](infra/macbook-air-worker/ollama-home-guard.sh): automatically starts Ollama bound to its Tailscale IP **only when on AC power and on the home LAN**, and shuts down automatically when unplugged or away.

---

## Quick Start

```bash
# 1. Enable pre-push secret/PII guard for this public repo
git config core.hooksPath .githooks

# 2. Scaffold your private hubs locally
sh scripts/bootstrap-private.sh

# 3. Install global coding skills
npx skills@latest add mattpocock/skills -g --skill '*' -y
npx skills@latest add PickleBoxer/pstack -g --skill '*' -y
```

See [infra/litellm/config.example.yaml](infra/litellm/config.example.yaml) and [infra/macbook-air-worker/setup-macbook-air.sh](infra/macbook-air-worker/setup-macbook-air.sh) for local LLM cluster setup.

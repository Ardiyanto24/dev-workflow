<p align="center">
  <img src="./assets/banner.jpg" alt="General Developer Workflow (/dev-workflow v3.0) — Plan, Execute, Review for Antigravity and Claude Code" width="100%" />
</p>

# General Developer Workflow (`dev-workflow` v3.0.2)

A **zero-dependency**, **domain-agnostic**, end-to-end AI coding workflow for **Antigravity** and **Claude Code** built around the **three universal phases of software delivery**:

```text
Plan (dev-planner) ──▶ Execute (dev-executor, Risk-Routed) ──▶ Review (dev-reviewer, Fail-Closed Security)
```

Designed to work across **any engineering domain** — backend, frontend, data engineering, infrastructure/DevOps, CLI tools, or full-stack monorepos — by adapting automatically to each repository's own `SPEC`, `AGENTS.md` / `CLAUDE.md`, `GIT_GUIDE.md`, domain guides, and ADR conventions.

---

## What's New in v3.0 (Token-Lean & Zero-Dependency)

- **Zero Third-Party Skill Dependencies:** All 10 former external skill dependencies (~108 KB / ~27K–35K tokens per run) are replaced by compact, self-contained internal reference modules inside `skills/dev-workflow/references/` — **zero global system-prompt overhead** in unrelated chats and zero conflict-override tax.
- **Per-Phase Risk-Based Routing (`Low` / `Medium` / `High`):** `dev-planner` tags each Phase based on real blast radius × novelty (not just file count). Orchestrator routes model tier (`fast` / `balanced` / `strong`), commit granularity, and test rigor per Phase while keeping a non-negotiable **Quality Floor** across all tiers.
- **One-Way Auto-Escalation (Fail-Safe):** Tier can automatically ratchet **upward** mid-run (Pre-Edit Surface Escalation if a `Low`/`Medium` executor hits a `High`-risk file; Failure Escalation upgrading attempt 3 after 2 failed retries; Review Tripwire Escalation).
- **2-Layer Fail-Closed Security Review:** `review-kit.md` runs a mandatory **7-Trigger Security Tripwire** on *every* diff. If any single trigger matches (auth, multi-tenant/RBAC, untrusted sinks, state-changing business logic/export/search, crypto/secrets/PII, lockfiles/CI, or unbounded amplification), `dev-reviewer` **must** load `security-review.md` (+ niche cards `security-auth-protocol.md` / `security-ai-llm.md` when applicable).
- **Deterministic Engineering Atomic Sizing (`plan-kit.md`):** Defines atomic tasks by the **ACID Stop Test** (1 self-contained, verifiable commit unit including its own unit tests — never physics micro-splitting into standalone DTO/wiring/test tasks), backed by Mandatory Merge Rules, a Hard Budget (`Compact`: `1–5` tasks / `1` Phase; `Full`: `6–15` tasks / `2–4` Phases; **Hard Ceiling `<= 18` tasks & `<= 4` Phases**), and an Orchestrator Budget Gate so breakdown granularity stays consistent across devices and AI models.
- **Shared `## Context Digest` Blackboard:** A `<= 15`-line summary in `tasks/plan.md` (files/symbols, active invariants, gotchas) updated after each Phase so fresh executors and `dev-reviewer` never re-scan the repo from scratch.

---

## Core Roles & Internal Reference Architecture

| Role | Baseline Modules *(loaded once)* | Lazy Modules *(loaded only when triggered)* |
|---|---|---|
| **`dev-planner`** | `plan-kit.md`, `contracts.md` | `adr-guide.md` *(only for expensive-to-reverse decisions)* |
| **`dev-executor`** | `clean-execution.md`, `dev-git` | `debug-protocol.md` *(only on verification failure)*, `adr-guide.md` *(final Phase only)* |
| **`dev-reviewer`** | `review-kit.md` *(with 7-Trigger Tripwire)*, `contracts.md` | `security-review.md` *(mandatory if any trigger fires)*, `security-auth-protocol.md`, `security-ai-llm.md`, `adr-guide.md`, `dev-git` |

Plus two standalone user-invocable skills bundled in the plugin:
- **`/dev-git`:** Lightweight, repo-aware git discipline (`Repo GIT_GUIDE.md > dev-git`).
- **`/roadmap-builder`:** Token-friendly `docs/ROADMAP.md` generator (`MX` Milestone -> `FX` Work Block -> `[FX.Y]` Slice).

---

## Execution Modes (`/dev-workflow`)

| Mode | Trigger | Behavior |
|---|---|---|
| `semi-auto` *(default)* | `/dev-workflow <request>` | Interactive `dev-planner` -> Approval Gate -> Risk-Routed `dev-executor` -> `dev-reviewer` (`autopilot`) -> Release Gate |
| `autopilot` | `/dev-workflow autopilot <request>` | Self-interview `dev-planner` (no pause) -> Risk-Routed `dev-executor` -> `dev-reviewer` (`autopilot`) -> Release Gate |
| `manual` | `/dev-workflow manual <request>` | Interactive `dev-planner` -> Approval Gate -> Risk-Routed `dev-executor` -> `dev-reviewer` (`manual`, pauses after Phase A report) |
| `quick` | `/dev-workflow quick <request>` | Compact 1-Phase plan -> `dev-executor` -> `dev-reviewer` (`autopilot`) -> Release Gate |
| `plan` | `/dev-workflow plan <request>` | Runs `dev-planner` only and stops after delivering `tasks/plan.md`, `tasks/todo.md`, and `Proposed` ADRs |
| `review` | `/dev-workflow review` | Runs `dev-reviewer` directly against `<base_ref>...HEAD` + uncommitted changes on the active branch |
| `batch-prep` | `/dev-workflow batch-prep <F1, F2, ...>` | 10–15 min upfront interview across an `FX` work-block queue -> writes lean `<= 3 KB` `tasks/batch_brief.md` |
| `batch` | `/dev-workflow batch [F1, F2, ...]` | Unattended Just-in-Time `FX`-level loop on stacked local branches with 3-Tier Guardrails & Batch Run Report (`tasks/batch_report.md`, 100% local) |

*(Append `--risk=high` to force `High` tier across all Phases.)*

## Precedence Hierarchy

```text
Repo SPEC (read-only) > Repo Guides (AGENTS.md, GIT_GUIDE.md, docs/guide/*) > dev-workflow / dev-git contracts
```

> **Note on `antislop` (optional, NOT required):** If you also install [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) for UI/frontend work, keep its always-on plugin rule **disabled** so it does not interrupt `/dev-workflow`. Invoke `/antislop` manually only when needed.

---

## Installation & Setup (Zero External Dependencies)

### 1. Clone this repository

```bash
git clone https://github.com/Ardiyanto24/dev-workflow.git
cd dev-workflow
```

### 2. Install and verify

**Windows (PowerShell):**

```powershell
# Install for both Antigravity and Claude Code, then verify the bundle:
.\scripts\install.ps1

# Or target only one platform:
.\scripts\install.ps1 -Target antigravity
.\scripts\install.ps1 -Target claude
```

**macOS / Linux (Bash):**

```bash
# Install for both Antigravity and Claude Code, then verify the bundle:
./scripts/install.sh

# Or target only one platform:
./scripts/install.sh antigravity
./scripts/install.sh claude
```

### 3. Verify installation anytime (without reinstalling)

```powershell
.\scripts\check-deps.ps1              # Windows (all | antigravity | claude)
```

```bash
./scripts/check-deps.sh               # macOS / Linux (all | antigravity | claude)
```

---

## Repository Layout

```text
dev-workflow/
├── assets/
│   └── banner.jpg
├── LICENSE                                  # MIT License
├── plugin.json                              # Antigravity plugin manifest (v3.0.0)
├── README.md
├── agents/                                  # Antigravity subagents
│   ├── dev-planner.md
│   ├── dev-executor.md
│   └── dev-reviewer.md
├── skills/                                  # Antigravity skills
│   ├── dev-workflow/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── contracts.md                 # Shared schemas & Context Digest
│   │       ├── plan-kit.md                  # dev-planner baseline
│   │       ├── clean-execution.md           # dev-executor baseline
│   │       ├── debug-protocol.md            # dev-executor lazy (on failure)
│   │       ├── adr-guide.md                 # Shared lazy ADR guide
│   │       ├── review-kit.md                # dev-reviewer baseline + 7-Trigger Tripwire
│   │       ├── security-review.md           # dev-reviewer lazy (mandatory on trigger)
│   │       ├── security-auth-protocol.md    # dev-reviewer niche card (Auth/HTTP)
│   │       ├── security-ai-llm.md           # dev-reviewer niche card (AI/LLM/MCP)
│   │       ├── batch-mode.md
│   │       └── release-checklist.md
│   ├── dev-git/SKILL.md
│   └── roadmap-builder/SKILL.md
├── claude-code/                             # Native Claude Code mirror
│   ├── .claude-plugin/plugin.json
│   ├── agents/
│   └── skills/
└── scripts/
    ├── install.ps1 / install.sh
    └── check-deps.ps1 / check-deps.sh
```

---

## Credits & License

- Concepts in v3.0's internal reference modules were inspired by open-source engineering practices from [Addy Osmani (`agent-skills`)](https://github.com/addyosmani/agent-skills), [Dietrich Gebert (`ponytail`)](https://github.com/DietrichGebert/ponytail), and [Cloudflare (`security-audit-skill`)](https://github.com/cloudflare/security-audit-skill), distilled and rewritten from scratch into a zero-dependency workflow.
- Licensed under the [MIT License](./LICENSE).

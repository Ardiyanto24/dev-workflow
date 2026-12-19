<p align="center">
  <img src="./assets/banner.jpg" alt="dev-workflow v2.2 — Plan, Execute, Review for Antigravity and Claude Code" width="100%" />
</p>

# Dev Workflow Plugin (`dev-workflow` v2.2.0)

End-to-end development orchestration bundle for **Antigravity** and **Claude Code**, coordinating three isolated, conflict-resolved subagents (**`dev-planner`**, **`dev-executor`**, **`dev-reviewer`**) plus the lightweight **`/dev-git`** discipline skill.

---

## Included Components

- **Skills**
  - `/dev-workflow` — Orchestrates `Plan -> Execute (Phase-by-Phase with Smart Hybrid Executor Reuse) -> Review (once at completion) -> Release Gate` with persisted `Base ref` resume support, dirty-tree protection, structured Phase handoffs, and Step 5 Release/Archive checklist.
  - `/dev-git` — Lightweight, repo-aware git discipline skill (`Repo GIT_GUIDE.md > dev-git`) covering branching, local pre-commit secret/diff checks, anti-data-in-git, atomic Conventional Commits, and no-evidence-destruction failure rules.
- **Subagents**
  - `dev-planner` — Reads existing repo SPEC (strictly read-only), guides (including cross-domain overlapping guides), and codebase; clarifies gaps one question at a time in chat with Context + Options A–D; outputs `tasks/plan.md`, `tasks/todo.md`, and `Proposed` ADRs (Compact or Full scale).
  - `dev-executor` — Executes strictly one Phase at a time, Task-by-Task, with Smart Hybrid Reuse (Delta Guide Read + Cross-Domain Safety Net), Lazy-Loaded conditional skills (`debugging-and-error-recovery` only on failure, `documentation-and-adrs` only on final Phase), `ponytail` minimalism, Pragmatic Testing, Anti-Weakening Guard, max 3 debug retries, atomic commits, and Mandatory ADR Gate.
  - `dev-reviewer` — Runs once after 100% of implementation checklists are `[x]` across `<base_ref>...HEAD` + uncommitted changes; performs a unified 5-axis Phase A Read-Only Audit (Spec Traceability, Security, `ponytail-review`, Anti-Weakening, Guides + ADR Lifecycle) and optional Phase B minimal auto-fix (max 2 rounds).

## Execution Modes

| Mode | Trigger | Behavior |
|---|---|---|
| `semi-auto` *(default)* | `/dev-workflow <request>` | Interactive `dev-planner` -> Approval Gate -> auto `dev-executor` (Phase-by-Phase) -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `autopilot` | `/dev-workflow autopilot <request>` | Self-interview `dev-planner` (no pause) -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `manual` | `/dev-workflow manual <request>` | Interactive `dev-planner` -> Approval Gate -> auto `dev-executor` -> `dev-reviewer` (`manual`, pauses after Phase A report) |
| `quick` | `/dev-workflow quick <request>` | Compact 1-Phase plan -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `plan` | `/dev-workflow plan <request>` | Runs `dev-planner` only and stops after delivering `tasks/plan.md`, `tasks/todo.md`, and `Proposed` ADRs |
| `review` | `/dev-workflow review` | Runs `dev-reviewer` directly against `<base_ref>...HEAD` + uncommitted changes on the active branch |
| `overnight-prep` | `/dev-workflow overnight-prep <F1, F2, ...>` | 10–15 min pre-bed interview across a feature queue -> writes `tasks/overnight_brief.md` with Locked Decisions (without guessing downstream code) |
| `overnight` | `/dev-workflow overnight [F1, F2, ...]` | Unattended Just-in-Time multi-feature loop (`Plan -> Execute -> Review` per feature) on stacked local branches with 3-Tier Guardrails & Morning Briefing (`tasks/overnight_report.md`, 100% local, zero push/PR/merge) |

## Precedence Hierarchy

When instructions across documents or skills conflict, `dev-workflow` enforces one strict hierarchy (without modifying third-party skill files):

```text
Repo SPEC (read-only) > Repo Guides (AGENTS.md, GIT_GUIDE.md, docs/guide/*) > dev-workflow / dev-git contracts > Underlying generic skills
```

---

## Required Third-Party Supporting Skills

`dev-workflow` builds on **10 third-party skills** from 3 upstream repositories. None of those upstream files are modified — conflict resolution is enforced inside `dev-workflow`.

| # | Skill Name | Used By | Upstream Repository |
|---|---|---|---|
| 1 | `spec-driven-development` | `dev-planner` *(read-only validator)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 2 | `interview-me` | `dev-planner` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 3 | `planning-and-task-breakdown` | `dev-planner` *(methodology only)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 4 | `documentation-and-adrs` | `dev-planner`, `dev-executor`, `dev-reviewer` *(ADR lifecycle)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 5 | `incremental-implementation` | `dev-executor` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 6 | `debugging-and-error-recovery` | `dev-executor` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 7 | `security-and-hardening` | `dev-reviewer` *(pattern catalog only)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 8 | `ponytail` | `dev-executor` *(level `full`)* | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| 9 | `ponytail-review` | `dev-reviewer` *(non-security only)* | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| 10 | `security-audit` | `dev-reviewer` *(guidance mode)* | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) |

### Installing Third-Party Skills on a New Computer

1. **Addy Osmani `agent-skills`** *(provides skills #1–7)*:
   - Antigravity: `agy plugin install https://github.com/addyosmani/agent-skills`
   - Claude Code / generic skills CLI: `npx skills add addyosmani/agent-skills -g` (or install as Claude Code plugin from `addyosmani/agent-skills`)
2. **Ponytail** *(provides `ponytail` and `ponytail-review`, #8–9)*:
   - `npx skills add DietrichGebert/ponytail -g`
3. **Cloudflare Security Audit** *(provides `security-audit`, #10)*:
   - `npx skills add cloudflare/security-audit-skill -g`

> **Note on `antislop` (optional, NOT required):** If you also install [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) for frontend/UI work, keep its always-on plugin rule **disabled** so it does not interrupt `/dev-workflow` (especially `autopilot` mode). Invoke `/antislop` manually only when working on UI/copy.

---

## Setup on a New Computer

### 1. Clone this repository

```bash
git clone https://github.com/Ardiyanto24/dev-workflow.git
cd dev-workflow
```

### 2. Install `dev-workflow` and check all dependencies

**Windows (PowerShell):**

```powershell
# Install for both Antigravity and Claude Code, then run dependency checks:
.\scripts\install.ps1

# Or target only one platform:
.\scripts\install.ps1 -Target antigravity
.\scripts\install.ps1 -Target claude
```

**macOS / Linux (Bash):**

```bash
# Install for both Antigravity and Claude Code, then run dependency checks:
./scripts/install.sh

# Or target only one platform:
./scripts/install.sh antigravity
./scripts/install.sh claude
```

### 3. Check third-party skill status anytime (without reinstalling)

**Windows (PowerShell):**

```powershell
.\scripts\check-deps.ps1              # checks both Antigravity and Claude Code
.\scripts\check-deps.ps1 -Target antigravity
.\scripts\check-deps.ps1 -Target claude
```

**macOS / Linux (Bash):**

```bash
./scripts/check-deps.sh               # checks both Antigravity and Claude Code
./scripts/check-deps.sh antigravity
./scripts/check-deps.sh claude
```

The checker verifies all core `dev-workflow` files **and** all 10 required third-party skills, flagging any `[MISSING]` skill with its upstream repository URL.

---

## Repository Layout

```text
dev-workflow/
├── assets/
│   └── banner.jpg                           # GitHub README header banner
├── plugin.json                              # Antigravity plugin manifest
├── README.md
├── agents/                                  # Antigravity subagents
│   ├── dev-planner.md
│   ├── dev-executor.md
│   └── dev-reviewer.md
├── skills/                                  # Antigravity skills
│   ├── dev-workflow/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── contracts.md
│   │       ├── overnight-mode.md
│   │       └── release-checklist.md
│   └── dev-git/
│       └── SKILL.md
├── claude-code/                             # Native Claude Code bundle
│   ├── .claude-plugin/plugin.json
│   ├── agents/
│   │   ├── dev-planner.md
│   │   ├── dev-executor.md
│   │   └── dev-reviewer.md
│   └── skills/
│       ├── dev-workflow/
│       │   ├── SKILL.md
│       │   └── references/
│       │       ├── contracts.md
│       │       ├── overnight-mode.md
│       │       └── release-checklist.md
│       └── dev-git/
│           └── SKILL.md
└── scripts/
    ├── install.ps1                          # Windows installer + dep check
    ├── install.sh                           # macOS/Linux installer + dep check
    ├── check-deps.ps1                       # Windows prerequisite checker
    └── check-deps.sh                        # macOS/Linux prerequisite checker
```

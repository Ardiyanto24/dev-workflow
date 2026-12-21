<p align="center">
  <img src="./assets/banner.jpg" alt="General Developer Workflow (/dev-workflow v2.2) — Plan, Execute, Review for Antigravity and Claude Code" width="100%" />
</p>

# General Developer Workflow (`dev-workflow` v2.3.2)

A **domain-agnostic**, end-to-end AI coding workflow for **Antigravity** and **Claude Code** built around the **three universal phases of software delivery**:

```text
Plan (dev-planner) ──▶ Execute (dev-executor) ──▶ Review (dev-reviewer)
```

Designed to work across **any engineering domain** — backend, frontend, data engineering, infrastructure/DevOps, CLI tools, or full-stack monorepos — by adapting automatically to each repository's own `SPEC`, `AGENTS.md` / `CLAUDE.md`, `GIT_GUIDE.md`, domain guides, and ADR conventions.

---

## Why 3 Core Phases?

Adding 7–9 rigid phases slows iteration, burns cold-start tokens, and loses context across handoffs. Instead, **General Developer Workflow** keeps a crisp **3-phase core** while folding specialized discipline cleanly inside each role:

- **`dev-planner` (Plan):** Reads existing repo `SPEC` (strictly read-only, section-scoped), guides, ADRs, and codebase; in **Frontend-First** repos reads agreed UI designs FIRST and distills them once into `## UI-to-API/DB Contract` (`[UI-GAP]` additive mapping); clarifies gaps one question at a time in chat (`Context -> Question -> Options A–D`); drafts `Status: Proposed` ADRs for expensive-to-reverse decisions; outputs lean `Pointer > Prose` Compact (`<= 40` lines) or Full (`<= 80` lines) `tasks/plan.md` + `tasks/todo.md` (1 `FX` = 1 plan).
- **`dev-executor` (Execute):** Runs Phase-by-Phase and Task-by-Task with **Reuse-by-Default Single Feature Executor** (explicit `Already loaded` vs `New delta` reads + Cross-Domain Safety Net + UI Read Discipline — resets fresh only at `>= 12` Tasks / `>= 4` Phases, heavy debugging, or an unrelated subsystem), Lazy-Loaded conditional skills, `ponytail` minimalism, Pragmatic Testing, Anti-Weakening Guard, bounded root-cause debugging (max 3 retries), atomic commits (`Repo GIT_GUIDE.md > dev-git`), and a Mandatory ADR Gate on the final implementation Phase.
- **`dev-reviewer` (Review):** Runs **once per `FX` work block** across `<base_ref>...HEAD` + uncommitted changes; performs a unified 5-axis Phase A Read-Only Audit (**Spec & Acceptance Criteria Traceability**, **Security**, **`ponytail-review` Non-Security**, **Anti-Weakening**, **Guide Compliance & ADR Lifecycle**) plus optional Phase B minimal auto-fix (max 2 rounds).
- **`/dev-git` (Git Discipline):** Lightweight, repo-aware git skill (`Repo GIT_GUIDE.md > dev-git`) covering safe branching, local staged-diff & secret checks, anti-data-in-git, atomic Conventional Commits, and no-evidence-destruction failure rules.
- **`/roadmap-builder` (Universal Roadmap Standard):** Builds or standardizes a token-friendly `docs/ROADMAP.md` using the universal 3-level hierarchy (**`MX` Milestone -> `FX` Work Block [~6–16 Tasks, 1 `/dev-workflow` cycle] -> `[FX.Y]` Slice**) with an Execution Index Table, section-level `SPEC`/`GUIDE`/UI pointers, Mermaid dependency graph, Execution Waves, and Safe-Stop Guarantees across Web, Data Engineering, Backend, Mobile, and Infra projects.

---

## Execution Modes (`/dev-workflow`)

| Mode | Trigger | Behavior |
|---|---|---|
| `semi-auto` *(default)* | `/dev-workflow <request>` | Interactive `dev-planner` -> Approval Gate -> auto `dev-executor` (Phase-by-Phase) -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `autopilot` | `/dev-workflow autopilot <request>` | Self-interview `dev-planner` (no pause) -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `manual` | `/dev-workflow manual <request>` | Interactive `dev-planner` -> Approval Gate -> auto `dev-executor` -> `dev-reviewer` (`manual`, pauses after Phase A report) |
| `quick` | `/dev-workflow quick <request>` | Compact 1-Phase plan -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate |
| `plan` | `/dev-workflow plan <request>` | Runs `dev-planner` only and stops after delivering `tasks/plan.md`, `tasks/todo.md`, and `Proposed` ADRs |
| `review` | `/dev-workflow review` | Runs `dev-reviewer` directly against `<base_ref>...HEAD` + uncommitted changes on the active branch |
| `overnight-prep` | `/dev-workflow overnight-prep <F1, F2, ...>` | 10–15 min pre-bed interview across an `FX` work-block queue -> writes a lean `<= 3 KB` `tasks/overnight_brief.md` with Locked Decisions (zero duplicated SPEC prose) |
| `overnight` | `/dev-workflow overnight [F1, F2, ...]` | Unattended Just-in-Time `FX`-level loop (1× `dev-planner` reused up to 2–3 `FX` per `MX` -> `dev-executor` -> 1× `dev-reviewer` per `FX`) on stacked local branches with 3-Tier Guardrails & Morning Briefing (`tasks/overnight_report.md`, 100% local, zero push/PR/merge) |

## Precedence Hierarchy

When instructions across project documents or third-party skills conflict, `dev-workflow` enforces one strict hierarchy — **without modifying any upstream third-party skill files**:

```text
Repo SPEC (read-only) > Repo Guides (AGENTS.md, GIT_GUIDE.md, docs/guide/*) > dev-workflow / dev-git contracts > Underlying generic skills
```

---

## Required Third-Party Supporting Skills

`dev-workflow` orchestrates **10 third-party skills** from 3 open-source upstream repositories. **None of those upstream files are bundled, copied, or redistributed in this repository** — install them directly from their original authors below:

| # | Skill Name | Used By | Upstream Repository |
|---|---|---|---|
| 1 | `spec-driven-development` | `dev-planner` *(read-only validator)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 2 | `interview-me` | `dev-planner` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 3 | `planning-and-task-breakdown` | `dev-planner` *(methodology only)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 4 | `documentation-and-adrs` | `dev-planner`, `dev-executor`, `dev-reviewer` *(ADR lifecycle)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 5 | `incremental-implementation` | `dev-executor` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 6 | `debugging-and-error-recovery` | `dev-executor` *(lazy-loaded on failure)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 7 | `security-and-hardening` | `dev-reviewer` *(pattern catalog only)* | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) |
| 8 | `ponytail` | `dev-executor` *(level `full`)* | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| 9 | `ponytail-review` | `dev-reviewer` *(non-security only)* | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) |
| 10 | `security-audit` | `dev-reviewer` *(guidance mode)* | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) |

### Installing Third-Party Skills

1. **Addy Osmani `agent-skills`** *(skills #1–7)*:
   - Antigravity: `agy plugin install https://github.com/addyosmani/agent-skills`
   - Claude Code / generic skills CLI: `npx skills add addyosmani/agent-skills -g`
2. **Ponytail** *(skills #8–9)*:
   - `npx skills add DietrichGebert/ponytail -g`
3. **Cloudflare Security Audit** *(skill #10)*:
   - `npx skills add cloudflare/security-audit-skill -g`

> **Note on `antislop` (optional, NOT required):** If you also install [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) for UI/frontend work, keep its always-on plugin rule **disabled** so it does not interrupt `/dev-workflow` (especially `autopilot` / `overnight` modes). Invoke `/antislop` manually only when needed.

---

## Installation & Setup

### 1. Clone this repository

```bash
git clone https://github.com/Ardiyanto24/dev-workflow.git
cd dev-workflow
```

### 2. Install and verify all dependencies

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

---

## Repository Layout

```text
dev-workflow/
├── assets/
│   └── banner.jpg                           # GitHub README header banner
├── LICENSE                                  # MIT License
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
│   ├── dev-git/
│   │   └── SKILL.md
│   └── roadmap-builder/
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
│       ├── dev-git/
│       │   └── SKILL.md
│       └── roadmap-builder/
│           └── SKILL.md
└── scripts/
    ├── install.ps1                          # Windows installer + dep check
    ├── install.sh                           # macOS/Linux installer + dep check
    ├── check-deps.ps1                       # Windows prerequisite checker
    └── check-deps.sh                        # macOS/Linux prerequisite checker
```

---

## Credits & License

- Built to orchestrate and harmonize open-source engineering skills created by [Addy Osmani (`agent-skills`)](https://github.com/addyosmani/agent-skills), [Dietrich Gebert (`ponytail`)](https://github.com/DietrichGebert/ponytail), and [Cloudflare (`security-audit-skill`)](https://github.com/cloudflare/security-audit-skill). All third-party skills remain the property of their respective authors and are installed separately from their upstream repositories.
- This repository is licensed under the [MIT License](./LICENSE).

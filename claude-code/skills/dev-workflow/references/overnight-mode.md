# Overnight Multi-Feature Mode (`overnight-prep` & `overnight`)

Runbook for unattended multi-feature execution (e.g., `F3.1 -> F3.2 -> F3.3`) while preserving human control over architectural decisions, stacked local branch safety, and zero remote mutations until morning review.

> **Why 2 Stages?** Downstream features (like `F3.2`) depend on the **actual code, column names, macros, and ADRs** produced by upstream features (`F3.1`). Writing detailed `todo.md` checklists before `F3.1` is coded creates stale guesses. Instead, **`overnight-prep`** locks only high-level SPEC/design decisions before bed, while **`overnight`** runs **Just-in-Time `dev-planner`** for each feature *immediately after* its predecessor finishes!

---

## Stage 1: `overnight-prep` (Pre-Bed Decision Lock — 10–15 min Awake)

Trigger: `/dev-workflow overnight-prep <feature1, feature2, ...>`

### Procedure
1. **Preflight:** Verify clean working tree (Dirty-Tree Guard), active integration branch (`staging` if present, else `main`), and confirm no conflicting active `tasks/todo.md`.
2. **Read Permanent Truths Across Queue:** Read the repository's `ROADMAP`, `SPEC` files (read-only), existing ADRs, and domain-relevant guides (`AGENTS.md`, `GIT_GUIDE.md`, `docs/guide/*`) for every feature in the requested queue.
3. **Do NOT Write Detailed Downstream Plans Yet:** Do **not** generate `tasks/todo.md` for `feature2..N` whose predecessor code does not exist yet.
4. **Focused Human-Decision Interview (1 Question at a Time in Plain Chat):**
   - Identify ONLY high-level SPEC, contract, scope, or expensive-to-reverse architectural ambiguities across `feature1..N`.
   - Ask **strictly one question at a time** in plain chat using `dev-planner`'s format: **Context / Why** (naming which feature in the queue) -> **Question** -> **Options A–C/D (+ Recommendation)**. Never use `ask_question` / `AskUserQuestion`.
5. **Write `tasks/overnight_brief.md`:** Save all locked decisions using the template below, then **stop cleanly** and hand back to the user so they can review the brief and launch `/dev-workflow overnight` when ready to sleep.
   - Remind the user of unattended terminal readiness (see **Platform Unattended Tips** at bottom).

### `tasks/overnight_brief.md` Template

```markdown
# Overnight Decision Brief: <Milestone / Queue Title>

- **Created:** `<YYYY-MM-DD HH:MM>`
- **Start Base Branch:** `<staging | main> (<short-sha>)`
- **Branch Strategy:** Stacked Local Branches (`100% local — ZERO git push / PR / merge / prod commands`)
- **Blocker Policy:** Halt queue cleanly on unresolved blocker or Tier 3 Red-Line ambiguity (preserve all completed upstream branches)

## Feature Queue & Dependencies
1. `<F3.1>` — `<short goal>` (branch: `feat/<slug-1>`, depends on: `<staging|main>`)
2. `<F3.2>` — `<short goal>` (branch: `feat/<slug-2>`, depends on: `feat/<slug-1>`)
3. `<F3.3>` — `<short goal>` (branch: `feat/<slug-3>`, depends on: `feat/<slug-2>`)

## Locked Decisions per Feature

### 1. `<F3.1>`
- **SPEC source(s):** `<paths, read-only>`
- **Locked Decisions:**
  - **D1 (Confirmed — Option B):** <decision + rationale>
- **Expected Outputs for Downstream:** <key modules, tables, macros, or contracts F3.2 will build on>
- **Explicit Out of Scope:** <non-goals>

### 2. `<F3.2>`
- **SPEC source(s):** `<paths, read-only>`
- **Locked Decisions:**
  - **D1 (Confirmed — Option A):** <decision + rationale>
- **Expected Outputs for Downstream:** <...>
- **Explicit Out of Scope:** <...>

## Overnight Guardrails
- Allowed autonomously: local branch creation, local atomic commits, local tests/linters/Docker/DB, `dev-reviewer` autopilot fixes, and local archiving of completed `tasks/{plan,todo}.md` to `tasks/archive/`.
- Strictly forbidden overnight: `git push`, opening/merging PRs, pushing release tags, `terraform apply`, production DB/DWH mutations, or modifying existing files in `tasks/archive/`.
```

---

## Stage 2: `overnight` (Unattended Just-in-Time Queue Execution)

Trigger:
- `/dev-workflow overnight` *(reads `tasks/overnight_brief.md`)*
- `/dev-workflow overnight <feature1, feature2, ...>` *(no-brief direct mode: runs Just-in-Time `dev-planner` with 3-Tier Decision Guardrails)*

### Hard Overnight Safety Invariants
1. **100% Local Only:** NEVER execute `git push`, open/merge PRs, push release tags, modify remotes, or run live production commands.
2. **Stacked Local Branches (Clean Per-Feature Diffs):**
   - Feature 1 branches from the integration branch (`staging` if present, else `main`), with `Base ref: <parent> (<sha>)`.
   - Each dependent Feature `k` branches directly from Feature `k-1`'s finished local branch (`Base ref: <feat-k-1-branch> (<sha>)`), ensuring `dev-reviewer` audits ONLY Feature `k`'s true incremental diff (`<base_ref>...HEAD`) and each feature stays independently reviewable/revertible in the morning.
3. **Never Guess on Tier 3 Red-Lines:** Apply the **3-Tier Decision Guardrails** below whenever an unforeseen ambiguity arises during Just-in-Time planning.
4. **Local-Only Inter-Feature Archive:** After Feature `k` passes `dev-reviewer` with `Verdict: Ship.`, immediately archive Feature `k`'s `tasks/plan.md` & `tasks/todo.md` locally into `tasks/archive/` (matching existing archive naming convention; never modify/delete prior archive files; never `git push`) so `tasks/` is clean for Feature `k+1`.
5. **Halt-on-Blocker Preservation:** If Feature `k` halts (Tier 3 Red-Line, `dev-executor` exhausting 3 debug retries, or `dev-reviewer` leaving unresolved `Must fix` after 2 rounds), **stop the queue immediately** — leave Feature `k`'s working tree evidence preserved on its branch, keep Features `1..k-1` 100% clean on their branches, write/update `tasks/overnight_report.md`, and end cleanly.

### 3-Tier Decision Guardrails (For Unforeseen or No-Brief Ambiguities)

| Tier | Condition | Required Overnight Action |
|---|---|---|
| **Tier 1 — Standard / Reversible** | Clear answer implied by `SPEC > Repo Guides > Existing ADRs`, or easily reversible local engineering choice. | Self-decide, log under `## Clarifications, Decisions & Assumptions` (and `Proposed` ADR if expensive-to-reverse), and **proceed**. |
| **Tier 2 — Bounded Ambiguity** | Two reasonable options exist, neither contradicts SPEC/ADRs, and the choice is additive, conservative, and reversible without data/security/PII risk. | Pick the **safest, most conservative, reversible** option, tag it **`[NEEDS MORNING CONFIRMATION]`** in `tasks/plan.md` AND `tasks/overnight_report.md`, and **proceed**. |
| **Tier 3 — Red-Line Hard Stop** | Contradicts SPEC or `Accepted` ADR; requires live secrets/prod credentials/`git push`/`terraform apply`/destructive action; or involves irreversible business/financial/PII/security contract ambiguity absent from SPEC. | **NEVER guess.** Return `TIER_3_HALT` with **Context / Why + Question + Options A–D**, record it in `tasks/overnight_report.md`, and **halt the queue safely**. |

### Queue Execution Loop (Per Feature `k` in Order)

Initialize `tasks/overnight_report.md` before Feature 1 starts and update it after every feature completes or halts:

1. **Branch Setup (`k`):**
   - Confirm clean working tree from previous step.
   - Determine parent ref: `<integration_branch>` for `k = 1`, or `<feat-(k-1)-branch>` for dependent `k > 1`.
   - Record `<base_ref>` (`<parent-branch> (<short-sha>)`) before creating Feature `k`'s branch.
2. **Just-in-Time Planning (`dev-planner` in `autopilot` mode):**
   - Pass Feature `k`'s goal, `<base_ref>`, `tasks/overnight_brief.md` (if present — Locked Decisions for Feature `k` count as confirmed user answers), plus paths to Features `1..k-1`'s archived `*_plan.md` (`## Execution Log` & `Accepted` ADRs) so `dev-planner` reads the **actual implemented code & contracts** now on disk!
   - Instruct `dev-planner` to enforce the **3-Tier Decision Guardrails** and return `TIER_3_HALT` if a Tier 3 Red-Line is hit.
   - If `dev-planner` returns `TIER_3_HALT`: log the exact Context + Question + Options A–D to `tasks/overnight_report.md` (`HALTED — TIER 3`) and **stop the queue**.
3. **Phase-by-Phase Execution (`dev-executor`):**
   - Run standard Step 2 loop (Smart Hybrid Reuse, Delta Guide Read, Lazy-Load Skills, Anti-Weakening Guard, max 3 debug retries, Mandatory ADR Gate on final Phase).
   - If `dev-executor` halts after 3 retries: preserve working tree evidence, log `Blocker Diagnosis` to `tasks/overnight_report.md` (`HALTED — EXECUTOR BLOCKER`), and **stop the queue**.
4. **Final Feature Review (`dev-reviewer` in `autopilot` mode):**
   - Run standard Step 3 (5-axis audit across `<base_ref>...HEAD`, max 2 fix rounds).
   - If `dev-reviewer` escalates an unresolved `Must fix` or architectural blocker: log exact findings to `tasks/overnight_report.md` (`HALTED — REVIEW BLOCKER`), and **stop the queue**.
5. **Local Transition & Checkpoint Report:**
   - Once `dev-reviewer` returns `Verdict: Ship.` with a clean working tree:
     - Archive Feature `k`'s `tasks/plan.md` & `tasks/todo.md` locally to `tasks/archive/` matching the repo's existing naming convention (never modify prior archive files; never push).
     - Append Feature `k`'s completed summary (`SHIPPED LOCALLY`, branch, commit count, review verdict, ADRs, and any `[NEEDS MORNING CONFIRMATION]` items) to `tasks/overnight_report.md`.
   - Automatically advance to Feature `k+1`!
6. **Morning Completion:**
   - After the final feature completes (or upon any clean halt), finalize `tasks/overnight_report.md` and present a concise summary waiting for morning user approval before any push/PR/merge.

---

## Morning Briefing Template (`tasks/overnight_report.md`)

```markdown
# Overnight Run Report: <Milestone / Queue Title>

- **Run started / finished:** `<start>` -> `<end>`
- **Brief source:** `tasks/overnight_brief.md` *(or `none — direct overnight autopilot`)*
- **Remote actions taken:** `NONE (100% local — awaiting morning review & approval)`

## Summary Table

| # | Feature | Local Branch | Base Ref | Status | Commits | Review Verdict | ADRs |
|---|---|---|---|---|---|---|---|
| 1 | `F3.1` | `feat/...` | `staging (<sha>)` | `SHIPPED LOCALLY` | `N` | `Ship.` | `ADR-029, ADR-030` |
| 2 | `F3.2` | `feat/...` | `feat/... (<sha>)` | `SHIPPED LOCALLY` | `M` | `Ship.` | `ADR-031` |
| 3 | `F3.3` | `feat/...` | `feat/... (<sha>)` | `HALTED` / `SKIPPED` | `—` | `—` | `—` |

## Items Needing Morning Confirmation (`[NEEDS MORNING CONFIRMATION]`)
*(Tier 2 conservative autopilot decisions — verify before pushing/opening PRs, or `none`)*
- `[F3.2]` <Decision made + conservative rationale + how to revise if needed>

## Halted Blocker / Open Questions
*(Include only if a feature halted; omit if all features shipped locally)*
- **Halted Feature:** `<F3.x>` (branch `<branch>`)
- **Reason:** `TIER_3_HALT | EXECUTOR BLOCKER | REVIEW BLOCKER`
- **Details / Question (Context + Options A–D):** <...>

## Morning Release Sequence (Awaiting Explicit User Approval)
1. Inspect diffs per branch: `git log --oneline <base_ref>..HEAD`
2. Approve & run Step 5 Release Checklist in stack order (`feat/F3.1` -> `feat/F3.2` -> `feat/F3.3`)
```

---

## Platform Unattended Readiness Tips

Even when `/dev-workflow overnight` never asks workflow questions, OS/IDE terminal approval prompts will pause execution if every shell command requires a manual click:

- **Antigravity:** Pair `/dev-workflow overnight` with **`/goal`** so the agent keeps driving through the full queue without stopping early, and ensure your terminal execution policy allows safe local dev commands (`git`, `uv`, `pytest`, `ruff`, `mypy`, `dbt`, `sqlfluff`, `docker`).
- **Claude Code:** Pre-allow safe local commands in `.claude/settings.local.json` (`Bash(uv:*)`, `Bash(pytest:*)`, `Bash(ruff:*)`, `Bash(mypy:*)`, `Bash(sqlfluff:*)`, `Bash(dbt:*)`, `Bash(docker build:*)`, `Bash(git status:*)`, `Bash(git diff:*)`, `Bash(git add:*)`, `Bash(git commit:*)`, `Bash(git checkout:*)`, `Bash(git branch:*)`) while keeping `git push`, `gh pr merge`, `terraform apply`, and destructive commands denied/ask.

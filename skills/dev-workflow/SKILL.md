---
name: dev-workflow
description: >-
  Zero-dependency end-to-end development workflow (dev-planner -> dev-executor
  phase-by-phase with Risk-Based Routing -> dev-reviewer with 7-Trigger
  Fail-Closed Security Tripwire) featuring persisted Base ref resume, dirty-tree
  protection, Context Digest blackboard, anti-weakening gates, full ADR
  lifecycle, and post-approval release checklist. Use when the user invokes
  /dev-workflow or asks to run the automated plan, execute, and review workflow.
---

# Dev Workflow Orchestrator (`/dev-workflow` v3.0)

Coordinate the full development lifecycle across three self-contained, zero-dependency subagents — **`dev-planner`**, **`dev-executor`**, and **`dev-reviewer`** — with **Per-Phase Risk-Based Routing**, **One-Way Auto-Escalation**, and a **Fail-Closed Security Review**.

Read [contracts.md](./references/contracts.md) when verifying plan/todo/handoff/review formats, read [release-checklist.md](./references/release-checklist.md) only when executing Step 5 after explicit user approval, and read [batch-mode.md](./references/batch-mode.md) only when running `batch-prep` or `batch`.

## Global Precedence Hierarchy

Whenever instructions conflict, enforce this strict order:

```text
Repo SPEC (read-only) > Repo Guides (AGENTS.md, CLAUDE.md, docs/guide/*) > dev-workflow / dev-git contracts
```

- **Antislop isolation:** Never activate `antislop` during `/dev-workflow` unless the user explicitly invokes `antislop` for this request.

## Execution Modes

Resolve the mode (and any explicit `--risk=high` override) from the user's request before starting:

| Mode | Trigger | Behavior |
|---|---|---|
| **`semi-auto`** *(default)* | `/dev-workflow <request>` | `dev-planner` (`manual`) -> **Approval Gate** -> auto `dev-executor` (Risk-Routed Phase-by-Phase) -> auto `dev-reviewer` (`autopilot`, once at end) -> Release Gate. |
| **`autopilot`** | `/dev-workflow autopilot <request>` | `dev-planner` (`autopilot`, no pause) -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate. |
| **`manual`** | `/dev-workflow manual <request>` | `dev-planner` (`manual`) -> **Approval Gate** -> auto `dev-executor` -> `dev-reviewer` (`manual`, pauses after Phase A report). |
| **`quick`** | `/dev-workflow quick <request>` | `dev-planner` (Compact 1-Phase plan; skips interview if clear) -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate. |
| **`plan`** | `/dev-workflow plan <request>` | Runs **Step 1 (`dev-planner`)** only and stops after delivering `tasks/plan.md`, `tasks/todo.md`, and any `Proposed` ADRs. |
| **`review`** | `/dev-workflow review` | Jumps directly to **Step 3 (`dev-reviewer`, `manual` unless user asked `autopilot`)** against `<base_ref>...HEAD` + uncommitted changes. |
| **`batch-prep`** | `/dev-workflow batch-prep <F1, F2, ...>` | Upfront interactive decision lock across an `FX` queue -> writes `tasks/batch_brief.md`; see [batch-mode.md](./references/batch-mode.md). |
| **`batch`** | `/dev-workflow batch [F1, F2, ...]` | Unattended multi-feature Just-in-Time `Plan -> Execute -> Review` loop on stacked local branches (100% local, zero push/PR/merge); see [batch-mode.md](./references/batch-mode.md). |

---

## Per-Phase Risk-Based Routing & One-Way Escalation

Every `## Phase N` in `tasks/todo.md` carries a `Risk: Low | Medium | High` tag (highest signal in the Phase wins; user `--risk=high` forces `High` across all Phases).

| Risk Tier | Model Tier (Antigravity `Model`) | Execution & Commit Rhythm | Review Depth |
|---|---|---|---|
| **`Low`** | **`fast`** (`"flash"`, fallback `"inherit"`) | Logical batch; **1 commit per Phase**; concise verification output | `review-kit.md` + **7-Trigger Security Tripwire** *(auto-escalates if ANY trigger fires)* |
| **`Medium`** | **`balanced`** (`"inherit"`) | Task-by-Task; **1 atomic commit per Task**; focused tests for new logic | `review-kit.md` + 7-Trigger Tripwire (`security-review.md` if triggered) |
| **`High`** | **`strong`** (`"inherit"`, or `"pro"` if user requests) | Strict Task-by-Task; **1 atomic commit per Task**; core + edge/abuse tests; tighter reset on noisy debug | **`strong` model mandatory** + `review-kit.md` + **`security-review.md` mandatory** (+ niche cards if applicable) |

**Non-Negotiable Quality Floor (ALL Tiers):** Pre-code pinned guide read, Anti-Weakening Guard, concrete verification command, scope discipline, and final 7-Trigger Security Tripwire.

**One-Way Auto-Escalation Rules (Tier may ONLY move upward, never downward):**
1. **Pre-Edit Surface Escalation:** If a `Low`/`Medium` executor returns `### Risk Escalation Requested`, immediately upgrade that Phase's `Risk:` to `High` in `tasks/todo.md` and dispatch the Phase to a **`strong`** executor (reusing an existing `strong` executor if one exists, otherwise spawning fresh with `## Context Digest`).
2. **Failure Escalation (Retry 2 -> 3):** If a `Low`/`Medium` executor fails verification 2× and returns `### Blocker Diagnosis (Escalation Requested)`, upgrade attempt 3 to a **`High` (`strong`)** executor with `debug-protocol.md` and the preserved failure evidence.
3. **Review Tripwire Escalation:** If `Highest phase risk` is `High` OR the diff touches any of the 7 Security Tripwires, `dev-reviewer` MUST run at **`strong`** tier with `security-review.md` (if a `balanced` reviewer reports `SECURITY_TRIPWIRE_ACTIVE` without full security audit, re-invoke at `strong` tier).

---

## Hard Invariants

1. **Reuse-by-Default Single Feature Executor (Same Tier or Higher):** Execute implementation Phases strictly in order (`Phase 1` -> ... -> `Phase N`). Reuse the same `dev-executor` (`Role: "Feature Executor"`) via `send_message` whenever the next Phase has the **same or lower** tier than the active executor (`strong` may handle subsequent `Medium`/`Low` Phases without respawning). Spawn fresh **ONLY** when:
   - Escalating **upward** to a higher model tier (e.g. `fast` -> `balanced`/`strong`), **OR**
   - `executor_tasks_done >= 12` OR `executor_phases_done >= 4`, **OR**
   - Phase `i-1` involved heavy debugging / noisy error logs, **OR**
   - Phase `i` switches to a 100% unrelated subsystem with zero shared code *(tests/docs/ADRs for code just written are the SAME feature — MUST REUSE)*.
2. **Single Final Review (Per `FX` Work Block):** Invoke `dev-reviewer` **only once** at the end of the `FX` block, strictly after **100%** of implementation/test/doc/ADR checkboxes in `tasks/todo.md` are `[x]` (except standalone `review` mode).
3. **Full Feature Diff & Persisted `Base ref`:** Record `Base ref: <branch> (<short-sha>)` in `tasks/plan.md` before Phase 1's first commit, and pass `<base_ref>...HEAD` + uncommitted changes to `dev-reviewer`.
4. **Shared Blackboard (`## Context Digest`):** After each Phase completes, update `## Context Digest` in `tasks/plan.md` (max 15 lines: `Files & Symbols`, `Active Invariants`, `Gotchas / Shortcuts`) so fresh executors and `dev-reviewer` never re-scan the repo from scratch.
5. **Read-Only SPEC & End-to-End ADR Lifecycle:** Existing repo SPEC files are strictly read-only. `dev-planner` drafts `Proposed` ADRs -> `dev-executor` promotes to `Accepted` + adds emergent ADRs on final Phase -> `dev-reviewer` audits compliance/supersede.
6. **Anti-Weakening & Release Gate:** Zero check-silencing or skipped tests. Never run `git push`, open/merge PRs, push tags, or archive `tasks/{plan,todo}.md` without explicit user confirmation after Step 4 *(exception: `batch` mode local-only archive after `Verdict: Ship.`)*.

---

## Orchestration Procedure

### Step 0: Preflight, Mode, Dirty-Tree Guard & State Detection
1. Resolve mode (and any `--risk=high` override). If `batch-prep` or `batch`, read [batch-mode.md](./references/batch-mode.md) and run it directly.
2. Inspect git state (`git status --short`, `git branch --show-current`, `git rev-parse --short HEAD`).
   - **Dirty-Tree Guard:** If unrelated uncommitted/untracked changes exist before Step 2, pause and ask the user how to handle them (stash, commit separately, or path-scoped staging).
3. Check active `tasks/plan.md` and `tasks/todo.md` (`tasks/archive/` is historical only):
   - **`review` mode:** Resolve `<base_ref>` from `tasks/plan.md` (fallback `git merge-base staging HEAD` or `main`), jump to **Step 3**.
   - **No active plan/todo:** Record `<base_ref>` and start at **Step 1**.
   - **Existing `tasks/todo.md` for different, incomplete work:** Stop and ask before overwriting.
   - **Existing `tasks/todo.md` for this work:** Resume at first incomplete Phase (Step 2), or jump to Step 3 if 100% `[x]`.
4. Publish live checklist with `update_steps` (`Plan` -> `Phase 1..N` -> `Final Review` -> `Handoff`).

### Step 1: Planning (`dev-planner`)
1. Invoke `dev-planner` via `invoke_subagent` (`TypeName: "dev-planner"`, `Role: "Feature Planner"`, `Model: "inherit"`):
   - Pass the user's request, planner mode (`manual` / `autopilot` / `quick`), `<base_ref>`, exact `ROADMAP.md` pointers (if any), and path to `./references/plan-kit.md` + `./references/contracts.md` (+ lazy `./references/adr-guide.md`).
2. Wait for `dev-planner` (never poll). If it returns a clarification question, relay it verbatim in plain chat preserving `Understanding` + `Confidence` + `Context / Why` + `Question` + `Options A–D (+ Recommendation)`, then return the user's answer via `send_message`.
3. **Plan & Budget Gate:** Verify `tasks/plan.md` (`Base ref:`, `Highest phase risk:`, `## Applicable Guides & Rules`, `## Architecture Decisions`, empty `## Context Digest`, zero duplicate checkboxes) and `tasks/todo.md` (`Risk:` + `Guides to read:` per Phase, ADR gate in final Checkpoint, separated `## Post-Review Release & Archive`). Also enforce the **Task Budget Gate**: total tasks `<= 18`, total Phases `<= 4`, and zero orphan micro-tasks (standalone type/DTO/wiring or production-split-from-unit-test tasks) — if violated, resume `dev-planner` via `send_message` to consolidate micro-tasks or split scope into a `batch` queue before proceeding.
4. **Mode / Approval Gate:**
   - `plan`: summarize plan + Phase risk map and stop cleanly.
   - `semi-auto` / `manual`: summarize Scale, Phases & Risk Tiers, Tasks count, Proposed ADRs, and ask approval to execute.
   - `autopilot` / `quick`: proceed immediately to Step 2.

### Step 2: Risk-Routed Phase-by-Phase Execution (`dev-executor`)
1. Parse ordered implementation Phases (`Phase 1..N`) and their `Risk:` tags from `tasks/todo.md` (excluding `## Post-Review Release & Archive`). Update `update_steps`.
2. Track `executor_id`, `executor_tier`, `executor_tasks_done`, `executor_phases_done`, and `loaded_docs[]`. For each incomplete Phase `i`:
   1. Mark Phase `i` `in_progress` in `update_steps`.
   2. Determine required tier (`Low` -> `fast`, `Medium` -> `balanced`, `High` -> `strong`, applying `--risk=high` if set).
   3. **Reuse vs Fresh:** Reuse `executor_id` via `send_message` unless unset, escalating to a higher model tier, or a Hard Reset Trigger fired. When spawning fresh, pass `Model: "flash"` for `Low` (`fast`) or `Model: "inherit"` for `Medium`/`High` (or `"pro"` if user requested).
   4. Prompt `dev-executor` with:
      - Target **ONLY Phase `i`** + its `Risk:` tier + `tasks/plan.md` (including `## Context Digest`) & `tasks/todo.md`.
      - Reference paths: `./references/clean-execution.md`, `dev-git`, plus lazy `./references/debug-protocol.md` (on failure only) and `./references/adr-guide.md` (final Phase only).
      - **If fresh:** Exact pinned guides (`## Applicable Guides & Rules` + Phase `i` `Guides to read:`) to read before coding.
      - **If reused (`send_message`):** Explicitly pass `REUSED EXECUTOR — Already loaded (DO NOT re-read): <loaded_docs[]>` and `New delta to read before coding: <delta or "none">`.
      - If final implementation Phase: require **Mandatory ADR Gate**.
   5. Wait for `dev-executor` to finish, then run **Phase Verification Guard**:
      - **If `### Risk Escalation Requested`:** Upgrade Phase `i` to `High`, spawn/switch to `strong` executor, and re-run Phase `i`.
      - **If `### Blocker Diagnosis (Escalation Requested)` (after 2 retries on `Low`/`Medium`):** Upgrade to `High` (`strong`) executor with `debug-protocol.md` for attempt 3.
      - **If `### Blocker Diagnosis (Halted — Max Retries Reached)` or unchecked items:** Halt pipeline immediately, preserve working tree, surface diagnosis to user.
      - **If 100% `[x]`:** Update `executor_tasks_done`, `executor_phases_done`, `loaded_docs[]`, update `## Context Digest` in `tasks/plan.md` (keep `<= 15` lines), mark Phase `i` `done`, and continue to Phase `i+1`.

### Step 3: Final Feature Review (`dev-reviewer`, Once at Completion)
1. **Pre-Review Guard:** Confirm zero unchecked `- [ ]` items across all implementation Phases (unless standalone `review` mode). Mark Final Review `in_progress`.
2. Invoke `dev-reviewer` **once** (`TypeName: "dev-reviewer"`, `Role: "Feature Reviewer"`, `Model: "inherit"` — or `"pro"` on `High` if user requested):
   - Pass review mode (`autopilot` for `semi-auto`/`autopilot`/`quick`; `manual` for `manual`/`review`), full diff scope (`<base_ref>...HEAD` + uncommitted), `Highest phase risk`, `tasks/plan.md` (`## Context Digest`, `## Applicable Guides & Rules`, ADRs), `tasks/todo.md`, and paths to `./references/review-kit.md`, `./references/contracts.md`, plus lazy `./references/security-review.md`, `./references/security-auth-protocol.md`, `./references/security-ai-llm.md`, and `./references/adr-guide.md`.
   - When `Highest phase risk` is `High`, explicitly instruct `dev-reviewer` to load `security-review.md` upfront.
3. Wait for `dev-reviewer`.
   - `manual`: present Phase A report and wait for approval; resume same `dev-reviewer` via `send_message` for approved fixes.
   - `autopilot`: if unresolved `Must fix` remains after 2 rounds or architectural/SPEC escalation occurs, stop and surface clearly before Step 4.

### Step 4: Final Handoff (Release Gate)
1. Mark all steps `done` in `update_steps`.
2. Present concise completion summary: Scope & Risk Tiers executed, Atomic Commits (`git log <base_ref>..HEAD --oneline`), ADRs, Review Verdict & Security Tripwire status, and Pending Release Actions (`git push`, PR, merge, archive — awaiting explicit approval).

### Step 5: Post-Approval Release & Archive
Only after explicit user confirmation, read and execute [release-checklist.md](./references/release-checklist.md) strictly for the authorized actions.

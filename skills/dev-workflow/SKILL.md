---
name: dev-workflow
description: >-
  Orchestrates the end-to-end development workflow (dev-planner -> dev-executor
  phase-by-phase -> dev-reviewer once at completion) with conflict-resolved
  rules, persisted Base ref resume support, dirty-tree protection, structured
  Phase handoffs, anti-weakening gates, full ADR lifecycle, and post-approval
  release checklist. Use when the user invokes /dev-workflow or asks to run the
  automated plan, execute, and review workflow for a feature or task.
---

# Dev Workflow Orchestrator (`/dev-workflow`)

Coordinate the full development lifecycle across three isolated, conflict-resolved subagents — **`dev-planner`**, **`dev-executor`**, and **`dev-reviewer`** — while preserving clean context per phase.

Read [contracts.md](./references/contracts.md) when verifying plan/todo/handoff/review formats, read [release-checklist.md](./references/release-checklist.md) only when executing Step 5 after explicit user approval, and read [overnight-mode.md](./references/overnight-mode.md) only when running `overnight-prep` or `overnight`.

## Global Precedence Hierarchy

Whenever instructions across documents or skills conflict, enforce this strict order:

```text
Repo SPEC (read-only) > Repo Guides (AGENTS.md, CLAUDE.md, docs/guide/*) > dev-workflow / dev-git contracts > Underlying generic skills
```

- **Antislop isolation:** Never activate `antislop` during `/dev-workflow` unless the user explicitly invokes `antislop` for this request.

## Execution Modes

Resolve the mode from the user's request before starting:

| Mode | Trigger | Behavior |
|---|---|---|
| **`semi-auto`** *(default)* | `/dev-workflow <request>` | `dev-planner` (`manual`) -> **Approval Gate** -> auto `dev-executor` (Phase-by-Phase) -> auto `dev-reviewer` (`autopilot`, once at end) -> Release Gate. |
| **`autopilot`** | `/dev-workflow autopilot <request>` | `dev-planner` (`autopilot`, no pause) -> auto `dev-executor` (Phase-by-Phase) -> auto `dev-reviewer` (`autopilot`, once at end) -> Release Gate. |
| **`manual`** | `/dev-workflow manual <request>` | `dev-planner` (`manual`) -> **Approval Gate** -> auto `dev-executor` (Phase-by-Phase) -> `dev-reviewer` (`manual`, pauses after Phase A report). |
| **`quick`** | `/dev-workflow quick <request>` | `dev-planner` (Compact 1-Phase plan; skips interview if clear) -> auto `dev-executor` -> auto `dev-reviewer` (`autopilot`) -> Release Gate. |
| **`plan`** | `/dev-workflow plan <request>` | Runs **Step 1 (`dev-planner`)** only and stops after delivering `tasks/plan.md`, `tasks/todo.md`, and any `Proposed` ADRs. |
| **`review`** | `/dev-workflow review` | Jumps directly to **Step 3 (`dev-reviewer`, `manual` unless user asked `autopilot`)** against `<base_ref>...HEAD` + uncommitted changes on the active branch. |
| **`overnight-prep`** | `/dev-workflow overnight-prep <F1, F2, ...>` | Pre-bed interactive decision lock across a feature queue (1 question at a time in chat) -> writes `tasks/overnight_brief.md` without guessing downstream code; see [overnight-mode.md](./references/overnight-mode.md). |
| **`overnight`** | `/dev-workflow overnight [F1, F2, ...]` | Unattended multi-feature Just-in-Time `Plan -> Execute -> Review` loop on stacked local branches with 3-Tier Decision Guardrails and `tasks/overnight_report.md` (100% local, zero push/PR/merge); see [overnight-mode.md](./references/overnight-mode.md). |

## Hard Invariants

1. **Phase-by-Phase, Task-by-Task Execution (Reuse-by-Default Single Feature Executor):** Execute implementation Phases strictly in order (`Phase 1` -> ... -> `Phase N`). Spawn **ONE `dev-executor`** (`Role: "Feature Executor"`) and **ALWAYS reuse that same subagent via `send_message`** for every subsequent Phase of the feature — **FORBIDDEN** to spawn a new `dev-executor` unless a Hard Reset Trigger fires (`>= 12` cumulative Tasks or `>= 4` Phases completed in that executor, heavy debugging/noisy error logs in Phase `i-1`, or a 100% unrelated subsystem switch). Within a Phase, `dev-executor` runs strictly Task-by-Task, verifies each task, checks off `[x]` in `tasks/todo.md`, and commits atomically.
2. **Single Final Review (Per `FX` Work Block):** Never invoke `dev-reviewer` mid-feature or separately for tiny `[FX.Y]` slices inside the same `FX` block. Invoke `dev-reviewer` **only once** at the end of the `FX` work block, strictly after **100%** of implementation/test/doc/ADR checklist items in `tasks/todo.md` are `[x]` (except explicit `/dev-workflow review`).
3. **Full Feature Diff & Persisted `Base ref`:** Always record `Base ref: <branch> (<short-sha>)` in `tasks/plan.md` before Phase 1 makes its first commit, and pass `<base_ref>...HEAD` + uncommitted changes to `dev-reviewer` so cross-session resumes review the entire feature.
4. **Read-Only SPEC & End-to-End ADR Lifecycle:** Existing repo SPEC files are strictly read-only. `dev-planner` drafts `Status: Proposed` ADRs -> `dev-executor` promotes them to `Accepted` and adds emergent ADRs at the final implementation Phase -> `dev-reviewer` audits compliance/supersede and updates ADRs if review fixes alter design/security boundaries.
5. **Selective Guide Compliance:** `dev-planner` discovers domain-relevant guides (`AGENTS.md`, `CLAUDE.md`, `docs/guide/*`) and pins them in `tasks/plan.md` (`## Applicable Guides & Rules`) and per Phase in `tasks/todo.md` (`Guides to read:`). Pass those exact paths to every Phase's `dev-executor` and to `dev-reviewer`.
6. **Anti-Weakening & Spec Traceability Gate:** Neither `dev-executor` nor `dev-reviewer` may silence checks, skip tests, weaken assertions, or leave stubs to reach green; `dev-reviewer` verifies 100% of plan/SPEC requirements and acceptance criteria against the actual diff.
7. **Release Gate:** Never run `git push`, open/merge PRs, push tags, or archive `tasks/{plan,todo}.md` without explicit user confirmation after Step 4 *(exception: in `overnight` mode, local-only archiving of a `Verdict: Ship.` feature into `tasks/archive/` is authorized to advance to the next stacked local branch — remote push/PR/merge/tags remain strictly forbidden)*.

---

## Orchestration Procedure

### Step 0: Preflight, Mode, Dirty-Tree Guard & State Detection

1. Resolve the active mode (`semi-auto`, `autopilot`, `manual`, `quick`, `plan`, `review`, `overnight-prep`, or `overnight`).
   - If **`overnight-prep`** or **`overnight`**: read [overnight-mode.md](./references/overnight-mode.md) and execute its Stage 1 or Stage 2 runbook directly (reusing Steps 1–3 per feature).
2. Inspect git state (`git status --short`, `git branch --show-current`, `git rev-parse --short HEAD`, integration branch such as `staging` or `main`):
   - **Dirty-Tree Guard:** If unrelated uncommitted or untracked changes exist before starting Step 2 (Phase 1), pause and ask the user how to handle them (stash, commit separately, or proceed with explicit path-scoped staging) so unrelated edits are never mixed into task commits.
3. Check active `tasks/plan.md` and `tasks/todo.md` (treat `tasks/archive/` as historical archive only):
   - **`review` mode:** Resolve `<base_ref>` from `tasks/plan.md` (`Base ref:`) if present, otherwise `git merge-base staging HEAD` or `git merge-base main HEAD`, and jump directly to **Step 3**.
   - **No active `tasks/plan.md` / `tasks/todo.md`:** Record current `<base_ref>` (`<branch> (<short-sha>)` or target integration branch `staging`/`main`) and start at **Step 1 (Plan)**.
   - **Existing `tasks/todo.md` for different, incomplete work:** Stop immediately and ask the user before overwriting or resuming.
   - **Existing `tasks/todo.md` for this work (or user asked to resume):**
     - Read persisted `Base ref:` from `tasks/plan.md` (fallback to `git merge-base staging HEAD` / `git merge-base main HEAD` if absent).
     - Inspect all implementation Phases (excluding `## Post-Review Release & Archive`).
     - If any implementation Phase has unchecked `- [ ]` items -> resume at **Step 2** from the first incomplete Phase (carry forward notes from `## Execution Log` in `tasks/plan.md`).
     - If all implementation Phases are 100% `[x]` -> jump directly to **Step 3 (Review)**.
4. Publish the live checklist with `update_steps` (`Plan` -> `Phase 1..N` -> `Final Review` -> `Handoff`).

### Step 1: Planning (`dev-planner`)

1. Invoke `dev-planner` via `invoke_subagent`:
   - `TypeName`: `"dev-planner"`
   - `Role`: `"Feature Planner"`
   - `Prompt`: Provide the user's request, planner mode (`autopilot` for `autopilot`; `manual` for `semi-auto`/`manual`/`plan`; `quick` for Compact Plan), recorded `<base_ref>`, exact `ROADMAP.md` section/line pointers (if a roadmap exists — never dump full 900-line roadmaps), and remind it to follow [contracts.md](./references/contracts.md):
     - Read existing repo SPEC sections (strictly read-only, section-scoped), existing ADRs, codebase, and domain-relevant guides (`AGENTS.md`, `docs/guide/*`) first; if the repo uses **Frontend-First**, read agreed UI design file(s) FIRST and distill once into `## UI-to-API/DB Contract` (surfacing `[UI-GAP]` items additively). Never create `SPEC.md`, Capability Map, or `docs/intent/`.
     - Pin guides under `## Applicable Guides & Rules` in `tasks/plan.md` and `Guides to read:` per Phase in `tasks/todo.md`.
     - Clarify ambiguities (< 95% confidence) **one question at a time in plain chat** showing `Understanding` + `Confidence: ~<XX>% (still unclear: ...)` -> `Context / Why` -> `Question` -> `Options A–C/D (+ Recommendation)`, re-evaluating `Confidence` dynamically after each answer until `>= 95%` (zero executor guesswork). **NEVER** announce a fixed total question count (`1 of 3` / `1/3`) and never use `ask_question`.
     - Enforce **`Pointer > Prose`** (`Compact <= 40` lines for `<= 6` Tasks/scaffolding; `Full <= 80` lines; 6–10 line concise Tasks), map `[FX.1..k]` slices to `Phase 1..k`, derive atomic Phases/Tasks from scratch (`## Phase N` -> `Guides to read:` -> `### Task M` -> `## Checkpoint N`, no duplicate checkboxes in `tasks/plan.md`, no `Review with human` in intermediate Checkpoints, separated `## Post-Review Release & Archive`).
     - Record `Base ref:` in `tasks/plan.md` header and draft `Status: Proposed` ADRs only for expensive-to-reverse / spec-supplementing architectural decisions.
2. Stop calling tools and wait for `dev-planner` to report back (never poll).
   - If `dev-planner` pauses with a clarification question, relay it to the user **in plain chat** preserving the exact **`Understanding` + `Confidence: ~<XX>% (still unclear: ...)` -> `Context / Why` -> `Question` -> `Options A–C/D (+ Recommendation)`** structure (never strip `Confidence`, never add a fixed `1/N` question counter, and never flatten into a bare question or popup), then send the user's answer back to the **same** `dev-planner` conversation via `send_message`.
3. Once `dev-planner` completes, read `tasks/plan.md` and `tasks/todo.md` to verify:
   - `Base ref:`, `SPEC source(s):`, `## Applicable Guides & Rules`, `## Architecture Decisions`, and zero duplicate checkboxes in `tasks/plan.md`.
   - Valid `## Phase N` -> `Guides to read:` -> `### Task M` -> `## Checkpoint N` structure, ADR finalization item in the final Checkpoint, no intermediate human-review pause item, and separated `## Post-Review Release & Archive` in `tasks/todo.md`.
4. **Mode / Approval Gate:**
   - **`plan` mode:** Mark steps done, present concise plan summary, and stop cleanly.
   - **`semi-auto` / `manual` mode:** Present a concise summary (Scale, Phases & Tasks count, drafted `Proposed` ADRs, key risks) and ask the user for approval to start execution. If edits are requested, resume the same `dev-planner` via `send_message`.
   - **`autopilot` / `quick` mode:** Do not pause; proceed immediately to Step 2.

### Step 2: Phase-by-Phase Execution Loop (`dev-executor`)

1. Parse ordered implementation Phases (`Phase 1` .. `Phase N`) from `tasks/todo.md`, strictly excluding `## Post-Review Release & Archive`.
2. Update `update_steps` so each remaining Phase is visible as its own step, followed by Final Review and Handoff.
3. Confirm `<base_ref>` from `tasks/plan.md` before Phase 1 makes its first commit (if Task 1 creates a new branch from `staging`/`main`, ensure `Base ref:` in `tasks/plan.md` reflects that true parent ref).
4. Track `executor_id` (the subagent's `conversationId`), `executor_tasks_done`, `executor_phases_done`, and `loaded_docs[]` across the loop. For each implementation Phase `i` in order that still contains any unchecked `- [ ]` item:
   1. Mark Phase `i` as `in_progress` in `update_steps`.
   2. Select **Reuse (DEFAULT)** vs **Fresh (Exception Only)** for `dev-executor`:
      - **First executed Phase (`executor_id` unset):** Invoke `dev-executor` via `invoke_subagent` with `TypeName: "dev-executor"` and **`Role: "Feature Executor"`** *(NEVER name the role `"Phase 1 Executor"` — this single executor owns the feature across Phases)*.
      - **Every subsequent Phase (`executor_id` already exists):** **ALWAYS reuse the same `dev-executor` via `send_message(Recipient: executor_id)`** — even though it is now `idle` after finishing Phase `i-1`. **FORBIDDEN** to call `invoke_subagent` again UNLESS at least one **Hard Reset Trigger** fired:
        1. `executor_tasks_done >= 12` OR `executor_phases_done >= 4`, **OR**
        2. Phase `i-1` involved heavy debugging, repeated failed retries, or massive noisy error logs, **OR**
        3. Phase `i` switches to a **100% unrelated subsystem/stack with zero shared code** *(explicit non-trigger: writing unit/integration tests, validators, Dockerfiles, docs, or ADRs for code just written in Phases `1..i-1` is the **SAME feature — MUST REUSE**, never spawn fresh!)*.
   3. Prompt `dev-executor` with:
      - Target **ONLY Phase `i`** from `tasks/todo.md` (with `tasks/plan.md` and read-only SPEC paths as reference); stop cleanly after Phase `i`'s Checkpoint.
      - Exact guide/rule directives:
        - **If fresh:** List exact guide/rule paths pinned in `tasks/plan.md` (`## Applicable Guides & Rules`) and Phase `i`'s `Guides to read:` line — require reading them **before editing any code** — plus structured handoff context from Phases `1..i-1` (`Files / APIs touched`, `Deviations / Gotchas`, `shortcut:` comments, emergent ADR candidates) if resuming after a reset.
        - **If reused (`send_message`):** Explicitly pass these two lines:
          - `REUSED EXECUTOR — Already loaded in your conversation (DO NOT re-read): <loaded_docs[] — e.g. AGENTS.md, GIT_GUIDE.md, WAREHOUSE_GUIDE.md, tasks/plan.md, ADR-NNN, dev-git, ponytail, incremental-implementation>`
          - `New delta to read before coding: <only newly listed guide(s)/section(s) in Phase i not yet in loaded_docs[], or "none">`
      - Reminder of atomic Task-by-Task execution, `Repo GIT_GUIDE.md > dev-git`, Anti-Weakening Guard, Lazy-Load Skill discipline (read `debugging-and-error-recovery` only on failure; read `documentation-and-adrs` only on the final implementation Phase), max 3 debug retries per failing verification, and required `Phase <i> Handoff` closing block ([contracts.md](./references/contracts.md)).
      - If Phase `i` is the **final implementation Phase**, explicitly require the **Mandatory ADR Gate** (`Proposed` -> `Accepted` / resolved + emergent ADRs committed).
   4. Stop calling tools and wait for `dev-executor` to finish.
   5. **Phase Verification Guard:** Re-read `tasks/todo.md` and verify that **every** Task and Checkpoint checkbox inside Phase `i` is `[x]` and that the `Phase <i> Handoff` block (including `Guides checked:` and `ADRs:`) is present.
      - If `dev-executor` halted on a blocker (or exhausted 3 debug retries) or left unchecked items: **halt the pipeline immediately**, preserve working tree evidence, and surface the `Blocker Diagnosis` cleanly to the user. Never skip ahead.
      - If Phase `i` is 100% `[x]`: update `executor_tasks_done`, `executor_phases_done`, and `loaded_docs[]`, append a concise 2–3 line entry for Phase `i` under `## Execution Log` in `tasks/plan.md` (so cross-session resume retains context), mark Phase `i` `done` in `update_steps`, and proceed automatically to Phase `i+1`.

### Step 3: Final Feature Review (`dev-reviewer`, Once at Completion)

1. **Pre-Review Guard:** Unless running in standalone `review` mode, verify `tasks/todo.md` has **zero** unchecked `- [ ]` items across all implementation Phases (excluding `## Post-Review Release & Archive`). Never invoke `dev-reviewer` on incomplete implementation.
2. Mark Final Review as `in_progress` in `update_steps`.
3. Invoke `dev-reviewer` **once** via `invoke_subagent`:
   - `TypeName`: `"dev-reviewer"`
   - `Role`: `"Feature Reviewer"`
   - `Prompt`: Provide:
     - Review mode: `autopilot` (for `semi-auto`, `autopilot`, `quick`) or `manual` (for `manual`, `review` unless user explicitly requested `autopilot`).
     - Exact full-feature diff scope: `<base_ref>...HEAD` plus any staged/uncommitted changes.
     - Paths to `tasks/plan.md`, `tasks/todo.md`, read-only SPEC file(s), pinned guides (`## Applicable Guides & Rules`), and ADRs created/updated.
     - Instruction to run Phase A Read-Only 5-Axis Audit (Spec & Acceptance Criteria Traceability + Security + `ponytail-review` + Anti-Weakening + Guide & ADR Audit) using the unified report schema in [contracts.md](./references/contracts.md), then in `autopilot` mode apply minimal fixes (max 2 rounds), update/create ADRs as needed, re-run full verification, and commit cleanly without pushing.
4. Stop calling tools and wait for `dev-reviewer` to complete.
   - In **`manual`** mode: present the Phase A report to the user and wait for approval; if the user approves fixes (or specific finding numbers), resume the same `dev-reviewer` via `send_message`.
   - In **`autopilot`** mode: if `dev-reviewer` escalated an unresolved `Must fix` blocker after 2 rounds (or an architectural/security decision requiring human judgment), surface it clearly and stop before Step 4 handoff.

### Step 4: Final Handoff (Release Gate)

1. Mark all steps `done` in `update_steps`.
2. Present a concise, scannable completion summary:
   - **Scope completed:** Phases & Tasks finished in `tasks/todo.md`.
   - **Commits:** Atomic commits created on the active branch (`git log <base_ref>..HEAD --oneline`).
   - **ADRs:** Exact list of ADRs created, promoted (`Proposed` -> `Accepted`), updated, or superseded (or `none` with reason).
   - **Review Verdict:** `dev-reviewer` verdict, findings fixed, any `Needs Validation` items, and advisory notes.
   - **Pending Release Actions (awaiting explicit user approval):** `git push`, open PR, merge PR, and archiving `tasks/plan.md` & `tasks/todo.md` to `tasks/archive/`.
3. Do **not** execute push, PR, merge, tag, or archive actions until the user explicitly confirms.

### Step 5: Post-Approval Release & Archive (Only After Explicit Confirmation)

When the user explicitly approves release and/or archive actions after Step 4, read and execute [release-checklist.md](./references/release-checklist.md) strictly for the actions the user authorized.

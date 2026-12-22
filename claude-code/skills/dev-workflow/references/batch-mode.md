# Batch Multi-Feature Mode (`batch-prep` & `batch`)

Runbook for unattended multi-block execution anytime (e.g., `F1 -> F2`, or `F4 -> F5 -> F6`) with **FX-level cycle batching**, **`dev-planner` reuse**, **section-scoped reading**, stacked local branch safety, and zero remote mutations until your review.

> **Why `FX`-Level Cycles + 2 Stages?**
> 1. **Right-sized cycles (`1 FX = 1 Plan -> Execute -> Review`):** Running a full 3-subagent cycle for tiny 4–5 task `[FX.Y]` slices wastes massive cold-start tokens. In `batch`, each queue item is a cohesive **`FX` Work Block (~6–16 Tasks)** whose `[FX.1]..[FX.k]` slices become `Phase 1..k` inside ONE `tasks/todo.md`, reviewed ONCE at the end of `FX`. *(Only split a single `[FX.Y]` into its own queue item if it alone exceeds ~14–16 Tasks; auto-batch tiny 3–5 task slices into one `FX` cycle.)*
> 2. **2 Stages (`Decision Lock` + `Just-in-Time Planning`):** Downstream blocks (`F5`) depend on actual code, schemas, and ADRs produced by upstream blocks (`F4`). **`batch-prep`** locks only high-level decisions upfront into a **lean `<= 3 KB` brief**, while **`batch`** plans each `FX` Just-in-Time right after its predecessor finishes.

---

## Stage 1: `batch-prep` (Upfront Decision Lock — 10–15 min Interactive)

Trigger: `/dev-workflow batch-prep <F1, F2, ... | item 1; item 2; ...>`

### Procedure
1. **Preflight:** Verify clean working tree (Dirty-Tree Guard), active integration branch (`staging` if present, else `main`), and confirm no conflicting active `tasks/todo.md`.
2. **Section-Scoped Discovery Across Queue (Roadmap OR Ad-Hoc):**
   - **If `ROADMAP.md` exists and the user passed `FX` IDs:** Read `ROADMAP.md`'s **Execution Index / TOC** first, then read **ONLY the line ranges** covering the requested `FX` blocks (NEVER dump a 900-line roadmap repeatedly).
   - **If no `ROADMAP.md` exists (or the user passed direct ad-hoc requests):** Treat each requested item as an ordered queue item (`B1`, `B2`, ...) and inspect only the relevant codebase modules, existing ADRs, and repo guides directly — do **not** require or create a `ROADMAP.md`.
   - Read only the pinned `SPEC §` sections (if any), existing ADRs, and domain-relevant guides for those queue items.
   - Verify right-sizing: if the user listed tiny 3–5 task `[FX.Y]` items (e.g. `F1.1, F1.2, F1.3`), propose grouping them into **one `FX` queue item (`F1`, Phases 1–3)**; if one item alone exceeds ~14–16 Tasks, split it into consecutive queue items.
3. **Do NOT Write Detailed Downstream Plans Yet:** Never generate `tasks/todo.md` for downstream items whose predecessor code does not exist yet.
4. **Adaptive Human-Decision Interview (1 Question at a Time in Plain Chat — Confidence-Driven):**
   - Ask ONLY about high-level SPEC, contract, scope, or expensive-to-reverse decisions across the queue.
   - **NEVER fix or announce a total question count** (strictly FORBIDDEN to write *"Question 1 of 3"*, *"1/3"*, or *"I have N questions"*).
   - **Required format on EVERY turn:** `Understanding` + `Confidence: ~<XX>% (still unclear: ...)` -> **Context / Why** (naming which `FX`) -> **Question** -> **Options A–C/D (+ Recommendation)**. Never use `ask_question` / `AskUserQuestion`.
   - **Dynamic Re-Evaluation:** After every user answer, honestly re-score `Confidence`. If the answer opens a new downstream consequence/ambiguity, hold or lower `Confidence < 95%`, list the new gap in `still unclear:`, and ask the follow-up. Stop interviewing **ONLY** when `Confidence >= 95%` across the queue (zero foreseeable executor guesswork).
5. **Write Lean `tasks/batch_brief.md` (`<= 3 KB` Hard Diet):**
   - **FORBIDDEN in `batch_brief.md`:** Do NOT duplicate SPEC paragraphs, file trees, SQL schemas, or long acceptance criteria (those belong in `plan.md`/`todo.md` at Just-in-Time planning — never double-write!).
   - Keep `tasks/batch_brief.md` strictly to: (a) 5-line `Environment Snapshot`, (b) `FX` Queue with `ROADMAP.md` line/section pointers, (c) Locked Decisions `D1..Dn` (1–2 lines each), and (d) 3-line Guardrails.
   - Stop cleanly and remind the user of unattended terminal readiness (see **Platform Unattended Tips**).

### Lean `tasks/batch_brief.md` Template (`<= 3 KB`)

```markdown
# Batch Decision Brief: <Milestone / Queue Title>

- **Created:** `<YYYY-MM-DD HH:MM>` | **Start Base:** `<staging|main> (<short-sha>)`
- **Branching:** Stacked Local Branches (`100% local — ZERO push/PR/merge/tags`)
- **Env Snapshot:** `<OS/shell; key tool versions; local Docker/DB notes — max 4 lines>`

## Execution Queue (1 Item = 1 Plan -> Execute -> Review Cycle)
1. **`F1` / `B1`** (`<short scope or F1.1–F1.3 as Phases 1–3>`) — branch `feat/f1-...` | depends: `staging` | pointers: `ROADMAP.md:L193-208` *(or `ad-hoc: <target files/modules>`)*, `GIT_GUIDE §1,§4`
2. **`F2` / `B2`** (`<short scope or F2.1–F2.2 as Phases 1–2>`) — branch `feat/f2-...` | depends: `feat/f1-...` | pointers: `ROADMAP.md:L209-219` *(or `ad-hoc: <target files/modules>`)*

## Locked Decisions (1–2 lines each — NO duplicated SPEC prose)
- **D1 (`F1`, Option A):** <decision + 1-line rationale>
- **D2 (`F2`, Option B):** <decision + 1-line rationale>

## Guardrails
- Allowed locally: stacked branches, explicit path-scoped atomic commits (never commit `tasks/`), local tests/Docker, `dev-reviewer` autopilot fixes (max 2 rounds), local archive to `tasks/archive/` after `Verdict: Ship.`.
- Strictly forbidden: `git push`, PR create/merge, `git tag`, prod commands, or editing existing files in `tasks/archive/`.
- Blocker policy: Halt cleanly on Tier 3 Red-Line, 3 failed debug retries, or unresolved `Must fix` after 2 review rounds (preserve all prior completed branches).
```

---

## Stage 2: `batch` (Unattended Just-in-Time Queue Execution)

Trigger:
- `/dev-workflow batch` *(reads `tasks/batch_brief.md`)*
- `/dev-workflow batch <F1, F2, ... | item 1; item 2; ...>` *(no-brief direct mode with 3-Tier Decision Guardrails — works with or without `ROADMAP.md`)*

### Hard Batch Safety & Token-Efficiency Invariants
1. **100% Local Only:** NEVER execute `git push`, open/merge PRs, push release tags, modify remotes, or run live production commands.
2. **Stacked Local Branches (Per `FX` Cycle):**
   - Queue item 1 branches from integration branch (`staging` if present, else `main`), `Base ref: <parent> (<sha>)`.
   - Dependent item `k` branches from item `k-1`'s finished branch (`Base ref: <feat-k-1-branch> (<sha>)`), so `dev-reviewer` audits ONLY item `k`'s incremental diff once at the end of `FX`.
3. **Smart `dev-planner` Reuse (Same Milestone `MX`):**
   - Reuse the **same `dev-planner`** (`send_message` in Antigravity / `resume` in Claude Code) for up to **2–3 consecutive `FX` items within the same Milestone `MX`** so `AGENTS.md`, core guides, and `batch_brief.md` stay warm in cache!
   - Spawn a **fresh `dev-planner`** when switching Milestones (`M0 -> M1`), after 3 consecutive `FX` items, or after a `TIER_3_HALT`.
4. **Section-Scoped Pointers Only:** Pass exact `ROADMAP.md` line ranges + pinned `SPEC §` / UI pointers from `batch_brief.md` to `dev-planner`, `dev-executor`, and `dev-reviewer` so NO subagent reads an entire 900-line roadmap or raw unrelated SPEC chapters.
5. **Never Guess on Tier 3 Red-Lines:** Apply the **3-Tier Decision Guardrails** below whenever an unforeseen ambiguity arises during Just-in-Time planning.
6. **Local-Only Inter-Cycle Archive:** After item `k` finishes `dev-reviewer` with `Verdict: Ship.`, archive item `k`'s `tasks/plan.md` & `tasks/todo.md` locally into `tasks/archive/` (matching existing naming convention; never edit prior archive files; never `git push`) so `tasks/` is clean for item `k+1`.
7. **Halt-on-Blocker Preservation:** If item `k` halts, stop the queue immediately, preserve item `k`'s working tree evidence on its branch, keep items `1..k-1` clean on their branches, update `tasks/batch_report.md`, and end cleanly.

### 3-Tier Decision Guardrails (For Unforeseen or No-Brief Ambiguities)

| Tier | Condition | Required Batch Action |
|---|---|---|
| **Tier 1 — Standard / Reversible** | Clear answer implied by `SPEC > Repo Guides > Existing ADRs`, or easily reversible local engineering choice. | Self-decide, log 1 line under `## Clarifications, Decisions & Assumptions` (+ `Proposed` ADR if expensive-to-reverse), and **proceed**. |
| **Tier 2 — Bounded Ambiguity** | Two reasonable options exist, neither contradicts SPEC/ADRs, and the choice is additive, conservative, and reversible without data/security/PII risk. | Pick the **safest, most conservative, reversible** option, tag **`[NEEDS CONFIRMATION]`** in `tasks/plan.md` AND `tasks/batch_report.md`, and **proceed**. |
| **Tier 3 — Red-Line Hard Stop** | Contradicts SPEC or `Accepted` ADR; requires live secrets/prod credentials/`git push`/`terraform apply`/destructive action; or involves irreversible business/financial/PII/security contract ambiguity absent from SPEC. | **NEVER guess.** Return `TIER_3_HALT` with **Context / Why + Question + Options A–D**, record it in `tasks/batch_report.md`, and **halt the queue safely**. |

### Queue Execution Loop (Per `FX` Cycle `k` in Order)

Initialize `tasks/batch_report.md` before item 1 starts and update it after every `FX` completes or halts:

1. **Branch Setup (`k`):** Confirm clean working tree, resolve parent ref (`<integration_branch>` for `k = 1`, or `<feat-(k-1)-branch>` for dependent `k > 1`), and record `<base_ref>`.
2. **Just-in-Time Planning (`dev-planner` in `batch` mode — Reuse up to 2–3 items in same Milestone / batch):**
   - Pass item `k`'s ID & scope (`FX` or ad-hoc `Bk`), `<base_ref>`, exact `ROADMAP.md` line/section pointer *(or target codebase pointers if ad-hoc)*, `tasks/batch_brief.md` Locked Decisions, and the concise `## Context Digest` + `Accepted` ADR paths from item `k-1`.
   - Remind `dev-planner` to enforce `Pointer > Prose` (`Compact <= 40` lines / `Full <= 80` lines), map `[FX.1..m]` to `Phase 1..m` with per-Phase `Risk: Low | Medium | High` tags, distill any Frontend-First UI files ONCE into `## UI-to-API/DB Contract`, and apply 3-Tier Decision Guardrails.
   - On `TIER_3_HALT`: log to `tasks/batch_report.md` (`HALTED — TIER 3`) and **stop the queue**.
3. **Phase-by-Phase Execution (`dev-executor` with Per-Phase Risk-Based Routing):**
   - Run standard Step 2 loop (Per-Phase `Low`/`Medium`/`High` routing + One-Way Auto-Escalation, Reuse-by-Default Single Feature Executor with explicit `Already loaded` vs `New delta` reads, Lazy-Load References, Anti-Weakening Guard, max 3 debug retries, Mandatory ADR Gate on final Phase).
   - On blocker after 3 retries: preserve working tree, log `Blocker Diagnosis` to `tasks/batch_report.md` (`HALTED — EXECUTOR BLOCKER`), and **stop the queue**.
4. **Single Final `FX` Review (`dev-reviewer` in `autopilot` mode — ONCE at end of `FX`):**
   - Run standard Step 3 across `<base_ref>...HEAD` (7-Trigger Fail-Closed Security Tripwire + unified audit, max 2 fix rounds).
   - On unresolved `Must fix` / architectural blocker: log exact findings to `tasks/batch_report.md` (`HALTED — REVIEW BLOCKER`), and **stop the queue**.
5. **Local Transition & Checkpoint Report:**
   - Once `Verdict: Ship.` with clean working tree: archive item `k`'s `tasks/{plan,todo}.md` locally into `tasks/archive/`, append item `k`'s compact summary row + `[NEEDS CONFIRMATION]` items to `tasks/batch_report.md`, and advance to item `k+1`.
6. **Batch Completion:** Finalize `tasks/batch_report.md` and wait for explicit user approval before any push/PR/merge.

---

## Batch Run Report Template (`tasks/batch_report.md`)

```markdown
# Batch Run Report: <Milestone / Queue Title>

- **Run started / finished:** `<start>` -> `<end>`
- **Brief source:** `tasks/batch_brief.md` *(or `none — direct batch autopilot`)*
- **Remote actions taken:** `NONE (100% local — awaiting review & approval)`

## Summary Table

| # | FX Block | Local Branch | Base Ref | Status | Commits | Review Verdict | ADRs |
|---|---|---|---|---|---|---|---|
| 1 | `F1` | `feat/f1-...` | `staging (<sha>)` | `SHIPPED LOCALLY` | `N` | `Ship.` | `none` |
| 2 | `F2` | `feat/f2-...` | `feat/f1-... (<sha>)` | `SHIPPED LOCALLY` | `M` | `Ship.` | `ADR-001` |

## Items Needing Confirmation (`[NEEDS CONFIRMATION]`)
*(Tier 2 conservative autopilot decisions — verify before pushing/opening PRs, or `none`)*
- `[F2]` <Decision + conservative rationale>

## Halted Blocker / Open Questions *(Omit if all items shipped locally)*
- **Halted FX:** `<Fx>` (branch `<branch>`) | **Reason:** `TIER_3_HALT | EXECUTOR BLOCKER | REVIEW BLOCKER`
- **Details / Question (Context + Options A–D):** <...>

## Post-Run Release Sequence (Awaiting Explicit User Approval)
1. Inspect diffs per branch: `git log --oneline <base_ref>..HEAD`
2. Approve & run Step 5 Release Checklist in stack order (`feat/f1-...` -> `feat/f2-...`)
```

---

## Platform Unattended Readiness Tips

- **Antigravity:** Pair `/dev-workflow batch` with **`/goal`** so the agent drives cleanly through the full queue, and ensure terminal policy allows safe local dev commands (`git`, `uv`, `pnpm`, `go`, `pytest`, `ruff`, `mypy`, `dbt`, `sqlfluff`, `docker`).
- **Claude Code:** Pre-allow safe local commands in `.claude/settings.local.json` while keeping `git push`, `gh pr merge`, `terraform apply`, and destructive commands denied/ask.

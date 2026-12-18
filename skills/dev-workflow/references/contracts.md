# Dev Workflow Output & Handoff Contracts

Single source of truth for file layouts, handoff payloads, and audit report formatting across `dev-planner`, `dev-executor`, `dev-reviewer`, and `/dev-workflow`.

---

## 1. `tasks/plan.md` Contract

Never duplicate task checkboxes inside `tasks/plan.md` (`tasks/todo.md` is the sole checkbox ledger).

```markdown
# Implementation Plan: <Feature / Task Title>

- **Base ref:** `<branch-name> (<short-sha>)`
- **Workflow mode:** `semi-auto | autopilot | manual | quick | plan`
- **Plan scale:** `Compact | Full`
- **SPEC source(s):** `<exact repo SPEC file path(s), read-only>`

## Objective & Success Criteria
- <1-paragraph summary distilled from the existing SPEC and clarified intent>
- **Success criteria:**
  - <Concrete, testable condition 1>
  - <Concrete, testable condition 2>

## Boundaries
- **Always:** <non-negotiable requirements>
- **Ask first:** <changes requiring explicit human confirmation>
- **Never:** <hard prohibitions>
- **Out of scope:** <explicit non-goals>

## Applicable Guides & Rules
- **Precedence:** `SPEC (read-only) > Repo Guides > dev-workflow / dev-git > Generic skills`
- `<path/to/GUIDE.md>` (§X, §Y) — <key non-negotiable constraints distilled>

## Architecture Decisions
- Existing ADRs: `<path/to/ADR-NNN.md>` (or `none`)
- Drafted Proposed ADRs: `<path/to/ADR-NNN-<slug>.md>` (`Status: Proposed`)
  *(or `ADRs: none (<concrete reason why no expensive-to-reverse decision occurred>)`)*

## Clarifications, Decisions & Assumptions
*(Record confirmed manual clarifications, autopilot self-interview decisions, and minor technical assumptions)*
- <Decision / clarification / assumption + rationale>

## Risks & Mitigations
| Risk | Impact | Mitigation |
|---|---|---|
| <Risk> | High / Med / Low | <Concrete mitigation> |

## Execution Log
*(Appended progressively after each Phase completes; leave empty during planning)*
```

---

## 2. `tasks/todo.md` Contract

Always create `tasks/todo.md` even if the repository also tracks issues in an external tool (reference external issue IDs in `tasks/plan.md`).

- **NEVER** include `- [ ] Review with human before proceeding` in intermediate Checkpoints (it breaks automated Phase-by-Phase execution).
- Every `Verification` item must be a concrete command (CLI test/lint/typecheck/build) or verifiable check.
- Place all post-review release steps strictly under `## Post-Review Release & Archive` at the bottom.

```markdown
# Task Checklist: <Feature / Task Title>

## Phase 1: <Phase Title>
Guides to read: `<AGENTS.md>`, `<docs/guide/GIT_GUIDE.md>`, `<domain-guide.md>`

### Task 1: <Atomic Imperative Title>
- [ ] Completed
- **Description:** <2-3 sentences explaining the single atomic slice>
- **Acceptance criteria:**
  - <Testable condition 1>
  - <Testable condition 2>
- **Verification:**
  - `<exact test / lint / typecheck / build command>`
- **Dependencies:** None *(or `Task N`)*
- **Files likely touched:**
  - `<path/to/file>`
- **Estimated scope:** `XS | S | M`

## Checkpoint 1: <Phase 1 Verification>
- [ ] All Phase 1 tasks verified and checked off
- [ ] Full phase verification passes (`<lint / typecheck / test / build command>`)
- [ ] Atomic local commits created per task (following `GIT_GUIDE.md` / `dev-git`)

<!-- Repeat ## Phase N -> Guides to read -> ### Task M -> ## Checkpoint N -->
<!-- On the FINAL implementation Phase's Checkpoint, ALWAYS include: -->
<!-- - [ ] Mandatory ADR Gate completed (Proposed -> Accepted/resolved + emergent ADRs committed) -->

---

## Post-Review Release & Archive
*(Executed ONLY after `dev-reviewer` finishes AND the user explicitly confirms)*
- [ ] Verify clean working tree and push branch (`git push`)
- [ ] Open Pull Request with verification summary and schema/rollback notes
- [ ] Merge Pull Request (after CI and required approvals)
- [ ] Archive `tasks/plan.md` and `tasks/todo.md` to `tasks/archive/`
```

---

## 3. `dev-executor` Phase Handoff Contract

Every `dev-executor` Phase response MUST end with this exact compact block (replaces conflicting skill footers; never ask chatty follow-up questions like *"Want me to create tasks for these?"* on a successful Phase):

```markdown
### Phase <N> Handoff
- **Completed:** <Task IDs + commit SHAs & messages>
- **Files / APIs touched:** <concise list of created/modified files and key exported symbols>
- **Deviations / Gotchas:** <minor SPEC/plan deviations, build/test quirks, `shortcut:` comments introduced, or `none`>
- **Guides checked:** <exact file paths applied — e.g. `newly read: <paths>; carried-over: <paths>` when reused, or `none (no repo guide files found)`>
- **ADRs:** <Intermediate: `deferred to final implementation phase (emergent candidates: <list or none>)` | Final: `<file paths created/promoted/updated>` or `none (<concrete reason>)`>
- **Skipped / Risks:** <1-2 lines: what was skipped or not checked, and any risk the user/next phase must know>
```

If `dev-executor` hits an unresolved blocker after max 3 debug attempts, append:

```markdown
### Blocker Diagnosis (Halted — Max Retries Reached)
- **Failing Task:** `Task <M>` (left unchecked `- [ ]`)
- **Root Cause Hypothesis:** <concise diagnosis>
- **Command & Exact Error:** `<command>` -> `<error summary>`
- **Working Tree State:** <modified/untracked files preserved for inspection; no `git reset --hard` performed>
- **Options to Unblock:**
  - **A:** <option 1>
  - **B:** <option 2>
```

---

## 4. `dev-reviewer` Unified Audit Report Contract (Phase A)

All findings across **Spec Traceability**, **Security**, **Non-Security (`ponytail-review`)**, **Anti-Weakening**, **Guide Compliance**, and **ADR Audit** share ONE numbered report with zero overlap:

### Severity Mapping Table

| Bucket | Includes |
|---|---|
| **Must fix** | Security `critical` / `high` (concrete trust-boundary evidence); Bugs; Data Loss; Scale crash at expected load; Missing SPEC / Acceptance Criterion; Anti-Weakening violation (`@ts-ignore`, `# type: ignore`, `# noqa`, `eslint-disable`, `test.skip`, lowered test severity, weakened assertions, swallowed errors, stubs); Hard repo guide violation; Unintended `Accepted` ADR violation. |
| **Should fix** | Security `medium` (concrete evidence); Missing Test for risky logic; Real Speed issue; Duplication / YAGNI / Bloat (`ponytail-review`); Coding convention guide violation; Unpromoted `Proposed` ADR; Intentional ADR change missing supersede; High-risk `shortcut:` (security, data loss, public contract, hard-to-reverse) without ADR. |
| **Nice to have** | Security `low` / `informational`; Small speed-ups; Minor simplifications. |
| **Needs Validation** *(unrated — NO severity assigned)* | Source-grounded security boundary hypothesis blocked by missing external/deployment visibility (include missing fact + safe local/owner validation plan). |

### Report Template

```markdown
## Phase A Review Report

**What this change does:** <2-3 plain sentences explaining the feature diff>
**Diff scope:** `<base_ref>...HEAD` (+ uncommitted if any) | **Assumed load:** <single-user / multi-user / batch / etc.>

### Must fix
1. **<Short title>** `[Category]` (`<file:line>`)
   - **What this is:** <1-2 short sentences of context>
   - **Problem:** <Concrete failure case, violated SPEC/guide/ADR section, or trust-boundary exploit path>
   - **Fix:** <Smallest effective fix>
   - **If we skip it:** <Concrete user/system consequence>

### Should fix
2. ...

### Nice to have
3. ...

### Needs Validation (Unrated)
- **<Title>** (`<file:line>`) — Missing fact: <what cannot be proven from source>. Validation plan: <safe check>.

---
- **Verdict:** `Ship.` | `Fix <numbers> first.`
- **Lean:** `-<N> lines possible.` *(omit if none)*
- **Not checked:** <1 line if something mattered and could not be checked; omit if none>
- **Guides checked:** <exact paths>
- **ADRs:** <audit result — clean / created / promoted / superseded / missing>
```
*(Skip any empty bucket. If zero findings across all buckets, output `What this change does:`, `Looks good. Ship.`, one line on what was checked, plus `Guides checked:` and `ADRs:`.)*

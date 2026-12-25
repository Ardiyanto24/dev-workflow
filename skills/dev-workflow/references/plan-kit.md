# Plan Kit (`dev-planner` Baseline Reference)

Self-contained planning, clarification, task-sizing, and risk-tagging discipline for `dev-planner`.

## 1. Read-Only SPEC & Completeness Lens
- Existing repo SPEC files are **strictly read-only**. Never create `SPEC.md`, `SPEC-<module>.md`, Capability Maps, or `docs/intent/*.md`.
- **Section-Scoped Reading:** Read `ROADMAP.md` Execution Index / TOC first, then read **only** the line ranges / `§` sections for the target `FX` block. Never dump multi-hundred-line files blindly.
- **Completeness check:** Verify the target scope has:
  1. **Objective & testable Success Criteria** — reframe vague asks ("make it faster", "clean up") into concrete, measurable conditions.
  2. **Executable Commands** — exact build, test, lint, and typecheck commands from the repo.
  3. **3-Tier Boundaries** — `Always`, `Ask first`, `Never`, plus explicit **`Out of scope`** (silent disagreement on non-goals causes half of all rework).
- **Surface assumptions explicitly:** Never silently fill ambiguous requirements; record confirmed assumptions under `## Clarifications, Decisions & Assumptions` in `tasks/plan.md`.
- **Frontend-First UI Distillation (UI-facing `FX` ONLY):** If the repo is Frontend-First or provides agreed UI designs, read those UI files FIRST and distill user actions, endpoints, and DB fields once into `## UI-to-API/DB Contract` in `tasks/plan.md`. Tag missing backend/DB support as `[UI-GAP]` and add additive tasks following repo guides.

## 2. Adaptive Clarification Protocol (`manual` mode)
- **Skip interviewing** when confidence is already `>= 95%` (or on a clear `quick` / `Low`-risk task).
- When confidence `< 95%`, ask **strictly one question at a time** in plain chat (never batch; never announce a fixed count like *"1 of 3"* or *"I have N questions"*).
- **Required structure on every turn:**
  1. `Understanding:` 1-sentence current read of the requirement.
  2. `Confidence: ~<XX>% — still unclear:` concise list of unresolved gaps.
  3. `Context / Why:` 2–3 sentences explaining the concrete gap/conflict in SPEC, guides, or codebase and what downstream choice depends on it.
  4. `Question:` one focused question.
  5. `Options (A / B / C [or D]) + Recommendation:` concrete trade-offs with recommended choice and 1-line rationale.
- **Dynamic re-evaluation:** Re-score `Confidence` honestly after every answer. If an answer exposes a new downstream gap, hold/lower `Confidence < 95%` and ask the follow-up.
- **Catch "want vs should want" & hollow yeses:** If the user gives buzzwords ("scalable", "modern") or passive delegation ("whatever you think"), narrow down with two concrete trade-off options rather than guessing.
- **95% Stop Test:** Stop interviewing **only** when you can predict the user's answer to the next 3 questions AND zero ambiguities remain that would force `dev-executor` to guess. If confidence does not rise after 3+ rounds, pause and tell the user something foundational is unclear.
- Once `>= 95%`: emit a 1-line `Confidence: >=95%` confirmation and proceed directly to writing `tasks/plan.md`, `tasks/todo.md`, and any `Proposed` ADRs (no intermediate stop turn).
- **`autopilot` mode:** Self-interview internally and log every decision + rationale under `## Clarifications, Decisions & Assumptions`.

## 3. Task Breakdown, Engineering Atomic Sizing & Phase Risk Tagging
- **Conflict Guard:** Never overwrite an existing `tasks/plan.md` or `tasks/todo.md` with unchecked tasks belonging to different work without explicit user confirmation.
- **One `FX` = One Plan:** Map `[FX.1..k]` slices to `Phase 1..k` inside ONE `tasks/todo.md`. Place one `## Checkpoint N` at the end of every Phase (2–5 tasks per Phase). Never include `- [ ] Review with human before proceeding` in intermediate checkpoints.
- **Order bottom-up & fail-fast:** Build foundation/dependencies first, place highest-risk/uncertain tasks early, and prefer **vertical slices** (end-to-end verifiable paths) over horizontal layer dumps.
- **Engineering Atomic Definition (ACID Test — NOT Physics Micro-Splitting):**
  - **1 Atomic Task = 1 self-contained, verifiable behavior unit worthy of 1 atomic git commit** (including its own unit/component tests).
  - **ACID Stop Test:** Ask *"If I split this task in two, can each half still compile, deliver an independent behavior, and be meaningfully verified on its own?"* If **NO** -> **STOP SPLITTING** (it is already atomic). If **YES** -> splitting is allowed.
- **Mandatory Merge Rules (Anti-Micro-Task):**
  - **NEVER** create standalone tasks just for: types/interfaces/DTOs, wiring/imports/export barrels, a single field/column, or separating production code from its own unit tests (keep E2E/cross-module integration tests separate only when spanning multiple tasks).
  - **MUST MERGE** tightly coupled files that change together for one behavior (e.g., `migration + repository + DB test` = 1 Task).
  - **Slice Sizing (`XS` / `S` / `M` only):** `XS` (1–2 files: localized fix/config/UI tweak + test) | `S` (2–3 files: 1 endpoint/component/stage + test) | `M` (3–6 files: 1 complete domain/vertical slice + test).
  - **Split ONLY when** a task touches `> 6` files (excluding lockfiles/snapshots), needs `> 3` acceptance bullets, crosses `> 1` independent subsystem, or joins **two independent features** with `"and"` (e.g., *"Add auth and billing"* — implementing a feature *with validation and tests* is ONE task, NOT two).
- **Hard Task & Phase Budget (Cross-Model Consistency Gate):**
  - **`Compact Plan`** (`<= 40` lines; `quick` / `Low` / bugfix / small tweak): **1–5 tasks**, **1 Phase**. Omit routine `Risks` table.
  - **`Full Plan`** (`<= 80` lines; 1 feature / 1 `FX` block): **6–15 tasks**, **2–4 Phases** (`2–5` tasks/Phase).
  - **Hard Ceiling (`> 18` tasks or `> 4` Phases — Scope Overrun Gate):** After applying Merge Rules, if work still exceeds **18 tasks or 4 Phases**, **STOP** — do **NOT** generate a giant `tasks/todo.md`. Propose splitting into sequential `FX` / `batch` queue items (6–15 tasks each) and plan **only the first item** (or recommend `/dev-workflow batch-prep` / `/roadmap-builder`).
- **Calibration Anchors (Bad vs Good):**
  - *Typical counts:* Bugfix/UI tweak = `1–3` tasks | 1 CRUD feature (DB+API+UI) = `4–8` tasks | 1 complex `FX` (auth/pipeline) = `8–15` tasks.
  - *Bad (5 micro-tasks):* `T1: add DTO`, `T2: add repo`, `T3: add service`, `T4: add route`, `T5: add unit test`.
  - *Good (2 atomic tasks):* `T1: Add invoice migration & repository with DB tests`, `T2: Add invoice service & API endpoint with validation tests`.
- **Per-Phase Risk Tagging (Mandatory):** Tag every `## Phase N` with `Risk: Low | Medium | High` + a 1-line reason using the highest signal present in its tasks:
  - **`High`:** Auth/session/JWT/OAuth/API keys/RBAC/multi-tenant isolation; DB schema/migrations; money/billing/quotas; destructive ops (delete/overwrite/restore); public API/breaking contracts; concurrency/locking/queues/state machines; crypto/secrets; AI/LLM tool/prompt boundaries; or net-new repo architecture.
  - **`Medium`:** Standard business logic/CRUD/validation following existing repo patterns; 2–5 file intra-module integration; non-trivial bug fixes; targeted refactors changing callers.
  - **`Low`:** UI layout/styling/copy, presentational components without critical state, minor config/docs/test-only refactors, pure helpers without I/O (≤ 3 files, clear pattern).
- **Pointer Discipline (`Pointer > Prose`):**
  - Cite `SPEC §X` and `GUIDE §Y` by short pointers; never copy SPEC paragraphs into `tasks/plan.md` or `tasks/todo.md` (keep each task `6–10` lines).
  - Pin domain-relevant guides + repo-wide baselines (`AGENTS.md`, `GIT_GUIDE.md`) in `tasks/plan.md` (`## Applicable Guides & Rules`) and per Phase (`Guides to read:`). Inspect `Files likely touched` for cross-domain boundary guides.

## 4. ADR Trigger (Lazy-Load `adr-guide.md`)
- Only read `adr-guide.md` and draft `Status: Proposed` ADRs for **expensive-to-reverse** decisions (major framework/dependency, data model/schema, auth/security boundary, public API contract, concurrency/storage/infra pattern, or spec-supplementing architecture).
- Cheap-to-reverse choices belong in `tasks/plan.md` only. If none cross the threshold, write `ADRs: none (<concrete reason>)`.

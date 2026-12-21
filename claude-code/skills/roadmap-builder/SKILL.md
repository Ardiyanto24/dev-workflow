---
name: roadmap-builder
description: >-
  Builds or standardizes a token-friendly, domain-agnostic project ROADMAP.md
  using the universal 3-level hierarchy (MX Milestone -> FX Work Block -> [FX.Y]
  Slice) tailored to feed cleanly into /dev-workflow and /dev-workflow overnight.
  Supports Frontend-First (Web/Mobile) and Contract/Pipeline-First (Data
  Engineering, Backend, CLI, Infra) projects. Use when creating a new roadmap,
  restructuring an existing roadmap, or adding new milestones.
argument-hint: "[create|refactor|extend] <project or milestone context>"
---

# Roadmap Builder (`/roadmap-builder`)

Create or standardize a repository's `docs/ROADMAP.md` (or existing `ROADMAP.md`) into a universal, domain-agnostic 3-level hierarchy that plugs directly into `/dev-workflow` without wasting tokens or fragmenting work into overly small cycles.

## Hard Boundaries

- **Single output artifact:** Write or update **ONLY** `docs/ROADMAP.md` (or the repository's existing roadmap file path).
- **NEVER** edit `SPEC` files, write application source code, or create `tasks/plan.md` / `tasks/todo.md`.
- **Granularity ceiling:** Stop strictly at the `[FX.Y]` slice level. **NEVER** list per-file implementation tasks inside `ROADMAP.md` (that belongs to `dev-planner` at execution time).

---

## Universal 3-Level Hierarchy (`MX` -> `FX` -> `[FX.Y]`)

Every project — regardless of domain — uses the exact same 3 levels:

| Level | Code | Universal Meaning | Web / Mobile | Data Engineering | Backend / Infra / CLI |
|---|---|---|---|---|---|
| **Level 1** | **`MX`** | **Milestone** *(Safe-Stop Checkpoint — stable if work pauses here)* | 1 complete Module *(Auth, Finance, Tasks)* | 1 Pipeline Layer / Stage *(Ingestion, Warehouse, Serving)* | 1 Subsystem *(Core API, Observability, Deploy)* |
| **Level 2** | **`FX`** | **Work Block = 1 `/dev-workflow` Cycle** *(1× Planner -> Executor -> 1× Reviewer -> 1 PR; globally numbered `F1..Fn`)* | **1 Menu / Page Flow** *(`F8` Tracks, `F14` Transactions)* | **1 Domain Pipeline / Layer Slice** *(`F1` Shop Extractor, `F2` Staging dbt, `F3` Silver Commerce)* | **1 Capability / Infra Block** *(`F1` Monorepo+CI, `F2` OpenAPI+DB)* |
| **Level 3** | **`[FX.Y]`** | **Slice / Phase inside `FX`** *(maps to `Phase 1..k` in `tasks/todo.md`)* | **1 Feature inside the Menu** *(`F14.1` Record, `F14.2` Transfer, `F14.3` Void)* | **1 Stage inside the Domain** *(`F2.1` dbt Init+Macros, `F2.2` Shop Staging, `F2.3` Ads Staging)* | **1 Increment** *(`F1.1` Init, `F1.2` CI, `F1.3` Docker)* |

### Right-Sizing Guardrails for `FX` (Token Efficiency Gate)
- **Target size per `FX`:** **~6–16 Tasks** total (typically **2–4 `[FX.Y]` slices**).
- **Anti-fragmentation:** Never split 3–5 small scaffolding/config/CRUD tasks into separate `FX` blocks — combine cohesive small slices into **one `FX`** so `/dev-workflow` runs 1× `dev-planner` and 1× `dev-reviewer` instead of 3×.
- **Anti-bloat:** If a single `FX` is estimated to exceed **~18–20 Tasks** or combine multiple heavy subsystems (e.g., OpenAPI + DB foundation + an entire 16-task HTTP/worker service skeleton), split it into **two `FX` blocks** so each stays well within a single execution quota window.

---

## 5-Step Procedure

### Step 1: Read-Only Discovery (Detect Domain & Approach)
1. Inspect repository rules and docs: `AGENTS.md` / `CLAUDE.md`, `docs/spec/*`, `docs/guide/*`, `docs/product/*`, existing `ROADMAP.md` (if refactoring/extending), and any UI design folder (e.g., `docs/design/ui/`, Figma specs, wireframes).
2. Auto-detect the project's delivery paradigm:
   - **`Frontend-First`** (repo declares Frontend-First or contains agreed UI designs/mockups): Every `MX` and `FX` MUST pin exact UI design file paths so `dev-planner` reads UI first to catch unmapped backend/DB requirements.
   - **`Contract/Pipeline-First`** (Data Engineering, Backend API, CLI, Infra): Pin exact `SPEC` section numbers and domain `GUIDE` paths.

### Step 2: Strategic Clarification (Confidence-Driven — Only If High-Level Gaps Exist)
- If `SPEC` and product docs already give `>= 95%` confidence on scope, MVP boundaries, and module priorities, skip interviewing.
- If strategic gaps remain (`Confidence < 95%`), ask **strictly one question at a time in plain chat** showing `Understanding` + `Confidence: ~<XX>% (still unclear: ...)` -> `Context / Why` -> `Question` -> `Options A–C/D (+ Recommendation)`. **NEVER** announce a fixed total question count (`1 of 3` / `1/3`), never use `AskUserQuestion`, and re-evaluate `Confidence` dynamically after each answer until `>= 95%`.

### Step 3: Dependency Map & Execution Waves
- Distinguish **hard dependencies** (`-->`: upstream must finish first) from **soft / additive dependencies** (`-.->`: can start in parallel or wire additively later).
- Produce:
  1. A Mermaid `flowchart TD` dependency diagram across `M0..Mn`.
  2. A **Parallel Execution Waves** table (Wave 0..k, parallel tracks, entry gate, isolation boundary).
  3. The longest **Critical Path**.

### Step 4: Write Token-Friendly `docs/ROADMAP.md`
Follow this exact structure so downstream `/dev-workflow` and `overnight` agents can jump straight to a target `FX` without reading the entire file:

1. **Frontmatter & Purpose:** Document ID, scope, version, paradigm (`Frontend-First` or `Contract/Pipeline-First`), and the 3-level hierarchy rule (`1 FX = 1 /dev-workflow cycle`).
2. **Milestone Overview Table (`M0..Mn`):** `Milestone | Name | FX Blocks | Hard Prerequisites | Status`.
3. **Execution Index Table (`F1..Fn`) — REQUIRED for Section-Scoped Reading:**
   ```markdown
   | FX | Milestone | Work Block Name | Slices | Est. Size (`S/M/L`) | Depends On | Primary Pointers (`SPEC` / `GUIDE` / `UI`) |
   |---|---|---|---|---|---|---|
   | `F1` | `M0` | Monorepo, CI & Release | `F1.1–F1.3` | `M` (~14 tasks) | — | `PROJECT_SPEC §2`, `GIT_GUIDE §1,§4` |
   ```
   - Size guide: `S` (~5–8 tasks), `M` (~9–15 tasks), `L` (~16–20 tasks — flag if candidate to split).
4. **Dependency Map (Mermaid) + Execution Waves + Critical Path.**
5. **Milestone Sections (`### Milestone X: ...`):**
   - Status, Objective, Prerequisites, Spec/Guide Pointers (**specific `§` sections, never just whole folders**), and UI Design Pointers (if `Frontend-First`).
   - Ordered **`FX` blocks**, each containing **`[FX.1]`, `[FX.2]`, ...** with:
     - **Pointers (`SPEC` / `GUIDE` / `UI`)** scoped to that `FX`.
     - Per `[FX.Y]`: **Description** (2–3 crisp sentences) + **2–3 testable Success Criteria** (zero per-file tasks).
   - **Safe-Stop Guarantee:** What is stable if work stops here, and why unbuilt downstream milestones cause zero harm.
   - **Checkpoint Exit Criteria:** 3–5 concrete verification bullets.
   - **External Prerequisites / `[Open]` Decisions:** Credentials, third-party accounts, or open decisions to close before entering `overnight-prep` for this Milestone.

### Step 5: Self-Audit & User Approval Gate
Before finishing, verify every box:
- [ ] Global numbering `F1..Fn` is strictly sequential and unique across all milestones.
- [ ] Every `FX` is right-sized (~6–16 tasks; no tiny 2–4 task `FX` fragmentation and no >20 task monoliths).
- [ ] Execution Index Table exists at the top with `Est. Size` and specific `SPEC`/`GUIDE`/(UI) pointers.
- [ ] Every `MX` has a Safe-Stop Guarantee, Checkpoint Exit Criteria, and `[Open]` prerequisites.
- [ ] If `Frontend-First`, every UI-facing `FX` pins its exact design file(s).
- [ ] Zero per-file technical tasks leaked into `ROADMAP.md`.

Present a concise summary of the `MX -> FX` structure and ask the user to approve or request adjustments.

# ADR Guide (Shared Lazy Reference — `dev-planner`, `dev-executor`, `dev-reviewer`)

Load this reference **only** when drafting, promoting, updating, or auditing Architecture Decision Records (ADRs).

## 1. Sharp ADR Threshold
- **Write an ADR ONLY for expensive-to-reverse decisions:**
  - Major framework, library, or runtime dependency choice
  - Data model / database schema or persistence strategy
  - Auth, authorization, encryption, or security boundary design
  - Public API / data contract or breaking interface choice
  - Concurrency, caching, queue, storage, or infrastructure pattern
  - Architectural choices that supplement a read-only repo SPEC
- **Do NOT write an ADR** for cheap-to-reverse local choices, routine refactors, or minor assumptions — record those as 1-line notes in `tasks/plan.md`.

## 2. Match Existing Repo Convention First
Before creating an ADR, inspect the repository for existing ADR conventions (directory, `.adr-dir`, numbering, filename pattern, markup, headings).
- Match existing directory, numbering sequence, naming, and headings exactly.
- Only when no convention exists, default to `docs/decisions/ADR-NNN-<slug>.md` with this compact structure:

```markdown
# ADR-NNN: <Decision Title>

- **Status:** Proposed | Accepted | Superseded by ADR-XXX | Deprecated
- **Date:** YYYY-MM-DD

## Context
<Constraints, problem, and why this decision matters now — 3–5 crisp lines>

## Decision
<Exact decision taken>

## Alternatives Considered
- **<Option A>:** <Pros / Cons — why rejected>
- **<Option B>:** <Pros / Cons — why rejected>

## Consequences
- <Positive and negative trade-offs, operational/migration impact>
```

## 3. End-to-End Lifecycle Across Roles
`Proposed` -> `Accepted` -> (`Superseded by ADR-XXX` | `Deprecated`). **Never delete old ADRs.**

- **`dev-planner`:** Draft `Status: Proposed` ADRs for known expensive-to-reverse decisions and link them under `## Architecture Decisions` in `tasks/plan.md`.
- **`dev-executor` (Final Implementation Phase):** Reconcile all `Proposed` ADRs with what was built (`Proposed` -> `Accepted`, or `Rejected`/`Deprecated`), mark replaced ADRs `Superseded by ADR-XXX`, write new `Accepted` ADRs for any *emergent* expensive-to-reverse decisions, and commit (`docs(adr): ...`).
- **`dev-reviewer`:** Flag unpromoted `Proposed` ADRs (`Should fix`), unintended contradictions of `Accepted` ADRs (`Must fix`), intentional overrides missing supersede (`Should fix`), and undocumented high-risk `shortcut:` or architectural shifts (`Should fix`). Update/add ADRs if Phase B fixes change a design/security boundary.

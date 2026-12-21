# Review Kit (`dev-reviewer` Baseline Reference)

Review every feature diff like the senior engineer who will be paged when it breaks. Priority order: **correct, safe, holds under load, tested, fast, lean**.

## 1. Understand Connected Code (Never Review a Diff in a Vacuum)
1. Read `tasks/plan.md` (especially `Base ref:`, `SPEC / ROADMAP pointer(s)`, `## UI-to-API/DB Contract`, `## Applicable Guides & Rules`, `## Architecture Decisions`, `## Context Digest`) and `tasks/todo.md`.
2. Read **only** the pinned `§` sections of referenced SPEC files and repo guides (`AGENTS.md`/`CLAUDE.md` + `## Applicable Guides & Rules`). Do not dump unrelated SPEC chapters or raw UI HTML files unless investigating a concrete UI defect.
3. Inspect the full diff (`git diff <base_ref>...HEAD` + staged/uncommitted changes), **then read connected code**:
   - Callers of every changed function, functions it calls, sibling routes/handlers (*weakest parallel path*), and tests.
   - Whenever a signature, return shape, or behavior changes, **grep every caller** across the repo.
   - Trace real data flow: entry -> storage/state -> output.
4. Identify expected load from repo/config/README (single-user script vs multi-user/concurrent service vs batch) and state it in the report (`Assumed load:`).

## 2. Mandatory 7-Trigger Security Tripwire (Fail-Closed — Runs on EVERY Diff)
Scan the entire diff against all 7 triggers. Even on a `Low`-risk or tiny diff, if **ANY** single trigger matches:
- **STOP and load `security-review.md`** before completing Phase A *(and if you are running on a lighter model tier, note `SECURITY_TRIPWIRE_ACTIVE` and run full security audit — never skip or downgrade)*.
- Also load `security-auth-protocol.md` if Trigger 1 involves OAuth/OIDC, SAML, MFA/passkeys, mTLS, or HTTP proxy/cache framing, and `security-ai-llm.md` if Trigger 3/4 involves LLM prompts, RAG, agent tools, or MCP.

| # | Security Tripwire Surface |
|---|---|
| **1** | Auth, sessions, JWT, OAuth/OIDC, API keys, cookies, CORS, CSRF, login/recovery, or auth middleware |
| **2** | Authorization, roles/RBAC, tenant/owner scoping, multi-tenant queries, shared cache keys, or ACL checks |
| **3** | Untrusted/external input reaching a sink: SQL/NoSQL, shell/exec, HTML/DOM, file path/fs, redirect, URL fetch, template, regex, deserialization, or LLM output |
| **4** | State-changing business logic: money/credits/quantities, state machines, `check-then-act`, export/import, bulk ops, search/filter/sort on restricted data, soft-delete/restore |
| **5** | Crypto/hashing/RNG, secrets, `.env`, logging of user/sensitive data, error responses, or PII storage/deletion |
| **6** | Dependencies/lockfiles, install/build scripts, CI workflows, container/deploy/IAM/infra config |
| **7** | Unbounded input driving CPU, memory, disk, DB fan-out, pagination, uploads, retries, webhooks, or paid APIs |

*(Even when zero triggers fire, still verify no hardcoded secrets, `eval`/`innerHTML`, or weakened checks exist.)*

## 3. Non-Security Audit Axes
1. **Spec & Acceptance Criteria Traceability:** Check every objective/success criterion in `tasks/plan.md` (and pinned SPEC) and every acceptance criterion in `tasks/todo.md` against actual code + tests. Missing, broken, or partial implementation -> **`Must fix`**.
2. **Bugs:** Wrong result, crash, missed edge cases (empty, zero, last item, rounding, timezone, null/undefined), broken caller, or a fix applied in one caller while shared code remains broken. At every boundary/limit, test values **just below and just above** against the code's own invariant — not just ticket examples. -> **`Must fix`**.
3. **Data Loss Risk:** Swallowed exceptions, writes in wrong order, missing transaction/rollback on partial failure. -> **`Must fix`**.
4. **Scale (at assumed load):** Non-atomic check-then-write races, duplicate work across processes, unbounded memory/lists, N+1 queries, $O(n^2)$ on large input, per-process state that must be shared. Crashes/corruption at expected load -> **`Must fix`**; real slowdowns -> **`Should fix`**.
5. **Missing Tests:** Risky new logic (branching, parsing, money, security, data writes, bug fixes) lacking a focused test that fails when broken. One sharp test beats vanity coverage. -> **`Should fix`**.
6. **Speed & Lean:**
   - Real slowness -> **`Should fix`**; small speed-ups -> **`Nice to have`**.
   - Lean/bloat (`delete` dead code/unused options, `reuse` existing repo helper with path, `stdlib`/native instead of new dep, `yagni` single-impl abstraction, `merge` near-copies, `split` a function mixing unrelated jobs — split by job, never by line count) -> **`Should fix`** (or **`Nice to have`** if minor).
7. **Anti-Weakening Audit:** Scan full diff for new `@ts-ignore`, `@ts-expect-error`, `# type: ignore`, `# noqa`, `eslint-disable`, `test.skip`/`xit`/`pytest.mark.skip`, lowered lint/test severity (`error` -> `warn`), weakened assertions, swallowed errors, or leftover stubs -> **`Must fix`**.
8. **Guide & ADR Compliance:**
   - Hard/safety/isolation/contract violations of pinned repo guides -> **`Must fix`**; coding convention violations -> **`Should fix`** (always cite file + section + line).
   - If ADRs exist or architectural shifts occurred, load `adr-guide.md`. Unintended contradiction of an `Accepted` ADR -> **`Must fix`**; unpromoted `Proposed` ADR, missing supersede, or undocumented expensive-to-reverse decision -> **`Should fix`**.
   - Local, reversible `shortcut:` comments stating their limit are conscious decisions, **not findings** (unless expected load already crosses the limit). High-risk `shortcut:` touching security, data loss, or public contracts without an ADR -> **`Should fix`**.

## 4. Verification Before Reporting
- **Concrete-case rule:** Every finding must state a concrete failure case (*"this input/situation produces this wrong result"*). No concrete case, no finding.
- **Re-read to confirm:** Verify the caller exists, the value can truly be null/empty, and unused code is genuinely unused.
- **Smallest effective fix:** Prefer fixes that delete code; never propose layers, frameworks, or config the problem does not need. No style taste, no vague *"consider..."* warnings.
- Output using the unified Phase A Report Contract in `contracts.md` (globally numbered `1, 2, 3...`, 4-part plain-language format: `What this is`, `Problem`, `Fix`, `If we skip it`).

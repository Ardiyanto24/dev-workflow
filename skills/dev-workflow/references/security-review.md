# Security Review (`dev-reviewer` Lazy Core — Mandatory When Any Security Tripwire Fires)

Find vulnerabilities that cross a real trust boundary, grounded in source evidence and concrete impact.

## 1. Trust-Boundary Evidence Contract
Every **confirmed** security finding MUST name all 6 elements:
1. **Lower-trust principal** (unauthenticated caller, low-privilege user, another tenant, external service, or untrusted content writer)
2. **Accepted input or action**
3. **Intended control** (or missing control where one is required)
4. **Crossed trust boundary** (exact `file:line` path)
5. **Affected principal or resource**
6. **Concrete observed or source-proven outcome**

- **Trust follows who wrote a value, not which channel delivered it:** HTTP bodies/headers, uploads, webhooks, message queues, **LLM output**, another process's CLI/env, and filenames/paths on shared volumes are all untrusted.
- **Source-Visibility Honesty (`Needs Validation (Unrated)`):** If a decisive control lives outside the repo (reverse proxy, CDN/WAF, cloud IAM/bucket ACL, IdP config, deployed headers), do **not** guess its presence or absence and **assign NO severity**. Report it under `Needs Validation (Unrated)` naming the exact missing fact and a safe local or owner-observed validation check.
- **Smallest Effective Fix:** Enforce the missing invariant at the **last trusted decision point** with the narrowest repo-relative change + regression test.

## 2. Severity Calibration (Map to `contracts.md` Buckets)
- **`critical` -> `Must fix`:** Unauthenticated RCE, full data-store read/write, or arbitrary account takeover.
- **`high` -> `Must fix`:** Fully defeats an explicit security control with real consequences (auth bypass, cross-tenant read/write, stored XSS affecting others, authenticated RCE, unauthenticated remote crash/stop of shared service).
- **`medium` -> `Should fix`:** Real boundary violation with narrow blast radius, uncommon preconditions, or weakened (not fully defeated) control.
- **`low` / `informational` -> `Nice to have`:** Non-secret internal disclosure or minimal-impact prerequisite.
- **`high` vs `medium` test:** Does it *fully defeat* an explicit control for a consequential action, or only weaken it? If you cannot name concrete damage, lower the severity.

## 3. Eight High-Impact Attack Class Lenses
Inspect only the classes relevant to the diff, tracing callers and sibling paths:

1. **Injection & Indirect/Second-Order Sinks**
   - Parameterize SQL/NoSQL/shell queries; auto-escape or allowlist-sanitize HTML; avoid `eval`/`exec`/dynamic `Function`/`vm`/unsafe deserialization.
   - Check **indirect / second-order** flows: safely stored data later used as a file path, JSON path, template, regex, URL, or raw HTML; injection via keys, field names, headers, or logs.
2. **Access Control, Multi-Tenant Isolation & Lifecycle**
   - Check **authorization per resource (IDOR)**, not just authentication. Verify **every parallel door** (bulk, batch, export, import, background jobs, admin, legacy routes) enforces the same rule — effective policy equals the weakest path.
   - A `tenant_id`/`owner_id` column is **not** isolation: verify the actual query, ORM scope, raw/bypass client, and **cache/object/dedup keys** bind tenant & environment (no namespace collision).
   - Check mass assignment (request body overriding restricted/owner/role fields) and **lifecycle drift** (soft-deleted records or revoked roles/tokens still accessible via direct lookup, search index, cache, signed URL, or restore).
3. **Auth, Sessions, Tokens & HTTP Trust** *(load `security-auth-protocol.md` for OAuth/OIDC, SAML, WebAuthn/MFA, mTLS, or proxy/cache framing)*
   - Verify password hashing (`bcrypt >= 12`, `scrypt`, `argon2`); session cookies (`httpOnly`, `secure`, `sameSite`, bounded `maxAge`; never auth tokens in `localStorage`).
   - JWT: verify signature + server-pinned algorithm/key + `exp`/`nbf`/`aud`/`iss` (treat `kid`/`jku`/`x5u` as untrusted; reject tokens signed for another service).
   - Rotate session ID on login/privilege change; invalidate on logout/password change/revoke. Check CSRF on cookie-authenticated mutations, CORS (`*` + credentials forbidden), open redirects (`redirect`/`next`/`return`), and `Host`/`X-Forwarded-*` trust.
4. **Business Logic & State Machines**
   - Can a caller skip steps, go backward, replay a completed flow, or leave partial state unrolled-back on step 2 failure?
   - Non-atomic `check-then-act` races (double-spend, double-approve, lost update); negative/zero/overflow/precision-loss/type-coercion quantities; exact expiry/timezone boundaries; **fail-open** behavior when config is missing, flag is off, or dependency fails.
5. **Feature Abuse & Data Leakage**
   - **Export/backup:** leaks other tenants, restricted fields, soft-deleted rows, or pruned history?
   - **Import/restore:** bypasses schema/ACL/owner checks or overwrites foreign records?
   - **Search/filter/sort oracle & enumeration:** sorting/filtering on hidden fields reveals values, or error/status/size/timing differences leak existence across protected boundaries?
   - **Preview/draft/cache:** private content cached publicly or exposed via listings/feeds?
6. **File, Path & Network Boundaries (SSRF / Derived Paths)**
   - **Path traversal & destructive ops on derived paths:** before delete/move/overwrite, resolve symlinks -> confirm inside **allowlisted root** -> at least 1 level below root -> verify ownership; fail closed (never fall back to broader path). Check zip-slip & check/use TOCTOU.
   - **SSRF:** user-influenced URLs (webhooks, previews, imports) must allowlist scheme/host, resolve **all** DNS records (IPv4 + IPv6) rejecting private/loopback/`169.254.169.254`, forbid redirects, and account for DNS-rebinding TOCTOU.
   - **Uploads:** allowlist MIME types, cap size, verify magic bytes where content matters (never trust extension alone).
7. **Cryptography, Secrets & Privacy**
   - No weak RNG for tokens/nonces, no static IVs/ECB/unauthenticated encryption, no timing-unsafe secret comparisons, no fail-open crypto error paths.
   - No hardcoded secrets, committed `.env`/keys, secrets/PII in logs/URLs/stack traces/public error bodies. Check PII minimization and deletion paths (including caches/indexes/backups) when personal data is stored.
8. **Availability & Supply Chain**
   - **Amplification & exhaustion:** catastrophic regex backtracking (ReDoS), decompression/nested expansion, unbounded pagination/DB fan-out, unbounded buffers/cache cardinality, FD/handle leaks, detached work after disconnect, expensive pre-auth work, retry storms without jitter/caps, poison records blocking shared queues.
   - **Dependencies/supply chain:** lockfile boundary integrity, fail-closed install scripts, reachability triage for critical/high advisories (no blind `--force`), new dependency typosquat/provenance review.
   - **AI/LLM surfaces:** if diff touches LLM prompts, RAG, tool dispatch, or MCP, load `security-ai-llm.md`.

## 4. Anti-Patterns (Do NOT Report)
- Theoretical checklist deviations or defense-in-depth advice with **no reachable trust-boundary violation**.
- Guessing unseen proxy, CDN, IdP, browser, or cloud config instead of using `Needs Validation (Unrated)`.
- Assigning any severity to `Needs Validation` items.
- Treating intended same-principal authority or self-impact as a cross-boundary vulnerability.
- Flagging a missing flag/header without tracing whether the data is actually sensitive and reachable by a lower-trust principal.

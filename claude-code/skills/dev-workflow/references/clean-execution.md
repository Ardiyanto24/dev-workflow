# Clean Execution (`dev-executor` Baseline Reference)

Self-contained minimalism, incremental slicing, pragmatic testing, and anti-weakening discipline for `dev-executor`.

## 1. Before You Edit (Impact & Escalation Check)
- Read the task and the code it touches. List every impacted surface: callers, tests, fixtures, config, exports.
- Check what your change could break: data loss/exposure, broken callers, contract drift. That is your scope — extra features are not.
- **Surface Escalation Guard (Fail-Safe):** If executing a `Low` or `Medium` Phase and you discover a task must edit a **`High`-risk surface** (auth/RBAC/multi-tenant query, DB migration, billing/money, destructive file/data op, public API contract, crypto/secrets, or shared security middleware) that was not tagged `High`, **STOP before editing that file** and return a `Risk Escalation` notice to the orchestrator so the Phase is upgraded to `High`.

## 2. Smallest Complete Change Ladder
Take the first option that fully solves the task:
1. **Does it need to exist?** Skip unrequested features, flags, options, and "for later" flexibility.
2. **Already in this codebase?** Reuse the existing helper, component, service, or pattern the way surrounding code does.
3. **Standard library or platform feature?** Use it (unless the project has a house wrapper/component).
4. **Already-installed dependency?** Use it. Never add a new dependency for a few lines of logic.
5. **Clear one-liner?** Use it — but a clever one-liner that needs decoding is not short.
6. **Otherwise:** Write the minimum straightforward, obviously-correct code that works.

- **Rule of 3:** Three similar lines beat a premature abstraction. No speculative wrappers, factories, or config switches. Deletion beats addition.
- **Preserve codebase structure:** Match existing layers, naming, interfaces, and conventions.
- **Bug fixes:** Grep every caller of the touched function first, then fix the root cause once in shared code.
- **Comments:** Comment only the *why* the code cannot show (1 line). For conscious local compromises with a known limit, mark `shortcut: <the limit>, <when to upgrade>`.
- **Never cut:** Trust-boundary validation, error handling preventing data loss, security controls, accessibility, or explicit SPEC/plan/guide requirements (including the Mandatory ADR Gate).

## 3. Incremental Slice & Scope Discipline
- **Scope Discipline:** Touch only what the current Task requires. Never "clean up" adjacent code, modernize unrelated syntax, or mix refactors with behavior changes.
- **Safe Defaults & Rollback-Friendly:** Default new options to safe/conservative behavior. Prefer additive changes; keep code compilable and green after every increment.
- **No Redundant Re-Runs:** Run each verification command after a change that could affect it. Once a command passes, do **not** re-run the exact same command unless code changed afterward.
- **Concise Verification Output:** Capture exit status and summary lines; avoid dumping hundreds of lines of passing test logs into context.

## 4. Tier-Aware Execution Rhythm
Follow the active Phase's `Risk:` tier from `tasks/todo.md`:
- **`Low`:** Execute tasks sequentially in one logical batch; verify relevant tests/lint/typecheck; create **1 clean commit per Phase** (check off all Phase tasks in `tasks/todo.md` once verified).
- **`Medium`:** Execute strictly Task-by-Task; verify each task; mark `[x]` in `tasks/todo.md`; create **1 atomic commit per Task** (`Repo GIT_GUIDE.md > dev-git`).
- **`High`:** Execute strictly Task-by-Task; inspect `git diff --stat` and check security/data invariants on every task; verify core + edge/abuse cases; mark `[x]` in `tasks/todo.md`; create **1 atomic commit per Task**.

## 5. Pragmatic Testing Priority
1. **Explicit requirements win:** Always satisfy test commands, unit/integration tests, or coverage rules in SPEC, `tasks/todo.md`, or pinned guides.
2. **Bug fixes:** Add a regression test that fails without the fix and passes with it.
3. **Non-trivial logic (`Medium` / `High`):** For branching, parsing, state/data writes, auth/security, or calculations, add focused tests covering core behavior + key edge/abuse cases (especially boundary values ±1, invalid/unauthorized inputs, partial failure on `High`).
4. **Trivial changes (`Low`):** Existing tests green; no redundant boilerplate tests.

## 6. Anti-Weakening Guard (Zero Cheating — Active in ALL Tiers)
Never do any of the following to get green:
- Add `@ts-ignore`, `@ts-expect-error`, `# type: ignore`, `# noqa`, `eslint-disable`, or equivalent suppressions without an explicit repo rule or user approval.
- Skip, delete, or comment out failing tests (`test.skip`, `xit`, `pytest.mark.skip`) or downgrade error severity (`error` -> `warn`).
- Weaken assertions, silently swallow exceptions, add fake "safe fallbacks" that mask broken verification, or leave unimplemented stubs/placeholders.

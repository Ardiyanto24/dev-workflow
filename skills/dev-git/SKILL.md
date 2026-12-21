---
name: dev-git
description: >-
  Lightweight git discipline skill combining safe branching, local pre-commit
  hygiene, anti-secret/anti-data guards, and atomic Conventional Commits.
  Always defers to repository-level GIT_GUIDE.md or AGENTS.md git rules when
  present. Use whenever creating branches, staging, committing, or verifying
  git state during development.
---

# Dev Git Discipline (`/dev-git`)

Lightweight, repo-aware git rules for autonomous coding agents.

## Precedence Rule (Mandatory)

**Repository Git Guides ALWAYS win:**
`docs/guide/GIT_GUIDE.md` (or any repo `GIT_GUIDE*` / `AGENTS.md` / `CLAUDE.md` git section) **>** `dev-git`.

Before creating branches, committing, or proposing release actions, check whether the repository defines a `GIT_GUIDE.md` or git rules in `AGENTS.md`. Follow the repository's rules strictly; use the defaults below only for anything the repository does not specify.

## Branching & Autonomy Gate

- **Protected branches:** Never commit directly to `main` (or `staging` if present). Create a short-lived working branch from the repository's integration branch (`staging` if it exists, otherwise `main`):
  - `feat/<scope>-<slug>` — new features
  - `fix/<scope>-<slug>` — bug fixes
  - `hotfix/<slug>` — urgent production fixes from `main` (back-merge to `staging` if present)
- **Autonomous local actions (allowed):** `git init`, create/switch local branches, `git status`, `git diff`, `git log`, `git add`, and local atomic `git commit` after verification passes.
- **Explicit user approval required (NEVER autonomous):**
  - `git push` (first push, push to shared branches, or any `--force` / `--force-with-lease`)
  - Creating or modifying remotes (`git remote add/set-url`)
  - Merging PRs or deleting remote branches
  - Creating/pushing release tags or triggering production deploys
  - Destructive production/database commands

## Anti-Secret & Anti-Data-in-Git

Never stage or commit:
- Secrets or credentials: `.env`, `.env.*` (except `.env.example` placeholders), `*.pem`, `*.key`, `*-key.json`, tokens, or hardcoded passwords.
- Raw data dumps or large binaries: `.parquet`, `.duckdb`, `.sqlite`, `.db`, `.dump`, `.zip`, `.tar.gz`, `.xlsx`, or `.csv`/`.tsv` > 1 MB.
- Generated build artifacts (`dist/`, `build/`, `target/`, `node_modules/`, etc.).

Only tiny, non-sensitive synthetic fixtures or reference seeds (< 1 MB, zero PII) may be committed.

## Atomic Commit Discipline

1. **Conventional Commits with scope:**
   `<type>(<scope>): <imperative summary>`
   Valid types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.
   - When intent is not obvious from the diff, add a concise commit body explaining **why** (never use lazy messages like `update`, `fix`, or `misc`).
2. **One logical change per commit (Bottom-Up):**
   - Commit atomically per completed Task (or logical unit). Keep architectural layers separated rather than mixing unrelated domains into one mega-commit.
3. **Separate concerns:**
   - Never mix formatting-only changes or refactoring with feature/behavior changes in the same commit.
4. **Pre-Commit Local Check (before every `git commit`):**
   - Inspect `git diff --staged --stat` and `git diff --staged` to verify only intended task files are staged (no stray or unrelated user edits).
   - Scan staged diff for accidental secrets (`password`, `secret`, `api_key`, `token`, private keys) and banned data/binary extensions.
   - Confirm required lint, typecheck, and test commands pass before committing.

## Failure & Dirty-Tree Discipline

- **Never destroy evidence on failure:** Never run `git reset --hard` to discard work when tests or builds fail. Preserve error output and working state, then hand off to `debug-protocol.md` (bounded root-cause debugging).
- **Dirty working tree:** Never sweep unrelated uncommitted user changes into task commits. Stage explicitly by file path (`git add <paths>`) rather than blind `git add -A` when unrelated edits exist.

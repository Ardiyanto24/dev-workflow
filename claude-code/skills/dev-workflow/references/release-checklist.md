# Step 5: Post-Approval Release & Archive Runbook

Execute this runbook **ONLY AFTER** `dev-reviewer` finishes, Step 4 Handoff has been presented, and the user has **explicitly confirmed** which release actions to run (`git push`, PR, merge, and/or archive).

## 1. Pre-Push Verification
1. Check `git status` — confirm the working tree is clean (no stray untracked or uncommitted edits).
2. Confirm the active branch is a working branch (`feat/...`, `fix/...`, etc.), **never** pushing directly to `main` or `staging` unless explicitly instructed.
3. Re-check repo `GIT_GUIDE.md` / `AGENTS.md` release & branch rules (e.g., target PR branch `staging` vs `main`, commit hygiene, forbidden files).

## 2. Push Branch (If Approved)
- Run `git push -u origin <current-branch>` (never `--force` or `--force-with-lease` unless explicitly approved by the user).

## 3. Pull Request Summary (If Approved)
Draft or create the PR targeting the repository's integration branch (`staging` or `main` per `GIT_GUIDE.md`), following `.github/PULL_REQUEST_TEMPLATE.md` if present, otherwise including:
- **Summary & Impacted Domains:** Concise overview of completed Phases/Tasks and touched directories/modules.
- **Schema / Contract Impact:** `Additive` vs `Breaking` (and consumer impact if applicable).
- **Verification Evidence:** Key lint, typecheck, test, build, and `dev-reviewer` verdict results.
- **ADRs:** Links to ADRs created, promoted (`Proposed` -> `Accepted`), or superseded.
- **Rollback / Backfill Plan:** Concise note if migrations, data pipelines, or stateful changes are involved (or `Standard git revert`).

## 4. Archive Planning Artifacts (If Approved)
1. Derive a clean slug from the feature title and today's date (`YYYY-MM-DD_<kebab-slug>`).
2. Ensure `tasks/archive/` exists.
3. Mark completed items under `## Post-Review Release & Archive` in `tasks/todo.md`.
4. Move:
   - `tasks/plan.md` -> `tasks/archive/YYYY-MM-DD_<kebab-slug>_plan.md`
   - `tasks/todo.md` -> `tasks/archive/YYYY-MM-DD_<kebab-slug>_todo.md`
5. If `tasks/archive/` is tracked in git, commit cleanly (e.g., `chore(tasks): archive <slug> plan and checklist`); if gitignored, leave untracked cleanly.

## 5. Merge & Branch Cleanup (Only If Explicitly Authorized)
- Never merge PRs, push release tags, or delete remote branches unless the user explicitly confirms after CI and required approvals are green.

---
name: ship
description: Merge an issue branch into main and release it. Runs the gate (checks, docs, database, env vars), merges with "Closes #N", pushes, then confirms the deploy. Use when the work on an issue is done, and when the owner says ship, merge, push, deploy or release.
---

# ship

Merging into `main` is a release. Nobody else reviews it, so this gate is the review.
Stop at the first failing step and report it. Never merge past a red check.

## 0. What will ship

```
git fetch origin --prune
git status --short
git log --oneline origin/main..HEAD
```

- **Not on an issue branch** (`claude/issue-<N>-…`): find or open the issue and move the work onto
  its branch first (see `.claude/rules/solo-workflow.md`).
- **Nothing ahead of `origin/main`:** say so and stop.
- **Uncommitted changes:** ask whether they belong in this release.
- **`origin/main` has moved:** `git rebase origin/main` on the branch (it is yours and unmerged),
  or merge `origin/main` into it. Re-run the checks after.

## 1. Checks

- Run the project's **lint, typecheck and tests** (the commands are in CLAUDE.md). All must pass.
  A repo without them says so in CLAUDE.md; then at least build or open what changed.
- **Scan the outgoing diff for secrets**: `.env*` files, API keys, tokens, and connection strings
  that contain passwords.

## 2. Docs

Every outgoing commit carries its own doc updates (see `/sync-docs`). If one didn't, run
`/sync-docs` now and commit the docs on the branch before merging.

## 3. Database

Skip if the project has no database. Otherwise list new migrations:
`git diff --name-status origin/main..HEAD -- <migrations folder>`.

- **Order.** New migrations go to production **before** the merge, unless the project's build
  applies them. CLAUDE.md says which, and gives the command.
- **Additive changes** (new tables, nullable columns, new indexes) can ship anytime.
- **Destructive changes** (drop, rename, `NOT NULL` without a default, type change):
  - need the owner's explicit OK;
  - ship only after the code that stopped using the old shape is live.
- **Statements that can fail on real data** (unique indexes, `NOT NULL`, backfills): check
  production first with a read-only query.
- **Changed seeds or reference data:** run the seed against production too.
- Applying to production is a write. Show the command and what it does, then run it when the owner
  says go, or hand them the line.

## 4. Env vars and services

- **New env vars.** Diff the code for new ones (`process.env`, the env schema, `.env.example`,
  `Sys.getenv`, `os.environ`). Each must exist where production runs before the merge: Vercel
  **Production** (and **Preview** if previews use it), the Lambda's configuration, or the device.
  - On Vercel, check with `vercel env ls` or the Vercel MCP. Sensitive vars read back as `""`, so an
    empty value doesn't mean unset. Otherwise list them for the owner to confirm.
- **New cron, webhook or third-party service:** its secret and production keys are in place.

## 5. Merge and push

```
git checkout main
git pull --ff-only origin main
git merge --no-ff <branch> -m "Merge #<N>: <issue title>" -m "Closes #<N>"
git push origin main
```

If the push to `main` is refused (some cloud sessions may only push their own branch): push the
branch, open a PR with `gh api repos/{owner}/{repo}/pulls -f head=<branch> -f base=main -f title=… -f body="Closes #<N>"`,
then merge it with `gh api -X PUT repos/{owner}/{repo}/pulls/<n>/merge -f merge_method=merge`.

## 6. Confirm the deploy

How the project deploys is in CLAUDE.md.

- **Vercel or GitHub Pages:** the deployment reports on the merge commit:
  `gh api repos/{owner}/{repo}/commits/<sha>/status --jq '{state: .state, url: .statuses[0].target_url}'`
  (Pages: `gh api repos/{owner}/{repo}/pages/builds/latest --jq .status`). The Vercel MCP or
  `vercel ls` also work. Poll every 30–60 s for up to about 10 minutes, in the background.
- **Deployed by hand** (AWS Lambda, a desktop app, a package release): the merge does not deploy.
  Say so, and give the owner the deploy step from CLAUDE.md, or run it when they say go.
- **On success:** smoke-check production. The home page and one page the change touches should
  load (HTTP 200, no error page).
- **On failure:**
  1. Get the build logs (Vercel MCP or CLI, the `target_url`, or the Actions run).
  2. Report the cause and propose a fix.
  3. If production itself is broken, offer `git revert -m 1 <merge sha>` and a push first. Fix
     forward after.

## 7. Report

- the issue and what shipped (commits);
- migrations and env vars handled;
- the deployment URL and its status, or the manual deploy step still owed;
- what was verified, and what wasn't;
- docs changed.

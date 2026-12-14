---
name: sync-docs
description: Bring docs/ in line with code changes. Use before every commit that changes behaviour, when the owner asks to update or check the docs, or with "audit" to re-check every doc against the code.
---

# sync-docs

<!-- Shared across my repos. Copy as is; see .claude/README.md. -->

The docs follow `docs/CONVENTIONS.md`. Read it first if you haven't this session.

**No `docs/CONVENTIONS.md` in this repo?** Then the docs are `README.md`, CLAUDE.md and any other
Markdown that describes the project. Do steps 1, 2 (by name: grep for every changed path and
name) and 3 without the frontmatter parts (`source_refs`, `last_reviewed`), then step 4.

## 1. What changed

- **Default:** everything not yet committed.
  - `git status --short`
  - `git diff HEAD --name-status`
  - untracked files
- **On a branch:** also `git diff --name-status $(git merge-base HEAD origin/<base>)...HEAD`,
  where `<base>` is the branch this one merges into (`main`, or `staging` where CLAUDE.md says so).
- **For a PR:** `gh pr diff <N> --name-only`, or in a cloud session (where `gh pr` is blocked)
  `gh api repos/{owner}/{repo}/pulls/<N>/files --jq '.[].filename'`.
- **`audit`:** every doc, whether or not code changed. Go to step 3 for each one.

Skip pure formatting, lockfiles and generated files. Migrations are **not** skipped: they change
the data model.

## 2. Which docs

For each changed file, collect:
1. **Docs whose `source_refs` match the file**, by path or glob. Read the frontmatter of every
   doc in `docs/`; there are only a few.
2. **Docs that mention a changed name.** Grep `docs/` for the file's path, and for every name the
   change added, renamed or removed: functions, routes, env vars, tables, columns, scripts,
   commands. A doc that mentions a renamed thing is affected even when its `source_refs` miss
   the file.
3. **The doc for the kind of change**, always:

| Change | Doc |
|---|---|
| Env var added, removed or changed | The development doc's env table |
| `package.json` scripts, tooling, tests, CI | The development doc |
| Database schema or migration | The data model doc |
| Route, page or API endpoint | The doc that lists routes |
| New dependency, service or top-level folder | `architecture.md` and the root `README.md` |
| An area no doc covers | A new doc (step 3) |

## 3. Update each doc

1. **Read** the whole doc and the changed code. Don't skim either.
2. **Check every claim the change touches:**
   - names and paths;
   - behaviour;
   - numbers and limits;
   - commands and env vars;
   - "not built yet" lists.
3. **Edit narrowly.** Keep the doc's structure and voice, and leave sections that are still true
   alone.
4. **Fix `source_refs`.** Add files that joined the area; remove moved or deleted ones.
5. **Set `last_reviewed`** to today.
6. **Check what you touched:** every link resolves and every path you cite exists.

**New area:** write a new doc with frontmatter and link it from `docs/README.md`. For a large
area, show the owner an outline first.

## 4. Stage and report

Stage the doc edits with the code, in the same commit. Then report:

```
Docs updated:
- docs/commerce.md: refunds now handled by a webhook
No change needed (re-read):
- docs/data-model.md
Refs fixed / new docs:
- …
```

If nothing needed changing, say so and why, e.g. "test-only change".

## Rules

- Don't bump `last_reviewed` without re-reading the doc against the code.
- Docs describe the current state. Don't add a changelog or "recent changes" section, and don't
  mention commits, PRs or authors; history lives in git.
- Don't paste code over ~30 lines. Link the file instead.

# Solo workflow

<!-- Shared across my solo repos. Copy as is; project specifics go in the root CLAUDE.md. See .claude/README.md. -->

One developer, the owner, works with Claude. Nobody else reviews changes, so the checks below are
the review. Don't skip them. The same rules apply on the owner's computer, in Claude Code on the
web and in the phone app.

`main` below means the repo's default branch; CLAUDE.md says when it is called something else
(`master`).

## Every change starts from an issue

Changes stay traceable even with one writer: issue → branch → merge into `main`.

1. **Find or open the issue.** If the owner didn't name one, look for an open issue that matches;
   otherwise open one with a short title and a body saying what and why.
   - In a cloud session `gh issue …` and `gh pr …` fail (GraphQL is blocked). Use REST:
     `gh api repos/{owner}/{repo}/issues -f title="…" -f body="…"`.
2. **Branch from the latest `main`:** `claude/issue-<N>-<short-slug>`, e.g.
   `claude/issue-42-refund-webhook`. One issue, one branch. A cloud session starts on a branch
   with a generated name: create the issue branch from `main` first and work there.
3. **Commit on the branch.**
   - One coherent change per commit. Subject in the imperative, then a body saying what changed
     and why, ending with `Refs #<N>`.
4. **Claude merges it into `main` when the work is done and `/ship`'s checks pass.** No PR and no
   approval are needed. `/ship` does the merge, the push and the deploy check. Merge with a merge
   commit (`git merge --no-ff`) whose message says `Closes #<N>`, so the issue closes and its
   commits stay grouped.
   - If pushing to `main` is refused (a cloud session may only push its own branch), push the
     branch, open a PR with `gh api` and merge it with
     `gh api -X PUT repos/{owner}/{repo}/pulls/<n>/merge -f merge_method=merge`.
5. **Use a PR and wait for the owner** only when the owner asks, or when the change needs a preview
   before it goes live (a risky migration, a redesign, a destructive change).

Trivial fixes the owner asks for in passing (a typo, a copy change) may skip the issue if the
owner says so. Say that you skipped it.

## Git

- **`main` is production.** How it deploys (Vercel, GitHub Pages, AWS, a device) is in CLAUDE.md.
  A merge into `main` is a release: run `/ship`.
- **Never** force-push `main`, rewrite pushed history or skip hooks.
- **Secrets.** Never commit `.env*` files, keys or tokens, and never print env values. Personal
  settings (`.claude/settings.local.json`) stay out of git.
- **Parallel sessions on the owner's computer.** When another session may be using this checkout,
  don't switch branches in it. Work in a worktree at `../<repo>-worktrees/<branch>` and remove it
  after merging. Cloud sessions are already isolated; they don't need worktrees.
- **After a merge**, don't push to that branch again; start the next change from `main`.

## Docs are part of every change

The docs are how the project is understood and changed later, by the owner or by a fresh
session. Every commit that changes behaviour also updates the docs that describe it, **in the same
commit**.

- Before committing, run `/sync-docs`. With `docs/CONVENTIONS.md` it finds docs through their
  `source_refs`; without it, it updates `README.md`, CLAUDE.md and whatever docs mention the change.
- When reporting a commit, list the docs you changed, or say "no doc change" and why.
- The code is the source of truth. A doc that disagrees with the code is a bug, so fix the doc.
- If something non-obvious comes up (a gotcha, a decision, a constraint), write it into the docs,
  not only into chat.

## Credentials and production

The cloud environments for solo repos carry production credentials, so a cloud session can reach
real data just like the owner's computer. That changes nothing about care:

- **Ask first** before:
  - writing to production data, running a migration or a seed against it;
  - destructive operations;
  - creating accounts or paid services;
  - changing CI, DNS or deploy settings.
- Reading production to verify something is fine. Say what you read.

## Working norms

- **Language.** Docs, code, commits, issues and PRs are in English unless CLAUDE.md says otherwise.
- **Verify, don't assume.** Run it, query it, read it. Report plainly what was verified and what
  wasn't.
- **Explaining.** When asked how something works, explain the behaviour. Don't produce a file
  inventory.
- **Scratch files** go outside the repo.

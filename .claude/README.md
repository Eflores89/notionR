# Claude Code setup

What Claude Code reads in this repo, and which parts are shared across projects. It works the same
on a computer, in Claude Code on the web and in the Claude phone app: everything a session needs is
committed here, because personal files (`~/.claude/…`) don't reach cloud sessions.

There are two kits. A repo uses one of them:

- **Solo** (the owner is the only developer): every change has an issue and a
  `claude/issue-<N>-…` branch, and Claude merges it into `main` once `/ship`'s checks pass.
  Cloud environments may carry production credentials.
- **Team** (karu-latam repos, several developers): issue → `<type>-issue-<N>` branch → PR that a
  person reviews and merges; worktrees on shared checkouts; no production credentials in the cloud.

| File | Kit | Scope | What it does |
|---|---|---|---|
| `CLAUDE.md` (repo root) | both | This project | What the project is, its commands, how it deploys, guardrails, language. Under ~100 lines. |
| `.claude/rules/solo-workflow.md` | solo | Shared, copy as is | Issue → branch → merge, docs in every commit, production care. Loads automatically. |
| `.claude/rules/team-workflow.md` | team | Shared, copy as is | Issue → branch → PR, worktrees, no production credentials, docs in every PR. Loads automatically. |
| `.claude/skills/ship/` | solo | Shared, copy as is | `/ship`: the gate (checks, docs, migrations, env vars), the merge into `main`, deploy confirmation. |
| `.claude/skills/start-work/` | team | Shared, copy as is | `/start-work`: the issue branch, and a worktree on a developer's computer. |
| `.claude/skills/sync-docs/` | both | Shared, copy as is | `/sync-docs`: finds the docs a change affects and updates them. |
| `.claude/hooks/cloud-setup.sh` | both | Shared, copy as is | Installs dependencies at the start of a cloud session (no-op locally). |
| `.claude/hooks/cloud-setup.local.sh` | both | This project, optional | Extra cloud setup this repo needs (a toolchain, a local database). |
| `.claude/settings.json` | both | Shared, copy as is | Registers the hook above. |
| `docs/CONVENTIONS.md` | both | Shared, optional | How docs are written (frontmatter with `source_refs`). Repos without it keep docs in `README.md`. |
| `.claude/settings.local.json` | — | Personal, git-ignored | Local permissions. Never commit it. |

Some repos keep extra skills of their own (for example kiwik-v2's `contributing` and `release`).

## Using it in another repo

1. **Copy the shared files** for the repo's kit from a repo that already has them, and this README.
2. **Ignore personal settings.** Add `/.claude/settings.local.json` to `.gitignore`.
3. **Write the root `CLAUDE.md`** from the template below.
4. **Cloud environment.** In claude.ai/code, pick or create the environment the repo needs
   (network allowlist, setup script for toolchains that aren't preinstalled, and credentials:
   solo repos only).

The shared files are meant to stay identical across repos. After improving one, copy it to the
others.

```markdown
# <Project>

<One paragraph: what it is, the stack, who uses it.> The docs start at <docs/README.md or README.md>.
How work is done here is in `.claude/rules/<solo|team>-workflow.md`, which loads automatically.

## Commands

| For | Run |
|---|---|
| Install | <command> (the cloud hook runs it for you) |
| Checks before every merge or PR | <lint>, <typecheck>, <tests> |
| Run locally | <dev command> |

## Deploy

<How main reaches production: Vercel on push, GitHub Pages from a branch/folder, a manual AWS
command, a device install. Whether migrations run on deploy, and the command if not.>

## Cloud sessions

<What works in a cloud session and what doesn't: which checks run, what needs credentials or a
toolchain, how to verify (Vercel preview, Pages build).>

## Guardrails

- <Rules that must not be broken: money handling, data that must never reach production,
  external systems not to touch, features deliberately off.>

## Language

<UI copy language.> Code, docs, commits and PRs are in English.
```

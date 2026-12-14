#!/usr/bin/env bash
# Shared across my repos. Copy as is; see .claude/README.md.
#
# Runs at the start of every Claude Code session (SessionStart hook in .claude/settings.json).
# It only does something in a cloud session (Claude Code on the web or the phone app), where
# CLAUDE_CODE_REMOTE=true: it installs the project's dependencies so lint, typecheck and tests
# can run. Locally it exits at once.
#
# A repo that needs more (another toolchain, a local database) adds
# .claude/hooks/cloud-setup.local.sh, which runs after the steps below.
# It never fails the session: every step is best effort.

[ "$CLAUDE_CODE_REMOTE" = "true" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$root" || exit 0

log() { echo "[cloud-setup] $*"; }

# Node: every package-lock.json in the repo root or one or two levels down, except
# node_modules and Lambda bundles (those install when they are deployed).
find . -maxdepth 3 -name package-lock.json \
  -not -path '*/node_modules/*' -not -path './lambda/*' -not -path '*/lambda/*' 2>/dev/null |
  while read -r lock; do
    dir=$(dirname "$lock")
    if [ -d "$dir/node_modules" ]; then
      log "node_modules already in $dir, skipping"
    else
      log "npm ci in $dir"
      (cd "$dir" && npm ci --no-audit --no-fund --loglevel=error) || log "npm ci failed in $dir"
    fi
  done

# Python: requirements files in the repo root.
for req in requirements.txt requirements-dev.txt; do
  if [ -f "$req" ]; then
    log "pip install -r $req"
    pip install -q -r "$req" || log "pip install failed for $req"
  fi
done

# Repo-specific extra steps.
if [ -f .claude/hooks/cloud-setup.local.sh ]; then
  log "running cloud-setup.local.sh"
  bash .claude/hooks/cloud-setup.local.sh || log "cloud-setup.local.sh failed"
fi

exit 0

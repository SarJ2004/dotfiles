#!/usr/bin/env bash
# Linux counterpart of sync.ps1: commit, pull --rebase, push.
# Configs are symlinked into this repo, so their edits are already here.
#   ./sync.sh                 default message: "sync: <host> <date>"
#   ./sync.sh "tweak keymaps"
set -euo pipefail
cd "$(dirname "$0")"
msg="${1:-sync: $(hostname) $(date '+%Y-%m-%d %H:%M')}"

git add -A
if [ -n "$(git status --porcelain)" ]; then git commit -q -m "$msg"; echo "committed: $msg"; fi
if [ -n "$(git remote)" ]; then
  git pull --rebase -q
  git push -q
  echo "pushed."
else
  echo "no remote configured; committed locally only."
fi

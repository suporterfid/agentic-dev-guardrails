#!/usr/bin/env bash
# Append a short session entry to brain/sessions/YYYY-MM-DD.md (3-5 lines total).
# Usage: scripts/gr/log-session.sh "<what changed>" "<state + next step>" ["<extra line>"]
set -euo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1
[ $# -ge 2 ] || { echo "usage: log-session.sh \"<what changed>\" \"<state + next step>\""; exit 2; }
[ $# -le 4 ] || { echo "max 4 lines per session"; exit 2; }

for line in "$@"; do
  case "$line" in *$'\n'*|*$'\r'*) echo "each argument must be one line"; exit 2 ;; esac
done
mkdir -p brain/sessions
f="brain/sessions/$(date +%Y-%m-%d).md"
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo n/a)"
{
  echo "## $(date +%H:%M) · $branch"
  for line in "$@"; do echo "- $line"; done
  echo
} >> "$f"
echo "$f"

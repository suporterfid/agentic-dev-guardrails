#!/usr/bin/env bash
# Find brain entries by keyword. Prints only "path | status | summary" (cheap for agents to read).
# Searches file path + frontmatter (id, type, tags, related, summary). Keywords are OR-ed, case-insensitive.
# Usage: scripts/gr/brain-find.sh <keyword> [keyword...]
# Env:   GR_FIND_BODY=1 also searches entry bodies; GR_FIND_LIMIT=N (default 20)
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1
[ $# -ge 1 ] || { echo "usage: brain-find.sh <keyword> [keyword...]"; exit 2; }
[ -d brain ] || { echo "brain/ missing"; exit 1; }

pat="$(IFS='|'; echo "$*")"

find brain -name '*.md' -type f -not -path '*/_templates/*' | sort | while IFS= read -r f; do
  meta="$(awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {exit} fm' "$f")"
  if [ "${GR_FIND_BODY:-0}" = 1 ]; then hay="$(cat "$f")"; else hay="$meta"; fi
  if grep -qiE -- "$pat" <<< "$f"$'\n'"$hay"; then
    s="$(printf '%s\n' "$meta" | sed -n 's/^summary:[[:space:]]*//p' | head -n 1)"
    st="$(printf '%s\n' "$meta" | sed -n 's/^status:[[:space:]]*//p' | head -n 1)"
    echo "$f | ${st:-?} | ${s:-no summary}"
  fi
done | head -n "${GR_FIND_LIMIT:-20}"

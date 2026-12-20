#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# AGENTS.md task flow says to use a branch and names the review once (audit item 11).
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
flow="$(sed -n '/^## Task flow/,/^## /p' AGENTS.md)"
check "task flow requires a branch" 'grep -qi "branch, never on main" <<< "$flow"'
check "gr-review named once in task flow" '[ "$(grep -o "gr-review" <<< "$flow" | wc -l)" -eq 1 ]'
check "managed block markers intact" 'grep -q "<!-- gr:begin" AGENTS.md && grep -q "<!-- gr:end -->" AGENTS.md'
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

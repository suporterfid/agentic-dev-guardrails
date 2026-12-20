#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# brain-lint validates values; new-entry/log-session reject multi-line input (audit items 12, 13).
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
entry() { # entry <file> <id> <type> <status> <date> <summary> [extra body lines]
  printf -- '---\nid: %s\ntype: %s\nstatus: %s\ndate: %s\nsummary: %s\n---\n' "$2" "$3" "$4" "$5" "$6" > "$1"
  [ -z "${7:-}" ] || seq "$7" >> "$1"
}
lint_fails_with() { out="$(scripts/gr/brain-lint.sh)"; [ $? = 1 ] && grep -q -- "$1" <<< "$out"; }

cd "$W" && git init -q p && cd p || exit 1
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null 2>&1
L=brain/lessons
check "sync seeds INDEX with today's date" 'grep -qx "date: $(date +%Y-%m-%d)" brain/INDEX.md'
entry $L/a.md lesson-a lesson active 2026-12-20 ok
check "valid entry passes" 'scripts/gr/brain-lint.sh >/dev/null'
entry $L/b.md lesson-b lesson whatever 2026-12-20 ok
check "bad status fails" 'lint_fails_with "status"'; rm $L/b.md
entry $L/b.md lesson-b lesson active notadate ok
check "bad date fails" 'lint_fails_with "YYYY-MM-DD"'; rm $L/b.md
entry $L/b.md lesson-b lesson active 2026-12-20 "$(printf 'x%.0s' $(seq 121))"
check "summary over 120 fails" 'lint_fails_with "120"'; rm $L/b.md
entry $L/b.md lesson-a lesson active 2026-12-20 ok
check "duplicate id fails" 'lint_fails_with "duplicate id"'; rm $L/b.md
entry $L/b.md lesson-b memo active 2026-12-20 ok
check "unknown type fails" 'lint_fails_with "unknown type"'; rm $L/b.md
entry $L/b.md bug-b bug active 2026-12-20 ok
check "type in wrong folder fails" 'lint_fails_with "belongs in"'; rm $L/b.md
printf -- '---\nid: lesson-c\ntype: lesson\ndate: 2026-12-20\nsummary: s\n---\nstatus: active\n' > $L/c.md
check "key only in body fails" 'lint_fails_with "exactly one .status:"'; rm $L/c.md
entry $L/b.md lesson-b lesson active 2026-12-20 ok 45
out="$(scripts/gr/brain-lint.sh)"; rc=$?
check "41-60 lines warns" '[ $rc = 0 ] && grep -q "WARN" <<< "$out"'; rm $L/b.md

sed -i "s/^date: .*/date: YYYY-MM-DD/" brain/INDEX.md
out="$(scripts/gr/brain-lint.sh)"; rc=$?
check "placeholder INDEX date only warns (older installs)" '[ $rc = 0 ] && grep -q "fill in the date" <<< "$out"'
scripts/gr/new-entry.sh lesson inj $'ok\nstatus: hacked' >/dev/null 2>&1; rc=$?
check "new-entry rejects multi-line summary" '[ $rc = 2 ] && [ -z "$(ls $L | grep inj)" ]'
scripts/gr/log-session.sh $'a\n---' "b" >/dev/null 2>&1; rc=$?
check "log-session rejects multi-line input" '[ $rc = 2 ]'
check "new-entry output passes lint" 'scripts/gr/new-entry.sh lesson fine "one line" >/dev/null && scripts/gr/brain-lint.sh >/dev/null'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# check.sh reports a partial pass when no project step ran (audit item 4).
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

cd "$W" && git init -q p && cd p || exit 1
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null 2>&1
out="$(scripts/gr/check.sh --quick)"; rc=$?
check "no project step -> PASS (partial), exit 0" '[ $rc = 0 ] && grep -q "RESULT: PASS (partial)" <<< "$out"'
GR_STRICT=1 scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_STRICT=1 makes partial fail" '[ $rc = 1 ]'
echo 'run npm-audit true' > .gr/checks.sh
GR_STRICT=1 scripts/gr/check.sh --quick >/dev/null; rc=$?
check "dependency audit alone is still partial" '[ $rc = 1 ]'
echo 'run unit true' > .gr/checks.sh
out="$(scripts/gr/check.sh --quick)"; rc=$?
check "project step ran -> full PASS" '[ $rc = 0 ] && grep -qx "RESULT: PASS" <<< "$out"'
echo 'run unit false' > .gr/checks.sh
scripts/gr/check.sh --quick >/dev/null; rc=$?
check "failing project step -> FAIL" '[ $rc = 1 ]'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

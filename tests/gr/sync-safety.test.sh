#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# sync.sh safety: dry-run (incl. missing target, audit 2 P2-b), clean-tree check, argument validation, license files (audit item 8, 15).
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
S="$REPO/scripts/gr/sync.sh"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

cd "$W" && git init -q p && cd p || exit 1
echo hello > README.md && git add . && git commit -qm init
out="$("$S" --dry-run "$REPO" .)"; rc=$?
check "dry-run exits 0 and says so" '[ $rc = 0 ] && grep -q "dry-run: no files changed" <<< "$out"'
check "dry-run lists managed files" 'grep -q "would create *scripts/gr" <<< "$out"'
check "dry-run writes nothing" '[ -z "$(git status --porcelain)" ]'
out="$("$S" --dry-run "$REPO" "$W/missing/deep")"; rc=$?
check "dry-run with missing target creates no folder" '[ $rc = 0 ] && [ ! -e "$W/missing" ] && grep -q "would be created" <<< "$out"'
check "dry-run with missing target lists files to create" 'grep -q "would create *scripts/gr" <<< "$out"'
(cd "$W" && "$S" --dry-run "$REPO" relmissing >/dev/null); rc=$?
check "dry-run with missing relative target creates no folder" '[ $rc = 0 ] && [ ! -e "$W/relmissing" ]'
echo x > "$W/afile"
"$S" --dry-run "$REPO" "$W/afile" >/dev/null 2>&1; rc=$?
check "target that is a file is refused (dry-run too)" '[ $rc = 1 ]'

mkdir -p other && echo x > other/f
mkdir -p sub && "$S" "$REPO" sub >/dev/null 2>&1; rc=$?
check "subdir target ignores changes elsewhere in the repo" '[ $rc = 0 ] && [ -d sub/scripts/gr ]'
rm -rf other sub
echo change >> README.md
"$S" "$REPO" . >/dev/null 2>&1; rc=$?
check "refuses dirty tree" '[ $rc = 1 ] && [ ! -d scripts/gr ]'
GR_ALLOW_DIRTY=1 "$S" "$REPO" . >/dev/null 2>&1; rc=$?
check "GR_ALLOW_DIRTY=1 overrides" '[ $rc = 0 ] && [ -d scripts/gr ]'
check "LICENSE and NOTICE installed" '[ -f .gr/LICENSE ] && [ -f .gr/NOTICE ] && [ -f .gr/THIRD_PARTY_NOTICES.md ]'
check "license files in drift baseline" 'grep -q "\.gr/NOTICE" .gr/manifest.sha256'

"$S" "--upload-pack=touch $W/pwned" . >/dev/null 2>&1; rc=$?
check "rejects source starting with -" '[ $rc = 2 ] && [ ! -e "$W/pwned" ]'
"$S" "$REPO" "--foo" >/dev/null 2>&1; rc=$?
check "rejects target starting with -" '[ $rc = 2 ]'
"$S" "ftp://example.invalid/x.git" "$W/q" >/dev/null 2>&1; rc=$?
check "rejects non-git URL scheme" '[ $rc = 2 ]'
"$S" "https://example.invalid/x.git#--upload-pack=x" "$W/q" >/dev/null 2>&1; rc=$?
check "rejects ref starting with -" '[ $rc = 2 ]'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

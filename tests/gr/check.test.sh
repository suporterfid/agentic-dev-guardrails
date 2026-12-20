#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# check.sh reports a partial pass when no project step ran (audit item 4),
# names skipped steps, separates N/A, and enforces GR_REQUIRE (audit 2, P2-c).
set -uo pipefail
unset GR_REQUIRE GR_STRICT CI # policy from the caller must not change these results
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
check "no project step -> PASS (partial), exit 0" '[ $rc = 0 ] && grep -q "RESULT: PASS (partial" <<< "$out"'
out="$(GR_STRICT=1 scripts/gr/check.sh --quick)"; rc=$?
check "GR_STRICT=1 makes partial fail, text and exit code agree" '[ $rc = 1 ] && grep -qx "RESULT: FAIL" <<< "$out" && ! grep -q "RESULT: PASS" <<< "$out"'
check "GR_STRICT=1 failure says why" 'grep -q "^FAIL  project-checks .*no project test or lint step ran" <<< "$out"'
check "team mode prints no review note" '! grep -q "^NOTE  review mode" <<< "$out"'
sed 's/^- Review mode: team/- Review mode: solo/' AGENTS.md > a.tmp && cat a.tmp > AGENTS.md && rm a.tmp
out="$(bash scripts/gr/check.sh --quick)"
check "solo mode prints a reminder" 'grep -q "^NOTE  review mode is solo: no independent review" <<< "$out" && grep -q "^RESULT: PASS" <<< "$out"'
echo 'run npm-audit true' > .gr/checks.sh
GR_STRICT=1 scripts/gr/check.sh --quick >/dev/null; rc=$?
check "dependency audit alone is still partial" '[ $rc = 1 ]'
echo 'run unit true' > .gr/checks.sh
out="$(GR_STRICT=1 scripts/gr/check.sh --quick)"; rc=$?
check "GR_STRICT=1 passes when a project step ran" '[ $rc = 0 ] && grep -q "^RESULT: PASS" <<< "$out"'
chmod -x scripts/gr/brain-lint.sh
check "works when Git lost the executable bit (Windows installs)" 'bash scripts/gr/check.sh --quick >/dev/null'
chmod +x scripts/gr/brain-lint.sh
# Fake gitleaks so the secrets step runs whatever is installed on this machine.
mkdir -p "$W/bin" && printf '#!/bin/sh\nexit 0\n' > "$W/bin/gitleaks" && chmod +x "$W/bin/gitleaks"
out="$(PATH="$W/bin:$PATH" scripts/gr/check.sh --quick)"; rc=$?
check "project step ran, nothing skipped -> full PASS" '[ $rc = 0 ] && grep -qx "RESULT: PASS" <<< "$out"'
check "not-configured step shows N/A, not SKIP" 'grep -q "^N/A   ds-lint" <<< "$out"'
echo 'run unit true; skip fakelint "not installed"' > .gr/checks.sh
out="$(PATH="$W/bin:$PATH" scripts/gr/check.sh --quick)"; rc=$?
check "skipped step is named in RESULT" '[ $rc = 0 ] && grep -qx "RESULT: PASS (1 skipped: fakelint)" <<< "$out"'
PATH="$W/bin:$PATH" GR_REQUIRE="fakelint" scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_REQUIRE fails when a required step was skipped" '[ $rc = 1 ]'
PATH="$W/bin:$PATH" GR_REQUIRE="ds-lint" scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_REQUIRE fails when a required step is N/A" '[ $rc = 1 ]'
PATH="$W/bin:$PATH" GR_REQUIRE="unit secrets" scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_REQUIRE passes when required steps ran" '[ $rc = 0 ]'
PATH="$W/bin:$PATH" GR_REQUIRE="nosuchstep" scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_REQUIRE fails for a step that never registered (typo)" '[ $rc = 1 ]'
PATH="$W/bin:$PATH" GR_REQUIRE="trivy" scripts/gr/check.sh --quick >/dev/null; rc=$?
check "GR_REQUIRE fails for a step left out by --quick" '[ $rc = 1 ]'
out="$(PATH="$W/bin:$PATH" GR_REQUIRE="fakelint ds-lint" scripts/gr/check.sh --quick)"
check "one FAIL line per missing required step" '[ "$(grep -c "required by GR_REQUIRE" <<< "$out")" = 2 ]'
rm -f .gr/checks.sh && echo '{}' > package.json
printf '#!/bin/sh\nexit 1\n' > "$W/bin/node" && chmod +x "$W/bin/node"
out="$(PATH="$W/bin:$PATH" scripts/gr/check.sh --quick)"
check "npm without lint/test scripts shows N/A" 'grep -q "^N/A   npm-lint" <<< "$out" && grep -q "^N/A   npm-test" <<< "$out"'
rm -f package.json
echo 'run unit false' > .gr/checks.sh
scripts/gr/check.sh --quick >/dev/null; rc=$?
check "failing project step -> FAIL" '[ $rc = 1 ]'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# CI workflow pins third-party code and does not persist credentials (audit item 7).
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
WF=.github/workflows/guardrails.yml
check "every action pinned by 40-char SHA" '! grep -E "uses:" "$WF" | grep -vqE "@[0-9a-f]{40}( |$)"'
check "checkout does not persist credentials" 'grep -q "persist-credentials: false" "$WF"'
check "trivy image pinned by digest" 'grep -qE "aquasec/trivy:[0-9.]+@sha256:[0-9a-f]{64}" "$WF"'
check "source mounted read-only" 'grep -q "/src:ro" "$WF"'
check "job has a timeout" 'grep -q "timeout-minutes:" "$WF"'
check "CI calls scripts through bash (Windows commits drop the executable bit)" '! grep -qE "run: scripts/gr/" "$WF" && grep -q "run: bash scripts/gr/check.sh" "$WF"'
check "CI warns when no application checks are configured" 'grep -q "::warning::No .gr/checks.sh" "$WF"'
check "no pull_request_target" '! grep -q "pull_request_target" "$WF"'
check "GR_REQUIRE comes from a repo variable via env" 'grep -q "GR_REQUIRE: \${{ vars.GR_REQUIRE }}" "$WF"'
check "GR_REQUIRE without .gr/checks.sh fails the job" 'grep -q "vars.GR_REQUIRE != .* hashFiles(.\.gr/checks\.sh.) == " "$WF"'
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

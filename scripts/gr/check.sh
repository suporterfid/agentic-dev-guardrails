#!/usr/bin/env bash
# Run project checks with compact output (one line per step).
# Full logs go to .gr/logs/<step>.log; on failure only the last 15 lines are printed.
# Usage: scripts/gr/check.sh [--quick]   (--quick skips slow audits)
# RESULT is "PASS (partial)" when no project step (tests/lint) ran; GR_STRICT=1 makes that a failure.
# Project-specific steps: create .gr/checks.sh (see .gr/checks.example.sh); it replaces stack auto-detection.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

LOG=.gr/logs
mkdir -p "$LOG"
QUICK=0
[ "${1:-}" = "--quick" ] && QUICK=1
FAIL=0
RAN=0
SUMMARY=()

run() { # run <name> <command...>
  local name="$1"; shift
  case "$name" in *audit*) ;; *) RAN=$((RAN + 1)) ;; esac # dependency audits are not tests/lint
  if "$@" >"$LOG/$name.log" 2>&1; then
    SUMMARY+=("PASS  $name")
  else
    SUMMARY+=("FAIL  $name  -> $LOG/$name.log")
    FAIL=1
    echo "--- $name (last 15 lines) ---"
    tail -n 15 "$LOG/$name.log"
  fi
  return 0
}
skip() { SUMMARY+=("SKIP  $1  ($2)"); }
has() { command -v "$1" >/dev/null 2>&1; }
npm_has_script() { node -e "const s=require('./package.json').scripts||{};process.exit(s['$1']?0:1)" 2>/dev/null; }

if [ -f .gr/checks.sh ]; then
  # shellcheck source=/dev/null
  source .gr/checks.sh
else
  if [ -f package.json ] && has node; then
    if npm_has_script lint; then run npm-lint npm run -s lint; else skip npm-lint "no lint script"; fi
    if npm_has_script typecheck; then run npm-typecheck npm run -s typecheck; fi
    if npm_has_script test; then run npm-test npm test --silent; else skip npm-test "no test script"; fi
    if [ "$QUICK" = 0 ]; then run npm-audit npm audit --audit-level=high --omit=dev; fi
  fi
  if [ -f pyproject.toml ] || [ -f requirements.txt ]; then
    if has ruff; then run ruff ruff check -q .; else skip ruff "not installed"; fi
    if has pytest; then run pytest pytest -q; else skip pytest "not installed"; fi
    if [ "$QUICK" = 0 ]; then
      if has pip-audit; then run pip-audit pip-audit; else skip pip-audit "not installed"; fi
    fi
  fi
  if [ -f composer.json ]; then
    if [ -x vendor/bin/phpunit ]; then run phpunit vendor/bin/phpunit --no-progress; else skip phpunit "not installed"; fi
    if [ "$QUICK" = 0 ]; then
      if has composer; then run composer-audit composer audit --no-interaction; else skip composer-audit "composer missing"; fi
    fi
  fi
fi

PROJECT_RAN=$RAN

# Always-on steps
if has gitleaks; then run secrets gitleaks detect --no-banner --redact; else skip secrets "gitleaks not installed"; fi
if [ "$QUICK" = 0 ]; then
  if has trivy; then run trivy trivy fs -q --severity HIGH,CRITICAL --exit-code 1 .; else skip trivy "trivy not installed"; fi
fi
if [ -f .gr/ds.conf ]; then run ds-lint scripts/gr/ds-lint.sh; else skip ds-lint "no .gr/ds.conf"; fi
run brain-lint scripts/gr/brain-lint.sh

printf '%s\n' "${SUMMARY[@]}"
if [ "$FAIL" = 1 ]; then echo "RESULT: FAIL"; exit 1; fi
if [ "$PROJECT_RAN" = 0 ]; then
  echo "RESULT: PASS (partial) - no project test or lint step ran; define them in .gr/checks.sh"
  [ "${GR_STRICT:-0}" = 1 ] && exit 1
  exit 0
fi
echo "RESULT: PASS"
exit 0

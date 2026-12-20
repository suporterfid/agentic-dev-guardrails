#!/usr/bin/env bash
# Run every tests/gr/*.test.sh (plain bash, no dependencies). Prints one line per test file.
# Usage: tests/gr/run.sh [file...]
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
# Tests must not inherit check policy from the caller (CI sets these).
unset GR_REQUIRE GR_STRICT CI
FAIL=0
files=("$@"); [ ${#files[@]} -gt 0 ] || files=(tests/gr/*.test.sh)
for t in "${files[@]}"; do
  if out="$(bash "$t" 2>&1)"; then echo "PASS  $t"; else echo "FAIL  $t"; printf '%s\n' "$out" | grep -E '^FAIL' || printf '%s\n' "$out" | tail -n 15; FAIL=1; fi
done
exit "$FAIL"

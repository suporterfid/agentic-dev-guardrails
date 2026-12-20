#!/usr/bin/env bash
# Detect local edits to managed guardrail files (drift). sync.sh writes .gr/manifest.sha256 on install/update.
# Fix drift by moving project rules below gr:end in AGENTS.md, or by changing the central repo and re-syncing.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

M=.gr/manifest.sha256
[ -f "$M" ] || { echo "drift-check: skipped (no $M; this is the source repo or sync.sh was not run)"; exit 0; }

# sha256sum (GNU) or shasum -a 256 (macOS/BSD); same output format.
if command -v sha256sum >/dev/null 2>&1; then SHA=(sha256sum); else SHA=(shasum -a 256); fi
FAIL=0
if ! grep -v '#gr-block$' "$M" | "${SHA[@]}" -c --quiet - 2>/dev/null; then
  echo "drift-check: managed files changed or missing (lines above)"
  echo "Permission configs (.claude/settings.json, opencode.json) changed on purpose? Re-run sync.sh to re-baseline; the PR needs code-owner review."
  FAIL=1
fi
want="$(grep '#gr-block$' "$M" | awk '{print $1}')"
have="$(sed -n '/<!-- gr:begin/,/<!-- gr:end -->/p' AGENTS.md 2>/dev/null | "${SHA[@]}" | awk '{print $1}')"
if [ -n "$want" ] && [ "$want" != "$have" ]; then
  echo "AGENTS.md: managed block (gr:begin..gr:end) was edited"
  FAIL=1
fi
if [ "$FAIL" = 0 ]; then echo "drift-check: OK ($(cat .gr/VERSION 2>/dev/null || echo unknown))"; fi
exit "$FAIL"

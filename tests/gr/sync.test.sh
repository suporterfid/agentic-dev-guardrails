#!/usr/bin/env bash
# sync.sh installs into an empty project, is idempotent, and drift-check catches edits.
set -uo pipefail
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

cd "$W" && git init -q p && cd p && git config user.email t@example.invalid && git config user.name t
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null 2>&1; check "first sync succeeds" '[ $? = 0 ]'
check "managed files installed" '[ -x scripts/gr/check.sh ] && [ -f .agents/skills/gr-intake/SKILL.md ] && [ -f .gr/manifest.sha256 ]'
check "claude skills mirrored" '[ -e .claude/skills/gr-intake/SKILL.md ]'
check "drift-check OK after sync" 'scripts/gr/drift-check.sh >/dev/null'
git add -A && git commit -qm sync
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null 2>&1
check "second sync changes nothing" '[ -z "$(git status --porcelain)" ]'
echo '# local edit' >> scripts/gr/check.sh
check "drift-check fails on managed edit" '! scripts/gr/drift-check.sh >/dev/null'
git checkout -q -- scripts/gr/check.sh
sed -i 's/Edit only below gr:end/edited/' AGENTS.md
check "drift-check fails on AGENTS block edit" '! scripts/gr/drift-check.sh >/dev/null'
git checkout -q -- AGENTS.md
check "token budget passes in fresh project" 'scripts/gr/token-budget.sh >/dev/null'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

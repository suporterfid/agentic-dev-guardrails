#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# sync/drift work without GNU sha256sum and with spaces in managed file names (audit item 18).
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# Source copy with a managed file whose name has a space.
cp -R "$REPO" "$W/src" && rm -rf "$W/src/.git"
echo "x" > "$W/src/.agents/skills/gr-brain/references with space.md" 2>/dev/null || { mkdir -p "$W/src/.agents/skills/gr-brain"; echo x > "$W/src/.agents/skills/gr-brain/references with space.md"; }

# PATH without sha256sum (only shasum), if shasum exists.
if command -v shasum >/dev/null 2>&1; then
  mkdir "$W/bin"
  for t in bash sh git find sort xargs cat sed awk grep mkdir cp rm ln chmod touch tail head date dirname basename mktemp printf env wc tr cut python3 shasum perl ls id uname readlink pwd cmp; do
    # Small wrappers, not links: on Windows "ln -s" copies the .exe away from its DLLs.
    p="$(type -P "$t")" || continue
    printf '#!/bin/sh\nexec "%s" "$@"\n' "$p" > "$W/bin/$t"; chmod +x "$W/bin/$t"
  done
  NOSHA="$W/bin"
else NOSHA=""; fi

cd "$W" && git init -q p && cd p || exit 1
"$W/src/scripts/gr/sync.sh" "$W/src" . >/dev/null 2>&1
check "manifest lists file with space" 'grep -q "references with space.md" .gr/manifest.sha256'
check "drift-check OK with spaces" 'scripts/gr/drift-check.sh >/dev/null'
echo y >> ".agents/skills/gr-brain/references with space.md"
check "drift-check catches edit of spaced file" '! scripts/gr/drift-check.sh >/dev/null'
git checkout -q -- . 2>/dev/null; echo x > ".agents/skills/gr-brain/references with space.md"
if [ -n "$NOSHA" ]; then
  check "sha256sum absent in test PATH" '! PATH="$NOSHA" command -v sha256sum >/dev/null'
  rm -rf "$W/q" && mkdir "$W/q" && cd "$W/q" && git init -q . || exit 1
  PATH="$NOSHA" "$W/src/scripts/gr/sync.sh" "$W/src" . >/dev/null 2>&1; rc=$?
  check "sync works with shasum only" '[ $rc = 0 ] && [ -s .gr/manifest.sha256 ]'
  check "drift-check works with shasum only" 'PATH="$NOSHA" scripts/gr/drift-check.sh >/dev/null'
  echo z >> scripts/gr/check.sh
  check "drift-check with shasum catches edits" '! PATH="$NOSHA" scripts/gr/drift-check.sh >/dev/null'
else echo "SKIP  shasum not installed"; fi

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

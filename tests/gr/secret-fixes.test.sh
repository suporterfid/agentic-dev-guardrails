#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# Regression tests for audit items 3 and 6 (fake data only, temp dir).
# Usage: tests/gr/secret-fixes.test.sh
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }

cd "$W" && git init -q p && cd p || exit 1; git commit -q --allow-empty -m init
printf 'node_modules/' > .gitignore   # no trailing newline on purpose
git add .gitignore && git commit -qm ignore
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null || bad "sync runs"

# Item 6: secret files ignored, .env.example kept, no glued line, idempotent
touch .env .env.local .env.example a.pem b.key; mkdir -p secrets; touch secrets/x
st="$(git status --short --untracked-files=all)"
grep -qE '\.env$|\.env\.local|a\.pem|b\.key|secrets/' <<< "$st" && bad "secret files ignored" || ok "secret files ignored"
grep -q '\.env\.example' <<< "$st" && ok ".env.example not ignored" || bad ".env.example not ignored"
grep -qxF 'node_modules/' .gitignore && ok "no glued line" || bad "no glued line"
before="$(cat .gitignore)"; GR_ALLOW_DIRTY=1 "$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null
[ "$before" = "$(cat .gitignore)" ] && ok ".gitignore idempotent" || bad ".gitignore idempotent"

# Item 3: brain-lint reports file:line but never the matched text
printf -- '---\nid: x\ntype: lesson\nstatus: active\ndate: 2026-12-20\nsummary: s\n---\napi_key = FAKEFAKE1234567890\ncpf 000.000.000-00\n' > brain/lessons/t.md
out="$(scripts/gr/brain-lint.sh)"; rc=$?
[ "$rc" = 1 ] && ok "brain-lint fails on secret" || bad "brain-lint fails on secret"
grep -qF 'brain/lessons/t.md:8' <<< "$out" && ok "brain-lint shows file:line" || bad "brain-lint shows file:line"
grep -qE 'FAKEFAKE|000\.000' <<< "$out" && bad "brain-lint hides content" || ok "brain-lint hides content"

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# The copy-paste practice block in README and PT-BR guide really works (third audit, onboarding).
set -uo pipefail
unset GR_REQUIRE GR_STRICT CI
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
G="$REPO/docs/guide/guia-pt-BR.md"; R="$REPO/README.md"
block() { sed -n '/<!-- practice:begin -->/,/<!-- practice:end -->/p' "$1" | grep -vE '^(<!--|```)'; }

check "guide and README show the same commands" '[ -n "$(block "$R")" ] && [ "$(block "$R")" = "$(block "$G")" ]'
V="v$(cat "$REPO/VERSION")"
check "README and guide install the version in VERSION" '! grep -hoE "(--branch |refs/tags/|\.git#)v[0-9.]+[0-9]" "$R" "$G" | grep -vF "$V" | grep -q . && grep -q -- "--branch $V " "$G"'
# Run the documented tag check against a local repo, without and with the tag.
git init -q "$W/kit" && git -C "$W/kit" commit -q --allow-empty -m init
for d in "$R" "$G"; do
  cmd="$(grep -m1 "^git ls-remote" "$d" | sed "s|https://[^ ]*|'$W/kit'|")"
  git -C "$W/kit" tag -d "$V" >/dev/null 2>&1
  check "$(basename "$d"): tag check fails when the tag is missing" '[ -n "$cmd" ] && ! eval "$cmd" >/dev/null 2>&1'
  git -C "$W/kit" tag "$V"
  check "$(basename "$d"): tag check passes when the tag exists" 'eval "$cmd" | grep -q "refs/tags/$V"'
done
check "every documented tag check uses --exit-code" '! grep -h "git ls-remote" "$R" "$G" | grep -qv -- "--exit-code"'
check "update instructions use the new kit's script" '! grep -hE "^(bash )?scripts/gr/sync.sh" "$R" "$G" | grep -q .'

# Run the block as a reader would, with this checkout in place of the downloaded kit.
{ echo 'set -e'; block "$R" | sed "s|/tmp/adg|$REPO|g"; } > "$W/practice.sh"
# A beginner has no Git identity yet.
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
out="$(cd "$W" && bash practice.sh 2>&1)"; rc=$?
check "practice block succeeds in strict mode" '[ $rc = 0 ] && grep -q "^PASS  unit" <<< "$out" && grep -q "^RESULT: PASS" <<< "$out"'
check "installed kit is the first commit; the new work is visible" '[ "$(git -C "$W/practice" rev-list --count HEAD)" = 1 ] && git -C "$W/practice" status --short | grep -q "greet.sh"'
echo 'greet() { echo broken; }' > "$W/practice/greet.sh"
out="$(cd "$W/practice" && GR_STRICT=1 bash scripts/gr/check.sh --quick 2>&1)"; rc=$?
check "breaking the code makes the check fail" '[ $rc = 1 ] && grep -qx "RESULT: FAIL" <<< "$out"'

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

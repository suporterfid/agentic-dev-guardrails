#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# ds-lint finds more hard-coded values and filters token files by path; token-budget dedupes skills (audit item 14).
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
cd "$W" && git init -q p && cd p || exit 1
"$REPO/scripts/gr/sync.sh" "$REPO" . >/dev/null 2>&1
cp .gr/ds.example.conf .gr/ds.conf
mkdir -p src/tokens
cat > src/a.css <<'CSS'
.a { color: red; padding: 1.5rem; font-size: 1rem; }
.b { margin: 0; gap: var(--space-2); color: var(--fg); }
/* theme note: background: #fff */
CSS
printf 'const s = { fontSize: 14 };\n' > src/b.tsx
cat > src/c.css <<'CSS'
.c { margin: 0 16px; padding: 8px 16px; gap: 1.0rem; margin-top: -8px; color: Red; }
#add { display: block; }
CSS
printf '<a href="#cafe">x</a>\n' > src/d.html
printf "const t = { color: 'red' };\n" > src/e.tsx
printf ':root { --fg: #111111; }\n' > src/tokens/colors.css
out="$(GR_DS_LIST=1 scripts/gr/ds-lint.sh)"
check "counts each value (a.css 4, b.tsx 1, c.css 6, e.tsx 1 = 12)" 'grep -q "ds-lint: 12 hard-coded values" <<< "$out"'
check "id selector and href anchor are not colors" '! grep -qE "#add|#cafe" <<< "$out"'
check "token file path is excluded" '! grep -q "src/tokens/colors.css" <<< "$out"'
check "line mentioning theme is still checked" 'grep -q "theme note" <<< "$out"'
check "margin 0 and var() are not flagged" '! grep -q "margin: 0; gap" <<< "$out"'
check "ds-lint fails above DS_MAX_FINDINGS" '! scripts/gr/ds-lint.sh >/dev/null'

once="$(scripts/gr/token-budget.sh | grep -c "metadata only")"
twice="$(GR_SKILLS_TWICE=1 scripts/gr/token-budget.sh | grep -c "metadata only")"
check "mirrored skills counted once by default" '[ "$once" -gt 0 ] && [ "$twice" -eq $((once * 2)) ]'
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

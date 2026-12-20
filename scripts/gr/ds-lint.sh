#!/usr/bin/env bash
# Flag hard-coded design values outside token/theme files (U2):
# hex/rgb/hsl and named colors, font sizes (px/rem/em, CSS or JS fontSize), px/rem spacing,
# arbitrary Tailwind values like bg-[#123456] or p-[13px]. Counts each value, not each line.
# Config: .gr/ds.conf (see .gr/ds.example.conf). Output: count + first 20 findings.
# Env: GR_DS_LIST=1 prints all findings (inventory mode, never fails).
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

# shellcheck source=/dev/null
[ -f .gr/ds.conf ] && source .gr/ds.conf
SRC_DIRS="${SRC_DIRS:-src app resources/views components}"
TOKEN_PATHS="${TOKEN_PATHS:-tokens|theme|tailwind.config|design-tokens}"
MAX="${DS_MAX_FINDINGS:-0}"

dirs=()
for d in $SRC_DIRS; do [ -d "$d" ] && dirs+=("$d"); done
if [ "${#dirs[@]}" -eq 0 ]; then echo "ds-lint: no UI source folders found (set SRC_DIRS in .gr/ds.conf)"; exit 0; fi

Q="[\"']?"
# Values (case-insensitive). Hex only after ":", "(" or "," so CSS id selectors and href="#x" are not colors.
VAL="(:|\(|,)[[:space:]]*${Q}#[0-9a-f]{3,8}\b|rgba?\(|hsla?\("
VAL+="|\b(color|background|background-color|border-color|fill|stroke)[[:space:]]*:[[:space:]]*${Q}(red|blue|green|black|white|gray|grey|orange|yellow|purple|pink|navy|teal)\b"
VAL+="|font-size:[[:space:]]*[0-9.]+(px|rem|em)|fontSize:[[:space:]]*${Q}[0-9.]+"
VAL+='|\b(text|bg|border|p|px|py|m|mx|my|w|h|gap|rounded|shadow)-\[[^]]+\]'
# Spacing declarations with at least one non-zero px/rem value; each value is counted.
SPACE='\b(margin|padding|gap)(-[a-z]+)?[[:space:]]*:[^;}]*[0-9.]*[1-9][0-9.]*(px|rem)'
matches="$(grep -rnIiE \
  --include='*.css' --include='*.scss' --include='*.less' --include='*.ts' --include='*.tsx' \
  --include='*.js' --include='*.jsx' --include='*.vue' --include='*.svelte' --include='*.html' --include='*.php' \
  --exclude-dir=node_modules --exclude-dir=vendor --exclude-dir=dist --exclude-dir=build \
  "$VAL|$SPACE" "${dirs[@]}" | awk -F: -v re="$TOKEN_PATHS" '$1 !~ re' || true)"
# TOKEN_PATHS is matched against the file path only (substring regex; a line that mentions "theme" is still checked).
content="$(printf '%s\n' "$matches" | cut -d: -f3-)"
n_val="$(printf '%s\n' "$content" | grep -oiE "$VAL" | grep -c . || true)"
n_space="$(printf '%s\n' "$content" | grep -oiE '\b(margin|padding|gap)(-[a-z]+)?[[:space:]]*:[^;}]*' \
  | grep -oE -- '-?[0-9]*\.?[0-9]+(px|rem)' | grep -cvE -- '^-?0*\.?0+(px|rem)$' || true)"
count=$((n_val + n_space))

if [ "${GR_DS_LIST:-0}" = 1 ]; then
  printf '%s\n' "$matches"
  echo "ds-lint: $count hard-coded values (inventory mode)"
  exit 0
fi
[ "$count" -gt 0 ] && printf '%s\n' "$matches" | head -n 20
echo "ds-lint: $count hard-coded design values (allowed: $MAX). Use tokens from docs/design/design-system.md (U2)."
[ "$count" -le "$MAX" ]

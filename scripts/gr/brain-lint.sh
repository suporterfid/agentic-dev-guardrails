#!/usr/bin/env bash
# Validate brain/: size limits, required frontmatter, no secrets or personal data.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

B=brain
ERR=0
WARN=0
err()  { echo "ERROR $*"; ERR=1; }
warn() { echo "WARN  $*"; WARN=1; }

[ -d "$B" ] || { echo "ERROR brain/ missing (run scripts/gr/sync.sh)"; exit 1; }

if [ -f "$B/INDEX.md" ]; then
  n=$(wc -l < "$B/INDEX.md")
  [ "$n" -le 150 ] || err "$B/INDEX.md has $n lines (max 150)"
else
  err "$B/INDEX.md missing"
fi

while IFS= read -r f; do
  case "$f" in */_templates/*|*/sessions/*) continue ;; esac
  if [ "$(head -n 1 "$f")" != "---" ]; then err "$f: missing frontmatter"; continue; fi
  for k in id type status date summary; do
    grep -qE "^$k:" "$f" || err "$f: missing '$k:'"
  done
  n=$(wc -l < "$f")
  [ "$n" -le 60 ] || warn "$f: $n lines (target <=40)"
done < <(find "$B" -name '*.md' -type f | sort)

SECRET_RE='(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}|(password|passwd|secret|api[_-]?key|token)[[:space:]]*[:=][[:space:]]*[^[:space:]<{]{6,})'
# Print file:line only, never the matching text, so a leak is not republished in CI logs.
hits="$(grep -rnIiE "$SECRET_RE" "$B" --exclude-dir=_templates | cut -d: -f1,2)"
if [ -n "$hits" ]; then printf '%s\n' "$hits"; err "possible secret in brain/ at the lines above (content hidden)"; fi
hits="$(grep -rnIE '[0-9]{3}\.[0-9]{3}\.[0-9]{3}-[0-9]{2}' "$B" | cut -d: -f1,2)"
if [ -n "$hits" ]; then printf '%s\n' "$hits"; err "possible CPF in brain/ at the lines above (content hidden)"; fi

if [ "$ERR" = 0 ]; then
  if [ "$WARN" = 1 ]; then echo "brain-lint: OK (with warnings)"; else echo "brain-lint: OK"; fi
fi
exit "$ERR"

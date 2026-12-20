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

STATUSES='active|done|delegated|deferred|dropped|superseded'
IDS=""
fm_val() { printf '%s\n' "$fm" | sed -n "s/^$1:[[:space:]]*//p" | head -n 1; }
while IFS= read -r f; do
  case "$f" in */_templates/*|*/sessions/*) continue ;; esac
  if [ "$(head -n 1 "$f")" != "---" ]; then err "$f: missing frontmatter"; continue; fi
  # Only the frontmatter block counts (keys in the body do not).
  fm="$(awk 'NR==1 {next} /^---$/ {exit} {print}' "$f")"
  for k in id type status date summary; do
    [ "$(printf '%s\n' "$fm" | grep -cE "^$k:")" = 1 ] || err "$f: frontmatter needs exactly one '$k:'"
  done
  id="$(fm_val id)"; type="$(fm_val type)"; status="$(fm_val status)"; date="$(fm_val date)"; summary="$(fm_val summary)"
  [[ "$status" =~ ^($STATUSES)$ ]] || err "$f: status '$status' not one of $STATUSES"
  if [ "$f" = "$B/INDEX.md" ] && [ "$date" = YYYY-MM-DD ]; then warn "$f: fill in the date"
  elif ! [[ "$date" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then err "$f: date '$date' is not YYYY-MM-DD"; fi
  [ "${#summary}" -le 120 ] || err "$f: summary longer than 120 characters"
  if [ "$f" != "$B/INDEX.md" ]; then
    case "$type" in
      goal) want=context ;; task) want=tasks ;; bug) want=bugs ;; decision) want=decisions ;;
      milestone) want=milestones ;; delivery) want=deliveries ;; request) want=requests ;; lesson) want=lessons ;;
      *) want="" ; err "$f: unknown type '$type'" ;;
    esac
    [ -z "$want" ] || [ "$(basename "$(dirname "$f")")" = "$want" ] || err "$f: type '$type' belongs in $B/$want/"
  fi
  case " $IDS " in *" $id "*) err "$f: duplicate id '$id'" ;; esac
  IDS="$IDS $id"
  n=$(wc -l < "$f")
  [ "$f" = "$B/INDEX.md" ] || [ "$n" -le 40 ] || warn "$f: $n lines (target <=40)"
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

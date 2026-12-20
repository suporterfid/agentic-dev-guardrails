#!/usr/bin/env bash
# Install or update agentic-dev-guardrails in a project.
# Usage:
#   scripts/gr/sync.sh <source> [target-dir]
#   <source> = local path to an agentic-dev-guardrails checkout, or git URL with optional #tag
#   example: scripts/gr/sync.sh https://github.com/suporterfid/agentic-dev-guardrails.git#v1.2.0 .
# Managed files (always replaced): AGENTS.md block between gr:begin/gr:end, .agents/skills/gr-*,
#   scripts/gr/, brain/_templates/, .github/workflows/guardrails.yml, .gr/*.example*
# Drift baseline (.gr/manifest.sha256) also covers .claude/settings.json and opencode.json:
#   to change them on purpose, edit, then re-run sync.sh to record the new baseline (reviewed via CODEOWNERS).
# Seeded once (never overwritten): CLAUDE.md, TASKS.md, brain/*, .claude/settings.json,
#   opencode.json, .github/pull_request_template.md, docs/design/design-system.md
# Flags (env): GR_NO_CLAUDE_MIRROR=1 skips .claude/skills links.
set -euo pipefail

SRC_ARG="${1:?usage: sync.sh <source-path|git-url[#ref]> [target-dir]}"
TARGET_ARG="${2:-.}"
TMP=""
cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; fi; }
trap cleanup EXIT

if [ -d "$SRC_ARG" ]; then
  SRC="$(cd "$SRC_ARG" && pwd)"
else
  URL="${SRC_ARG%%#*}"
  REF=""
  if [[ "$SRC_ARG" == *#* ]]; then REF="${SRC_ARG#*#}"; fi
  TMP="$(mktemp -d)"
  if [ -n "$REF" ]; then
    git clone -q --depth 1 --branch "$REF" "$URL" "$TMP/src"
  else
    git clone -q --depth 1 "$URL" "$TMP/src"
  fi
  SRC="$TMP/src"
fi
mkdir -p "$TARGET_ARG"
TARGET="$(cd "$TARGET_ARG" && pwd)"
[ "$SRC" != "$TARGET" ] || { echo "source and target are the same directory"; exit 1; }
[ -f "$SRC/AGENTS.md" ] && [ -d "$SRC/.agents/skills" ] || { echo "not an agentic-dev-guardrails source: $SRC"; exit 1; }
VERSION="$(cat "$SRC/VERSION" 2>/dev/null || echo unknown)"

log() { printf '%-8s %s\n' "$1" "$2"; }

replace_path() { # replace_path <rel-path>: copy file or dir from SRC over TARGET
  rm -rf "${TARGET:?}/$1"
  mkdir -p "$(dirname "$TARGET/$1")"
  cp -R "$SRC/$1" "$TARGET/$1"
  log updated "$1"
}
seed_path() { # seed_path <rel-path>: copy only if missing
  if [ -e "$TARGET/$1" ]; then log kept "$1"; return; fi
  mkdir -p "$(dirname "$TARGET/$1")"
  cp -R "$SRC/$1" "$TARGET/$1"
  log created "$1"
}

# 1. Managed files
for skill in "$SRC"/.agents/skills/gr-*; do replace_path ".agents/skills/$(basename "$skill")"; done
replace_path scripts/gr
replace_path .github/workflows/guardrails.yml
replace_path .gr/checks.example.sh
replace_path .gr/ds.example.conf
replace_path .gr/CODEOWNERS.example
if [ -d "$TARGET/brain" ]; then replace_path brain/_templates; fi

# 2. AGENTS.md: replace only the managed block, keep project-specific content
BLOCK="$(mktemp)"
sed -n '/<!-- gr:begin/,/<!-- gr:end -->/p' "$SRC/AGENTS.md" > "$BLOCK"
if [ ! -f "$TARGET/AGENTS.md" ]; then
  cp "$SRC/AGENTS.md" "$TARGET/AGENTS.md"; log created AGENTS.md
elif grep -q '<!-- gr:begin' "$TARGET/AGENTS.md"; then
  awk -v blockfile="$BLOCK" '
    BEGIN { while ((getline line < blockfile) > 0) block = block line "\n" }
    /<!-- gr:begin/ { printf "%s", block; skip = 1; next }
    /<!-- gr:end -->/ { if (skip) { skip = 0; next } }
    !skip { print }
  ' "$TARGET/AGENTS.md" > "$TARGET/AGENTS.md.tmp"
  mv "$TARGET/AGENTS.md.tmp" "$TARGET/AGENTS.md"; log updated "AGENTS.md (managed block)"
else
  { cat "$BLOCK"; echo; cat "$TARGET/AGENTS.md"; } > "$TARGET/AGENTS.md.tmp"
  mv "$TARGET/AGENTS.md.tmp" "$TARGET/AGENTS.md"; log updated "AGENTS.md (block prepended)"
fi
rm -f "$BLOCK"

# 3. Seeded files
for p in CLAUDE.md TASKS.md brain .claude/settings.json opencode.json .github/pull_request_template.md \
         docs/adr docs/specs docs/privacy docs/security/ai-tooling.md docs/design/design-system.md; do
  seed_path "$p"
done

# 4. Claude Code reads .claude/skills: mirror gr-* skills as links (copies if links fail)
if [ "${GR_NO_CLAUDE_MIRROR:-0}" != 1 ]; then
  mkdir -p "$TARGET/.claude/skills"
  for skill in "$SRC"/.agents/skills/gr-*; do
    name="$(basename "$skill")"
    rm -rf "$TARGET/.claude/skills/$name"
    if ! ln -s "../../.agents/skills/$name" "$TARGET/.claude/skills/$name" 2>/dev/null; then
      cp -R "$TARGET/.agents/skills/$name" "$TARGET/.claude/skills/$name"
    fi
  done
  log linked ".claude/skills/gr-*"
fi

# 5. Housekeeping
touch "$TARGET/.gitignore"
# Add a missing final newline so the first appended pattern is not glued to the last line.
if [ -s "$TARGET/.gitignore" ] && [ -n "$(tail -c1 "$TARGET/.gitignore")" ]; then echo >> "$TARGET/.gitignore"; fi
# Keep logs and common secret files out of git (a secret found by CI after push has already leaked).
for pat in '.gr/logs/' '.env' '.env.*' '!.env.example' '*.pem' '*.key' 'secrets/'; do
  grep -qxF -- "$pat" "$TARGET/.gitignore" || { echo "$pat" >> "$TARGET/.gitignore"; log updated ".gitignore ($pat)"; }
done
mkdir -p "$TARGET/.gr"
echo "$VERSION" > "$TARGET/.gr/VERSION"
chmod +x "$TARGET"/scripts/gr/*.sh
(
  cd "$TARGET"
  {
    find .agents/skills -path '*/gr-*' -type f
    find scripts/gr brain/_templates -type f 2>/dev/null
    printf '%s\n' .github/workflows/guardrails.yml .gr/checks.example.sh .gr/ds.example.conf .gr/CODEOWNERS.example
    # Seeded permission configs: baseline is the project's current copy, so weakening them shows as drift.
    for f in .claude/settings.json opencode.json; do [ -f "$f" ] && echo "$f"; done
  } | sort | xargs sha256sum > .gr/manifest.sha256
  printf '%s  AGENTS.md#gr-block\n' \
    "$(sed -n '/<!-- gr:begin/,/<!-- gr:end -->/p' AGENTS.md | sha256sum | awk '{print $1}')" >> .gr/manifest.sha256
)
log updated ".gr/manifest.sha256 (drift baseline)"
log version "$VERSION"
echo "Next: fill 'Project-specific' in AGENTS.md and brain/INDEX.md, then run scripts/gr/token-budget.sh"

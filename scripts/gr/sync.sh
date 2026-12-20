#!/usr/bin/env bash
# Install or update agentic-dev-guardrails in a project.
# Usage:
#   scripts/gr/sync.sh [--dry-run] <source> [target-dir]
#   <source> = local path to an agentic-dev-guardrails checkout, or git URL with optional #tag
#   example (run the script of the version you install, not the old one in your project):
#     git clone --depth 1 --branch v1.3.0 https://github.com/suporterfid/agentic-dev-guardrails.git /tmp/adg
#     bash /tmp/adg/scripts/gr/sync.sh /tmp/adg .
# Managed files (always replaced): AGENTS.md block between gr:begin/gr:end, .agents/skills/gr-*,
#   .claude/skills/gr-* (copies, so they work on Windows too), scripts/gr/, brain/_templates/,
#   .github/workflows/guardrails.yml, .gr/*.example*
# Appended when missing: .gitignore (secrets, logs) and .gitattributes (LF endings for managed files).
# Drift baseline (.gr/manifest.sha256) also covers .claude/settings.json and opencode.json:
#   to change them on purpose, edit, then re-run sync.sh to record the new baseline (reviewed via CODEOWNERS).
# Seeded once (never overwritten): CLAUDE.md, TASKS.md, brain/*, .claude/settings.json,
#   opencode.json, .github/pull_request_template.md, docs/design/design-system.md
# Also installs .gr/LICENSE, .gr/NOTICE and .gr/THIRD_PARTY_NOTICES.md (Apache-2.0 attribution).
# Safety: refuses a git target with uncommitted changes (so `git restore`/`git stash` can undo a sync);
#   --dry-run lists what would change and writes nothing (it does not even create a missing target).
# Flags (env): GR_NO_CLAUDE_MIRROR=1 skips the .claude/skills copies; GR_ALLOW_DIRTY=1 skips the clean-tree check.
set -euo pipefail

DRY=0
if [ "${1:-}" = "--dry-run" ]; then DRY=1; shift; fi
SRC_ARG="${1:?usage: sync.sh [--dry-run] <source-path|git-url[#ref]> [target-dir]}"
TARGET_ARG="${2:-.}"
# Arguments starting with "-" would be read by git/cp as options (argument injection).
case "$SRC_ARG" in -*) echo "refusing argument that starts with '-'"; exit 2 ;; esac
case "$TARGET_ARG" in -*) echo "refusing argument that starts with '-'"; exit 2 ;; esac
TMP=""
cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; fi; }
trap cleanup EXIT

if [ -d "$SRC_ARG" ]; then
  SRC="$(cd "$SRC_ARG" && pwd)"
else
  URL="${SRC_ARG%%#*}"
  REF=""
  if [[ "$SRC_ARG" == *#* ]]; then REF="${SRC_ARG#*#}"; fi
  [[ "$URL" =~ ^(https://|ssh://|git@|file://) ]] || { echo "source must be a local directory or an https/ssh/file git URL: $URL"; exit 2; }
  [[ -z "$REF" || "$REF" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ ]] || { echo "invalid ref: $REF"; exit 2; }
  TMP="$(mktemp -d)"
  if [ -n "$REF" ]; then
    git clone -q --depth 1 --branch "$REF" -- "$URL" "$TMP/src"
  else
    git clone -q --depth 1 -- "$URL" "$TMP/src"
  fi
  SRC="$TMP/src"
fi
if [ -e "$TARGET_ARG" ] && [ ! -d "$TARGET_ARG" ]; then echo "target exists but is not a directory: $TARGET_ARG"; exit 1; fi
if [ "$DRY" = 1 ] && [ ! -e "$TARGET_ARG" ]; then
  # Preview must not touch the disk: resolve the path without creating it.
  case "$TARGET_ARG" in /*) TARGET="$TARGET_ARG" ;; *) TARGET="$PWD/$TARGET_ARG" ;; esac
  echo "dry-run: target $TARGET does not exist; it would be created"
else
  mkdir -p "$TARGET_ARG"
  TARGET="$(cd "$TARGET_ARG" && pwd)"
fi
[ "$SRC" != "$TARGET" ] || { echo "source and target are the same directory"; exit 1; }
[ -f "$SRC/AGENTS.md" ] && [ -d "$SRC/.agents/skills" ] || { echo "not an agentic-dev-guardrails source: $SRC"; exit 1; }
VERSION="$(tr -d '\r' 2>/dev/null < "$SRC/VERSION" || echo unknown)"
SKILLS=() # kit skills by name; a project's own skills (even gr-*) are never touched
for s in "$SRC"/.agents/skills/gr-*; do SKILLS+=("$(basename "$s")"); done
MIRROR=1; [ "${GR_NO_CLAUDE_MIRROR:-0}" = 1 ] && MIRROR=0
if [ "$MIRROR" = 1 ] && [ -d "$TARGET/.claude/skills" ] && [ -d "$TARGET/.agents/skills" ] &&
   [ "$(cd "$TARGET/.claude/skills" && pwd -P)" = "$(cd "$TARGET/.agents/skills" && pwd -P)" ]; then
  echo ".claude/skills is a link to .agents/skills: replace it with a real folder, or set GR_NO_CLAUDE_MIRROR=1 (nothing was changed)"
  exit 1
fi
if [ "$DRY" = 0 ] && [ "${GR_ALLOW_DIRTY:-0}" != 1 ] && git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [ -n "$(git -C "$TARGET" status --porcelain -- .)" ]; then
    echo "target has uncommitted changes: commit or stash them first (so this sync can be undone), or set GR_ALLOW_DIRTY=1"
    exit 1
  fi
fi

# sha256sum (GNU) or shasum -a 256 (macOS/BSD); same output format.
if command -v sha256sum >/dev/null 2>&1; then SHA=(sha256sum); else SHA=(shasum -a 256); fi
CR=$'\r'
to_lf() { # to_lf <file>: CRLF -> LF, keeping the file mode. Text files of this kit only, never project binaries.
  LC_ALL=C sed "s/$CR\$//" "$1" > "$1.gr-lf"; cat "$1.gr-lf" > "$1"; rm -f "$1.gr-lf"
}
log() { printf '%-8s %s\n' "$1" "$2"; }

replace_path() { # replace_path <rel-path>: copy file or dir from SRC over TARGET
  if [ "$DRY" = 1 ]; then if [ -e "$TARGET/$1" ]; then log "would update" "$1"; else log "would create" "$1"; fi; return; fi
  rm -rf "${TARGET:?}/$1"
  mkdir -p "$(dirname "$TARGET/$1")"
  cp -R "$SRC/$1" "$TARGET/$1"
  log updated "$1"
}
seed_path() { # seed_path <rel-path>: copy only if missing
  if [ -e "$TARGET/$1" ]; then log kept "$1"; return; fi
  if [ "$DRY" = 1 ]; then log "would create" "$1"; return; fi
  mkdir -p "$(dirname "$TARGET/$1")"
  cp "$SRC/$1" "$TARGET/$1"; to_lf "$TARGET/$1"
  log created "$1"
}

seed_from() { # seed_from <src-rel> <target-rel>: copy a template only if the target is missing
  if [ -e "$TARGET/$2" ]; then log kept "$2"; return; fi
  if [ "$DRY" = 1 ]; then log "would create" "$2"; return; fi
  mkdir -p "$(dirname "$TARGET/$2")"; cp "$SRC/$1" "$TARGET/$2"; to_lf "$TARGET/$2"; log created "$2"
}
seed_dir() { # seed_dir <rel-dir>: create an empty folder (with .gitkeep) only if missing
  if [ -e "$TARGET/$1" ]; then log kept "$1"; return; fi
  if [ "$DRY" = 1 ]; then log "would create" "$1/"; return; fi
  mkdir -p "$TARGET/$1"; touch "$TARGET/$1/.gitkeep"; log created "$1/"
}
# Project content comes from templates/project/, never from this repo's own brain, tasks or ADRs.
seed_project() {
  seed_from templates/project/TASKS.md TASKS.md
  if [ ! -e "$TARGET/brain" ]; then
    for d in "$SRC"/brain/*/; do
      d="$(basename "$d")"; [ "$d" = _templates ] && continue; seed_dir "brain/$d"
    done
    if [ "$DRY" = 1 ]; then log "would create" brain/_templates; else mkdir -p "$TARGET/brain"; cp -R "$SRC/brain/_templates" "$TARGET/brain/_templates"; fi
  fi
  if [ ! -e "$TARGET/brain/INDEX.md" ] && [ "$DRY" = 0 ]; then
    mkdir -p "$TARGET/brain"
    LC_ALL=C sed -e "s/$CR\$//" -e "s/^date: YYYY-MM-DD\$/date: $(date +%Y-%m-%d)/" "$SRC/templates/project/brain-INDEX.md" > "$TARGET/brain/INDEX.md"
    log created brain/INDEX.md
  else
    seed_from templates/project/brain-INDEX.md brain/INDEX.md
  fi
  for d in docs/adr docs/specs docs/privacy; do seed_dir "$d"; done
  for p in CLAUDE.md .claude/settings.json opencode.json .github/pull_request_template.md \
           docs/security/ai-tooling.md docs/design/design-system.md; do seed_path "$p"; done
}

# 1. Managed files
for name in "${SKILLS[@]}"; do replace_path ".agents/skills/$name"; done
replace_path scripts/gr
replace_path .github/workflows/guardrails.yml
replace_path .gr/checks.example.sh
replace_path .gr/ds.example.conf
replace_path .gr/CODEOWNERS.example
if [ -d "$TARGET/brain" ]; then replace_path brain/_templates; fi

install_as() { # install_as <src-rel> <target-rel>
  if [ "$DRY" = 1 ]; then if [ -e "$TARGET/$2" ]; then log "would update" "$2"; else log "would create" "$2"; fi; return; fi
  local verb=updated; [ -e "$TARGET/$2" ] || verb=created
  mkdir -p "$(dirname "$TARGET/$2")"; cp "$SRC/$1" "$TARGET/$2"; log "$verb" "$2"
}
for f in LICENSE NOTICE THIRD_PARTY_NOTICES.md; do [ -f "$SRC/$f" ] && install_as "$f" ".gr/$f"; done

if [ "$DRY" = 1 ]; then
  seed_project
  log "would update" "AGENTS.md (managed block), .claude/skills/gr-*, .gitignore, .gitattributes, .gr/manifest.sha256"
  echo "dry-run: no files changed (version $VERSION)"
  exit 0
fi

# 2. AGENTS.md: replace only the managed block, keep project-specific content
BLOCK="$(mktemp)"
sed -n '/<!-- gr:begin/,/<!-- gr:end -->/p' "$SRC/AGENTS.md" > "$BLOCK"
if [ ! -f "$TARGET/AGENTS.md" ]; then
  { cat "$BLOCK"; cat "$SRC/templates/project/AGENTS-project.md"; } > "$TARGET/AGENTS.md"; log created AGENTS.md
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
seed_project

# 4. Claude Code reads .claude/skills: mirror gr-* skills as copies. Git on Windows checks links out as
#    plain text files, which hides the skills; drift-check covers the copies (ADR 0003).
if [ "$MIRROR" = 1 ]; then
  mkdir -p "$TARGET/.claude/skills"
  for name in "${SKILLS[@]}"; do
    rm -rf "$TARGET/.claude/skills/$name"
    cp -R "$TARGET/.agents/skills/$name" "$TARGET/.claude/skills/$name"
  done
  log updated ".claude/skills/gr-* (copies)"
elif [ -f "$TARGET/.claude/skills/${SKILLS[0]}/SKILL.md" ] && [ ! -L "$TARGET/.claude/skills/${SKILLS[0]}" ]; then
  echo "WARNING: GR_NO_CLAUDE_MIRROR=1, so the old copies in .claude/skills/gr-* were NOT updated; delete them or sync without the flag"
fi

# 5. Housekeeping
add_line() { # add_line <file> <line>: append the line unless it is there (a CRLF file counts as a match)
  touch "$TARGET/$1"
  if LC_ALL=C tr -d '\r' < "$TARGET/$1" | LC_ALL=C grep -xF -- "$2" >/dev/null; then return; fi
  # Add a missing final newline so the appended line is not glued to the last one.
  if [ -s "$TARGET/$1" ] && [ -n "$(tail -c1 "$TARGET/$1")" ]; then echo >> "$TARGET/$1"; fi
  echo "$2" >> "$TARGET/$1"; log updated "$1 ($2)"
}
# Keep logs and common secret files out of git (a secret found by CI after push has already leaked).
for pat in '.gr/logs/' '.env' '.env.*' '!.env.example' '*.pem' '*.key' 'secrets/'; do
  add_line .gitignore "$pat"
done
# Same bytes on every OS: CRLF breaks the scripts on Linux/WSL and changes the checksums below.
for pat in '/AGENTS.md text eol=lf' '/scripts/gr/** text eol=lf' '/.agents/skills/gr-*/** text=auto eol=lf' \
           '/.claude/skills/gr-*/** text=auto eol=lf' '/.claude/settings.json text eol=lf' '/opencode.json text eol=lf' \
           '/.github/workflows/guardrails.yml text eol=lf' '/.gr/** text=auto eol=lf' '/brain/** text=auto eol=lf'; do
  add_line .gitattributes "$pat"
done
mkdir -p "$TARGET/.gr"
echo "$VERSION" > "$TARGET/.gr/VERSION"
chmod +x "$TARGET"/scripts/gr/*.sh
(
  cd "$TARGET"
  LIST="$(mktemp)"; trap 'rm -f "$LIST"' EXIT
  {
    # NUL-separated so file names with spaces survive.
    for name in "${SKILLS[@]}"; do
      find ".agents/skills/$name" -type f -print0
      if [ "$MIRROR" = 1 ]; then find ".claude/skills/$name" -type f -print0; fi
    done
    find scripts/gr brain/_templates -type f -print0 2>/dev/null
    printf '%s\0' .github/workflows/guardrails.yml .gr/checks.example.sh .gr/ds.example.conf .gr/CODEOWNERS.example
    for f in .gr/LICENSE .gr/NOTICE .gr/THIRD_PARTY_NOTICES.md; do [ -f "$f" ] && printf '%s\0' "$f"; done
    # Seeded permission configs: baseline is the project's current copy, so weakening them shows as drift.
    for f in .claude/settings.json opencode.json; do [ -f "$f" ] && printf '%s\0' "$f"; done
  } | LC_ALL=C sort -z > "$LIST"
  # A source or project checked out with CRLF must not leak into the installed files.
  while IFS= read -r -d '' f; do
    to_lf "$f"
  done < <({ cat "$LIST"; printf 'AGENTS.md\0'; } | xargs -0 grep -lU --null "$CR" || true)
  # Windows prints "hash *file"; use the two-space form everywhere so the manifest does not change by OS.
  xargs -0 "${SHA[@]}" < "$LIST" | sed 's/^\([0-9a-f]*\) \*/\1  /' > .gr/manifest.sha256
  printf '%s  AGENTS.md#gr-block\n' \
    "$(sed -n '/<!-- gr:begin/,/<!-- gr:end -->/p' AGENTS.md | "${SHA[@]}" | awk '{print $1}')" >> .gr/manifest.sha256
)
log updated ".gr/manifest.sha256 (drift baseline)"
log version "$VERSION"
if [ "$(git -C "$TARGET" config --get core.fileMode 2>/dev/null)" = false ]; then
  echo "Windows: Git does not record the executable bit here; stage the scripts with: git add --chmod=+x scripts/gr/*.sh"
fi
echo "Review with: git status && git diff (the target was clean, so git restore/stash can undo this sync)"
echo "Next: fill 'Project-specific' in AGENTS.md and brain/INDEX.md, then run scripts/gr/token-budget.sh"

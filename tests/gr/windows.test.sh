#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# Windows support (ADR 0003): line endings, skill copies and checksums survive Git for Windows settings.
# Runs on every OS: the Windows defaults are set as Git options in throwaway repos.
set -uo pipefail
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
CR=$'\r'
crlf_files() { find "$@" -type f -print0 | xargs -0 grep -lU "$CR"; }

# Source repo
check "source forces LF" 'grep -qx "\* text=auto eol=lf" "$REPO/.gitattributes"'
check "source has no symlinks in Git" '! git -C "$REPO" ls-files -s | grep -q "^120000"'
check "source skill copies match .agents/skills" 'diff -r "$REPO/.agents/skills" "$REPO/.claude/skills" >/dev/null'

# Install with Git for Windows defaults, from a source that was checked out with CRLF.
cp -R "$REPO" "$W/src" && rm -rf "$W/src/.git"
find "$W/src" -type f -print0 | xargs -0 perl -pi -e 's/\r?\n/\r\n/'
git init -q "$W/p" && cd "$W/p" || exit 1
git config core.autocrlf true; git config core.symlinks false; git config core.filemode false
printf '.env\r\nnode_modules/' > .gitignore
# The project's own files, with names that look like the kit's: never touched.
mkdir -p .claude/skills/deploy/assets .agents/skills/gr-mine
printf '\211PNG\r\n\032\n' | tee .claude/skills/deploy/assets/gr-logo.png > .agents/skills/gr-mine/logo.png
printf 'mine\r\n' > .agents/skills/gr-mine/notes.md
cp -R .claude/skills "$W/own-claude"; cp -R .agents/skills/gr-mine "$W/own-agents"
git add -A 2>/dev/null && git commit -qm init
out="$(bash "$REPO/scripts/gr/sync.sh" "$W/src" . 2>&1)"; rc=$?
check "install succeeds" '[ $rc = 0 ]'
check "no CRLF in installed files" '[ -z "$(crlf_files AGENTS.md CLAUDE.md TASKS.md brain docs .github scripts .agents/skills/gr-[!m]* .claude/skills/gr-* .claude/settings.json .gr opencode.json)" ]'
check "brain-lint OK after install from a CRLF source" 'bash scripts/gr/brain-lint.sh >/dev/null'
own_files_ok() { cmp -s "$W/own-claude/deploy/assets/gr-logo.png" .claude/skills/deploy/assets/gr-logo.png && diff -r "$W/own-agents" .agents/skills/gr-mine >/dev/null; }
check "project's own skills are unchanged" own_files_ok
check "project's own skills are not in the baseline" '! grep -qE "gr-logo|gr-mine" .gr/manifest.sha256'
check "skills are real files, not links" '[ -f .claude/skills/gr-ux/SKILL.md ] && [ ! -L .claude/skills/gr-ux ]'
check "skill copies are in the drift baseline" 'grep -q "  .claude/skills/gr-ux/SKILL.md\$" .gr/manifest.sha256'
check "manifest has no Windows binary marker" '! grep -q " \*" .gr/manifest.sha256'
check "CRLF .gitignore: existing rule not repeated, last line not glued" '[ "$(tr -d "\r" < .gitignore | grep -cx ".env")" = 1 ] && tr -d "\r" < .gitignore | grep -qx "node_modules/"'
check "user is told to stage the executable bit" 'grep -q "git add --chmod=+x" <<< "$out"'
git add -A 2>/dev/null && git add --chmod=+x scripts/gr/*.sh && git commit -qm install
check "staged scripts are executable in Git" '! git ls-files -s scripts/gr | grep -q "^100644"'

# The same commit must pass on a Linux-style and on a Windows-style clone.
for crlf in false true; do
  git clone -q -c core.autocrlf=$crlf -c core.symlinks=false "$W/p" "$W/clone-$crlf"
  check "drift-check OK in a clone with autocrlf=$crlf" '(cd "$W/clone-$crlf" && bash scripts/gr/drift-check.sh >/dev/null)'
done
bash "$REPO/scripts/gr/sync.sh" "$W/src" . >/dev/null 2>&1
check "second sync changes nothing" '[ -z "$(git status --porcelain)" ]'
echo x >> .claude/skills/gr-ux/SKILL.md
check "drift-check catches an edited skill copy" '! bash scripts/gr/drift-check.sh >/dev/null'
git checkout -q -- .claude/skills/gr-ux/SKILL.md

# Updating an install whose mirror still has links (Linux/macOS) or link text files (Windows).
rm -rf .claude/skills/gr-ux && printf '../../.agents/skills/gr-ux' > .claude/skills/gr-ux
rm -rf .claude/skills/gr-brain && ln -s ../../.agents/skills/gr-brain .claude/skills/gr-brain
GR_ALLOW_DIRTY=1 bash "$REPO/scripts/gr/sync.sh" "$W/src" . >/dev/null 2>&1
check "update replaces old links with copies" '[ -f .claude/skills/gr-ux/SKILL.md ] && [ ! -L .claude/skills/gr-brain ] && [ -f .agents/skills/gr-brain/SKILL.md ] && [ -z "$(git status --porcelain)" ]'

git add -A 2>/dev/null; git commit -qm update >/dev/null 2>&1
out="$(GR_NO_CLAUDE_MIRROR=1 bash "$REPO/scripts/gr/sync.sh" "$W/src" . 2>&1)"
check "old copies left by GR_NO_CLAUDE_MIRROR=1 are reported" 'grep -q "WARNING: GR_NO_CLAUDE_MIRROR=1" <<< "$out"'

# .claude/skills itself linked to .agents/skills: stop before deleting anything (only where links exist).
git init -q "$W/l" && cd "$W/l" && mkdir -p .agents/skills/gr-ux .claude && echo keep > .agents/skills/gr-ux/SKILL.md
ln -s ../.agents/skills .claude/skills
if [ -L .claude/skills ]; then
  GR_ALLOW_DIRTY=1 bash "$REPO/scripts/gr/sync.sh" "$W/src" . >/dev/null 2>&1; rc=$?
  check "linked skills folder: stops and changes nothing" '[ $rc = 1 ] && grep -qx keep .agents/skills/gr-ux/SKILL.md && [ ! -e scripts ]'
else echo "SKIP  links not available here"; fi

[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

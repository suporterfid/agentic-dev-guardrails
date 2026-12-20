#!/usr/bin/env bash
# Estimate the always-loaded context (characters / 4 ≈ tokens; a rough rule, not a tokenizer). Fails when over budget.
# Counts: AGENTS.md, CLAUDE.md, skill metadata (bodies load on demand), brain/INDEX.md (SessionStart hook).
# Skills: metadata of .agents/skills and .claude/skills, each skill name once.
# Env: GR_CORE_BUDGET (default 2500); GR_SKILLS_TWICE=1 counts mirrored skills twice (tools that load both folders)
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

BUDGET="${GR_CORE_BUDGET:-2500}"
total=0
add() { total=$((total + $1)); printf '%6d  %s\n' "$1" "$2"; }

for f in AGENTS.md CLAUDE.md; do
  [ -f "$f" ] && add $(( $(wc -m < "$f") / 4 )) "$f"
done
seen=" "
for s in .agents/skills/*/SKILL.md .claude/skills/*/SKILL.md; do
  [ -f "$s" ] || continue
  name="$(basename "$(dirname "$s")")"
  case "$seen" in *" $name "*) [ "${GR_SKILLS_TWICE:-0}" = 1 ] || continue ;; esac
  seen="$seen$name "
  meta="$(awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {exit} fm' "$s")"
  add $(( ${#meta} / 4 )) "$s (metadata only)"
done
[ -f brain/INDEX.md ] && add $(( $(wc -m < brain/INDEX.md) / 4 )) "brain/INDEX.md (session start)"

echo "~$total tokens always loaded (budget $BUDGET)"
if [ "$total" -gt "$BUDGET" ]; then
  echo "OVER BUDGET: move detail from AGENTS.md/INDEX.md into skills or references"
  exit 1
fi

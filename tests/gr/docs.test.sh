#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# AGENTS.md task flow says to use a branch and names the review once (audit item 11).
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
flow="$(sed -n '/^## Task flow/,/^## /p' AGENTS.md)"
check "task flow requires a branch" 'grep -qi "branch, never on main" <<< "$flow"'
check "gr-review named once in task flow" '[ "$(grep -o "gr-review" <<< "$flow" | wc -l)" -eq 1 ]'
G=docs/guide/guia-pt-BR.md
rules="$(sed -n '/^## Regras de ouro/,/^## /p' "$G")"
for r in R1 R2 R3 R4 R5 R6 R7 R8 R9 R10; do
  check "guide golden rules map $r" 'grep -qE "\| $r \|" <<< "$rules"'
done
check "guide mentions gr-ux" 'grep -q "gr-ux" "$G"'
check "security items S1-S9 consistent" '[ "$(grep -c "^- S[1-9] " .agents/skills/gr-security/SKILL.md)" = 9 ] && ! grep -rq "S1–S7" .agents .github "$G"'
check "every S item mapped to OWASP" 'for i in 1 2 3 4 5 6 7 8 9; do grep -q "S$i A" .agents/skills/gr-security/references/frameworks.md || exit 1; done'
check "managed block markers intact" 'grep -q "<!-- gr:begin" AGENTS.md && grep -q "<!-- gr:end -->" AGENTS.md'
check "CODEOWNERS covers install docs and guide" 'for p in README.md /docs/guide/ /.github/; do grep -qE "^${p//./\\.} " .github/CODEOWNERS || exit 1; done'
check "gr-review verdict is advisory, never approve" 'grep -q "^End with one line: .Verdict: no blocking findings | changes required" .agents/skills/gr-review/SKILL.md && ! grep -qi "verdict: approve" .agents/skills/gr-review/SKILL.md'
check "L3 without independent reviewer stays pending" 'grep -q "L3 pending independent review" .agents/skills/gr-finish/SKILL.md && grep -q "L3 pending independent review" .github/pull_request_template.md'
T=.github/pull_request_template.md
# Whole sentences, not keywords: turning "not" into "also" must fail here.
F=.agents/skills/gr-finish/SKILL.md; L="User login and access control, payments, personal data and irreversible production changes must not reach real customers before an outside person reviews them, even with a solo acceptance."
flat() { tr '\n' ' ' < "$1" | tr -s ' '; }
check "solo acceptance is never approval" 'grep -qF "**No independent review happened; this is not approval.**" "$T" && grep -qF "no independent review\", never \"approved\"" "$F"'
check "agent never ticks a person's box or switches the mode alone" 'grep -qF "switch \`Review mode\` unless the owner asks, or tick a box that says a person read, reviewed or accepted." AGENTS.md && grep -q "^- R1 .*never approve, merge, grant exceptions" AGENTS.md && grep -qF "only the owner ticks the box" "$F" && [ "$(grep -c "never the agent" "$T")" = 3 ]'
check "mode comes from main and defaults to team" 'grep -qF "on \`main\` before this PR; missing → team" "$F" && grep -qF "only if \`Review mode: solo\`" .agents/skills/gr-review/SKILL.md'
check "same customer limit in every document" '(for f in "$T" "$F" README.md docs/adr/0004-solo-mode.md; do flat "$f" | grep -F "$L" >/dev/null || exit 1; done) && grep -qF "não podem chegar a clientes reais antes da revisão de uma pessoa de fora, mesmo com o aceite" "$G"'
check "new projects start in team mode only" '[ "$(grep -c "^- Review mode:" templates/project/AGENTS-project.md)" = 1 ] && grep -q "^- Review mode: team " templates/project/AGENTS-project.md'
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

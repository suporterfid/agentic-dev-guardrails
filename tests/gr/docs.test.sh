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
check "solo mode never reads as approval" 'grep -q "Solo mode: I accept the risk as owner" "$T" && [ "$(grep -c "No independent review happened" "$T")" = 2 ]'
check "the agent may not tick review boxes or change the mode" 'grep -q "^- R1 .*never approve.*Review mode.*solo-acceptance box" AGENTS.md && [ "$(grep -c "never the agent" "$T")" = 2 ]'
check "customer-harm changes need an outside reviewer everywhere" 'for f in "$T" README.md .agents/skills/gr-finish/SKILL.md; do tr "\n" " " < "$f" | grep -qE "payments, personal data.{0,60}irreversible production changes" || exit 1; done; grep -q "pagamentos, dados pessoais e mudanças irreversíveis em produção" "$G"'
check "new projects start in team mode" 'grep -q "^- Review mode: team" templates/project/AGENTS-project.md'
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

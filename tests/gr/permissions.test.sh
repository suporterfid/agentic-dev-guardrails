#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are read inside eval in check()
# Permission configs block secrets and risky pushes (audit item 5). Static checks of the JSON.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
FAIL=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; FAIL=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
# On Windows "python3" may be only a Microsoft Store shortcut, so pick one that really runs.
PY=""
for c in python3 python; do if "$c" -I -c 'import json' >/dev/null 2>&1; then PY="$c"; break; fi; done
[ -n "$PY" ] || { echo "FAIL  this test needs Python 3"; exit 1; }
has_rule() { # has_rule <file> <python expr over d>
  "$PY" -I -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if ($2) else 1)" "$1" 2>/dev/null
}
C=.claude/settings.json; O=opencode.json
check "both configs are valid JSON" '"$PY" -I -m json.tool "$C" >/dev/null && "$PY" -I -m json.tool "$O" >/dev/null'
check "claude denies the PowerShell tool (Bash rules do not cover it)" "has_rule \"\$C\" '\"PowerShell\" in d[\"permissions\"][\"deny\"]'"
for r in 'Read(./**/.env)' 'Read(./**/.env.*)' 'Read(./**/*.key)' 'Read(./**/id_rsa*)' 'Edit(./**/.env)' \
         'Bash(git push origin HEAD:main:*)' 'Bash(git push --force-with-lease:*)' 'Bash(git push --force:*)'; do
  check "claude denies $r" "has_rule \"\$C\" '\"$r\" in d[\"permissions\"][\"deny\"]'"
done
for r in 'Bash(npx:*)' 'Bash(pnpm add:*)' 'Bash(yarn add:*)' 'Bash(uv add:*)' 'Bash(cargo add:*)' 'Bash(go get:*)' 'Bash(git push:*)' 'Edit(./.github/workflows/**)' 'Edit(./.claude/**)' 'Bash(bunx:*)' 'Bash(uvx:*)'; do
  check "claude asks $r" "has_rule \"\$C\" '\"$r\" in d[\"permissions\"][\"ask\"]'"
done
for k in read edit; do
  check "opencode $k denies *.env and *.key" "has_rule \"\$O\" 'd[\"permission\"][\"$k\"].get(\"*.env\")==\"deny\" and d[\"permission\"][\"$k\"].get(\"*.key\")==\"deny\"'"
  check "opencode $k keeps .env.example and puts * first" "has_rule \"\$O\" 'list(d[\"permission\"][\"$k\"])[0]==\"*\" and d[\"permission\"][\"$k\"].get(\"*.env.example\")==\"allow\"'"
done
check "opencode asks before editing CI and permission files" "has_rule \"\$O\" 'all(d[\"permission\"][\"edit\"].get(p)==\"ask\" for p in [\".github/workflows/*\",\"opencode.json\",\".claude/settings.json\"])'"
check "opencode denies git push" "has_rule \"\$O\" 'd[\"permission\"][\"bash\"].get(\"git push*\")==\"deny\"'"
[ "$FAIL" = 0 ] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit "$FAIL"

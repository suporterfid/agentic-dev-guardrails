# Copy to .gr/checks.sh to define this project's checks. It is sourced by scripts/gr/check.sh
# and replaces stack auto-detection. Helpers: run <name> <cmd...> · skip <name> <reason> · has <cmd>
# $QUICK is 1 when called with --quick (CI and fast local runs skip slow steps).
#
# run install   npm ci --silent
# run lint      npm run -s lint
# run typecheck npm run -s typecheck
# run test      npm test --silent
# if [ "$QUICK" = 0 ]; then run audit npm audit --audit-level=high --omit=dev; fi
# Accessibility (U4), against a running preview server:
# if [ "$QUICK" = 0 ]; then run a11y npx --no-install pa11y-ci --config .pa11yci.json; fi

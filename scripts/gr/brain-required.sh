#!/usr/bin/env bash
# CI gate: feat/fix PRs that change code must also update brain/.
# Bypass: PR label "no-brain". Policy (not enforced here): a maintainer, not the agent, adds it, with the reason in the PR.
# This gate checks title, label and paths only; it does not audit what brain/ says.
# Env: BASE_SHA (required), PR_TITLE, PR_LABELS (comma-separated)
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

case ",${PR_LABELS:-}," in
  *,no-brain,*) echo "brain-required: skipped (label no-brain)"; exit 0 ;;
esac
if ! grep -qE '^(feat|fix)(\([^)]*\))?!?:' <<< "${PR_TITLE:-}"; then
  echo "brain-required: skipped (PR title is not feat/fix)"
  exit 0
fi

changed="$(git diff --name-only "${BASE_SHA:?BASE_SHA required}"...HEAD)"
code="$(printf '%s\n' "$changed" | grep -vE '^(brain/|docs/|\.github/)|\.md$' || true)"
brain="$(printf '%s\n' "$changed" | grep -E '^brain/' || true)"

if [ -n "$code" ] && [ -z "$brain" ]; then
  echo "brain-required: FAIL - this feat/fix PR changes code but not brain/."
  echo "Update the affected entries (skill gr-brain) or ask a maintainer to add the label no-brain (reason in the PR)."
  exit 1
fi
echo "brain-required: OK"

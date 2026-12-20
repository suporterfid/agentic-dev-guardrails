# Checks for the agentic-dev-guardrails source repo itself (sourced by scripts/gr/check.sh).
# shellcheck shell=bash
# In CI, shellcheck must run (ubuntu-latest ships it); locally it may be skipped.
if [ -n "${CI:-}" ]; then GR_REQUIRE="${GR_REQUIRE:-} shellcheck"; fi
run syntax bash -c 'for f in scripts/gr/*.sh tests/gr/*.sh; do bash -n "$f" || exit 1; done'
if has shellcheck; then run shellcheck shellcheck -S warning scripts/gr/*.sh tests/gr/*.sh .gr/checks.sh; else skip shellcheck "not installed"; fi
run script-tests bash tests/gr/run.sh

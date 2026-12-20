# Security policy

This repository ships instructions, scripts and configuration that run inside developers' machines and CI. A flaw here can weaken every project that installs it, so please report issues privately.

## Reporting a vulnerability

Use GitHub's private vulnerability reporting: **Security → Report a vulnerability** on this repository. Please do not open a public issue for security problems.

Include what is affected (file, script, rule), how to reproduce it and the impact. We aim to acknowledge reports within 7 days.

## In scope

- Scripts in `scripts/gr/` (command injection, unsafe file handling, secrets exposure)
- The CI workflow and permission configs (rules that can be bypassed or that grant too much)
- Agent instructions or skills that could lead an agent to an unsafe action, including prompt-injection paths through `brain/`

## Supported versions

Only the latest minor release receives fixes. Projects should update with `scripts/gr/sync.sh`.

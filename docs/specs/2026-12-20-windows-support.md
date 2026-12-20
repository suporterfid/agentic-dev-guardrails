# Spec: Windows support and third-audit fixes (1.3.0)

- Level: L3 (scripts, CI, permissions, install docs) — Owner: suporterfid — Date: 2026-12-20
- Privacy: no personal data

## Goal
A developer on native Windows (Git Bash) installs, checks and updates the kit, and the same commit passes on Linux; the open findings of the third audit (base 8bec9ae) are fixed before the v1.3.0 tag.

## Out of scope
- Running the scripts without Bash (PowerShell ports).
- Changing branch protection or recording a human review: only people can do that (R1).

## Acceptance criteria
- [x] AC1 Given Git for Windows defaults, when the kit is installed and committed, then drift-check passes on LF and CRLF clones (windows.test.sh)
- [x] AC2 Claude Code finds the `gr-*` skills in a Windows clone: real files, covered by drift-check (windows.test.sh)
- [x] AC3 A second sync changes nothing; old links become copies (windows.test.sh, sync.test.sh)
- [x] AC4 CI and check.sh work when scripts lost the executable bit (check.test.sh, workflow.test.sh)
- [x] AC5 Claude Code denies the PowerShell tool (permissions.test.sh)
- [x] AC6 `GR_STRICT=1` with no project step prints `RESULT: FAIL` and the reason, and exits 1 (check.test.sh)
- [x] AC7 The practice block in README and guide runs as written; both show the same commands (quickstart.test.sh)
- [x] AC8 The documented tag check fails when the tag is missing (quickstart.test.sh)
- [x] AC10 Sync never changes or baselines a project's own files, even when named `gr-*` (windows.test.sh)
- [x] AC11 Third audit, docs and CI: opening per audience, new files visible in review, hand-migrated files listed, CI warning without `.gr/checks.sh`, release checklist (workflow.test.sh for the warning; the rest by reading)
- [ ] AC9 External-context recipe shown in two agents — partial: Claude Code only; Codex had no usable model on the test machine

## UX: n/a

## Risks and assumptions
- Git Bash is required on Windows. Skill copies duplicate files; tests and drift-check keep them equal.

## Links
- ADR: docs/adr/0003-windows-support.md · Audit: third audit, 2026-12-20 (provided by the owner)

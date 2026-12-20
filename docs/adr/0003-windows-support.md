# ADR 0003 — Native Windows support through Git Bash

Date: 2026-12-20 · Status: option A chosen by the owner (suporterfid) — L3 pending independent review (see ADR 0004) · Level: L3

## Context
On Windows 11 with Git for Windows, files were checked out with CRLF, so an install committed there failed `drift-check`
on an LF clone and the scripts did not run in WSL. `.claude/skills` links became text files, so Claude Code did not see the
skills. Scripts were committed without the executable bit. `Bash(...)` permission rules do not cover Claude Code's
PowerShell tool (per its documentation).

## Options
| Option | Works without setup | Cost | Reversible |
| --- | --- | --- | --- |
| A. Skill copies, LF forced by `.gitattributes`, Git Bash required | yes, every OS | duplicated skill files | yes |
| B. Keep links | no: Developer Mode + `core.symlinks` per person | support effort | yes |
| C. WSL only | no native Windows | least work | yes |

## Decision
Option A. Also:
- sync.sh writes managed files with LF and a manifest that is identical on every OS; drift-check covers the skill copies.
- CI and check.sh call scripts with `bash`, so a lost executable bit does not break them.
- Claude Code denies the PowerShell tool: one shell, one set of rules. Equivalent `PowerShell(...)` rules were rejected
  because, per the documentation, they can turn the tool on where it is off today.
- A source-only workflow runs the tests on `windows-latest`.

## Consequences
- The target's `.gitattributes` gains nine lines. Projects installed before 1.3.0 get copies when
  they update with the 1.3.0 script (their old sync.sh does not have the new steps).
- Teams that want the PowerShell tool must remove the rule and write their own; that is an L3 change.
- The `windows` check is not required by branch protection until the owner adds it.

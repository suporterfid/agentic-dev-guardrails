---
id: bug-20261220-windows-install-drift
type: bug
status: done
date: 2026-12-20
tags: [windows, sync, drift, crlf]
related: [docs/adr/0003-windows-support.md, docs/specs/2026-12-20-windows-support.md]
summary: Windows installs failed drift-check on Linux: CRLF checkout, links as text, lost exec bit
---
## Context
Git for Windows checks text out with CRLF and links as text files. Checksums written on Windows did not match an LF clone, `.claude/skills` was invisible to Claude Code, and scripts lost the executable bit.

## Outcome / decision
LF forced by .gitattributes, skill copies in the drift baseline, scripts called with `bash`. Regression test: tests/gr/windows.test.sh. Lesson: simulate the other OS with Git options in a temp repo, and also run on the real one.

## Next step
none

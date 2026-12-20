@AGENTS.md

## Claude Code specifics
- Skills are mirrored in `.claude/skills/` (links to `.agents/skills/`).
- The SessionStart hook already loads brain/INDEX.md; don't read it again.
- Run `gr-review` in a subagent so the review has a fresh context.
- `.claude/settings.json` enforces R2/R3; never ask to bypass it.

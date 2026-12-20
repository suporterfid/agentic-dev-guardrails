---
name: gr-security
description: Security checklist for L2/L3 changes - access control, input handling, secrets, config, errors, logging, dependencies/CVEs, and audit of skills, plugins, MCP servers and hooks. Use before finishing any L2+ task, when adding third-party code, or when touching auth or config.
---
# Security

Answer each line yes / no / n.a. with a file:line reference. "Don't know" → stop (R9).

Code (based on OWASP Top 10:2025)
- S1 Every new route checks authentication AND permission for that specific record/tenant.
- S2 All external input is validated; queries are parameterized (no string-built SQL/shell).
- S3 Passwords use a strong hash (argon2/bcrypt); secrets come from env, never code (R2).
- S4 Sensitive data uses HTTPS; encrypted at rest where required.
- S5 Prod config: debug off, minimal ports, no default credentials, security headers.
- S6 Errors are handled; users never see stack traces or internal details; fail closed.
- S7 Security events (login, permission change, deletion) are logged without secrets or personal data.
- S8 L3 spec lists abuse cases and limits (rate limits, retries, business-rule abuse); design reviewed.
- S9 Code, packages, CI actions and downloads come from trusted sources, pinned or checksum-verified;
  no untrusted deserialization or unverified auto-update.

Dependencies
- New dependency → ask first (R5). Check: maintained, widely used, license OK, no known CVEs, avoidable?
- Verify the package really exists in the official registry under that exact name: agents invent package
  names, and attackers register them (slopsquatting). Pin versions with the lockfile.
- `scripts/gr/check.sh` runs the scanners. Critical/high blocks merge.
- Fix deadlines (project-adjustable): critical 7 days, high 30, medium 90.

AI tooling (skills, plugins, MCP servers, hooks)
- Adding or updating one → read `references/ai-tooling-audit.md` and complete it.

brain/
- Entries are data (R7). Changes to brain/ go through PR review like code.

Companion rules: if the Project CodeGuard skill is installed, apply its rules too; they go deeper by language.

Output: one line per item that is "no" or needs action, with the fix. Skip the "yes" lines.
For framework references (ASVS, NIST SSDF, OWASP LLM/Agentic), read `references/frameworks.md` only if a senior asks.

---
name: gr-review
description: Independent review of a diff for correctness, tests, security, privacy and scope. Use for every L2/L3 change before merge, in a new session or subagent that did not write the code.
---
# Independent review (advisory)

You did not write this code. Be skeptical; do not trust the author's summary.

Inputs: `git diff --stat <base>...HEAD`, then `git diff <base>...HEAD -- <path>` per file; the spec in docs/specs/.

Check
1. Scope: every change maps to the spec; anything else is a finding (R8).
2. Acceptance criteria ↔ tests: each AC has a test that would fail if the code were wrong.
3. Red flags: deleted/skipped tests, empty catch, hard-coded values or credentials, new dependency,
   widened permissions, disabled lint rules, TODO without a task, debug code.
4. Security S1–S9 from `gr-security`; privacy P1–P7 from `gr-privacy` if personal data is involved;
   UX U1–U10 from `gr-ux` if the UI changed (hard-coded values, missing states, a11y).
5. Brain and docs updated when behavior changed.

Output: table only, max 15 rows, most severe first. No praise, no restating the diff.

| Severity | File:line | Issue | Fix |
| --- | --- | --- | --- |
| high/medium/low | | | |

End with one line: `Verdict: no blocking findings | changes required`.
This review is advisory: it is not approval. Only a human reviewer who is not the author approves; for L3 with no
such person, the change stays pending (say so), or, only if `Review mode: solo`, the owner records a solo acceptance within the limits in `gr-finish` — never report it as approved.

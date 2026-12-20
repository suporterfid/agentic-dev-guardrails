# Frameworks behind the checklist (for seniors)

| Framework | Use |
| --- | --- |
| NIST SSDF (SP 800-218 v1.1; v1.2 draft Dec 2025) | Process: Prepare (PO), Protect (PS), Produce (PW), Respond (RV) |
| OWASP Top 10:2025 | Baseline web risks; S1 A01/A07 · S2 A05 · S3 A04/A07 · S4 A04 · S5 A02 · S6 A10 · S7 A09 · S8 A06 · S9 A08 · Dependencies A03 |
| OWASP ASVS (level 2 for SaaS) | Verifiable requirements for reviews and audits |
| OWASP API Security Top 10 | Every exposed API |
| OWASP Top 10 for LLM Applications | Products that call LLMs |
| OWASP Top 10 for Agentic Applications 2026 | The agents in this workflow and agents inside the product |
| OpenSSF Security-Focused Guide for AI Code Assistant Instructions | Style of these rules: concise, specific, actionable; locked dependency versions |
| Project CodeGuard (CoSAI / OASIS) | Optional companion skill with language-specific secure-coding rules |
| Spracklen et al., "We Have a Package for You!" (USENIX Security 2025) | Evidence for package hallucination: 19.7% of generated package names did not exist |

Recurring audits: CVE scan weekly (CI schedule), exceptions reviewed monthly, AI tooling inventory monthly.

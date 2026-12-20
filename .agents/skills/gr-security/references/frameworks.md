# Frameworks behind the checklist (for seniors)

| Framework | Use |
| --- | --- |
| NIST SSDF (SP 800-218 v1.1; v1.2 draft Dec 2025) | Process: Prepare (PO), Protect (PS), Produce (PW), Respond (RV) |
| OWASP Top 10:2025 | Baseline web risks; S1–S7 map to A01, A02, A03, A04, A05, A09, A10 |
| OWASP ASVS (level 2 for SaaS) | Verifiable requirements for reviews and audits |
| OWASP API Security Top 10 | Every exposed API |
| OWASP Top 10 for LLM Applications | Products that call LLMs |
| OWASP Top 10 for Agentic Applications 2026 | The agents in this workflow and agents inside the product |
| OpenSSF Security-Focused Guide for AI Code Assistant Instructions | Style of these rules: concise, specific, actionable; locked dependency versions |
| Project CodeGuard (CoSAI / OASIS) | Optional companion skill with language-specific secure-coding rules |
| Spracklen et al., "We Have a Package for You!" (USENIX Security 2025) | Evidence for package hallucination: 19.7% of generated package names did not exist |

Recurring audits: CVE scan weekly (CI schedule), exceptions reviewed monthly, AI tooling inventory monthly.

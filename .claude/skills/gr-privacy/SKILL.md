---
name: gr-privacy
description: LGPD/GDPR triage and developer controls. Use when a task collects, shows, stores, logs, exports or deletes personal data (name, email, CPF, phone, address, IP, location, photo), sends data to an external API or AI service, or on any data-leak or privacy question.
---
# Privacy (LGPD / GDPR)

Triage — write the result as the `Privacy:` line of the spec:
1. Does the task touch personal data? (LGPD: people in Brazil; GDPR: people in the EU)
2. Is any of it sensitive (health, biometrics, religion, ethnicity) or about children?
3. Does it leave the system (external API, AI service, another country)?

All "no" → `Privacy: no personal data` and continue.
Any "yes" → task is L3; tell the human to involve the senior/DPO; apply the rules:

- P1 Collect only fields the feature uses.
- P2 Mask personal data in logs (`j***@mail.com`); never log whole user objects.
- P3 Fake data in dev/test (R6); never copy prod databases locally.
- P4 Support export, correction and deletion of one person's data, including replicas and backups.
- P5 Define retention and implement purge/anonymization jobs with tests.
- P6 Never send personal data to an LLM or external API without the senior's approval.
- P7 Record what data, purpose, location and retention in `docs/privacy/ropa.md` (senior completes legal basis).

Project-level (senior/DPO owns, agent may draft): ROPA, legal basis per purpose, RIPD/DPIA for high risk,
processor contracts (DPA), international transfer mechanism, audit before first launch and every 6 months.

Possible leak → stop, preserve evidence, tell the senior now. LGPD: notify ANPD and data subjects within
3 business days when there is relevant risk or harm (ANPD Res. 15/2024; small agents may have different
rules, Res. 2/2022). GDPR: authority within 72 hours. The agent never decides legal basis or notification.

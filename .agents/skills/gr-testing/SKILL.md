---
name: gr-testing
description: Choose and write tests for any code change - unit, integration, e2e, regression, tenant isolation. Use when writing or changing code, fixing a bug, or when tests fail.
---
# Testing

| Type | Tests | Required for |
| --- | --- | --- |
| Unit | One function, no DB/network | Every new business rule |
| Integration | Code + real DB/queue/API (containers) | Every DB or external call |
| E2E | User flow end to end | Core flows: login, signup, checkout |
| Regression | A fixed bug stays fixed | Every bug fix (write it first, see it fail) |
| Tenant isolation | Tenant A can't read tenant B (expect 403/404) | Every new endpoint in multi-tenant apps |

Rules
- One acceptance criterion → ≥1 test, named after it (`AC1_rejects_invalid_email`).
- A test must fail when the code is wrong. Assert behavior, not implementation.
- Fake data only (R6). No sleeps, no order dependence. A flaky test is a bug.
- Never delete, skip or loosen a test to go green (R4). Ask instead.
- Run the narrowest scope first (single file/test), full suite once via `scripts/gr/check.sh`.
- Coverage target: 80% on business rules (project-adjustable). Coverage ≠ quality.

On failure: read the failing assertion and the last lines of `.gr/logs/<step>.log`; don't paste whole logs.

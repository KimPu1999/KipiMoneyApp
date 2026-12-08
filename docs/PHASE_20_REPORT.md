# Phase 20 security audit report

## Scope and evidence

The audit covered the checked-in Flutter client, local SQLite schema, PIN/security code, backup flow, sync queue, subscription policy, admin-web shell, CI workflow, package manifests, and phase documentation. There is no Android project, Laravel backend, PostgreSQL migration set, or deployed service to test. Flutter and Dart executables are unavailable, so runtime tests and builds were not executed.

## Remediated findings

- **SEC-20-001 — Medium — Backup payload disclosure in UI.** The backup page rendered the entire plaintext financial snapshot as selectable text. The UI now exposes only record count and SHA-256 digest metadata. Encrypted portable backup remains unavailable and documented.
- **SEC-20-002 — Medium — Backup schema-version drift.** The database had advanced to schema version 6 while backup envelopes and verification still required version 5. Snapshot generation and verification now use the shared schema version 6 constant.

## Confirmed residual risks

- **High — Local database is not encrypted.** The app uses ordinary SQLite and contains financial records. SQLCipher/Keystore integration is not present.
- **High — No backend security boundary exists.** Sanctum, dataset isolation, server authorization, admin MFA/RBAC, billing verification, and cloud storage are not implemented in this checkout.
- **Medium — Backup portability and restore are absent.** No encrypted export, secure file handoff, staged restore, rollback, or recovery drill exists.
- **Medium — CI is not independently reproducible here.** The workflow references Flutter actions but cannot be executed in this environment; dependencies are not installed and the web lockfile is absent.

## Verification

`git diff --check` passed. Flutter analyzer, Flutter tests, Android build, backend tests, dependency audit, SAST, DAST, Playwright, and PostgreSQL concurrency tests are **Not Executed**. No formal compliance, penetration-test, or production-readiness claim is made.

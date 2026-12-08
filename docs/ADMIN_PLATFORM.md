# Phase 18 administration boundary

The repository now contains an `admin-web/` React and TypeScript frontend foundation. It uses a versioned, authenticated-by-cookie request to `GET /api/admin/v1/overview`, validates the response at runtime, and shows explicit unavailable states when the API is missing or unauthenticated. It never displays fabricated operational or financial metrics.

The shell includes responsive navigation, persisted sidebar state, light/dark preference, status cards, and a refresh action. It is intentionally transport-compatible with a future Laravel admin API but is not a substitute for that API.

## Required server boundary

The missing server must provide administrator bootstrap, password authentication, mandatory MFA, session revocation, server-side RBAC, dataset-scoped privacy controls, audit logging, rate limiting, and the admin endpoint family. Administrators must receive metadata and operational telemetry by default—not private financial records. Any support access to user data requires explicit, audited, least-privilege authorization.

No administrator credentials, MFA secrets, user records, or cloud metrics are present in this repository.

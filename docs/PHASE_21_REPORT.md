# Phase 21 performance report

## Audit result

This checkout contains a local Flutter/sqflite client, not the Laravel/PostgreSQL/Redis services described by the brief. Flutter and Dart are unavailable, so no device frame profile, benchmark, API latency, database query plan, or load-test measurement could be collected. Claims below are code-level optimizations, not measured SLO results.

## Implemented optimizations

- Removed the unconditional SQLite open from `main()` and `bootstrap()`, allowing the lock/onboarding UI to render without waiting for migrations.
- Added schema version 7 migration indexes for live transaction lookup by profile/currency/date and profile/account.
- Replaced account balance calculation that loaded and repeatedly filtered every transaction in Dart with one grouped SQL aggregate query.
- Replaced report-wide transaction materialization and a second full-ledger scan with grouped totals, grouped expense categories, and grouped account movements.
- Preserved the backup schema marker at the current database version and updated its regression fixture.

## Remaining limitations

There is no backend, PostgreSQL schema, Redis configuration, Android project, attachment pipeline, cloud sync transport, or admin performance endpoint to optimize or benchmark. Transaction and report screens still need product-level pagination/virtualization for very large datasets. Encrypted SQLite is still unavailable.

## Verification status

`git diff --check` is the only executable verification completed. Flutter analyzer/tests, migration execution, DevTools profiling, APK build, SQL query plans, backend load tests, and admin Web Vitals are **Not Executed** because the required SDKs/services are unavailable.

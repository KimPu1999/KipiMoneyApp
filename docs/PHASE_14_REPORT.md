# Phase 14 Report

## Delivered

- Added database version 4 migration with `custom_financial_events`.
- Added unified calendar event projection for ledger transactions, recurring occurrences, savings-goal target dates, and custom events.
- Added actual/expected/planning status distinctions and stable source-prefixed event IDs.
- Added monthly calendar grid, month navigation, selected-day agenda, currency filter, period summaries, and custom event creation.
- Added calendar accounting and notification-policy documentation.
- Added calendar unit tests for refund-aware summaries and event identity.

## Verification

`git diff --check` was run. Flutter and Dart are unavailable, so analyzer, tests, migration execution, Android notification verification, screenshots, and Android builds are blocked and not reported as passed.

## Not implemented

Weekly/yearly calendar views, notification center, Android local notifications, background scheduling, quiet hours, snooze/reconciliation, authenticated notification deep links, payment reminders, PDF/CSV calendar exports, and full localization remain future work.

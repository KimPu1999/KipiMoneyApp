# Recurring Transactions

Phase 12 adds a shared recurring-plan foundation for salary, income, bills, subscriptions, and other repeating income/expense expectations.

The workflow is deliberately split:

1. A plan creates expected occurrences only.
2. Occurrences can be reviewed on the recurring screen.
3. Manual confirmation creates exactly one ordinary ledger transaction and links it to the occurrence.

Supported frequencies are daily, weekly, monthly, and yearly. Monthly schedules preserve their anchor day and use the last day of shorter months. Generation is idempotent through a unique `(plan_id, scheduled_date)` constraint.

Routes: `/recurring` and `/recurring/new`.

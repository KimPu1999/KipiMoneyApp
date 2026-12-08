# Financial Calendar

Phase 14 adds a SQLite-backed monthly calendar and selected-day agenda. It projects actual ledger transactions, unconfirmed recurring occurrences, saving-goal target dates, and user-created custom reminders into one read model.

Actual events are labeled separately from expected and planning events. Calendar projections never create transactions, change balances, or confirm recurring payments. A recurring occurrence remains expected until the existing recurring confirmation flow is used.

The calendar uses local calendar dates, correct month lengths, and stable source-prefixed identities such as `transaction:<id>`, `occurrence:<id>`, and `goal:<id>`.

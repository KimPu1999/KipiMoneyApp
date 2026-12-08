# Dashboard financial calculations

Balances use account opening balances plus valid income minus valid expenses. Deleted transactions are excluded. Opening balances and estimated preferences are not income. Income and expense summaries are period-scoped; balances are current account values. Currency totals remain grouped by currency and are never added across exchange rates that do not exist.

This phase treats internal transfers as balance-neutral for consolidated totals and excludes them from income/expense summaries. Archived accounts are excluded from the current wallet balance query; this policy must be revisited when account archival semantics are completed.

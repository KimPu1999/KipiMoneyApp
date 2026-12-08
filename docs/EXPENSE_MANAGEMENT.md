# Expense management

Phase 07 adds a local SQLite-backed expense overview and Add Expense form. Actual expenses are authoritative `transactions` rows with `type = expense`; the account balance service remains the single ledger. The form validates active profile ownership, active expense categories, non-archived accounts and exact positive currency amounts.

Refund rows use the reserved `expense_refund` type in the listing/balance foundation, but a refund editor and linked refund constraints are not yet exposed.

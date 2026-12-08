# Savings Allocations

Allocation and release writes run in SQLite transactions. Each event has a unique operation identifier. Before an allocation is written, the service recalculates the wallet balance and all active reservations inside the same transaction, preventing the basic multi-goal double-reservation case.

If a later expense reduces a backing wallet below its reservations, the ledger remains valid and the reservation projection becomes underfunded. This slice preserves the events; a future funding-status view will expose account-level shortfall details.

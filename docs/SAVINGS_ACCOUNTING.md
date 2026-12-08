# Savings Accounting

Savings use reservation accounting. An allocation reserves existing wallet capacity without changing the wallet balance. A release removes that reservation without changing the wallet balance.

```text
allocated = allocation events - release events
remaining target = max(0, target - allocated)
progress = allocated / target
unallocated wallet funds = current wallet balance - active reservations
```

Only integer minor units are stored. Currencies are never combined. Asset wallets may be cash, bank, mobile wallet, savings, or prepaid card accounts. Credit-card and liability accounts are rejected.

The existing transaction ledger remains authoritative for wallet balances. Goal events are not ordinary income or expenses.

# Saving Goals

Phase 11 adds local saving goals backed by explicit allocation and release events. Goals are targets over existing wallet funds; they are not extra assets, income, or expenses.

Supported in this slice:

- goal creation with type, currency, target, priority, and optional date;
- optional initial allocation;
- contribution and release operations;
- multiple goals sharing a wallet;
- matching-currency and eligible-wallet validation;
- active-wallet reservation checks;
- progress and remaining-target display.

The authenticated routes are `/savings`, `/savings/goals/new`, and `/savings/goals/:id`.

Saving plans, milestones, emergency-fund calculation, transfer-funded operations, editing, archive/restore, and exports remain planned extensions.

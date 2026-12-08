# Budget Management

Phase 10 introduces a local planning layer for spending limits. A budget is stored as JSON under the existing `app_settings` key `budgets_json`; it is intentionally separate from the authoritative `transactions` table.

The current flow supports:

- naming a budget and assigning a positive currency limit;
- a monthly date window (represented internally as an explicit start/end range);
- live consumption from non-deleted `expense` and `expense_refund` transactions;
- progress, remaining amount, and over-budget state in the Budgets screen;
- MMK, USD, EUR, SGD, and THB display currencies.

The `/budgets` and `/budgets/new` routes are available inside the authenticated shell. Creating a budget never inserts, updates, or deletes a financial transaction.

## Deliberate scope

This phase slice does not yet provide category or wallet scopes, custom period pickers, rollover, alert scheduling, recurring budget templates, shared budgets, or budget deletion/editing. These require additional product and persistence decisions before implementation.

The JSON settings representation is a compatibility-first interim store. A future schema migration should promote budgets to a dedicated table with indexes and stable foreign-key relationships.

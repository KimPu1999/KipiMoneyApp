# Budget Accounting Rules

Budgets are planning projections, not ledger accounts.

For a budget period and currency:

```text
gross spending = sum(expense.amount_minor)
refunds        = sum(expense_refund.amount_minor)
net spending   = gross spending - refunds
remaining      = budget limit - net spending
overspent      = max(0, -remaining)
utilization    = net spending / budget limit
```

Only transactions matching the budget currency, profile, date window, and `deleted_at IS NULL` are included. Refunds reduce consumption but cannot make the budget limit larger than its configured value. Amounts remain integer minor units and are never calculated with floating-point currency values.

Budgets do not affect account balances, dashboard net worth, income totals, or transaction history. They are read-only consumers of the existing ledger.

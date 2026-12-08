# Financial Reports

The reports screen reads the authoritative `transactions`, `accounts`, `categories`, and `profiles` tables. It supports this month, last month, this year, all time, and a single currency scope at a time.

The report distinguishes:

- recorded income;
- gross expenses;
- expense refunds;
- net cash flow (`income + refunds - expenses`);
- current account balance;
- assets and liabilities;
- category expense totals.

Opening balances contribute to current balance and assets, but never to period income. Expected recurring occurrences, budgets, saving allocations, and planned values are not counted as actual financial activity.

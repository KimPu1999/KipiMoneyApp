# Recurring Accounting Rules

Recurring templates and expected occurrences do not affect balances. A confirmed income occurrence inserts an `income` transaction; a confirmed bill, subscription, or expense occurrence inserts an `expense` transaction. No transaction is posted before confirmation.

The existing transaction ledger remains authoritative. Amounts use integer minor units and the linked account currency. Deleted transactions remain excluded by the existing account and analytics services.

Transfer-funded, partial-payment, credit-card repayment, and savings-plan posting require operation services that are not present in the current repository and are not represented as implemented here.

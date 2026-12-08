# Database

`kipi_money.sqlite` uses schema version 1 with profiles, accounts, categories, transactions and app_settings. Financial records use positive integer `amount_minor`; a transaction's type determines whether it increases or decreases an account. Deleted records are intended to be soft-deleted. The schema enables foreign keys and indexes transaction lookup fields.

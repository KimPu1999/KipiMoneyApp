# Encryption status

Actual SQLite encryption is **not enabled** in this repository. The existing database is ordinary SQLite and must not be described as encrypted. The PIN currently protects access to the app through secure-storage metadata; it does not encrypt the database.

Before enabling encryption, select and verify a maintained SQLCipher/SQLite3MultipleCiphers runtime, generate a random 256-bit database key, protect it with a versioned PIN/device envelope, migrate the plaintext database crash-safely, verify row counts and balances, and retain a recoverable source until verification succeeds.

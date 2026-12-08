# Security architecture

Phase 04 introduces an in-memory `AuthStatus` state machine, secure-storage-backed PIN metadata, PBKDF2-HMAC-SHA256 PIN derivation with a 128-bit random salt, persistent failed-attempt cooldowns, lifecycle locking, and a protected application shell. Plaintext PINs are never persisted or logged.

The PIN verifier is separate from the financial SQLite database. The current implementation does not release a database encryption key, does not use biometric cryptographic binding, and does not claim encrypted-at-rest protection.

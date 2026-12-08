# Backup and Recovery

Phase 15 adds a logical snapshot foundation. A snapshot reads the current relational tables inside one SQLite transaction, creates a versioned JSON envelope, calculates a SHA-256 digest over its data payload, and records verified metadata in `backup_history` within the same transaction. The envelope schema version tracks the local database schema version.

The snapshot includes profiles, accounts, categories, transactions, settings, savings, recurring records, and calendar events. Attachment count is currently zero because the repository has no attachment storage implementation.

Snapshots are not yet published through Android's Storage Access Framework and are not encrypted. The generated payload is therefore diagnostic/local only and must not be treated as a portable protected backup. The UI shows only verification metadata and never renders the plaintext payload. No restore commit operation is exposed.

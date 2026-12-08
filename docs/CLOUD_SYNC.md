# Cloud synchronization boundary

Kipi Money remains fully usable offline. Local financial mutations can be placed in the durable `sync_operations` queue, but an operation remains pending until a real authenticated server returns durable confirmation.

The intended server contract is versioned under `/api/v1` and must provide dataset ownership, idempotent operation IDs, bounded push/pull batches, server revisions, tombstones, and conflict records. This repository does not currently contain that Laravel service, so no cloud upload or download is enabled.

Only HTTPS endpoints are accepted by `SyncEndpointConfig`; localhost, `127.0.0.1`, and `::1` are allowed for development. Tokens and passwords must be supplied by a future secure authentication layer and must never be persisted in the sync payload queue.

# Billing architecture

The mobile client has a typed catalog and entitlement boundary, but production billing is disabled. A future billing adapter must load actual Google Play product details, create a server-side purchase intent, submit the purchase token only over an authenticated connection, and wait for server verification before updating entitlements.

The personal financial ledger is separate from billing. A subscription purchase must never create an income, expense, transfer, or recurring financial record.

The server remains authoritative for purchase state, acknowledgement, renewals, grace periods, refunds, revocations, offers, quotas, and device limits. The client may cache a bounded, signed entitlement snapshot for offline UI continuity, but cloud operations require online server authorization.

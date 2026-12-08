# Subscription and entitlement boundary

Kipi Money currently defaults to the Free plan. Existing local bookkeeping, security, recovery, export, localization, and offline features are not paywalled.

The subscription domain contains a typed plan/state model, configurable Google Play product mappings, and a conservative entitlement policy. Premium access is never granted by a client-supplied price, expiry, purchase token, or status. A future server must verify Google Play purchases and return an authenticated entitlement snapshot before premium features can be enabled.

Production billing is disabled until all of the following exist and are verified:

- Android application and signing configuration.
- Google Play product/base-plan/offer catalog.
- Maintained Flutter billing dependency compatible with the project SDK.
- Laravel purchase-verification endpoint.
- Google Play Developer API credentials held only by the server.
- PostgreSQL purchase, verification, entitlement, and billing-event records.
- Restore, pending, cancellation, grace-period, expiry, refund, and acknowledgement handling.

Illustrative product identifiers and prices from the brief are not encoded as production values.

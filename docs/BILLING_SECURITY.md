# Billing security boundary

Purchase tokens, service-account credentials, Google Play Developer API responses, and account identifiers must not be logged or committed. Purchase ownership is derived from the authenticated server account; client-provided price, expiry, plan state, and entitlement booleans are untrusted.

The backend must fingerprint and encrypt stored purchase tokens, enforce idempotency and uniqueness, verify package/product/base-plan identity with Google Play, and persist verification and entitlement changes transactionally. Temporary Google API failures must not revoke a previously verified entitlement.

The current checkout has no backend or Play Console configuration, so no purchase token handling or premium activation is enabled.

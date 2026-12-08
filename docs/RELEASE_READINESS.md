# Release readiness boundary

Phase 25 requires an Android project, reproducible Flutter toolchain, release signing held outside source control, Google Play Console access, verified billing configuration, backend infrastructure, and external policy review. None of those external release authorities are present in this checkout.

The repository includes `tool/release_readiness.sh`, which intentionally fails closed when required local release gates are absent. It does not generate keys, contact Play Console, publish artifacts, change DNS, provision infrastructure, or activate billing.

Before release, an owner must independently verify:

- Android package identity, version, target SDK, release signing, and AAB reproducibility.
- Flutter analyzer/tests and install/upgrade tests on authorized devices.
- Privacy policy, terms, data safety, account deletion, and support URLs.
- Backend HTTPS, authentication, dataset isolation, backups, monitoring, and incident response.
- Google Play product catalog, test purchases, acknowledgement, refunds, and entitlement reconciliation.
- All advertised AI, OCR, family, cloud, and restore features against actual implementation.

Local bookkeeping remains offline and no publication or production mutation is performed by this phase.

# Kipi Money

Offline-first personal finance foundation built with Flutter, Riverpod, GoRouter and a local SQLite database. Phase 02 adds the Kipi Money visual system, responsive shell, animated onboarding/startup, branded balance hero and reusable UI primitives. The app is intentionally local-only: it does not move money, connect to banks, transmit records, or require an API key.

## Run

Install Flutter 3.24.x and a compatible Android SDK, then run `flutter pub get`, `flutter run`, and `flutter test`. On a complete Flutter installation, run `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs` before building.

## Notes

The app seeds one local MMK Cash account and system categories once. Financial values are stored as integer minor units; MMK has zero fractional digits and other supported currencies use two. SQLite is the authoritative local store. Encryption, cloud backup, biometrics and bank connectivity are not implemented in this phase.

Design documentation is in `docs/DESIGN_SYSTEM.md`, `docs/COMPONENT_CATALOG.md`, `docs/ACCESSIBILITY.md` and `docs/PHASE_02_REPORT.md`. Branding SVGs are in `assets/branding/`.

Phase 04 adds a local PIN gate and cooldown policy. Read `docs/PHASE_04_REPORT.md`, `docs/SECURITY_ARCHITECTURE.md` and `docs/ENCRYPTION.md`: SQLite encryption, biometrics and recovery are not enabled yet and must not be inferred from the PIN feature.

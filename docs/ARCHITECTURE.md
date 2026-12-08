# Architecture

The app is feature-first: app bootstrap/theme/router live under `app`, reusable infrastructure under `core`, and UI primitives under `shared`. Riverpod owns dependency access and preference state. SQLite is opened once at startup with foreign keys enabled and idempotent seed data.

The next implementation slice should move transaction repositories and feature screens into explicit data/domain/presentation files while retaining the database contract.

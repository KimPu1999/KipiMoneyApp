# Dashboard architecture

`DashboardAnalyticsService` is the query boundary between SQLite and the dashboard. It produces one immutable `DashboardSnapshot` for a selected period and currency scope. The presentation layer renders that snapshot and never calculates authoritative totals inside widgets.

The current implementation uses parameterized sqflite queries against the existing Phase 01 schema. Future Drift migration should preserve the same snapshot contract and replace the query implementation with typed reactive streams.

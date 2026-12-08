# Notification Policy

The repository currently has no local-notification plugin, Android channel configuration, background scheduler, or notification outbox. Phase 14 therefore implements no OS notification side effects and makes no background-delivery claim.

The calendar's custom events are in-app planning records only. Future notification work must add permission handling, quiet hours, deduplication, authenticated deep links, and reconciliation before scheduling platform notifications.

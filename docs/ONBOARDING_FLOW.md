# Phase 03 onboarding flow

The offline flow is a versioned draft stored in the app's existing preferences store under `onboarding_draft_v1`. The user can resume after a process restart. Steps are welcome, introduction, profile, currency, goal, planning preferences, wallet, privacy, appearance, review and completion.

Completion runs profile and initial-wallet reconciliation inside one SQLite transaction, then marks the legacy-compatible `onboarding_complete` preference. A profile is reused when present. A first account is created only when none exists; an existing account with a non-zero opening balance is not overwritten.

The flow deliberately does not create income transactions from opening balances or planning estimates. Notification scheduling, avatars, live exchange rates, authentication and cloud sync remain future work.

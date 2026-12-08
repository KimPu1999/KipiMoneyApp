# Personalization

Phase 16 adds a single persisted `app_preferences_v1` record in `app_settings`. It currently stores language, theme, text scale, high-contrast preference, reduced-motion preference, and default display currency.

These settings affect presentation only. Changing the display currency does not convert or relabel stored transaction currencies; changing locale does not modify financial records.

The Settings route now opens the functional personalization workspace. Language switching is immediate through `MaterialApp`, and preferences are restored from SQLite when the controller initializes.

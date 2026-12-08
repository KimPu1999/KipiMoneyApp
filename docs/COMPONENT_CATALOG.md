# Component catalog

Reusable UI primitives currently live in `lib/shared/widgets/widgets.dart`:

- `AppCard` — low-elevation rounded surface.
- `CurrencyAmountText` — semantic, high-emphasis money display.
- `AppEmptyState` — consistent empty-state icon and message.
- `QuickActionButton` — accessible 48dp+ action affordance.
- `AppSectionHeader` — section title with optional action.

Theme tokens live in `lib/app/theme`: colors, typography, spacing, radius, motion and the `FinanceColors` extension. New feature widgets should consume these tokens instead of introducing local colors or dimensions.

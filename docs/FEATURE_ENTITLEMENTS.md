# Feature entitlements

Entitlements are modeled as server-issued snapshots rather than a mutable local `isPremium` flag. The Free plan is the default and preserves local bookkeeping, recovery, security, accessibility, and export. Premium features are limited to cloud services and explicitly configured advanced features.

Future grants may come from a verified subscription, trial, authorized promotion, grandfathered access, or an audited manual grant. Overlapping grants must be evaluated deterministically and an expired grant must not remove access provided by another valid grant.

# Category management

Phase 09 adds a profile-scoped category service and workspace. Existing system and custom category IDs remain stable. Custom categories are validated for length and duplicate names within the same income/expense type. Historical transaction references are not rewritten by category creation.

Parent categories, subcategories, tags, merchant mappings, smart rules and bulk classification are not yet implemented because the current schema has no hierarchy or tag tables.

# AI privacy boundary

Offline insights operate on bounded local analytical inputs and use deterministic rules. The app does not upload transaction descriptions, account balances, or pending sync records to an AI provider. Forecasts are estimates, never ledger entries, and are labeled with their method and history length.

A future online assistant must require explicit consent, minimize context, exclude unsynchronized records unless the user approves them, bind requests to an authenticated dataset, validate structured responses, enforce quotas server-side, and never allow model output to authorize financial mutations.

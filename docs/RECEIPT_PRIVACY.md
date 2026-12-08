# Receipt privacy boundary

Receipt images and OCR text can contain names, addresses, payment references, and other sensitive data. The current repository does not store or upload receipt documents. Future capture and OCR implementations must use app-private storage, explicit consent for online processing, bounded file sizes, redacted diagnostics, encryption at rest, and a deletion policy.

OCR extraction is untrusted input. It must never directly create or modify an expense. A user must review merchant, date, currency, amount, category, and account before an atomic ledger write. The original document remains evidence; the ledger remains authoritative.

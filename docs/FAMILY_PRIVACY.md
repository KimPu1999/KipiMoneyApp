# Family finance privacy boundary

Personal and family workspaces must have distinct authoritative dataset IDs. A family invitation is not authorization until authenticated acceptance creates an active membership. Removing a member must revoke future access without deleting their personal workspace or rewriting historical attribution.

Family roles are least-privilege: viewing reports does not imply transaction creation, and transaction creation does not imply member management. Server-side authorization must be enforced for every family financial read, write, sync operation, attachment, export, and backup; client-side role checks are only presentation safeguards.

The current repository has no family cloud service, so no personal data is shared and no family access is enabled.

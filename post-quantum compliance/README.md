# Post-quantum readiness across applications and AI systems

**December 2026 · Proposed engineering standard and 2027 roadmap**

## Decision

Keep the current stack. Start with information that must remain confidential for years and systems trusted to authorize actions across multiple applications. Adopt provider-supported post-quantum cryptography (PQC) as each connection and its clients become ready.

The industry statement from Amazon, Anthropic, Apple, Cloudflare, Google, Microsoft, OpenAI and Oracle signals a coordinated migration. It establishes neither a universal private-sector deadline nor proof that any deployment is covered. Check applicable contracts and sector rules separately. This guide is a planning assessment. No production configuration has been audited.

## Why start now?

There are two different clocks.

- **Confidentiality.** Someone could retain encrypted traffic today and decrypt it later if sufficiently capable quantum computers become available. A family record or financial history could still be sensitive then. Upgrading tomorrow cannot recover copies already collected.
- **Authenticity.** Future systems must still distinguish legitimate software, identities and approvals from forgeries. Start planning early for long-lived signatures, widely trusted issuers and clients that update slowly.

| Dependency | Migration decision |
|---|---|
| RSA and elliptic-curve key establishment | Prioritize hybrid key establishment using classical methods alongside ML-KEM where supported. |
| RSA, ECDSA and EdDSA signatures | Track support for ML-DSA and SLH-DSA in the relevant protocols and verifiers. Plan issuer and verifier changes together. |
| AES-256 storage encryption | Generally retain it. Review how data keys are protected, exchanged, backed up and recovered. |
| Password hashing | Keep modern salted, appropriately costed password hashing. Treat this as a separate control. |

A hybrid TLS connection can protect key establishment while certificates still use classical signatures. Record those properties separately.

## Portfolio priorities

These are suggested review priorities. Raise or lower them according to actual data lifetime, authority, exposure and migration effort. Keep named clients, deployment details and evidence in a private register.

| Review order | System | First decision |
|---|---|---|
| First | Community and family apps | Minimize retained location, attendance and family history. Include mobile traffic, exports and backups. |
| First | Agent orchestration, memory, MCP and evaluation | Map who can authorize actions, what gets persisted and which services must accept a signing change. |
| First | Mortgage leads and financial analytics | Agree on retention, return and deletion with the data owner, including historical transfers and exports. |
| First | Enterprise AI and data warehouses | Assign responsibility across the client, warehouse, model provider and integrations. Include evidence in governance reviews. |
| Next | Surveys, synthetic panels and incentives | Separate identifiers and rewards from responses. Elevate sensitive longitudinal research. Review metadata that could reconnect records. |
| Next | Partner portals, CRM and affiliate tools | Include agreements, payouts, exports and third-party integrations. Elevate financial and identity records. |
| At design time | New consumer and creator platforms | Add migration requirements before selecting identity, mobile and integration dependencies. |
| Routine | Music discovery and personalization | Review account identity, chat retention and mobile upgrade support. |
| Routine | Public marketing sites | Confirm hosting coverage. Classify forms and lead pipelines separately. |

## Where provider coverage ends

Consider a browser reaching a CDN, an application calling a database, and an agent passing selected records to a model. Each connection has its own negotiation, endpoints and owner. A browser connection tells you little about the other two.

| Layer | What to establish |
|---|---|
| Cloudflare and Vercel | Both document PQC capabilities. Distinguish client-to-edge from edge-to-origin coverage, eligible clients and actual use. DNS hosting alone establishes no transport coverage. |
| Supabase | Obtain separate answers for Auth signing, API traffic, direct Postgres connections, functions, storage and backup key protection. Track verifier compatibility. |
| React, mobile clients and Lovable-built apps | Record the deployed host, runtime and supported client versions. Include direct calls that bypass the web host. |
| OpenAI, Anthropic and MCP integrations | Request endpoint-specific transport evidence. Independently review what prompts, responses and traces retain. |
| Snowflake, Google Workspace and other SaaS | Request product-specific scope, dates, exceptions and customer responsibilities. Include exports. |
| GitHub and deployment services | Track release signing, artifact verification and how existing trusted releases will remain verifiable. |

## One standard across the AI architecture

Apply **cryptographic agility** across all six implementation layers. An algorithm or provider change should be possible without rewriting business workflows.

Use this instruction in new project briefs and coding-agent guidance.

> Use maintained platform cryptography and supported protocols. Keep cryptographic policy separate from business logic. Document data lifetime, trust boundaries, key ownership and migration dependencies. Plan compatible key rotation, recovery and rollback. Preserve explicit issuer and algorithm policies. Keep secrets and sensitive payloads out of documentation and logs. Report unknown coverage explicitly.

For agents, preserve permissions, approval requirements and audit history through every migration. A stronger signature still leaves the application responsible for deciding what an agent may do.

## Delivery plan

### First 30 days

- [ ] Assign a portfolio owner and a technical owner per system.
- [ ] Inventory sensitive flows, signing dependencies, archived copies and confidentiality lifetimes.
- [ ] Request dated provider evidence, starting with database, identity and AI services.
- [ ] Choose one long-lived data flow and one shared signing dependency for a pilot.

Allow roughly **20–40 hours for initial planning**. Re-estimate implementation after vendor responses and inventory review.

### Q1 2027

- [ ] Pilot supported upgrades in staging. Confirm compatibility with older mobile clients, background jobs and downstream verifiers.
- [ ] Document rollback, recovery and backup restore outcomes.
- [ ] Reduce unnecessary retention subject to contractual obligations and legal holds.
- [ ] Add the standard to project templates, procurement questions and enterprise AI governance.
- [ ] Assign remaining exceptions an owner, review date and migration trigger.

### Quarterly evidence review

Keep one private record per connection, signature use or stored-key dependency.

| Field | What to capture |
|---|---|
| Scope | System, owner, data class, confidentiality lifetime and dependency |
| Status | Unknown, planned, vendor-supported, verified in deployment, or exception |
| Evidence | Dated source, exact coverage, client limitations and reviewer |
| Next action | Decision, accountable owner, target date and recovery plan |

Report verified coverage against the total number of in-scope dependencies. Show unknowns separately. Count key establishment, signatures and stored-key protection independently. Key rotation alone does not change an algorithm.

## Client advisory opportunity

Offer a focused readiness review alongside AI governance. Deliver a private dependency register, vendor responsibility matrix, prioritized migration backlog and quarterly evidence review. Reserve compliance claims for a defined requirement, scope and supporting evidence.

## Primary references

- [NIST overview and migration rationale](https://www.nist.gov/cybersecurity-and-privacy/what-post-quantum-cryptography)
- [NIST transition guidance, IR 8547](https://csrc.nist.gov/pubs/ir/8547/final)
- [FIPS 203, ML-KEM](https://csrc.nist.gov/pubs/fips/203/final) · [FIPS 204, ML-DSA](https://csrc.nist.gov/pubs/fips/204/final) · [FIPS 205, SLH-DSA](https://csrc.nist.gov/pubs/fips/205/final)
- [Cloudflare origin authentication](https://blog.cloudflare.com/post-quantum-authentication-to-origins/)
- [Vercel post-quantum TLS support](https://vercel.com/changelog/post-quantum-crypto)
- [Supabase JWT signing keys](https://supabase.com/docs/guides/auth/signing-keys)

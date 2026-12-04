# ITM-Onsite Weekly Standup - 9 April 2026

Notes from the ITM-Onsite weekly standup on 9 April 2026. Merged from the Brief and Detailed summaries in `Misc/9th April 2026/` (the on-disk versions, which carry later hand edits over the copies in `files.zip`).

## Summary

- **Compliance repository** - Phase 1 agreed: collate all documents into a central repository, pre-fill known fields from Onsite Live, and let staff manually download and submit. Portal automation comes in Phase 2. Anthony presents to GMs Monday; Angela schedules the working group meeting. ITM to scope Phase 1 within a 4-5 week dev window including a 2 week UAT window.
- **Invoice upload discovery** - 10-day discovery approved for automating invoice uploads into Ariba/Track via a visual (RPA) API. Lily from AR assisting. Also a learning exercise ahead of the compliance portal automation.
- **Infrastructure** - Azure SQL CPU at ~90% (vs 25% on-prem); Brennan to investigate. Missing indexes and shared dev/prod pooling are the likely causes. Mehdi replacing flat tables with views. Kubernetes scaled down to 2 nodes. Power BI Embedded cost cut from ~$6K to ~$2.8K via scheduled A2 to A3 scaling. Old VM to be deleted. Azure AI Foundry to move from US East to Australia East when the intelligent-features work begins.
- **Nexus** - Team to start planning testing and the go-live approach. Anthony reviewing the pre-meeting doc tomorrow.
- **API portal** - Rate limiting, APM integration and subscription key management done. Next: subscription key generation and automatic recognition of the customer code from the key. Unused APIs hidden. Branding follows existing guidelines; portal URL going to marketing (Ellen Penning) for content and styling.
- **POCO approval workflow** - Analysis complete. Change order approvals mirror the existing PR logic (same tiers, dropdowns, audit trail). The email labels it a change request, not a PR. SOW to follow, including Angela's suggested changes.
- **Apply status bug** - The "Assessment Approved" custom status no longer appears in data after a vendor-side change. Vendor suggests "Pending Visibility" instead. Angela to confirm with AR; Deol to share the current status logic from the code.

## Actions

| Action | Owner | When |
|---|---|---|
| Present compliance plan to GMs | Anthony | Monday |
| Schedule compliance working group meeting | Angela | ASAP |
| Scope compliance Phase 1 for 4-5 week delivery | ITM Dev team | This week |
| Formulate invoice discovery SOW | Anthony | Tomorrow / next week |
| Investigate SQL CPU performance with Brennan | Anthony / Mehdi | This week |
| Test flat-table replacement with views | Mehdi | Ongoing |
| Delete old VM | Nahid / team | Imminent |
| Review Nexus go-live planning doc | Anthony | Tomorrow |
| Send API portal URL to marketing (Ellen) | Hasin / Deol | Soon |
| Clarify Apply status issue with AR (Julie) | Angela | This week |
| Follow up Peminda's domain account form | Mehdi | ASAP |

## Detail

### 1. Compliance repository project

**Document collation and architecture.** The team reviewed Hasin's document covering the compliance document types across portals. Anthony suggested converting it to Excel for filtering and scoping. The number of document types, and the variation in content required across customers, was larger than first expected.

Hasin walked through the proposed architecture, which has two stages: **document preparation** and **uploading**. The open question is where documents currently live and how to consolidate them into a central repository.

**Phased approach agreed:**

- **Phase 1 (immediate):** collate all documents into a central compliance repository (likely SharePoint or Azure), pre-fill headers and known fields (for example from service history in Onsite Live), and let branch staff manually download, complete and submit. No portal automation yet.
- **Phase 2:** portal-by-portal automation, starting with simpler portals plus one complex one (Safety Culture was highlighted: high volume, existing API).

**Storage.** Angela asked whether documents are regenerated each time or stored. SharePoint has limitations (especially with photos); Azure was flagged as the likely better home for compiled compliance packs. Caching checks such as rego validations was raised to avoid repeat lookups.

**Next steps.** Anthony presents to GMs on Monday for project-group buy-in. Angela schedules the working group to walk through the plan before a BRD is produced. ITM scopes what fits in a 4-5 week development window, then 2 weeks of UAT, then the next phase. Dev work can run in parallel (for example photo handling separately from Onsite Live record documents).

### 2. Invoice upload - Ariba/Track discovery

Anthony has approval for a **10-day discovery** on automating customer invoice uploads into Ariba and Track with a **visual (RPA-style) API**. Lily from AR will assist. One portal, multiple customer logins, invoices in a consistent format, so relatively simple. It doubles as a learning exercise for visual API automation before the compliance project (which is attachment-based, while invoices involve form-filling). Anthony to share details the following week.

### 3. Infrastructure and performance (Azure / Kubernetes / SQL)

- **CPU:** Azure Managed Instance at ~90% CPU vs ~25% on-prem. Brennan (monitoring partner) to investigate. Possible causes: missing indexes (flagged in AppsBridge and the vehicle timestamp table) and production (env 9) and dev (env 8) pooled on 4-core general-purpose nodes.
- **Flat tables:** Mehdi replacing denormalised flat tables with views, to be tested for performance.
- **Kubernetes:** scaled from 4 machines to 2 (one node with 64 GB RAM); the saving shows on the Azure bill.
- **Power BI Embedded:** the largest Azure cost line. Mehdi scripted a temporary A2 to A3 upgrade between 5-8am daily for report refresh, cutting the monthly cost from ~$6,000 to ~$2,800. Anthony noted that consolidating to 100 Microsoft E5 licences (which include Power BI) at the annual renewal cuts per-user licensing cost significantly.
- **Azure AI Foundry:** provisioned in US East; move to Australia East when intelligent-features work begins.
- **Security / storage:** a previously unrestricted container was removed. Some storage accounts still allow public access (PDF generation, GUID paths as security-by-obscurity). Decision: leave them for now rather than move to token-based expiry, which would be a significant change.
- **VM cleanup:** the old VM is off and migrated; it will now be deleted.

### 4. Nexus - testing and go-live planning

Hasin asked the team to start thinking through how to test Nexus and plan the production rollout. Anthony will review the document shared just before the meeting and continue Nexus planning.

### 5. API Management portal (customer API / OnTrack)

Deol reported progress on the customer-facing API portal:

- Rate limiting policies in place and connected to APM.
- Subscription key management implemented; users will regenerate primary/secondary keys from OnTrack.
- Unused/internal APIs hidden in the developer portal but still managed in API Management.
- **Branding:** use the existing branding guideline and imagery from onsite.com.au. The public portal URL goes to Ellen Penning in marketing for content and styling recommendations.

### 6. POCO approval workflow (Onsite Live)

Hasin confirmed the **POCO (Purchase Order Change Order)** analysis is complete:

- POCO changes in Onsite Live mirror the existing PR approval logic - same dropdown loading, subline type and amount-based approval tiers.
- The approval email identifies it as a **change request**, not a PR.
- Full audit trail, same as PR.
- An SOW will cover Angela's change requirements, with testing to follow.

### 7. Apply / customer onboarding status issue

Angela flagged that the **Apply** workflow (customer onboarding / account creation) worked the previous Wednesday but has since broken. The **"Assessment Approved"** custom status no longer appears in any application data. Deol noted the vendor appears to have changed their status logic: once an application reaches approve/reject it can no longer revert to a custom status. The vendor suggested **"Pending Visibility"** instead. Angela to follow up with Accounts Receivable (Julie) on the intended workflow; Deol to show which status the code currently acts on.

### 8. Miscellaneous

- **Claude usage:** Anthony is trialling Claude Pro and Claude Team. The Team plan allows shared artifact search but behaves slightly differently with PowerPoint files. He encouraged using **Projects** for persistent context and project-specific system prompts.
- **AI industry chat:** brief discussion of Anthropic's revenue growth, multi-agent orchestration, and OpenAI's shift toward consumer use cases.
- **Domain account:** Angela asked Mehdi to follow up with Peminda's manager on the internal approval form for an Onsite domain account, needed for Excel-based analysis access.

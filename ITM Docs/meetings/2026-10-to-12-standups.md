# Stand-ups and sessions, October to December 2026

Action items from Onsite and internal stand-ups. Merged from `Daily Agenda/Email` (Oct 2026), `Daily Agenda/Onsite Standup Items` (10 Nov), `Daily Agenda/Internal Standup Items` (Nov) and `Daily Agenda/Actionable Items` (2 Dec).

## Compliance session recap (Oct 2026)

- **Deol:** add the Equipment Sync toggle to Compliance Packs (auto/manual, with tooltip); require a hire contract before a pack can be published; move document applicability toward equipment-type level and review category exclusions; combined Risk Assessment + Cover Letter option for 3DSS; update the OnTrack Crystal Reports.
- **Hasin:** Postgres VNet/direct connectivity and better TrackUnit hour accuracy; send the On2it deployment plan and coordinate report publishing with Craig and Mehdi.
- **Anthony:** reduce database access from Owner to Contributor; separate offshore and onshore logins.
- **Mehdi:** validate On2it report publishing after the DNS cutover with Craig; remove `db_owner` from SVC accounts and give the ITMagnet SQL user proper permissions; point Onsitelive v1 reports at the correct user.

## Onsite stand-up, 10 Nov 2026

- **Hasin:** present the OnTool plan and analysis on 11 Nov; draft the central operations hub interaction model (email, calls/SMS, sentiment triage, human escalation, authentication) with Deol, Angela and Belal.
- **Anthony:** send the Kofax/Baseplan DLLs and give access to the Kofax development servers; add the 500-hour service scenario to his diagnostic tool; propose a naming convention for vendor/contractor accounts; get email, call and SMS endpoints and volumes from Chris Sargent for the hub MVP.
- **Angela:** send the OnTrack/On2it outage notice (8 PM to 3 AM Sydney), aligned with the 3 AM Citrix reset.
- **Mehdi:** restore the database for the OnTrack/On2it cutover, make the current database read-only during it, and verify the On2it transport packing report for WA scanning afterwards.
- **Deol:** Blob -> Windows agent -> Baseplan file server pipeline for Kofax documents; share the ESG/Compliance user guide once Darren's wording is in; end-to-end AR/AP UI flows for early feedback; run the Onsite Live -> Kubernetes migration on Thursday 12 Nov; fix the POCO email script; hub interaction model; adopt the vendor/contractor account structure.

## Internal stand-up: OnTool (Nov 2026)

Decisions:

- Add calibration and access-restriction warnings.
- Use class-level photos for tool identification.
- Support kits/site boxes with grouped booking and item-level return exceptions.
- Ad hoc transaction reporting instead of emailing/printing every transaction.
- Class/category stocktake filters; OnScan stays the scanning tool.
- Configurable storage locations for larger sites.
- Consumables and high-value tracking deferred from the first rollout.

Actions: Hasin/ITM implement calibration warnings, rejection history and stocktake filters, review the ToolHound photo workflow, propose the RAF-based consumables approach, show Anthony the alternative tracking-chip option, and send the summary and materials. Anthony reviews EXTAG and contacts Craig about consumables. Duy sends the ToolHound summary and training deck.

## Weekly stand-up, 2 Dec 2026

- **Deol:** recheck Paul Faave's historical tracking issue (is the customer filter the cause?); improve the document learning-library UI; use the SVC OnTool API account for Baseplan API access for now; summarise the hub mailbox/workflow scenarios; arrange a joint UAT catch-up once the Kofax replacement is near testing; explore storing statements in Azure with a viewer/printing solution and start putting them there.
- **Hasin:** show Onsite the current OnTool location solution, then review location hierarchy, kit behaviour and remaining ToolHound questions with Yui; ask Yui for a tool-store photo to validate the 3D view; investigate bulk sourcing of tool icons and a matching approach; design how the hub handles shared mailboxes and Microsoft 365 groups (consolidation, licensing, keeping aliases).
- **Anthony:** provide the real bank data and lockbox information for the Kofax replacement.
- **Ongoing:** monitor Postgres vs Cosmos accuracy for another week before shutting Cosmos down; permanent fix for the OnTag/OnTrack save issue; clarify OnTool kit and location behaviour; keep the first hub pilot email-only (voice later).

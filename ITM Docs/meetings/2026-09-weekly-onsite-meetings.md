# Weekly ITM / Onsite meetings, September 2026

Notes and recaps of the weekly meetings with Anthony, Mehdi and Angela in mid to late September 2026. Merged from `Onsite/Onsite Meeting/TMP`, `Week 1 Email` and `Week 1 September 2026 Short Version` (15 to 22 Sep 2026); the short version held two drafts of one recap, merged here.

## Meeting A: discussion and actions

**ESG** on track for production pending Ashleigh's UAT review. Open: ESG under HSE/WHS or its own menu. A user guide and a short knowledge session for Onsite IT before sign-off; a detailed report on ESG invoice processing with LLM agents to follow.

**Compliance** UI shows the full agent trail. Dedupe by make/model/class: one fetch per set, no repeat external calls. Completion and retest by end of week.

**On2it:** like-for-like with the existing form first. **POCO:** Anthony set aside a day to review the build and return a definitive change list. **Nexus:** ITM's clean-up is complete. **VMS boards via OnTrack:** boards span 3 to 4 supplier portals; the idea is an OnTrack console that uses visual AI to drive the right supplier portal in the background, white-labelled. **ApplyEasy:** integration updated for the new API; detailed testing waits for an application in "Assessment Approved" status.

Actions:

- **ITM:** reply to Ashleigh's UAT email and set ESG soft-launch timing; ESG user guide; ESG enablement session after sign-off; finish Compliance UI and retest; SharePoint -> OEM fallback with agent trail and dual error detail; Compliance library screen with make/model/class dedupe; assess relaxing the 3-quote rule with hierarchies intact; On2it like-for-like, with GPS/Cosmos logged as a future enhancement; complete ApplyEasy UAT once an assessment-approved application exists, keeping Prod disabled; share the AI/OCR accuracy report.
- **Anthony:** create the ESG shared mailbox; review POCO and send a consolidated change list (add/edit/delete rules, confirmed-PO coverage); finalise Postgres and On2it approvals; PR-to-Pay rollout specifics given the Nexus reprioritisation; add the white-label VMS/OnTrack concept to the queue with a spec.
- **Angela:** settle ESG naming and menu placement and role naming (ESG Admin vs Onsite Live Admin); get John onto the compliance failure list from the new library screen before go-live.
- **Team:** replan with Nexus as Tier 0.
- **Critical path, not ours to unblock:** ESG shared mailbox (Anthony); ApplyEasy assessment-approved record (Julie).

## Meeting B: recap to Anthony and Mehdi

- **Compliance:** final review and filtering updates under way. Pack Builder stays the main entry point; "My Work" hidden for now. ITM to look at a shared Region/Branch filter across Pack Builder, Equipment and Activity.
- **ESG:** to go live with Compliance, pending Ashleigh's checks. Anthony to provide the updated Baseplan query with cost centres.
- **PR2Pay:** add a switch to disable it now and re-enable later; Hasin to scope and estimate.
- **POCO:** Anthony still reviewing; Marty to review the On2it material.
- **Nexus / OnTool:** the Azure migration needs a shutdown, database migration and test runs to confirm the outage window.
- **Customer API / OnTrack:** future scope includes delivery, fleet, rates and possibly ordering via standardised APIs/MCP.
- **Azure alerts:** Anthony to send the remaining ITM Notify alerts for clean-up.

## Meeting C: short summary

- **On2it:** form complete and connected to SQL9 (UAT); targeting UAT this week, Hasin to give the testing URL; production after UAT and Anthony's QR/report URL updates.
- **Compliance:** overhaul demoed and directionally approved; fully deployed for review the next day; waiting on Anthony's UI review and branch relationship data from Onsite Core.
- **Operator manuals (Genie / JLG):** backend API and script sources both work; deployed as extra sources with the browser method kept as fallback.
- **Foundry token spike:** traced to the vehicle-registration agent repeatedly processing expired items. Key rotated; moving to per-application Managed Identity with usage monitoring and alerting.
- **ESG:** layout on track; walk Ashleigh through the dashboard and her click-through expectations, UAT progress and out-of-scope items.
- **Nexus:** Anthony to fix the remaining screens, update SQL synonyms and finish read/write testing.
- **POCO:** Anthony preparing team-membership screens so Angela can resume testing after leave.
- **Environments:** Test refreshed; SQL9 serves Test and UAT through synonyms, so endpoint switches need no redeploy.
- **QR codes / docket URLs:** to update on Onsite's side before the On2it cutover.
- **UI standardisation:** align older apps at each go-live; only Solo needs colour changes.
- **OCR:** demo at next week's meeting.

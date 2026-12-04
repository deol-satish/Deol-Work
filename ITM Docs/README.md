# ITM Docs

Deol's IT Magnet work notes, moved here on 4 Dec 2026 from the old `source\Github\ITMagnet-Docs` folder and rewritten. Topic folders hold the current material. `archive/` holds finished or dropped work, kept for reference. No passwords, keys or tokens are kept in this repository; [reference/accounts-and-logins.md](reference/accounts-and-logins.md) names the accounts only.

## Index

### standards/
- [onsite-ui-guidelines.md](standards/onsite-ui-guidelines.md) — the May 2026 Onsite visual and UI guide: colour tokens, button, table and title-bar specs, page layouts. The 10 Sep 2026 brand standard has replaced its colours and fonts.
- [onsite-visual-guidelines.html](standards/onsite-visual-guidelines.html) — the same guide as a rendered page (kept as-is).

### processes/
- [local-dev-commands.md](processes/local-dev-commands.md) — first-time setup, plus commands to run and stop the Onsite Live, Finance and Ontrak backends and to reach the UAT agents on AKS.
- [azure-deployments.md](processes/azure-deployments.md) — manual image build, push and kubectl steps for UAT and the Customer API, the production IIS notes, and how to run SQL against the production DB safely.
- [claude-prompts.md](processes/claude-prompts.md) — reusable prompts: the UAT release, the production release, a plain UAT deploy and the ESG truth dataset.

### scripts/ (kept as-is)
- [start-kofax-dev.ps1](scripts/start-kofax-dev.ps1) — opens a three-pane Windows Terminal with the Onsite Live API, the Finance API and the Kofax web app.
- [start-terminals.bat](scripts/start-terminals.bat) — opens Cursor projects, Postman, Spotify and GitHub Desktop.

### reference/
- [accounts-and-logins.md](reference/accounts-and-logins.md) — which account to use for each IT Magnet, Onsite and Kofax system (no secret values).
- [kofax-mailboxes.md](reference/kofax-mailboxes.md) — the 11 Kofax and capture mailboxes and their roles.
- [onsite-azure-vpn.md](reference/onsite-azure-vpn.md) — settings of the Onsite private-peering Azure VPN profile, and where to download it again.
- [azure-retirements-2026.md](reference/azure-retirements-2026.md) — four Azure retirements (CDN Classic, in-process Functions, ContainerLog, ping tests), each with its steps and effort.
- [azure-search-product-index.md](reference/azure-search-product-index.md) — how the PR product search index is built and synced, with three caveats in the sync.
- [auth0-log-stream.md](reference/auth0-log-stream.md) — the Auth0 log-stream webhook into the Framework `AuthenticationLog` table, and how to test it.
- [auth0-authentication-log-list-layout.json](reference/auth0-authentication-log-list-layout.json) — the page layout JSON for that list (kept as-is).
- [certs/OnsiteLiveCompliance.cer](reference/certs/OnsiteLiveCompliance.cer) — the public certificate "OnsiteLive Compliance SharePoint" (May 2026 to May 2028). The private `.pfx` is not in git.

### projects/
- [kofax-ap-ar.md](projects/kofax-ap-ar.md) — Kofax replacement: decisions, how Kofax matches and handles leftover cents, open questions, the on-prem file drop, and a discovery checklist.
- [esg/fuel-submission-changes-2026-10-29.md](projects/esg/fuel-submission-changes-2026-10-29.md) — fuel form, email and training changes agreed with Darren on 29 Oct, with owners.
- [esg/esg-working-notes.md](projects/esg/esg-working-notes.md) — ESG open items, questions for Ashleigh, backlog, conversion-factor lessons, the production checklist and completed items.
- [compliance.md](projects/compliance.md) — documents a pack needs by source, plus open Compliance items.
- [ariba-automation.md](projects/ariba-automation.md) — Ariba invoice automation project overview (Jul 2026), with portal walkthrough notes.
- [poco-uat-findings.md](projects/poco-uat-findings.md) — 11 POCO UAT findings with working notes; items 1 and 10 still open.
- [ontrak-customer-api-apim-review.md](projects/ontrak-customer-api-apim-review.md) — reply to the Nov 2026 APIM security review. Certificate expires 27 Dec 2026.

### meetings/
- [2026-04-09-itm-standup.md](meetings/2026-04-09-itm-standup.md) — ITM stand-up of 9 Apr 2026: summary, actions, detail.
- [2026-04-09-ai-across-data-models.md](meetings/2026-04-09-ai-across-data-models.md) — AI across data models session of 9 Apr 2026, with two diagrams in `assets/`.
- [2026-09-esg-meetings-with-ashleigh-and-darren.md](meetings/2026-09-esg-meetings-with-ashleigh-and-darren.md) — September ESG meetings: the Phase 1 approach and production readiness.
- [2026-09-weekly-onsite-meetings.md](meetings/2026-09-weekly-onsite-meetings.md) — three weekly ITM/Onsite meetings in September 2026.
- [2026-10-to-12-standups.md](meetings/2026-10-to-12-standups.md) — action items from Oct to Dec 2026 stand-ups (Compliance, 10 Nov, OnTool, 2 Dec).

### correspondence/
- [messages-to-darren-and-anthony.md](correspondence/messages-to-darren-and-anthony.md) — drafted and sent messages asking Darren and Anthony for decisions.

### work-log/
- [open-items.md](work-log/open-items.md) — the to-do list for Ontrak, security, Azure cost, platform and admin as of 4 Dec 2026.
- [done-log.md](work-log/done-log.md) — finished work, Sep to Dec 2026, newest first.

### learning/
- [csharp-linq-cheat-sheet.md](learning/csharp-linq-cheat-sheet.md) — 20 LINQ methods with examples. Three wrong results in the original are corrected.
- [csharp-guid-tryparse.md](learning/csharp-guid-tryparse.md) — how `Guid.TryParse` and `out` work.
- [ef-core-migrations.md](learning/ef-core-migrations.md) — EF Core migration commands, the harmless `HostAbortedException`, and fixes for model/database drift.
- [angular-rxjs-basics.md](learning/angular-rxjs-basics.md) — observables, operators, HttpClient and unsubscribing.
- [css-and-tailwind-notes.md](learning/css-and-tailwind-notes.md) — CSS and Tailwind study notes.
- [jwt-and-claims.md](learning/jwt-and-claims.md) — JWT structure, and how OnsiteLiveV2 reads Azure AD claims to sync users to CAC.
- [msal-angular-windows-sso.md](learning/msal-angular-windows-sso.md) — MSAL Angular changes for Windows SSO.
- [itm-framework-v8/README.md](learning/itm-framework-v8/README.md) — the ITM Framework v8: how to add a module, permissions and audits, run steps, and the Task API.
- [itm-framework-v8/work-notes.md](learning/itm-framework-v8/work-notes.md) — Auth0 implementation notes for the framework.
- [onsite-codebase/](learning/onsite-codebase/) — six short notes on the Onsite Live code: MediatR `IMediator`/`ISender`, `IOnFlowDbContext`, AutoMapper update-in-place, PR product search, the Purchase Requisition module map, and the CAC action-list query.

### archive/ (no longer in use)
- [fraud-score/](archive/fraud-score/) — PO fraud-score feature. README covers the rules, design and history; `testing.md` the three test suites; `schema-reference.md` the output columns; an alternative design that was not adopted; SQL in run order, earlier versions in `sql/history/`, test suites in `sql/tests/`; two `.docx` documents kept as-is.
- [quote-validation/README.md](archive/quote-validation/README.md) — the multiple-quote GPT validation: final prompt, how it evolved, input format, examples and lessons.
- [applyeasy/](archive/applyeasy/) — ApplyEasy (CreditorWatch) credit application integration: README, full field mapping, the create-customer SP test, and two redacted sample payloads.
- [ontrak-customer-api/](archive/ontrak-customer-api/) — original Customer API design: endpoints, APIM policies (key redacted), data notes and the OpenAPI JSON.
- [cac/](archive/cac/) — CAC entities, lookups, commands and enums, with an entity sketch.
- [netstar/](archive/netstar/) — NetStar GPS tag trial of Feb 2026: findings, three notebooks (redacted), and one capture with its route map.
- [atlas-iot-tag/](archive/atlas-iot-tag/) — Atlas vehicles poller notebook (token redacted) with a README.
- [auth0-experiments/](archive/auth0-experiments/) — Auth0 custom login page experiments and a test notebook (redacted).
- [fy24-l4s-llm-rnd.md](archive/fy24-l4s-llm-rnd.md) — FY24 R&D core-activity draft on LLMs.

## Where the original files went

Paths are relative to the old `ITMagnet-Docs` folder.

| Original | Now in |
|---|---|
| `Everyday Commands.md` | `processes/local-dev-commands.md` and `processes/claude-prompts.md` |
| `Start Terminals.bat`, `start-kofax-dev.ps1` | `scripts/`, unchanged |
| `Azure/*` (3 files) | `processes/azure-deployments.md` |
| `Credentials/*` (2 files), `.env` | Account names went to `reference/accounts-and-logins.md`. Setup and CAC steps went to `processes/local-dev-commands.md`. Kofax mailboxes and URLs went to `reference/`. Secret values were not brought over. |
| `Current/*` (2 files) | merged into `reference/azure-retirements-2026.md` |
| `Daily Agenda/Daily Agenda.md`, `TP` | merged: `work-log/open-items.md`, `work-log/done-log.md`, and the Kofax and ESG pages |
| `Daily Agenda/Kofax Need to do`, `Kofax Details` | `projects/kofax-ap-ar.md`, `reference/kofax-mailboxes.md`, `projects/ontrak-customer-api-apim-review.md` |
| `Daily Agenda/ESG List`, `Invoice List Items` | merged into `projects/esg/fuel-submission-changes-2026-10-29.md` |
| `Daily Agenda/Old/Things Remaining`, `Old/02102026` | split into `projects/esg/esg-working-notes.md`, `projects/compliance.md`, `processes/claude-prompts.md`, `work-log/done-log.md` |
| `Daily Agenda/Handover List` | `work-log/done-log.md` |
| `Daily Agenda/Email`, `Onsite Standup Items`, `Internal Standup Items`, `Actionable Items` | `meetings/2026-10-to-12-standups.md` |
| `Daily Agenda/Darren Meeting Discussion`, `Email to Darren`, `Questions need to ask Anthony`, `Questions to ASk/Question to Anthony` | `correspondence/messages-to-darren-and-anthony.md` |
| `Daily Agenda/TEMP` | dropped (empty) |
| `Onsite/Compliance_Documents_To_Gather.md` | `projects/compliance.md` |
| `Onsite/Ariba/*` (2 files) | `projects/ariba-automation.md` |
| `Onsite/Imp Onsite UI guideline/*` | `standards/`, with a status note added |
| `Onsite/Onsite Meeting/ESG Mail`, `Week 1 September 2026` | `meetings/2026-09-esg-meetings-with-ashleigh-and-darren.md` |
| `Onsite/Onsite Meeting/TMP`, `Week 1 Email`, `Week 1 September 2026 Short Version` | `meetings/2026-09-weekly-onsite-meetings.md` |
| `Onsite/Onsite_AzurePrivatePeering_VNET.AzureVpnProfile.xml` | described in `reference/onsite-azure-vpn.md`. The file itself is not in git because it holds the gateway secret. |
| `Onsite/OnsiteLiveComplianceCert/` | `.cer` in `reference/certs/`. The `.pfx` (private key) is not in git. |
| `Tasks/POCO List` | `projects/poco-uat-findings.md` |
| `Misc/Tutorials Imp Info/*`, `Misc/C#-LINQ-Tutorial.md`, `Misc/Entity_Framework_*`, `Misc/Successful Update_Database Command.txt`, `Misc/cursor_msal_*`, `Misc/README.md`, `Misc/temp` | `learning/`, plus two files in `reference/` (Azure product search, Auth0) |
| `Misc/auth0 *`, `Misc/system-settings.*.json`, `Misc/Test Auth Header/*`, `Misc/InProgress-custom-login-page-auth0.html` | `reference/auth0-*` and `archive/auth0-experiments/` |
| `Misc/9th April 2026/*` | `meetings/2026-04-09-*` and `meetings/assets/`. The two zips held older copies of the same notes and were dropped. |
| `Misc/NetStar/*` | `archive/netstar/`. One capture and map kept; three near-duplicate captures dropped (their stats are in the README). |
| `Misc/FY24_L4S_LLM_RnD.txt` | `archive/fy24-l4s-llm-rnd.md` |
| `Misc/AE SP/View Test` | `archive/applyeasy/create-customer-sp-test.md` |
| `Misc/Delete/*`, `Onsite/Not Using Currently/Files for Onsite FraudScoreQuery/*`, `FraudScore Validaiton Imp Maybe/*`, `dbo_sp_PO_FraudScore` | `archive/fraud-score/`. One copy of each distinct script; duplicates and superseded drafts were dropped, with their differences summarised in its README. |
| `Onsite/Not Using Currently/Validation Qutoes/*` | `archive/quote-validation/README.md` |
| `Onsite/Not Using Currently/ApplyEasy/*` | `archive/applyeasy/`. Not copied: the real application data dump, the real CreditorWatch example (both hold personal data; their structure is described instead), and `local.settings.json` (secrets; setting names listed). |
| `Onsite/Not Using Currently/Ontrak Customer API/*` | `archive/ontrak-customer-api/`. The four CSV exports and `Test.ipynb` were dropped: they can be regenerated from the procedure and contain customer staff names. Their columns and stats are kept. |
| `Onsite/Not Using Currently/CAC/*` | `archive/cac/` |
| `Onsite/Not Using Currently/atlas iottag.ipynb` | `archive/atlas-iot-tag/` |
| `.gitattributes`, `.vscode/`, `.claude/` | dropped (editor and repo settings of the old folder) |

# ESG: working notes, open items and lessons

The ESG items from the daily agendas that are not in the 29 Oct fuel spec ([fuel-submission-changes-2026-10-29.md](fuel-submission-changes-2026-10-29.md)). Merged from `Daily Agenda/Daily Agenda.md`, `Daily Agenda/TP`, `Daily Agenda/Old/Things Remaining` and `Daily Agenda/Old/02102026` (Oct to Dec 2026). Items marked done in the notes are in [../../work-log/done-log.md](../../work-log/done-log.md). The ESG decisions of record live in the Onsite Live repo's `.brain/`.

## Open (Dec 2026)

- Electricity and water are missing for all non-rental branches.
- Ask Angela about water invoices from Tom Price (branch 1612).
- Branch 1614: Realmark and Water Corporation are the same thing.
- The 34 kL that was "corrected": re-check what the problem was.
- Go through the ESG chat with Ashleigh so every remaining item gets fixed (the ESG Tasks page of 10 Nov tracks the anomaly items).
- Schedule a meeting with Angela about the ESG deployment and tech.
- Check the two UAT transactions marked "needs review" that have no quantity.
- Ask about a branch address lookup.
- UI: make colours and button colours identical across ESG.
- Highlight the source line inside the PDF.

## Questions for Ashleigh

- Is fuel per branch based on individual reports, or on the master/primary branch?
- UAT-06: what does "unsupported quantities cannot enter approved totals" mean?
- Customer-related fuel for future reporting: need examples.

### UAT-06 answers

- The cost-treatment points are checks to verify, not confirmed calculation errors.
- Keep "1 SERVICE" for the spill-kit line unless supporting information or the approved mapping gives a waste quantity.
- Exclude the previous $773.00 balance and its payment from new waste activity and current-period spend.

## Backlog

- Store dockets as well. (Ask Anthony whether we receive dockets from Baseplan.)
- Do invoice-level items need different branches as well?
- Show zero or empty values in the Excel report.
- Use suggested quantities and units and let people review them later.
- Fix the wording of LPG items.
- Keep the record behind an auto-approval.
- Data Explorer export does not work properly for the "As shown" option.
- POCO needs a permission as well.
- Add branch managers and assistant branch managers to the Fuel Submission Tracker.
- Product oil and grease densities: later, expose them to users.
- Ask Anthony about updated invoices.
- Carbon emissions (Phase 2): Sime to provide emission factors; meanwhile use the NGA factors file and replace with Sime's later. Calculate and store emissions when each transaction is processed, map each category to its factor, and include emissions in exports.
- Probably do not change: splitting electricity peak and off-peak into separate transaction rows (one line per usage was suggested).

### Older doubts (Oct 2026)

- Load solar invoices into UAT.
- Make sure reprocessing writes to Audit History.
- Test a lower confidence threshold.
- Compress stored files.
- The biggest water invoice could not recognise daily water usage.
- DevOps bugs: BIN cost wrong in Transaction Details; report and dashboard amounts must match; wrong waste value for cardboard only; wrong unit for "Cash Only"; a few water waste values missing from Transaction Details.

## Conversion factors and reporting categories

- General Tyre Disposal tonnage was not added even though the factor is in the conversion factor table.
- A conversion factor for a specific item must never be overridden by a general factor for that kind of item; general factors must allow exceptions (not apply to every item); all of this configurable in Settings.
- Use the reporting categories exactly as Ashleigh provided them. Do not let Claude shorten or merge them; it makes reconciliation harder.

### Tyres: what would have to change

- Give the tyre factors a real from-unit (EA and its spellings) and take the HV/LV choice from the category rather than a fake unit: `WASTE_TYRES_LV_*` -> LV factor, `WASTE_TYRES_HV*` -> HV factor. That is the only signal on such a line.
- Decide where forklift, telehandler and industrial tyres sit; probably a third factor rather than forcing them into a road-vehicle split.
- Backfill `PlausibleMaxPerDay` for the 74 added categories.
- Reconsider the silent "no unit, take it as the category unit" fallback: on a counted line it turns 2 tyres into 2 tonnes.

## Production rollout checklist (Oct 2026)

Kept because it lists what an ESG/Compliance production release needs:

- Create a production plan, and test everything with production connection strings beforehand.
- New pods for the production Python agent service (it runs in AKS); plan its scaling and its secrets.
- Prepare the production files beforehand and save them in OneDrive.
- Update environment variables and app settings for both frontend and backend.
- Crystal Reports must be in production.
- Production files for Compliance and ESG are stored in the Onsite Live blob storage.
- Take backups on-prem first.

## Completed (Oct to Nov 2026)

- (Nahidur) Cleared UAT data and overrode branch filtering so Ashleigh sees everything for testing; admin roles see all branches.
- (Nahidur) Branch code editable on Baseplan-ingested transactions, including after approval, for admins.
- (Nahidur) Fuel form wording: "File a return" became "Submit fuel data", "Submit return" became "Submit data"; form labelled Scope 1 only.
- (Nahidur) Graph report in the ITM SharePoint matching the Sime reports (two graphs), parameterised for whole of business, region, state or site; testable by Rony. Rony's bugs fixed.
- (Deol) Data Explorer and CSV export gained branch name (beside the code), region and state.
- (Deol) Confidence-score filtering bug in Transactions fixed.
- (Deol) UI: renamed "Runs"; reduced the number of ESG sub-menus.
- Baseplan ingestion scheduled daily, so reviews can be worked through progressively.

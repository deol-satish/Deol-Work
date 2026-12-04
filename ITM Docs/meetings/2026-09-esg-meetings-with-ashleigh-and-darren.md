# ESG meetings with Ashleigh and Darren, September 2026

Recaps sent after two ESG meetings with Ashleigh and Darren in September 2026. From `Onsite/Onsite Meeting/Week 1 September 2026` and `Onsite/Onsite Meeting/ESG Mail` (16 to 23 Sep 2026).

## Production readiness meeting (week 1)

- ESG and Compliance go to production together once final UAT confirmation is complete, with two years of historical ESG data imported, then automated processing from there.
- Fuel reminders start on the 28th, with another four days later where needed. Overdue branches can be reminded in a batch.
- Branch Manager and Assistant Branch Manager details should come from AD where possible, not a separate recipient list. The ROM escalation for branches that don't respond is still to be confirmed.
- LPG and similar customer/site deliveries stay in the detailed data and CSV export but do not count toward ESG totals.
- Scope 3 fuel and stock-remaining reconciliation: a future phase.
- Sime carbon calculator tracking stays in Ashleigh's workbook for now; in-system tracking deferred.
- Oil/product register parsing needs more testing but does not block production.
- Deol updates Ashleigh's UAT document with closure status for her to review.

Next steps:

- **Ashleigh:** send the latest sustainability workbook for the backfill; identify known missing invoices or data; retest updated UAT items and confirm readiness; keep tracking Sime carbon calculator items in the workbook.
- **Deol / ITM:** send implementation screenshots and the anomaly rules document; update the UAT document; make evidence mandatory for fuel submissions; auto-approve fees and supply charges while keeping consumption and estimated/conversion-based items under review; multi-select skipping with a mandatory reason; finish oil/product parsing tests and production QA; coordinate AD-based reminder recipients and branch access with Anthony; confirm the Baseplan view changes with Anthony (branch and call-centre information).

## Phase 1 approach meeting

- Phase 1 agreed for ESG ingestion, reporting, exports and Branch Fuel.
- Admins configure reporting categories, conversion factors and branch mappings. AI classifies invoice lines and maps them to Sime categories.
- Lines are grouped by invoice. Two CSV exports, detailed and summarised, including service fees.
- Data Explorer is the main Phase 1 reporting tool.
- Two branch fields, reporting branch and source branch, make reporting clearer.
- Branch Fuel reminders go on the 28th; users can edit until the 3rd, admins any time. Approval workflows move to the future Branch Console.
- Carbon emission calculation moves to Phase 2.
- Historical data: Ashleigh provides the final curated sustainability workbook dataset.
- LPG uses Quantity Delivered. Customer-site deliveries are excluded, mappings improved, and credits linked to their original invoices.
- Phase 2: fuel reconciliation and dashboards, Branch Console, carbon calculations.
- Goal: ESG becomes the single source of truth and the workbook stops being maintained separately.

Next steps: Ashleigh sends the latest workbook and branch/site mappings (mostly sent); Deol completes UAT fixes with evidence; ITM imports historical workbook data into UAT, adds the two CSV exports, links credits to original invoices and improves reprocessing visibility, and fixes Branch Fuel transaction navigation and source labels.

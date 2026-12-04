# Done log, Sep to Dec 2026

What was finished, newest first, as written in the daily agendas. Merged from the "Done" sections of `Daily Agenda/TP`, `Daily Agenda/Daily Agenda.md`, `Daily Agenda/Handover List` and `Daily Agenda/Old/02102026`.

## 4 Dec 2026

- Sent the security document to Anthony.

## Early Dec 2026

- Kofax AR: bank payments, matching and allocation, and the Lockbox and End of Day writers, with a check that every dollar is written once (Dev). Added a BAI2 bank file reader and a Dev-only loader; switched on the AR bank, matching and Lockbox checks. The CBA eLockbox and BPAY layouts still wait on Onsite. The UI needs refining (Claude changed it a lot).
- Kofax AR: replaced the six mock tabs with one Remittance Matching page and fixed what the Chrome check found.
- Kofax Triage: real Triage for mail with no document, a reply-loop guard, and No-PO and other reject replies sent from the desk; No-PO reply live-tested on Dev.
- Kofax AP, from real emails: extra attachments join their invoice; a PO is picked up from the email; part-paid PO check; a re-sent invoice says how it arrived and links to the first copy; Word, Excel, RTF and HTML attachments convert to PDF (LibreOffice in the finance image).
- Updated the Project Tracker task for the Customer API.
- Reviewed security issues and sent Hasin the items we have no permission for.
- Reviewed Ontrak issues with Kartik and Rony.

## Late Nov 2026 (handover list)

- Kofax AR Remittance Matching: one layout (option C, chosen from three) with tiles as tabs that filter both tables, coloured chips, a help panel, consistent buttons, compact grid with help and column info icons, no redraw when nothing changes.
- Kofax AR matching rules: one payment can match several remittances; wrong matches can be unmatched (with a reason); lines are paid up to the remittance amount, in Kofax's tick order; already-paid rule on Admin > Rules; the screen says why there is no match.
- Kofax AR: "Being matched by ..." claims (take over once quiet), best-4 suggestions with "see all", readable by-hand reasons, and a Dev sample day with a simulated bank payment and a reset.
- Kofax AP desk: six build branches merged (LibreOffice, re-sent invoice note, inbox paging, mail settings, review page); Triage keeps only invoices and remittances; mocks removed; Statistics tab; marketing mail rejected; step cards corrected; quiet-mail alert removed.
- On-prem file drop: a Windows Service pulling from Service Bus proposed and recorded (still researching).
- ESG fuel link: branch-list check removed and the prod role changed; should be working now.
- OntrackV2 B2B cache: cause found (an admin save empties the user's companies); workaround is to log out and back in.
- OnStock/OnScan: API and OnScan redeployed to UAT, checked to reach UAT only.

## 1 to 2 Oct 2026

**ESG: re-processing an invoice (CR-075).** Re-process from the Invoice page; the changes must be reviewed (with Reject all) before anything can be edited. Uploads and Baseplan re-reads unchanged. Tested on Dev; issues fixed.

**ESG: reading invoices.** A credit printed as "CR" is picked up and amounts read as numbers; a solar export/feed-in credit reports the kWh it pays for instead of being a rebate; two bills in one file with no invoice number are told apart by issue date; the six failing ESG tests pass again.

**Compliance.** Token usage has its own Admin tab; Equipment searches the whole fleet; the coverage "Problems" chip reads "Not held" and the library legend explains the swept-column mark; the pack scope's equipment panel lines up and the applicability rules list sits last at 20 per page; Design Registration applies only to MEWPs and compressors on Dev and UAT, and the coverage check searches each compressor's registration machine by machine (CR-001); coverage data cleared on Dev and a full re-run started (about 29,700 searches by 5:38 pm: 5,083 found, 24,647 not found, 10 failed).

**Deploy.** UAT updated to API and web `20261001-uat`; on-prem production rollout plan drafted; production checked for the stored procedures and views Compliance and ESG need, missing ones added to the plan.

**In progress then:** a Region filter that narrows the Branch list (CR-003), built but not committed.

## Late Sep 2026

- LPG: the form takes one bottle size per return.
- Fuel submission evidence is mandatory when fuel is reported (24 Sep).
- "Skip all" skips every line on an invoice with one mandatory reason (CR-061). Picking individual lines to skip was still open.
- Final GJ shown in Transactions under the reporting quantity.
- Dashboard Export removed.
- File names no longer change after upload.
- 3 m³ waste bins convert properly: a metre bin with no waste type is general waste with the matching factor, including run-together text like "3 METREBIN" (CR-057).

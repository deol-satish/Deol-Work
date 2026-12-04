# Kofax AP/AR replacement: notes, rules and decisions

Working notes on replacing Kofax TotalAgility (supplier invoices, AP; customer remittances and cash, AR) with the Onsite Finance desk. Merged from `Daily Agenda/Kofax Need to do`, the Kofax parts of `Daily Agenda/TP`, `Daily Agenda/Daily Agenda.md` and `Daily Agenda/Onsite Standup Items` (Nov to Dec 2026). The decisions of record live in the Kofax repo's `.brain/`; this file is the personal working view.

Mailboxes: [../reference/kofax-mailboxes.md](../reference/kofax-mailboxes.md).

## Decisions made (Nov 2026)

- **Sub-hire:** remove the whole sub-hire process.
- **Remittances** can reference a hire contract. Check its invoices against Baseplan.
- **Q14, no invoice found:** the customer is chosen at end of day.
- **Q15:** we suggest an invoice number and a person reviews it.
- **Retention:** keep documents for 1 year, then archive them (archived, never deleted). The Baseplan API also accepts documents and stores them.
- **Payment methods:** two are enough for now.
- **Unknown payers** stay on `UNKN001P` for now.
- Use the **SVC OnTool API** account for Baseplan API access for now (2 Dec standup).

## How Kofax behaves (learned)

### AR matching tolerance

- A payment can be up to 2 cents over or under the remittance and Kofax still matches it automatically. It uses one tolerance, `AR_MATCHING_TOLERENCE = $0.03` (the misspelling is Kofax's).
- What happens to the leftover cents:
  - The payment is marked matched, but the 1 to 2 cents stay on it as outstanding.
  - End of Day skips matched payments, so the cents never reach the End of Day file.
  - The Lockbox file sends the full bank amount, so Baseplan shows the cents as a residual that someone clears by hand.

### Other

- Kofax stores each PDF together with an image version of it.
- When posting AP invoices to Baseplan, Kofax uses its own username and password. Open question for Anthony: which account should we use (`itmagnet`, `svcontoo`, or a new one)?
- An invoice waits on the desk when nobody has yet confirmed in Baseplan that the goods or service on its PO arrived. The desk re-checks Baseplan by itself; when the receipt shows up, the invoice carries on.

### Duplicate check, Kofax vs the desk

| | Kofax | Desk | Change? |
|---|---|---|---|
| What is compared | Supplier + invoice number + type. Amount and date are not compared. | Supplier + number + total + date. | No change. |
| PDF attached to the reply | Yes. | No. | No: the outbox can't attach files yet; the email gives the desk document number instead. Open: what can we do about this? |

## Open questions and to-dos

- Should overpayment be allowed in AR? Kofax only allows it within 3 cents.
- Matching: we need more data about how matching is really done; we know little about it today.
- A route for utility bills and staff expense claims.
- How to write credits in the Lockbox file for Baseplan.
- Check a remittance credit line is still open in Baseplan, so the same credit is not approved twice. Example: a customer lists credit 4151190 again, but it was already used last month.
- Discuss "AP-7.2 GST by tax code".
- Create synonyms for `ORGOUATRepl` and a view for AP/AR in Onsite Live.
- Add Baseplan customer master data.
- Self-evolving prompts.
- Evaluate ClamAV for attachment scanning: https://docs.clamav.net/
- Research Azure Blob archive tiers for the 1-year retention.
- Store statements in Azure with a viewer/printing solution; start putting statements into Azure.
- Improve the document learning-library UI; refine the desk UI with Hasin.
- Extracting an end-of-day file from Dev may clear the items in the queue, so it has not been tried yet.
- Ask Anthony for the actual bank data and lockbox information (2 Dec standup). The CBA eLockbox and BPAY layouts still wait on Onsite.
- Arrange a joint UAT catch-up with both teams once the replacement is close to testing.

## On-prem file drop (Lockbox, invoice and End of Day files)

From Hasin (Dec 2026): build a Windows agent, a service on the on-prem server, that takes instructions from Service Bus and writes Lockbox, invoice and End of Day files into the right places on the internal network. Baseplan posting API calls also need to run on-prem (in OnlinkBP), because production must be on-prem. The 10 Nov standup gave Deol the Blob -> Windows agent -> Baseplan file server pipeline.

## What to get from Kofax (discovery checklist)

- KTA Designer package export (from XIT): validation rules (bank-detail check, remittance checks, duplicate rules), routing, approvals, and every threshold and setting.
- SQL procedure and view bodies (`sys.sql_modules` on `TotalAgility_XITAR`, `TotalAgility_XITAP` and `KOFAX_ORGO`): matching, allocation order, Lockbox contents, sequence numbers, CBA import.
- Transformation project export: extraction and classification rules.
- Live configuration tables: tenant switches, GST rates, notification recipients, mailbox mapping.
- Onsite AP and AR staff: manual practice, such as who maintains the supplier bank table and approval limits.

## UI idea (Nov 2026)

Instead of separate Bank files, Cash application, Manual matching, Unapplied cash, Lockbox and End of Day tabs, consolidate into one Remittance Matching page with "Matching completed" and "Awaiting manual matching", plus Export Lockbox and Export End of Day buttons with a dialog. This became the single Remittance Matching page (option C) built in late Nov; see [../work-log/done-log.md](../work-log/done-log.md).

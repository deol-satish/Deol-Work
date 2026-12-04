# Ariba Invoice Automation — Project Overview

**Onsite Rental Group | Operational Transformation**
**Delivery partner:** IT Magnet
**Status:** Draft for review — prepared 22/07/2026
**Source:** Synthesised from four Granola meetings (06/07/2026, 14/07/2026, 16/07/2026 and 22/07/2026), each attended by IT Magnet.

> **Please review and comment.** This document is shared with IT Magnet, Accounts Receivable, central RSC and Onsite IT for feedback on scope, sequencing and any process detail that has been missed. Add comments inline against the relevant heading.

---

## 1. Purpose

Automate the entry of customer purchase orders (POs) into invoices submitted through the SAP Ariba portal, removing the repetitive manual matching and CSV-upload work currently carried by the Accounts Receivable (AR) and central Rental Service Centre (RSC) teams.

- **Goal:** Use AI-assisted automation to ingest PO data, match it against contracts, and submit clean invoices into Ariba with minimal human intervention.
- **Primary blocker:** PO data received from customers is inconsistent, which today prevents reliable straight-through automation.
- **Guiding approach:** Fix the front end (PO capture and matching) first, then layer automation over clean, structured data.

---

## 2. Context & Drivers

**Where effort goes today**

- Invoice entry into Ariba is fully manual — search the PO, match line items, submit — repeated across many accounts and customers.
- The manual burden is concentrated on the AR team (Alyssa George, Sharon) and the central RSC (Tasha Armstrong, Merette Passmore).
- Around 30% of POs arrive as lump-sum "bucket" amounts rather than line-item detail, which drives manual rework.

**Why errors are hard to catch**

- Data-quality issues introduced at the branch flow downstream and typically only surface at billing time — too late to correct cleanly.
- By that point, mismatches create rework for the AR team and delay invoice submission.
- Standing-order breaches are not visible until the billing run, so there is no opportunity to act earlier in the month.

**Target outcome**

- Any disputed invoice should trace to a customer-side issue, not an internal process gap.

---

## 3. Current State (Manual Process)

**Quote-to-contract**

- A quote is generated and sent to the customer; nothing goes direct to contract — a quote is always required.
- The customer raises a PO; the quote converts to a contract and assets are reserved.
- The branch enters only a **PO number** in BasePlan; the full PO document is not ingested.

**Manual Ariba submission** (confirmed via live portal walkthrough with Alyssa George, Credit Controller, 06/07/2026)

1. Search Ariba by PO number and select the active (non-obsolete) line.
2. Create a standard invoice; enter invoice number and date (must be today's date — backdating is not recognised).
3. Manually match line items (quantity, rate) to the PO lines.
4. Submit. BHP routes to AP → site approves → payment.
- SES customers (e.g. Orica, Whitehaven) require a Service Entry Sheet to be created and site-approved first, then the invoice is re-entered to match.
- Multiple Ariba accounts are managed under one login, each with a unique ANID. Two shared mailboxes are monitored for notifications: **CO338** (BHP / South 32) and **CO36** (all other accounts).

---

## 4. Key Challenges

- **PO inconsistency** — ~70% of POs are raised correctly (quantity = units/days, rate = daily/sale rate); ~30% are raised as lump-sum "bucket" amounts (quantity 1, total price). Some customers will change format on request; many will not. A decimal-claiming workaround (claiming to 0.999) avoids rounding over but loses small amounts (~30c–$1.20).
- **Multiple contracts per PO** — up to 5–6 contracts split across line items (10, 10.10, 10.20, etc.). Without a quote/contract number referenced on the line, allocation is ambiguous. Tasha's proposed fix: a standing order per line (PO + dash + line number).
- **Split submissions** — one invoice sometimes needs to be submitted against two or more POs. These are expected to remain manual exceptions; automation targets straight submissions only.
- **Extensions and variations** — branches resubmit a new quote for extensions (later cancelled), creating noise; cascading rates (e.g. 0–30 day vs 30–90 day) add complexity. A "HC-PO extension" marker is placed in the address line for searchability. Extension quotes can look like new pipeline, risking CRM double-counting.
- **Damages and fuel** — a delivered item is needed to make a contract live, but damages charges have no natural asset; generic item codes are used as a workaround (Tasha to raise a consistent code with BasePlan). Fuel is now invoiced separately after BHP push-back.
- **Change management** — resistance is anticipated ("taking people's jobs"). Plan is to gather branch-level process detail, then escalate to GM level with a solution.

---

## 4a. Latest Discussion & Direction — 22/07/2026

The most recent "Ariba Automation Discussion" (Angela McLachlan — Onsite; Hasin Eshayat, Belal Bhuiyan — IT Magnet) sharpened the problem framing and set the near-term direction.

**Problem framing and scope decisions**

- The business problem exists at the front (quotes) and flows downstream — **we can't fix everything at once**.
- **Quotes: parked for now.** Angela's idea of a separate quote screen outside BasePlan raised an open question — does it lead to CRM integration, or just duplicate work? Recommendation: let the business run its current quotes process for now.
- **Focus first on PO and standing-order processing for Team 1.**
  - BasePlan standing orders are **header-only** (one total) — not granular enough.
  - Ariba requires **line-item level**: each PO line linked to a contract line (hire, transport, fuel, etc.).
  - **Multiple POs per contract** is a real scenario, but BasePlan only references one PO number.

**"Contract Maintenance" as the source of truth**

- Ingests POs from the mailbox and maps contract lines to PO lines.
- Dashboard shows **green/red status throughout the month**, not just at billing time — current pain is that standing-order breaches only surface at billing, too late to act.
- Dashboard filtered by customer and branch for flexibility.
- **Automation rule:** the bot only fires when everything is green; anything not green requires manual intervention.
- **Initial scope: BHP only**, expanding to other customers (QGC, etc.) later.

**Team structure**

- **Team 1 (operational — enters data into Ariba): Tasha and Merette.** Currently working the standing-orders piece; they hold both AR and operational experience, so they're well-placed to validate the build.
- **Team 2 (Ariba upload / ingestion):** a separate workstream that can begin skeleton work on Ariba login/integration in parallel.
- **Chris Sargent** needs to be involved — he has relevant views on the process.
- **Customer education** flagged as a challenge — a mechanism is needed to notify customers to correct POs.
- **Tool Stores example:** billing through Ariba but not using OnTool for billing causes invoice spikes on the 25th — highlights the need for the health check.

**Document ingestion & ESG overlap**

- ESG and the PO health check share the same structural pattern, but should be **kept separate** — a shared backend would need heavy configurability.
- An **LLM-based document reader** is under evaluation for invoice ingestion — a context-window approach that processes whole documents (not page-by-page), converting to Markdown, and removes the accuracy learning-loop dependency.
- **Ocliance** is already in use (LLM-based), mainly extracting expiry dates from compliance documents.

---

## 5. Conceptual Workflow (Target State)

```
[1] Ingest PO         →  Capture full PO document & line data from shared
                         mailboxes (CO338 / CO36) — not just a PO number.
        ↓
[2] PO Health Check   →  Match PO against contracts / standing orders;
                         flag mismatches before the month-end billing cycle.
        ↓
[3] Contract Match    →  Auto-create or pre-fill hire contracts from PO
                         line items; traffic-light status (green = matched).
        ↓
[4] Auto-Submit       →  Straight-through invoice creation & submission to
                         Ariba where PO funds are sufficient.
        ↓
[5] Monitor & Review  →  Watch mailboxes for change orders; re-trigger on
                         PO uplift; surface everything in a review workspace.

   Exceptions branch out at any step and are routed to the correct owner
   rather than auto-submitted (see Section 6).
```

---

## 6. Exception Handling Model

Automation targets clean, straight-through submissions. Everything else is routed to the correct owner with context already gathered.

| Scenario | Automated action | Routed to |
|---|---|---|
| PO funds sufficient | Submit invoice; done | None (straight-through) |
| Insufficient funds (most common) | Flag dispute + reason; log date in notepad | AR team → request change order |
| Rate mismatch | Detect & flag; hold submission | Branch follow-up |
| Missing lines (fuel/transport) | Flag; invoice cannot be part-claimed | Branch follow-up |
| Site-side rejection | Capture & flag | Account manager (e.g. Tash / Penny Wood for South 32) |
| Change order received | Detect email, reopen & re-submit | None (auto re-trigger) |

---

## 7. Solution Components

- **Contract Maintenance** (source of truth) — ingests POs from the mailbox and maps contract lines to PO lines; a dashboard shows green/red status throughout the month (not just at billing), filtered by customer and branch. This is the centrepiece of the near-term build.
- **PO Health Check** — a list page fed from the PO email inbox that ingests PO data and matches it to contracts, flagging issues before invoicing.
- **Invoice Review Workspace** — lists all invoices with claim / approve / reject / pay status, with a sidebar to filter failures and view agent run details.
- **Branch Console** (OLT-endorsed) — a one-stop shop replacing fragmented reports, covering expected off-hires, rejected invoices, PO management, and contract maintenance with a traffic-light status view (green = matched, red = needs work).
- **Custom Quote Screen** (proposed, outside BasePlan) — links PO lines directly to quotes/contracts and supports revisions without creating false new-hire records. **Parked for now** (per 22/07 discussion) pending a decision on CRM integration vs. duplicated effort; the business runs its current quotes process in the interim.
- **Automation layer** — sits over these components: ingest PO → match against standing orders → flag mismatches before the billing cycle. **Fires only when everything is green**; anything not green requires manual intervention.
- **Document ingestion (under evaluation)** — an LLM-based reader that processes whole documents and converts to Markdown, removing the learning-loop dependency. A proof-of-concept over one month of ScanDocs is proposed.

---

## 8. Project Phases (Indicative)

> Sequencing only — not committed dates. To be confirmed with IT Magnet.

| Phase | Focus | Status |
|---|---|---|
| **1. Discovery** | Process mapping, portal walkthrough, rejection-reason catalogue, prototype & Business Requirements Document (BRD) | In progress |
| **2. Front end** | PO ingestion, PO Health Check, custom quote screen & branch console; fix upstream data quality | Next |
| **3. Core automation** | Straight-through invoice creation & submission for clean POs — BHP pilot | Planned |
| **4. Exceptions** | Automated dispute logging, routing rules, change-order email detection & re-submission | Planned |
| **5. Scale** | Extend to South 32, FMG Spear, Rio Tinto and other portal accounts | Planned |

---

## 9. Pilot Customer — BHP

- Confirmed as the pilot customer for Ariba automation.
- Heaviest Ariba usage across Onsite's customer base, with growth at Olympic Dam increasing volume.
- Managed via the BHP / South 32 platform (ANID under login, CO338 mailbox).
- A proven BHP flow becomes the template for other accounts.

**Other platforms on the radar**

- **Rio Tinto (Track)** — simpler single-line POs (no itemisation); equipment module was recently enabled and is currently affecting invoice processing.
- **FMG Spear** — daily utilisation logging similar to Track; a candidate for CSV or API upload from BasePlan (Tasha to arrange a walkthrough with Britt before scoping).

---

## 10. Next Steps / Actions

| Action | Owner |
|---|---|
| Compile and circulate meeting notes; both parties write up, share and align before going back to Team 1 & Team 2 | Anthony / IT Magnet |
| Run a proof-of-concept with an LLM document reader — pick one month of ScanDocs and test extraction of BSB, account number, invoice number and date against BasePlan hit rate | IT Magnet |
| Involve Chris Sargent in the Ariba automation design | Anthony |
| Regroup on solution design, incorporating process detail | Anthony, Angela, Hasin |
| Compile historical rejection-reason list to map all edge cases | Alyssa |
| Update prototype & BRD after branch process detail confirmed | Hasin |
| Raise generic damages/delivery code with BasePlan | Tasha |
| Confirm CO338 / CO36 change-order detection & re-trigger logic | IT Magnet |
| Review FMG portable-equipment catalogue mapping gaps | Tasha |
| Arrange FMG Spear walkthrough with Britt | Tasha |

---

## 11. Open Questions for Reviewers

1. Is the phase sequencing right, or should any component move earlier/later?
2. For split submissions across multiple POs — accept as permanent manual exceptions, or in scope later?
3. Confirm the definitive list of rejection reasons and their routing owners.
4. What is the target volume/threshold for a successful BHP pilot before scaling?
5. Any data-quality or process changes needed at branch level to enable Phase 2?

---

*Source meetings (Granola): "Ariba portal automation" (06/07/2026), "ITM/Onsite Weekly Standing Up" (14/07/2026), "Ariba Automation" (16/07/2026), "Ariba Automation Discussion" (22/07/2026 — [transcript](https://notes.granola.ai/t/e46387eb-a06a-48ce-beb3-631fc9434ec2-00demib2)).*

---

## Appendix: portal walkthrough notes (Aug 2026)

Personal notes from the Ariba walkthrough, from `Onsite/Ariba/Ariba Questions`.

Questions we went in with: where do they get the purchase order from, and where does the invoice they check come from? Answers: they create a standard invoice from the PO, and they take the forecasted payment date from Ariba and enter it in Baseplan.

Things to remember:

- Search by PO number (the box says "Order Number") and take the latest line. It can be partially invoiced; many lines are obsolete.
- Always create a standard invoice. Some customers need an SES (service entry sheet) first; probably not in Phase 1.
- Service start date and service end date must be today's date.
- Quantity and rates must match the invoice, and so must the subtotal.
- If the PO rate is lower than the invoice rate, the quantity can be adjusted so the totals come close; but the quantity cannot be increased, or it is rejected. (This part was not fully clear.)
- Insufficient funds rejects the PO.
- When updating Baseplan, put the rejection reason in Dispute Details.
- "Changed order" shows changed invoices.
- Read the emails of the CO36 and CO338 mailboxes; the mailbox is the source of truth. (The notes said "CO38"; the overview names it CO338.)
- Update the forecasted payment date on the Baseplan invoice.

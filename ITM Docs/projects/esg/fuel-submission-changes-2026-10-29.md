# ESG own-use fuel: changes agreed with Darren, 29 Oct 2026

What Darren asked for in the 29 Oct 2026 meeting on the branch own-use fuel email, form and training, written as a spec with owners. Merged from `Daily Agenda/ESG List` (the rough notes and the cleaned-up list of the same meeting) and `Daily Agenda/Invoice List Items` (the same items turned into actions).

## Fuel submission form (IT Magnet)

1. All four fuel fields must have a value before submitting. Zero is valid, a blank box is not. Keep the yellow warning until every field is filled.
2. Banner text: "No fuel figure has been entered. Enter fuel figure." Remove "Nothing to submit" and the duplicate explanation below the banner.
3. Remove the "Reporting not applicable this month" toggle and its SHEQ confirmation text. Users enter zero and a note instead. (The earlier rough notes had "Reporting Not Applicable: note mandatory"; removing the toggle replaced that.)
4. Evidence is mandatory when any fuel usage is above zero. For an all-zero submission, require a note instead of evidence.
5. Pop-up when entering zero: "You're about to enter 0, is that accurate?"
6. Small grey helper text beside Notes: "(Please explain any large spikes or drops in usage, or reasons for missing data.)" This also covers explaining a zero.
7. Remove the free-text "How fuel is tracked at this branch" field; keep the four-option measurement dropdown. (The rough notes first had it renamed to "How is fuel estimated?" and shown only for Estimate; the action list removed it.)

Do items 1 and 3 together, so the removed toggle cannot bypass the mandatory fields. At the time of writing the mandatory-field validation was partly built and uncommitted, and the API validation still needed updating.

## Email and user guide (IT Magnet)

- Sender: `esgworkflow@onsite.com.au`, or a dedicated ESG address instead of Workflow@onsite (Hasin to confirm with Anthony).
- Switch off the automatic fuel reminder emails for this cycle; check the notification settings in both UAT and production. Ashleigh sends the old Forms link this month.
- Fix rendering in Outlook Classic; test in Outlook Classic, New Outlook and mobile with a small internal group before next month.
- Email text, once Darren's wording arrives:
  - Remove the second "Fuel data outstanding" line, which repeats the heading.
  - Keep the first line ("We have not received this branch's own use fuel...").
  - Remove the line after it, which repeats the button text, and "Please submit the fuel data for September 2026".
  - The branch code appears twice; keep it once (e.g. 1602) with the branch name.
  - New text for "No fuel used..." (Darren to send).
  - Conflict to fix: the email still says to attach evidence even when all usage is zero, and still describes the "not applicable" option. Both contradict form items 3 and 4.
- Turn the HTML user guide into PDF and PowerPoint, so Darren and Ashleigh can add one or two training slides at the start (early Nov).

## Darren

- Revised wording for the email and the form.
- One or two training slides with Ashleigh for early November covering the old vs new process, one submission per branch code (even with a shared logbook), photo evidence for fuel usage, and the required fuel types.
- A training session of about 30 minutes.

## Ashleigh

- Send the existing Forms link for this month's submissions.
- Track any difficulties branches have with the current process.
- Prepare the contact list of branches and their delegates.
- Send a first message from herself or Darren before automated reminders are switched on.

## Deferred (Phase 2)

- Automatic warnings for unusual spikes or drops in fuel use; review these manually each month until then.
- A dropdown or prompts to classify estimated fuel use and explain how estimates were worked out.

## Other items raised in the same meeting

- **Sime monthly report:** show the Water, Fuel and Waste categories together. Add two line items: Petroleum Based Greases (Stationary) (L) and Petroleum Oils (Stationary) (L).
- **Electricity invoices:** move some back to the Onsite electricity generation category. They had been moved because the landlord bills Onsite, which caused confusion. Then re-check our totals against the Sime totals.
- **Alerts:** remove Fuel from Variance alerts; keep it in Data Gap alerts.
- **For Deol:**
  - Swap the mapping so 1611 is the primary code and 1610 reports under it. Karratha's 14,594.02 L moves to 1611.
  - Rename Settings > Reminders to Fuel reminders.
  - Make branch names editable in ESG.
  - Check the two UAT transactions marked "needs review" that have no quantity.
  - On 28 Oct, check the fuel submission tracker offers or defaults to the October period.
  - Import the July Fleet Plus report Ashleigh sent to `itmagnet@onsite.com.au` during the call (closes the July check in ESG-006).
  - When the October Baseplan invoices come in, tell Ashleigh, with a screenshot of the first credit invoice flagged under charges.

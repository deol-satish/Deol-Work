# POCO (PO change orders): UAT findings

Issues found during live UAT testing of PO 1027076 (branch 1102; requester `p2padu1`, supporter `p2padm1`, approver Anthony Bolack), for ITM and Mehdi to action in POCO and the Action Centre. From `Tasks/POCO List` (19 Nov 2026). Our working notes follow each item.

| # | Finding | Notes |
|---|---|---|
| 1 | The "POCO in Progress" flag doesn't clear on approval. It stays ticked on the PO's Status Details after full approval and is only cleared by a SQL job every 10 minutes. It should clear when the final approval happens. | **Still open.** Needs set-up to test in UAT. |
| 2 | No warning when editing a workflow mid-approval: after the supporter approves, editing the PO lines gives no warning that an approval is in progress or that it will reset the chain. | |
| 3 | The approver dropdown doesn't show who the request will end up with: picking a supporter gives no hint it then routes to the real approver. | Ask Anthony. |
| 4 | The submit button just says "Save". It should read "Submit for approval" or "Send change request". | |
| 5 | "Select all" selects line items that aren't part of this POCO request. Items in the request should be visibly distinguished. | Comes from CAC. |
| 6 | The first-level alert email doesn't say the recipient is only a supporter, not the final approver. | Ask them for the email template, or give them an example. |
| 7 | "View in Action Centre" lands on the generic list instead of the specific request. | Which device and browser? Login issue fixed; made mobile-responsive. |
| 8 | (struck) In the request, the first-level approver isn't told they're only supporting it. | To check in Prod and UAT. |
| 9 | (struck) After the first manager approves, nothing shows the request still needs another approval ("Pending further approval from X"). | Do they want to show the final approval, the next one, or all? |
| 10 | The @-mention needed to send a comment isn't discoverable; without one the comment notifies nobody and there is no warning. | **Still open.** Should @-mention send an app notification and an email? Include the full comment or its start? |
| 11 | Comment notification emails don't deep-link to the POCO (same gap as 7). | |

Other points:

- Ask whether the same changes should go into Purchase Requisition, or be kept in mind for it.
- Consider SMTP2GO as the new email service.
- Make it mobile-friendly.
- As of the last update, items 1 and 10 were left.

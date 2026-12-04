  // ---------- The calls ----------
  // Every route, action, rule and hop below was read from kofax-reviewed-rules @ a8f2b0e.
  var C = {};
  function bp(to, t, from) { return { k: "bp", to: to, t: t, from: from }; }
  var W = "{workspace:regex(^(ap|ar)$)}";
  var F = "/api/finance/";
  var D = "/api/finance/documents/{id:long}";
  var FE = "Web/fuse-angular/src/app/modules/admin/finance-desk/";

  function reading(from) {
    return [
      out("ocr", "Reads the words and where they sit on each page", from),
      out("decision", "Asks what kind of document this is", from),
      rd("learning", "Looks up what the desk has learned about this supplier's layout"),
      out("gpt", "Extracts the fields as structured data", from),
      wr("docs", "Saves the document, its pages and every field read", { docs: "Open" }),
      out("blob", "Saves the PDF as sources/{id}.pdf", from),
      rd("bpsql", "Checks supplier, ABN, bank details, PO and earlier invoices in Baseplan"),
      wr("docs", "Sets the queue state: clean, check, held or error", { docs: "In the queue" }),
      wr("audit", "Records 'uploaded' and 'extracted', and each AI call with its tokens")
    ];
  }

  C.mail = bg("Mail poller takes a supplier's email", "A new message in the AP inbox",
    [rd("settings", "Is mail intake on for AP, and under today's limit?"),
     out("mailbox", "Lists new messages in the inbox", "poller"),
     wr("triage", "Records the message: taking", { triage: "Taking" }),
     out("mailbox", "Downloads the whole message", "poller"),
     out("blob", "Keeps the raw email under mail/ap/{date}/", "poller"),
     nt("Unpacks the email: each PDF, image, zip or Office file becomes a part"),
     out("office", "Converts a Word or Excel attachment to PDF", "reader")]
    .concat(reading("reader"))
    .concat([
     nt("Automatic steps: subhire to Triage, statements filed, clean invoices approved straight through"),
     qu("Queues a 'no PO' notice to the supplier when the PO check fails"),
     wr("triage", "Records the message: added", { triage: "Added" }),
     out("mailbox", "Moves the message to the Processed folder", "poller")]),
    { a: "MailPoller.RoundAsync, MailIntakeService.TakeAsync, IntakeService.AddAsync, UploadService.UploadAsync",
      n: "If the email holds no document, it goes to Triage instead. A failure leaves the message in the inbox and it is tried again, up to the attempt limit." });

  C.mailTriage = bg("An email with no invoice goes to Triage", "A message with no readable document",
    [nt("Classifies the email: not for Onsite, an auto-reply, a statement request or a question"),
     wr("triage", "Adds a Triage item; a blocked sender is resolved at once", { triage: "Open" }),
     qu("Queues a notice to the sender when the mail was unreadable, had no attachment or was too large"),
     out("mailbox", "Moves the message to Inbox/Triage", "poller")],
    { a: "MailIntakeService.NoDocumentAsync, TriageService.FromMailAsync" });

  C.upload = api("POST", F + W + "/documents", "FinanceController.Upload", "perm:finance.ap.modify", "apDesk", FE + "desk-queue.component.ts:596 through desk-api.service.ts:114",
    [rd("roles", "Does this person hold finance.ap.modify?"),
     out("blob", "Keeps the file as it arrived, under arrivals/", "reader")]
    .concat(reading("reader"))
    .concat([nt("Automatic steps run, as for email: subhire, statement, split, straight-through"),
     qu("Queues a 'no PO' notice to the supplier if the PO check fails and supplier emails are on")]),
    { reply: "200 · added, same file, or appended, with the queue state",
      n: "The same file a second time saves nothing. A file over 20 MB is refused." });

  C.queue = api("GET", F + W + "/queue", "FinanceController.Queue", "perm:finance.ap.view", "apDesk", FE + "desk-queue.component.ts:533",
    [rd("roles", "Does this person hold finance.ap.view?"),
     nt("Wakes the queue refresher"),
     rd("docs", "Reads every queue document of the side")],
    { reply: "200 · the queue with each document's state and reason" });

  C.open = api("GET", D, "FinanceController.Get", "perm:finance.ap.view", "apDesk", FE + "desk-review.store.ts:94",
    [rd("roles", "May this person view this document's side?"),
     rd("docs", "Reads the document, its fields and pages"),
     rd("bpsql", "Reads the Baseplan facts the checks use"),
     rd("audit", "Reads its history"),
     rd("exports", "Reads any export and its attempts")],
    { reply: "200 · the document with a row version", also: [D + "/words"] });

  C.file = api("GET", D + "/file", "FinanceController.DocumentFile", "perm:finance.ap.view", "apDesk", FE + "desk-pdf.service.ts:69",
    [rd("docs", "Finds the document"),
     out("blob", "Reads sources/{id}.pdf")],
    { reply: "200 · the PDF the viewer draws",
      n: "The page-image route answers 404 for new uploads, which never store page images; the viewer draws from this PDF." });

  C.field = api("POST", D + "/fields/{fieldId:long}", "FinanceController.FieldAction", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:99",
    [rd("roles", "May this person change this document?"),
     nt("Refuses if someone else changed the document since it was opened"),
     wr("docs", "Confirms, corrects or marks the field not applicable"),
     wr("audit", "Records who changed what"),
     rd("bpsql", "Reads Baseplan again"),
     wr("docs", "Re-runs the checks and sets the queue state")],
    { reply: "200 · the document" });

  C.suppliers = api("GET", D + "/baseplan-suppliers", "FinanceController.SearchSuppliers", "perm:finance.ap.view", "apDesk", FE + "desk-ap-panel.component.ts:484",
    [rd("bpsql", "Searches SupplierMaster with each supplier's detail")],
    { reply: "200 · matching suppliers (empty if Baseplan cannot be reached)" });

  C.pick = api("POST", D + "/baseplan-supplier", "FinanceController.PickSupplier", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:103",
    [rd("bpsql", "Reads the chosen supplier by code"),
     wr("docs", "Sets the Baseplan supplier, who picked it and when"),
     wr("audit", "Records the pick"),
     wr("docs", "Re-runs the checks")],
    { reply: "200 · the document" });

  C.pos = api("GET", D + "/baseplan-pos", "FinanceController.SearchPos", "perm:finance.ap.modify", "apDesk", FE + "desk-ap-panel.component.ts:452",
    [rd("bpsql", "Searches the supplier's purchase orders and what is already invoiced on them")],
    { reply: "200 · matching POs", n: "Searching POs needs the modify permission, not view." });

  C.approve = api("POST", D + "/review", "FinanceController.Review", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:133",
    [rd("roles", "May this person change this document?"),
     rd("bpsql", "Re-checks against Baseplan; an error blocks approval"),
     wr("docs", "Confirms the remaining fields and approves", { docs: "Approved" }),
     wr("audit", "Records the approval"),
     wr("learning", "Learns from what the reviewer corrected"),
     nt("Wakes the queue refresher, which posts it to Baseplan when export on approval is on")],
    { reply: "200 · the document",
      n: "Reject needs a comment and can email the AP error address. Reopen is refused once the export has started." });

  C.exportAuto = job("Queue refresher posts approved invoices", "The minute sweep, or a wake-up after approval",
    [rd("docs", "Finds approved AP invoices waiting to post, oldest first, 20 at most"),
     wr("exports", "Claims the export", { exports: "Claimed" }),
     rd("bpsql", "Reads the supplier fresh: still active, same creditor, PO still found"),
     out("blob", "Reads the PDF and writes it to the export folder Baseplan reads", "refresher"),
     wr("exports", "Records the attempt: sent", { exports: "Sent" }),
     bp("bprest", "Logs in, then creates the creditor invoice from the PDF", "refresher"),
     wr("exports", "Created with Baseplan's invoice ID, or refused, or unknown if no answer", { exports: "Created" }),
     wr("docs", "Sets the queue state: exported, or back to open when Baseplan refused it", { docs: "Exported" })],
    { a: "QueueRefresher.ExportWaitingAsync, ExportService.SendWaitingAsync",
      n: "After a 'no answer', the sweep pauses posting for two minutes. Export is automatic only when Finance:Baseplan:Api:ExportOnApprove is set; otherwise the reviewer presses Export." });

  C.exportHand = api("POST", D + "/export", "FinanceController.Export", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:137",
    [rd("roles", "May this person change this document?"),
     wr("exports", "Claims the export", { exports: "Claimed" }),
     rd("bpsql", "Reads the supplier fresh and resolves the PO"),
     out("blob", "Writes the PDF to the export folder"),
     wr("exports", "Records the attempt: sent", { exports: "Sent" }),
     bp("bprest", "Creates the creditor invoice from the PDF"),
     wr("exports", "Created, refused or unknown", { exports: "Created" })],
    { reply: "200 · the document with its export state", also: [D + "/export/again"] });

  C.confirm = api("POST", D + "/export/confirm", "FinanceController.ConfirmExport", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:149",
    [bp("bprest", "Looks the invoice up by its Baseplan ID"),
     nt("The creditor and invoice number must match what was sent"),
     wr("exports", "Created", { exports: "Created" })],
    { reply: "200 · the document" });

  C.triageList = api("GET", F + W + "/triage", "FinanceController.Triage", "perm:finance.ap.view", "apDesk", FE + "desk-triage.component.ts:253",
    [rd("triage", "Reads the newest 1,000 Triage items of the side")],
    { reply: "200 · the Triage list", also: [F + W + "/triage/{id:long}"] });

  C.triageReply = api("POST", F + W + "/triage/reply", "FinanceController.TriageReply", "perm:finance.ap.modify", "apDesk", FE + "desk-triage.component.ts:353",
    [rd("triage", "Refuses addresses that take no replies; adds the always-cc list"),
     out("smtp", "Sends the reply straight away, not through the outbox"),
     wr("mailq", "Records the reply as sent"),
     wr("triage", "The item waits for the sender", { triage: "Waiting" })],
    { reply: "200 · who it went to (and whether it was redirected to the test address)",
      n: "The email goes out before it is recorded. If saving the record fails, the reply was sent with no trace on the desk." });

  C.subhire = api("POST", D + "/subhire", "FinanceController.MarkSubhire", "perm:finance.ap.modify", "apDesk", FE + "desk-review.store.ts:112",
    [wr("triage", "Adds a subhire Triage item"),
     wr("docs", "Rejects the queue document: Subhire, sent to Triage", { docs: "Rejected" }),
     out("blob", "Files the PDF under finance/ap/SubhireDocs", "automation"),
     qu("Queues a subhire alert to the AP error address"),
     wr("triage", "Resolves the item when both worked")],
    { reply: "200 · the document" });

  C.filing = bg("Filing agent copies subhire PDFs to the share", "The minute timer",
    [out("blob", "Lists blobs under finance/ap/SubhireDocs not yet copied", "filer"),
     wr("share", "Writes each file to the Kofax share; never overwrites"),
     out("blob", "Stamps the blob as copied, with the time", "filer")],
    { src: "filer", a: "OnsiteFinance.FilingAgent: FilingWorker" });

  C.outbox = job("Queue refresher retries waiting emails", "Every sweep",
    [rd("mailq", "Finds emails due for another try"),
     out("smtp", "Sends each one", "refresher"),
     wr("mailq", "Sent, or the next try in 1, 5 or 15 minutes, then failed")],
    { a: "OutboxService.SendDueAsync" });

  C.remitRead = api("POST", F + W + "/documents", "FinanceController.Upload", "perm:finance.ar.modify", "arDesk", FE + "desk-queue.component.ts:596 (AR side)",
    [rd("roles", "Does this person hold finance.ar.modify?"),
     out("ocr", "Reads the words", "reader"),
     out("gpt", "Extracts the payer and each invoice line", "reader"),
     wr("docs", "Saves the document", { docs: "Open" }),
     wr("remits", "Saves the payment and its lines; subtotal lines are set aside"),
     rd("bpsql", "Looks up the customer and the invoices named"),
     wr("docs", "Sets the queue state")],
    { reply: "200 · added", n: "With 'approve clean remittances' on, a clean one is approved here with no person." });

  C.addLine = api("POST", D + "/remittances/{remittanceId:long}/lines", "FinanceController.AddLine", "perm:finance.ar.modify", "arDesk", FE + "desk-ar-panel.component.ts:150",
    [wr("remits", "Adds a line"),
     wr("docs", "Adds its fields and re-runs the checks"),
     wr("audit", "Records it")],
    { reply: "200 · the document", also: [D + "/remittances/{remittanceId:long}/rows", D + "/lines/{lineId:long}/remove"] });

  C.remitApprove = api("POST", D + "/review", "FinanceController.Review", "perm:finance.ar.modify", "arDesk", FE + "desk-ar-panel.component.ts:359",
    [rd("bpsql", "Re-checks the customer's invoices"),
     wr("docs", "Approves the remittance", { docs: "Approved" }),
     wr("audit", "Records the approval"),
     nt("Wakes the queue refresher, whose auto match picks it up")],
    { reply: "200 · the document" });

  C.bankFile = api("POST", F + "ar/bank-files", "ArCashController.LoadBankFile", "perm:finance.ar.modify", "arDesk", FE + "desk-remittance-matching.component.ts:507",
    [rd("roles", "Does this person hold finance.ar.modify?"),
     nt("Dev only: on other servers bank files are to come from the CommBank feed, not connected yet"),
     rd("bank", "Has this exact file been loaded before?"),
     nt("Parses the BAI2 file and checks its trailer totals"),
     rd("bpsql", "Finds each payer's Baseplan customer by bank account"),
     wr("bank", "Saves the file, then each new payment: open, fully outstanding", { bank: "Open" }),
     nt("Runs auto matching straight away")],
    { reply: "200 · how many payments were added and how many auto match paired",
      also: [F + "ar/bank-files/simulate"],
      n: "The file and its payments are saved in two steps with no transaction. If the second fails, the file stays 'loaded' with no payments and a reload is refused as a duplicate." });

  C.autoMatch = job("Queue refresher runs auto matching", "The minute sweep",
    [rd("docs", "Approved remittances not yet in matching become waiting", { docs: "Waiting" }),
     rd("bank", "Reads open payments"),
     rd("remits", "Reads each waiting remittance's lines"),
     rd("bpsql", "Reads the customer's open invoices"),
     rd("matches", "Skips anything someone holds a claim on"),
     wr("matches", "Pairs one payment with one remittance (or a group) and allocates the money"),
     wr("bank", "The payment: matched", { bank: "Matched" }),
     wr("docs", "The remittance: matched and allocated, or left for a person", { docs: "Matched" }),
     wr("audit", "Records each pairing")],
    { a: "QueueRefresher.RunAsync, MatchingService.RunAutoAsync" });

  C.matching = api("GET", F + "ar/matching", "ArCashController.Matching", "perm:finance.ar.view", "arDesk", FE + "desk-remittance-matching.component.ts:365",
    [rd("docs", "Remittances waiting or left for a person"),
     rd("bpsql", "The customers' invoices"),
     rd("bank", "Open payments and the last bank files"),
     rd("matches", "Recent matches and live claims"),
     rd("lockbox", "What is already in a Lockbox file")],
    { reply: "200 · everything Remittance Matching shows", n: "The page reloads this every minute." });

  C.claim = api("POST", F + "ar/matching/claims", "ArCashController.Claim", "perm:finance.ar.modify", "arDesk", FE + "desk-match-claims.service.ts:113",
    [wr("matches", "Holds the payment or remittance for this person for a short time")],
    { reply: "200 · the claim, or 409 if someone else holds it", n: "The screen renews the claim every 30 seconds and lists claims every 15." });

  C.match = api("POST", F + "ar/matching/match", "ArCashController.Match", "perm:finance.ar.modify", "arDesk", FE + "desk-matching-pad.component.ts:427",
    [rd("matches", "Refuses if someone else holds a claim"),
     rd("bpsql", "Checks the amounts against the customer's invoices"),
     wr("matches", "Writes the match and the allocation"),
     wr("bank", "The payment: matched", { bank: "Matched" }),
     wr("docs", "The remittance: matched and allocated", { docs: "Matched" }),
     wr("matches", "Drops this person's claims")],
    { reply: "200 · the payment panel", also: [F + "ar/matching/try"] });

  C.unmatch = api("POST", F + "ar/matching/{linkId:long}/unmatch", "ArCashController.Unmatch", "perm:finance.ar.modify", "arDesk", FE + "desk-remittance-matching.component.ts:486",
    [nt("Needs a reason; refused once the match is in a Lockbox file"),
     wr("bank", "The payment goes back to open", { bank: "Open" }),
     wr("docs", "The remittance goes back to waiting", { docs: "Waiting" }),
     wr("matches", "Deletes the match and its allocation"),
     wr("audit", "Records the unmatch, so auto match will not pair them again")],
    { reply: "200 · the overview" });

  C.lockbox = api("POST", F + "ar/lockbox/write", "ArCashController.WriteLockbox", "perm:finance.ar.modify", "arDesk", FE + "desk-cash-export.component.ts:84",
    [rd("docs", "Matched remittances not yet written"),
     rd("matches", "Their matches and allocations"),
     nt("Builds the 80-character Lockbox records; a main-account payment is refused"),
     wr("lockbox", "Saves the file whole and one record per line"),
     wr("docs", "Each remittance: exported", { docs: "Exported" }),
     wr("lockbox", "Checks the file's totals and saves the result")],
    { reply: "200 · the file's name and totals", also: [F + "ar/lockbox/plan"] });

  C.eod = api("POST", F + "ar/eod/run", "ArCashController.RunEod", "perm:finance.ar.modify", "arDesk", FE + "desk-cash-export.component.ts:142",
    [nt("Refused while any match still waits for a Lockbox file"),
     rd("bank", "Payments with money still unallocated"),
     wr("lockbox", "Writes the end-of-day file; unknown payers go to UNKN001P"),
     wr("bank", "Each payment: end of day", { bank: "End of day" })],
    { reply: "200 · the end-of-day file",
      n: "End of day does not check claims, so it can take a payment someone is matching by hand." });

  C.download = api("GET", F + "ar/lockbox-files/{id:long}", "ArCashController.DownloadLockbox", "perm:finance.ar.view", "arDesk", FE + "desk-cash-export.component.ts:8",
    [rd("lockbox", "Reads the file's text")],
    { reply: "200 · the .TXT file, saved by the browser" });

  C.import = app("lockboxImport", "A person imports the Lockbox file into Baseplan",
    [nt("Baseplan's LockBox_BOA import reads the downloaded file. This step is not in any repository here")],
    { n: "Nothing in the repository sends the file to Baseplan; someone imports the download." });

  C.settingsSave = api("PUT", F + "admin/agent-settings/{key}", "AdminController.Save", "perm:finance.ap.settings", "adminDesk", FE + "desk-admin-api.service.ts",
    [rd("roles", "A setting shared by AP and AR needs both Settings permissions"),
     rd("settings", "Reads the current value"),
     wr("settings", "Saves the new value and keeps the old one as a version")],
    { reply: "200 · the setting", also: [F + "admin/agent-settings/{key}/restore", F + "admin/agent-settings/{key}/reset"] });

  C.mailHealth = api("GET", F + "admin/mailboxes/" + W, "AdminController.Mailbox", "perm:finance.ap.settings", "adminDesk", FE + "desk-admin-mailboxes.component.ts",
    [rd("triage", "The mailbox's last round, errors and each message taken"),
     rd("settings", "Whether intake is on and its limits")],
    { reply: "200 · mailbox health", also: [F + "admin/mailboxes/" + W + "/failed/{id:long}/retry"] });

  C.library = api("GET", F + "admin/library/" + W, "AdminController.Library", "perm:finance.ap.settings", "adminDesk", FE + "desk-admin-library.component.ts",
    [rd("learning", "Learned supplier layouts and how each has performed")],
    { reply: "200 · the learning library", also: [F + "admin/library/layouts/{id:long}/withdraw"] });

  C.learnTest = job("Learning tester checks new learning", "Every 30 seconds",
    [rd("learning", "Finds candidate layouts and prompt versions not yet tested"),
     rd("docs", "Takes earlier reviewed documents"),
     out("gpt", "Re-reads them with the candidate", "tester"),
     wr("learning", "Records whether the candidate read better")],
    { src: "tester", a: "LearningTester: LearningEvaluator.RunAsync, PromptEvaluator.RunAsync" });

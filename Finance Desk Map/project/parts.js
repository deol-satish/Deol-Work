  // ---------- Parts of the system ----------
  var Y = { base: -4.6, data: 0, services: 4.4, screens: 8.8 };
  var GATE_Y = 7.6;
  var ZONE_DEPTH = 9.6;

  var SYSTEMS = [
    { id: "desk", label: "Finance desk (AP and AR)", short: "Finance desk", x0: -16.0, x1: 16.0, layers: ["data", "services", "screens"],
      gate: [-15.4, 15.6, -2.9, 4.5], gateLabel: "Finance API gate · Entra ID sign-in, then a desk permission",
      signIn: "Entra ID token", defaultModule: "OnsiteFinance.Api", openText: " have no sign-in rule in the code",
      epNote: "Every controller action of the finance API is listed (3 controllers, 85 actions), plus the /health check that Program.cs maps outside the controllers and lets in without sign-in. Every action needs a signed-in Entra ID user through the fallback policy in Program.cs; each action then checks a desk permission itself (finance.ap.view, .modify, .settings and the same for ar). That check is in the action body, so the list shows it as sign-in only. Routes are as callers see them behind the UAT ingress (onsiteliveuat-api.onsite.com.au/api/finance). Built from kofax-reviewed-rules, commit a8f2b0e, dated 3 December 2026; read from code, not tested." },
    { id: "filing", label: "Filing agent (on-premises)", short: "Filing agent", x0: 17.8, x1: 25.0, layers: ["data", "services"],
      epNote: "The filing agent is a Windows service with no API: it answers no requests. Built from kofax-reviewed-rules, commit a8f2b0e, dated 3 December 2026." },
    { id: "base", label: "Outside services", short: "Outside", x0: -16.0, x1: 25.0, layers: ["base"], ext: true, base: true }
  ];

  var META = {
    kinds: { bp: "CALLS BASEPLAN" },
    timer: "refresher", queue: "outbox", consumer: "poller",
    modules: { "OnsiteFinance.Api": "Finance API", "Minimal APIs": "Outside the controllers (Program.cs)" }
  };

  var NODES = {};
  function part(sys, id, def) { def.sys = sys; NODES[id] = def; }

  part("desk", "apDesk", { label: "AP desk", sub: "queue · review · triage", layer: "screens", pos: [-11.0, Y.screens, 0.4], shape: "monitor", size: [1.9, 1.1, 0.6],
    info: "The Accounts Payable side of the finance desk in Onsite Live, under apps/finance/ap: dashboard, queue, review of one invoice, and Triage for mail that is not an invoice.",
    refs: ["Web/fuse-angular/src/app/modules/admin/finance-desk/finance-desk.routes.ts:18-50", "desk-api.service.ts:27"] });
  part("desk", "arDesk", { label: "AR desk", sub: "remittances · matching", layer: "screens", pos: [-4.5, Y.screens, 0.4], shape: "monitor", size: [1.9, 1.1, 0.6],
    info: "The Accounts Receivable side, under apps/finance/ar: remittance review, Remittance Matching (bank payments against remittances), the Lockbox and end-of-day files.",
    refs: ["finance-desk.routes.ts:22-26", "desk-remittance-matching.component.ts:361-513"] });
  part("desk", "adminDesk", { label: "Desk admin", sub: "settings · mailboxes · learning", layer: "screens", pos: [2.0, Y.screens, 0.4], shape: "monitor", size: [1.9, 1.1, 0.6],
    info: "The admin pages: agent settings and their history, rules, email templates, mailbox health, the learning library and token usage. Either side's Settings permission opens them.",
    refs: ["finance-desk.routes.ts:29-50", "desk-admin-api.service.ts:12", "OnsiteFinance.Application/Access.cs:84-89"] });
  part("desk", "lockboxImport", { label: "Baseplan Lockbox import", sub: "done by a person", layer: "screens", pos: [9.5, Y.screens, 0.4], shape: "monitor", size: [1.9, 1.1, 0.6], ext: true,
    info: "Someone downloads the Lockbox file from the desk and imports it into Baseplan's LockBox_BOA import. No code here sends the file anywhere; the import itself is not in any repository.",
    refs: ["OnsiteFinance/db-scripts/finance/038-ar-lockbox-and-eod.sql:6-7", "desk-cash-export.component.ts:8-12"] });

  part("desk", "refresher", { label: "Queue refresher", short: "Queue refresher", sub: "inside the API", layer: "services", pos: [-12.5, Y.services, -4.0], shape: "clock", size: [1.1, 1.14, 0.6],
    info: "A background loop inside the finance API. It runs every minute, or one second after something asks it to (approving, opening the queue).",
    facts: [["Every minute, or on request", "Re-checks stale queue documents against Baseplan"], ["AP", "Moves subhire invoices to Triage, re-checks held ones, posts approved invoices to Baseplan (20 a sweep)"], ["AR", "Runs auto matching"], ["Every sweep", "Retries waiting emails; archives old documents between 1 and 5 am"]],
    refs: ["OnsiteFinance.Api/QueueRefresher.cs:11-120"] });
  part("desk", "poller", { label: "Mail poller", short: "Mail poller", sub: "inside the API", layer: "services", pos: [-9.0, Y.services, -4.0], shape: "workers", size: [1.3, 0.9, 0.7],
    info: "Watches the AP and AR mailboxes through Microsoft Graph every minute, when mail intake is switched on in Settings. It stops at start-up if no mailbox is set.",
    facts: [["Every minute", "Takes new mail from the AP inbox, then the AR inbox"], ["Each message", "Saves the raw email, reads its attachments into documents, or sends it to Triage"]],
    refs: ["OnsiteFinance.Api/MailPoller.cs:10-35", "OnsiteFinance.Application/MailIntake.cs:78"] });
  part("desk", "tester", { label: "Learning tester", short: "Learning tester", sub: "inside the API", layer: "services", pos: [-5.5, Y.services, -4.0], shape: "clock", size: [1.1, 1.14, 0.6],
    info: "Every 30 seconds it re-reads earlier documents with candidate learned layouts and prompt versions, and records whether they read better. It does not change queue documents.",
    facts: [["Every 30 seconds", "Tests new learning and prompt versions"]],
    refs: ["OnsiteFinance.Api/LearningTester.cs:7-19"] });
  part("desk", "outbox", { label: "Email outbox", short: "Email outbox", sub: "retries 1, 5, 15 min", layer: "services", pos: [-2.0, Y.services, -4.0], shape: "conveyor", size: [1.6, 0.5, 0.7],
    info: "Notices to suppliers and alerts to the AP team are queued here, tried at once, and retried after 1, 5 and 15 minutes before they are marked failed.",
    refs: ["OnsiteFinance.Application/Outbox.cs:39-118"] });

  part("desk", "access", { label: "Desk permissions", short: "Desk permissions", sub: "in each action", layer: "services", pos: [3.2, Y.services, 1.0], shape: "badge", size: [1.0, 1.0, 0.4],
    info: "After sign-in, every action asks for a desk permission: view, modify or settings, for AP or AR. They come from the user's Onsite Live roles, matched on the Entra group in the token.",
    names: "finance.ap.view, finance.ap.modify, finance.ap.settings, finance.ar.view, finance.ar.modify, finance.ar.settings",
    refs: ["OnsiteFinance.Application/Access.cs:10-120", "OnsiteFinance.Infrastructure/SqlRolePermissions.cs:8-25"] });
  part("desk", "reader", { label: "Reading pipeline", short: "Reading pipeline", sub: "upload · OCR · AI · checks", layer: "services", pos: [6.6, Y.services, -1.9], shape: "bot", size: [1.2, 1.2, 0.8],
    info: "Turns a file into a queue document: unpacks emails and zips, converts Office files, reads the text, asks what kind of document it is, extracts the fields, then checks them against Baseplan.",
    refs: ["OnsiteFinance.Application/IntakeService.cs:20-100", "OnsiteFinance.Application/UploadService.cs:52-267"] });
  part("desk", "office", { label: "LibreOffice", short: "LibreOffice", sub: "in the container", layer: "services", pos: [9.6, Y.services, 1.0], shape: "box", size: [1.4, 0.6, 0.9],
    info: "Word and Excel attachments are converted to PDF by LibreOffice running headless inside the API's own container.",
    refs: ["OnsiteFinance/Dockerfile:18-28", "OnsiteFinance.Infrastructure/LibreOffice.cs:66-79"] });
  part("desk", "automation", { label: "Automatic steps", short: "Automatic steps", sub: "after each upload", layer: "services", pos: [12.6, Y.services, -1.9], shape: "hex", size: [1.2, 0.5, 1.1],
    info: "What happens without a person once a document is read: subhire invoices go to Triage, statements are filed, sure splits are applied, and clean invoices under the limit are approved straight through.",
    refs: ["OnsiteFinance.Application/AutomationService.cs:38-130"] });

  part("desk", "docs", { label: "Documents", kind: "table", layer: "data", pos: [-13.6, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "One row per document with its pages, the fields read from it and how each was confirmed, its review status and its queue state.",
    names: "finance.Document, finance.DocumentPage, finance.DocumentField, finance.DocumentSplit, finance.SupplierChoice",
    refs: ["OnsiteFinance.Infrastructure/FinanceDbContext.cs:14-24, 72-115"] });
  part("desk", "audit", { label: "Audit trail", kind: "table", layer: "data", pos: [-11.6, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Every change by a person or by the system, append-only (a trigger refuses updates), and every AI call with its tokens.",
    names: "finance.AuditEvent, finance.ModelCall", refs: ["FinanceDbContext.cs:19-20, 101-107"] });
  part("desk", "triage", { label: "Triage and mail intake", kind: "table", layer: "data", pos: [-9.6, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "One row per email taken from a mailbox, the mailbox's progress, and the Triage items for mail that is not an invoice or a remittance.",
    names: "finance.MailIntake, finance.MailboxState, finance.TriageItem", refs: ["FinanceDbContext.cs:32-34, 131-141"] });
  part("desk", "mailq", { label: "Email outbox", kind: "table", layer: "data", pos: [-7.6, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Every email the desk sends or means to send, with its state and attempts.",
    names: "finance.EmailOutbox", refs: ["FinanceDbContext.cs:31, 130"] });
  part("desk", "exports", { label: "Exports to Baseplan", kind: "table", layer: "data", pos: [-5.6, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "One row per invoice sent to Baseplan with its state (claimed, sent, created, refused, unknown, stopped), and every attempt.",
    names: "finance.Export, finance.ExportAttempt", refs: ["FinanceDbContext.cs:29-30, 182-192", "OnsiteFinance.Domain/Export.cs:6-13"] });
  part("desk", "settings", { label: "Settings and templates", kind: "table", layer: "data", pos: [-3.6, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Agent settings per side, every earlier version, and the email templates (rows keyed template.ap or template.ar).",
    names: "finance.AgentSetting, finance.AgentSettingVersion", refs: ["FinanceDbContext.cs:21-22, 108-113", "db-scripts/finance/029-email-outbox-and-archive.sql:23-24"] });
  part("desk", "learning", { label: "Learning library", kind: "table", layer: "data", pos: [-1.6, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Supplier layouts the desk has learned from reviewed documents, their versions and changes, and prompt trials.",
    names: "finance.SupplierLayout, finance.LearningVersion, finance.LearningChange, finance.PromptTrial", refs: ["FinanceDbContext.cs:25-28, 116-129"] });
  part("desk", "remits", { label: "Remittances", kind: "table", layer: "data", pos: [0.4, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5],
    info: "The payment advice read from a remittance, and its lines: which invoices the customer says they paid.",
    names: "finance.RemittancePayment, finance.RemittanceAllocation", refs: ["FinanceDbContext.cs:88-91"] });
  part("desk", "bank", { label: "Bank payments", kind: "table", layer: "data", pos: [2.4, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Each bank file loaded and each payment in it, with how much is still outstanding and where it stands: open, matched or end of day.",
    names: "finance.BankFile, finance.BankTransaction", refs: ["FinanceDbContext.cs:144-150", "db-scripts/finance/036-ar-bank-transactions.sql"] });
  part("desk", "matches", { label: "Cash matches", kind: "table", layer: "data", pos: [4.4, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5],
    info: "Each pairing of a bank payment with remittances and how the money is allocated, plus the short claims people hold while they match by hand.",
    names: "finance.CashMatch, finance.CashAllocation, finance.CashClaim, finance.CashClaimTakeOver", refs: ["FinanceDbContext.cs:157-181", "db-scripts/finance/037-ar-matching-and-allocation.sql", "053-cash-match-claims.sql"] });
  part("desk", "lockbox", { label: "Lockbox files", kind: "table", layer: "data", pos: [6.4, Y.data, -1.5], shape: "db", size: [1.5, 0.55, 1.5],
    info: "The Lockbox and end-of-day files, kept whole in the Content column, and one record per line written.",
    names: "finance.LockboxFile, finance.LockboxRecord", refs: ["FinanceDbContext.cs:171-177", "db-scripts/finance/038-ar-lockbox-and-eod.sql:54"] });
  part("desk", "roles", { label: "Onsite Live roles", kind: "table", layer: "data", pos: [8.4, Y.data, 1.9], shape: "db", size: [1.5, 0.55, 1.5], ext: true,
    info: "Onsite Live's own role tables, in the same database. The six finance permissions are ticked per role in Onsite Live Settings, Roles; the desk reads them, never writes them.",
    names: "dbo.Role, dbo.RolePermissionMapper, dbo.Permission", refs: ["OnsiteFinance.Infrastructure/SqlRolePermissions.cs:8-25", "db-scripts/finance/022-desk-permissions-in-onsitelive-roles.sql"] });

  part("filing", "filer", { label: "Filing agent", short: "Filing agent", sub: "Windows service", layer: "services", pos: [21.4, Y.services, 0.0], shape: "workers", size: [1.3, 0.9, 0.7],
    info: "A Windows service that, every minute, copies new files under a blob folder to a network share and stamps each blob as copied. Committed settings map finance/ap/SubhireDocs to the Kofax share.",
    issue: "No deployment for it is in the repository. Until it is installed on a server inside the network, subhire PDFs stay in blob storage only.",
    facts: [["Every 60 seconds (FilingAgent:EverySeconds)", "Copies uncopied blobs to the share"]],
    refs: ["OnsiteFinance/OnsiteFinance.FilingAgent/Program.cs:8-105", "OnsiteFinance/OnsiteFinance.FilingAgent/appsettings.json:13"] });
  part("filing", "share", { label: "Kofax scan share", kind: "table", layer: "data", pos: [21.4, Y.data, 0.0], shape: "docs", size: [1.3, 0.8, 1.0], ext: true,
    info: "The file share AP already uses for scanned documents. The agent writes each file once and never overwrites.",
    names: "\\\\ONSSYDFS01\\commondata$\\ScannedAP\\SubhireDocs", refs: ["OnsiteFinance.FilingAgent/appsettings.json:13"] });

  part("base", "entra", { label: "Entra ID", sub: "sign-in", layer: "base", pos: [-13.5, Y.base, 0.4], shape: "badge", size: [1.0, 1.0, 0.4], ext: true,
    info: "Issues the token the desk sends. It is the same Entra app as the Onsite Live screens and API, so one sign-in covers both.",
    refs: ["OnsiteFinance.Api/Program.cs:14-15", "Azure/k8s/Uat/finance-configmap.yaml:16-19"] });
  part("base", "mailbox", { label: "AP and AR mailboxes", sub: "Microsoft Graph", layer: "base", pos: [-10.0, Y.base, 0.4], shape: "mail", size: [1.1, 0.75, 0.7], ext: true,
    info: "The inboxes suppliers and customers write to. The desk lists new mail, downloads each message whole, and moves it to Processed or Inbox/Triage.",
    refs: ["OnsiteFinance.Infrastructure/GraphMailbox.cs:16-159"] });
  part("base", "ocr", { label: "Document Intelligence", sub: "OCR, prebuilt-read", layer: "base", pos: [-6.6, Y.base, 0.4], shape: "cloud", size: [1.5, 0.95, 1.0], ext: true,
    info: "Azure Document Intelligence reads the words and their positions from each page.",
    refs: ["OnsiteFinance.Infrastructure/Reading.cs:34-59"] });
  part("base", "decision", { label: "Decision classifier", sub: "Azure AI", layer: "base", pos: [-3.2, Y.base, 0.4], shape: "bot", size: [1.2, 1.2, 0.8], ext: true,
    info: "Answers configured questions over the text: what kind of document is this, and which pages start a new invoice.",
    refs: ["OnsiteFinance.Infrastructure/Reading.cs:93-152"] });
  part("base", "gpt", { label: "GPT model", sub: "Responses API", layer: "base", pos: [0.2, Y.base, 0.4], shape: "bot", size: [1.2, 1.2, 0.8], ext: true,
    info: "Extracts the fields as structured data: supplier ABN and bank details, PO, invoice number, date and totals for AP; payer and lines for AR.",
    refs: ["OnsiteFinance.Infrastructure/Reading.cs:214-309"] });
  part("base", "bpsql", { label: "Baseplan (replica)", sub: "SQL views and synonyms", layer: "base", pos: [3.8, Y.base, 0.4], shape: "db", size: [1.5, 0.55, 1.5], ext: true,
    info: "Baseplan's replicated database, read through synonyms and views for suppliers, purchase orders, supplier and customer invoices. Results are cached for five minutes.",
    names: "dbo.SupplierMaster, dbo.CustomerMaster, ref.vw_BaseplanPurchaseOrder, ref.vw_BaseplanPoInvoiced, ref.vw_BaseplanSupplierInvoice, ref.vw_BaseplanSupplierDetail, ref.vw_BaseplanCustomerInvoice, dbo.PO_Orders, dbo.PO_OrderDetails",
    refs: ["OnsiteFinance.Infrastructure/SqlBaseplanLookup.cs:16-360", "db-scripts/finance/027-baseplan-synonyms-and-views.sql"] });
  part("base", "bprest", { label: "Baseplan API", sub: "MobilityAPI", layer: "base", pos: [7.4, Y.base, 0.4], shape: "cloud", size: [1.5, 0.95, 1.0], ext: true,
    info: "Baseplan's REST gateway. The desk logs in, creates a creditor invoice from a PDF it has placed in the export folder, and can look the invoice up again. It replies with an invoice ID, not a verdict.",
    issue: "Export also needs Finance:Export:Folder, which is set only in the Dev settings. On UAT the git config also has the API switched off, so nothing posts there as the code reads.",
    refs: ["OnsiteFinance.Infrastructure/BaseplanApi.cs:56-149, 214-248", "Azure/k8s/Uat/finance-configmap.yaml:39-41"] });
  part("base", "smtp", { label: "SMTP2GO", sub: "outgoing email", layer: "base", pos: [11.0, Y.base, 0.4], shape: "mail", size: [1.1, 0.75, 0.7], ext: true,
    info: "Sends the desk's email. The sender refuses to start unless every message is redirected to a test address, or real recipients are allowed in settings.",
    refs: ["OnsiteFinance.Infrastructure/SmtpEmailSender.cs:14-51"] });
  part("base", "blob", { label: "Blob storage", sub: "finance-storage", layer: "base", pos: [15.0, Y.base, 0.4], shape: "cloud", size: [1.5, 0.95, 1.0], ext: true,
    info: "Holds each document's PDF, the raw emails, uploaded containers, and the filed statements and subhire PDFs. Old documents are moved to the Cold tier.",
    names: "sources/{id}.pdf, arrivals/, mail/{ap|ar}/{date}/, finance/ap/Supplier Statements/, finance/ap/SubhireDocs/",
    refs: ["OnsiteFinance.Infrastructure/BlobPageStore.cs:13-66", "OnsiteFinance.Application/SubhireFiling.cs:9, 92"] });

  var TOWERS = [
    { id: "tw_fin", c: "FinanceController", label: "Documents and review", x: -12.0, z: -1.9,
      note: "48 endpoints for both sides: the queue, one document, its fields, Baseplan supplier and PO searches, Triage, merge, split, approval and export. The workspace in the route is ap or ar." },
    { id: "tw_ar", c: "ArCashController", label: "Cash matching", x: -7.0, z: 1.0,
      note: "Bank files, matching, claims, Lockbox and end of day. Loading a bank file by hand works only on Dev: the CommBank feed is not connected yet." },
    { id: "tw_admin", c: "AdminController", label: "Admin", x: -1.5, z: -1.9,
      note: "Settings, mailbox health, learning library, connections and token usage. Either side's Settings permission opens it; a setting shared by AP and AR needs both." }
  ];
  var TILE = { w: 1.3, d: 1.1, pitch: 0.046, h: 0.036 };
  var STATIC_LINKS = [["reader", "office"], ["reader", "automation"], ["filer", "share"], ["access", "roles"]];

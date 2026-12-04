# CAC (Communication and Action Centre)

Notes on the CAC module: its domain entities, lookup values, application-layer commands and queries, and external calls. This work is archived and no longer in use.

## What it is

CAC is a workflow and notification engine. Everything it handles is an **Action** (an alert, a purchase requisition, an off-hire or on-hire request), classified by **ActionType** and **ActionSubType**, moved through an **approval workflow**, discussed in **comments**, and announced through **in-app and email notifications**. All key entities inherit from `BaseAuditableEntity` for change tracking.

## Entity diagram

![CAC entity diagram](cac-entity-diagram.png)

`cac-entity-diagram.png` (an AI-generated sketch from 28 Oct 2025) shows Action (Status, Subject, Occurrence DateTime, Workflow Data) pointing to ActionType (Name, Title, Subject) which points to ActionSubType (Name, Title, Subject); Action to Configuration (Auto-Resolve, ReminderInterval, EscalationTimeframe, NotificationPreference) to EmbeddedApplication (Type); and Action to ActionApprovalWorkflow (UserAssignment, Status, ApprovalOrder, BranchAssignment, DecisionReason) to EmailTemplate (TemplateId, VersionId, IsActive) to Notification (Read, Recipient, SentTimestamp, DeliveryMethod). It is a simplification: the real model also has comments, workflow events, email providers and Whispir mappings, below.

## Core entities

### Action

The central entity. Tracks status (New, In Progress, Resolved, Archived and the rest below), subject, occurrence date/time and workflow metadata. Linked to approval workflows, notifications and comments.

### ActionApprovalWorkflow

The approval lifecycle of an action: workflow status (Auto-resolved, Do Not Escalate, Escalated, Done), approval order, branch assignment, escalation logic and decision reasons, for multi-level approval tracking.

### ActionComment

Comments and chat history on an action, with timestamps. User-tracking fields exist but were commented out.

### ActionWorkflowEvent

Events in the workflow lifecycle (reminders, escalations): event type, timestamp, success status.

### Configuration

Workflow behaviour per action type and sub-type: auto-resolution and escalation rules, reminder intervals and timing, notification preference (in-app, email or both).

## Lookups

### ActionStatus (database lookup)

Integer ids for performance.

| Status | Code |
| --- | --- |
| None | 0 |
| New | 111 |
| Auto-resolved | 222 |
| Done | 333 |
| Do Not Escalate | 444 |
| Escalated | 555 |
| Reminder | 666 |
| Reminder Sent | 777 |
| Open | 888 |
| In Progress | 889 |
| Reject | 890 |
| Approved | 891 |
| Completed | 892 |
| Cancelled | 999 |

The C# `ActionStatus` enum differs slightly: it adds `Resolve (223)`, names 890 `Rejected`, and has no `Completed (892)`.

### ActionType

| Name | Id | Title | Workflow name |
| --- | --- | --- | --- |
| Alert | 1 | Alert Request | alert |
| Purchase Requisition | 2 | Purchase Requisition | purchase_requisition |

The C# enum also defines `OffHireRequest (3)` and `OnHireRequest (4)`. The ApplyEasy integration later added `ApplyEasy (5)` (see [../applyeasy/README.md](../applyeasy/README.md)).

ActionType links to ActionSubType, Actions and Configurations.

### ActionSubType

| Id | Name | Type | Title | Subject |
| --- | --- | --- | --- | --- |
| 51 | Out Side Branch Not Hire | 1 | Equipment outside branch and not on hire | Outside Branch and Not on Hire - Action Required |
| 52 | In Side Branch On Hire | 1 | Equipment inside the branch and on hire | Inside the Branch and On Hire - Action Required |
| 53 | Out Side Branch Stood Down Used | 1 | Equipment outside branch, stood down and being used | Outside Branch, Stood Down and Being Used - Action Required |
| 54 | Out Side Branch Off Hired Used | 1 | Equipment outside branch, off hired and being used | Outside Branch, Off Hired and Being Used - Action Required |
| 61 | Purchase Requisition | 2 | Purchase Requisition | Purchase Requisition |
| 62 | Supplier Sub-Request | 2 | Purchase Requisition Request (Supplier) | Purchase Requisition (Supplier) |
| 63 | Sub Hire PR | 2 | Purchase Requisition | Purchase Requisition |

C# enum names for 61-63: `PurchaseRequest`, `PurchaseRequestSupplier`, `SubHirePurchaseRequest`. ApplyEasy added `BaseplanCustomerCreationFailure (71)`.

### EmbeddedApplicationType

| Id | Type |
| --- | --- |
| 0 | All |
| 1 | Connect |
| 2 | OnStock |
| - | NULL |

`EmbeddedApplicationTypeDetail` links embedded applications to the action types they show.

## Notifications and email

- **EmailProvider**: lookup of email providers (SendGrid, Whispir) that decides which backend sends a message.
- **EmailTemplate**: template id, version id and active flag, linked to an EmailProvider and to WhispirHotfieldMapping.
- **WhispirHotfieldMapping**: maps Whispir hotfields to internal message fields for placeholder substitution.
- **Notification**: in-app and email notifications; read/unread, recipient, sent timestamp, delivery method, soft removal.

## Application layer

### Action commands

| Command | What it does |
| --- | --- |
| `ActionNotifyCommand` | Delegates to the action service for the action type; returns action view models. |
| `ActionArchiveCommand` | Archives actions, in bulk by id or automatically for AutoResolve/Resolve statuses. |
| `ActionAutoArchiveCommand` | Archives resolved (AutoResolve or Resolve) actions older than 6 days and removes their notifications. |
| `ActionAutoResolvedCommand` | Archives all Resolve/AutoResolve actions older than 6 days not already archived, marks their notifications removed, returns the count. Exposed by an API endpoint that Onsite did not appear to use. |
| `ActionCommentCommand` | Adds comments with file attachments; manages chat history, sends notifications, updates PR2Pay status, writes audit log; distinguishes requester from approver comments. |
| `ActionDoNotEscalateCommand` | Sets "Do Not Escalate" and creates workflow events so the action is not escalated automatically. |
| `ActionEscalatedCommand` | Escalates actions past their escalation threshold; moves Purchase Requisitions to the next approver after 7 days of inactivity. |
| `ActionManualResolvedCommand` | Resolves device alerts by calling the external resolve API, then sets status Resolved. |
| `ActionRemindCommand` | Sets ReminderSent and creates reminder workflow events, timed from configuration. |
| `ActionRejectCommentCommand` | Adds rejection comments (optional attachments) to chat history with audit logging. |
| `PRActionCommand` | Core Purchase Requisition approve/reject: partial approvals and rejections, line items, audit log, rules-engine notifications. |
| `SendReminderEmailCommand` | Processes scheduled reminder events, sends reminder emails through the rules engine, updates event status. |
| `ActionViewModel` | Response model holding the action id. |

### Action common

| Type | Role |
| --- | --- |
| `ActionBase` | Abstract base for action processors: configuration lookup, status/type management, workflow processing, rules engine, audit trail, notification creation, JSON helpers. |
| `ActionButton` / `IActionButton` | UI button states: Do Not Escalate, Reminder, Resolve, Reject, Approve, Request Info. |
| `ActionProcessor` | Runs the chosen action implementation. |
| `ActionService` / `IActionService` | Factory that picks the processor by action type (Alert, Purchase Requisition) and subtype. |
| `IAction` | Contract: `ProcessAction`. |
| `AlertAction` | Creates alert actions with status New and applies the alert-creation rules workflow. |
| `PurchaseRequisitionAction` | Creates and updates PR actions; approval hierarchies, delegated approvers and authorisation supervisors; line items and suppliers; internal notes and chat; detailed audit trail; PR2Pay integration; cancellation requests; child actions. |
| `PurchaseRequisitionSupplierAction` | Supplier sub-request actions with a simpler workflow than the main PR. |

### Action queries

| Query | Returns |
| --- | --- |
| `GetActionByIdQuery` | One action with type/subtype, approval workflows and events, comments and chat, line items from the active workflow, button states by user permission and status, approver lists. |
| `GetActionListQuery` | Paged, filtered, sorted action list (Syncfusion grid); filters by embedded application type, excludes cancelled requests from action-required lists, sets alert button states. |
| `GetChildActionListQuery` | Child actions of a parent, filtered to the user's authorised branches. |

### Common

| Type | Role |
| --- | --- |
| `BaseCacRequestHandler` | Base handler: DB context, audit service, `GetConfig`, `GetAllActionTypes`, `GetAllActionStatuses`, user branch lookup, JSON deserialisation, audit logging, status management, PR text formatting. |
| `Helper` | Email template type constants, HTML style constants for emails, enum display names and conversion, HMAC-SHA256 hashing, timestamp validation, user branch lookup via API, supplier and PO manager lookups, approval status / user type / timing constants. |
| `ICacDbContext` | DbSets for actions, comments, workflows, events, notifications, email templates, configurations, action types and statuses, Whispir mappings, embedded application types, and the `GetActionList` view. |
| `IExternalApiService` | External calls: update PR2Pay status, resolve device alerts. |
| `IActionSubject`, `ActionSubject`, `ActionSubjectProcessor` | Build alert subjects from the equipment JSON. |
| `PRSubject` | Purchase Requisition subjects, including single-source purchase formatting. |

### Enums

- `ActionStatus`: None 0, New 111, AutoResolve 222, Resolve 223, Done 333, DoNotEscalate 444, Escalated 555, Reminder 666, ReminderSent 777, Open 888, InProgress 889, Rejected 890, Approved 891, Cancelled 999.
- `ActionType`: Alert 1, PurchaseRequisition 2, OffHireRequest 3, OnHireRequest 4; `ActionSubType`: PurchaseRequest 61, PurchaseRequestSupplier 62, SubHirePurchaseRequest 63.
- `EventType`: workflow event types (DoNotEscalate, Reminder and others).
- `Pr2PayPRStatus`: PR2Pay status codes (InProgress and others).

## External calls

From `CAC.Infrastructure.Common`:

- `UpdateStatusToPR2Pay`: calls the PR2Pay API to update a purchase request's status.
- `ResolveDeviceAlert`: calls an Azure Function endpoint to mark a device alert resolved.

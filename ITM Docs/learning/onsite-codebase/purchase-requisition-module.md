# Purchase Requisition (PR2Pay) Module

Map of the Onsite Live Purchase Requisition module: backend commands and queries, frontend components and services, workflows and storage. From `Misc/Tutorials Imp Info/Purchase Requisition Module README` (last updated October 2025).

## Backend - Application layer

**Location:** `OnsiteLiveV2/OnsiteLiveV2.Application/PurchaseRequisition/`

CQRS with MediatR: commands for writes, queries for reads (see [mediatr-imediator-isender.md](mediatr-imediator-isender.md)).

### Commands (`Command/`)

| File | Does |
|---|---|
| `UpsertPurchaseRequisitionCommand.cs` | Create or update a PR: fraud score checks on line items, CAC integration, PR number generation, audit trail, single-source validation, quote file processing. Update path explained in [automapper-update-in-place.md](automapper-update-in-place.md). |
| `CancelPurchaseRequisitionCommand.cs` | Cancel a PR and notify CAC. Only active PRs (not Approved/Rejected/Cancelled) can be cancelled. |
| `ArchivePurchaseRequisitionCommand.cs` | Background process: archives PRs approved or cancelled more than 7 days ago. |
| `DeletePurchaseRequisitionCommand.cs` | Delete one draft PR. |
| `DeleteMultiplePurchaseRequisitionCommand.cs` | Bulk delete draft PRs. |
| `UpdatePurchaseRequisitionStatusCommand.cs` | Change status (Draft, Submitted, Approved, Rejected, ...). |
| `UpsertPurchaseRequisitionCACIdCommand.cs` | Store the CAC GUID after successful CAC integration. |
| `POCreationLookUpCommand.cs` | Purchase Order creation lookup. |

### Queries (`Queries/`)

| File | Does |
|---|---|
| `GetAllPurchaseRequisition.cs` | Non-archived PRs for the user, by branch access (header info: status, amounts, creation). |
| `GetAllArchivedPurchaseRequisition.cs` | Archived PRs (approved/cancelled, older than 7 days). |
| `GetPurchaseRequisitionDetail.cs` | Full PR: line items, quotes, approvers, suppliers, lookups (branches, SSA types, GL codes). |
| `GetPurchaseRequisitionRequestLineItems.cs` | Line items for one PR. |
| `CopyPurchaseRequisitionRequestDetail.cs` | Copy an existing PR for quick resubmission. |
| `DownloadPurchaseOrderQuery.cs` | Download the PO PDF from the external report service. |
| `GenerateNewRQNumberQuery.cs` | New PR number, format `PO-{Year}-{Sequence}` (for example `PO-2025-001`). |
| `GetUsersAllSSATypes.cs` | Single Source Approval (SSA) types available to the user. |

### Common (`Common/`)

| File | Does |
|---|---|
| `PurchaseRequisitionMappingProfile.cs` | AutoMapper profile; serialises nested objects (line items, quotes, approvers) to/from JSON. |
| `PurchaseRequisitionRequestDetail.cs` | Main DTO for a full PR. |
| `PurchaseRequisitions.cs` | List-view DTO (header only). |
| `PurchaseRequisitionStatus.cs` | Status enum: Draft, New, Approved, Rejected, Cancelled, ... |
| `BaseAuditHandler.cs` | Base class with audit logging. |
| `PurchaseOrderRequestHeader.cs` | PO request header model. |
| `PurchaseOrderResponse.cs` | PO operation response. |
| `DownloadPurchaseOrderResult.cs` | PDF bytes + file name for PO download. |
| `UpdatePurchaseRequisitionStatusModel.cs` | Status update model. |
| `UpsertPurchaseRequisitionCACIdModel.cs` | CAC id update model. |

## Frontend - Web layer

**Location:** `Web/fuse-angular/src/app/modules/admin/prs/` (Angular, Syncfusion grids, Material UI).

### Components

| Folder | Component |
|---|---|
| `pr/` | Module container with the router outlet. |
| `pr-list/` | Active PR grid: sort, filter, page, multi-select for bulk actions, status indicators; View, Edit, Copy, Delete, Cancel. |
| `pr-archieve-list/` | Archived PR grid. |
| `new-pr/` | Create/edit form: supplier (existing or new), branch and delivery address, line items, approver hierarchy view, fraud score, CAC status, save draft and submit. |

Sub-components of `new-pr/`:

| Folder | Purpose |
|---|---|
| `pr-line-items/` | Catalogue search and selection, non-catalogue entry, quantity/price/GST, GL coding, equipment number, sub-hire linking. |
| `pr-document-uploads/` | Multiple quote uploads, validation against line items, winner selection, size/type checks. |
| `single-source-purchase-details/` | SSA type, justification, supporting documents. |
| `hire-item-dialog/` | Pick items from an existing hire agreement: hire number search, line selection, equipment mapping. |
| `copyprdialog/` | Copy an existing PR. |
| `new-supplier/` | Request a new supplier. |
| `byte-content-viewer/` | PDF viewer for PO reports. |

### Services (`services/`)

`pr.service.ts` - all PR API calls:

- `getAllPRs()`, `getAllArchievedPRs()`, `getPrDetails()`
- `upsertPRs()`, `deleteDraftPRs()` / `deletePRs()`, `cancelPR()`, `copyPr()`
- `getCatalogues()` / `getCataloguesByParam()` - catalogue search (backed by [product-selection-azure-search.md](product-selection-azure-search.md))
- `getApproverTreeData()` - approver hierarchy
- `uploadPRWithFiles()` - quotes with validation
- `getHireItemsByNumber()`, `getEquipmentNumberSelect()`
- `getPOReportNumber()` - PO report download

Others: `supplier.service.ts` (suppliers), `pr-alert.service.ts` (notifications), `data-model.service.ts` (dummy data, deprecated), `PRCommonUtilities.ts` (shared helpers).

### Models (`services/models/`)

- `pr.model.ts` - `PR`, `PurchaseRequisitionRequestLineItems`, `PurchaseRequisitionRequestQuotes`, `QuoteFiles`, `PurchaseRequisitionApprover`, `SingleSourcePurchaseDetails`, `PurchaseRequisitionSubHireDetails`
- `supplier.model.ts` - new/old supplier details, branches, contracts
- `catalogue.model.ts` - catalogue items

## Workflows

**Create a PR:** choose branch and supplier; add line items (catalogue or manual); upload quotes if required; system fetches the approver hierarchy and runs fraud score checks; save as draft or submit; submit integrates with CAC; audit trail written.

**Approve a PR:** approver is notified; reviews details and fraud flags; approves or rejects with comments; CAC is notified; status and audit updated.

**PR to PO:** approved PR becomes a Purchase Order; PO number generated and linked; PDF generated; supplier notified; financial approval if required.

## Key features

- Fraud scoring for high-risk purchases
- Real-time CAC integration
- Multi-level approvals by amount and item type
- Approval delegation
- Single-source purchase workflow with justification
- Sub-hire linking to hire agreements
- Multi-quote upload with winner selection
- Full audit trail
- Auto-archive 7 days after completion

## Storage

Table `PurchaseRequisitions`: header columns (supplier, branch, amounts, status) plus a `JsonObject` column holding serialised line items, quotes, approvers, sub-hire details, single-source details and new/old supplier info.

## Security

- Users see only PRs for branches they can access.
- Role-based permissions for create, edit, delete, approve.
- Bearer token auth on API calls; API key validation for external integrations.

## Developer notes

1. Call APIs through the service layer, never directly from components.
2. Log every significant operation to the audit trail.
3. Validate on both client and server.
4. Handle CAC integration failures with retry and user notification.
5. Test that high-risk items trigger the right approval path.
6. Support draft saving for long forms.

## Stack

Backend: C# / .NET, EF Core, MediatR, AutoMapper, HttpClient. Frontend: Angular, Syncfusion, Angular Material, RxJS, TypeScript.

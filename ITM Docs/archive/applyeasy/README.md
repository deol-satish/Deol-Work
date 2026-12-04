# ApplyEasy (CreditorWatch) Credit Application Integration

Notes on the ApplyEasy integration: how credit applications were pulled from CreditorWatch, stored in the Onsite Live database, and turned into Baseplan customers. This work is archived and no longer in use.

Field-level detail is in [field-mapping.md](field-mapping.md). Redacted sample payloads are in [samples/](samples/).

## What it was

ApplyEasy is CreditorWatch's online credit application product. Onsite customers filled in one of two ApplyEasy forms:

- **Credit application** (50 fields in form version 1)
- **Major Accounts application** (39 fields)

CreditorWatch runs its own decision rules on each submission and returns a recommended decision (Approve / Refer) with the rules that fired, plus a final decision set by Onsite credit staff (Approved / Refer / Rejected).

The integration was an Azure Function (.NET isolated worker) that:

1. Called the ApplyEasy API (`https://api.creditorwatch.com.au`) with a service account to fetch applications for each form.
2. Mapped each application into the `AE.Application` table in the Onsite Live database (see `AEMappingHelper` in [field-mapping.md](field-mapping.md)).
3. Created the customer in Baseplan through the OnLink Baseplan API / the `OnFlow.uspApplyEasyCreateCustomer` stored procedure.
4. Raised a CAC action when Baseplan customer creation failed.

## How data is received

The API returns one JSON document per application:

```text
application
  uid, referenceNumber, processingStatus (DRAFT | COMPLETE), formVersion
  recommendedDecisions { decision, reason[] }   e.g. "Rule: Adverse Directorship >= 1 | Value: 8"
  finalDecision { decision }
  currentStatus { name, updatedDate, updatedBy } (form version 2 payloads)
  tags [ { name } ]                               e.g. "National", "NSW/ACT", "VIC", "DAL Required"
  fields [ { name, isObject, isMultipleObject, value, objectFields[][] } ]
  submittedDate, createdDate, updatedDate
_cached   (Unix timestamp of CreditorWatch's cache)
```

Every form answer is an entry in `fields`. Simple answers carry `value` (a string, number, or a list such as `["National"]`). Compound answers (company, addresses, directors, file uploads) set `isObject: true` and carry `objectFields`, a list of objects each made of `{ name, isObject, value }` pairs. `isMultipleObject: true` means more than one object is allowed (for example several directors under `individual`).

Uploaded documents (driver's licence, supporting documents) come back only as a `uid` reference, not the file.

### Decision rules seen in the data

CreditorWatch rules that appeared in `recommendedDecisions.reason`:

- Ip Address Country not in AU
- Number of Defaults >= 1
- Years Trading < 1
- Adverse Directorship >= 1
- GST Registered = No
- Company Status = Inactive
- Previously Applied >= 1
- Director Change > 0 in the last 6 months
- Risk Alert = Yes

### Bulk fetch result shape

A bulk run returned a summary wrapper:

```json
{
  "formsProcessed": 2,
  "applicationsProcessed": 178,
  "applications": [
    {
      "uid": "...",
      "referenceNumber": "...",
      "processingStatus": "COMPLETE",
      "recommendedDecisions": { "decision": "Approve", "reason": ["Rule: ... | Value: ..."] },
      "finalDecision": { "decision": "Approved" },
      "currentStatus": { "name": "Approved", "updatedDate": "2026-03-02 14:29:52", "updatedBy": "<staff name>" }
    }
  ],
  "errors": 0
}
```

The archived run (statuses updated 23 Feb 2026 to 31 Mar 2026) held 178 applications from 2 forms: 100 DRAFT and 78 COMPLETE. Current statuses were Draft 100, Approved 59, Esignature Requested 16, Refer 2, Rejected 1.

## How data is stored

Table `AE.Application` in the Onsite Live database. Frequently queried values have their own columns; everything else is kept as JSON so no answer is lost and new form fields do not break the schema.

| Column | Source |
| --- | --- |
| `Uid` | `application.uid` |
| `FormId` | ApplyEasy form id, passed in by the caller (not in the API response) |
| `ReferenceNumber` | `application.referenceNumber` |
| `ProcessingStatus` | `application.processingStatus` |
| `FormVersion` | `application.formVersion` |
| `CompanyUid`, `CompanyAbn`, `CompanyAcn`, `CompanyTradeName`, `CompanyRegisteredName`, `CompanyDateCommenced`, `CompanyBusinessStructure`, `CompanyGstRegistered` | `company` object |
| `FullName`, `PrimaryEmail`, `Mobile` | contact fields |
| `RegisteredAddressCity`, `RegisteredAddressPostcode`, `RegisteredAddressCountry` | `registeredAddress` object |
| `State` | `pleaseSelectWhichStateYouAreApplyingFor` (first element if a list) |
| `EstimatedMonthlySpend` | `estimatedMonthlySpend`, parsed to decimal |
| `SubmittedDate`, `CreatedDate`, `UpdatedDate` | application dates |
| `TagsJson` | `application.tags` |
| `RegisteredAddressJson` | remaining `registeredAddress` parts (uid, addressLine1, addressLine2, state) |
| `AdditionalFieldsJson` | every field not mapped to a column |
| `RecommendedDecisionsJson` | `application.recommendedDecisions` |
| `FinalDecisionJson` | `application.finalDecision` |

Null handling: nullable columns store `NULL`; JSON columns store `{}` or `[]` when empty.

## CAC database changes

Two enum values were added to the CAC (Communication and Action Centre) database so a failed customer creation shows up as an action:

- `ActionType`: `ApplyEasy = 5`
- `ActionSubType`:

```csharp
[Display(Name = "Baseplan Customer Creation Failure")]
BaseplanCustomerCreationFailure = 71
```

See [../cac/README.md](../cac/README.md) for the rest of the CAC model.

## Customer creation stored procedure

`OnFlow.uspApplyEasyCreateCustomer` creates the Baseplan customer from an application and returns the new customer id, a success flag and an error message. Test call used during development (Onsite's own company details as a test applicant; contact values replaced with placeholders):

```sql
DECLARE
    @CustomerId     INT,
    @RanSuccessful  BIT,
    @ErrMessage     VARCHAR(MAX);

EXEC OnFlow.uspApplyEasyCreateCustomer
    @billingName        = 'TESTING SP ONSITE RENTAL GROUP OPERATIONS PTY LTD',
    @billingStreetNo    = NULL,
    @billingStreetName  = '201 MILLER STREET ''01'' SUITE 1 LEVEL 1',
    @billingStreetType  = NULL,
    @billingSuburb      = 'NORTH SYDNEY',
    @billingState       = 'NSW',
    @billingPostcode    = '2060',
    @billingCountry     = NULL,

    @billingContact     = NULL,
    @billingPhoneW      = '555 22 555',
    @billingMobile      = '<mobile>',
    @billingEmail       = '<email>',

    @deliveryName       = NULL,
    @deliveryStreetNo   = NULL,
    @deliveryStreetName = '21 Cox Place',
    @deliveryStreetType = NULL,
    @deliverySuburb     = 'Glendenning',
    @deliveryState      = 'NSW',
    @deliveryPostcode   = '2761',
    @deliveryCountry    = 'Australia',

    @deliveryContact    = NULL,
    @deliveryPhone      = '<mobile>',

    @ACNO               = '126102485',
    @ABN                = '74126102485',
    @CreditLimit        = 50,

    @customerId         = @CustomerId OUTPUT,
    @ranSuccessful      = @RanSuccessful OUTPUT,
    @errorMessage       = @ErrMessage OUTPUT;

SELECT
    @RanSuccessful AS ranSuccessful,
    @CustomerId    AS customerId,
    @ErrMessage    AS errorMessage;
```

## Deleting old application records

Procedure for deleting applications created earlier than 23 Feb 2026 from production. `CreatedDate` is the cut-off column because it always has a value; `SubmittedDate` or `UpdatedDate` could be used instead if the business rule calls for it.

Preview first:

```sql
SELECT *
FROM [onsitelive-db-prod].[AE].[Application]
WHERE CreatedDate < '2026-02-23';
```

Delete inside a transaction so the count can be checked before committing:

```sql
BEGIN TRAN;

DELETE FROM [onsitelive-db-prod].[AE].[Application]
WHERE CreatedDate < '2026-02-23';

SELECT @@ROWCOUNT AS DeletedRows;

-- COMMIT TRAN;
-- ROLLBACK TRAN;
```

This removes everything before 23 Feb 2026 00:00:00.

## Configuration settings

The Function App's `local.settings.json` held these settings (values are not recorded here; secrets lived in the developer's local file and the Function App configuration):

| Setting | Purpose |
| --- | --- |
| `AzureWebJobsStorage` | Function runtime storage connection string (secret) |
| `FUNCTIONS_WORKER_RUNTIME` | `dotnet-isolated` |
| `MainUrl` | Onsite Live API base URL (local: `https://localhost:7288/`; UAT: `https://onflowuat-api.onsite.com.au/OnsiteliveUAT`) |
| `ApiKey` | Key for the Onsite Live API (secret) |
| `OnLinkBPApiBaseUrl` | OnLink Baseplan API base URL (local: `https://localhost:7275/`; test: `https://onlinkbptest.onsite.com.au/`) |
| `OnLinkBpApiKey` | Key for the OnLink Baseplan API (secret) |
| `ApplyEasyConfig_ApiBaseUrl` | `https://api.creditorwatch.com.au` |
| `ApplyEasyConfig_Username` | ApplyEasy service account (an `@onsite.com.au` service mailbox) |
| `ApplyEasyConfig_Password` | ApplyEasy service account password (secret) |

## Source files not kept

- `ApplyEasy Application Data.txt`: the output of a real production bulk fetch (178 applications, statuses with the names of the credit staff who actioned them). Its structure is described under "Bulk fetch result shape" above.
- `Send to CreditorWatch - An Example of Application Data Recieved`: one real customer's full application (form version 2), including director name, date of birth, home address, licence number and contact details. Its structure matches the payload described under "How data is received"; the fields it adds over form version 1 are listed in [field-mapping.md](field-mapping.md).
- `local.settings.json`: holds secrets; setting names are listed above.

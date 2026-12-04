# ApplyEasy Field Mapping

Every field the ApplyEasy forms returned, which ones were judged worth storing, and how `AEMappingHelper` mapped them into `AE.Application`. This work is archived and no longer in use.

Example values come from a test application Onsite staff submitted using Onsite's own company details. Personal values (staff names, emails, phone numbers, the director's name, date of birth and home address) are shown as `<redacted>`.

## Form field inventory

Subfields are listed in brackets. `['value']` means a simple answer; anything else is an object with those parts.

- Credit application (form version 1): 50 fields
- Major Accounts application: 39 fields
- Common to both: 34 fields

### Common fields (both forms)

| # | Field | Subfields |
| --- | --- | --- |
| 1 | `mobilePo` | value |
| 2 | `tags` | name |
| 3 | `payablePhone` | value |
| 4 | `businessDetailsParagraph11` | value |
| 5 | `applicantDeclaration` | value |
| 6 | `position` | value |
| 7 | `creditLimitRequested` | value |
| 8 | `fullName` | value |
| 9 | `name` | value |
| 10 | `estimatedMonthlySpend` | value |
| 11 | `TrustCompanyError` | value |
| 12 | `emailPo` | value |
| 13 | `declarationName` | value |
| 14 | `primaryEmail` | value |
| 15 | `declarationEmail` | value |
| 16 | `declarationconfirmation` | value |
| 17 | `company` | gstRegistered, businessStructure, abn, tradeName, uid, acn, dateCommenced, registeredName |
| 18 | `primaryPhone` | value |
| 19 | `submittedDate` | value |
| 20 | `createdDate` | value |
| 21 | `differentDeliveryAddress` | value |
| 22 | `declarationPosition` | value |
| 23 | `pleaseUploadACopyOfYourDriversLicence` | uid |
| 24 | `positionPo` | value |
| 25 | `trusteeHaveABNorACN` | value |
| 26 | `phonePo` | value |
| 27 | `pleaseSelectWhichStateYouAreApplyingFor` | value |
| 28 | `payableEmail` | value |
| 29 | `creditDetailsParagraph3` | value |
| 30 | `mobile` | value |
| 31 | `othercontactsParagraph13` | value |
| 32 | `differentBillingAddress` | value |
| 33 | `registeredAddress` | addressLine1, state, postcode, country, uid, city, addressLine2 |
| 34 | `updatedDate` | value |

### Credit application only

| # | Field | Subfields |
| --- | --- | --- |
| 1 | `buildersLicenceNumber` | value |
| 2 | `statesOfOperation` | value |
| 3 | `declarationLinks` | value |
| 4 | `website` | value |
| 5 | `deliveryAddress` | uid, addressLine1, addressLine2, city, state, postcode, country |
| 6 | `director3Licence` | value |
| 7 | `accountsPayableContactParagraph4` | value |
| 8 | `director1Licence` | value |
| 9 | `natureOfBusiness` | value |
| 10 | `isThePurchasingOfficeDifferentToTheAccountsPayable` | value |
| 11 | `purchasingOfficerFullName` | value |
| 12 | `directorDetailsParagraph2` | value |
| 13 | `director2Licence` | value |
| 14 | `nominatedDirector-sEmail` | value |
| 15 | `individual` | uid, name, birthDate, phoneNumber, email, address, suburb, state, postcode, country, directorIdentificationNumber (multiple objects allowed) |
| 16 | `nominatedDirector-sFullName` | value |
| 17 | `businessDescription` | value |

Also present in Credit application payloads but not in the original comparison: `areYouApplyingAsAJointVentureOrPubliclyListedCompany`, `mobileoc`, `positionoc`, `positionpo` (lower-case `po`, distinct from `positionPo`).

Credit application form version 2 (a March 2026 payload) adds `nominatedsignerParagraph3` and `creditDetailsParagraph4`, and allows more than one driver's licence upload under `pleaseUploadACopyOfYourDriversLicence`.

### Major Accounts application only

| # | Field | Subfields |
| --- | --- | --- |
| 1 | `fullNamePo` | value |
| 2 | `othercontactsParagraph6` | value |
| 3 | `ifYouWishToProvideAnyAdditionalDocumentsInSupportOrRelevantToYourApplication-PleaseDoSoHere` | uid |
| 4 | `ConfirmationParagraph9` | value |
| 5 | `creditDetailsParagraph4` | value |
| 6 | `iConfirmThatIHaveRead-UnderstoodAndAgreeToTheOnsiteRentalGroupTermsAndConditions2` | value |
| 7 | `positionAp` | value |
| 8 | `mobileAp` | value |
| 9 | `isThePurchasingOfficerDifferentToTheAccountsPayable` | value |

Note the near-duplicate names across forms: Credit uses `isThePurchasingOfficeDifferentToTheAccountsPayable` (Office), Major Accounts uses `isThePurchasingOfficerDifferentToTheAccountsPayable` (Officer).

## Application-level fields

Outside `fields`, every application carries:

| Field | Example |
| --- | --- |
| `uid` | `f07975e6-d55d-11f0-a70e-0a58a9feac02` |
| `referenceNumber` | `C3BA139` |
| `processingStatus` | `COMPLETE` (or `DRAFT`) |
| `recommendedDecisions.decision` | `Refer` |
| `recommendedDecisions.reason` | `["Rule: Adverse Directorship >= 1 \| Value: 8"]` |
| `finalDecision.decision` | `Refer`, `Approved`, or `null` |
| `formVersion` | `1` |
| `tags[].name` | `National`; Major Accounts example had `DAL Required` and `NSW/ACT` |
| `currentStatus` | `{ name, updatedDate, updatedBy }` (form version 2 payloads) |
| `submittedDate` | `2025-12-10 11:34:13` |
| `createdDate` | `2025-12-10 11:19:49` |
| `updatedDate` | `2025-12-11 13:22:38` |
| `_cached` (sibling of `application`) | `1765949307` |

## Example: Credit application (form version 1)

| Field | Example value |
| --- | --- |
| `company.uid` | `340a911e-d55e-11f0-a351-0a58a9feac02` |
| `company.abn` | `74126102485` |
| `company.acn` | `126102485` |
| `company.tradeName` | null |
| `company.registeredName` | `ONSITE RENTAL GROUP OPERATIONS PTY LTD` |
| `company.dateCommenced` | `21-06-2007` |
| `company.businessStructure` | `Australian Proprietary Company` |
| `company.gstRegistered` | null |
| `registeredAddress` | uid `34131eb0-...`, `201 MILLER STREET`, `'01' SUITE 1 LEVEL 1`, `NORTH SYDNEY`, `NSW`, `2060`, country null |
| `deliveryAddress` | uid `3417ef58-...`, `21 Cox Place`, null, `Glendenning`, `NSW`, `2761`, `Australia` |
| `differentBillingAddress` | `No` |
| `differentDeliveryAddress` | `Yes` |
| `trusteeHaveABNorACN` | null |
| `TrustCompanyError` | null |
| `areYouApplyingAsAJointVentureOrPubliclyListedCompany` | `No` |
| `businessDetailsParagraph11` | null |
| `pleaseSelectWhichStateYouAreApplyingFor` | `["National"]` |
| `fullName`, `name` | `<redacted>` |
| `primaryPhone`, `mobile` | `<redacted>` |
| `primaryEmail` | `<redacted>` |
| `position` | `National Credit Manager` |
| `payablePhone`, `payableEmail` | `<redacted>` |
| `accountsPayableContactParagraph4` | null |
| `isThePurchasingOfficeDifferentToTheAccountsPayable` | `Yes` |
| `purchasingOfficerFullName` | `<redacted>` |
| `phonePo`, `mobilePo`, `emailPo` | `<redacted>` |
| `mobileoc` | null |
| `positionoc` | `NCM - Test` |
| `positionpo` | `Legal & Compliance Lead` |
| `othercontactsParagraph13` | null |
| `individual` | uid `cf905146-...`, name / birthDate / phoneNumber / email / address / suburb / postcode `<redacted>`, state `NSW`, country `Australia`, directorIdentificationNumber null |
| `directorDetailsParagraph2` | null |
| `director1Licence`, `director2Licence`, `director3Licence` | null |
| `nominatedDirector-sFullName`, `nominatedDirector-sEmail` | `<redacted>` |
| `creditLimitRequested` | `50` |
| `estimatedMonthlySpend` | `20` |
| `creditDetailsParagraph3` | null |
| `buildersLicenceNumber` | `FC 44545` |
| `natureOfBusiness` | `Hire Industry` |
| `businessDescription` | `Dry Hire` |
| `statesOfOperation` | `National` |
| `website` | `WWW.Onsite.coma.u` (as typed) |
| `pleaseUploadACopyOfYourDriversLicence` | uid `eaea97d4-d55f-11f0-b6ad-0a58a9feac02` |
| `applicantDeclaration` | null |
| `declarationName`, `declarationEmail` | `<redacted>` |
| `declarationPosition` | `National Credit Manager` |
| `declarationconfirmation` | `Yes` (sometimes `["Yes"]`) |
| `declarationLinks` | null |

## Example: Major Accounts application

Application `602D4E2`, uid `59a5d6c0-dadd-11f0-8423-0a58a9feac02`, `COMPLETE`, recommended `Refer` (Adverse Directorship >= 1, value 8), final decision null, form version 1, tags `DAL Required` and `NSW/ACT`, submitted `2025-12-17 11:21:17`, created `2025-12-17 11:14:27`, updated `2025-12-17 11:22:11`, `_cached` `1766379143`.

| Field | Example value |
| --- | --- |
| `company` | same company as above (uid `c49cb14c-...`) |
| `registeredAddress` | same address, country `Australia` (uid `c4a4c8a0-...`) |
| `differentBillingAddress`, `differentDeliveryAddress` | `No`, `No` |
| `trusteeHaveABNorACN`, `TrustCompanyError`, `businessDetailsParagraph11` | null |
| `pleaseSelectWhichStateYouAreApplyingFor` | `NSW/ACT` |
| `fullName`, `name`, `primaryPhone`, `primaryEmail` | `<redacted>` |
| `position` | `ncm` |
| `mobile`, `mobileAp` | null |
| `payablePhone`, `payableEmail` | `<redacted>` |
| `positionAp` | `ncm` |
| `othercontactsParagraph6`, `othercontactsParagraph13` | null |
| `isThePurchasingOfficerDifferentToTheAccountsPayable` | `Yes` |
| `fullNamePo`, `phonePo`, `mobilePo`, `emailPo` | `<redacted>` |
| `positionPo` | `lead` |
| `creditLimitRequested` | `50000` |
| `estimatedMonthlySpend` | `20000` |
| `creditDetailsParagraph3`, `creditDetailsParagraph4` | null |
| `ifYouWishToProvideAnyAdditionalDocuments...` | uid `3bc1fb42-dade-11f0-84cf-0a58a9feac02` |
| `applicantDeclaration` | null |
| `declarationName`, `declarationEmail` | `<redacted>` |
| `declarationPosition` | `NCM` |
| `declarationconfirmation` | `Yes` |
| `pleaseUploadACopyOfYourDriversLicence` | uid `4c0840d8-dade-11f0-81e4-0a58a9feac02` |
| `ConfirmationParagraph9` | null |
| `iConfirmThatIHaveRead-...TermsAndConditions2` | `No` |

## Fields chosen to be saved

The shortlist of fields to persist from each application:

| Field | Subfields |
| --- | --- |
| `company` | gstRegistered, businessStructure, abn, tradeName, uid, acn, dateCommenced, registeredName |
| `fullName` | value |
| `name` | value |
| `primaryEmail` | value |
| `primaryPhone` | value |
| `mobile` | value |
| `mobilePo` | value |
| `emailPo` | value |
| `position` | value |
| `positionPo` | value |
| `phonePo` | value |
| `tags` | name |
| `pleaseSelectWhichStateYouAreApplyingFor` | value |
| `creditLimitRequested` | value |
| `estimatedMonthlySpend` | value |
| `submittedDate` | value |
| `createdDate` | value |
| `updatedDate` | value |
| `differentDeliveryAddress` | value |
| `registeredAddress` | addressLine1, state, postcode, country, uid, city, addressLine2 |

## Fields worth indexing for retrieval and sorting

Analysis of which fields are used for filtering, sorting or lookup, and so deserve their own columns.

Store for fast retrieval and sorting:

| Field | Why |
| --- | --- |
| `submittedDate` | filter by date range, sort by submission time |
| `createdDate` | sort or query by creation date |
| `updatedDate` | sort or filter by most recent update |
| `fullName` | search, sort or filter by applicant name |
| `primaryEmail` | search or filter by applicant email |
| `primaryPhone` | quick lookup by phone |
| `company.abn`, `company.acn`, `company.registeredName` | key company identifiers; search by ABN/ACN, sort by name |
| `mobile` | search and sort by mobile |
| `creditLimitRequested` | filter and sort by requested credit limit |
| `position` | filter or sort by job position |
| `payablePhone` | lookup by accounts-payable phone |
| `payableEmail` | search by accounts-payable email |
| `tags` | categorisation, filtering and grouping |
| `differentDeliveryAddress` | filter applications with a separate delivery address |
| `registeredAddress` addressLine1, city, state, postcode, country | filter or search by location |

Optional, depending on use case:

- `differentBillingAddress`: filter applications with a separate billing address
- `declarationName`: search or sort by the declaring person
- `declarationEmail`: search by declaration email

Not needed for sorting or searching (detail views and reports only):

- `company.gstRegistered`, `company.tradeName`, `company.dateCommenced`
- `othercontactsParagraph13`
- `businessDetailsParagraph11`
- `TrustCompanyError`
- `directorDetailsParagraph2`
- director licence fields
- `applicantDeclaration`
- `creditDetailsParagraph3`

## `AE.Application` columns

```text
Uid
FormId
ReferenceNumber
ProcessingStatus
FormVersion
CompanyUid
CompanyAbn
CompanyAcn
CompanyTradeName
CompanyRegisteredName
CompanyDateCommenced
CompanyBusinessStructure
CompanyGstRegistered
FullName
PrimaryEmail
Mobile
RegisteredAddressCity
RegisteredAddressPostcode
RegisteredAddressCountry
State
EstimatedMonthlySpend
SubmittedDate
CreatedDate
UpdatedDate
TagsJson
RegisteredAddressJson
AdditionalFieldsJson
RecommendedDecisionsJson
FinalDecisionJson
```

## `AEMappingHelper` mapping guide

How the mapper turned an API response into an `AE.Application` row.

### Direct top-level fields

| API field | Column | Transformation |
| --- | --- | --- |
| `application.uid` | `Uid` | direct copy, e.g. `f07975e6-d55d-11f0-a70e-0a58a9feac02` |
| `application.referenceNumber` | `ReferenceNumber` | direct copy, e.g. `C3BA139` |
| `application.processingStatus` | `ProcessingStatus` | direct copy, e.g. `COMPLETE` |
| `application.formVersion` | `FormVersion` | direct copy, e.g. `1` |
| `application.submittedDate` | `SubmittedDate` | direct copy, e.g. `2025-12-10 11:34:13` |
| `application.createdDate` | `CreatedDate` | direct copy, e.g. `2025-12-10 11:19:49` |
| `application.updatedDate` | `UpdatedDate` | direct copy, e.g. `2025-12-29 12:17:03` |
| `formId` (method parameter) | `FormId` | passed in by the calling code; not in the API response |

### Company object

Finds the field with `name == "company"` and reads `objectFields[0]` (the first object).

| API path | Column | Example |
| --- | --- | --- |
| `fields[company].objectFields[0][uid]` | `CompanyUid` | `340a911e-d55e-11f0-a351-0a58a9feac02` |
| `fields[company].objectFields[0][abn]` | `CompanyAbn` | `74126102485` |
| `fields[company].objectFields[0][acn]` | `CompanyAcn` | `126102485` |
| `fields[company].objectFields[0][tradeName]` | `CompanyTradeName` | null stored as `NULL` |
| `fields[company].objectFields[0][registeredName]` | `CompanyRegisteredName` | `ONSITE RENTAL GROUP OPERATIONS PTY LTD` |
| `fields[company].objectFields[0][dateCommenced]` | `CompanyDateCommenced` | `21-06-2007` |
| `fields[company].objectFields[0][businessStructure]` | `CompanyBusinessStructure` | `Australian Proprietary Company` |
| `fields[company].objectFields[0][gstRegistered]` | `CompanyGstRegistered` | null stored as `NULL` |

### Registered address

Finds `registeredAddress`; three parts go to columns, the rest to JSON.

| API path | Column | Example |
| --- | --- | --- |
| `fields[registeredAddress].objectFields[0][city]` | `RegisteredAddressCity` | `NORTH SYDNEY` |
| `fields[registeredAddress].objectFields[0][postcode]` | `RegisteredAddressPostcode` | `2060` |
| `fields[registeredAddress].objectFields[0][country]` | `RegisteredAddressCountry` | null stored as `NULL` |

`RegisteredAddressJson` holds the remainder:

```json
{
  "uid": "34131eb0-d55e-11f0-a075-0a58a9feac02",
  "addressLine1": "201 MILLER STREET",
  "addressLine2": "'01' SUITE 1 LEVEL 1",
  "state": "NSW"
}
```

If `registeredAddress` is missing, `{}` is stored.

### Contact fields

| API path | Column |
| --- | --- |
| `fields[fullName].value` | `FullName` |
| `fields[primaryEmail].value` | `PrimaryEmail` |
| `fields[mobile].value` | `Mobile` |

### State

`fields[pleaseSelectWhichStateYouAreApplyingFor].value` goes to `State`. If the value is a `List<object>` the first element is taken (`["National"]` becomes `National`); otherwise it is converted to a string.

The stored DB sample shows the list serialised instead (`"[\r\n  \"National\"\r\n]"`), so at the time that row was written the list branch was not taking effect.

### Estimated monthly spend

`fields[estimatedMonthlySpend].value` is parsed to `decimal` (`20` becomes `20.00`). If parsing fails, `NULL` is stored.

### JSON columns

| API field | Column | Example | Empty value |
| --- | --- | --- | --- |
| `application.tags` | `TagsJson` | `[{"name":"National"}]` | `[]` |
| `application.recommendedDecisions` | `RecommendedDecisionsJson` | `{"decision":"Refer","reason":["Rule: Adverse Directorship >= 1 \| Value: 8"]}` | `{}` |
| `application.finalDecision` | `FinalDecisionJson` | `{"decision":"Approved"}` | `{}` |
| all other fields | `AdditionalFieldsJson` | JSON array of the field objects | `[]` |

`AdditionalFieldsJson` excludes the fields already mapped to columns:

- `company`
- `registeredAddress`
- `fullName`
- `primaryEmail`
- `mobile`
- `pleaseSelectWhichStateYouAreApplyingFor`
- `estimatedMonthlySpend`

Everything else (for example `deliveryAddress`, `differentBillingAddress`, `individual`, `creditLimitRequested`, `buildersLicenceNumber`, `natureOfBusiness`) goes into it with its original `name`, `isObject`, `isMultipleObject`, `value` and `objectFields` shape.

### Storage strategy summary

1. Direct columns: core application fields, company details, contact info, address city/postcode/country, state, estimated monthly spend.
2. JSON columns: tags, decisions, remaining address parts, all other fields.
3. Nulls: nullable columns store `NULL`; JSON columns store `{}` or `[]`.

This normalises the frequently queried fields, keeps the full answer set in JSON, handles missing values safely, and tolerates future form changes without a schema change.

## Samples

| File | What it is |
| --- | --- |
| [samples/ae-api-response-original.json](samples/ae-api-response-original.json) | The raw ApplyEasy API response for the Credit test application (personal values redacted) |
| [samples/ae-application-db-row.json](samples/ae-application-db-row.json) | The same application as stored in `AE.Application`, one property per column, JSON columns as strings (personal values redacted) |

# Ontrak Customer API

Notes on the Ontrak Customer API: a key-protected API published through Azure API Management that gave customers their hire contracts, asset GPS tracking and daily usage summaries. This work is archived and no longer in use.

The OpenAPI definition is kept as-is in [ontrak-customer-api.openapi.json](ontrak-customer-api.openapi.json).

## What it was

A .NET API (source repo `CustomerAPI`, for example `src/Application/Scheduling/GetDailySummary.cs`) served at `http://customer-api.ontrak.onsite.com.au/`. Every endpoint requires an API key in the `X-Api-Key` header and a `customerId`, and supports optional `page` / `pageSize` pagination.

Data sources:

- ONS (Onsite) hire data from an Azure SQL stored procedure, `APICustomer.uspHireContract`
- Ontrak telematics (`Device_DB` device rows, GPS points, vehicle consumption)

## Endpoints

| Method and path | Operation | Tag | Purpose | Parameters |
| --- | --- | --- | --- | --- |
| `GET /` | - | Api | Health / root | none |
| `GET /api/assets/{equipmentId}/historical-tracking` | `GetHistoricalTracking` | Asset Tracking | Historical GPS tracking for one asset | `equipmentId` (path, required), `customerId` (required), `startDatetime`, `endDatetime` (date or ISO 8601 date-time), `page`, `pageSize` (pagination over points) |
| `GET /api/assets/daily-summary` | `GetDailySummary` | Asset Tracking | Vehicle consumption: equipment IDs from the ONS view, one item per equipment ID | `customerId` (required), `startDate`, `endDate`, `page`, `pageSize` |
| `GET /api/assets/equipment-ids` | `GetEquipmentIds` | Asset Tracking | Distinct ONS `Machine_ID` values as equipment IDs (same filters as the units-on-rent grid) | `customerId` (required), `startDate`, `endDate`, `page` (1-based), `pageSize` |
| `GET /api/assets/snapshot` | `GetAssetSnapshot` | Asset Tracking | Device rows (`Device_DB`) whose `VehicleId` matches the customer's ONS equipment IDs | `customerId` (required), `siteIds` (comma-separated or repeated), `branchCode`, `engineStatus` (`EngineOn`, `EngineOff` or null), `fleetType`, `fleetCategoryCode`, `page`, `pageSize` |
| `GET /api/ons/hire-contract` | `GetHireContract` | ONS | Hire contract data from the Azure SQL stored procedure | `customerId` (required), `page`, `pageSize` |

Security scheme: `ApiKey`, type `apiKey`, header `X-Api-Key`.

## API Management policies

The API sat behind Azure API Management. The API-scope policy stamped the subscription id onto the request, injected the backend key, rate-limited to 10 calls per second, and pointed at the backend (a Visual Studio dev tunnel during development). The key value is redacted here.

API scope policy:

```xml
<policies>
    <inbound>
        <set-header name="X-Subscription-Id" exists-action="override">
            <value>@(context.Subscription?.Id ?? string.Empty)</value>
        </set-header>
        <set-header name="x-api-key" exists-action="override">
            <value><redacted></value>
        </set-header>
        <rate-limit calls="10" renewal-period="1" />
        <base />
        <set-backend-service base-url="https://2m3hthpz-5284.aue.devtunnels.ms" />
    </inbound>
    <backend>
        <base />
    </backend>
    <outbound>
        <base />
        <set-header name="x-apim-debug" exists-action="override">
            <value>policy-hit</value>
        </set-header>
    </outbound>
    <on-error>
        <base />
    </on-error>
</policies>
```

Product scope policy (60 calls per minute, 50,000 calls per day per subscription):

```xml
<policies>
    <inbound>
        <base />
        <rate-limit calls="60" renewal-period="60" />
        <quota calls="50000" renewal-period="86400" />
    </inbound>
    <backend>
        <base />
    </backend>
    <outbound>
        <base />
    </outbound>
    <on-error>
        <base />
    </on-error>
</policies>
```

## DailySummary date and date-time input

`GetDailySummary` accepts two input shapes for `startDate` and `endDate`. The only check is whether the string contains `T`; there is no other parsing or validation.

1. **Date only** (no `T`), format `YYYY-MM-DD`, e.g. `2024-01-15`. Treated as UTC:
   - `startDate` becomes `YYYY-MM-DDT00:00:00.000Z`
   - `endDate` becomes `YYYY-MM-DDT23:59:59.999Z`
2. **Full date-time** (contains `T`), ISO 8601 such as `2019-10-02T18:36:12.123Z` or `2019-10-02T18:36:12.123+10:00`. Passed through to the query unchanged.

The helpers in `GetDailySummary.cs`:

```csharp
private static string ToStartOfDayIso8601(string dateOrDatetime)
{
    if (dateOrDatetime.Contains('T', StringComparison.Ordinal))
        return dateOrDatetime;
    return $"{dateOrDatetime}T00:00:00.000Z";
}

private static string ToEndOfDayIso8601(string dateOrDatetime)
{
    if (dateOrDatetime.Contains('T', StringComparison.Ordinal))
        return dateOrDatetime;
    return $"{dateOrDatetime}T23:59:59.999Z";
}
```

Background: ISO 8601 is the format standard and supports any time zone; UTC is written with a `Z` suffix. ISO 8601 (and RFC 3339) is what most APIs use because it is unambiguous (no `MM/DD` versus `DD/MM`), sorts as a plain string, is recommended by OpenAPI and JSON Schema, and is parsed by every mainstream language. Typical forms: `YYYY-MM-DD`, `YYYY-MM-DDTHH:mm:ss.fffZ`, `YYYY-MM-DDTHH:mm:ss.fff+HH:mm`.

## Hire contract stored procedure

`APICustomer.uspHireContract` was created in the `AppsBridgeTest` database, with a dedicated SQL login `svcAPI_Customer` for the API. The password was shared through Onsite's password-sharing link and is not recorded here.

```sql
EXEC APICustomer.uspHireContract '7955', '', 'On Hire'
EXEC APICustomer.uspHireContract '7955', '', ''
EXEC APICustomer.uspHireContract '7955', '83126,83126,83126,83126,83126,83126,83126,83126,8764,83126,83126,83126,83126,8769,83126,8769,83126,83126,83126,83126,83126,83126,83126,83126,86789,86789,86789,86789,86789,86789,86789,86789,83126', 'On Hire,Off Hire,Returned'
```

Parameters: customer id, a comma-separated list of address ids (the values match the `DBT_MASTER_ADDRESS_ID` column in the result; empty means all), and a comma-separated item-status filter (empty means all).

Result columns:

```text
HireID, HireDetailID, ContractNo, HireDetailLineNo, FleetID, FleetNo, FleetDescription,
FleetMake, FleetModel, FleetModelDesc, FleetTypeDescription, FleetType, FleetCategoryCode,
FleetCategoryDesc, BranchCode, PONumber, WOCostCode, OrderedBy, LineStartDate,
LineTerminationDate, LineReturnDate, ExpectedOffHireDate, ItemStatus, DBT_MASTER_ADDRESS_ID
```

### Exported result snapshots (not kept)

Four CSV exports of this procedure's output were in the notes folder. All were point-in-time snapshots of the same result set, regenerable by running the procedure, and contain customer staff names in `OrderedBy`, so none were kept:

| File | Rows | Notes |
| --- | --- | --- |
| `API_SP.csv` | 1,845 | No header; dates mangled by Excel to `00:00.0` |
| `API_SP_sorted.csv` | 1,846 | Same data with a header row, sorted by fleet number, one extra line; dates also mangled |
| `Non-Distinct Equipment Id.csv` | 1,848 | No header; full dates; superset of `API_SP.csv` (three more lines) |
| `Distinct Equipment Id.csv` | 1,386 | Distinct `FleetNo` values from the above |

All lines had `ItemStatus = On Hire`. The largest address ids by line count were 8760 (492), 8762 (468), 83122 (172), 8769 (126), 68470 (123), 8764 (121), 8768 (105) and 83126 (66). There were 1,386 distinct fleet numbers across about 1,845 hire lines, so one asset can appear on several hire lines.

`Test.ipynb` compared `Distinct Equipment Id.csv` with a hard-coded list of 1,385 equipment ids returned by the API. Result: 3 ids were in the CSV but not the API list (`H105008`, `H106181`, `H130793`), and the only API-only values were `Steps` and `steps` (not real fleet numbers). The notebook was not kept because it only works against the dropped CSV.

## Fast access to asset details for a customer

To get every equipment id and hire id for one customer, a plain filtered query is already optimal if indexed:

```sql
SELECT hire_id, equipment_id
FROM Hires
WHERE customer_id = ?;
```

Index the filter column:

```sql
CREATE INDEX idx_hires_customer
ON Hires(customer_id);
```

If the query is very frequent, a covering index answers it entirely from the index with no table lookup:

```sql
CREATE INDEX idx_hires_customer_cover
ON Hires(customer_id, hire_id, equipment_id);
```

Avoid subqueries, looping in application code, fetching everything and filtering in memory, and joins unless the data spans tables.

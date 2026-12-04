# Onsite Live Product Selection (Azure AI Search query)

How the PR line-item product search (`ProductSelection` query) filters by supplier and calls Azure AI Search with a semantic query. From `Misc/Tutorials Imp Info/Main Code Base Onsite/Onsitelive Product Selection` (2025; the saved note starts at the filter scenarios - the earlier sections were not kept). How the index itself is built is in [../../reference/azure-search-product-index.md](../../reference/azure-search-product-index.md).

Source: `OnsiteLiveV2/OnsiteLiveV2.Application/Product/Queries/ProductSelection.cs`.

## Filter scenarios

The handler builds an OData filter for one of three cases:

1. **Sub-hire mode** (`IsSubhire = true`) - only products where `Form = 'SubHire'`.
2. **`SupplierId = 0`** - only non-contracted products (generic catalogue items).
3. **A specific `SupplierId`** - non-contracted products (available to everyone) plus products contracted to that supplier.

## Query body (lines 68-80)

```csharp
object body = new
{
    search = searchTerm != "*" ? searchTerm : "*",
    queryType = "semantic",
    queryLanguage = "en-us",
    speller = "lexicon",
    searchMode = "all",
    searchFields = "Name,Title,Description,MajorCode,AccountCode,SubLineType,SupplierName",
    semanticConfiguration = "default",
    top = 50,
    select = "*",
    filter = filter
};
```

| Parameter | Effect |
|---|---|
| `queryType: "semantic"` | AI semantic ranking (meaning, not just keywords) |
| `speller: "lexicon"` | Auto-corrects misspellings |
| `searchMode: "all"` | Every term must match (AND) |
| `searchFields` | Searches 7 fields |
| `semanticConfiguration: "default"` | The semantic config defined on the index |
| `top: 50` | At most 50 results |
| `filter` | The OData filter from the scenario above |

## Request (lines 83-90)

RestSharp POST to the Azure AI Search endpoint, authenticated with the `api-key` header (key from appsettings, never hard-coded):

```csharp
var restRequest = new RestRequest(endpoint, Method.Post);
restRequest.AddHeader("api-key", apiKey);
restRequest.AddHeader("Content-Type", "application/json");
restRequest.AddJsonBody(body);

var response = await client.ExecuteAsync(restRequest, cancellationToken);
if (!response.IsSuccessful)
    throw new Exception($"Search failed: {response.StatusCode} - {response.Content}");
```

## Response mapping (lines 93-112)

```csharp
var resultJson = JsonConvert.DeserializeObject<AzureSearchResponse>(response.Content);
var results = resultJson.Value.Select(x => new ProductDDL
{
    Key = x["Key"]?.ToString(),
    ProductId = x["ProductId"]?.ToString(),
    Name = x["Name"]?.ToString(),
    Title = x["Title"]?.ToString(),
    Description = x["Description"]?.ToString(),
    ProductTypeDescription = x["ProductTypeDescription"]?.ToString(),
    Form = x["Form"]?.ToString(),
    SubLineType = x["SubLineType"]?.ToString(),
    MajorCode = x["MajorCode"]?.ToString(),
    MinorCode = x["MinorCode"]?.ToString(),
    Display = x["Display"]?.ToString(),
    AccountCode = x["AccountCode"]?.ToString(),
    SubAccountCode = x["SubAccountCode"]?.ToString(),
    IsContracted = x["IsContracted"] != null && Convert.ToBoolean(x["IsContracted"]),
    Amount = x["Amount"] != null ? Convert.ToDecimal(x["Amount"]) : null,
    SupplierId = x["SupplierId"]?.ToString()
}).ToList();
```

`ProductDDL` carries identifiers (Key, ProductId), display text (Name, Title, Description), GL codes (MajorCode, MinorCode, AccountCode, SubAccountCode) and contract details (IsContracted, Amount, SupplierId).

## Example

A user creating a PR types "laptop":

1. Frontend sends `{ SearchTerm: "laptop", SupplierId: 123, IsSubhire: false }`.
2. The handler runs a semantic, spell-corrected search with the supplier filter.
3. Up to 50 products come back: non-contracted laptops plus laptops contracted with supplier 123.

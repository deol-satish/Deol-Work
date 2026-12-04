# Azure AI Search - Onsite Live Product Index

How OnsiteLiveV2 builds and refreshes the product catalogue index in Azure AI Search (formerly Cognitive Search): data source, index schema, analyzers, semantic config, sync logic and settings. Merged from `Misc/Tutorials Imp Info/AzureProductIndex` and `Misc/Tutorials Imp Info/Azure Product Search Keys and Dict` (2025). The query side is in [../learning/onsite-codebase/product-selection-azure-search.md](../learning/onsite-codebase/product-selection-azure-search.md).

## Concepts

| Term | Meaning | Example |
|---|---|---|
| Index | A collection of documents (like a table) | `onsitelive_catalogue-v1` |
| Document | One record (like a row) | one product |
| Field | A property of the document (like a column) | `Name`, `Description`, `Amount` |
| Key | Unique, non-null, immutable id of a document (like a primary key) | `"P001"` |
| Analyzer / tokenizer | Turns text into searchable terms | `edge_ngram_analyzer` |

The key is what makes updates work: `MergeOrUpload` updates the document with the same key or inserts a new one; `DeleteDocumentsAsync("Key", keys)` and `GetDocumentAsync(key)` address documents by key.

## Pipeline

```mermaid
graph TD
    A[AzureProductIndexUpdateCommand] --> B[SqlDataLoader.LoadProductsAsync]
    B --> C[SELECT * FROM vwProductWithContracts]
    C --> D[Map rows to ProductWithContract]
    D --> E[2 second delay]
    E --> F[SearchIndexer.CreateIndexAsync]
    F --> G[UploadDocumentsAsync]
    G --> H[Delete keys no longer in SQL]
    H --> I[MergeOrUpload all current documents]
```

### Command

`OnsiteLiveV2.Application/AzureRelatedWork/Command/AzureProductIndexUpdateCommand.cs` - a MediatR `IRequest<bool>`:

```csharp
public async Task<bool> Handle(AzureProductIndexUpdateCommand request, CancellationToken cancellationToken)
{
    try
    {
        var products = await _loader.LoadProductsAsync();
        await Task.Delay(TimeSpan.FromSeconds(2));
        await _indexer.CreateIndexAsync();
        await _indexer.UploadDocumentsAsync(products);
        return true;
    }
    catch (Exception)
    {
        return false;   // exception is swallowed - failures only show as false
    }
}
```

There is also an `AzureIndexUpdateUrl` setting for triggering the refresh remotely.

### Data source

`SqlDataLoader` (`AzureRelatedWork/Common/SqlDataLoader.cs`) calls `IOnFlowDbContext.GetAzureIndexerProductWithContracts()`, implemented in `OnsiteLiveV2.Infrastructure/OnFlowDbContext.cs` (around lines 325-372). It runs `SELECT * FROM vwProductWithContracts` with a raw ADO.NET command and maps each row by hand to `ProductWithContract` (DBNull-safe for `IsContracted`, `Amount`, `SupplierId`, `SupplierName`). On exception it returns an empty list - which, combined with the delete step below, would empty the index.

### Document type - ProductWithContract

| Property | Type | Notes |
|---|---|---|
| `Key` | string | Index key |
| `ProductId` | string | Internal product id |
| `Name`, `Title`, `Description` | string | Searchable text |
| `ProductTypeDescription` | string | Category |
| `MajorCode`, `MinorCode`, `AccountCode`, `SubAccountCode` | string | GL coding |
| `SubLineType` | string | Service sub-line type |
| `Form` | string | Form type (for example `SubHire`) |
| `IsContracted` | bool | Has a supplier contract |
| `Amount` | float? | Contract amount |
| `SupplierId`, `SupplierName` | string? | Contract supplier |
| `Display` | string | UI display text |

## Index schema - SearchIndexer.CreateIndexAsync

`OnsiteLiveV2.Application/AzureRelatedWork/Common/SearchIndexer.cs`. The constructor builds a `SearchIndexClient` (schema) and a `SearchClient` (documents) from `Azure_endpoint`, `Azure_indexName` and `Azure_apiKey`.

### Edge n-gram analyzer (prefix / typeahead matching)

```csharp
var edgeNGramTokenizer = new EdgeNGramTokenizer("edge_ngram_tokenizer")
{
    MinGram = 2,
    MaxGram = 20,
    TokenChars = { TokenCharacterKind.Letter, TokenCharacterKind.Digit }
};

var customAnalyzer = new CustomAnalyzer("edge_ngram_analyzer", "edge_ngram_tokenizer")
{
    TokenFilters = { TokenFilterName.Lowercase }
};
```

"Product" is indexed as "pr", "pro", "prod", ... "product", so "lap" matches "Laptop".

### Fields

```csharp
var fields = new List<SearchField>
{
    new SimpleField("Key", SearchFieldDataType.String) { IsKey = true, IsFilterable = true },
    new SimpleField("ProductId", SearchFieldDataType.String) { IsFilterable = true },
    new SearchableField("Name") { AnalyzerName = LexicalAnalyzerName.EnLucene },
    new SearchableField("Description") { AnalyzerName = "edge_ngram_analyzer", IsFilterable = false, IsSortable = false },
    new SearchableField("Title") { AnalyzerName = "edge_ngram_analyzer", IsFilterable = false, IsSortable = false },
    new SearchableField("ProductTypeDescription"),
    new SearchableField("MajorCode") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true },
    new SearchableField("MinorCode") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true },
    new SearchableField("AccountCode") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true, IsSortable = false },
    new SimpleField("SubAccountCode", SearchFieldDataType.String) { IsFilterable = true },
    new SearchableField("SubLineType") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true, IsSortable = false },
    new SimpleField("Form", SearchFieldDataType.String) { IsFilterable = true },
    new SimpleField("IsContracted", SearchFieldDataType.Boolean) { IsFilterable = true },
    new SimpleField("Amount", SearchFieldDataType.Double),
    new SimpleField("SupplierId", SearchFieldDataType.String) { IsFilterable = true },
    new SearchableField("SupplierName") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true, IsSortable = false },
    new SearchableField("Display") { AnalyzerName = LexicalAnalyzerName.EnLucene, IsFilterable = true },
};
```

- `SimpleField` - filter/sort only, not full-text searchable.
- `SearchableField` - full-text with the named analyzer.
- A vector field (`embedding`, 1536 dimensions, profile `default`) is present but commented out - groundwork for vector search.

### Semantic configuration

```csharp
SemanticSearch = new SemanticSearch
{
    Configurations =
    {
        new SemanticConfiguration("default", new SemanticPrioritizedFields
        {
            TitleField = new SemanticField("Name"),
            ContentFields =
            {
                new SemanticField("Description"),
                new SemanticField("ProductTypeDescription"),
                new SemanticField("MajorCode"),
                new SemanticField("AccountCode"),
                new SemanticField("SupplierName")
            },
            KeywordsFields =
            {
                new SemanticField("ProductId"),
                new SemanticField("Form")
            }
        })
    }
}
```

## Sync logic - UploadDocumentsAsync

```csharp
public async Task UploadDocumentsAsync<T>(IEnumerable<T> documents)
{
    var newKeys = ExtractKeysFromDocuments(documents);     // reflection on property "Key"
    var existingKeys = await GetExistingKeysAsync();       // search "*", Select = Key, Size = 1000
    var toDelete = existingKeys.Except(newKeys).ToList();

    if (toDelete.Any())
        await searchClient.DeleteDocumentsAsync("Key", toDelete);

    var batch = IndexDocumentsBatch.MergeOrUpload(documents);
    await searchClient.IndexDocumentsAsync(batch);
}
```

- `ExtractKeysFromDocuments` throws if `T` has no `Key` property, and drops null/blank and duplicate keys.
- `GetExistingKeysAsync` streams results with `await foreach` over `GetResultsAsync()`.

Worked example: the index holds P001 (Laptop) and P002 (Mouse). Uploading P001 (Laptop Pro) and P003 (Keyboard) deletes P002, updates P001 and inserts P003.

### Caveats worth remembering

- **1000-key ceiling:** `Size = 1000` with one search call; a single query returns at most 1000 results by default, so stale keys beyond that may not be deleted.
- **Batch size:** `IndexDocumentsAsync` accepts at most 1000 actions per batch; a larger catalogue needs chunking (or `SearchIndexingBufferedSender`).
- **Empty source wipes the index:** a SQL failure returns an empty list, and every existing key is then deleted.

## Settings (names only)

Read by the static `AppSettings` class (`OnsiteLiveV2.Application/AppSettings.cs`) from `appsettings.json`, `appsettings.{ASPNETCORE_ENVIRONMENT}.json` and environment variables.

| Setting | Used for |
|---|---|
| `Azure_endpoint` | Search service URL (indexer) |
| `Azure_indexName` | Index name (indexer) |
| `Azure_apiKey` | Admin key (indexer) - secret, from config/Key Vault |
| `ProductSearchAzureAPIEndpoint` | Query endpoint (ProductSelection) |
| `ProductSearchAzureAPIKey` | Query key (ProductSelection) - secret |
| `AzureIndexUpdateUrl` | URL to trigger the index refresh |

Other settings the same class exposes, for orientation: connection strings (`DatabaseConnectionString`, `OnsiteDbConnectionString`, `OnsiteISMANDbConnectionString`), OneBlink, Microsoft Graph, Whispir, Messaging, Baseplan API, OnLink BP API, CAC (`CACAPIUrl`, `CACAPISecondUrl`, `CACRoles`, `CACAPIKey`), ABN validation, document-validation Azure OpenAI, Azure Blob, PO API, PR2Pay base URL and PO report.

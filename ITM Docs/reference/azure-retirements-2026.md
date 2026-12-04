# Azure retirements and migrations to act on

Four Azure retirement notices that affect the Onsite and IT Magnet estate (AKS, Azure Functions, monitoring, CDN), with the action and a rough effort for each. Merged from `Current/Azure Updates Required` and `Current/Details Azure Updates Required` (May 2026). Check each against the estate before acting: two of the deadlines below have now passed.

| # | Service | Deadline | Action | Priority |
|---|---|---|---|---|
| 1 | Azure CDN Classic (CNAME validation and managed certificates) | Restricted since 15 Aug 2025; fully retired 30 Sep 2027 | Move to Azure Front Door Standard/Premium, or bring your own certificate | High |
| 2 | Azure Functions .NET in-process model | 10 Nov 2026 (passed) | Move to the isolated worker model | High |
| 3 | Azure Monitor `ContainerLog` table | 30 Sep 2026 (passed) | Move queries, alerts and dashboards to `ContainerLogV2` | Medium |
| 4 | Application Insights URL ping tests | 30 Sep 2026 (passed) | Replace with Standard availability tests | Low to medium |

Suggested order: 1, 2, 3, 4. Total effort for an estate this size: about 2 to 5 days.

## 1. CDN Classic to Front Door

1. Create Azure Front Door Standard or Premium.
2. Add the custom domains and the origin (App Service, AKS, Storage).
3. Configure HTTPS (managed or BYOC certificate) and routing rules.
4. Point DNS at the new endpoint: `CNAME -> <front door endpoint>`.
5. Test, then remove the old CDN.

Effort: 2 to 4 hours for a static site; 1 to 2 days for a typical production app; 3 to 5 days multi-region. This lines up with the WAF and Front Door work Anthony asked for (see [../work-log/open-items.md](../work-log/open-items.md)).

## 2. Functions in-process to isolated worker

1. New project: `func init MyFunction --worker-runtime dotnet-isolated`
2. In the project file:

```xml
<OutputType>Exe</OutputType>
<AzureFunctionsVersion>v4</AzureFunctionsVersion>
```

3. Replace `Startup.cs` with `Program.cs`:

```csharp
var host = new HostBuilder()
    .ConfigureFunctionsWorkerDefaults()
    .Build();

host.Run();
```

4. Update bindings and dependency injection, deploy and test.

Effort: 2 to 4 hours small; 1 to 2 days medium; 3 to 7 days large.

## 3. ContainerLog to ContainerLogV2

Replace `ContainerLog` with `ContainerLogV2` in Log Analytics queries, Azure Monitor alerts, workbooks and dashboards, and Sentinel queries if used. Test with:

```kusto
ContainerLogV2
| take 50
```

Effort: 1 to 2 hours small; half to one day for AKS with dashboards and alerts.

## 4. Ping tests to Standard tests

Application Insights > Availability > Add test > Standard test (URL, regions, frequency, alerts). Delete the old ping tests. About 15 to 30 minutes per app.

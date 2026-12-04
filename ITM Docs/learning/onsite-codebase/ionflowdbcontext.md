# IOnFlowDbContext (OnsiteLiveV2)

What the `IOnFlowDbContext` interface in OnsiteLiveV2 contains and why the Application layer depends on it instead of the concrete DbContext. From `Misc/Tutorials Imp Info/Main Code Base Onsite/IOnFlowDbContext` (2025).

## What it is

`IOnFlowDbContext` (namespace `OnsiteLiveV2.Application.Common.Interfaces`) is the EF Core context contract for the OnFlow database. The concrete `OnFlowDbContext` in `OnsiteLiveV2.Infrastructure` implements it.

Why an interface:

- Application code (handlers, services) depends on the abstraction, not on EF Core's concrete context.
- It is registered in DI and injected into handlers.
- Tests can supply a fake or in-memory implementation.

## What it contains

### 1. DbSets (tables and views)

```csharp
DbSet<POAuditMaster> POAuditMasters { get; set; }
DbSet<PoDelegationDetail> PoDelegationDetails { get; set; }
DbSet<PurchaseRequisition> PurchaseRequisitions { get; set; }
DbSet<Supplier> Suppliers { get; set; }
DbSet<Contract> Contracts { get; set; }
```

### 2. Custom query methods

For stored procedures, views and raw SQL:

```csharp
IEnumerable<BranchDDL> GetUserBranches(string username);
IEnumerable<OnFlow_vwGetSuppliers> GetBasePlanSuppliers();
IEnumerable<ProductAccount> GetProductAccountList();
IQueryable<ContractListViewModel> GetContractList(string timeZoneId);
IEnumerable<ProductWithContract> GetAzureIndexerProductWithContracts();  // reads vwProductWithContracts
```

`GetAzureIndexerProductWithContracts` is described in [../../reference/azure-search-product-index.md](../../reference/azure-search-product-index.md).

### 3. Audit and security

```csharp
DbSet<AuditLogEntity> Audit { get; set; }
DbSet<AuditLogChangeEntity> AuditChange { get; set; }
DbSet<RoleEntity> Role { get; set; }
DbSet<PermissionEntity> Permission { get; set; }
DbSet<RolePermissionMapperEntity> RolePermissionMapper { get; set; }
DbSet<OnFlowUser> Users { get; set; }
```

The same context holds authorisation and audit data.

### 4. Utility members

```csharp
IEntityType GetMetaData(object model);   // EF metadata for an entity (columns, keys)
void Update(object obj);                 // generic update
Task<int> SaveChangesAsync(CancellationToken cancellationToken = new CancellationToken());
```

## Implementation shape

```csharp
public class OnFlowDbContext : DbContext, IOnFlowDbContext
{
    public OnFlowDbContext(DbContextOptions<OnFlowDbContext> options) : base(options) { }

    public DbSet<POAuditMaster> POAuditMasters { get; set; }
    public DbSet<PurchaseRequisition> PurchaseRequisitions { get; set; }
    public DbSet<Supplier> Suppliers { get; set; }
    // ... other DbSets

    public IEntityType GetMetaData(object model) => Model.FindEntityType(model.GetType());

    public new void Update(object obj) => base.Update(obj);
}
```

(Illustrative only - the real stored-procedure methods use ADO.NET commands or `FromSqlRaw` against the relevant procedure or view.)

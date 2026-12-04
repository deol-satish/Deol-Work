# EF Core Migrations - Commands and Fixing Drift

Package Manager Console commands for EF Core migrations and how to recover when the model, the migrations folder and the database drift apart. Merged from `Misc/Entity_Framework_MIgration_Issues_Tips.md`, `Misc/Successful Update_Database Command.txt` (22 Sep 2025) and the migration commands in `Misc/Tutorials Imp Info/Work_Notes` and `Framework.md`. The examples use `CoreDbContext` from ITM Framework v8.

## Everyday commands

```powershell
Get-Migration -Context CoreDbContext                          # migrations in code vs applied to the DB
Add-Migration CreateAuthLogTable -Context CoreDbContext       # scaffold a migration
Update-Database CreateAuthLogTable -Context CoreDbContext     # apply up to (and including) that migration
Script-Migration -Context CoreDbContext                       # SQL EF would run, without running it
```

Other migrations created the same way during Framework v8 work: `InitialCreate`, `CreateModifiyTable`, `CreateAuthLogTable`.

## "HostAbortedException" during Update-Database is not a failure

Running `Update-Database InitialCreate -Context CoreDbContext` against Framework v8 Core printed a fatal-looking error and then succeeded:

```text
PM> Update-Database InitialCreate -Context CoreDbContext
Build started...
Build succeeded.
[15:47:02 INF] starting app
[15:47:08 FTL] service failed to start
Microsoft.Extensions.Hosting.HostAbortedException: The host was aborted.
   at Microsoft.Extensions.Hosting.HostFactoryResolver.HostingListener.ThrowHostAborted()
   ...
   at Itm.Core.Web.WebApp.GetWebApplication(String[] args) in ...\Framework_v8\Core\src\Web\WebApp.cs:line 69
   at Program.<Main>$(String[] args) in ...\Framework_v8\Core\src\Web\Program.cs:line 14
[15:47:08 INF] closing app
Applying migration '20250922054055_InitialCreate'.
Done.
```

The EF design-time tools build the host to discover the DbContext, then abort it on purpose (`HostAbortedException`). The app's own logging catches that and logs it as Fatal. Look for `Applying migration ...` and `Done.` at the end - that is the real result.

## Why migrations stop working

- Entities were changed (for example `ShiftsEntity`, `EmployeeEntity`) and EF invents table names from class names.
- The database already has earlier migrations applied.
- Migrations were renamed or deleted without updating the database.
- `__EFMigrationsHistory` in SQL Server no longer matches the local Migrations folder.

## Recovery options

### 1. Inspect first

```powershell
Get-Migration -Context CoreDbContext
Script-Migration -Context CoreDbContext
```

### 2. Disposable database (dev/test only) - drop and recreate

```powershell
Drop-Database -Context CoreDbContext
Remove-Migration -Context CoreDbContext -Force   # repeat until clean
Add-Migration InitialCreate -Context CoreDbContext
Update-Database -Context CoreDbContext
```

### 3. Database with data you must keep

1. Pin table names in `OnModelCreating` so EF stops inventing `ShiftsEntity`:

   ```csharp
   modelBuilder.Entity<ShiftsEntity>().ToTable("Shifts");
   modelBuilder.Entity<EmployeeEntity>().ToTable("Employees");
   modelBuilder.Entity<DepartmentEntity>().ToTable("Departments");
   ```

2. Create a migration:

   ```powershell
   Add-Migration FixShiftTableName -Context CoreDbContext
   ```

3. Read the generated migration. If it drops and recreates a table that holds data, edit it to `RenameTable` instead (EF does not always detect a rename).

4. Apply:

   ```powershell
   Update-Database -Context CoreDbContext
   ```

### 4. Last resort - baseline against the existing schema

When the database schema is right but EF is confused, record everything as already applied:

```powershell
Add-Migration Baseline -Context CoreDbContext -IgnoreChanges
Update-Database -Context CoreDbContext
```

Only later changes then generate real migrations. (`-IgnoreChanges` is an EF6 switch; in EF Core the equivalent is to scaffold the migration and empty its `Up`/`Down` bodies before applying.)

## Workflow that avoids drift

1. Add a `DbSet<>` for every new entity.
2. Always set `.ToTable("...")` explicitly.
3. After each entity change:

   ```powershell
   Add-Migration SomeChange -Context CoreDbContext
   Update-Database -Context CoreDbContext
   ```

4. If migrations get messy: reset the DB (dev) or baseline (prod).

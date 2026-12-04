# AutoMapper Update-in-Place (PR Upsert)

Why `UpsertPurchaseRequisitionCommand` updates an existing entity with `_mapper.Map(source, destination)` rather than mapping to a new object. From `Misc/Tutorials Imp Info/Upsert How it updates` (2025).

## The line

`OnsiteLiveV2.Application/PurchaseRequisition/Command/UpsertPurchaseRequisitionCommand.cs`, around line 234:

```csharp
model = _mapper.Map(prDetails, model);
model.UpdatedDateTime = DateTime.UtcNow;

int _result = await _context.SaveChangesAsync(cancellationToken);
```

- `model` - the existing `PurchaseRequisition` entity loaded from the database earlier in the handler (around line 158), so EF is already tracking it.
- `prDetails` - the incoming `PurchaseRequisitionRequestDetail` DTO with the user's changes.
- `_mapper.Map(source, destination)` - copies matching properties from `prDetails` **into the existing** `model`. It does not create a new object.

The mapping profile (`PurchaseRequisitionMappingProfile`) also serialises the nested collections (line items, quotes, approvers, ...) into the entity's `JsonObject` column.

## Why the two-argument form

Mapping to a new instance would detach the result from EF change tracking:

```csharp
// Wrong for updates
model = _mapper.Map<Domain.Entities.PurchaseRequisition>(prDetails);
```

The two-argument form:

- keeps the same tracked entity instance, so EF detects changes;
- emits an UPDATE with only the changed columns on `SaveChangesAsync`;
- keeps keys, relationships and navigation properties intact.

## Sequence

1. Load the tracked entity.
2. `_mapper.Map(dto, entity)` to overwrite its fields.
3. Set `UpdatedDateTime`.
4. `SaveChangesAsync` - EF generates the UPDATE.

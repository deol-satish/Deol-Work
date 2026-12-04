# C# Guid.TryParse

How `Guid.TryParse(id, out Guid parsedGuid)` works. From `Misc/Tutorials Imp Info/GuidTryParse.md`.

`TryParse` tries to convert the string `id` to a GUID. The `out` keyword means the method declares and assigns `parsedGuid`. On success `parsedGuid` holds the GUID and the method returns `true`. On failure (invalid format) `parsedGuid` is `Guid.Empty` (all zeros) and it returns `false`.

It is safer than `Guid.Parse()` because it never throws: you get the result and a success flag in one call.

```csharp
// Valid: returns true, parsedGuid = 550e8400-e29b-41d4-a716-446655440000
Guid.TryParse("550e8400-e29b-41d4-a716-446655440000", out Guid parsedGuid);

// Invalid: returns false, parsedGuid = 00000000-0000-0000-0000-000000000000
Guid.TryParse("not-a-guid", out Guid parsedGuid2);

// Typical use
if (!Guid.TryParse(id, out var guid))
{
    return Results.BadRequest("Invalid id");
}
```

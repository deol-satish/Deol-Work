# C# LINQ Cheat Sheet for Lists

The 20 most-used LINQ methods, each with a simple-list example and a custom-entity example. From `Misc/C#-LINQ-Tutorial.md` (written during ITM Framework v8 work, 2025).

## Setup

```csharp
public class CustomCategoryOptionEntity
{
    public Guid Id { get; set; }
    public string DisplayName { get; set; }
    public string Value { get; set; }
    public int Order { get; set; }
    public bool IsActive { get; set; }
    public bool IsDeleted { get; set; }
    public Guid CustomCategoryId { get; set; }
}

List<int> numbers = new() { 1, 2, 3, 4, 5, 6, 2 };
List<string> names = new() { "Alice", "Bob", "Charlie", "Bob" };

List<CustomCategoryOptionEntity> options = new()
{
    new() { DisplayName = "PasswordLogin", Value = "auth0",  Order = 1, IsActive = true,  IsDeleted = false },
    new() { DisplayName = "GoogleLogin",   Value = "google", Order = 2, IsActive = true,  IsDeleted = false },
    new() { DisplayName = "Legacy",        Value = "old",    Order = 3, IsActive = false, IsDeleted = true  }
};
```

## Filtering and testing

```csharp
// Any - does any element match?
bool hasEven = numbers.Any(n => n % 2 == 0);          // true
bool hasActive = options.Any(o => o.IsActive);         // true

// All - do all elements match?
bool allEven = numbers.All(n => n % 2 == 0);           // false
bool allActive = options.All(o => o.IsActive);         // false

// Where - filter
var evens = numbers.Where(n => n % 2 == 0).ToList();
var activeOptions = options.Where(o => o.IsActive && !o.IsDeleted).ToList();

// Contains
bool has3 = numbers.Contains(3);                                             // true
bool hasGoogle = options.Select(o => o.DisplayName).Contains("GoogleLogin"); // true
```

## Projecting

```csharp
// Select - transform each item
var squares = numbers.Select(n => n * n).ToList();     // [1,4,9,16,25,36,4]
var namesOnly = options.Select(o => o.DisplayName).ToList();

// SelectMany - flatten nested collections
var listOfLists = new List<List<int>> { new() { 1, 2 }, new() { 3, 4 } };
var flat = listOfLists.SelectMany(l => l).ToList();    // [1,2,3,4]
```

## Finding one item

```csharp
// First / FirstOrDefault
int firstEven = numbers.First(n => n % 2 == 0);        // 2
var firstActive = options.FirstOrDefault(o => o.IsActive);

// Single / SingleOrDefault - when exactly one result is expected
int singleThree = numbers.Single(n => n == 3);         // throws if 0 or >1 matches (n == 2 would throw here)
var uniqueOption = options.SingleOrDefault(o => o.Order == 1);
```

## Sorting

```csharp
var asc = numbers.OrderBy(n => n).ToList();            // 1,2,2,3,4,5,6
var desc = numbers.OrderByDescending(n => n).ToList();
var sortedOptions = options.OrderBy(o => o.Order).ToList();

// ThenBy / ThenByDescending - secondary sort
var multiSort = names.OrderBy(n => n.Length).ThenBy(n => n).ToList();

// Reverse
var reversed = numbers.AsEnumerable().Reverse().ToList();
```

## De-duplicating and grouping

```csharp
var uniqueNums = numbers.Distinct().ToList();          // [1,2,3,4,5,6]
var uniqueNames = names.Distinct().ToList();           // [Alice,Bob,Charlie]

var grouped = options.GroupBy(o => o.IsActive);
foreach (var group in grouped)
{
    Console.WriteLine($"Active={group.Key}, Count={group.Count()}");
}
```

## Aggregates

```csharp
int total = numbers.Count;                             // 7
int evensCount = numbers.Count(n => n % 2 == 0);       // 4 (2, 4, 6, 2)

int sum = numbers.Sum();                               // 23
double avg = numbers.Average();                        // 3.29
int max = numbers.Max();                               // 6
int min = numbers.Min();                               // 1
int maxOrder = options.Max(o => o.Order);              // 3

// Aggregate - fold into one value
int product = numbers.Aggregate((a, b) => a * b);      // 1*2*3*4*5*6*2 = 1440
```

## Paging

```csharp
var first3 = numbers.Take(3).ToList();                 // [1,2,3]
var skip2 = numbers.Skip(2).ToList();                  // [3,4,5,6,2]

var untilFour = numbers.TakeWhile(n => n < 4).ToList();   // [1,2,3]
var fromThree = numbers.SkipWhile(n => n < 3).ToList();   // [3,4,5,6,2]
```

## Converting and joining

```csharp
// ToDictionary
var dict = options.ToDictionary(o => o.DisplayName, o => o.Value);
Console.WriteLine(dict["PasswordLogin"]);              // "auth0"

// Join
var categories = new List<(Guid Id, string Name)>
{
    (options[0].CustomCategoryId, "Authentication")
};

var joinResult = options.Join(
    categories,
    o => o.CustomCategoryId,
    c => c.Id,
    (o, c) => new { o.DisplayName, CategoryName = c.Name });
```

## Quick map

| Need | Methods |
|---|---|
| Filter | `Where`, `Any`, `All` |
| Find | `FirstOrDefault`, `SingleOrDefault` |
| Transform | `Select`, `SelectMany` |
| Sort | `OrderBy`, `ThenBy` |
| Group / dedupe | `Distinct`, `GroupBy` |
| Aggregate | `Count`, `Sum`, `Average`, `Max`, `Aggregate` |
| Page | `Skip`, `Take` |
| Misc | `Contains`, `ToDictionary`, `Join` |

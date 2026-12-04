# MediatR - IMediator, ISender and IPublisher

What MediatR's `IMediator` interface is and how `ISender` and `IPublisher` split request/response from notifications. OnsiteLiveV2's Application layer is built on this (every command and query is a MediatR request). From `Misc/Tutorials Imp Info/Main Code Base Onsite/IMediator-ISender-Task` (2025).

## The interface

```csharp
namespace MediatR
{
    public interface IMediator : ISender, IPublisher
    {
    }
}
```

[MediatR](https://github.com/jbogard/MediatR) implements the **mediator pattern**: instead of one class calling another directly, it sends a request to the mediator, which routes it to the right handler. This removes direct dependencies between controllers, services and handlers.

`IMediator` adds nothing of its own. It combines the two roles below, so anything implementing it supports both.

## ISender - request/response

Sends one request to exactly one handler and returns its response. Used for **commands and queries**.

```csharp
Task<TResponse> Send<TResponse>(IRequest<TResponse> request, CancellationToken cancellationToken = default);

var result = await mediator.Send(new GetUserByIdQuery(123));
```

## IPublisher - notifications

Publishes one notification to **every** handler registered for it (zero or more). Used for **events**.

```csharp
Task Publish(object notification, CancellationToken cancellationToken = default);

await mediator.Publish(new UserCreatedNotification(user));
```

## Example

```csharp
public class UserController
{
    private readonly IMediator _mediator;

    public UserController(IMediator mediator) => _mediator = mediator;

    public async Task<IActionResult> GetUser(int id)
    {
        var user = await _mediator.Send(new GetUserByIdQuery(id));   // ISender
        return Ok(user);
    }

    public async Task<IActionResult> CreateUser(UserDto user)
    {
        await _mediator.Publish(new UserCreatedNotification(user));  // IPublisher
        return Ok();
    }
}
```

Tip: inject `ISender` instead of `IMediator` where a class only sends - it states the dependency more narrowly.

## Summary

| Interface | Purpose | Typical use |
|---|---|---|
| `ISender` | Send a request, get a response from one handler | Commands / queries |
| `IPublisher` | Publish to many handlers | Events / notifications |
| `IMediator` | Both | General mediator abstraction |

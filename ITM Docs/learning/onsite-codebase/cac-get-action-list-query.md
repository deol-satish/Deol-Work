# CAC GetActionListQuery (action list with Syncfusion paging)

The CAC (Control and Approval Center) query handler that returns the action grid: filtered by embedded application type, default-sorted, paged through Syncfusion's `DataManagerRequest`, with escalation/reminder buttons enabled per alert. Kept from `Misc/temp`, a scratch file holding this handler (2025).

## What it does

1. Logs the signed-in user.
2. Loads the `EmbeddedApplicationType` (with its details) for `request.EmbeddedTypeId`, and collects the allowed `ActionTypeId`s. An empty list means all types.
3. Calls `_context.GetActionList(type, userName, null)` (user name derived from the email) and keeps only top-level actions (`ParentId` null), not cancelled, and of an allowed type.
4. Defaults the sort to `occuredDateTime` descending when the grid sends none.
5. Pages/sorts/filters through `SyncfusionDataLoader.Load<vw_Action, ActionListDto>`.
6. For each row: marks `OccuredDateTime` as UTC; for **Alert** actions that are still open, loads the approval workflow and sets the button state:
   - `DisabledDoNotEscalate` if a `DoNotEscalate` event failed (`IsSuccess == false`);
   - `DisabledReminder` follows it, otherwise is set if a `Reminder` event failed.

Statuses treated as closed (buttons not computed): `Cancelled`, `AutoResolve`, `Resolve`, `Escalated`, `Done`.

## Code

```csharp
public class GetActionListQuery : IRequest<ListGridResultDto<ActionListDto>>
{
    public DataManagerRequest LoadOptions { get; set; }
    public int EmbeddedTypeId { get; set; }
    public int Type { get; set; }

    public class GetActionListQueryHandler
        : BaseCacRequestHandler<GetActionListQuery, ListGridResultDto<ActionListDto>>
    {
        private readonly IMapper _mapper;

        public GetActionListQueryHandler(ICacDbContext cacDbContext, IMapper mapper,
            ILoggedInUserService loggedInUserService, ILogger<GetActionListQuery> logger)
            : base(cacDbContext, loggedInUserService, logger)
        {
            _mapper = mapper;
        }

        public override async Task<ListGridResultDto<ActionListDto>> Handle(
            GetActionListQuery request, CancellationToken cancellationToken)
        {
            var loggedInUser = _loggedInUserService.LoggedInUser;
            _logger?.LogInformation("LoggedInUser {emailAddress} - {dispalyName}",
                loggedInUser.EmailAddress, loggedInUser.DisplayName);

            var embeddedType = await _context.EmbeddedApplicationTypes
                .Include(e => e.EmbeddedApplicationTypeDetails)
                .FirstOrDefaultAsync(f => f.Id == request.EmbeddedTypeId, cancellationToken);

            List<int> actionTypes = [];
            if (embeddedType != null)
            {
                actionTypes = embeddedType.EmbeddedApplicationTypeDetails.Select(s => s.ActionTypeId).ToList();
            }

            var actions = _context.GetActionList(request.Type, loggedInUser.EmailAddress.GetUserNameFromEmail(), null)
                .Where(w => !w.ParentId.HasValue
                         && w.Status != (int)ActionStatus.Cancelled
                         && (actionTypes.Count == 0 || actionTypes.Contains(w.ActionTypeId)));

            if (request.LoadOptions != null
                && (request.LoadOptions.Sorted == null || request.LoadOptions.Sorted.Count == 0))
            {
                request.LoadOptions.Sorted =
                [
                    new Sort { Name = "occuredDateTime", Direction = Sorting.Descending.ToString() }
                ];
            }

            var closedStatuses = new[]
            {
                (int)ActionStatus.Cancelled,
                (int)ActionStatus.AutoResolve,
                (int)ActionStatus.Resolve,
                (int)ActionStatus.Escalated,
                (int)ActionStatus.Done
            };

            var data = SyncfusionDataLoader.Load<vw_Action, ActionListDto>(
                actions.AsQueryable(), request.LoadOptions, _mapper, cancellationToken);

            foreach (var item in data.Results)
            {
                item.OccuredDateTime = DateTime.SpecifyKind(item.OccuredDateTime, DateTimeKind.Utc);

                if (item.ActionTypeId == (int)ActionType.Alert && !closedStatuses.Contains(item.Status))
                {
                    var workflow = await _context.ActionApprovalWorkflows
                        .Where(w => w.ActionId == item.Id)
                        .Include(i => i.ActionWorkflowEvents)
                        .FirstOrDefaultAsync(cancellationToken);

                    if (workflow != null)
                    {
                        var button = new ActionButton
                        {
                            DisabledDoNotEscalate = workflow.ActionWorkflowEvents
                                .Any(a => a.Type == (int)EventType.DoNotEscalate && a.IsSuccess == false)
                        };

                        button.DisabledReminder = button.DisabledDoNotEscalate
                            || workflow.ActionWorkflowEvents
                                .Any(a => a.Type == (int)EventType.Reminder && a.IsSuccess == false);

                        item.ActionButton = button;
                    }
                }
            }

            return data;
        }
    }
}
```

The version above is tidied: the original wrapped the body in a `try { ... } catch (Exception ex) { throw; }` that added nothing, and carried commented-out branch filtering (`GetUserBranchesByUserName` + `BranchCode` match) and a commented-out `.AsNoTracking()`.

## Observations

- One workflow query per open alert on the page (N+1). Fine for a page of 10-50 rows; loading workflows for all page ids in one query would be cheaper.
- Usings show the stack: `CAC.Application.*`, `Itm.Application.Syncfusion`, `Itm.AuthService.Interfaces`, MediatR, EF Core, `Syncfusion.EJ2.Base`.

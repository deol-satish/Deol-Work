# ITM Framework v8 - Overview and Developer Guide

How the ITM Framework v8 (.NET 8 + Angular + SQL Server, microservices behind an API gateway, JSON-driven UI) is structured and how to add a module, permissions and audits. Merged from `Misc/README.md` and `Misc/Tutorials Imp Info/Framework.md` (identical overviews; Framework.md also carried working notes, now in [work-notes.md](work-notes.md)). Written 2025.

## Key features

- Interactive dashboard with widgets
- CRM, HRM and Document Management (DMS) modules
- Custom category management
- Audit trails
- Concurrency locking
- Role-based access control
- Authentication (Auth0)
- JSON-driven frontend
- API gateway distributing to services

## Project structure

- **Base** - foundational packages (for example `Base/Itm.Domain`)
- **Core** - primary APIs: Audit, Authentication, Concurrency, Role Management, Navigation
- **Microservices** - domain modules (CRM, HRM, DMS, Task, ...)

Each microservice has the same layout:

| Folder | Holds |
|---|---|
| `/Application` | Business logic and CRUD |
| `/Domain` | DTOs and entities |
| `/Infrastructure` | DbContext configuration and AutoMapper setup |
| `/Web` | API endpoints, dependency injection, Docker configuration |

## How the frontend works

1. All UI components are already built (hard-coded) in Angular.
2. Each page is described in JSON, stored in the `LayoutConfig` table of the `Core` database.
3. You register the route in the frontend.

### Adding a frontend module

1. Register the module tab in the `Navigation` table (`Core` database).
2. Write the JSON layout and register it in `LayoutConfig` (`Core` database). Layout files live in `Core/LayoutPusher/layout`.
3. Build the module in `Web8.0Angular/src/app/modules/admin/`, usually with `LayoutControllerComponent` and matching routes.
4. Register the routes in `Web8.0Angular/src/app/app.routes.ts`.

An example layout (the Authentication Logs list page) is in [../../reference/auth0-authentication-log-list-layout.json](../../reference/auth0-authentication-log-list-layout.json).

## How the backend works

1. Endpoints live in `Web/Endpoints` for each module.
2. Each endpoint calls a service in `Application/[module]` for business logic and data access.
3. Entities and DTOs are in `Domain`.
4. The DbContext and its interface are in `Infrastructure/Data` and `Application/Common`.
5. Each microservice has its own Docker image.
6. All services are combined in `docker-compose.yml`.

### Adding a backend module

1. Create the database and tables.
2. Define entities and DTOs in `/Domain`.
3. Implement endpoints in `/Web/Endpoints`.
4. Add the projects to the Visual Studio solution.
5. Configure Docker in `docker-compose.yml` and `docker-compose.override.yml`.

### Permissions (roles)

1. Decorate the endpoint function, for example `[ActionAuthorize(Permissions.Task.ViewTaskDetails)]`.
2. Add the permission to `Base/Itm.Domain/Permissions.cs`.
3. Add it to the `Permission` table of the `Core` database.
4. Grant it to roles in the UI: **System Settings > Roles**.
5. Grant it to users in the UI: **System Settings > Users**.

### Audits

1. Register the audit in the CRUD business logic under `Application/...`.
2. Adjust audit logic in `Core/src/Application/Audit` and `Core/src/Domain/Audit`.

## Run locally

```bash
# Frontend
cd Web8.0Angular
npm install
npm start
```

Backend: open the solution `Itm.Fw.v8.0.0` in Visual Studio, Build Solution, then run the **docker-compose** launch profile.

## Example: Task API

| Method | Endpoint | Description |
|---|---|---|
| GET | `api/task/tasks/:id` | Get a task |
| GET | `api/task/tasks` | Get tasks |
| POST | `api/task/tasks/` | Create a task |
| PUT/PATCH | `api/task/tasks/:id` | Update a task |
| DELETE | `api/task/tasks/:id` | Delete a task |

### Task module structure

```text
Task
└── src
    ├── Itm.Task.Application
    │   └── Task
    │       ├── Common        (DbContext interface)
    │       └── Task          (database access and CRUD)
    ├── Itm.Task.Domain.Task
    │   ├── Dto
    │   └── Entities
    ├── Itm.Task.Infrastructure
    │   ├── AutoMapper
    │   └── Data
    │       └── TaskDbContext
    └── Itm.[Service name].Api
        └── Endpoints
```

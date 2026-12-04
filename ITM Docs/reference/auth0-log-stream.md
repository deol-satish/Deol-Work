# Auth0 Log Stream to ITM Framework Authentication Log

How Auth0 log events reach the ITM Framework v8 `AuthenticationLog` table through a custom webhook endpoint, how it was tested, and the list page that shows them. Merged from `Misc/auth0 apie endpoint test.txt`, `Misc/auth0 log stream logs`, `Misc/system-settings.auhentication-log-list.json` and `Misc/Test Auth Header/test_post_request.ipynb` (October 2025). Secret values are not reproduced.

## Setup

- **Auth0 tenant:** `framework.au.auth0.com` (environment `prod-au-1`, tenant name `framework`).
- **SPA application:** client name `Framework`, client id `eeVO9IASrV9uI2cNFxp9td5xfj4kpp3N` (public identifier), app on `http://localhost:8088`, using `@auth0/auth0-angular` 2.3.0 with Angular 19.1.1.
- **Database connection:** `Username-Password-Authentication`.
- **Receiving endpoint (Core API):** `POST api/core/authentication-log/auth0-logstream`. During testing it was exposed through a Visual Studio dev tunnel: `https://kv06dm3c-7077.aue.devtunnels.ms/api/core/authentication-log/auth0-logstream`.
- **Auth0 side:** a Custom Webhook log stream pointing at that URL, with an authorization header.

## Authenticating the webhook

Three header options were tried; all returned `200 OK` and stored the row:

| Header | What it was | Where the value lives |
|---|---|---|
| `X-API-KEY` | Shared API key checked by the endpoint (PowerShell test) | Password manager / API config - not stored here |
| `Authorization: Bearer <Auth0 access token>` | A normal user access token (RS256, audience `https://framework-api`) - expires after 24 h, so unsuitable for a log stream | Not stored |
| `Authorization: Bearer <static webhook token>` | Long-lived HS512 JWT minted by the API for this purpose: `sub = auth0-webhook`, `purpose = auth0-logstream-webhook`, `type = static-webhook-token`, `iss = framework-auth0-webhook`, `aud = framework-api`, expiry 2035 | Password manager - not stored here |

The static webhook token is the one meant for the Auth0 log stream configuration.

## Event payload

Auth0 sends one JSON object per event. Example (a `slo` - successful logout - event; IP and session id replaced):

```json
{
  "log_id": "90020251007001533590183000000000000001223372074653626712",
  "data": {
    "date": "2025-10-07T00:15:33.457Z",
    "type": "slo",
    "connection": "Username-Password-Authentication",
    "connection_id": "con_bjdskeU6Qzw7WhcL",
    "client_id": "eeVO9IASrV9uI2cNFxp9td5xfj4kpp3N",
    "client_name": "Framework",
    "ip": "<client ip>",
    "user_agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) ... Chrome/141.0.0.0 Safari/537.36",
    "details": {
      "return_to": "http://localhost:8088",
      "allowed_logout_url": ["http://localhost:8088/"],
      "session_id": "<session id>"
    },
    "hostname": "framework.au.auth0.com",
    "user_id": "auth0|68df63486a3b908d02e5eca5",
    "user_name": "deol.satish@itmagnet.com.au",
    "auth0_client": {
      "name": "@auth0/auth0-angular",
      "version": "2.3.0",
      "env": { "angular/core": "19.1.1" }
    },
    "$event_schema": { "version": "1.0.0" },
    "environment_name": "prod-au-1",
    "log_id": "90020251007001533590183000000000000001223372074653626712",
    "tenant_name": "framework"
  }
}
```

The API responds with the stored row in camelCase: `id` (new GUID), `logId`, `date`, `type`, `connection`, `connectionId`, `clientName`, `ip`, `userAgent`, `hostname`, `userId`, ...

## Testing the endpoint

### PowerShell

```powershell
$headers = @{
    "Content-Type" = "application/json"
    "X-API-KEY"    = "<api key from password manager>"
}

$body = @{
    "log_id" = "90020251007001533590183000000000000001223372074653626712"
    "data"   = @{
        "date"        = "2025-10-07T00:15:33.457Z"
        "type"        = "slo"
        "connection"  = "Username-Password-Authentication"
        "client_name" = "Framework"
        # ... rest of the payload above
    }
} | ConvertTo-Json -Depth 10

Invoke-RestMethod -Method Post `
    -Uri "https://kv06dm3c-7077.aue.devtunnels.ms/api/core/authentication-log/auth0-logstream" `
    -Headers $headers `
    -Body $body
```

Note: in PowerShell the key `"$event_schema"` inside double quotes expands `$event_schema` as a variable (to empty). Use single quotes: `'$event_schema'`.

### Python

```python
import json
import requests

url = "https://kv06dm3c-7077.aue.devtunnels.ms/api/core/authentication-log/auth0-logstream"
headers = {
    "Content-Type": "application/json",
    "Authorization": "Bearer <static webhook token>",
}
body = { "log_id": "...", "data": { "type": "slo", "...": "..." } }

response = requests.post(url, headers=headers, data=json.dumps(body))
print("Status Code:", response.status_code)
print("Response Body:", response.text)
```

The original notebook is archived (redacted) at [../archive/auth0-experiments/test-post-request.ipynb](../archive/auth0-experiments/test-post-request.ipynb).

## Authentication Logs list page

Page key `system-settings.authenticationlog.list`, title "Authentication Logs", breadcrumb System Settings > Authentication Logs, module `core`, entity `AuthenticationLog`. Full layout JSON: [auth0-authentication-log-list-layout.json](auth0-authentication-log-list-layout.json) (registered in the `LayoutConfig` table - see [../learning/itm-framework-v8/README.md](../learning/itm-framework-v8/README.md)).

- Toolbar (top, sticky): Refresh, Export (XLSX / CSV), Close (to `/`).
- Grid `dynamic-list` named `authenticationlog-list`: list and delete endpoint `core/authentication-log`, form URL `system-settings/authenticationlog/`, export file name `AuthenticationLog`.

| Field | Header | Type | Width |
|---|---|---|---|
| `userName` | User Name (edit link template) | string | 220 |
| `type` | Type | string | 120 |
| `connection` | Connection | string | 200 |
| `clientName` | Client Name | string | 180 |
| `ip` | IP Address | string | 150 |
| `userAgent` | User Agent (not sortable) | string | 400 |
| `tenantName` | Tenant | string | 160 |
| `environmentName` | Environment | string | 160 |
| `date` | Log Date (UTC), `yyyy-MM-dd HH:mm:ss` | datetime | 200 |
| `createdDateTime` | Created At, `yyyy-MM-dd HH:mm:ss` | datetime | 200 |

The migration that created the table was `CreateAuthLogTable` on `CoreDbContext`.

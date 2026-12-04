# JWT and Claims

What a JWT is, what claims are, and how OnsiteLiveV2 reads Azure AD claims to sync a user to CAC. From `Misc/Tutorials Imp Info/JWT Token Claims` (2025).

## What a JWT is

A **JSON Web Token** carries signed information between parties as JSON. It is used for authentication and authorisation - a digital passport saying who you are and what you may do.

Three base64url parts separated by dots:

```text
header.payload.signature
```

1. **Header** - algorithm and token type.
2. **Payload** - the claims.
3. **Signature** - proves the token was issued by the server and not altered.

## Claims

Key-value facts about the user that the identity provider asserts.

| Claim | Meaning |
|---|---|
| `given_name` | First name |
| `family_name` | Last name |
| `oid` | Object ID - unique user id in Azure AD |
| `unique_name` | Usually the email / UPN |
| `email` | Email address |
| `sub` | Subject - who the token is about |
| `iat` | Issued at |
| `exp` | Expiry |
| `roles` | Roles / permissions |

Example decoded payload from Azure AD:

```json
{
  "given_name": "Sarah",
  "family_name": "Johnson",
  "oid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "unique_name": "sarah.johnson@company.com",
  "roles": ["Admin", "Manager"],
  "exp": 1699123456
}
```

## How OnsiteLiveV2 uses it

`OnsiteLiveV2.Application/CAC/Command/ActionRequestExecutionCommand.cs` (around lines 394-405), in `SaveUserAsync`, reads the signed-in user's token and posts the user to the CAC API (`AppSettings.CACAPIUrl + "api/core/user"`, authenticated with the `CACAPIKey` setting):

```csharp
var handler = new JwtSecurityTokenHandler();
var jwt = handler.ReadJwtToken(token);

var apiUrl = AppSettings.CACAPIUrl + "api/core/user";
var apiKey = AppSettings.CACAPIKey;

var sendModel = new
{
    firstName  = jwt.Claims.FirstOrDefault(c => c.Type == "given_name")?.Value,
    lastName   = jwt.Claims.FirstOrDefault(c => c.Type == "family_name")?.Value,
    externalId = jwt.Claims.FirstOrDefault(c => c.Type == "oid")?.Value,
    email      = jwt.Claims.FirstOrDefault(c => c.Type == "unique_name")?.Value,
    roles      = AppSettings.CACRoles,
    mobile     = "015458752",
};
```

Note: `ReadJwtToken` only decodes; it does not validate the signature. That is fine here because the API's auth middleware has already validated the token. `mobile` is a hard-coded placeholder.

## Why JWTs

1. Stateless - no server session store.
2. Signed - tampering is detectable.
3. Self-contained - user info travels with the request.
4. Works across services and domains.
5. No database lookup needed to identify the user.

## Request flow

1. User signs in; the identity provider issues a JWT with claims.
2. The frontend keeps it (memory or localStorage).
3. Each API call sends it in `Authorization: Bearer <token>`.
4. The API validates it and reads claims to identify the user.
5. The API authorises the action from those claims.

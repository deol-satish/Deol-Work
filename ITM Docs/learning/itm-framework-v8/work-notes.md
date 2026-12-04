# ITM Framework v8 - Working Notes (Auth0 implementation, 2025)

Day-to-day notes from the Auth0 implementation on ITM Framework v8 (around Sep-Oct 2025). Merged from `Misc/Tutorials Imp Info/Work_Notes` and the notes appended to the end of `Misc/Tutorials Imp Info/Framework.md`. Passwords and the client secret are not reproduced here.

## Process notes

- Use a **fork** instead of a new branch next time.
- Auth0 work was pushed on branch `auth0-implementation`:

  ```bash
  git push --set-upstream origin auth0-implementation
  ```

- For PR2Pay work, run the `OnsiteLiveV2` and `Web` folder applications.
- Open item at the time: work out what each `ActionStatus` value means (see [../onsite-codebase/cac-get-action-list-query.md](../onsite-codebase/cac-get-action-list-query.md) for the statuses the action list treats as closed).

## Framework test accounts

Two Framework (ITM FW) test logins were used. The passwords are kept in the password manager, not here.

- `deol.satish.1@itmagnet.com.au`
- `arman+dev08@itmagnet.com.au`

## Migrations created

```powershell
Get-Migration -Context CoreDbContext
Add-Migration CreateModifiyTable -Context CoreDbContext
Update-Database CreateModifiyTable -Context CoreDbContext

Add-Migration CreateAuthLogTable -Context CoreDbContext
Update-Database CreateAuthLogTable -Context CoreDbContext
```

More on migrations: [../ef-core-migrations.md](../ef-core-migrations.md).

## Auth0 dev tenant settings (appsettings shape)

The personal dev tenant `deoldev.au.auth0.com` was used for the Management API:

```json
"Auth0": {
  "Domain": "deoldev.au.auth0.com",
  "ClientId": "3B5kjLv4GIkWknDAOMoJAe2P9EkuXFwd",
  "ClientSecret": "<redacted - Auth0 dev tenant client secret, kept in the password manager>",
  "Audience": "https://deoldev.au.auth0.com/api/v2/",
  "DatabaseConnectionName": "Username-Password-Authentication"
}
```

The shared Framework tenant is `framework.au.auth0.com` (see [../../reference/auth0-log-stream.md](../../reference/auth0-log-stream.md)).

## User linking investigation

- Goal: find which data record the work account `deol.satish@itmagnet.com.au` is tied to.
- Finding: two user rows existed; one had `IsDeleted = true`, so the other one is the live record.
- Original `ExternalId` for that account (DisplayName "deol"): `7a48939e-b0db-45b9-8cea-2a8b00d783e4`.
- The Auth0 user id that turned out to be the right one: `auth0|68d37d54be458c89cc67061a`.

## Exchanging an authorization code for tokens (PKCE)

```bash
curl --request POST \
  --url https://deoldev.au.auth0.com/oauth/token \
  --header 'content-type: application/x-www-form-urlencoded' \
  --data 'grant_type=authorization_code&client_id=YOUR_CLIENT_ID&code=YOUR_CODE&redirect_uri=http://localhost:8088/&code_verifier=YOUR_CODE_VERIFIER'
```

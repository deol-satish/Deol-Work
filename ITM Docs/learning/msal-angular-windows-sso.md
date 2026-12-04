# MSAL Angular - Silent Auth and Windows SSO

The MSAL Angular configuration changes that make silent sign-in and Windows SSO work: localStorage cache, the WAM native broker, no forced `prompt: 'login'`, and an `APP_INITIALIZER` that calls `pca.initialize()`. From `Misc/cursor_msal_angular_localstorage_bootst.md` (an export of a Cursor chat; sections 1-3 of the original were not saved, and the summary table covers them).

## Summary

| Change | What it does | Why it matters |
|---|---|---|
| Import `APP_INITIALIZER` | Registers a pre-bootstrap function | Lets MSAL initialise before the app starts |
| `config` variable | Holds the MSAL config, then passes it to `PublicClientApplication` | Refactor only; same behaviour |
| `cache` with `localStorage` | Token cache survives tabs and reloads | Silent token reuse |
| `allowNativeBroker: true` | Enables WAM | Windows SSO in `acquireTokenSilent` on supported setups |
| Remove `prompt: 'login'` | Stops forcing the login screen | Azure reuses an existing session (SSO) |
| `MSALInitializerFactory` | Returns `() => pca.initialize()` | MSAL (and WAM) initialised before use |
| `APP_INITIALIZER` provider | Runs that initializer before bootstrap | Init completes before any guard or HTTP call |

## 1. Enable the native broker (WAM)

```ts
// before
allowNativeBroker: false,

// after
allowNativeBroker: true,
```

- **WAM** = Web Account Manager, the Windows broker.
- `false`: tokens come only from the browser (cache + silent iframe).
- `true`: on Windows + Chrome/Edge + the Windows Accounts extension, `acquireTokenSilent` can use the account signed in to Windows.

## 2. Remove `prompt: 'login'` from the guard config

```ts
// before
authRequest: {
  prompt: 'login',
  scopes: ['user.read'],
},

// after
authRequest: {
  scopes: ['user.read'],
},
```

- `prompt: 'login'` tells Azure to always show the login screen, so it never reuses a session.
- Without `prompt`, Azure reuses an existing session (same browser, Windows SSO, other Microsoft tabs), so returning users get in without the login page.
- Use `prompt: 'login'` only to force re-auth (for example "Sign in with a different account"); use `prompt: 'none'` only when you want strictly silent.

## 3. MSAL initializer

```ts
export function MSALInitializerFactory(
  pca: IPublicClientApplication,
): () => Promise<void> {
  return () => pca.initialize();
}
```

- `pca` is the MSAL browser instance, injected through `deps: [MSAL_INSTANCE]`.
- It returns a no-argument function returning the `initialize()` promise.
- `initialize()` must run once before any other MSAL call (`handleRedirectPromise`, `acquireTokenSilent`). For WAM the broker must be initialised first, otherwise `acquireTokenSilent` may not use the Windows account.

## 4. Register it as an APP_INITIALIZER

```ts
{
  provide: APP_INITIALIZER,
  useFactory: MSALInitializerFactory,
  deps: [MSAL_INSTANCE],
  multi: true
},
```

- `deps: [MSAL_INSTANCE]`: Angular creates the instance via `MSALInstanceFactory` and passes that same instance in, so the instance initialised is the one used everywhere.
- `multi: true`: allows several initializers; this one runs with them before bootstrap.
- Effect: Angular waits for `pca.initialize()` before any component, guard or HTTP request runs.

## Result

Initialise MSAL (and WAM) before bootstrap, cache in `localStorage`, enable the native broker, and do not force `prompt: 'login'` - together these give silent auth and Windows SSO.

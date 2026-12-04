# Auth0 Login Experiments (ITM Framework v8, 2025)

Throwaway pages and a test notebook from the Auth0 implementation on ITM Framework v8 (Sep-Oct 2025). Kept as-is for reference; the live implementation uses `@auth0/auth0-angular`. From `Misc/InProgress-custom-login-page-auth0.html`, `Misc/Test Auth Header/loginform` and `Misc/Test Auth Header/test_post_request.ipynb`.

All three target the Framework tenant `framework.au.auth0.com`, SPA client id `eeVO9IASrV9uI2cNFxp9td5xfj4kpp3N` (a public identifier, not a secret), redirect `http://localhost:8088/`.

## Files

| File | What it is |
|---|---|
| [custom-login-page.html](custom-login-page.html) | In-progress custom sign-in page (Framework logo from the `itmagnet` blob `fw8-login/logo2Large.png`). A choice screen with three options: username/password, passwordless email code, and Google. |
| [auth0-spa-login-form.html](auth0-spa-login-form.html) | Minimal page using `auth0-spa-js` 2.0.0: login form, logout button, user name/email after login, redirect callback handling. |
| [test-post-request.ipynb](test-post-request.ipynb) | Python test that posts an Auth0 log event to the Core API's log-stream endpoint with two kinds of bearer token. Bearer tokens replaced with `<redacted>`. Explained in [../../reference/auth0-log-stream.md](../../reference/auth0-log-stream.md). |

## How the custom login page calls Auth0

| Option | Call |
|---|---|
| Username + password | `POST https://{domain}/oauth/token` with `grant_type=password`, `connection=Username-Password-Authentication`, `scope=openid profile email` (Resource Owner Password grant) |
| Passwordless, step 1 | `POST https://{domain}/passwordless/start` with `connection=email`, `send=code` |
| Passwordless, step 2 | `POST https://{domain}/oauth/token` with `grant_type=http://auth0.com/oauth/grant-type/passwordless/otp`, `realm=email`, `otp=<code>` |
| Google | Redirect to `https://{domain}/authorize?response_type=code&connection=google-oauth2&scope=openid profile email` |

## Why these were not used as-is

- The password and OTP flows return the access token and the page then puts it in the redirect URL (`?access_token=...`), which leaks it into browser history and logs.
- The password grant from a browser needs the grant enabled on the SPA client and bypasses Universal Login protections (MFA, bot detection).
- `auth0-spa-js` has no `loginWithCredentials` method; the second page's login form would not work. The supported route is `loginWithRedirect` / Universal Login with a customised login template.

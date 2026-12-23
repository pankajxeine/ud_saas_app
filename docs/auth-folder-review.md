# `lib/auth` Review

## Executive summary

`lib/auth` is intended to be a reusable Flutter authentication feature for the
central Fastify/OIDC authentication service. It contains:

- a BLoC state machine for login, logout, refresh, callback completion, MFA,
  and SSO;
- OAuth/OIDC models, configuration, PKCE generation, callback adapters, token
  storage, and transaction storage;
- two repository implementations for talking to the authentication service;
- a first-party login page and callback page;
- a generic IAM administration UI for applications, tenants, OAuth clients,
  users, memberships, roles, permissions, SSO connections, MFA policies, and
  audit events.

The folder is not currently one consistent implementation. The current design
contains both a standards-based Authorization Code + PKCE path and an older
direct interaction/credential path. Several endpoint names in the older path
do not match the current central auth service routes. The application should
choose one repository and one endpoint contract before this folder is used as
the canonical login implementation.

Implementation note: the active application login remains under
`lib/features/auth`. A separate embedded first-party flow has been added there
under `lib/features/auth/embedded`. It is disabled by default and can be
enabled with `ProfileConstants.authEmbeddedLogin`. It submits credentials only
to the central auth service, receives a one-time authorization-code callback,
and uses the normal PKCE token exchange; it does not receive or mint tokens in
the embedded credential response.

## Folder structure

```text
lib/auth/
├── core/
│   ├── bloc/          Authentication state machine
│   ├── config/        Issuer, client, redirect, scope, and API settings
│   ├── contracts/     Repository, browser, storage, and interaction interfaces
│   ├── data/          OIDC repositories
│   ├── models/        Session and user value objects
│   ├── platform/      Web and native callback adapters
│   ├── security/      PKCE and token-validation abstractions
│   └── storage/       Token and OAuth transaction persistence
├── module/            Login, callback, status, and settings screens
└── admin/             IAM administration API, BLoC, and screens
```

## Runtime flow intended by the module

### Application startup

`AuthBloc` receives `AuthStarted` and calls `AuthRepository.restoreSession()`.

- If no session exists, the state becomes `unauthenticated`.
- If a valid session exists, the state becomes `authenticated`.
- If the access token is expired and a refresh token exists, the repository
  attempts a refresh.
- If restore or refresh fails, the stored session is cleared and the state
  becomes unauthenticated or failure depending on the path.

### Browser Authorization Code + PKCE login

The intended standards-based path is:

```text
LoginPage
  → AuthBloc(AuthLoginRequested)
  → repository creates state, nonce, verifier, and S256 challenge
  → browser opens /authorization endpoint
  → auth service displays the interaction/login page
  → auth service redirects to Flutter callback with code + state
  → AuthCallbackPage calls completeAuthorization()
  → repository validates state and exchanges code + verifier
  → repository validates the ID token
  → tokens are stored
  → AuthBloc becomes authenticated
```

The PKCE implementation is in `PkceService`. The verifier and state are stored
in `WebSessionOAuthTransactionStore` on web, using tab-scoped
`sessionStorage`. This is appropriate for short-lived OAuth transaction data;
tokens are deliberately not stored in browser local storage by
`WebTokenStorage`.

### First-party credential and MFA flow

`LoginPage` also collects tenant, username, and password. It dispatches
`AuthCredentialsLoginRequested`. `AuthBloc` calls an
`InteractiveAuthRepository`, then supports this state sequence:

```text
loading → mfaRequired → loading → authenticated
```

`FastifyInteractionAuthRepository` and `OAuthAuthRepository` both contain
credential/MFA methods, but they expect different HTTP contracts. The current
central service’s browser interaction endpoints are not the same as the
`/auth/interactions` and `/oidc/interactions` paths assumed by these methods.
This flow should therefore be considered an older or incomplete integration
until the repository and service contract are reconciled.

### SSO flow

`AuthSsoRequested` calls `startSso()` with a provider such as `google` or
`microsoft`. The repository creates a PKCE transaction, adds the provider to
the authorization request, opens the browser, processes the callback, and
stores the resulting session.

The external provider configuration itself is not in this folder. It must be
configured and executed by the central auth service.

### Logout

The repository clears local tokens and opens the OIDC logout endpoint. It may
send `id_token_hint`, `client_id`, and `post_logout_redirect_uri`.

## Core components

### `AuthBloc`

`core/bloc/auth_bloc.dart` is the orchestration layer. It does not make HTTP
requests directly. It delegates to `AuthRepository` and maps results to
`AuthState` values:

- `initial`
- `loading`
- `unauthenticated`
- `authenticated`
- `mfaRequired`
- `failure`

It also converts common Dio errors into user-facing messages for invalid
credentials and rate limiting.

### `AuthConfig`

`core/config/auth_config.dart` holds the issuer, client ID, redirect URI, API
audience, paths, and scopes. Its default paths are:

```text
/oidc/auth
/oidc/token
/oidc/logout
/oidc/interactions
```

These defaults must match the deployed auth service. The current central
service uses `/oauth/auth`, `/oauth/token`, `/oauth/logout`, and browser
interaction routes under `/interaction`. The configuration must be explicitly
provided if those are the active server routes.

### Repository implementations

#### `OAuthAuthRepository`

This is a general OIDC repository. Its normal `login()` method follows
Authorization Code + PKCE. It also contains older direct credential and MFA
methods that call `/auth/interactions` and expect JSON responses containing
`interaction_id`, `authorized`, or `code`.

#### `FastifyInteractionAuthRepository`

This is a Fastify-specific repository. Its normal `login()` method follows the
browser authorization flow. Its credential method posts to an interaction API
and expects a JSON `redirect_uri` after authorization. It also has a separate
SSO implementation and refresh/logout behavior.

Both repositories duplicate state, nonce, verifier, callback, refresh, and
logout responsibilities. Only one should be selected as the production
repository.

### Token validation

`OidcTokenValidator` is an abstraction intended to validate the ID token’s
signature and claims. `RejectingOidcTokenValidator` always throws an
`UnimplementedError`; if this implementation is registered, every successful
OIDC exchange will fail. A production validator must validate at least:

- JWT signature using the issuer JWKS;
- issuer;
- audience/client ID;
- expiration and not-before claims;
- nonce;
- required token type/algorithm policy.

The API/resource service must independently validate access tokens. Decoding a
JWT in `loadCurrentUser()` is only for display and is not authorization.

### Token and transaction storage

`TokenStorage` is the abstraction used for session persistence.

- `SecureTokenStorage` uses `flutter_secure_storage`, suitable for native
  platforms.
- `WebTokenStorage` stores the session only in memory, so a browser reload
  loses the session.
- `OAuthTransactionStore` stores state/nonce/verifier values.
- `WebSessionOAuthTransactionStore` uses `sessionStorage`, which survives a
  same-tab redirect but is cleared when the tab is closed.
- `MemoryOAuthTransactionStore` is process-local and is mainly suitable for
  native flows or tests.

### Callback adapters

`AppLinksCallbackAdapter` opens the system browser and waits for a matching
deep-link callback. It filters by scheme, host, and path; the repository still
performs state validation.

`WebRedirectAuthAdapter` navigates the current browser window to the provider.
`AuthCallbackPage` later reads `Uri.base` and completes the code exchange.

## Login UI behavior

`module/pages/login_page.dart` provides:

- tenant hint input;
- username and password inputs;
- credential login;
- MFA code entry after `mfaRequired`;
- Google and Microsoft SSO buttons;
- error and loading states.

`AuthCallbackPage` processes the browser callback and then sends
`AuthCallbackCompleted` to the BLoC. `AuthStatusCard` displays the current
user and tenant and exposes logout. `AuthSettingsPage` is informational; it
does not edit authentication settings.

## IAM administration UI

The `admin` folder is a generic CRUD console, not the end-user login flow.

`AuthAdminApi` maps resource names to `/admin/v1` endpoints and supports list,
create, update, delete, and client-tenant assignment operations. The BLoC
tracks the selected resource, records, loading state, errors, and messages.

The shell exposes these resources:

```text
applications, tenants, oauth-clients, users, memberships, roles,
permissions, sso-connections, mfa-policies, audit-events
```

The UI assumes that the supplied Dio instance already adds authentication and
handles API errors. The folder itself does not attach a bearer token or enforce
admin permissions.

## Important findings

### 1. Two auth implementations are present

`OAuthAuthRepository` and `FastifyInteractionAuthRepository` overlap heavily.
This increases the risk that login, callback, MFA, and refresh behavior differ
depending on dependency-injection configuration.

### 2. Endpoint contracts are inconsistent

`AuthConfig` defaults to `/oidc/*`, the repositories use `/auth/interactions`
or `/oidc/interactions` for credential flows, while the current central service
uses `/oauth/*` for OIDC and browser routes under `/interaction`.

The route names and request/response shapes must be documented in one shared
contract and then used by one repository.

### 3. Credential login is not the same as browser OIDC login

The browser flow sends the user to the auth service and returns an authorization
code. The direct credential methods send username/password from Flutter to an
interaction API. They should not be treated as interchangeable. For the final
architecture, keep the application on Authorization Code + PKCE and let the
central auth service own the credential page.

### 4. Token validation can be disabled accidentally

The rejecting validator is an explicit placeholder. Production dependency
injection must never register it.

### 5. Browser sessions are intentionally non-persistent

`WebTokenStorage` loses the session on reload. This reduces browser token
persistence risk but means the application must either accept re-login after a
reload or use a carefully designed BFF/secure session strategy.

### 6. Admin UI authorization is external

The admin screens can issue destructive CRUD requests. Access control must be
enforced by the auth service/API, not by hiding widgets in Flutter.

### 7. The resource page dispatches during `build`

`AdminResourcePage` sends `AdminSelectResource` every time it builds. That can
cause repeated network loads and rebuild loops. This is a UI lifecycle concern
to address separately.

### 8. `lib/auth` may not be the active application login

This repository also contains authentication code under
`lib/features/auth`. The application’s dependency injection and route setup
must be checked to determine which module is actually active. Having both
modules in the same application creates a high risk of using different config,
storage, and callback behavior.

## Recommended target design

For the current central auth service, the clean target should be:

1. Keep one `AuthRepository` implementation based on Authorization Code +
   PKCE.
2. Use the central service’s `/oauth/auth`, `/oauth/token`, `/oauth/logout`,
   and `/oauth/me`/userinfo contract.
3. Remove direct credential exchange from the Flutter app. Credentials should
   be entered on the auth service interaction page.
4. Keep state, nonce, and PKCE verifier in tab-scoped web session storage and
   never put the verifier in a URL.
5. Implement a real JWKS-backed `OidcTokenValidator`, or rely on the backend
   for authorization while still validating the ID token before creating the
   client session.
6. Store tenant/application identifiers from verified claims or trusted tenant
   configuration. Never use a client-supplied tenant hint as an authorization
   decision.
7. Configure Dio to attach the access token to resource API calls and handle a
   single refresh/retry path for 401 responses.
8. Keep IAM administration behind server-side permission checks and use a
   dedicated admin repository/API contract.
9. Select either `lib/auth` or `lib/features/auth` as the application-level
   implementation and remove or quarantine the other one.

## Suggested verification checklist

- Confirm which auth module is registered in dependency injection.
- Confirm the actual issuer and redirect URI used at runtime.
- Confirm all configured paths match the central auth service.
- Start a new login and verify state, nonce, PKCE challenge, callback, and
  token exchange in browser/network logs.
- Verify ID-token issuer, audience, nonce, signature, and expiry checks.
- Verify access-token tenant claims are enforced by the resource API.
- Reload the web page and confirm the intended session behavior.
- Test refresh, logout, expired authorization codes, MFA, and failed SSO.
- Test admin API calls with a non-admin token and confirm server rejection.


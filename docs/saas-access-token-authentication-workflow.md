# SaaS Authentication and Access-Token Workflow

This document describes how the Flutter SaaS application obtains an access
token from the central Fastify authentication service and how resource APIs
protect tenant data.

The system uses OAuth 2.0 / OpenID Connect Authorization Code with PKCE.
Flutter is a public OAuth client. It has a client ID, but never a client
secret.

## 1. Responsibilities

~~~~text
Flutter app ──────▶ Central Auth Service ──────▶ CRM/resource API
public client       OIDC, IAM, MFA             verified tenant data
                    PostgreSQL IAM
~~~~

Flutter loads tenant configuration, creates PKCE values, starts authorization,
exchanges the authorization code, stores the session, and sends bearer tokens.

The auth service validates the OAuth client, redirect URI, tenant, credentials,
MFA, membership, PKCE, and token requests.

The CRM/resource API independently verifies the token and enforces tenant
membership and permissions. Flutter is never the authorization authority.

## 2. Sample UI design

### Workspace loading

~~~~text
┌──────────────────────────────────────────────┐
│                  SaaS Workspace               │
│                    [ lock ]                  │
│          Loading workspace configuration…     │
└──────────────────────────────────────────────┘
~~~~

The page calls:

~~~~http
GET http://localhost:9000/v1/demo/config
Origin: http://localhost:3030
~~~~

Example response:

~~~~json
{
  "application_id": "10000000-0000-4000-8000-000000000001",
  "tenant_id": "20000000-0000-4000-8000-000000000001",
  "tenant_name": "Demo School",
  "client_id": "ud-saas-web",
  "redirectUri": "http://localhost:3030/auth/callback"
}
~~~~

### Recommended redirect login

~~~~text
┌──────────────────────────────────────────────┐
│                 Welcome back                 │
│                 Demo School                  │
│                                              │
│          [ Continue to login ]               │
│                                              │
│  Credentials are entered on SaaS Identity.   │
└──────────────────────────────────────────────┘
~~~~

The central auth page renders the email/password and MFA forms. This keeps
credentials inside the central authentication service.

### Optional embedded login

The Flutter-rendered first-party form is separate and disabled by default.
Enable it with:

~~~~dart
authEmbeddedLogin: true,
~~~~

~~~~text
┌──────────────────────────────────────────────┐
│                 Welcome back                 │
│                 Demo School                  │
│                                              │
│ Email or username                            │
│ [__________________________________________] │
│ Password                                     │
│ [__________________________________________] │
│                                              │
│                 [ Sign in ]                  │
└──────────────────────────────────────────────┘
~~~~

Embedded mode does not return an access token from the password endpoint. It
returns a one-time authorization-code callback and uses the same PKCE exchange
as redirect mode.

## 3. Complete redirect-mode flow

~~~~text
Flutter                    Auth Service                 CRM API
  │ GET tenant config          │                           │
  │───────────────────────────▶                           │
  │ create verifier/state      │                           │
  │ GET /oauth/auth            │                           │
  │───────────────────────────▶│                           │
  │                            │ credentials + MFA         │
  │◀──── callback code/state ──│                           │
  │ POST /oauth/token          │                           │
  │───────────────────────────▶│                           │
  │◀──── access/id/refresh ────│                           │
  │ GET resource + Bearer      │                           │
  │───────────────────────────────────────────────────────▶
  │                            │                           │ verify JWT,
  │                            │                           │ tenant + permission
~~~~

### Step 1: Load configuration

~~~~http
GET /v1/demo/config
Host: localhost:9000
Origin: http://localhost:3030
~~~~

The response contains public client data. A client ID is not a secret.

### Step 2: Create PKCE transaction

Flutter generates:

~~~~text
code_verifier  = cryptographically random value
code_challenge = BASE64URL(SHA256(code_verifier))
state          = cryptographically random value
nonce          = cryptographically random value
~~~~

Flutter stores the verifier, state, nonce, tenant ID, and application ID in
short-lived transaction storage. The verifier is never sent to the authorize
endpoint.

### Step 3: Start authorization

~~~~http
GET http://localhost:9000/oauth/auth?
  client_id=ud-saas-web&
  redirect_uri=http%3A%2F%2Flocalhost%3A3030%2Fauth%2Fcallback&
  response_type=code&
  scope=openid%20profile%20email%20offline_access&
  state={state}&
  nonce={nonce}&
  code_challenge={code_challenge}&
  code_challenge_method=S256
~~~~

The auth service validates the active client, exact redirect URI, code flow,
S256 PKCE, allowed scopes, and tenant/client relationship.

### Step 4: Authenticate and bind tenant

Credentials are verified by the auth service. The server requires:

~~~~text
user.status = active
membership.application_id = requested application
membership.tenant_id = requested tenant
membership.status = active
~~~~

If MFA is enabled, the authenticator code is required before authorization.

### Step 5: Return authorization code

The service creates a short-lived, one-time code bound to the client, exact
redirect URI, user, tenant/application context, nonce, and PKCE challenge.

The browser returns to:

~~~~text
http://localhost:3030/auth/callback?code={one_time_code}&state={state}
~~~~

The code is not an access token and cannot be reused.

### Step 6: Validate callback

Flutter checks that the OAuth error is absent, returned state matches stored
state, a verifier exists, tenant configuration exists, and a code exists.

### Step 7: Exchange code for tokens

~~~~http
POST http://localhost:9000/oauth/token
Content-Type: application/x-www-form-urlencoded

grant_type=authorization_code&
client_id=ud-saas-web&
redirect_uri=http%3A%2F%2Flocalhost%3A3030%2Fauth%2Fcallback&
code={one_time_code}&
code_verifier={original_verifier}
~~~~

Example response:

~~~~json
{
  "access_token": "eyJ...",
  "token_type": "Bearer",
  "expires_in": 600,
  "refresh_token": "...",
  "scope": "openid profile email offline_access",
  "id_token": "eyJ..."
}
~~~~

The token endpoint accepts the request only when the verifier matches the
stored S256 challenge. It consumes the authorization code.

### Step 8: Load profile

~~~~http
GET /oauth/me
Authorization: Bearer {access_token}
~~~~

The profile is for display. Resource APIs must independently verify the token.
Decoding a JWT payload in Flutter is never an authorization decision.

### Step 9: Store session

The app stores the access token, user display data, tenant ID, and application
ID. The PKCE verifier, state, and nonce are removed after success.

For production web deployments, prefer a BFF with an HttpOnly, Secure,
SameSite cookie. Browser storage is readable by JavaScript if XSS occurs.

## 4. Embedded-mode flow

### Start transaction

~~~~http
POST /v1/embedded/login/start
Content-Type: application/json
Origin: http://localhost:3030

{
  "clientId": "ud-saas-web",
  "redirectUri": "http://localhost:3030/auth/callback",
  "tenantId": "20000000-0000-4000-8000-000000000001",
  "scope": "openid profile email offline_access",
  "state": "{state}",
  "nonce": "{nonce}",
  "codeChallenge": "{S256 challenge}",
  "codeChallengeMethod": "S256"
}
~~~~

Response:

~~~~json
{
  "transactionId": "...",
  "expiresIn": 600
}
~~~~

The server validates the public client, tenant, exact redirect URI, scope,
state, nonce, and S256 challenge.

### Submit credentials and MFA

~~~~http
POST /v1/embedded/login/{transactionId}/credentials
Content-Type: application/json

{
  "username": "admin@example.com",
  "password": "••••••••"
}
~~~~

Successful response:

~~~~json
{
  "status": "authorized",
  "redirectUri": "http://localhost:3030/auth/callback?code=...&state=..."
}
~~~~

MFA response:

~~~~json
{
  "status": "mfa_required",
  "message": "Enter your authenticator code."
}
~~~~

Then Flutter calls:

~~~~http
POST /v1/embedded/login/{transactionId}/mfa
Content-Type: application/json

{
  "code": "123456"
}
~~~~

The returned callback uses the same callback page and token exchange as
redirect mode. Embedded endpoints never return an access token.

## 5. Calling CRM/resource APIs

~~~~http
GET http://localhost:3000/api/contacts
Authorization: Bearer {access_token}
x-tenant-id: 20000000-0000-4000-8000-000000000001
x-application-id: 10000000-0000-4000-8000-000000000001
~~~~

The API must:

1. Parse the bearer token.
2. Verify JWT signature and algorithm using auth-service JWKS.
3. Validate issuer, audience, expiry, and not-before.
4. Read verified subject, application, and tenant claims.
5. Compare requested tenant with the verified tenant.
6. Resolve active membership.
7. Check role and permission.
8. Query only the resolved tenant data/schema.

Tenant isolation rule:

~~~~text
requestedTenant == verifiedTokenTenant
AND tokenApplication == requestedApplication
AND activeMembership(user, application, tenant)
~~~~

If a token belongs to tenant A, sending x-tenant-id for tenant B must return
403 Forbidden. The header is context only and must never override the token.

## 6. Refresh and logout

### Refresh

~~~~http
POST /oauth/token
Content-Type: application/x-www-form-urlencoded

grant_type=refresh_token&
client_id=ud-saas-web&
refresh_token={refresh_token}
~~~~

The service validates and rotates the refresh token. If refresh fails, Flutter
clears the session and starts a new authorization request.

### Logout

Flutter clears local tokens and opens:

~~~~http
GET /oauth/logout?
  id_token_hint={id_token}&
  client_id=ud-saas-web&
  post_logout_redirect_uri=http%3A%2F%2Flocalhost%3A3030%2Flogin
~~~~

## 7. Security rules

- Never place a client secret in Flutter.
- Never put an access token in a URL.
- Never use a decoded JWT payload as authorization.
- Never let a tenant header override a verified token claim.
- Use exact redirect URIs; do not use wildcard redirects.
- Never log passwords, bearer headers, access tokens, or refresh tokens.
- Require state, nonce, and S256 PKCE.
- Make authorization codes short-lived and one-time.
- Keep embedded login restricted to trusted first-party applications.
- Enforce admin permissions on the server, not only in Flutter widgets.

## 8. Current implementation map

~~~~text
Flutter:
  lib/features/auth/login_page.dart
  lib/features/auth/service/auth_service.dart
  lib/features/auth/embedded/embedded_login_client.dart
  lib/features/auth/embedded/embedded_login_form.dart
  lib/features/auth/oidc_callback_page.dart

Auth service:
  /v1/demo/config
  /oauth/auth
  /interaction/:uid
  /interaction/:uid/login
  /interaction/:uid/mfa
  /v1/embedded/login/start
  /v1/embedded/login/:id/credentials
  /v1/embedded/login/:id/mfa
  /oauth/token
  /oauth/me
  /oauth/logout
  /jwks
~~~~

## 9. Local development

~~~~powershell
npm.cmd run dev --workspace services/auth_service
flutter run -d chrome --web-port 3030
~~~~

Useful URLs:

~~~~text
Auth health:    http://localhost:9000/health
Tenant config:  http://localhost:9000/v1/demo/config
Flutter login:  http://localhost:3030/login
Callback:       http://localhost:3030/auth/callback
Discovery:      http://localhost:9000/.well-known/openid-configuration
JWKS:           http://localhost:9000/jwks
~~~~

Embedded login is enabled by changing the development environment value:

~~~~dart
authEmbeddedLogin: true,
~~~~

After changing the mode, start a new login attempt. Do not reuse an old
authorization code or transaction ID.


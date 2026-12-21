# Security Niche Card: Auth, Identity & HTTP Protocol (`dev-reviewer`)

Load **only** when the diff touches OAuth/OIDC, SAML, MFA/passkeys/WebAuthn, account linking/recovery, API keys/mTLS, or HTTP proxy/cache framing.

## Core Discipline
- Every credential/challenge must bind: **issuer, audience, origin/RP, client, session, principal, resource, assurance level, expiry, and one-time state**.
- Walk the full lifecycle: `issue -> store -> transmit -> consume -> refresh -> revoke` across normal, retry, error, migration, and account-switch paths.
- Effective policy is the **weakest parallel door** (compare UI, API, batch, legacy, mobile/deep-link, and recovery routes).

## Focused Attack Checks
1. **OAuth / OIDC & SAML:**
   - Auth server: exact `redirect_uri` ownership, PKCE & code binding. Relying party: session-bound `state`, ID-token signature/issuer/audience/nonce, selected-IdP binding in multi-provider flows.
   - SAML: verify the signed element is the exact element consumed as identity; safe XML parser; no unsigned fallback; enforce validity window, audience, recipient, and replay check.
2. **MFA, Step-Up, WebAuthn/Passkeys & Account Linking:**
   - MFA enrollment/replacement/disable and recovery-code generation require fresh prior assurance; disabled/stale factors must stop authorizing sessions.
   - Step-up challenges must bind to principal, current session, target operation/resource, expiry, and one-time use (cannot upgrade another session/action).
   - WebAuthn: bind challenge, RP ID, expected origin, credential, `userHandle`, algorithm, and policy-required user verification to the initiating session.
   - Account linking & recovery: require active authenticated session + verified ownership of new identity + bound callback state; invalidate prior reset tokens and sessions on password/recovery change.
3. **API Keys & mTLS:**
   - Verify server-side scope/tenant/environment binding (request params cannot override key scope); no publishable-vs-secret key confusion; no secret keys in client bundles/URLs/logs.
   - mTLS: never trust client-cert identity headers from arbitrary peers; strip incoming identity headers at trusted proxy; reject expired/revoked certs without silent fallback to bearer/anonymous.
4. **HTTP Framing, Host Trust & Web Cache:**
   - Framing/desync (proxies/custom parsers): name both components and exact divergent `Content-Length` / `Transfer-Encoding` / header normalization.
   - Cache poisoning / deception: verify cache key includes every header/cookie/host/auth dimension that changes response content; ensure private dynamic paths cannot be cached as static assets.
   - Missing upstream proxy/IdP/edge cache config -> `Needs Validation (Unrated)`, never guessed.

# ADR 0013: Angular web client with an ASP.NET Core BFF

Status: **accepted by the owner** (2026-12-02). Amends [ADR 0005](0005-web-client.md): the framework and the BFF host change, the token-handling rules do not.

## Context
ADR 0005 picked Next.js mainly because it ships a server part for the backend-for-frontend (BFF). The owner now wants Angular: it pairs well with the .NET backend (DI, typed, opinionated structure) and the owner wants to learn it. Angular alone is a pure SPA, so the cookie/BFF pattern needs a host. The owner asked for the enterprise standard.

## Decision
1. **Angular (standalone components, signals, TypeScript strict)** in `frontend/angular`.
2. **Keep `frontend/web` (Next.js) in the repo, untouched.** It is no longer the default client but stays buildable and in CI, because the owner may return to it. Angular is the primary client from now on.
3. **BFF pattern stays** (IETF "OAuth 2.0 for Browser-Based Apps" recommends it): the browser never holds a token. ADR 0005's "Token handling in detail" applies unchanged: httpOnly `omni_at`/`omni_rt` cookies, single-flight refresh (the backend treats refresh-token reuse as theft), allow-listed proxy paths, same-origin check on state-changing calls, logout clears cookies even if the backend is down.
4. **The BFF is an ASP.NET Core host (`OmniCore.Bff`, YARP reverse proxy)** that serves the Angular build and implements `/bff/auth/*` (login, register, logout, forgot/reset, verify) and `/bff/proxy/**` toward the gateway. It is a gateway-side adapter for one client, not a business service: no database, no domain code. It does **not** count as the fourth service on the wait list (Notes).
5. **Layer rules enforced by ESLint**, same idea as the Next client: `app` -> `features/<name>` -> `shared`; shared never imports features; a feature never imports another feature.
6. Docker: the BFF image contains the Angular production build (multi-stage: node build, then dotnet publish). Compose service `angular` behind a profile of the same name.

## Why this
- ASP.NET Core + YARP is the standard enterprise BFF on the .NET side, reuses the team's one backend language, and can later share JWT/JWKS config with the services.
- Angular's own SSR server would work but would put a second Node runtime next to .NET purely for cookies.
- Keeping tokens in JavaScript memory is simpler but reverses ADR 0005 point 2 and is weaker against XSS. Rejected.

## Consequences
- The .NET sandbox for agent sessions has no NuGet access, so `OmniCore.Bff` is **built and tested by CI only**; until a run shows green it is unbuilt.
- Two web clients exist for a while. CI runs both. Docs say which one is primary.
- ADR 0002 (JWTs are validated in the services, not at the gateway) is unchanged; the BFF only attaches the bearer token.
- Not built yet: Playwright tests, i18n, social login.

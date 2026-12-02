# 0009: Angular web client and .NET BFF

- Status: in progress
- Date: 2026-12-02
- Owner: Claude session with the repo owner
- Related: [ADR 0013](../decisions/0013-angular-web-client.md), [ADR 0005](../decisions/0005-web-client.md), roadmap web items

## Problem
The owner wants Angular instead of Next.js as the web client (fits .NET, wants to learn it). Angular has no server part, so the httpOnly-cookie BFF from ADR 0005 needs a new host. `frontend/web` (Next.js) must stay.

## Scope
Reach feature parity with `frontend/web` in `frontend/angular`: sign in, register, sign out, forgot/reset password, verify e-mail and resend, profile page (personal info, avatar, settings with applied theme, up to 10 addresses), tenant switcher. Plus the BFF host and the Docker/CI wiring.

## Non-goals
- Deleting or changing `frontend/web`.
- New backend endpoints or token-format changes.
- Playwright tests, i18n, social login.
- A fourth business service (Notes stays on the wait list).

## Plan
1. **Step 1, scaffold (this change):** Angular workspace in `frontend/angular` (standalone, strict, ESLint with layer rules, Vitest-compatible unit test runner as generated, `npm run lint|typecheck|test|build`), folder skeleton `app/ features/{auth,profile} shared/`, `frontend.yml` job `angular`, docs.
2. **Step 2, BFF:** `backend/c#/OmniCore.Bff` (ASP.NET Core, YARP, cookie handling, single-flight refresh, allow list, origin check) + tests under `backend/c#/tests/`, added to `OmniCore.slnx` and `backend.yml`.
3. **Step 3, auth features:** login, register, forgot/reset, verify, resend, route guard, HTTP error mapping from problem details.
4. **Step 4, profile features:** profile, avatar, settings (theme applied), addresses, tenant switcher.
5. **Step 5, Docker:** multi-stage image (node build, dotnet publish), `docker-compose.angular.yml` profile `angular`, gateway-smoke check.
6. Docs in the same change as each step: `frontend/angular/README.md`, root `README.md`, `CLAUDE.md`, `docs/guide/architecture.md`, `docs/guide/code-map.md`, `docs/planning/roadmap.md`, `infra/docker/README.md`.
7. CI: `frontend` (adds `angular` job) and `backend` (BFF) must be green per step.

## Risks
- BFF is .NET and cannot be built in the agent sandbox: unbuilt until CI is green (step 2 gets its own push).
- Refresh-token single-flight must be correct or users are logged out by reuse detection; covered by BFF tests.
- Two clients drift apart: Angular is primary, Next only gets security/build fixes.

## Progress
- [x] ADR 0013 written
- [x] step 1 scaffold (code, docs; lint, typecheck, tests, build green locally)
- [ ] step 2 BFF
- [ ] step 3 auth features
- [ ] step 4 profile features
- [ ] step 5 Docker
- [ ] CI reported

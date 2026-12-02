# OmniCore Angular client

Angular 22 (standalone components, strict TypeScript). Primary web client since 2026-12-02; decisions in [ADR 0013](../../docs/decisions/0013-angular-web-client.md), plan [0009](../../docs/plans/0009-angular-client.md). The Next.js client in `frontend/web` is kept.

## Status
Step 1 (scaffold) only: empty shell, layer rules, CI. The BFF host (`OmniCore.Bff`, ASP.NET Core + YARP) and the auth/profile features are the next steps of plan 0009; until then the app cannot sign in.

## Run it
```bash
cd frontend/angular
npm install
npm start          # http://localhost:4200
```

| Command | What |
|---|---|
| `npm run lint` | ESLint, including the layer rules |
| `npm run typecheck` | `tsc --noEmit` for app and specs |
| `npm test` | unit tests (Vitest through `ng test`) |
| `npm run build` | production build to `dist/angular` |

CI: `.github/workflows/frontend.yml`, job `angular`.

## Structure
```
src/app/
  features/auth/       login, register, reset, verify (step 3)
  features/profile/    profile, avatar, settings, addresses, tenant switcher (step 4)
  shared/              API client, problem details, UI building blocks
```
Layers (ESLint `no-restricted-imports`): app shell -> `features` -> `shared`; `shared` imports neither; a feature never imports another feature.

## Rules (carried over from ADR 0005)
- The browser never sees a token; it talks to the BFF (`/bff/...`) only.
- The backend is the authority; client validation is only quick feedback.
- Ids that identify the caller are never sent; the backend takes them from the token.

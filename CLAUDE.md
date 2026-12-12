# CLAUDE.md - map for Claude / agent sessions

Short on purpose: it points at the docs, which hold the detail. Index of all docs: [docs/README.md](docs/README.md).

## Read first
1. [README.md](README.md) and [docs/guide/architecture.md](docs/guide/architecture.md): what the system is and how a request flows.
2. [docs/planning/roadmap.md](docs/planning/roadmap.md): the plan and backlog. [docs/planning/repo-check.md](docs/planning/repo-check.md): numbered findings and known issues.
3. [docs/changelog.md](docs/changelog.md): what changed and when (latest state of each piece of work).
4. [docs/decisions/](docs/decisions/): ADRs. Follow accepted ones; write a new ADR before changing them.
5. Before changing code: [docs/process/workflow.md](docs/process/workflow.md) (plan first), [docs/process/ci-cd.md](docs/process/ci-cd.md), [docs/plans/](docs/plans/README.md). Delegating to the junior agent: [docs/process/opencode.md](docs/process/opencode.md#claude-to-opencode-handoff).

## What this is
**OmniCore**: .NET 9 services in `backend/c#/` (Auth, User, Notification, Shared), Angular client `frontend/angular/` (primary, ADR 0013, scaffold only), Next.js client `frontend/web/` (kept, ADR 0005), Docker infrastructure and nginx gateway in `infra/docker/`.
Each service has layers `Api / Application / Domain / Infrastructure / Contracts`; every project has a README. Code map: [docs/guide/code-map.md](docs/guide/code-map.md). Entities and events: [docs/reference/](docs/reference/).

## Where things are
- Solution `backend/c#/OmniCore.slnx`; tests `backend/c#/tests/` (integration tests use Testcontainers, run one after the other because RabbitMQ binds 5672).
- CI `.github/workflows/` (`backend.yml`, `frontend.yml`, OpenCode and cleanup workflows).
- Compose, gateway, `.env.example` (placeholders are `CHANGE_ME`): `infra/docker/`. Settings come only from environment variables; `appsettings*.json` are git-ignored.
- Docker menu (PowerShell 7): `pwsh infra/docker/scripts/stack.ps1` (choose presets/services/one cloud emulator; `-DryRun` prints commands). Scripts (PowerShell): `backend/c#/scripts/shells/`. New service: [docs/how-to/new-service.md](docs/how-to/new-service.md).
- Web client: `npm run lint|typecheck|test|build` works in the sandbox (`frontend/web`, `frontend/angular`).

## Building and CI (agent sessions)
The sandbox has no NuGet access (403 for nuget.org; do not route around it), so GitHub Actions builds .NET: push the branch, then check the run once with the public API. Details, API calls and modes: [docs/process/ci-cd.md](docs/process/ci-cd.md#ci-rules-for-agents).
- CI mode is `auto` (developer says "manual" to switch): check once per push after other useful work, never poll, fix failures yourself from the annotations.
- Say "CI green" only for a run seen `completed` + `success` (or reported by the developer); otherwise "pushed, CI awaited". Never say a build or tests pass without a run.
- Workflows also run on `docs/**` and `fix/**` branches. Mark code written without a build as unbuilt.

## Rules
- Every non-trivial change starts with a plan in `docs/plans/NNNN-title.md`; risky changes (schema, token format, rename, new service, new dependency) write the ADR first. Update the affected docs and add a [changelog](docs/changelog.md) line in the same change.
- Layers point inward: Api -> Application -> Domain; Infrastructure implements Domain/Application interfaces; Domain never references EF. `Shared` holds only generic code.
- Commands and queries go through MediatR; `UnitOfWorkBehavior` saves **only on success**, so a handler that must persist on a failure result saves explicitly (refresh-token reuse, A1).
- Endpoints are Carter modules under `/api/v1/<service>/...`; protect with `RequireAuthorization()` / `RequireRoles(...)` and check every new endpoint. Caller and tenant ids come from the token, never the body (U3).
- Keep EF migrations in the same commit as entity changes.
- No secrets in git; fake values only (`CHANGE_ME`).
- Commits are small: `docs:`, `feat(auth):`, `fix(auth):`, `refactor(shared):`, `ci:`, `test:`. Work on `develop`; `main` is updated only when the owner asks.
- ADR 0001 (multi-tenancy) and ADR 0003 (token format, [reference](docs/reference/auth-tokens.md)) are accepted: follow them.
- Do not start a fourth service (Notes is on the owner's wait list since 2026-11-25; the pork-shop site is an idea in [docs/planning/ideas.md](docs/planning/ideas.md)) unasked.
- Do not re-enable `Provider=Both` for the broker; do not register `CachingBehavior` without reviewing cache invalidation (S6).

## Junior agent
OpenCode is the only junior agent: small, well-specified tasks (docs, tests, schemas, simple features) via an issue comment `/oc <role>: <task>`. It produces a branch `opencode/<role>-<task>-<run>`; read every line before merging with `git merge --no-ff`. It cannot touch `.github/`, `CLAUDE.md`, secrets or prod compose. Decide per task with the score in [docs/process/delegation.md](docs/process/delegation.md) (hard-no list, 0-10 rubric, one retry, then Claude takes over); cross-cutting or risky work (tenancy, migrations, auth) is always yours. See [docs/process/opencode.md](docs/process/opencode.md).

## Mentoring
**Trigger:** when the owner says "mentor" or "mentor mode" (or similar), switch to guiding: check progress, explain the why, quiz, give the next learning step. **Bar: unbiased, 2-year-developer level, no grade inflation (owner, 2026-12-12; see core-skills-plan).** **Grill, do not trust:** ask for proof (output, code, answers without notes), push follow-ups until the owner's knowledge runs out, never raise a level on a partial pass (owner's order, 2026-12-04). Start by running `python3 docs/learning/progress_dump.py` (review queue from [progress.xlsx](docs/learning/progress.xlsx)); owner claims count only after a mentor verdict.
The owner treats Claude as their senior and is learning Azure (AZ-900 exam first, AI-200 later) and core skills: SQL (intermediate), Angular (comfortable), Docker (intermediate), some DSA ([plan](docs/learning/core-skills-plan.md), sheet "Core skills" in progress.xlsx). Read the progress in [docs/learning/HANDOFF.md](docs/learning/HANDOFF.md) (pasteable into other sessions), guide and quiz the owner from [the plan](docs/learning/ai200-plan.md), and update the tracker ([mentor protocol](docs/learning/azure-path.md#mentor-protocol)).

## Known issues and next steps
Full list: [docs/planning/repo-check.md](docs/planning/repo-check.md); plan: [roadmap](docs/planning/roadmap.md). Owner-side items still open: make `ci-gate` the required check, generate `JWT_PRIVATE_KEY_PEM` and cut over from legacy HS256, drop the plain `token` column afterwards (A6), decide the MinIO image (F7) and whether the User service stays in compose.

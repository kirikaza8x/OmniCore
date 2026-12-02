# OmniCore

OmniCore is a modular, service-oriented backend with Docker infrastructure and two web clients: **Angular** (`frontend/angular`, primary, ADR 0013) and Next.js
(`frontend/web`, kept, ADR 0005). **Only the C# (.NET 9) backend exists today**; services in other languages (for example the Python `owl_editor` service) are planned, see
[docs/planning/owl-editor-integration.md](docs/planning/owl-editor-integration.md).

**Status:** working prototype, not production-ready. All three backend services (Auth, User, Notification) build in CI and have automated unit and integration tests; integration tests use Postgres and RabbitMQ testcontainers. The local Compose stack was smoke-tested on 2026-11-25; all three APIs and required infrastructure reported healthy. Build cache rationale is recorded in [ADR 0012](docs/decisions/0012-dotnet-nuget-build-cache.md). See [docs/planning/repo-check.md](docs/planning/repo-check.md) for the numbered findings and [docs/planning/roadmap.md](docs/planning/roadmap.md) for the plan.

## Documentation
| Doc | What is in it |
|---|---|
| [docs/README.md](docs/README.md) | index of all docs, grouped by folder |
| [docs/guide/](docs/guide/) | [architecture](docs/guide/architecture.md) (services, request path, messaging), [code map](docs/guide/code-map.md), [walkthrough](docs/guide/walkthrough.md) |
| [docs/reference/](docs/reference/) | [entities](docs/reference/entities.md), [integration events](docs/reference/events.md), [auth tokens](docs/reference/auth-tokens.md) |
| [docs/how-to/](docs/how-to/) | [add a service](docs/how-to/new-service.md), [observability stack](docs/how-to/observability.md) |
| [docs/process/](docs/process/) | [change workflow](docs/process/workflow.md), [CI/CD and agent rules](docs/process/ci-cd.md), [OpenCode junior agent](docs/process/opencode.md) |
| [docs/planning/](docs/planning/) | [roadmap](docs/planning/roadmap.md), [repo-check findings](docs/planning/repo-check.md), [owl editor idea](docs/planning/owl-editor-integration.md) |
| [docs/decisions/](docs/decisions/) | ADRs, including [NuGet cache isolation](docs/decisions/0012-dotnet-nuget-build-cache.md) |
| [docs/plans/](docs/plans/README.md), [docs/changelog.md](docs/changelog.md) | one plan per change; what changed and when |

## Repository structure
```
backend/c#/
  OmniCore.slnx                      solution (open in Visual Studio / Rider)
  OmniCore.Shared/                   shared building blocks referenced by every service
    .Domain  .Application  .Infrastructure  .Api  .Contracts
  OmniCore.Services.Auth/            accounts, roles, JWT issuing
    .Api  .Application  .Domain  .Infrastructure  .Contracts
  OmniCore.Services.User/            user profiles (+ avatar), settings, tenant profiles
    .Api  .Application  .Domain  .Infrastructure  .Contracts
  OmniCore.Services.Notification/    e-mail delivery, templates, retries, deduplication
    .Api  .Application  .Domain  .Infrastructure  .Contracts
  scripts/shells/                    scaffold_service.ps1, add-migration.ps1, remove_service.ps1, run.ps1
infra/docker/                        docker-compose.{database,infra,services,gateway}.yml, nginx/, scripts/init-dbs.sql
docs/                                guide, reference, how-to, process, planning, decisions, plans (docs/README.md)
```
Planned, **not in the repo yet** (git does not track empty folders): language folders for
Python / Rust / Go / Java / C++. Shared contracts live in `backend/c#/OmniCore.Shared/OmniCore.Shared.Contracts`.

## Tech stack
.NET 9 / ASP.NET Core, Carter (endpoints), MediatR, FluentValidation, AutoMapper, Entity Framework Core with
PostgreSQL (Npgsql), MassTransit over RabbitMQ and/or Kafka, Redis (cache), MinIO / AWS S3 SDK (object storage),
Quartz (scheduling), Serilog, nginx (gateway), Swagger UI. `Shared.Infrastructure` also references the
`Microsoft.CodeAnalysis` packages.

## Quick start
Everything runs in Docker (PostgreSQL, RabbitMQ, Kafka, Redis, MinIO, the services, an nginx gateway):
```
cd infra/docker
cp .env.example .env        # replace every CHANGE_ME (passwords, JWT_SECRET): the example values are placeholders
docker compose up -d --build
```
On a server, add the production override (it needs `ALLOWED_HOSTS` and `CORS_ALLOWED_ORIGIN` in `.env`):
```
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```
It forces Production, turns Swagger, sensitive logging, detailed DB errors and any-origin CORS off, and stops publishing
the data stores on the host. TLS is not handled here; put a TLS-terminating proxy in front of the gateway.
The gateway listens on `GATEWAY_PORT` (default 8080); Swagger UI is at `/swagger` while the `dev` profile is on.
Or open `backend/c#/OmniCore.slnx` and run a service's `.Api` project against the infra containers. Note that
`appsettings*.json` are git-ignored and not in the repo: settings come from environment variables (the keys are in
`infra/docker/docker-compose.services.yml` (see `infra/docker/README.md`)), so a `.Api` project run outside Docker needs your own
`appsettings.Development.json` or those variables set.
Add a service with `backend/c#/scripts/shells/scaffold_service.ps1`.

**Note:** the only `.env.example` is `infra/docker/.env.example` (the empty one at the repository root was removed).

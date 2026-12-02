# OmniCore walkthrough: what you wrote, what was added later

A study guide for the owner. It follows one request from the HTTP call to the database to the message queue, and marks
which parts were in your own code before Claude started and which came later. Read it next to the code, not instead of it.

All file paths are under `backend/c#/` unless they start with something else. Facts here were read from the code on
`develop` (2026-12-02); anything not read is marked "not traced".

## 1. Where the line is

Your own commits (author `tantttse` / `Fuse`) run from **2026-07-29** (`feat(c#):init`) to the merge of PR #1,
**`ddee157` on 2026-10-05**. Every commit after that is Claude, starting 2026-11-17. Compare any file against that point:

```bash
git show ddee157:"backend/c#/OmniCore.Shared/OmniCore.Shared.Application/Behaviors/UnitOfWorkBehavior.cs"
git diff ddee157 develop -- "backend/c#/OmniCore.Services.Auth"     # what changed in a service since then
git log --format='%h %ad %an | %s' --date=short ddee157..develop -- <path>   # who touched a file and why
```

| Area | State at `ddee157` (yours) | What happened since (Claude) |
|---|---|---|
| **Shared.Domain** (`Entity`, `AggregateRoot`, `DomainEvent`, `Result`, `Error`, `Guard`, value objects, specifications) | complete | `Tenant` added for multi-tenancy |
| **Shared.Application** (MediatR behaviours: Logging, Validation, UnitOfWork, Performance, Caching; abstractions) | complete | `TenantBehavior` added, wired in `DependencyInjection.cs` |
| **Shared.Infrastructure** (EF, interceptors, `EventBus`, outbox helper, MassTransit/Kafka setup, Redis, MinIO) | complete | broker default fixed, per-service queue names, tenant interceptor, OpenTelemetry, small fixes |
| **Auth service** (accounts, roles, refresh tokens, JWT, domain events, integration event) | complete, 40+ feature files (commands, queries, handlers, validators) | security fixes (see section 5), tenants, password reset, e-mail verification, JWKS, hashed refresh tokens |
| **User service** | domain + application code only: no endpoints, no persistence layer | rebuilt: 10 endpoints, EF, consumer for the Auth event (ADR 0004) |
| **Notification service** | did not exist | whole service added |
| **Gateway + Swagger UI** | existed | rate limits, User route, hardening |
| **Scripts** (`scaffold_service.ps1`, ...) | yours | extended |
| **Tests, CI, Docker hardening, observability** | none of the tests/CI | all added |
| **Web clients** (`frontend/web`, `frontend/angular`) | none | all added |

So the core you described (domain -> application -> API, behaviours, the queue) is yours. The areas you lost track of
are mostly the **additions around it**, plus the specific security and tenancy changes inside Auth.

## 2. One request end to end: `POST /api/v1/auth/register`

Layers point inward: **Api -> Application -> Domain**; Infrastructure implements the interfaces.

1. **Endpoint** (Api). `Auth.Api/Endpoints/Accounts/RegisterEndpoint.cs` is a Carter module. It binds the JSON body
   straight into `RegisterCommand` and calls `sender.Send(command)`. No logic here. The route string comes from `Routing/AuthRoutes.cs`.
2. **MediatR pipeline** (Application, shared). `Shared.Application/DependencyInjection.cs` registers the behaviours in
   this order, outer to inner: `Logging` -> `Tenant` -> `Validation` -> `UnitOfWork` -> `Performance` -> handler.
   - `ValidationBehavior` runs every FluentValidation validator for the command (`RegisterCommandValidator`). On
     failure it returns a validation `Result` and the handler never runs.
   - `UnitOfWorkBehavior` runs the handler, and **only if the result is a success** calls `SaveChangesAsync`. This
     one rule explains many later fixes (section 5).
   - `Tenant` is the later addition (multi-tenancy, ADR 0001).
3. **Handler** (Application). `Features/Auth/Commands/Register/RegisterCommandHandler.cs`:
   uniqueness check -> hash password -> `Account.Create(...)` -> attach a refresh token to the aggregate ->
   `accountRepository.Add(account)` -> (later addition: add a default-tenant membership) -> build the JWT -> return
   `Result<AuthResponse>`. Handlers return `Result`, they do not throw for business failures.
4. **Aggregate** (Domain). `Account.Create` validates the value objects and **raises `AccountCreatedDomainEvent`**
   into the aggregate's in-memory list (`AggregateRoot.RaiseDomainEvent`). Nothing is sent anywhere yet.
5. **Save** (Infrastructure). After the handler succeeds, `UnitOfWorkBehavior` calls `SaveChangesAsync`. EF's
   `DispatchDomainEventsInterceptor` fires **before** the commit: it collects the events from all tracked aggregates,
   clears them, and dispatches them through `DomainEventDispatcher` (which uses MediatR `Publish`). It loops, because a
   handler can raise more events, and stops with an exception after 10 rounds (loop guard).
6. **Domain event handlers** (Application, in Auth). For `AccountCreatedDomainEvent` there are two:
   - `AssignDefaultRoleOnAccountCreatedEventHandler`: finds the "User" role and calls `account.AssignRole`.
   - `PublishAccountRegisteredIntegrationEventHandler`: publishes `AccountRegisteredIntegrationEvent` through `IEventBus`.
   Because this runs inside the interceptor, the role assignment and the outbox row end up **in the same database
   transaction as the account**. That is the point of the outbox (next section).

Domain event = inside one service, in memory, before commit. Integration event = between services, through the broker, after commit.

## 3. The queue behaviour

- **Publish side.** `Shared.Infrastructure/EventBus/EventBus.cs` wraps MassTransit's `IPublishEndpoint`. A Kafka variant
  (`KafkaEventBus`) exists; `MassTransitExtensions.cs` picks one from `MessageBroker:Provider`.
- **Transactional outbox.** `Extensions/OutboxExtensions.cs` turns on MassTransit's EF outbox (`UseBusOutbox`) when
  `EnableOutbox` is set. Publishing writes a row to the outbox table in the same transaction as the account; a
  background deliverer sends it to RabbitMQ afterwards. If the app crashes after commit, the message is still sent. If
  the transaction rolls back, no message exists. This is what prevents "account saved, event lost".
- **Consume side.** A consumer implements `IntegrationEventHandler<T>`; `IntegrationEventConsumer<T>` is the MassTransit
  consumer that finds every handler for the event type and runs them all.
  - User service: `Features/Profiles/IntegrationEvents/AccountRegisteredIntegrationEventHandler.cs` creates the profile
    (profile id = account id).
  - Notification service: its own handler sends the welcome e-mail.
- **One queue per service.** `SetEndpointNameFormatter(new KebabCaseEndpointNameFormatter(serviceName, ...))` prefixes
  each queue with the service name. Without it, User and Notification would **share one queue** and each message would
  reach only one of them (repo-check IF6). Claude found and fixed this; it is a good "what went wrong" story.
- **Failure behaviour.** When a handler fails it throws; MassTransit retries and then parks the message in an error
  queue instead of losing it (see the comment in the User handler).

## 4. Login, refresh and logout (token flow)

- Login and register return `AuthResponse(AccessToken, RefreshToken, ExpiresInMinutes)`. The access token is a JWT
  (`JwtTokenService`); the refresh token is an opaque random string.
- `RefreshTokenCommandHandler` looks the account up **by refresh token**, asks the aggregate to
  `RotateRefreshToken` (old one revoked, new one issued), then builds a new JWT with the account's roles and tenant claim.
- If a token that was already used shows up again, the aggregate treats it as theft and **revokes all sessions**. The
  handler then calls `SaveChangesAsync` itself, because `UnitOfWorkBehavior` would skip the save on a failure result
  (finding A1: the revocation used to be silently lost).
- Design reasons are in `docs/reference/auth-tokens.md` and ADR 0003: refresh tokens are stored **hashed**, a rotation guard
  (`xmin`) prevents two parallel refreshes both succeeding, sessions are capped at 10, RS256 + JWKS endpoint.
- Not traced line by line for this guide: `LoginCommandHandler` (note A9: same generic failure message for unknown
  user and wrong password, constant-cost check), `LogoutCommandHandler`, `JwtTokenService`.

## 5. Changes inside your original code (read these diffs first)

These are the places where a file you wrote was changed. Each commit message says why.

```bash
git log --format='%h %ad %s' --date=short ddee157..develop -- backend/c#/OmniCore.Services.Auth backend/c#/OmniCore.Shared | head -40
```

Highlights from the history: refresh-token reuse persistence (`c68d898`), no password hash cached in Redis
(`c5ca9ac`), admin-only `UpdateRole`/`GetAccountById` (`8a72059`), JWT algorithm pin and startup validation (`33f7d34`),
broker default set to RabbitMQ (`417cd66`), input limits (`2be8a26`). The full list with reasons: `docs/planning/repo-check.md`
(findings S1-S13 Shared, A1-A18 Auth, U1-U10 User).

## 6. The parts you did not write: where to start

| Area | Read first | Then |
|---|---|---|
| Multi-tenancy | `docs/decisions/0001-multitenancy.md`, `docs/plans/0007-multitenancy.md` | `TenantBehavior`, `TenantSaveChangesInterceptor`, Auth `TenantSelector`, `tenant_id` claim |
| Password reset, e-mail verification | ADR 0009, plan 0004 | Auth commands `RequestPasswordReset`, `ResetPassword`, `ConfirmEmail`; Notification consumers |
| User service | ADR 0004, `docs/reference/entities.md` | `OmniCore.Services.User.Application/Features` |
| Notification service | ADR 0006, `docs/how-to/new-service.md` | `OmniCore.Services.Notification.Application` (channels, templates, dedup) |
| Gateway | ADR 0002, `infra/docker/nginx/` | rate limits, why JWTs are validated in the services |
| CI | `docs/process/ci-cd.md` | `.github/workflows/backend.yml` |
| Web clients | ADR 0005, ADR 0013 | `frontend/web/README.md`, `frontend/angular/README.md` |

## 7. Check yourself (answer without opening the code, then verify)

1. What are the five MediatR behaviours, in what order do they run, and which one only acts on success?
2. Why does `UnitOfWorkBehavior` skip saving on a failure result, and what had to be done for refresh-token reuse?
3. What is the difference between a domain event and an integration event? Which one crosses a service boundary?
4. At which moment are domain events dispatched, and why does that make the outbox row part of the account's transaction?
5. What problem does the outbox solve? What would break without it?
6. Why did User and Notification need a service-prefixed queue name?
7. What happens to a message whose handler keeps throwing?
8. How does a refresh-token rotation detect theft, and what is revoked when it does?
9. Where do the caller's account id and tenant id come from in a request, and why never from the body?
10. Trace `POST /register` through every file it touches, without notes.

## 8. Honest summary for interviews

A true and defensible version: "I designed and wrote the Shared kernel and the Auth service (DDD, MediatR pipeline,
domain and integration events, outbox). I used an AI assistant for the review, security fixes, tests, CI, the User and
Notification services and the web client, and I can explain the design decisions in the ADRs." Only say what you can
back up: sections 2 and 3 are your core, so be able to explain those cold.

## Limits of this guide
- Based on code reading, not on a running stack: the compose stack has never been started end to end (see `CLAUDE.md`).
- Sections 4 and 6 point to code and docs not traced here; verify before quoting them.

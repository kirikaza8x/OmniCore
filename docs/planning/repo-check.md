# Repo check: findings

Written from a read-through of the repo and verified against the code. **Nothing was built or run** (no .NET SDK in the
review environment), and there are no tests. Each finding names the [roadmap](roadmap.md) phase that fixes it.
Findings from the code review of each service are appended below as they are done.

**Update 2026-11-20:** the solution now builds and the Auth unit and integration tests pass in GitHub Actions, so the
"fixed, not built" notes below are now built (compile and CI only: only the register / login / refresh / reuse path is
tested). Building found three things the read-through missed (A19 below, a syntax error in `RegisterCommandValidator`,
missing xunit usings in the test projects), which is why review without a build is not enough. Docker-related items
(F3, F4, F7) are still only checked with `docker compose config`.

**Update 2026-11-23:** Auth, User and Notification all build and have unit and integration tests in CI. Notification's
missing initial migration and dedup race were found and fixed (NT1/NT2). Stale doc claims were corrected across the
service READMEs, architecture, layer index, ADR 0002 and this file; missing Notification READMEs and ADR 0006 were
written. The full compose stack is still not smoke-tested.

| # | Finding | Why it matters | Phase |
|---|---|---|---|
| 1 | **No automated tests and no CI**: no `tests/`, no `.github/`, and `OmniCore.slnx` has no test project | A broken build or a regression is only found by hand | 1 |
| 2 | **User service is not reachable through the gateway**: `nginx.conf` routes only `/api/v1/auth/` and `/specs/auth.json`, although `SWAGGER_URLS` already lists `/specs/user.json` | The "single entry point" covers only Auth, and the Swagger UI entry for User is dead | 3 |
| 3 | **Unsafe compose defaults** in `docker-compose.services.yml`: `Database__EnableSensitiveDataLogging` and `EnableDetailedErrors` default to `true`, `Cors__AllowAnyOrigin` to `true`, `AllowedHosts` to `*` | Fine for local dev, dangerous if the file is reused for a server | 2 (**fixed, not started**: the three switches now default to `false` and `.env.example` enables them for dev; `docker-compose.prod.yml` requires `ALLOWED_HOSTS` and an explicit CORS origin. `AllowedHosts` still defaults to `*` in the base file) |
| 4 | **Guessable example secrets** in `infra/docker/.env.example` (`POSTGRES_PASSWORD`, `guest/guest`, `minioadmin`, a readable `JWT_SECRET`); the **root `.env.example` is empty** | Copying the example gives a working but insecure setup; the empty root file misleads | 2 (**fixed**: `CHANGE_ME` placeholders, root file removed. The `JWT_SECRET` placeholder is 32+ chars so the stack still starts, which also means a forgotten replacement is not caught at startup) |
| 5 | **One shared symmetric JWT secret** (HS256) in every service (`JwtTokenService`, `JwtAuthenticationExtensions`) | Any service that can validate a token can also forge one; non-.NET services would need the secret too | 4 (**code done, green in CI 2026-11-20**: RS256 + JWKS; the prod override now requires `JWT_PRIVATE_KEY_PEM` as of 2026-11-23. Owner still generates the key and removes `JWT_SECRET` after cut-over) |
| 6 | **Gateway has no rate limiting and no auth check**; rate limiting exists only inside the services (`RateLimiterExtensions`) | Abuse protection depends on every service being configured | 3 |
| 7 | **Unpinned images**: `swaggerapi/swagger-ui:latest`, `provectuslabs/kafka-ui:latest`, `apache/kafka:latest`, `minio/minio:latest` | Builds are not reproducible; a `latest` bump can break the stack | 2 (**fixed and verified in CI 2026-11-20**: all eight images pinned and each tag exists. **New finding:** the official `minio/minio` image was removed from Docker Hub and Quay (even old release tags 404), so the old `latest` could no longer be pulled. Stopgap: `coollabsio/minio:RELEASE.2025-10-15T17-29-55Z`, a third-party rebuild with the same CLI that starts healthy in CI. **Owner decision:** keep that fork, build MinIO from source yourself, or move to another S3-compatible store (SeaweedFS, Garage, RustFS were all pullable); the code only needs an S3 API) |
| 8 | **Both brokers on by default in compose** (`MessageBroker__Provider=Both`) while the code default is `RabbitMQ`, and the outbox is documented as RabbitMQ-only | Two systems to run and keep consistent; unclear which events are outbox-protected | 6 |
| 9 | No published contracts for non-.NET consumers (no OpenAPI export, no event schemas) | Other-language services cannot generate clients | 5 |
| 10 | Single auth + single user model: `UserTenantProfile` exists in User, `Tenant` exists as a base type in `Shared.Domain`, but there is no tenant concept in Auth, tokens or queries | Blocks several services sharing one identity across tenants | 8 |

## 2a. OmniCore.Shared review

Read-through of `Shared.Api`, `Shared.Application` behaviours, and the messaging / config / storage parts of
`Shared.Infrastructure`. **Nothing was built or run** (no .NET SDK, no Docker daemon): every "fixed" below is a source
change that still needs `dotnet build` and a smoke test by the owner. Status: **fixed** / **open** (with the phase).

| # | Severity | Finding | Status |
|---|---|---|---|
| S1 | high | Compose defaulted `MessageBroker__Provider` to `Both`, but `MessageBrokerConfig.Validate` only accepts `RabbitMQ` or `Kafka`, so a stack started from `.env.example` fails at startup. `MESSAGE_BROKER_*` were also missing from `.env.example` | **fixed**: default is `RabbitMQ`; both keys added to `.env.example`. "Both" was never a working mode (code treats anything but `Kafka` as RabbitMQ), so F8 is now about dropping Kafka from the default stack (phase 6) |
| S2 | high | Per-client rate limiting collapses behind the gateway: `UseForwardedHeaders` is only called inside `UseSwaggerDocumentation` (so not when Swagger is off) and trusts only loopback proxies by default, so `RemoteIpAddress` is the nginx container for every anonymous caller. All anonymous callers share one `ip:` partition: one client can exhaust the quota for everyone, and a single IP is not actually limited | open (mitigated 2026-11-20: the gateway now does the per-IP limiting, so this limiter is a coarse backstop; the code fix still needs trusted-proxy config) |
| S3 | medium | Only the global limiter applies (100/min per user or IP, configured by compose). `RequireRateLimiting` is never used and compose defines a single policy `fixed`, so login and refresh have no stricter limit | **mitigated at the gateway** 2026-11-20 (credential endpoints 10/min per IP, see ADR 0002); the in-service policies are still unused |
| S4 | low | `AddCustomRateLimiting` and `RateLimitPolicies` were dead code with policies from another project (Payment, Order, AiGenerate, an unregistered `Webhook`) | **fixed**: removed |
| S5 | medium | JWT bearer validation did not pin the algorithm; `JwtConfig` (32-char secret, issuer, audience) was bound with plain `Configure`, so a short secret only failed at the first token | **fixed**: `ValidAlgorithms = HS256`; `AddConfig<JwtConfig>()` validates on start. `RequireHttpsMetadata=false` and `SaveToken=true` left as they are (revisit with JWKS, phase 4) |
| S6 | medium | `CachingBehavior` is `internal` and never registered in `AddSharedApplication`, so `ICacheableQuery` does nothing (GetRoles, GetRoleById, GetAccountById, GetUserProfileById are all uncached). It also passes no cancellation token to `next()` and the key is whatever the query supplies | open: do not just register it, cached reads need an invalidation review first (phase 7, with Auth/User) |
| S7 | medium | `MapHub<LogHub>("api/logHub")` was anonymous. Nothing publishes to it today (`AddSignalRLogger` is never called), but compose turns on `EnableSensitiveDataLogging`, so enabling the logger would stream sensitive logs to anyone | **fixed**: `RequireAuthorization()` |
| S8 | medium | CORS with `Cors__AllowAnyOrigin=true` uses `SetIsOriginAllowed(_ => true)` + `AllowCredentials()`, i.e. any origin with credentials; with no config the fallback is `AllowAnyOrigin` | open, phase 2 (compose default of `true` is F3) |
| S9 | low | `GlobalExceptionHandler` logs client cancellations as errors and maps everything to 500 (no 409 for concurrency, no 499 for aborted requests) | open |
| S10 | low | `DispatchDomainEventsInterceptor.SavingChanges` (sync) blocks on async dispatch (`GetAwaiter().GetResult()`). The async path used by the unit of work is fine; domain events do run before the commit, in the same transaction, with a loop guard of 10 | open |
| S11 | medium | `appsettings*.json` are git-ignored and absent, yet `AddApi` throws if `RateLimiting` is missing (and `Jwt`, `MessageBroker` are required too). Services only start with the compose environment variables | docs corrected (README); a documented `appsettings.Development.json.example` is a phase 2 item |
| S12 | low | `UnitOfWorkBehavior` calls `SaveChangesAsync` after every command; `ITransactionalCommand` exists but nothing uses it, so there is no explicit transaction around handlers that save more than once | open, phase 7 |
| S13 | low | `MinioStorageService` trusts the client's `ContentType` and file name (sanitised only against invalid path characters); the object key gets a GUID prefix, so there is no overwrite or traversal | noted; content-sniffing is in the User review |

### Findings from the per-layer READMEs (`README.md` in each project; started 2026-11-21)
| # | Sev | Finding | Status |
|---|---|---|---|
| D1 | medium | `ISoftDeletable` is only `IsActive`; `AuditableEntityInterceptor` turns a hard delete into `IsActive = false`, while `Account` also has `IsDeleted` / `DeletedAtUtc` that nothing sets through the interceptor. Two meanings (inactive vs deleted) share one flag | open, see `docs/reference/entities.md` |
| D2 | low | `PagedQuery.SortColumn` defaults to `"CreatedAt"`; entities that are not `IAuditableEntity` (e.g. `Role`) have no such column | open |
| D3 | low | `IDomainEvent : INotification` ties Shared.Domain to MediatR | open, accepted for now |
| D4 | low | Namespaces do not match folders (`Data/Repositories` -> `...Domain.Repositories`, `ValueObject` vs `ValueObjects`, `OmniCoreApplicationException` is in Domain's `Abstractions/` but declares `...Application.Exceptions`) | open |
| D5 | low | Two value-object styles (abstract `ValueObject` class and sealed records) | open, use records for new code |
| D6 | low | Unused: `Guard`, `DomainException`, `OmniCoreApplicationException`, `Address`, `Money`, `DateRange`, `ITenantScoped`, `TenantEntity` | open, decide with ADR 0001 |
| C1 | low | `IntegrationEvent` has no version / event-type field; `IPartitionedIntegrationEvent` does not extend `IIntegrationEvent`; without a partition key Kafka uses a random GUID, so no per-aggregate ordering | open |
| AP1 | medium | `CachingBehavior` could never work even if registered: its constraint `TRequest : ICacheableQuery<TResponse>` (with `TResponse : Result`) cannot match a query that is `ICacheableQuery<AccountResponse>` (its pipeline response is `Result<AccountResponse>`); caching a `Result<T>` object also has no deserialization path | open, with S6 |
| AP2 | medium | Cache invalidation keys differ from query keys (`GetAccountByIdQuery:<id>` vs `auth:account:id:<id>`) | open, fix together with S6/AP1 |
| AP3 | low | `PerformanceBehavior` keeps an instance `Stopwatch` that is never reset (correct only while transient) | open |
| AP4 | low | Unused: `IEmailSender` (no implementation), `IOutboxService`, `IStreamCommand*`, `PagedRequest` family (`PageNumber` not clamped), `BaseDto`/`AuditableDto`, `SlugHelper` | `IEmailSender` now has `SmtpEmailSender` in Notification; the rest remain unused |
| AP5 | low | Unused `Serilog` package in Shared.Application; AutoMapper profiles and hand-written mapping extensions coexist | open |
| I1 | medium (latent) | `ApplyDynamicFilters` / `ApplyDynamicSorting` paste client `Field` and `Logic` into a Dynamic LINQ string: filter/sort on any property (e.g. `PasswordHash.Value`) and `or` injection; parse errors return the unfiltered query. No endpoint exposes it yet | open, fix with a per-query field allow-list before any endpoint uses `AdvancedPagedQuery` / `PagedQuery.SortColumn` |
| I2 | low | `CacheService.RemoveByPrefixAsync` scans `<prefix>*` but Redis keys are stored as `<InstanceName><key>`, so it matches nothing (no caller yet) | open |
| I3 | medium (when a 2nd consumer appears) | RabbitMQ queue names and Kafka group ids (`<topic>-consumer`) were not service-scoped: two services handling the same event would split messages instead of both receiving them | **fixed**: `KebabCaseEndpointNameFormatter(serviceName, ...)` prefixes queues and Kafka group ids; User and Notification consume events |
| I4 | low | Dead/unwired: correlation-id middleware + accessor (accessor unregistered), `UseDeviceId`, `AddSignalRLogger`, `AddCacheServices`, duplicate `EventBus`, commented-out health checks and resilience, `QdrantConfig` | open |
| I5 | low | `AddControllers()` registered although every endpoint is a Carter module | open |
| I6 | low | Handlers of one integration event run in parallel and are all retried when one fails (must be idempotent); the Kafka path has no retry or outbox | open |
| I7 | low | Four `Microsoft.CodeAnalysis.*` packages referenced, unused by code (maybe EF tooling pins) | open, check before removing |
| I8 | low | `CurrentUserService.DeviceId` trusts the client `X-Device-ID` header | open |
| W1 | medium | `UseRateLimiter` runs before `UseAuthentication`, so the per-user partition never applies and every client shares the IP bucket (S2: the IP is the gateway's) | open |
| W2 | low | Named rate-limit policies are registered but never applied (`RequireRateLimiting` unused); only the global policy limits | open |
| W3 | low | Two response shapes (`ApiResult` on success, `ProblemDetails` on failure); `isSuccess` redundant | open, by design for now |
| W4 | low | Problem `Title` is the error code; validation codes are property names, not stable codes | open |
| W5 | low | `GlobalExceptionHandler` depends on `PostgresException` | open, accepted |
| W6 | low | `RequireRoles` is case-sensitive, `CurrentUserService.IsInRole` is not | open |
| W7 | low | `RequireHttpsMetadata=false`, `SaveToken=true` unused, double `AddSignalR`, `FIleUpload.cs` file-name typo | open |
| AA1 | medium | No authorization fallback policy: an Auth endpoint that forgets `RequireAuthorization()` is public (all current ones are fine, nothing enforces it) | open |
| AA2 | low | `CreateRoleEndpoint` calls `ToCreated("message")`, which binds the message to the `uri` parameter, so `Location` is the message | open |
| AA3 | low | `LogoutEndpoint` is anonymous (refresh token is the credential), no rate limit beyond the gateway | open, see Application README |
| AA4 | medium | Missing endpoints: ~~password reset, e-mail confirmation~~ (written 2026-11-24, ADR 0009, **unbuilt: CI result awaited**), password change, MFA, external login, session list/revoke, deactivation, role delete (entities exist for most) | partly done, roadmap |
| AA5 | low | Public endpoints bind the command from the body, admin endpoints bind a request DTO | open |
| AN1 | medium | Register hard-codes role `User` in the token while the role row is attached by an event handler that only logs when the role is missing | open |
| AN2 | low | Role changes take effect only at the next token refresh; removing a role does not revoke sessions | open, document |
| AN3 | low | Dead cache code: evicted keys are never written, `PasswordChanged`/`EmailConfirmed` never raised, key mismatch (AP2) | open, with AP1/AP2 |
| AN4 | low | Cache eviction runs before the save in Create/UpdateRole | open |
| AN5 | low | `IGooglePayloadValidatorService` has no caller; Application depends on `Google.Apis.Auth` through its payload type | open, with A5 |
| AN6 | low | `IJwtTokenService` has five members no handler uses | open |
| AN7 | low | Password rules only in the register validator; register does not trim like login | open |
| AN8 | medium | No audit trail (`SecurityAuditLog` never written); `AccountDto` carries the password hash for no reason | open |
| AC1 | low | Only one integration event; no contracts for e-mail changed, deactivated/deleted, role changed | open, with AA4 |
| AC2 | low | `AccountRegisteredIntegrationEvent` carries `FirstName`/`LastName` that Auth does not store (filled with username / empty) | open |
| AI1 | medium | Usernames are case-sensitive (`Alice` and `alice` both allowed), e-mail is lower-cased | open, needs ADR + migration |
| AI2 | low | `SessionRepository` / `UserSession` / `user_sessions` unused (refresh tokens are the sessions) | open, entity review |
| AI3 | low | Soft-delete query filters commented out, repositories return soft-deleted accounts (login still refused: `SoftDelete` sets `IsActive=false`) | open, with D1/AD3 |
| AI4 | low | `GoogleAuth__ServerClientId` is required at startup although no endpoint uses Google login | open |
| AI5 | low | BCrypt cost hard-coded (12), no rehash on login | open |
| AI6 | low | Every account lookup includes tokens, roles and role rows | open, watch |
| AI7 | low | Role name check uses `ToLower()` in SQL, the unique index is case-sensitive | open |
| AI8 | low | Migrations named by timestamp only; plain token columns remain | open (A6) |
| AD1 | medium | System roles identified by string literals and renamable via `UpdateRole`; renaming `Admin`/`User` breaks authorization and default role | open, needs migration (`IsSystem`) |
| AD2 | medium | `Deactivate`, `SoftDelete`, `AttachEmail` raise no events and ignore their actor parameters | open, with AC1 |
| AD3 | low | Soft delete half done: username/e-mail stay reserved, no restore/purge/query filter | open, with D1/AI3 |
| AD4 | low | Entities use `DateTime.UtcNow` directly (no fake clock in tests) | open |
| AD5 | low | Inconsistent collection encapsulation; `Role` not audited | open, entity review |
| AD6 | low | Unused/duplicate: `UserSession`, identifier specification, `ISessionRepository`; MFA secret "encrypted" with no encryption | open, entity review |
| AD7 | low | `Username` has no reserved names and is case-sensitive; `PasswordHash` has no format check | open, with AI1 |
| AD8 | low | `AccountCreatedDomainEvent` has empty-string e-mail and unused names | open, with AC2 |

## 2b. OmniCore.Services.Auth review

Read: register / login / refresh / logout handlers, `Account` refresh-token logic, `RefreshToken`, the repository,
JWT / refresh / password / Google services, all endpoints, the event handlers, role seeder, DI, and the account and
refresh-token EF configurations. **Not reviewed:** the EF migrations against the model, the Role/MFA/ExternalLogin/
SecurityToken entities beyond their existence, and the other Role handlers. **Nothing was built or run**; every
"fixed" is a source change that needs `dotnet build` plus a smoke test.

| # | Severity | Finding | Status |
|---|---|---|---|
| A1 | high | Refresh-token **reuse detection never persisted**: `RotateRefreshToken` revokes all tokens on a reused one but returns a failure, and `UnitOfWorkBehavior` saves only on success, so the revocation was dropped | **fixed**: the handler saves explicitly on `Auth.TokenReuseDetected` |
| A2 | high | `PUT` update-role needed only a signed-in user (any account could edit roles); `GetAccountById` let any signed-in user read any account (email, roles). Create/assign/remove/get roles were already admin-only | **fixed**: both require `Admin`/`SuperAdmin`; `/me` is the self endpoint (breaking for non-admin callers of `GET /accounts/{id}`) |
| A3 | medium | Login cached an account DTO **including the password hash** in Redis for 10 min (stale after a password change; the invalidation handler used a different key, `auth:account:id:`, so it never matched) | **fixed**: login reads the aggregate from the database; the unused invalidation handler stays (cleanup with F-cache work, phase 7) |
| A4 | medium | Register allowed usernames of 31-50 chars (validator 50, value object and column 30) so they failed late; no max length on password (bcrypt reads 72 bytes, large bodies were hashed) or email | **fixed**: limits 30 / 128 / 256. Login already had `NotEmpty` rules (kept) plus the same maxima |
| A5 | low | `JwtTokenService.ValidateToken` did not pin the algorithm (used by nothing on the request path today) | **fixed** |
| A6 | high | **Refresh tokens are stored in plain text** (`refresh_tokens.token`, unique). A database read gives live sessions | **fixed in code (ADR 0003 step 1, CI green)**: SHA-256 stored, backfilled so sessions survive. Remaining: a later migration drops the old plain `token` column (still holds old values) |
| A7 | medium | No concurrency control on rotation: two parallel refreshes with the same token both succeed and fork the session (no row version / `xmin`) | **fixed (ADR 0003 step 2, CI green)**: xmin concurrency token, test with 8 parallel refreshes |
| A8 | medium | No brute-force protection: no lockout or failed-attempt counter, and no endpoint-specific rate limit (see S3). bcrypt cost 12 is fine | **partly mitigated** 2026-11-20: gateway limit of 10 credential requests/min per IP slows guessing (ADR 0002); still no lockout or failed-attempt counter, so open |
| A9 | medium | Account enumeration: login answers `NotFound` ("No account found matching ...") vs `Unauthorized` for a bad password; register answers `Conflict` for a taken email | **fixed** (2026-11-23): generic login failure with a constant-cost hash check |
| A10 | low | `AddRefreshToken` is called with no `maxActiveSessions`, so every login adds a row, and expired or revoked tokens are never purged (Quartz is available) | **fixed (ADR 0003 step 3, CI green)**: cap 10 per account, Quartz purge of rows expired > 30 days |
| A11 | low | Register uniqueness is check-then-insert: a race hits the unique index and surfaces as a 500 instead of a 409 | **fixed** 2026-11-20, untested: `GlobalExceptionHandler` now maps a Postgres unique violation (23505) to a 409 problem response instead of a 500 |
| A12 | medium | Register returns tokens immediately; `IsEmailConfirmed` exists, and `SecurityToken` / `MfaMethod` / `MfaRecoveryCode` entities exist, but there are no confirmation, reset or MFA endpoints | open, product decision |
| A13 | low | `GooglePayloadValidatorService` and `ExternalLogin` exist but nothing calls them (no Google endpoint), so the README / docs claim of "Google sign-in" was wrong; the validator echoes exception text into its error | docs corrected; open |
| A14 | low | Register hard-codes `roles: ["User"]` in the token while the role is assigned by a domain-event handler that silently skips when the role is missing | open, phase 7 |
| A15 | medium | **No way to get the first admin**: `RoleSeeder` seeds roles only, and role endpoints need `Admin` | **fixed** (2026-11-23): `AdminSeeder` from `ADMIN_EMAIL`/`ADMIN_USERNAME`/`ADMIN_PASSWORD` |
| A16 | low | `RefreshToken` uses `DateTime.UtcNow` directly (not `IDateTimeProvider`), which makes expiry hard to unit-test; `AccountDto` still carries `PasswordHash` | open, phase 1 (with tests) |
| A17 | low | Access tokens cannot be revoked (logout only revokes one refresh token; 15 min default lifetime); no logout-all | accepted for now |
| A18 | low | Migrations run at startup in every replica (`UseAuthInfrastructureAsync`); `/health` is a bare liveness check with no database or broker probe | open, phase 2 |
| A19 | high | `PasswordHasher` did not end in `Service`, so the Scrutor scan in `AddAuthInfrastructure` never registered `IPasswordHasherService`: Register and Login handlers could not be constructed (the app would fail at the first register/login request in Production, at startup with validation on) | **fixed**: class and file renamed `PasswordHasherService`; found by the first CI integration run. Convention to keep: the scan registers only `*Service` and `*Repository` classes |
| A20 | medium | `Account.IsActive` was never set to `true` in the domain; it relied on the column `HasDefaultValue(true)`, so a new account was inactive in memory until reloaded (any code or test that checks `IsActive` before a save would reject it) | **fixed**: set in the constructor, no schema change; found by the first handler tests |

## 2c. OmniCore.Services.User review

Read: the whole Domain and Application projects, `Program.cs`, the csproj references and the compose service.
**Nothing was built or run.** The headline: **User is a design sketch, not a running service yet.**

| # | Severity | Finding | Status |
|---|---|---|---|
| U1 | high | `Program.cs` registers none of the layers (no `AddApi`, no application or infrastructure registration), and `Infrastructure` holds only an `AssemblyReference`: no DbContext, no repository implementation (`IUserProfileRepository` has none), no migration, no Carter endpoints. The compose `user-api` container therefore serves nothing; it probably fails at startup, because `UseApi` calls `UseAuthorization`, `UseExceptionHandler` and `MapHub` without the services `AddApi` registers (inferred from the code, not run) | **fixed** (ADR 0004, CI green 2026-11-22) |
| U2 | high | `CreateTenantProfileCommandHandler` builds a `UserTenantProfile` and returns it as a success but **never attaches or saves it** (the aggregate has no `AddTenantProfile`, `_tenantProfiles` is private and never written): silent data loss | **fixed** (ADR 0004, CI green 2026-11-22) |
| U3 | high | Tenant and user ids come from the **request body** (`CreateTenantProfileCommand.TenantId` / `UserId`, `CreateUserProfileCommand.UserId`, `UploadAvatarCommand.UserId`), not from the token, so a caller could act on another user or tenant once endpoints exist | **fixed** (ADR 0004, CI green 2026-11-22) |
| U4 | medium | `UploadAvatarCommandHandler` deleted the old avatar before uploading the new one, so a failed upload left the profile pointing at a missing file | **fixed**: old file is removed after the upload and attach |
| U5 | medium | Avatar validation trusts the client `ContentType` (5 MB cap, jpeg/png/webp list) and does not check the file signature | **fixed** (ADR 0004, CI green 2026-11-22) |
| U6 | medium | No consumer exists for `AccountRegisteredIntegrationEvent` (Auth publishes it): nothing creates a `UserProfile` when an account registers, and `UserProfile` copies `Username` and `Email` from Auth with no update path | **fixed** (ADR 0004, CI green 2026-11-22) |
| U7 | medium | Two aggregate roots overlap: `UserProfile` (global) contains `TenantProfiles`, while `UserTenantProfile` is itself a `TenantAggregateRoot` with a `UserProfile` navigation. The tenant-aware part is not isolated by any filter yet | open: ADR 0001 |
| U8 | low | `GetUserProfileByIdQuery` is `ICacheableQuery` but `CachingBehavior` is not registered (S6), so it is never cached; the invalidation handler is correct | **fixed** (ADR 0004, CI green 2026-11-22) |
| U9 | low | `Username` value object is duplicated between Auth and User (and email uses the Shared one) | open, phase 7 |
| U10 | low | Swagger title said "Auth API" | **fixed** |
| UD1 | medium | `UserProfile` incomplete: no update/remove address, settings changed outside the aggregate, no add tenant profile, no e-mail/username/deactivate | **fixed** (ADR 0004, CI green 2026-11-22) |
| UD2 | medium | E-mail and username copied from Auth with no sync; no deactivation when the account is disabled/deleted | open, decide with ADR |
| UD3 | low | `UpdatePersonalInformation` overwrites all fields, no length/format rules | **fixed** (ADR 0004, CI green 2026-11-22) |
| UD4 | low | `Theme`/`Language` are free strings; settings could be an owned type | **fixed** (ADR 0004, CI green 2026-11-22) |
| UD5 | low | `SetPrimary` public, no address limit or duplicate check, no one-primary guarantee | **fixed** (ADR 0004, CI green 2026-11-22) |
| UD6 | low | `GamerTag` is game-specific naming; `UserTenantProfile` is tenant-scoped while its parent is not | open, entity review |
| UD7 | low | `SoftDelete` raises no event; identifier specification ignores `IsDeleted` and is case-sensitive | **fixed** (ADR 0004, CI green 2026-11-22) |
| UD8 | low | `GetWithSpecificationAsync` duplicates the Shared repository method | **fixed** (ADR 0004, CI green 2026-11-22) |
| UC1 | low | `User.Contracts` is empty (no outgoing events, project has no reference to `Shared.Contracts`). The Auth event **is** consumed by `User.Application` (U6 fixed) | open for outgoing events only |
| UA1 | high (verify) | `AddUserAddress` / `UpdateUserSettings` load with no-tracking specs then call `Update`: new child entities would be saved as UPDATE, failing with a concurrency exception | **fixed** (ADR 0004, CI green 2026-11-22) |
| UA2 | medium | No `AddUserApplication`, no wiring, no tests: layer unproven | **fixed** (ADR 0004, CI green 2026-11-22) |
| UA3 | low | Avatar upload before save can orphan files; old-file delete swallows exceptions silently | **fixed** (ADR 0004, CI green 2026-11-22) |
| UA4 | low | Thin validation (names, phone, language, tenant avatar URL) | **fixed** (ADR 0004, CI green 2026-11-22) |
| UA5 | low | Namespaces do not match folders; tenant feature has no queries | open |
| UA6 | low | Missing use cases: list/update/delete address, delete/deactivate profile; profile query returns phone/e-mail so needs owner/admin restriction | address use cases and query restriction **fixed** (ADR 0004, CI green 2026-11-22); profile delete/deactivate still open |
| UI1 | medium | `User.Infrastructure` references EF Core Tools 10.0.11 while the backend uses EF Core 9.0.9 | **fixed** (ADR 0004, CI green 2026-11-22) |
| UI2 | low | No design-time context factory, so `dotnet ef` could not run | **fixed** (ADR 0004, CI green 2026-11-22) |
| UP1 | medium | Compose service `user-api` and gateway route exist for a service that cannot start | service now starts in tests; **still to verify in the real compose stack** |
| UP2 | low | User Dockerfile restores `Auth.Contracts` projects but its source `COPY` is commented out | **fixed** (ADR 0004, CI green 2026-11-22) |

## Full scan, 2026-11-22 (Shared first, then storage, gateway, infra)
New findings from re-reading the Shared infrastructure, storage, gateway and compose files, beyond S1-S13.

| Id | Severity | Finding | Status |
|---|---|---|---|
| SH1 | medium | `ToPagedResultAsync` / `ApplyPagination` accepted any page size from callers that skip `PagedQuery` (which clamps to 100) and computed `(page-1)*size` in 32 bits (overflow to a negative Skip) | **fixed** (clamp to 100, 64-bit offset), tests in `OmniCore.Shared.Tests` |
| SH2 | high (latent) | `ApplyDynamicFilters` / `ApplyDynamicSorting` put client-supplied field names straight into a Dynamic LINQ string: `PasswordHash.StartsWith("a") or Id` would have read any property one character at a time. No endpoint uses them yet | **fixed**: field must be a plain public property path on the entity, `Logic` only `and`/`or`; tests |
| SH3 | low | `X-Device-ID` accepted any value (any length, control characters), then used by `CurrentUserService` and echoed in responses | **fixed**: 1-64 chars of `[A-Za-z0-9_-]`, else a new id; tests |
| SH4 | low | (S13) Object keys kept a weakly sanitised client file name and an unsanitised folder | **fixed**: last path segment, `[A-Za-z0-9._-]`, max 100 chars; folder segments `[A-Za-z0-9_-]`; tests. Content-type trust is handled per use case (User avatar checks the file signature) |
| SH5 | medium | The bucket policy created on first use makes **every** object in the bucket public (`s3:GetObject` on `bucket/*`); a later private upload would be world-readable | open, owner decision: public prefix only (`avatars/*`) or a second private bucket with presigned URLs (File/Media service in the roadmap backlog) |
| SH6 | low | `JwtKeySet` fetches the JWKS synchronously while holding its lock: during an Auth outage with no cached keys, requests queue behind a 5 s timeout every 30 s | open |
| SH7 | low | Invalid filter or sort input is ignored and the query runs unfiltered (fails open). Fine for list screens; do **not** use it to scope data by tenant or owner | open, documented |
| SH8 | low | `KafkaExtensions` swallows type-load errors with a bare `catch { }` | open |
| IF1 | high | Gateway upstreams used container names (`omnicore-auth-api`); a deployment with replicas has no fixed container name, so the gateway could not reach them | **fixed**: compose service names, round robin through Docker DNS |
| IF2 | low | Gateway sent no basic security headers | **fixed** (`nosniff`, `X-Frame-Options`, `Referrer-Policy`); locations with their own `add_header` do not inherit them |
| IF3 | low | GitHub Actions are pinned by tag (`@v4`), not by commit SHA | open |
| IF4 | info | `init-dbs.sql` creates `omnicore_notification_db` for the Notification service, which now exists (was planned when this row was written) | note |
| IF5 | low | Base images (`dotnet/sdk:9.0`, `aspnet:9.0`) are not pinned by digest | open |
| IF7 | low | `auth-api`/`user-api` declare `kafka` as a required, healthy dependency although the default broker is RabbitMQ, so any run of the APIs also starts Kafka (JVM, slow, memory) | open, owner decision: put `kafka`/`kafka-ui` behind a profile and make the dependency `required: false`, started only when `MESSAGE_BROKER_PROVIDER=Kafka`; `stack.ps1` already lists Kafka explicitly in the `backend` preset so the change is one line there |

## Notification integration failures, 2026-11-23

| Id | Severity | Finding | Status |
|---|---|---|---|
| NT1 | high | The Notification service had no EF migrations. `Database.MigrateAsync()` reported success with zero migrations, so `notification.notification_messages`, the outbox/inbox tables and the history table were never created. Every admin endpoint returned 500 (`42P01: relation "notification.notification_messages" does not exist`) and event consumers timed out. | **fixed**: generated `InitialNotification` migration with the domain table plus MassTransit outbox/inbox tables. Junior reported 8/8 locally; CI result awaited. |
| NT2 | medium | Deduplication checked the database before delivery, but two concurrent consumers of the same `AccountRegisteredIntegrationEvent` could both send. A later `INSERT` failed on the unique index only after the duplicate mail had gone out. CI run #66 also failed when a duplicate event read the claim before `MarkSent`. | **fixed**: `SendNotificationCommandHandler` saves a new deduplicated message before the send, so the unique index claims the key first. A fresh `Pending` row with zero attempts is owned by its claimer and skipped; failed attempts continue after `ClaimLease` (1 minute). Duplicate-mail test passed 6/6 full-suite local runs; 22/22 application tests pass. |


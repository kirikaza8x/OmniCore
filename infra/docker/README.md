# infra/docker

Compose files for OmniCore. Settings come from `.env` (copy `.env.example`, replace every `CHANGE_ME`).

## Files
| File | What it holds |
|---|---|
| `docker-compose.yml` | master: includes the parts below |
| `docker-compose.database.yml` | PostgreSQL; `scripts/init-dbs.sql` creates one database per service |
| `docker-compose.infra.yml` | RabbitMQ, Redis, MinIO, Kafka, Kafka UI |
| `docker-compose.services.yml` | `auth-api`, `user-api`. Shared settings are defined once (`x-service-env`, `x-service-base`); a service lists only its differences |
| `docker-compose.gateway.yml` | nginx gateway (`nginx/nginx.conf`) and Swagger UI (profile `dev`/`swagger`) |
| `docker-compose.web.yml` | the Next.js web client `web` (profile `web`; source in `frontend/web`; Angular gets its own file with plan 0009 step 5) |
| `docker-compose.aws.yml` | optional AWS emulator (profile `aws` = the official AWS Emulator, built locally; `aws-localstack` = LocalStack) |
| `docker-compose.azure.yml` | optional Azure Storage emulator (profile `azure` = Azurite: Blob 10000, Queue 10001, Table 10002) |
| `seed/` | dev-only SQL seed data for the Auth and User databases, see [seed/README.md](seed/README.md) (untested) |
| `docker-compose.prod.yml` | override: Production, Swagger off, requires `ALLOWED_HOSTS` and `CORS_ALLOWED_ORIGIN`, data-store ports closed |
| `docker-compose.cloud-sim.yml` | override: simulated cloud, see [CLOUD-SIM.md](CLOUD-SIM.md) |

## Commands
**Prefer a menu over typing:** `pwsh infra/docker/scripts/stack.ps1` (PowerShell 7+) asks what to start (infra only, backend, full, or your own pick, plus extras such as observability or one cloud emulator), and also does status, logs, stop, restart, down, ports and wipe. It prints the exact `docker compose` command each time; `-DryRun` only prints it. Non-interactive: `stack.ps1 -Action up -Preset backend -With azure`.

```bash
cp .env.example .env
docker compose up -d --build                                   # local development: starts EVERY default service (incl. kafka, kafka-ui); stack.ps1 lets you choose
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build   # server
./scripts/cloud-sim.sh up --build                              # simulated cloud (prod + cloud-sim)
docker compose --profile web up -d --build web                 # web client on :3000 and, through the gateway, at http://localhost:8080/ (without it `/` redirects to Swagger)
./scripts/emulator.sh up azure                                 # ONE cloud emulator on demand: azure (Azurite :10000-10002) ...
./scripts/emulator.sh up aws                                   # ... or aws (official AWS Emulator, https :9297); starting one stops the other cloud's
./scripts/emulator.sh down                                     # stop all emulators
docker compose config --quiet                                  # check that everything renders
```

**Cloud emulators are off unless you ask.** `docker compose up`, the prod override and `cloud-sim.sh` never start one (CI checks this); each lives under its own profile (`azure`, `aws`, `aws-localstack`). Do not put them in `COMPOSE_PROFILES`. Use `scripts/emulator.sh` to run one cloud at a time.

## Adding a service
1. Copy the `user-api` block in `docker-compose.services.yml`; change build path, container name, port, database name and Redis instance name.
2. Add its database to `scripts/init-dbs.sql` (and `*_DB_NAME` to `.env.example`).
3. Add a route (and a spec route) in `nginx/nginx.conf`, and its spec to `SWAGGER_URLS`.
4. If the prod or cloud-sim override should treat it specially, add it there too.

CI (`infra-config` job) renders dev, prod and cloud-sim, checks that every pinned image tag exists, runs `nginx -t` and starts the data stores.

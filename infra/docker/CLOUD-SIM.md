# Cloud simulation

A way to run OmniCore on your own machine **the way a small cloud deployment would run it**, to practise what the dev stack hides: one public entry point, private networks, several replicas, resource limits, and things failing. Nothing here is a cloud emulator (it does not imitate AWS APIs); it is the prod override plus a second override and a helper script. Status: renders in CI, **never started** (no Docker daemon in the agent sandbox), so expect a first-run fix or two.

## Run it
```bash
cd infra/docker
cp .env.example .env        # set ALLOWED_HOSTS=localhost and CORS_ALLOWED_ORIGIN=http://localhost:3000, replace CHANGE_ME values
./scripts/cloud-sim.sh up --build
./scripts/cloud-sim.sh smoke      # register -> login -> profile created from the broker event, all through the gateway
./scripts/cloud-sim.sh status
```
Layering: `docker-compose.yml` (dev base) + `docker-compose.prod.yml` (Production settings, data-store ports closed) + `docker-compose.cloud-sim.yml`.

## What it changes
| Cloud idea | In the simulation |
|---|---|
| Load balancer / public edge | Only the gateway (`GATEWAY_PORT`, default 8080) is published for the APIs |
| Private subnet | `backend` network is `internal: true`: no published ports, no route to the internet |
| Horizontal scaling | `SIM_API_REPLICAS` (default 2) replicas of `auth-api` and `user-api`; nginx resolves names per request (`resolver 127.0.0.11`), so requests spread |
| Instance size | CPU and memory limits per container |
| Hardening | `no-new-privileges`, all capabilities dropped for the APIs, log rotation |
| Object storage endpoint | MinIO stays on both networks and published (clients download directly) |

## Failure drills (the useful part)
| Drill | Command | What you should see |
|---|---|---|
| Lose an API instance | `cloud-sim.sh kill auth-api` | requests keep working through the other replica; the container comes back (`restart: always`) |
| Scale up under load | `cloud-sim.sh scale user-api 4` | more containers behind the same gateway |
| Database outage | `cloud-sim.sh outage postgres 30` | 5xx while down, recovery after; EF retry (`Database__MaxRetryCount`) and `/health` behaviour (A18: health does not probe the database today, so it still says healthy: a real finding to fix) |
| Broker outage | `cloud-sim.sh outage rabbitmq 30` | register still works (outbox); the profile appears after the broker returns: proves the outbox and consumer retry |
| Cache outage | `cloud-sim.sh outage redis 30` | see which paths depend on Redis |

## Known limits
- Replicas all run migrations at startup (A18); with two replicas the first one wins and the other waits or retries. Fix is in the roadmap.
- Published MinIO ports and the 5001/5002 ports (dev only) are the "holes" to close in a real deployment; here 5001/5002 are already closed.
- No TLS, no real DNS, no autoscaling, one host. For TLS practice put Caddy or Traefik in front of the gateway (see the [roadmap backlog](../../docs/planning/roadmap.md#backlog-services-and-platform-ideas)).
- `read_only` root filesystems are not enabled: the .NET images were not checked for write needs.

## Cloud emulators (optional, one cloud at a time)
Nothing below starts with the stack or with `cloud-sim.sh`. Pick the cloud you are learning:
```bash
./scripts/emulator.sh up azure    # Azurite; stops any AWS emulator
./scripts/emulator.sh up aws      # official AWS Emulator; stops Azurite (aws-localstack for LocalStack)
./scripts/emulator.sh status
./scripts/emulator.sh down        # stop all emulators (volumes kept)
```
The plain `docker compose --profile ... up -d <service>` commands in the sections below do the same without the one-at-a-time guard.

**Azure Service Bus emulator** (`azure-servicebus`, official Microsoft image + SQL Edge, about 2 GB RAM): set `AZURE_SERVICEBUS_ACCEPT_EULA=Y` (you accept Microsoft's license terms) and a strong `AZURE_SERVICEBUS_SQL_PASSWORD` in `.env`, then `./scripts/emulator.sh up azure-servicebus`. AMQP is on host port **5673** (RabbitMQ owns 5672); queues and topics are defined in `azure/servicebus-config.json`, and changes need a container restart. Connection string: `Endpoint=sb://localhost:5673;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;`. Limits (one namespace, no Entra ID, 1 h TTL, data lost on restart) are listed in [Microsoft's overview](https://learn.microsoft.com/en-us/azure/service-bus-messaging/overview-emulator). Images are unpinned (`latest`) and never started here.

**Azure Cosmos DB emulator** (`azure-cosmos`, Microsoft's Linux vNext image, tag `vnext-latest`): `./scripts/emulator.sh up azure-cosmos`; gateway `https://localhost:8081` (HTTPS because the .NET and Java SDKs need it; trust the self-signed certificate), Data Explorer `http://localhost:1234`, health `http://localhost:8080/ready`. NoSQL API only; auth is not enforced and request units are not implemented ([Microsoft's limits](https://learn.microsoft.com/en-us/azure/cosmos-db/emulator-linux)). Data persists in a volume. Never started here.

## AWS emulator (optional)
`docker-compose.aws.yml` has two AWS emulators under compose profiles; one at a time:

- **`aws` = the official AWS Emulator**, released by AWS on 2026-11-11 ([announcement](https://aws.amazon.com/about-aws/whats-new/2026/11/aws-emulator-now-available/)). Source under CC0, no account, no service fee. AWS publishes **no prebuilt image**, so `aws/Dockerfile` builds it from the AWS RPM (needs internet at build time; image about 1.6 GB, 2 GB RAM cap; the LTS `latest` channel, so the version is not pinned). It serves **HTTPS on port 9297** (`AWS_EMULATOR_PORT`, bound to 127.0.0.1) with its own CA and credentials, written to `infra/docker/aws/share/` (git-ignored). State is in memory only; operations it does not support return 501; IAM and resource-based policies are not evaluated; it is validated against us-west-2 / us-east-1 behaviour. Which services and operations work is in AWS's [fidelity report](https://docs.aws.amazon.com/emulator/latest/userguide/fidelity.html), not here.
- **`aws-localstack` = LocalStack 4.12**, plain HTTP on 4566, needs `LOCALSTACK_AUTH_TOKEN` (the last tag that does not require an account).

```bash
./scripts/emulator.sh up aws           # builds on the first run, then starts on https://127.0.0.1:9297
# point the CLI/SDK at it and trust its CA (file name under aws/share: see the user guide, "To point your SDK at a local emulator")
export AWS_ENDPOINT_URL=https://127.0.0.1:9297 AWS_CA_BUNDLE=<path to the emulator CA under aws/share>
aws s3 mb s3://demo                     # credentials: the ones the emulator wrote under aws/share
./scripts/emulator.sh up aws-localstack # alternative, http://localhost:4566, AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
```
Written from AWS's documentation and one independent write-up (which reported S3, SQS, DynamoDB and Lambda working); **never built or started here** (no Docker daemon), so expect a first-run fix. Floci (the previous `aws` profile, MIT, about 367 MB) was dropped in favour of the official emulator; it is in git history if a lighter one is needed.

Ideas that use it: point `Storage__Endpoint` at LocalStack instead of MinIO (same S3 API; the official emulator is HTTPS with its own CA, so the services would have to trust it); switch MassTransit to the Amazon SQS/SNS transport as an experiment (not built); keep the JWT private key in Secrets Manager instead of an env var. Nothing in the code depends on it. In the cloud simulation the emulator sits on the private network only. Why Floci first: LocalStack's current image requires an account since 2026-03-23 ([LocalStack announcement](https://blog.localstack.cloud/localstack-single-image-next-steps/)); `localstack/localstack:4.12` is the last tag without it and is the fallback profile. Both image tags were chosen from documentation and are checked for existence by CI.

## Azure emulator (optional)
`docker-compose.azure.yml` adds Azurite, the Azure Storage emulator (Blob :10000, Queue :10001, Table :10002), under the `azure` profile, so you can practise the Azure CLI/SDK without an account:
```bash
docker compose --profile azure up -d azure-emulator
az storage container create --name demo --connection-string "UseDevelopmentStorage=true"
```
It is **not** a MinIO replacement: the services' `Storage__*` settings speak S3, which the AWS emulator covers; Azurite speaks the Azure Blob API. It has no Service Bus, Key Vault, Entra ID or Cosmos DB (Microsoft ships separate, heavier emulators for Service Bus and Cosmos DB; not added). Never started here (no Docker daemon); the image tag is checked by CI.

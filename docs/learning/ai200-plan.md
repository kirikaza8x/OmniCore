# AI-200 plan: theory and practice

Exam: **AI-200 Developing AI Cloud Solutions on Azure** (credential: Azure AI Cloud Developer Associate; replaces AZ-204).
Official sources, checked 2026-12-04: [study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ai-200) (last updated 2026-10-30) and the [certification page](https://learn.microsoft.com/en-us/credentials/certifications/azure-ai-cloud-developer-associate/).
Progress lives in [HANDOFF.md](HANDOFF.md) (one file you can paste into any Claude session or other model). Questions to
self-test: [ai200-selfcheck.md](ai200-selfcheck.md). Overview and lab log: [azure-path.md](azure-path.md), [labs/](labs/README.md).

> **Deferred and optional (owner, 2026-12-11: practical experience comes first):** AI-200 now comes after an AWS certification, no fixed date; the owner wants real hands-on first. Week numbers below count from the start week, not from 2026-12-07. Re-check the study guide date before starting.

## What changed versus the first plan (read this)
The first version of the learning path was written from third-party summaries. The official guide differs:
- **Not in the outline:** Azure OpenAI / AI Foundry, Entra ID sign-in, managed identity as a named skill, Bicep. They are
  now optional (O1-O3 below). Managed identity still matters in practice (`DefaultAzureCredential`), but it is not a measured bullet.
- **In the outline and missing before:** Azure Database for PostgreSQL with pgvector (six skills, the biggest block), Azure
  Managed Redis with vector search, Event Grid, App Configuration, App Service containers, AKS by manifest files, KEDA,
  OpenTelemetry and KQL.
- **Language:** the audience profile says **Python programming**. It does not mention C#. Your strength is C#, so Python is a
  deliberate skill to build: do the labs in Python (OmniCore itself stays C#). Whether exam code questions can use C# is not
  stated: check the exam's own page and sandbox before relying on it.
- Weights below come from the official guide; the earlier third-party numbers were slightly off.

## Domains, weights and time budget
Budget below is my estimate in hours (theory + lab, for someone with no cloud background). Total about 130 h.
| Domain | Weight | Skills | Hours |
|---|---|---|---|
| Develop containerized solutions on Azure | 20-25% | 7 | 30 |
| Develop AI solutions by using Azure data management services | 25-30% | 12 | 48 |
| Connect to and consume Azure services | 20-25% | 4 | 27 |
| Secure, monitor, and troubleshoot Azure solutions | 20-25% | 4 | 25 |

Data (D) is the heaviest and has the most hands-on skills; Postgres + pgvector alone is six skills, so it gets the most time.

## Mastery levels (used in HANDOFF.md)
0 not started. 1 read or watched. 2 can explain it and has done the lab. **3 passed the oral quiz (4 of 5 without notes) and can redo the lab from scratch.** Book the exam only when every skill is at least 2 and each domain average is at least 2.5.

## Where each skill is practised
Rule: emulator or local first, real Azure for what only exists there, and every difference goes into the
[gap log](labs/README.md#gap-log-emulator-vs-real-azure). Start emulators on demand, one cloud at a time:
`pwsh infra/docker/scripts/stack.ps1` (menu) or `infra/docker/scripts/emulator.sh up azure-servicebus|azure-cosmos|azure`.
Postgres + pgvector, Redis Stack, kind and Functions Core Tools are not in OmniCore's compose yet: they are plain local
containers or tools you add in the lab (a lab compose file is part of the lab).


## Develop containerized solutions on Azure (20-25%)

### C1 ACR images  (4 h)

**Official skill:** Build, store, version, and manage container images by using Azure Container Registry

**Where to practise:** real (a local `registry:2` container rehearses tag and push)

**Know:**
- SKUs Basic, Standard, Premium; geo-replication and private link need Premium
- Image name `<registry>.azurecr.io/<repo>:<tag>`; tags are mutable, digests (`@sha256:...`) are immutable
- Push flow: `az acr login`, `docker tag`, `docker push`; `az acr import`; delete and retention of old images
- Prefer Entra identity with AcrPull/AcrPush roles over the admin user

**Do:** Push an OmniCore service image with docker and with `az acr build`; list tags and digests; deploy by digest.

**Exam traps:** tag vs digest; Basic vs Premium features; admin user vs RBAC roles.

### C2 ACR Tasks  (3 h)

**Official skill:** Build and run images by using Azure Container Registry Tasks

**Where to practise:** real

**Know:**
- Quick task: `az acr build` builds in the cloud (no local Docker daemon) and pushes the result
- Triggered tasks: source commit, base image update, schedule; multi-step tasks use an `acr-task.yaml`
- `az acr run` runs a command or container inside ACR; a task can use a managed identity

**Do:** `az acr build` an OmniCore service; create a task that rebuilds on a base image update; run `az acr run`.

**Exam traps:** `az acr build` vs `docker build` + push; why base-image-update triggers exist.

### C3 App Service containers  (3 h)

**Official skill:** Deploy containers to Azure App Service, including configuring App Service to supply environment variables and secrets

**Where to practise:** real

**Know:**
- Web App for Containers (Linux plan) pulls from ACR or Docker Hub
- App settings become environment variables; `WEBSITES_PORT` says which container port to route to
- Key Vault reference in an app setting: `@Microsoft.KeyVault(SecretUri=...)`; needs the app's managed identity and access to the vault
- Slot settings stay with a deployment slot when slots are swapped

**Do:** Deploy a service image to App Service, set app settings, replace a plain secret with a Key Vault reference.

**Exam traps:** port mapping; app setting vs slot setting; Key Vault reference needs identity plus permission.

### C4 Container Apps + revisions  (5 h)

**Official skill:** Deploy applications to Azure Container Apps, including environment configuration and revision management

**Where to practise:** real

**Know:**
- A Container Apps environment is the shared boundary (network, logging); apps live inside it
- A revision is an immutable snapshot; changes to revision-scope settings (image, env vars, scale rules) create a new one; application-scope settings (ingress, secrets) do not
- Single-revision mode (default) vs multiple-revision mode (traffic splitting, labels, blue/green)
- Ingress external/internal and target port; secrets referenced by `secretRef`; `az containerapp create|update|revision list|ingress traffic set`

**Do:** Deploy two revisions of an API, split 80/20 traffic, roll back.

**Exam traps:** revision-scope vs application-scope changes; single vs multiple revision mode; environment vs app.

### C5 KEDA scaling  (4 h)

**Official skill:** Implement event-driven scaling by using Kubernetes Event-driven Autoscaling (KEDA) in Container Apps

**Where to practise:** real (KEDA itself also runs on a local kind cluster)

**Know:**
- Scale rules: HTTP, TCP, or custom (any KEDA scaler: Service Bus, storage queue, Kafka, cron, ...)
- min replicas 0 allows scale to zero; max replicas bounds the scale-out
- Queue scalers scale on a threshold such as messages per replica; the scaler needs credentials (secret or managed identity)

**Do:** Scale a worker on Service Bus queue depth from 0 to N and back; watch the replica count.

**Exam traps:** HTTP vs custom rules; scale to zero; scaler authentication.

### C6 AKS manifests  (6 h)

**Official skill:** Deploy and manage applications to Azure Kubernetes Service (AKS) by using manifest files

**Where to practise:** local first (kind), then real

**Know:**
- Deployment (replicas, selector, template, probes, requests/limits), Service (ClusterIP/LoadBalancer), Ingress, ConfigMap, Secret
- `kubectl apply -f`, `rollout status`, `rollout undo`, `scale`; `az aks get-credentials`
- AKS pulls from ACR when the registry is attached (`az aks update --attach-acr`, kubelet identity gets AcrPull)
- Selectors must match pod labels or the Service has no endpoints

**Do:** Write Deployment + Service + ConfigMap for an OmniCore API; apply on kind, then AKS; rolling update and undo.

**Exam traps:** label/selector mismatch; Service type; ACR pull permission; resource requests vs Pending pods.

### C7 Troubleshoot AKS/ACA  (5 h)

**Official skill:** Monitor and troubleshoot solutions on AKS and Container Apps by inspecting logs, events, and end-to-end connectivity

**Where to practise:** real (kubectl habits on kind)

**Know:**
- AKS: `kubectl get pods`, `describe pod` (events), `logs` (`-p` for the previous container), `get events`, `port-forward`
- ImagePullBackOff = cannot pull (tag, registry auth); CrashLoopBackOff = app keeps crashing (read logs); Pending = no node fits (resources, selectors)
- Container Apps: `az containerapp logs show`; console vs system logs in Log Analytics (`ContainerAppConsoleLogs_CL`, `ContainerAppSystemLogs_CL`)
- Connectivity: service DNS name, ingress target port, internal vs external ingress

**Do:** Break a deployment on purpose (bad tag, wrong port, missing secret) and fix it using only logs and events.

**Exam traps:** reading the wrong log stream; confusing pod status meanings.


## Develop AI solutions by using Azure data management services (25-30%)

### D1 Cosmos SDK + queries  (4 h)

**Official skill:** Connect to Azure Cosmos DB for NoSQL by using the SDK and run queries

**Where to practise:** emulator (vNext), then real

**Know:**
- Account > database > container > items; each item has `id` and a partition key value
- Python SDK `azure-cosmos`: client with endpoint and key (or Entra credential), `read_item`, `query_items`, `upsert_item`
- Parameterized SQL-like queries: `SELECT * FROM c WHERE c.type = @t`; single-partition vs cross-partition queries
- Throughput modes: provisioned, autoscale, serverless

**Do:** CRUD and parameterized queries from Python against the emulator; compare a point read to a query.

**Exam traps:** point read vs query cost; cross-partition fan-out; hard-coded keys.

### D2 Cosmos RUs, indexing, consistency  (6 h)

**Official skill:** Optimize query performance and Request Units (RUs) consumption by using indexing policies and consistency levels

**Where to practise:** real (the emulator has no RUs)

**Know:**
- Every operation has an RU charge (response header `x-ms-request-charge`)
- Default indexing policy indexes all paths; excluding paths lowers write cost; composite indexes are required for multi-property ORDER BY
- Consistency levels from strongest: Strong, Bounded staleness, Session (default), Consistent prefix, Eventual; weaker = cheaper reads and lower latency
- Partition key choice drives cross-partition cost

**Do:** Run the same query before and after a composite index and a path exclusion; read the RU charge; compare consistency levels.

**Exam traps:** default consistency is Session; ORDER BY on two properties without a composite index fails; excluded paths cannot be filtered efficiently.

### D3 Cosmos vectors  (5 h)

**Official skill:** Store and retrieve embeddings and execute vector similarity search for semantic retrieval

**Where to practise:** emulator (check its docs), then real

**Know:**
- Container vector embedding policy: path, data type (float32), dimensions, distance function (cosine, dotproduct, euclidean)
- Vector index types: flat, quantizedFlat, diskANN; the vector path is excluded from the regular index
- Query: `SELECT TOP 5 c.id, VectorDistance(c.embedding, @q) AS score FROM c ORDER BY VectorDistance(c.embedding, @q)`
- The vector policy is set when the container is created

**Do:** Create a container with a vector policy, insert embeddings (any embedding source or random test vectors), run top-k queries.

**Exam traps:** forgetting to exclude the vector path; dimension mismatch; policy not editable later.

### D4 Change feed processor  (4 h)

**Official skill:** Implement a change feed processor to detect and handle new or updated items

**Where to practise:** emulator or real

**Know:**
- The change feed lists inserts and updates in order per partition key (latest-version mode does not show deletes)
- A processor needs a monitored container, a lease container, a handler and an instance name; leases spread work across instances
- Delivery is at least once, so handlers must be idempotent
- The Functions Cosmos DB trigger runs the processor for you. The processor library is .NET/Java; Python uses the Functions trigger or the pull model (`query_items_change_feed`): check what the exam expects

**Do:** React to new items with a handler that writes a derived document; stop and restart to see it resume from the lease.

**Exam traps:** no lease container; assuming exactly-once; expecting deletes.

### D5 Postgres connect/query  (3 h)

**Official skill:** Connect and query Azure Database for PostgreSQL by using SDKs

**Where to practise:** local Postgres, then real Flexible Server

**Know:**
- Flexible Server; TLS required by default (`sslmode=require`); firewall rules or private access
- Python driver `psycopg` (or asyncpg); password auth or Microsoft Entra token used as the password
- Always use parameterized queries

**Do:** Connect from Python locally and to a Flexible Server; run parameterized queries; try Entra token login.

**Exam traps:** TLS/firewall errors; building SQL by string concatenation.

### D6 Postgres schema + indexes  (4 h)

**Official skill:** Model schemas and implement indexing strategies, including designing tables and choosing appropriate data types

**Where to practise:** local

**Know:**
- Types: uuid, timestamptz, numeric, text, jsonb; primary and foreign keys
- B-tree default; GIN for jsonb and full text; partial, composite and covering (`INCLUDE`) indexes
- `EXPLAIN (ANALYZE, BUFFERS)` shows whether an index is used

**Do:** Model documents + chunks + metadata; add indexes; prove each with EXPLAIN.

**Exam traps:** jsonb vs normal columns; wrong index type; indexing low-selectivity columns.

### D7 pgvector indexes  (5 h)

**Official skill:** Implement indexing strategies, including optimizing query latency and reducing pgvector compute overhead

**Where to practise:** local (pgvector image), then real

**Know:**
- `CREATE EXTENSION vector;` column `vector(n)`; on Azure the extension must be allow-listed in the `azure.extensions` parameter
- Operators: `<->` L2, `<=>` cosine distance, `<#>` negative inner product; the index operator class must match (`vector_cosine_ops`, `vector_l2_ops`, `vector_ip_ops`)
- HNSW (`m`, `ef_construction`, query-time `hnsw.ef_search`): better speed/recall, slower and larger build. IVFFlat (`lists`, `probes`): faster build, create it after loading data
- Cheaper vectors: fewer dimensions, `halfvec`, partial indexes (limits for indexed dimensions apply: check the docs)

**Do:** Load 10-50k embeddings; compare no index vs HNSW vs IVFFlat on latency and recall; tune `ef_search` / `probes`.

**Exam traps:** operator class not matching the query operator (index unused); IVFFlat built on an empty table.

### D8 Postgres sizing for vectors  (3 h)

**Official skill:** Configure compute, memory, and storage resources to support vector workloads

**Where to practise:** real (concepts local)

**Know:**
- Index builds are memory hungry: `maintenance_work_mem`; HNSW is fast when the index fits in memory (`shared_buffers`, vCores/RAM tier)
- Embeddings are about 4 bytes x dimensions per row, plus index size; storage size also drives IOPS on Flexible Server
- Compute tiers: Burstable, General Purpose, Memory Optimized; scale up when the index no longer fits RAM

**Do:** Estimate size for 1M x 1536-dim vectors; change server parameters and watch build time on real Azure.

**Exam traps:** underestimating index size; tuning queries when the real issue is memory.

### D9 pgvector search + RAG  (5 h)

**Official skill:** Run vector similarity search, including storing embeddings, semantic retrieval, and implementing retrieval-augmented generation (RAG) patterns by using metadata filter

**Where to practise:** local, then real

**Know:**
- RAG flow: chunk text > embed > store (text, metadata, embedding) > embed the question > `ORDER BY embedding <=> $1 LIMIT k` with a `WHERE` metadata filter > put the chunks in the model prompt
- Cosine similarity = 1 - cosine distance
- Filter plus approximate index can return fewer than k rows: raise `ef_search`, use iterative scans, partial indexes or partitioning

**Do:** Build a small RAG retrieval over OmniCore docs with a tenant/metadata filter (model call optional: retrieval is what is tested).

**Exam traps:** metadata filter applied after an approximate scan; mixing distance and similarity.

### D10 Postgres connection pooling  (3 h)

**Official skill:** Implement connection optimization to improve throughput and minimize latency

**Where to practise:** local, then real

**Know:**
- Each Postgres connection is a process: many short-lived connections hurt
- Pool in the app (`psycopg_pool`, SQLAlchemy) or use the built-in PgBouncer on Flexible Server (port 6432, enabled by a server parameter)
- Transaction pooling breaks session state and some prepared-statement patterns

**Do:** Load-test with and without a pool; enable PgBouncer on a real server and compare.

**Exam traps:** pooling mode vs session features; oversized pools exhausting `max_connections`.

### D11 Redis caching  (3 h)

**Official skill:** Implement Azure Managed Redis data operations, including caching, expiration, and invalidation

**Where to practise:** local Redis, then real

**Know:**
- Cache-aside: read cache, on a miss read the database and fill the cache
- `SET key value EX 60`, `EXPIRE`, `TTL`, `DEL`; invalidate on write or let TTL expire
- Eviction policies (for example allkeys-lru, volatile-lru, noeviction) decide what happens when memory is full
- Client over TLS with `redis-py`; Entra authentication is supported (port on Azure Managed Redis is 10000: verify)

**Do:** Cache a profile lookup with TTL and explicit invalidation on update; observe hit rate.

**Exam traps:** stale data after a write; no TTL; wrong eviction policy.

### D12 Redis vectors  (3 h)

**Official skill:** Implement vector indexing to enable similarity search

**Where to practise:** local (Redis Stack), then real

**Know:**
- Search module: `FT.CREATE idx ON HASH PREFIX 1 doc: SCHEMA embedding VECTOR HNSW 6 TYPE FLOAT32 DIM 1536 DISTANCE_METRIC COSINE`
- FLAT (exact) vs HNSW (approximate)
- KNN query: `FT.SEARCH idx "*=>[KNN 5 @embedding $vec AS score]" PARAMS 2 vec <bytes> DIALECT 2`
- On Azure Managed Redis the search module is chosen when the cache is created

**Do:** Index vectors in Redis Stack, run KNN with a metadata filter, compare with pgvector.

**Exam traps:** wrong DIM or metric; vector bytes encoding; module not enabled at creation.


## Connect to and consume Azure services (20-25%)

### S1 Service Bus  (9 h)

**Official skill:** Queue and process back-end operations by using Azure Service Bus, including dead-letter queue handling, messages, topics, and subscriptions

**Where to practise:** emulator, then real

**Know:**
- Queues (one consumer group) vs topics with subscriptions (each subscription gets a copy); topics need Standard or Premium
- Receive modes: peek-lock (complete / abandon / dead-letter / defer) vs receive-and-delete
- Dead-letter queue (`<entity>/$deadletterqueue`): MaxDeliveryCount exceeded, TTL expired, or explicit dead-lettering; read it with a receiver on the DLQ path
- Duplicate detection, sessions (ordered processing), lock duration and renewal, scheduled messages
- Python `azure-servicebus`: `ServiceBusClient`, `get_queue_sender`, `get_queue_receiver`

**Do:** Send/receive on a queue, force messages into the DLQ and read them, use a topic with two subscriptions and a filter.

**Exam traps:** peek-lock without completing = redelivery; DLQ is per entity; topics unavailable on Basic.

### S2 Event Grid  (7 h)

**Official skill:** Implement event-driven workflows by using Azure Event Grid, including filters, custom events, and retries

**Where to practise:** real (no emulator)

**Know:**
- Events (something happened, push, fan-out) vs messages (a command to process, pull): choose Event Grid vs Service Bus accordingly
- System topics (from Azure services), custom topics (your events), domains; event subscriptions pick a handler (webhook, Function, Service Bus, Event Hubs, storage queue)
- Filters: event types, subject begins/ends with, advanced filters on data fields
- Retry with exponential backoff for a limited time, then drop or dead-letter to a blob container; schemas: Event Grid schema or CloudEvents 1.0; webhook endpoints answer the validation handshake

**Do:** Publish custom events with the Python SDK, subscribe a Function with a subject filter, break the endpoint and see retries and dead-letters.

**Exam traps:** Event Grid vs Service Bus; no dead-letter destination configured; filter on the wrong field.

### S3 Functions triggers/bindings  (6 h)

**Official skill:** Build serverless APIs, including implementing triggers and bindings

**Where to practise:** local (Core Tools + Azurite), then real

**Know:**
- One trigger per function (HTTP, Timer, Queue, Service Bus, Blob, Event Grid, Cosmos DB ...); input and output bindings remove client boilerplate
- Python v2 programming model uses decorators (`@app.route`, `@app.service_bus_queue_trigger`, ...)
- HTTP auth levels: anonymous, function, admin

**Do:** HTTP API function plus a Service Bus-triggered function with a Cosmos or blob output binding, run locally.

**Exam traps:** trigger vs binding; connection setting names vs values; auth level.

### S4 Functions config/deploy  (5 h)

**Official skill:** Configure and deploy function apps

**Where to practise:** real

**Know:**
- Hosting plans: Consumption, Flex Consumption, Premium, Dedicated: scaling, cold start, VNet differences
- `local.settings.json` is local only; app settings carry config in Azure; `AzureWebJobsStorage` needs a storage account
- Deploy with `func azure functionapp publish`, zip deploy or CI/CD; `host.json` for runtime settings
- Key Vault references and managed identity for connections

**Do:** Create a function app, deploy, set app settings, wire an identity-based connection.

**Exam traps:** settings not uploaded; plan choice vs cold start; missing storage account.


## Secure, monitor, and troubleshoot Azure solutions (20-25%)

### K1 Key Vault  (7 h)

**Official skill:** Secure secrets by using Azure Key Vault, including rotation and retrieval

**Where to practise:** real (no official emulator)

**Know:**
- Secrets, keys, certificates; versions; soft delete and purge protection
- Access model: Azure RBAC (recommended; roles such as Key Vault Secrets User / Officer) vs legacy access policies
- Retrieve with `SecretClient` and `DefaultAzureCredential`; apps use a managed identity
- Rotation: set expiry, react to the Event Grid `SecretNearExpiry` event with a function that writes a new version; consumers read the latest version
- Key Vault references in App Service / Functions / Container Apps

**Do:** Store a secret, read it from Python with an identity, rotate on the near-expiry event, use a Key Vault reference.

**Exam traps:** RBAC vs access policy; pinning a secret version; no soft delete awareness.

### K2 App Configuration  (5 h)

**Official skill:** Store and retrieve app configuration information by using Azure App Configuration

**Where to practise:** real

**Know:**
- Key-values with labels (for example per environment), feature flags, snapshots
- Key Vault references keep secrets in the vault while config lives in App Configuration
- Python provider `azure-appconfiguration-provider`; dynamic refresh with a sentinel key
- Access with RBAC (Data Reader/Owner) or connection string

**Do:** Move OmniCore-style settings into App Configuration with labels and one Key Vault reference; refresh without restart.

**Exam traps:** labels vs keys; secrets stored as plain values; refresh needs a sentinel/trigger.

### K3 OpenTelemetry  (6 h)

**Official skill:** Trace distributed systems by using OpenTelemetry SDKs

**Where to practise:** local (Seq/Grafana via OTLP), then real (Application Insights)

**Know:**
- Traces are spans with a trace id; W3C `traceparent` header propagates context between services
- Azure Monitor OpenTelemetry distro for Python: `pip install azure-monitor-opentelemetry`, `configure_azure_monitor(connection_string=...)`
- Auto-instrumentation libraries (requests, FastAPI, ...) plus manual spans with a tracer
- In Application Insights traces appear as requests and dependencies correlated by operation id

**Do:** Instrument two Python services, call one from the other, see one end-to-end trace locally and in Application Insights.

**Exam traps:** missing context propagation; manual vs auto instrumentation; sampling hiding spans.

### K4 KQL  (7 h)

**Official skill:** Write KQL queries to analyze logs and metrics

**Where to practise:** real (a Log Analytics workspace)

**Know:**
- Pipeline of operators: `where`, `project`, `extend`, `summarize count() by bin(TimeGenerated, 5m)`, `order by`, `top`, `take`, `join`, `render timechart`, `ago(1h)`
- Workspace-based Application Insights tables: `AppRequests`, `AppDependencies`, `AppTraces`, `AppExceptions`
- Container Apps logs: `ContainerAppConsoleLogs_CL`, `ContainerAppSystemLogs_CL`

**Do:** Write 10 queries: error rate per 5 minutes, slowest dependencies, exceptions by type, logs for one operation id, a chart.

**Exam traps:** `where` before `summarize`; time filters; table name differences between classic and workspace-based.


## Schedule (a sequence, not deadlines; study time is irregular, see HANDOFF Pacing)
Week 1 starts Monday 2026-12-07. **Do not create the Azure account until week 10**: free-account credit is time-limited
(about 30 days, check current terms), and everything before it runs on Microsoft Learn sandboxes, emulators and local containers.
Vietnamese Tet is around 6 February 2027, so week 9 is a planned light week and the real-Azure sprint starts after it.

| Week | Dates (Mon) | Focus | Labs |
|---|---|---|---|
| 1 | 2026-12-07 | AZ-900 A1-A4; set up Python venv | L01 start |
| 2 | 2026-12-14 | AZ-900 A5-A7 | L01 finish |
| 3 | 2026-12-21 | AZ-900 A8-A11, AZ-900 practice assessment, review | |
| 4 | 2026-12-28 | S1 Service Bus; S3 Functions start | L02, L03 start |
| 5 | 2027-01-04 | S3 + S4 Functions; D1 start | L03 finish |
| 6 | 2027-01-11 | D1, D3, D4 Cosmos | L04 |
| 7 | 2027-01-18 | D5, D6, D7 Postgres and pgvector | L05 |
| 8 | 2027-01-25 | D9, D10 RAG retrieval and pooling; D11, D12 Redis | L05 finish, L06 |
| 9 | 2027-02-01 | C5-C7 on kind; **baseline AI-200 practice assessment**; Tet buffer | L07 |
| 10 | 2027-02-08 | **Create the Azure account** (budget alert first). Containers on Azure | L08, L09 start |
| 11 | 2027-02-15 | Container Apps/KEDA, AKS, Cosmos RUs, Event Grid | L09, L10, L11, L12 |
| 12 | 2027-02-22 | Key Vault, App Configuration, OpenTelemetry, KQL, short replay | L13, L14, L15 |
| 13 | 2027-03-01 | Exam prep: error log, practice assessments, oral quizzes per domain | |
| 14 | 2027-03-08 | Book and take AI-200; week 15 is spare | |

The week-9 baseline tells you which domain is weakest while you can still change the plan. Delete real resources after
every lab and keep a spending alert on.

## Labs
| Lab | What | Where | Skills |
|---|---|---|---|
| L01 | Python and Azure SDK basics: venv, `azure-identity`, Blob + SAS against Azurite | emulator | foundation |
| L02 | Service Bus emulator: queue, dead-letter, topic + subscription filter | emulator | S1 |
| L03 | Functions Core Tools + Azurite: HTTP function and a queue/Service Bus trigger with an output binding | local | S3 S4 |
| L04 | Cosmos vNext emulator: SDK CRUD and queries, partition keys, vector policy and top-k search, change feed handler | emulator | D1 D3 D4 |
| L05 | Postgres + pgvector (local image): schema, HNSW vs IVFFlat, filtered search, mini RAG retrieval, connection pool | local | D5 D6 D7 D9 D10 |
| L06 | Redis Stack: cache-aside with TTL and invalidation, vector index and KNN | local | D11 D12 |
| L07 | kind cluster: Deployment/Service/ConfigMap manifests, rollout/undo, KEDA ScaledObject, deliberate breakage | local | C6 C7 (C5 concept) |
| L08 | Real Azure: ACR push + `az acr build` + ACR Task; App Service container with app settings and Key Vault reference | real | C1 C2 C3 |
| L09 | Real Azure: Container Apps, revisions and traffic split, KEDA Service Bus scale rule, troubleshooting | real | C4 C5 C7 |
| L10 | Real Azure: AKS from manifests with ACR attached, break and fix | real | C6 C7 |
| L11 | Real Azure: Cosmos RUs, composite index, path exclusion, consistency levels | real | D2 |
| L12 | Real Azure: Event Grid custom topic, filters, retries, dead-letter blob | real | S2 |
| L13 | Real Azure: Key Vault (RBAC, rotation event), App Configuration (labels, refresh) | real | K1 K2 |
| L14 | Real Azure: OpenTelemetry to Application Insights, ten KQL queries | real | K3 K4 |
| L15 | Real Azure replay (short, delete after): Postgres Flexible Server + pgvector + PgBouncer, Managed Redis vectors, Functions deploy; fill the gap log | real | D5 D8 D10 D12 S4 |

Optional, not measured by the outline (only if time is left):
- O1: Entra ID sign-in for an API (not in the AI-200 outline; useful for the job and for DefaultAzureCredential understanding)
- O2: Azure OpenAI / AI Foundry embeddings and chat for the RAG lab (not in the AI-200 outline; any embedding source works for the exam topics)
- O3: Bicep deploy/destroy of the lab environment (not in the outline; good for interviews)

Each lab gets a write-up in `docs/learning/labs/NN-title.md` ([template](labs/README.md#lab-template)). Lab code goes under
`labs/azure/<lab-id>-<title>/` at the repo root (one folder per lab, Python, its own `requirements.txt`, no secrets).

## Study resources (official first)
- The study guide above is the contract: if it changes, update this plan and the HANDOFF tracker.
- Microsoft Learn learning paths and the free practice assessment linked from the certification page; Learn sandboxes need no subscription.
- Product documentation for each service named in the skills (the "Know" lists are my summary, **the docs win**).
- Keep an error log in HANDOFF.md: every wrong practice answer becomes a line with the concept and the fix.

## Exam facts to confirm on the official page before booking
Duration and number of questions, passing score (third-party sources said 120 minutes and 700 of 1000), price in your country,
languages and whether code questions use only Python, retake policy, and whether the exam allows open documentation
(Microsoft Learn access is allowed in some role-based exams; confirm for AI-200).

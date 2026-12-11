# Learning path: Azure (AZ-900 exam first, AI-200 later)

Owner: Fuse. Mentor: Claude (acts as the owner's senior, see [Mentor protocol](#mentor-protocol)). Decided 2026-12-02, rebuilt on the
official study guides 2026-12-04. Goal: junior backend developer with credible Azure skills for MNC/FDI roles in 2027, learned
**by doing**: emulators and local containers first, a real Azure account only for what no emulator covers.

## Where everything is
| File | Purpose |
|---|---|
| [HANDOFF.md](HANDOFF.md) | **Progress and status in one pasteable file**: skill levels, labs, practice scores, error log, next step. Source of truth for "where am I". |
| [ai200-plan.md](ai200-plan.md) | The AI-200 plan: 27 official skills with what to know, what to do, exam traps, hour budget, 14-week schedule, labs |
| [ai200-selfcheck.md](ai200-selfcheck.md) | One question per skill (AI-200) and per area (AZ-900), answers at the bottom |
| [az900-plan.md](az900-plan.md) | AZ-900 plan (exam target): 11 areas, OmniCore exercises, cheat sheet |
| [labs/](labs/README.md) | Lab template and the emulator-vs-real gap log |

## Targets
| Step | What | Exam? |
|---|---|---|
| AZ-900 Azure Fundamentals | cloud concepts, core services, security, cost, governance | **Yes** (owner, 2026-12-06): sit it about Feb 2027 after three practice assessments at 85%+ |
| AWS Solutions Architect Associate SAA-C03 (see [aws-plan.md](aws-plan.md)) | second cloud; hands-on on the AWS emulator and a real account | optional, after practical projects (owner, 2026-12-11) |
| AI-200 Developing AI Cloud Solutions on Azure | credential "Azure AI Cloud Developer Associate"; replaces AZ-204 (retired 31 July 2026 according to third-party sources) | **Yes**, deferred and optional, after practical projects, no fixed date (owner, 2026-12-11) |

AI-200 official domains (study guide last updated 2026-10-30): containerized solutions 20-25%; AI solutions with Azure data
management services (Cosmos DB for NoSQL, Azure Database for PostgreSQL with pgvector, Azure Managed Redis) 25-30%; connect to
and consume Azure services (Service Bus, Event Grid, Functions) 20-25%; secure, monitor and troubleshoot (Key Vault, App
Configuration, OpenTelemetry, KQL) 20-25%. The outline names **Python** as the programming proficiency, so labs are in Python.
Confirm duration, pass mark, price and language rules on the [official page](https://learn.microsoft.com/en-us/credentials/certifications/azure-ai-cloud-developer-associate/) before booking.

## Method: emulator first, real Azure for the rest
Do each lab on an emulator or a local container when one exists, then replay the important ones on real Azure and write every
difference into the [gap log](labs/README.md#gap-log-emulator-vs-real-azure). Emulators in this repo start on demand, one cloud
at a time (`infra/docker/scripts/stack.ps1` menu or `emulator.sh`, see [CLOUD-SIM.md](../../infra/docker/CLOUD-SIM.md)):

| Area | Local or emulator | Only real Azure |
|---|---|---|
| Containers | Docker, local registry, kind (Kubernetes) with KEDA | Container Registry and Tasks, App Service, Container Apps, AKS |
| Data | Cosmos DB vNext emulator, Postgres + pgvector image, Redis Stack | RUs and indexing cost on real Cosmos, Flexible Server settings, Azure Managed Redis |
| Connect | Service Bus emulator, Azurite, Functions Core Tools | Event Grid, deployed Functions |
| Secure and monitor | OpenTelemetry to Seq/Grafana (concept) | Key Vault, App Configuration, Application Insights, Log Analytics (KQL) |

Real-Azure budget (check current terms): a free account usually gives a short-lived credit (about 30 days); Azure for Students
may give a longer one if your university e-mail qualifies. **Do not create the account until week 10**, so the credit window
covers the real-Azure sprint. Always set a spending alert first, delete resources after each lab, use the cheapest tier.

OmniCore to Azure mapping (the study spine): Docker images -> Container Registry + Container Apps; Postgres -> Azure Database
for PostgreSQL; MinIO/Azurite -> Blob Storage; RabbitMQ -> Service Bus; Redis -> Azure Managed Redis; JWT keys and secrets -> Key
Vault; settings -> App Configuration; OpenTelemetry -> Application Insights; nginx gateway -> Container Apps ingress.

## Progress
The tracker lives in [HANDOFF.md](HANDOFF.md) (levels per skill, labs, practice assessments, error log, log). Update it at the end
of every study session and when the owner pastes it into another session. Tick a lab only after its proof works and cleanup is done.

## Mentor protocol
For any Claude session in this repo (also written in [CLAUDE.md](../../CLAUDE.md)). **Trigger: the owner says "mentor", "mentor mode" or similar**; then guide with the steps below instead of just finishing the task.
1. The owner treats Claude as their senior. Besides finishing tasks, Claude explains the why, flags gaps, and pushes the owner to understand code Claude wrote (see [walkthrough](../guide/walkthrough.md)).
2. At the start of a session, read [HANDOFF.md](HANDOFF.md) (status and next step); if the owner is working on OmniCore, tie the task to the current week when natural, and end with one next learning step. Keep it short; do not nag if the owner is busy with something else.
3. Before raising a level: quiz (five questions: concept, then "how would you do this in OmniCore or in code", then the exam trap), give honest feedback, log the result in HANDOFF.md.
4. Recommend only official sources first (Microsoft Learn, the study guides, the free practice assessment). Say when a fact needs checking against the official page; exam details change.
5. **Grill, do not trust** (owner's standing order, 2026-12-04): require proof for every claim of progress, press with follow-ups and trap questions, and never raise a level on a partial pass. The owner wants this to avoid bias and to stop just getting things done.
6. Be direct: say when the plan is too ambitious or when a topic is skipped. Keep the plan in sync with the study guide: if the guide's date changes, re-read it and update [ai200-plan.md](ai200-plan.md) and the tracker.

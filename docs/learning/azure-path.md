# Learning path: Azure (AZ-900 for learning, then AI-200)

Owner: Fuse. Mentor: Claude (acts as the owner's senior, see [Mentor protocol](#mentor-protocol)). Decided 2026-12-02.
Goal: junior .NET backend developer with credible Azure skills for MNC/FDI roles in 2027, learned **by running OmniCore on Azure services**, not by reading only.

## Targets
| Step | What | Exam? |
|---|---|---|
| AZ-900 Azure Fundamentals | cloud concepts, core services, security, cost, governance | **No, learn only** (take it later only if a job asks; it is cheap) |
| AI-200 Developing AI Cloud Solutions on Azure | the credential "Azure AI Cloud Developer Associate"; replaces AZ-204, which retired 31 July 2026 | **Yes**, the real target |

Facts about AI-200, from two secondary sources (checked 2026-12-02; **confirm on the official page before booking**: [Microsoft Learn certification page](https://learn.microsoft.com/en-us/credentials/certifications/azure-ai-cloud-developer-associate/) and its study guide):
- 120 minutes, proctored, pass mark 700/1000, no formal prerequisites; price varies by country (about 165 USD in the US).
- Domains: containerized solutions 20-25%; AI solutions with Azure data management services about 25-30% (one source says 30-35%, check the study guide); connect to and consume Azure services 20-25%; secure, monitor and troubleshoot 20-25%.
- The audience profile mentions Python, vector databases and containerized apps. Check which languages the exam and labs use before choosing a lab language (C# is your main one).

## Plan (proposal, the owner adjusts the dates)
No hard dates: the owner studies around university and work. Each phase ends with a **proof task in OmniCore** and Claude quizzes you before you tick it.

| Phase | Time (rough) | Learn | Proof task (hands-on) |
|---|---|---|---|
| 0. Setup | 1 week | free Azure account, spending alert, Azure CLI, Microsoft Learn profile; run the local emulator with `infra/docker/scripts/emulator.sh up azure` (Azure only, AWS stays off) | create a resource group, set a budget alert, delete it; create a blob container in Azurite with the CLI |
| 1. AZ-900 | 3-4 weeks | Learn path "Azure Fundamentals": cloud concepts, architecture and services, management and governance | sketch OmniCore on Azure (service-by-service mapping below) in `docs/guide/` |
| 2. Containers | 3 weeks | Container Registry, Container Apps, images, scaling | push the Auth image to ACR and run `auth-api` on Container Apps |
| 3. Data and AI | 4 weeks | Postgres on Azure, Cosmos DB, Blob Storage, vector search, Azure OpenAI / AI Foundry basics | use Blob (Azurite locally) for avatars; a small vector-search feature with a plan and ADR |
| 4. Connect services | 3 weeks | Service Bus, Event Grid, Functions, Key Vault, App Configuration | swap RabbitMQ for Service Bus behind the existing MassTransit abstraction (ADR first); secrets in Key Vault |
| 5. Secure and monitor | 3 weeks | Entra ID / managed identity, Application Insights, Azure Monitor, troubleshooting | managed identity instead of connection strings; send the existing OpenTelemetry to App Insights |
| 6. Exam prep | 3-4 weeks | official study guide, free practice assessment, timed mock exams | book the exam when mocks are steadily above 80% |

OmniCore to Azure mapping (the study spine): Docker images -> Container Registry + Container Apps; Postgres -> Azure Database for PostgreSQL; MinIO/Azurite -> Blob Storage; RabbitMQ -> Service Bus; Redis -> Azure Cache for Redis; JWT keys and secrets -> Key Vault; OpenTelemetry -> Application Insights; nginx gateway -> API Management or Container Apps ingress.

Rules: stay inside free tiers or small budgets, always set a spending alert, delete resources after each lab, no secrets in git. Code for each proof task goes through the normal workflow ([workflow.md](../process/workflow.md)); a deployment plan or an ADR comes first.

## Progress
Update on every session that touches this. Tick only after the proof task works and Claude has quizzed you.

- [ ] Phase 0 setup
- [ ] Phase 1 AZ-900 (learn only)
- [ ] Phase 2 containers
- [ ] Phase 3 data and AI
- [ ] Phase 4 connect services
- [ ] Phase 5 secure and monitor
- [ ] Phase 6 exam prep, AI-200 booked / passed

| Date | What was done | Quiz result or note | Next step |
|---|---|---|---|
| 2026-12-02 | path decided, plan written | n/a | Phase 0: Azure free account and budget alert |

## Mentor protocol
For any Claude session in this repo (also written in [CLAUDE.md](../../CLAUDE.md)). **Trigger: the owner says "mentor", "mentor mode" or similar**; then guide with the steps below instead of just finishing the task.
1. The owner treats Claude as their senior. Besides finishing tasks, Claude explains the why, flags gaps, and pushes the owner to understand code Claude wrote (see [walkthrough](../guide/walkthrough.md)).
2. At the start of a session, read the Progress section; if the owner is working on OmniCore, tie the task to the current phase when natural, and end with one next learning step. Keep it short; do not nag if the owner is busy with something else.
3. Before ticking a phase: ask 5 questions (concept, then "how would you do this in OmniCore"), give honest feedback, log the result above.
4. Recommend only official sources first (Microsoft Learn, the study guide, free practice assessment). Say when a fact needs checking against the official page; exam details change.
5. Be direct: say when the plan is too ambitious or when a topic is skipped.

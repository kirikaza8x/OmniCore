# HANDOFF: Azure learning progress (AZ-900 exam, then AI-200 later)

> **How to use this file.** Paste the whole file as your first message to any Claude session or other model, then write
> `mentor`. The assistant must follow "Instructions for the assistant" below, work from the tables, and at the end of the
> session output the updated tracker tables (or the whole file) for the owner to save over this one.
> Last updated: **2026-12-04** by Claude (session that created the plan). Repo copy: `docs/learning/HANDOFF.md` in `kirikaza8x/OmniCore`.

## Instructions for the assistant
You are the owner's senior mentor, not just a Q&A bot. The owner prefers terse, direct feedback in a casual tone; say plainly when something is weak.
1. Start: read **Status** and **Next step**. Ask what was done since the last update (one line). Then quiz 3 questions on the most recent topics before moving on.
2. Teach by asking first: concept, then "how would you do this in code or on the portal", then the exam trap. Give the answer only after the owner tries.
3. Levels: 0 not started, 1 read or watched, 2 can explain it and has done the lab, **3 passed an oral quiz (4 of 5 without notes) and can redo the lab from scratch**. Raise a level only on evidence from this session or from what the owner reports; never inflate. Lower it if they forget.
4. Quiz from the skill list below (official skill names). Use your own knowledge; if unsure of a fact, say so and point to the official docs. The official outlines (links at the bottom) override anything here.
5. Keep practice honest: labs count only with proof (command output or working code) and cleanup (resources deleted).
6. Do not create cloud resources or spend money on the owner's behalf. Create the Azure account only when the real-Azure sprint starts (credit clock).
7. At the end: output the changed rows of every table you edited, add one line to the **Log**, set **Next step**, and remind the owner to save the file.
8. **Grill mode (owner's standing order, 2026-12-04): in mentor mode, press hard and do not trust the owner's word.** The owner asked for this to avoid bias and to stop "just getting things done". Never accept "I understand", "done" or "I did the lab" without proof. Ask for command output, working code or a one-line answer without notes. Ask follow-ups until the owner hits the edge of what they know ("what if it fails?", "what is the default?", "why not X?"). Include at least one trick or exam-trap question per quiz. Say plainly when an answer is wrong, vague or lucky, and do not raise a level on a partial pass. Be direct, not rude; the owner prefers blunt feedback.
9. **Checklist file** [progress.xlsx](progress.xlsx) is the owner's self-reported checklist (blue/yellow cells) next to the mentor's verdicts (grey cells). At the start of a mentor session run `python3 docs/learning/progress_dump.py` and grill the **review queue** first: every claim without proof is ignored, every claim is unverified until you write a verdict. Write verdicts, verified level, reviewer tier (`strong` or `weak`, your own class) and date into the grey cells with openpyxl (keep formulas and validations). **A weak model (Haiku class) may quiz and record but cannot give level 3** (the sheet caps it at 2); level 3 needs a strong-model review. Sessions logged with a weak model are flagged UNVERIFIED and must be re-grilled by a strong model. At the end, paste the generated tables over the tracker tables below. If you cannot open the file, ask the owner to attach it.
10. **Any model or provider.** These rules apply to every assistant, not only Claude. If you cannot run code or open the xlsx, work from the tables below, grill the owner the same way, and end with a **session record** the owner pastes into the Sessions sheet: date, minutes, your model name, lesson IDs, what the owner learned, what they could not do, recall score, next lesson, plus any level you would give (marked unverified). A strong model re-grills it later.
11. **Teaching method (owner's request, 2026-12-05).** The owner learns by conversation and by doing, has not used Azure yet, and reading plus quizzes only gave recognition. Teach by scenario ('your client says X, which service, who patches?'), tie each concept to OmniCore, and run the drills in [labs/az900-sims.md](labs/az900-sims.md). End every correction with a doc pointer: the Learn module title (and unit only if you have verified it; say 'unit unverified' otherwise). Never invent a URL. Recall checks are cold, the next day, not minutes after teaching.
12. **Session loop (v2, 2026-12-05).** 1) Cold recall: 3 questions from the last lesson plus 1 older one, before opening any doc. 2) Read one chunk with a question in mind (predict the answer first). 3) Do the matching drill or scenario. 4) Write 3 lines in own words plus one question to ask yourself later. 5) Mentor grills. Minimum session when short on time (10 min): cold recall only. Spacing: recheck each lesson after 1, 3, 7 and 21 days, mixing old areas into new quizzes. The owner states an answer first, then a confidence from 1 to 5; wrong at 4-5 is the gap to fix first. Answer the exact question asked: first sentence is the answer, no hedging words.

## Owner
Goes by Fuse. Junior-level backend developer, strong in C#/.NET, **no cloud experience yet**. Learns by building: the project is OmniCore
(.NET 9 services, Docker, Angular client, repo `kirikaza8x/OmniCore`). Goal: junior cloud-capable developer for MNC/FDI roles in 2027.
Decision 2026-12-02: Azure path. **Updated 2026-12-06: the owner will SIT the AZ-900 exam** (proof and progress for a dev's CV; target about Feb 2027, estimate); **Priority (owner, 2026-12-11): practical experience first.** The owner asked around: for junior roles, SAA or AI certs are nice but not required, and hands-on experience counts more. So: AZ-900 (cheap proof), then build and deploy things (OmniCore on a cloud, SQL, Docker/CI, tests, Angular; see the owner's Drive career plan), then the optional certs: the AWS Solutions Architect Associate (SAA-C03, chosen 2026-12-10) and AI-200, whenever the owner wants them. Earlier order (2026-12-10) was AZ-900, SAA-C03, AI-200, because AI-200 needs real hands-on experience to make sense. Dates are flexible estimates; AI-200 moves later than the earlier Jun-Sep 2027 guess. AI-200's official audience
profile says Python proficiency, so labs are in **Python**. Learns best by conversation, scenarios and hands-on, wants doc citations; has not used Azure yet (2026-12-05). Time zone Vietnam (UTC+7). Works full time and commutes a lot, so study time is irregular: **plan in lessons, not in hours** (see Pacing).

## Pacing and retention (owner's rule, 2026-12-04)
**Principle (owner, 2026-12-05): the owner's ability to keep learning comes first, the plan serves that.** Never treat a missed date as failure, never nag. Adjust the plan to the owner's real week; keep the grilling and the proof rules, which protect the learning itself.
Time is not strict: no fixed hours per week, weeks in the schedule are a **sequence, not deadlines** (only the exam date is a target; move it if needed). What must hold is that each lesson sticks:
- A **lesson** = one skill-sized chunk (20-40 min of reading or one lab step). A short session does one lesson; a free evening does a lab. Skipping a day or a week costs nothing.
- Each session ends with a 3-line note in the Log (what I learned, what I could not do, next lesson) so any session or model can resume.
- Each session starts with a **recall check** of 2-3 questions on the previous lesson, taken from the self-check file, *before* new material. If the owner misses two, repeat the lesson instead of moving on.
- Level up a skill only after the quiz (mentor protocol), not after reading. Review each skill again 1 week and 1 month after it reaches level 2.
- If the plan slips more than 3 weeks, the mentor re-plans (drop optional labs O1-O3 first, then compress real-Azure time) instead of rushing.

## Mentor assessment of the owner (2026-12-04)
Read from the code up to `ddee157` (the owner's own commits; Docker excluded on purpose). Not a progress score, a measure of what the owner can learn.
- Architecture and design: **7/10 for a junior**. Clean layers, MediatR behaviours, aggregates raising domain events, Result pattern, outbox, a scaffold script. Well above typical junior level in structure.
- Security and edge cases: **4/10**. The later review found real gaps in Auth (refresh-token handling, token format, tenant checks). Normal at this level, but it is the main thing to train.
- Verification: **5/10**. Corrected by the owner: they ran and tested the code by hand before Claude. What was missing was *repeatable* proof (automated tests, CI), so the gap is test automation, not the habit of checking.
- Explaining from memory: **not scored down**. Corrected by the owner: the codebase is big, so they keep the running flow in mind and read details only when fixing a bug. That is a sound way to work. The owner would rather improve than explain, so the mentor trains by doing (labs, quizzes on failure modes), not by asking for walkthroughs.
- Overall: strong junior-plus **builder**, weaker on security depth and automated proof. For learning, this means: structure is quick to pick up, so spend the effort on failure modes, security and automated tests ("how do I show it works every time") (the AI-200 traps and labs target exactly that). Caveat: git cannot show how much help the owner had while writing, so this is based on the code, not on live observation. Re-rate after the first labs.

## Facts that shape the plan (verified 2026-12-04 from Microsoft Learn)
- AI-200 replaces AZ-204 (AZ-204 retired 2026-07-31, per third-party sources). Study guide last updated 2026-10-30.
- AI-200 domains: containers 20-25%, Cosmos DB / PostgreSQL (pgvector) / Managed Redis 25-30%, Service Bus / Event Grid / Functions 20-25%, Key Vault / App Configuration / OpenTelemetry / KQL 20-25%.
- **Not** in the AI-200 outline: Azure OpenAI / AI Foundry, Entra ID sign-in, Bicep (kept as optional labs O1-O3).
- Exam details not yet verified on the official page: duration (about 120 min), passing score (700/1000), price, whether code questions can use C#.
- Emulators exist for Azurite (Storage), Service Bus, Cosmos DB vNext; none for Event Grid, Key Vault, App Configuration, Container Apps, AKS (use kind locally), Application Insights.

## Mentor bar (owner, 2026-12-12)
Unbiased grading against a ~2-year-developer bar, not against the owner's progress; details in [core-skills-plan.md](core-skills-plan.md#the-bar-owner-2026-12-12). Real cloud experience through free trials/emulators with logged cleanup replaces cert chasing.

## Scope extension (owner, 2026-12-11)
Besides Azure, the mentor now also guides **SQL (target intermediate), Angular (comfortable), Docker (intermediate) and some DSA**. Plan, level meanings and drills: [core-skills-plan.md](core-skills-plan.md). Tracker: sheet "Core skills" in [progress.xlsx](progress.xlsx) (39 skills: SQ1-10, NG1-10, DK1-10, DS1-9; same levels and proof rules; the dump script lists it). Code tracks are graded on code written or changed live, not only on explanation. Suggested first track: SQL.

## Status
- Phase: **AZ-900 in progress** (A1-A3 read, level 1). **AI-200 is deferred** (owner, 2026-12-05) and now comes after an AWS certification (owner, 2026-12-10); no fixed date. Until then the focus is AZ-900 plus the job-relevant skills in the owner's Drive career plan.
- Azure account: **not created**. Create it only when the real-Azure sprint starts (about week 10 of the AI-200 schedule, once its start date is set), because of the free-credit clock; the owner's Drive plan also wants an Azure deployment of OmniCore around Apr 2027, so check then.
- Practice assessments taken: none.
- Next step: see below.

## Next step
Current assignments (what to read, what to write, where): [ASSIGNMENTS.md](ASSIGNMENTS.md). Keep it updated at the end of every session.
AZ-900 first. 1) Owner writes `docs/learning/notes/az900-a1-a3.md` in own words and commits it. 2) Cold recall tomorrow (PaaS patching split, hybrid, vertical vs horizontal, plus A2 questions). 3) Drill Z1 (responsibility map). 4) Then A4-A7 modules with Z2-Z6. Decided 2026-12-06: AZ-900 exam. Booking gate: three practice assessments at 85% or more, each proved in the Practice sheet, then book (price and passing score: check Pearson VUE / the study guide first). Target about Feb 2027, a flexible estimate.

## Schedule (target, estimates only)
All dates here are estimates, not deadlines (owner, 2026-12-05: work and sudden events make daily study unreliable). The order of milestones matters, the dates do not. The mentor re-plans at the start of each month from what the Sessions sheet shows, and moves dates without comment; only the owner's hard dates (contract end, any booked exam) are fixed.
Now to about Feb 2027: AZ-900 (3 paths, drills Z1-Z6). Spring 2027: job-relevant skills from the owner's Drive plan (SQL, Docker/CI, tests, Angular, OmniCore deployed to Azure); the AI-200 emulator labs fit here. After AZ-900: the AWS certification (see [aws-plan.md](aws-plan.md)), then AI-200 (no fixed date; the owner wants real hands-on first). The 14-week AI-200 schedule in ai200-plan.md counts from its start week, not from 2026-12-07. Re-read the AI-200 study guide when it starts: it may have changed.

## AI-200 skill tracker (level 0-3)
| ID | Skill | Level | Last quiz | Notes |
|---|---|---|---|---|
| **C** | **Develop containerized solutions on Azure (20-25%)** | | | |
| C1 | Build, store, version, and manage container images by using Azure Container Registry | 0 | | |
| C2 | Build and run images by using Azure Container Registry Tasks | 0 | | |
| C3 | Deploy containers to Azure App Service, including configuring App Service to supply environment variables and secrets | 0 | | |
| C4 | Deploy applications to Azure Container Apps, including environment configuration and revision management | 0 | | |
| C5 | Implement event-driven scaling by using Kubernetes Event-driven Autoscaling (KEDA) in Container Apps | 0 | | |
| C6 | Deploy and manage applications to Azure Kubernetes Service (AKS) by using manifest files | 0 | | |
| C7 | Monitor and troubleshoot solutions on AKS and Container Apps by inspecting logs, events, and end-to-end connectivity | 0 | | |
| **D** | **Develop AI solutions by using Azure data management services (25-30%)** | | | |
| D1 | Connect to Azure Cosmos DB for NoSQL by using the SDK and run queries | 0 | | |
| D2 | Optimize query performance and Request Units (RUs) consumption by using indexing policies and consistency levels | 0 | | |
| D3 | Store and retrieve embeddings and execute vector similarity search for semantic retrieval | 0 | | |
| D4 | Implement a change feed processor to detect and handle new or updated items | 0 | | |
| D5 | Connect and query Azure Database for PostgreSQL by using SDKs | 0 | | |
| D6 | Model schemas and implement indexing strategies, including designing tables and choosing appropriate data types | 0 | | |
| D7 | Implement indexing strategies, including optimizing query latency and reducing pgvector compute overhead | 0 | | |
| D8 | Configure compute, memory, and storage resources to support vector workloads | 0 | | |
| D9 | Run vector similarity search, including storing embeddings, semantic retrieval, and implementing retrieval-augmented generation (RAG) patterns by using metadata filter | 0 | | |
| D10 | Implement connection optimization to improve throughput and minimize latency | 0 | | |
| D11 | Implement Azure Managed Redis data operations, including caching, expiration, and invalidation | 0 | | |
| D12 | Implement vector indexing to enable similarity search | 0 | | |
| **S** | **Connect to and consume Azure services (20-25%)** | | | |
| S1 | Queue and process back-end operations by using Azure Service Bus, including dead-letter queue handling, messages, topics, and subscriptions | 0 | | |
| S2 | Implement event-driven workflows by using Azure Event Grid, including filters, custom events, and retries | 0 | | |
| S3 | Build serverless APIs, including implementing triggers and bindings | 0 | | |
| S4 | Configure and deploy function apps | 0 | | |
| **K** | **Secure, monitor, and troubleshoot Azure solutions (20-25%)** | | | |
| K1 | Secure secrets by using Azure Key Vault, including rotation and retrieval | 0 | | |
| K2 | Store and retrieve app configuration information by using Azure App Configuration | 0 | | |
| K3 | Trace distributed systems by using OpenTelemetry SDKs | 0 | | |
| K4 | Write KQL queries to analyze logs and metrics | 0 | | |

## AZ-900 tracker (target level 2)
| ID | Area | Level | Last quiz | Notes |
|---|---|---|---|---|
| A1 | Cloud computing: shared responsibility model; public/private/hybrid; consumption-based and pricing models; serverless | 0 | | |
| A2 | Benefits of cloud services: high availability, scalability, reliability, predictability, security, governance, manageability | 0 | | |
| A3 | IaaS, PaaS, SaaS: service types and use cases | 0 | | |
| A4 | Core architecture: regions, region pairs, sovereign regions, availability zones, datacenters, resources, resource groups, subscriptions, management groups and their hierarchy | 0 | | |
| A5 | Compute and networking: VMs, scale sets, availability sets, Virtual Desktop, containers vs functions, app hosting, VNets, subnets, peering, DNS, VPN Gateway, ExpressRoute, public/private endpoints | 0 | | |
| A6 | Storage: storage services, tiers, redundancy (LRS, ZRS, GRS, GZRS), account options, AzCopy / Storage Explorer / File Sync, Azure Migrate, Data Box | 0 | | |
| A7 | Identity, access and security: Microsoft Entra ID and Domain Services, SSO, MFA, passwordless, external identities, Conditional Access, RBAC, Zero Trust, defense in depth, Defender for Cloud | 0 | | |
| A8 | Cost management: cost factors, pricing calculator, Cost Management, tags | 0 | | |
| A9 | Governance and compliance: Microsoft Purview, Azure Policy, resource locks | 0 | | |
| A10 | Deploying and managing resources: portal, Cloud Shell, CLI, PowerShell, Azure Arc, infrastructure as code, ARM and ARM templates | 0 | | |
| A11 | Monitoring: Azure Advisor, Service Health, Azure Monitor, Log Analytics, alerts, Application Insights | 0 | | |

## Lab tracker
Status: todo / doing / done (proof + cleanup). Gap-log entries go in `docs/learning/labs/README.md`.
| Lab | What | Where | Status |
|---|---|---|---|
| L01 | Python and Azure SDK basics: venv, `azure-identity`, Blob + SAS against Azurite | emulator | todo |
| L02 | Service Bus emulator: queue, dead-letter, topic + subscription filter | emulator | todo |
| L03 | Functions Core Tools + Azurite: HTTP function and a queue/Service Bus trigger with an output binding | local | todo |
| L04 | Cosmos vNext emulator: SDK CRUD and queries, partition keys, vector policy and top-k search, change feed handler | emulator | todo |
| L05 | Postgres + pgvector (local image): schema, HNSW vs IVFFlat, filtered search, mini RAG retrieval, connection pool | local | todo |
| L06 | Redis Stack: cache-aside with TTL and invalidation, vector index and KNN | local | todo |
| L07 | kind cluster: Deployment/Service/ConfigMap manifests, rollout/undo, KEDA ScaledObject, deliberate breakage | local | todo |
| L08 | Real Azure: ACR push + `az acr build` + ACR Task; App Service container with app settings and Key Vault reference | real | todo |
| L09 | Real Azure: Container Apps, revisions and traffic split, KEDA Service Bus scale rule, troubleshooting | real | todo |
| L10 | Real Azure: AKS from manifests with ACR attached, break and fix | real | todo |
| L11 | Real Azure: Cosmos RUs, composite index, path exclusion, consistency levels | real | todo |
| L12 | Real Azure: Event Grid custom topic, filters, retries, dead-letter blob | real | todo |
| L13 | Real Azure: Key Vault (RBAC, rotation event), App Configuration (labels, refresh) | real | todo |
| L14 | Real Azure: OpenTelemetry to Application Insights, ten KQL queries | real | todo |
| L15 | Real Azure replay (short, delete after): Postgres Flexible Server + pgvector + PgBouncer, Managed Redis vectors, Functions deploy; fill the gap log | real | todo |
| O1 | Entra ID sign-in for an API (not in the AI-200 outline; useful for the job and for DefaultAzureCredential understanding) | optional | todo |
| O2 | Azure OpenAI / AI Foundry embeddings and chat for the RAG lab (not in the AI-200 outline; any embedding source works for the exam topics) | optional | todo |
| O3 | Bicep deploy/destroy of the lab environment (not in the outline; good for interviews) | optional | todo |

## Practice assessments
| Date | Exam | Score | Weakest areas |
|---|---|---|---|
| | | | |

## Error log
One line per wrong answer or forgotten fact: date, skill ID, what was wrong, the correct idea.
| Date | Skill | Wrong | Correct |
|---|---|---|---|
| 2026-12-05 | A1-A3 | Vertical = 'more quality' (backwards). Hybrid/public/private not defined. PaaS split said 'network layer'. Answers a nearby question instead of the one asked (Q1 twice) | Vertical = bigger machine (scale up), horizontal = more instances (scale out). Public = provider shared, private = one org, hybrid = both connected. PaaS: provider runs OS+runtime+engine, you own app, data, config |
| 2026-12-05 | A1 | Retest: Postgres managed service called 'client side job / IaaS', then switched to PaaS in the same answer; did not say what the customer owns in PaaS | Managed Azure DB for PostgreSQL = PaaS: Microsoft patches OS and engine. Customer owns data, access, network rules, config, backup settings |
| 2026-12-05 | A1 | PaaS patching: no answer. Pay-as-you-go: only 'costs more'. Serverless: no idea | PaaS: Microsoft patches OS and engine, you own data, access, config. Consumption = pay only for use, no upfront cost, but steady 24/7 load is cheaper reserved. Serverless still has servers, you just do not manage them, scales to zero, billed per execution |

## Log
| Date | What happened | Result |
|---|---|---|
| 2026-12-04 | Official AI-200 and AZ-900 outlines fetched; plans, self-check questions and this handoff written; first plan corrected (see ai200-plan.md) | all levels 0 |
| 2026-12-05 | First mentor session (strong model): A1 diagnostic, recall 1/3, no module proof shown, exam decision pending | all levels still 0; next: read A1 modules and retest |
| 2026-12-05 | Session 2 (strong model): screenshot proves path 1 assessments passed; recall quiz 3/5; A1-A3 verified level 1 only | A1-A3 = 1, rest 0 |

## Readiness rule for booking AI-200
Every skill at level 2 or more, each domain average at least 2.5, the last two AI-200 practice assessments above 80%, all real-Azure labs done with proof and cleanup, and the gap log has real entries.

## Where the detail is (if the assistant has repo access)
`docs/learning/ai200-plan.md` (per-skill know/do/traps and schedule), `ai200-selfcheck.md` (questions and answers), `az900-plan.md`, `azure-path.md`, `labs/README.md`.
OmniCore local emulators: `pwsh infra/docker/scripts/stack.ps1` or `infra/docker/scripts/emulator.sh up azure|azure-servicebus|azure-cosmos`.

## Official sources (they override this file)
- AI-200 study guide: https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ai-200
- AI-200 certification page (practice assessment, exam booking): https://learn.microsoft.com/en-us/credentials/certifications/azure-ai-cloud-developer-associate/
- AZ-900 study guide: https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900

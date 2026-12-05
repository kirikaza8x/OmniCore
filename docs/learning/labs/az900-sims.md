# AZ-900 simulations on the OmniCore stack

Why: reading plus quizzes gave recognition, not recall (session 2, 2026-12-05). The owner has not used Azure yet, so each AZ-900 concept
gets a small drill on infrastructure the owner already runs (Docker, Azurite, the OmniCore services), with proof the mentor can grill.
Rules as for all labs: [README](README.md). Proof goes in [progress.xlsx](../progress.xlsx) (Labs sheet, rows Z1-Z6).
IDs are Z1-Z6 so they do not clash with the AI-200 skills S1-S4. Nothing here needs an Azure account. Run on the owner's machine (the sandbox has no Docker daemon); commands are untested guidance, so
if one fails, the failure is the lab: write what broke in the notes file.

| ID | Area | Drill | Proof (commit to `docs/learning/notes/`) |
|---|---|---|---|
| Z1 | A1, A3 | **Responsibility map.** Table of OmniCore parts (Postgres, Redis, broker, MinIO, gateway, the .NET APIs, Angular client, JWT keys). Columns: who runs it today, the Azure service that would replace it, IaaS/PaaS/SaaS, who patches OS and engine, what you still own. | `az900-z1-responsibility-map.md`; mentor picks 5 rows to grill |
| Z2 | A2, A5 | **Scale up vs out.** Run 3 copies of one stateless API behind the gateway (`docker compose up -d --scale <service>=3`, or the stack menu), then raise CPU/memory limits on one copy (`docker update --cpus --memory`). Note what breaks for scale-out (published ports, gateway upstreams, broker consumers). | command output + "what broke and why", 5 lines |
| Z3 | A2, A4 | **Failure drill.** Stop one dependency at a time (Redis, Postgres, broker). Record what each API does. Mark single points of failure and name the Azure feature that would cover each (replicas, availability zones, region pairs). | table of 3 rows + the Azure feature per row |
| Z4 | A6 | **Storage on Azurite.** Python venv, upload/list/download a blob, create a SAS (this is the start of lab L01). Gap log: Azurite does not replicate, so LRS/ZRS/GRS and access tiers cannot be shown; read them in the module and say what you could not test. | script + output + gap note |
| Z5 | A8 | **Cost drill.** In the Azure pricing calculator (azure.microsoft.com, believed to work without an account, confirm) estimate OmniCore on the mapped Azure services, once pay-as-you-go and once with a reservation or savings plan. Name 3 cost drivers and a tag plan (env, owner, project). | export or screenshot path + 5-line summary |
| Z6 | A7 | **Identity mapping (no emulator exists for Entra ID).** Map OmniCore Auth to Entra concepts: identity provider, SSO, MFA, RBAC, Conditional Access, external identities. List what OmniCore has, what it lacks, and what Entra adds. | `az900-z6-identity-map.md` |

Portal-only areas (management groups and subscriptions in A4, Policy and locks in A9, portal/CLI/Arc/ARM in A10, Monitor and Advisor in
A11) cannot be simulated here. They are covered by the module exercise units where Microsoft offers them (check each module; whether
a free sandbox is still offered is not verified) and by the real-Azure sprint in week 10.

Sources (verified 2026-12-05): [Describe cloud concepts path](https://learn.microsoft.com/en-us/training/paths/microsoft-azure-fundamentals-describe-cloud-concepts/),
[AZ-900 study guide](https://aka.ms/AZ900-StudyGuide), [AZ-900T00 course](https://learn.microsoft.com/en-us/training/courses/az-900t00).

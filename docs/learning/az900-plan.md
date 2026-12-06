# AZ-900 plan (exam target about Feb 2027)

Goal: pass the AZ-900 exam (owner's decision 2026-12-06: proof of progress for the CV), and understand Azure well enough to follow later AI-200 topics and talk about it in an interview. Booking gate: three practice assessments at 85% or more with proof. Target about Feb 2027, a flexible estimate; check price and passing score on the official page before booking.
Official outline: [study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900) (as of 2026-07-20). Progress: [HANDOFF.md](HANDOFF.md). Questions: [ai200-selfcheck.md](ai200-selfcheck.md).
Time: about 24 hours over three weeks (an estimate; the order matters, not the dates, see [HANDOFF](HANDOFF.md#pacing-and-retention-owners-rule-2026-12-04)).
No Azure account needed: Some Microsoft Learn modules have exercise units (whether the free sandbox is still offered is not verified), and Azurite covers the storage concepts locally.

Hands-on drills on the OmniCore stack (no Azure account needed): [labs/az900-sims.md](labs/az900-sims.md).

## How to study each area
1. Read or watch the Microsoft Learn module for the area (search the area title with "AZ-900 Microsoft Learn").
2. Do its sandbox exercise if there is one.
3. Do the OmniCore exercise below (a drawing, a table or a decision, written in `docs/learning/labs/az900-notes.md`).
4. Answer the two self-check questions without notes; log misses in the error log.

Target level for every area: **2** (explain it and have done the exercise). Level 3 is optional.

## Areas


### Cloud concepts (25-30%)

**A1 Cloud computing.** Topics: shared responsibility model; public/private/hybrid; consumption-based and pricing models; serverless.  
Exercise: Sketch what Microsoft vs you run for OmniCore on VMs, Container Apps and a SaaS mail service.

**A2 Benefits of cloud services.** Topics: high availability, scalability, reliability, predictability, security, governance, manageability.  
Exercise: Map each benefit to one OmniCore design decision.

**A3 IaaS, PaaS, SaaS.** Topics: service types and use cases.  
Exercise: Classify every OmniCore component (Postgres container, Azure Database for PostgreSQL, Microsoft 365) as IaaS/PaaS/SaaS.


### Architecture and services (35-40%)

**A4 Core architecture.** Topics: regions, region pairs, sovereign regions, availability zones, datacenters, resources, resource groups, subscriptions, management groups and their hierarchy.  
Exercise: Draw the management group > subscription > resource group > resource hierarchy for OmniCore dev and prod.

**A5 Compute and networking.** Topics: VMs, scale sets, availability sets, Virtual Desktop, containers vs functions, app hosting, VNets, subnets, peering, DNS, VPN Gateway, ExpressRoute, public/private endpoints.  
Exercise: List which compute type fits each OmniCore service and why; draw a VNet with a private endpoint to the database.

**A6 Storage.** Topics: storage services, tiers, redundancy (LRS, ZRS, GRS, GZRS), account options, AzCopy / Storage Explorer / File Sync, Azure Migrate, Data Box.  
Exercise: Create (in the Learn sandbox or later on a real account) a storage account and move a file with AzCopy; run Azurite for the same concepts.

**A7 Identity, access and security.** Topics: Microsoft Entra ID and Domain Services, SSO, MFA, passwordless, external identities, Conditional Access, RBAC, Zero Trust, defense in depth, Defender for Cloud.  
Exercise: Write a role-assignment table for OmniCore (who needs Reader, Contributor, Key Vault Secrets User).


### Management and governance (30-35%)

**A8 Cost management.** Topics: cost factors, pricing calculator, Cost Management, tags.  
Exercise: Price the OmniCore stack in the pricing calculator for dev vs prod; define a tag scheme.

**A9 Governance and compliance.** Topics: Microsoft Purview, Azure Policy, resource locks.  
Exercise: Write one policy idea (allowed regions, required tag) and one lock rule for production.

**A10 Deploying and managing resources.** Topics: portal, Cloud Shell, CLI, PowerShell, Azure Arc, infrastructure as code, ARM and ARM templates.  
Exercise: Do the same task in portal and `az` CLI; read one ARM template.

**A11 Monitoring.** Topics: Azure Advisor, Service Health, Azure Monitor, Log Analytics, alerts, Application Insights.  
Exercise: List which tool answers: Is Azure itself having an incident? Is my config wasteful? Why is my app slow?


## Cheat sheet: distinctions the exam loves
- IaaS / PaaS / SaaS: you manage more going left (VM, App Service, Microsoft 365).
- Region = set of datacenters; availability zones = separate datacenters inside a region; region pair = two regions for disaster recovery.
- Hierarchy: management group > subscription > resource group > resource. RBAC and Policy inherit downwards.
- RBAC = who can do what; Policy = what is allowed to exist; locks = prevent delete or change regardless of role.
- Storage redundancy: LRS < ZRS < GRS < GZRS (more copies, more cost). Tiers: hot > cool > cold > archive (cheaper storage, costlier/slower access).
- Azure Monitor = telemetry and alerts; Service Health = Azure incidents; Advisor = recommendations.
- Entra ID = identity service; Conditional Access = policy on sign-in; MFA/passwordless = stronger authentication.

## Done when
All 11 areas at level 2 in HANDOFF.md, both practice-assessment attempts reviewed, and you can draw OmniCore on Azure
(hierarchy, compute, data, identity, monitoring) from memory in ten minutes.

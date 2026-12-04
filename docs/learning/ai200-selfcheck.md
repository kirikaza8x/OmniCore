# Self-check questions (AI-200, AZ-900)

Answer out loud or in writing **before** reading the answers at the bottom. Mentor mode (ask Claude to quiz you) uses these
and asks follow-ups. The answers are my summaries: when one surprises you, check the official docs and log it in the error log.
Plan: [ai200-plan.md](ai200-plan.md), [az900-plan.md](az900-plan.md). Progress: [HANDOFF.md](HANDOFF.md).

## AI-200 questions

C1. Which ACR SKU is needed for geo-replication, and how do you make a deployment use an immutable image?

C2. You have no Docker locally. How do you build and push an image into ACR with one command?

C3. Your container listens on 8080 but App Service reports it did not respond. Which setting do you check first?

C4. How do you send 20% of traffic to a new version of a Container App?

C5. A queue worker should run zero replicas when idle and add one replica per 10 messages. What do you configure?

C6. A Service has no endpoints although pods run. What is the first thing to check?

C7. A pod is in CrashLoopBackOff. Which command shows why the last run died?

D1. What is the cheapest way to fetch one item you know?

D2. `ORDER BY c.a, c.b` fails. What fixes it?

D3. Where do you declare the dimensions and distance function of an embedding property?

D4. Why does a change feed processor need a lease container?

D5. Connection to a new Flexible Server times out from your laptop. What do you check first?

D6. Which index type speeds up `WHERE metadata @> '{"tenant":"a"}'` on a jsonb column?

D7. You query with `<=>` but the planner ignores your index. Likely cause?

D8. Building an HNSW index is slow and spills to disk. Which parameter and resource help most?

D9. A filtered vector query returns only 3 rows although k=10 and many rows match the filter. Why, and what helps?

D10. Hundreds of function instances each open connections and the server runs out. What do you add?

D11. How do you avoid serving stale data after a profile update without waiting for the TTL?

D12. Which command creates a vector index, and what two algorithms can you pick?

S1. A message fails processing 10 times and vanishes from the queue. Where is it, and why?

S2. A webhook is down for hours. What happens to Event Grid events and how do you keep the ones that expire?

S3. What is the difference between a trigger and a binding?

S4. Which file holds settings only for local runs, and what carries them in Azure?

K1. How can an app get a new secret value after rotation without a redeploy?

K2. Dev and prod need different values for the same key. What feature do you use?

K3. Two services show separate traces instead of one. What is usually missing?

K4. Write the query shape for failed requests per 5-minute bin over the last hour.

## AZ-900 questions

A1.1 Who patches the guest OS of a VM, and who patches it for App Service?

A1.2 What does consumption-based pricing mean?

A2.1 Scaling out vs scaling up?

A2.2 What is the difference between reliability and high availability?

A3.1 Azure Virtual Machines, App Service, Microsoft 365: which type is each?

A3.2 Why choose PaaS over IaaS?

A4.1 Order the hierarchy from top to bottom.

A4.2 What protects against a datacenter failure inside one region?

A5.1 VPN Gateway vs ExpressRoute?

A5.2 What does a private endpoint do?

A6.1 LRS vs ZRS vs GRS?

A6.2 Which tier suits rarely read data kept for years?

A7.1 Authentication vs authorization?

A7.2 What does Conditional Access do?

A8.1 Name three things that change an Azure bill.

A8.2 Why use tags?

A9.1 Policy vs RBAC?

A9.2 What does a CanNotDelete lock do?

A10.1 What is Azure Resource Manager?

A10.2 What does Azure Arc do?

A11.1 Service Health vs Advisor vs Monitor?

A11.2 What is Log Analytics used for?

---

## Answers (AI-200)

C1. Premium; reference the image by digest (`@sha256:...`) instead of a mutable tag.

C2. `az acr build --registry <name> --image repo:tag .` (a quick task).

C3. `WEBSITES_PORT=8080` (the port the app really listens on).

C4. Enable multiple-revision mode, then set traffic weights across revisions (`az containerapp ingress traffic set --revision-weight ...`).

C5. A custom KEDA rule using the Service Bus scaler with a message-count threshold of 10, min replicas 0 and a max replica limit.

C6. That the Service selector matches the pod template labels.

C7. `kubectl logs <pod> --previous` (and `kubectl describe pod` for events).

D1. A point read with its id and partition key.

D2. A composite index on (a, b) with matching sort orders in the indexing policy.

D3. In the container's vector embedding policy, at container creation.

D4. It stores per-range checkpoints so instances share work and resume where they stopped.

D5. The server firewall rules (your client IP) or that private access is configured; TLS is required as well.

D6. A GIN index on the jsonb column.

D7. The index was built with a different operator class (for example `vector_l2_ops`); it must be `vector_cosine_ops`.

D8. Raise `maintenance_work_mem` and use enough RAM (a larger or memory-optimized tier).

D9. The approximate index scan returns candidates before the filter is applied; raise `ef_search`, use iterative index scans or a partial index/partition.

D10. Connection pooling: PgBouncer (built-in, port 6432) or an app-side pool with a capped size.

D11. Delete (or overwrite) the cache key in the update path (explicit invalidation), keeping a TTL as a safety net.

D12. `FT.CREATE ... SCHEMA field VECTOR <algo> ...` with FLAT or HNSW.

S1. In the queue's dead-letter queue: it exceeded MaxDeliveryCount (reason `MaxDeliveryCountExceeded`).

S2. Event Grid retries with backoff for a limited time and then drops them unless a dead-letter blob destination is configured.

S3. A trigger starts the function (exactly one per function); bindings declaratively connect inputs and outputs.

S4. `local.settings.json` locally; application settings on the function app in Azure.

K1. Read the latest version at runtime (or use a Key Vault reference without a pinned version), authorised by its managed identity.

K2. Labels on key-values (one label per environment).

K3. Trace context propagation (the `traceparent` header) between the calls, for example an uninstrumented HTTP client.

K4. `AppRequests | where TimeGenerated > ago(1h) and Success == false | summarize count() by bin(TimeGenerated, 5m)`.

## Answers (AZ-900)

A1.1 You for a VM (IaaS); Microsoft for App Service (PaaS).

A1.2 You pay for what you use, with no upfront capital cost.

A2.1 Out adds instances; up gives one instance more CPU/RAM.

A2.2 Reliability is recovering from failure and continuing to work; HA is minimizing downtime by design (redundancy).

A3.1 IaaS, PaaS, SaaS.

A3.2 Less management (patching, scaling) at the cost of less control.

A4.1 Management groups > subscriptions > resource groups > resources.

A4.2 Availability zones.

A5.1 VPN Gateway: encrypted tunnel over the internet; ExpressRoute: private dedicated connection, not over the public internet.

A5.2 Gives a PaaS service a private IP inside your VNet.

A6.1 LRS: 3 copies in one datacenter; ZRS: across zones in a region; GRS: also replicated to the paired region.

A6.2 Archive (cool/cold for less extreme cases).

A7.1 Authentication proves who you are; authorization decides what you may do (RBAC).

A7.2 Applies access policies (require MFA, block locations, compliant device) based on signals.

A8.1 Resource type/size, region, usage amount/time, bandwidth, licensing, reservations/savings plans.

A8.2 To organize resources and attribute costs (cost center, environment, owner).

A9.1 RBAC controls what users can do; Policy controls what resources are allowed to look like.

A9.2 Authorized users can read and modify the resource but cannot delete it.

A10.1 The management layer: every portal/CLI/SDK/template call goes through it.

A10.2 Projects non-Azure servers and clusters into Azure for management.

A11.1 Service Health: Azure platform incidents affecting you; Advisor: recommendations; Monitor: telemetry, logs and alerts for your resources.

A11.2 Querying collected logs with KQL.

# Documentation index

Start with [../README.md](../README.md) (what OmniCore is) and [../CLAUDE.md](../CLAUDE.md) (map for agent sessions).

| Folder | What is in it |
|---|---|
| [guide/](guide/) | Understanding the system: [architecture](guide/architecture.md) (services, request path, messaging), [code-map](guide/code-map.md) (layers and projects), [walkthrough](guide/walkthrough.md) (study guide: the owner's original code vs later work) |
| [reference/](reference/) | Facts to look up: [entities](reference/entities.md), [integration events](reference/events.md), [auth tokens](reference/auth-tokens.md) |
| [how-to/](how-to/) | Recipes: [add a service](how-to/new-service.md), [observability stack](how-to/observability.md) |
| [process/](process/) | How we work: [change workflow](process/workflow.md), [CI/CD and agent rules](process/ci-cd.md), [OpenCode junior agent](process/opencode.md), [delegation rules](process/delegation.md) |
| [planning/](planning/) | Where we are going: [roadmap and backlog](planning/roadmap.md), [repo-check findings](planning/repo-check.md), [owl editor integration idea](planning/owl-editor-integration.md), [ideas, not tasks](planning/ideas.md) |
| [learning/](learning/) | Owner's Azure learning: [overview](learning/azure-path.md), [progress handoff](learning/HANDOFF.md), [checklist xlsx](learning/progress.xlsx), [current assignments](learning/ASSIGNMENTS.md), [AI-200 plan](learning/ai200-plan.md), [AZ-900 plan](learning/az900-plan.md), [AWS plan (stub)](learning/aws-plan.md), [core skills plan: SQL/Angular/Docker/DSA](learning/core-skills-plan.md), [job watch routine](learning/job-watch.md), [self-check questions](learning/ai200-selfcheck.md) |
| [decisions/](decisions/) | ADRs, one per decision (numbered, never rewritten; superseded ones say so) |
| [plans/](plans/README.md) | One plan per non-trivial change, with status |
| [changelog.md](changelog.md) | What changed and when |

Other docs live next to the code: every service and layer has a `README.md`, infrastructure docs are in `../infra/docker/` (`README.md`, `CLOUD-SIM.md`), the clients have `frontend/*/README.md`.

Conventions: relative links only; a doc says whether something is built, CI green or unverified; when code changes, update the doc in the same change and add a changelog line.

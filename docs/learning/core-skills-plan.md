# Core skills plan: SQL, Angular, Docker, DSA

Added 2026-12-11 (owner's change of plan). Goal: junior-ready practical skill. Azure AZ-900 stays; this runs next to it.
Same rules as the rest of the mentor system: grill, do not trust; proof required; levels 0-3; tracked in `progress.xlsx` sheet **Core skills**; any model can run it ([HANDOFF.md](HANDOFF.md)).

## The bar (owner, 2026-12-12)
Goal: a rock-solid junior with a capable stack, at the level of a ~2-year developer, without needing SAA or AI certs. Real hands-on with cloud comes from free trials and emulators (with cleanup logged), not from cert badges.
**Unbiased mentoring:** the mentor grades against this bar, not against the owner's past progress or effort. No grade inflation, no "good for a beginner". Each verdict states what a 2-year developer would do that the owner did not. Passing means the owner can do it cold, in a changed situation, with no hints; a partial pass stays at the old level. Praise only what was verified. When unsure, the level stays down.
Mentor checks for the bar, each cycle: (1) can debug an unseen failure in OmniCore, (2) can explain a trade-off and defend it against pushback, (3) writes tests for what they build, (4) reads other people's code and finds the bug, (5) knows what they do not know and says so.

## Targets (mentor's judgment, not an official standard)
| Track | Target | What the target means in practice |
|---|---|---|
| SQ SQL | intermediate | Joins, aggregates, window functions, CTEs; reads EXPLAIN ANALYZE; designs indexes; explains transactions and isolation; fixes a slow query on 100k+ rows with measured before/after |
| NG Angular | comfortable | Builds a feature (routes, component, service, typed forms, HTTP, guard) in `frontend/angular` without a tutorial; knows signals vs RxJS; writes component tests |
| DK Docker | intermediate | Writes a multi-stage Dockerfile from scratch; explains layers, cache, networks, volumes, healthchecks; reads and changes compose profiles; debugs a failing container |
| DS DSA | basics | Arrays, hash maps, two pointers, stack/queue, recursion, binary search, sorting, trees, BFS/DFS; states time and space complexity for every solution |

Levels (same scale everywhere): 0 not started, 1 read/watched, 2 can explain it and has done the drill, 3 passed the oral quiz (4 of 5 without notes) and can redo it without copying. Level 3 needs a strong-model review.

## Proof rules
- Output beats claims: query + EXPLAIN output, test run output, `docker` command output, accepted solution code in the repo.
- Drills use the OmniCore stack (Postgres in compose, `frontend/angular`, existing Dockerfiles). Work in `docs/learning/labs/core/` or a branch; commit what you did.
- AI help is allowed to learn, not to answer the grill: the mentor asks you to redo a variation without help. Cannot redo = level stays.
- Dates are estimates. Lessons, not hours. Minimum session: 10 minutes of cold recall.

## Skills
### SQ: SQL (Postgres)
| ID | Skill | Drill on OmniCore |
|---|---|---|
| SQ1 | SELECT, WHERE, ORDER BY, LIMIT, NULL logic (three-valued) | Query the Auth/User tables in compose Postgres; explain `= NULL` vs `IS NULL` |
| SQ2 | INNER/LEFT/RIGHT/FULL joins and when each loses rows | Join users to roles/tokens; predict row counts before running |
| SQ3 | GROUP BY, HAVING, aggregates, COUNT(*) vs COUNT(col) | Logins per tenant per day |
| SQ4 | Subqueries and CTEs, correlated vs uncorrelated | Rewrite a subquery as a CTE and back |
| SQ5 | Window functions (ROW_NUMBER, RANK, LAG, SUM OVER) | Latest token per user; running totals |
| SQ6 | Schema design: keys, constraints, normalisation to 3NF, when to denormalise | Review an existing EF-generated table; propose one change |
| SQ7 | Indexes: B-tree, composite order, covering, partial; cost of writes | Seed 100k+ rows, add a composite index, show before/after |
| SQ8 | Reading EXPLAIN (ANALYZE, BUFFERS): seq vs index scan, row estimates | Explain a slow query line by line |
| SQ9 | Transactions, ACID, isolation levels, locks, deadlocks | Two psql sessions: reproduce a lost update and a deadlock |
| SQ10 | Migrations and safe changes (add column, backfill, no-downtime) | Read one EF migration; write the raw SQL it runs |

### NG: Angular (`frontend/angular`)
| ID | Skill | Drill |
|---|---|---|
| NG1 | Project structure, standalone components, `app.config.ts`, routing | Add a lazy route under `features/` |
| NG2 | Templates: control flow (`@if`, `@for`), bindings, pipes | Build a list view with empty/loading/error states |
| NG3 | Signals (`signal`, `computed`, `effect`) and when RxJS is still right | Convert a RxJS state to signals and explain the trade-off |
| NG4 | Services and DI, `inject()`, provider scope | Extract API access into a service |
| NG5 | HttpClient, typed responses, interceptors (auth header, errors) | Call the gateway `/api/v1/...`; handle 401 and 5xx |
| NG6 | Reactive forms, typed forms, validation | Login/profile form with async validator |
| NG7 | Route guards, resolvers, auth flow with the token model (ADR 0003) | Guard a route by role |
| NG8 | Component communication: input/output/model, content projection | Build a reusable table component |
| NG9 | Tests: component + service with the project's runner (vitest via `ng test`) | Cover NG2/NG5 work, run `npm test` |
| NG10 | Build, lint, bundle size, change detection basics | `npm run build`, read the budget output, fix one warning |

### DK: Docker
| ID | Skill | Drill |
|---|---|---|
| DK1 | Image vs container, layers, cache order | Reorder a Dockerfile to fix cache misses; show the build output |
| DK2 | Write a Dockerfile from scratch (non-root, pinned tag, `.dockerignore`) | Containerise a tiny service without copying an existing file |
| DK3 | Multi-stage builds and image size | Compare sizes before/after; explain each stage |
| DK4 | Networks, DNS between containers, published vs exposed ports | Explain how the gateway reaches `web:3000` |
| DK5 | Volumes vs bind mounts, data persistence | Show Postgres data survives `down` but not `down -v` |
| DK6 | Compose: services, profiles, `depends_on` + healthchecks, env/secrets | Read `docker-compose*.yml`; add a profile for a new service |
| DK7 | Debugging: logs, exec, inspect, exit codes (137, 1), restart policies | Break a container on purpose, diagnose it from output |
| DK8 | Security basics: non-root, no secrets in layers, minimal base, scan | Find one issue in an existing Dockerfile and fix it |
| DK9 | CI: build and cache in GitHub Actions, tags and registries | Read `.github/workflows`; explain the `infra-config` job |
| DK10 | Gateway/reverse proxy basics (nginx) | Explain the lazy-resolver pattern in `nginx.conf` |

### DS: DSA (C#, 2-3 problems per week, complexity stated every time)
| ID | Skill | Drill |
|---|---|---|
| DS1 | Big-O for time and space, how to state it | For each solved problem, write both complexities |
| DS2 | Arrays and strings, hash map/set (two-sum class) | 5 problems |
| DS3 | Two pointers, sliding window | 5 problems |
| DS4 | Stack, queue, monotonic stack | 4 problems |
| DS5 | Sorting, binary search (including on answer) | 4 problems + write binary search with no off-by-one |
| DS6 | Recursion and backtracking | 4 problems |
| DS7 | Linked lists and trees (traversals, BST) | 5 problems |
| DS8 | Graphs: BFS/DFS, grid problems | 5 problems |
| DS9 | Heap/priority queue, intro to dynamic programming | 4 problems |

## Order (owner agreed, 2026-12-12)
1. **SQL** to a solid level (SQ1-SQ5, then SQ7-SQ8 on the 100k row table). 2. **Docker** (DK2, DK3, DK6 first). 3. **Angular** after that. DSA runs alongside in small weekly slices. **AZ-900** is the cert plus, not the main goal.
Priority: SQL and Docker must be comfortable for a .NET junior role before the rest. "Comfortable" is judged by the mentor against the bar above, not self-rated. A1-A3 notes still come first if there is a clash.

## Mentor mode for these tracks
Same loop: cold recall, one chunk, one drill, three lines in your own words, then the grill (include a trap). For code tracks the mentor asks you to write or change code live, not only to explain. Corrections end with a doc pointer (official docs page name; never an invented URL).

# Delegation: Claude or the OpenCode junior?

Claude decides, per task, whether to do it or hand it to OpenCode, and takes over when the junior fails. The aim is
throughput: the junior (free model) takes routine work in parallel, Claude keeps the risky and cross-cutting work.
Mechanics of starting the junior: [opencode.md](opencode.md). Workflow: [workflow.md](workflow.md).

## The rule
Delegate only when **expected junior cost (brief + review + chance of redo) is lower than doing it myself**.
Writing the brief and reading every line of the result is not free; a vague task costs more delegated than done.

## Step 1: hard no (Claude does it, no scoring)
- Touches auth, tokens, tenancy, EF migrations or schema, secrets, prod compose, `.github/`, `CLAUDE.md`, or needs an ADR.
- New service, new dependency, rename, anything cross-cutting or whose design is not decided yet.
- Needs the .NET build to iterate (unbuilt, many CI round trips) in an area with no existing pattern to copy.
- Paths the guard rejects (spaces, quotes) or more than ~40 files / ~1500 changed lines.

## Step 2: score the rest (0-2 each)
| Factor | 0 | 1 | 2 |
|---|---|---|---|
| Spec | needs a decision from me | clear goal, files unnamed | files and "done" nameable now |
| Pattern | none in repo | similar one exists | copy of an existing one |
| Size | over 15 files | 5-15 files | under 5 files |
| Verifiable | only by reading | unit tests | tests or lint/typecheck decide it |
| Blast radius | shared or runtime code | one service | docs, tests, one leaf feature |

- **8-10: delegate.** **5-7: delegate only if I can start it in parallel with my own work and a failure costs nothing; otherwise do it.** **0-4: do it.**
- Rough effort tags in the brief: **S** under 30 min of mine, **M** about an hour, **L** more. Never delegate L; split it into S pieces that each score 8+.

## Good and bad junior tasks here
| Good | Bad |
|---|---|
| handler/unit tests for existing behaviour; event or endpoint catalogue docs; README sync with code; reserved-name style validators that copy one; lint/typecheck-gated web components copying a sibling | auth or tenant logic; migrations; BFF host (`OmniCore.Bff`, unbuilt .NET with no pattern); Shared pipeline changes; anything needing design judgement |

## Brief checklist (the junior gets only this)
Plan link or one-paragraph problem; role; named files and the file to copy; definition of done; checks that must pass; protected paths; "stop and report instead of guessing".

## Escalation ladder
1. **Attempt 1** with the brief above.
2. Outcome decides the next step:
   | Outcome | Cause | Action |
   |---|---|---|
   | guard refusal or validate failure | limit (paths, size, forbidden file) | Claude does it, or splits it once if a split is obvious |
   | CI red on its branch, fix is small and local | junior slip | Claude fixes on the branch, counts as success with a note |
   | review rejects, but the diff is mostly right | thin spec | one retry **only** with a narrowed brief naming the defects |
   | review rejects, wrong approach or hallucinated APIs | model limit | Claude does it; do not retry |
   | no result or timeout | limit or outage | Claude does it |
3. **Never more than one retry.** Review time already spent is the budget; after two failures on a task type, add it to "Bad" above.
4. Claude reads the whole diff either way; green CI alone never merges (see [opencode.md](opencode.md)).

## Keeping score
After each delegated task add a row below (and one changelog line when merged). If a task type fails twice, move it to
the hard-no list; if a type succeeds three times, loosen its score threshold by one.

| Date | Task | Score | Result | Claude's time saved or lost |
|---|---|---|---|---|
| 2026-11-24 | event catalogue docs | n/a | merged | saved |
| 2026-11-24 | reserved usernames + tests | n/a | merged, CI green | saved |
| 2026-11-25 | web theme (issue #4) | n/a | guard refused `(app)` path; Claude did it 2026-11-26, guard fixed | lost (one round trip) |

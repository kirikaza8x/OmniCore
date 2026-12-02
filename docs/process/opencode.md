# OpenCode junior developer

Design and reasons: [ADR 0007](../decisions/0007-opencode-junior-agent.md). Status: **in use.** First real runs 2026-11-24 (two succeeded: event catalogue docs, reserved usernames); both reviewed and merged. Branches are pushed with a compare link rather than a draft PR unless the repo setting "Allow GitHub Actions to create and approve pull requests" is on.
GitHub Copilot was tried and removed 2026-11-25 (never ran: assignment needs a UI click the sandbox cannot make); [ADR 0008](../decisions/0008-copilot-junior-agent.md) is superseded.

## Use it
1. One-time: `.github/workflows/opencode.yml` must be on `main` (GitHub only runs `issue_comment` and lists "Run workflow" from the default branch). In Settings > Actions > General enable "Allow GitHub Actions to create and approve pull requests". No secrets are needed. **Branch:** an issue comment (`/oc ...`) checks out and opens its draft PR against `develop` (`OPENCODE_BASE_BRANCH` in the workflow); Run workflow uses the branch chosen in the dropdown. When the workflow file changes, push the same change to `main` too, since GitHub reads the trigger from there.
2. Actions > opencode > Run workflow: pick a role, write the task (name the files, say what "done" is). For non-trivial work, point it at the plan in `docs/plans/`; the roles refuse to invent scope without one. Or comment on an **issue**: `/oc tests: add handler tests for Logout in Auth.Application.Tests` (role optional, default `implement`). Claude uses the issue-comment route; see [Claude-to-OpenCode handoff](#claude-to-opencode-handoff).
3. Result: a **draft PR** on branch `opencode/<role>-<task-slug>-<run id>` (e.g. `opencode/implement-reserved-usernames-4538...`, so the name says what it is for) (labels `opencode`, `needs-review`) with the agent's report, the automatic check results and a review checklist; `backend.yml` (and `frontend.yml` if the web client changed) start on the branch. Read-only roles post their findings in the run summary / issue instead.
4. Review the diff line by line. CI is checked once, not polled. Merge or close after that, and never merge on green CI alone. See [ci-cd.md](ci-cd.md).

## Roles
| Role | Edits? | Good for |
|---|---|---|
| `implement` | yes | small, well-specified fixes that copy an existing pattern |
| `tests` | yes (tests only) | tests for existing behaviour; real bugs it finds are reported, not fixed |
| `docs` | yes (docs only) | bringing READMEs/`docs/**/*.md` in line with the code |
| `review` | no | first-pass review of named code; findings with file and failing input |
| `repo-scan` | no | hygiene sweep (missing `RequireAuthorization`, TODOs, stray secrets), compared with `docs/planning/repo-check.md` |

When to use it and what happens on failure: [delegation.md](delegation.md).

Not for: design decisions, schema or token changes, new services, anything touching auth or secrets. Those stay with the senior session.

## What it can and cannot do
- The agent job has a read-only token and no secrets, and OpenCode runs with `.github/opencode/ci.json`: web fetch denied, shell limited to read commands plus `dotnet restore|build|test` and `npm ci|run lint|run typecheck|test`, no sharing, no auto-update.
- `guard.sh` rejects patches that touch `.github/`, `opencode.json`, `CLAUDE.md`, env files/keys, the prod compose file; that exceed 40 files / 1500 lines; delete or skip tests; add secret-looking text.
- `validate.sh` builds the solution and runs the unit tests (and lint/typecheck/test for `frontend/web`) before anything is published.
- Failure of any step publishes nothing and says why (run summary, and the issue). Other workflows are unaffected.

## Configuration
| What | Where |
|---|---|
| OpenCode version | `OPENCODE_VERSION` in the workflow (pinned; bump deliberately) |
| Models | repo variable `OPENCODE_MODELS` (comma list, first usable wins), else `DEFAULT_MODELS` in the workflow. `opencode models opencode` lists the current free ids; the free list changes, so expect to edit it |
| Role prompts | `.github/opencode/roles/*.md` (`_common.md` applies to all) |
| Permissions | `.github/opencode/ci.json` (edit roles), `ci-readonly.json` (read-only roles) |
| Limits and protected paths | top of `.github/opencode/guard.sh` |

Free models may retain or train on what they see (see the provider notes for each model); this repo is public, but do not
put anything private in a task.

## Local checks
`bash .github/opencode/guard.sh <role>` works in any git checkout (set `OC_OUT` to a directory outside the repo). `actionlint` the workflow after edits.

## Claude-to-OpenCode handoff

OpenCode does not listen to Claude's chat session. Claude hands off work through GitHub:

1. Write and push the plan in `docs/plans/NNNN-short-title.md`. The agent refuses non-trivial work without a plan.
2. Create one issue containing the plan link, role, scope, named files, definition of done, checks and protected paths.
3. Start the agent. One agent owns one task.
4. Stop. The agent returns a branch (or draft PR). The human reviews it; CI is checked as in [ci-cd.md](ci-cd.md).

Start OpenCode from the issue with `/oc implement: task` or `/oc tests: task`. The comment author must be an OWNER,
MEMBER or COLLABORATOR. Manual `Actions > opencode > Run workflow` is the fallback.

OpenCode works on `develop` (`OPENCODE_BASE_BRANCH`): that is where the current code is; `main` only gets the agent files and releases.

## Known limit of the patch guard
The guard allows letters, digits and `. _ / @ + # ( ) -` in changed paths, so Next.js route groups such as `(app)` pass (2026-11-26; issue #4 was refused on 2026-11-25 before this). Spaces, quotes and other odd characters are still rejected as "unusual file names"; do those tasks by hand.

## Done-notification (no waiting)
1. The `notify` job comments on the issue when the run ends (draft opened, report, or why nothing was produced).
2. `.github/workflows/opencode-ci-report.yml` runs when `backend`/`frontend` finish on an `opencode/**` branch, reads the `OpenCode-Issue: #N` trailer of the branch head commit and comments "CI <result>, ready for review" on that issue (label `ready-for-review` on success, `ci-failed` otherwise).
3. GitHub emails/pushes the owner for those comments natively. A Claude session cannot be woken by a workflow: Claude looks at issue comments / branches once at the next natural point (CI mode `auto`), never in a poll loop.
Like `opencode.yml`, the report workflow only fires once it exists on `main`.

## Branch hygiene
`.github/workflows/branch-cleanup.yml` runs Mondays (and by hand, dry-run by default). It deletes branches already merged into `develop` or `main` and unmerged `opencode/**` branches older than 14 days with no open PR; `develop`, `main`, protected branches and anything with an open PR are never touched, other unmerged branches are only listed. Tip: also tick "Automatically delete head branches" in repo settings. Like the other scheduled workflows it needs to be on `main`.

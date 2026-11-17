---
id: TASK-419
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: []
pr: null
github-issue: null
jira-key: null
---

# Re-check STORY-009's premise — the Framework root is git-tracked now

## Context

**Found while planning TASK-059** (2026-11-17). STORY-009's `## Behaviour` opens on *"`C:\Source\Birko\Framework`
breaks it: the root is **not git-tracked at all**, and it contains **177 nested git repositories**"*, and its
model options argue from that (the Aggregate option's cost is *"the root is untracked, so the layer would be
unversioned unless the root becomes a repo"*; the last bullet forbids silently `git init`-ing it).

On disk now: `C:\Source\Birko\Framework` has its own `.git` (`git -c safe.directory=* -C C:\Source\Birko\Framework
rev-parse --show-toplevel` returns `C:/Source/Birko/Framework`), a remote, ~4939 commits and a clean tree. The
lifecycle layer lives in its `Birko.Framework\` subfolder (`tasks/.config.yml`, `docs/BRIEF.md`, `docs/adr/`),
whose git toplevel is the parent folder. The member count (177) and whether those members are still nested
repos, submodules or plain folders have not been re-measured.

**Measured 2026-11-17 by the Framework repo's own session (read-only, Git Bash from `C:\Source\Birko\Framework`)** —
evidence for criterion 1, to be re-confirmed when this task is picked:

| Fact | Command → result |
|---|---|
| The root is one repo | `git rev-parse --show-toplevel` → `C:/Source/Birko/Framework`; `origin` = `Birko-Framework/Birko.Framework`; `git rev-list --count HEAD` → 4939; `git status --porcelain \| wc -l` → 0 |
| **No nested repos** | `find . -mindepth 2 -name .git -not -path '*/node_modules/*'` → 0 dirs, 0 files; no `.gitmodules`; `git ls-files --stage \| grep -c ^160000` → 0 |
| Members are plain tracked folders | 198 top-level folders; samples `Birko.Data.Core` (28 files), `tests/Birko.Data.Core.Tests` (14), `Birko.Framework` (1063) are tracked, none ignored |
| Layer location | root has none of `tasks/.config.yml`, `CLAUDE.md`, `docs/*`; `Birko.Framework\` has `tasks/.config.yml`, `CLAUDE.md`, `docs/BRIEF.md`, `docs/features/`, `docs/specs/`, `docs/adr/` (no `docs/glossary.md`, deliberately lazy) |
| Sibling bucket | the `Birko.Web.*` libs are **not** under this root — a separate repo at `C:\Source\Birko\Web` |
| The guide's own statement | `Birko.Framework/CLAUDE.md`: *"The framework lives in **one git repo** … this directory (`Birko.Framework/`) is its **aggregator**"* and *"All tasks live in this directory's `tasks/`"* |

So the "177 nested git repositories" premise is gone too, not only "untracked": the Framework is now a **monorepo with
its layer in a subfolder**, which is a different shape from the one STORY-009 describes. The walk-up-to-`.git` rule
lands at the root, where there is no `tasks/`; it is the guide's override (and `tasks/.config.yml` being found first
when walking up from inside `Birko.Framework\`) that puts tasks in the subfolder. The polyrepo case may still exist
elsewhere — `C:\Source\Birko\` holding `Framework` and `Web` as siblings — and that is for criterion 3 to weigh.

The story's undecided model question (aggregate / per-member / hybrid) rests on the stale premise, so it may no
longer be the question — or may now have a different answer, since "the root becomes a repo" has happened.

## Acceptance criteria

- [ ] The Framework root's current shape is measured from disk and recorded here: whether the root is a repo (`git rev-parse --show-toplevel`), how many nested `.git` folders sit under it, and where the lifecycle layer lives
- [ ] STORY-009's `## Behaviour` premise is rewritten to match that measurement, with the date measured
- [ ] Each of STORY-009's model options (Aggregate, Per-member, Hybrid) is re-read against the new premise, and the story says whether the model question still stands as written, changed, or is settled
- [ ] Any `[[link]]` or claim elsewhere in `skills/` that repeats the "untracked root" premise is found by grep and either corrected or named here as still accurate

## Out of scope

- Deciding STORY-009's model — that is the story's grill, not this task's. This task only makes the question rest on current facts.
- Re-running `adopt-project` on Birko.Framework — TASK-059.
- Any change inside `C:\Source\Birko\Framework` — read-only measurement.

## Human test plan

N/A — the change is a measured correction to a story's prose; the measurement commands are recorded on the task and re-runnable, and there is no behaviour for a person to exercise.

## Implementation plan

_Populated by `/tasks plan TASK-419` — leave empty until then._

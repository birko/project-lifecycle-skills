---
id: TASK-419
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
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

- [x] The Framework root's current shape is measured from disk and recorded here: whether the root is a repo (`git rev-parse --show-toplevel`), how many nested `.git` folders sit under it, and where the lifecycle layer lives
- [x] STORY-009's `## Behaviour` premise is rewritten to match that measurement, with the date measured
- [x] Each of STORY-009's model options (Aggregate, Per-member, Hybrid) is re-read against the new premise, and the story says whether the model question still stands as written, changed, or is settled
- [x] Any `[[link]]` or claim elsewhere in `skills/` that repeats the "untracked root" premise is found by grep and either corrected or named here as still accurate

## Out of scope

- Deciding STORY-009's model — that is the story's grill, not this task's. This task only makes the question rest on current facts.
- Re-running `adopt-project` on Birko.Framework — TASK-059.
- Any change inside `C:\Source\Birko\Framework` — read-only measurement.

## Human test plan

N/A — the change is a measured correction to a story's prose; the measurement commands are recorded on the task and re-runnable, and there is no behaviour for a person to exercise.

## Outcome

**Re-measured 2026-11-19, read-only** (Git Bash, `GIT_CONFIG_*` env for `safe.directory=*`; nothing in `C:\Source\Birko` was written):

| Fact | Command → result |
|---|---|
| Framework root is one repo | `git -C C:/Source/Birko/Framework rev-parse --show-toplevel` → `C:/Source/Birko/Framework`; origin `Birko-Framework/Birko.Framework`; `rev-list --count HEAD` → 4944; `status --porcelain \| wc -l` → 0 |
| No nested repos | `find . -mindepth 2 -name .git -not -path '*/node_modules/*' \| wc -l` → 0; no `.gitmodules`; `ls-files --stage \| grep -c ^160000` → 0 |
| Members are plain folders | 199 top-level folders (excluding `.git`) |
| Layer location | root: no `tasks/.config.yml`, `CLAUDE.md` or `docs/`; `Birko.Framework/`: `tasks/.config.yml`, `CLAUDE.md`, `docs/BRIEF.md`, `docs/features/`, `docs/specs/`, `docs/adr/` (no `docs/glossary.md`, lazy) |
| The family above it | `C:\Source\Birko` is not a repo (`rev-parse` fails). `Framework` and `Web` are repos; `Consumers` (17), `Org` (2), `Games`, `Symbio.Clients`, `Symbio.Consumers` (1 each) are plain folders holding repos: 24 repos in all (`find . -mindepth 2 -maxdepth 4 -name .git`) |

The 2026-11-17 measurement (4939 commits, 198 folders) is confirmed. The differences are ordinary growth.

**What changed.** STORY-009's `## Behaviour` premise is rewritten with this measurement and its date, and its user
story no longer cites 177 repos. Each model option is re-read against the new premise (criterion 3):
- **Aggregate** is what Framework already is (one repo, one layer), now supported by TASK-420's option (d). For the
  `C:\Source\Birko` family root it keeps its original cost (untracked, so unversioned).
- **Per-member** is how the family is set up today. Its *no whole picture* cost is partly answered by `--across`.
- **Hybrid** is close to what `--across` computes.

The story now says the model question is **changed, not settled**: answered for Framework, and narrowed for the family
to *does cross-repo work need a tracked home beyond `--across`'s read-only view, and where?* Deciding it stays out
of scope, as this task's Out of scope says.

**Grep (criterion 4).** No file in `skills/` repeats the *untracked root* or *177 nested repos* premise. The hits for
`not git-tracked` (`review-comments`, `roll-changelog`, `verify-conventions`, `verify-intent`) are about a folder with no
git at all when taking a diff, a different subject, and still accurate. The `polyrepo` mentions (`roadmap --across`,
`specs` init and regen, `tasks` collection pass) describe the sibling-family shape, which still exists, so they are
accurate too.

**Human test plan:** N/A, as the task states (a measured correction to prose, with the commands recorded above).

## Implementation plan

Not planned separately: one measurement and one prose rewrite, with the steps fixed by the criteria themselves
(measure, rewrite the premise, re-read the three options, grep).

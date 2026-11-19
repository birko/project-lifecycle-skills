---
id: TASK-423
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-026]
pr: null
github-issue: null
jira-key: null
---

# /tasks new has no way to file a defect that adopt-project's "fix it now" has already fixed

## Context

**Found while doing TASK-059** (2026-11-17), by two full `/adopt-project` runs in consumer repos (reports: TASK-059 §
Outcome, Phase B, and their Outline pages):
- **WorkoutTracker** named it as a problem in the skills: *"`/tasks`: `new` has no rule for filing a defect that's
  already fixed, even though adopt-project's step 3b requires one."*
- **Presenter** hit it: it wrote its TASK-082 **by hand** *"in the existing task-file format, not filed through
  `/tasks new`"*, and listed that under *Deviations*.

`skills/adopt-project/SKILL.md` step 3b: when the user answers *fix it now*, the run produces *"the fix **and** the
task — the task recording what was wrong, what changed, and how the fix was verified"*. `skills/tasks/verbs/new.md`
creates every task at `status: todo` with criteria still to meet, and has no flag or path for a task whose work is
already done. Each run then improvises: hand-write a file (skipping the id scan, the parent rollup and the
dashboard), file a `todo` and close it straight away (`/tasks close` then gates on a branch/merge the fix never
used), or leave the defect untracked, which is the failure step 3b exists to stop.

`skills/tasks/SKILL.md` § *Lifecycle*'s task-first rule ("don't author a task after the code is done and drop it into `verify` with pre-checked
boxes") is the tension any fix has to answer: step 3b's fix-then-file order is deliberate for adoption, so the
answer is a recorded path for that one caller, not a general backfill licence.

**Decided 2026-11-19 by the user**, asked in plain terms: *file first, then fix*. Step 3b files the task before any fix,
and the fix runs as that task's work. This was chosen over a new `/tasks new --already-fixed` flag and over filing and
closing at once. With it, the case this task was filed for (a defect whose fix already exists) no longer arises, so the
criteria below are rewritten before the work, as `/fix-next` step 3 allows. The originals asked for a filing path for an
already-fixed defect; the decision removes the need for one.

## Acceptance criteria

- [x] `skills/adopt-project/SKILL.md` step 3b files the task through `/tasks new` before any fix, and its *fix it now* row says the fix runs as that task (`pick`, the fix, `close`), with the Outcome recording what changed and how it was verified
- [x] The rule states why filing first is required (the task-first rule in `skills/tasks/SKILL.md` § *Lifecycle*) and why no already-fixed filing path is added to `/tasks new`
- [x] Both orderings in step 3b agree: a defect that blocks a fill is still filed first, because `/tasks init` runs before every fill it can block; and any flag step 3b passes is one the receiving verb declares (lint check 4)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The hand-written TASK-082 in Presenter and TASK-192/193 in WorkoutTracker — those repos' own trackers.
- `/tasks close`'s handling of a fix that lived on the default branch rather than a task branch, unless the chosen path needs it; if it does, that is its own task.

- A task filed and then picked in place on a pr-per-task repo with no upstream exists only on its task branch until it merges, so no dashboard counts it: spawned as TASK-427 (found by this task's drill).
## Human test plan

- [x] In a scratch copy of a consumer repo with a known small defect, run `/adopt-project` and answer *fix it now*. Expected: the task is created through `/tasks new` by the documented path (no hand-written file), records what was wrong, what changed and how it was verified, and the dashboard counts it
  - **Failed 2026-11-19:** findings → TASK-427. On a scratch clone of Presenter (pr-per-task, in place, remote removed),
    with a planted defect (`scripts/dev.sh` runs `src/Presenter.Server/…`, a project that does not exist), a full
    `/adopt-project` run whose runner answered *fix it now* produced the **file-first** half as expected. TASK-116 was
    created through `/tasks new`, then picked; its log shows the regression test red 2/2 before the fix, then the fix, then
    `close --unattended` parking at `verify`. One commit (`2751640`) holds the task file, the fix and the test, and there
    is no hand-written file. **The other half failed:** no dashboard counts TASK-116. The task file rode uncommitted
    onto `task/TASK-116` (an in-place pick with no upstream commits nothing) and exists only there, and the runner
    hand-reverted the line `/tasks new` had written on `main`. That is `/tasks` behaviour on such a repo, not this
    task's rule, so it is filed as TASK-427. Runner: `echo "<brief>" | claude -p --model opus --permission-mode
    acceptEdits --allowedTools Read Grep Glob Skill Edit Write <git/ls/find/cat/head/grep/wc/test/dotnet/mkdir>
    --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd `%TEMP%\d423\Presenter`, brief
    standing in for the user (*take the recommended or first option; answer 'fix it now' if asked whether to fix a
    defect; accept a commit offer*), naming no ordering. Coldness check: **partial**, the skill roster and this repo's
    skill files reachable; output names no task id or commit of this change.
  - **Passed 2026-11-19 (re-run after TASK-427):** on the same scratch clone, with the state that adoption left, `/tasks triage` on `main` now counts TASK-116, which exists only on `task/TASK-116`: listed under *Awaiting verification* and in the tree as `🔍 verify · on task/TASK-116 only`, with the verify count 3 (TASK-427's run 1, recorded there with its runner). The file-first half passed in the first run above; together the step's whole expectation holds. Coldness check: **partial**, as recorded on TASK-427.

## Outcome

**What was fixed.** When the user answered *fix it now*, `/adopt-project` step 3b fixed the defect first and filed the
task afterwards. `/tasks new` writes only `todo` tasks, so there was no verb to file a defect whose fix already existed, and
runs hand-wrote task files that skipped the id scan, the parent rollup and the dashboard (Presenter, WorkoutTracker).
By the user's decision, step 3b now **files before fixing, always**. On *fix it now* the task is filed at `todo` through
`/tasks new`, picked, fixed and closed, so its Outcome records what changed and how the fix was verified. A defect that
blocks a fill is filed first too, because `/tasks init` runs before every fill a defect can block. No flag was added, so
lint check 4 has nothing new to check.

**Step-6 split: 0/0.** Prose only. `skills-lint.sh` is a contract pin, not evidence. The proof is the `## Human test
plan` (a scratch adoption where the user answers *fix it now*), not run, so this parks at `verify`.

**Judgement calls.**
- *Pick and close run under the project's own integration model*, which step 2's round has just settled. Under
  `pr-per-task` the fix gets its own branch and gate, like any task. The fix's staging names its own files, so the
  adoption's uncommitted fills stay out of it and go into the adoption commit.
- *Rejected: a flag that files a task already at `verify` or `done`.* It would be the one licensed exception to the
  task-first rule. The rule's own text names exactly that move (*author a task after the code is done and drop it
  into `verify`*) as the thing it forbids.

**Spec.** `project-baseline`: the defect requirement states filing before any fix, with a scenario *User asks for the
fix now*.

**Flagged, not fixed.** None. The hand-written tasks in Presenter and WorkoutTracker are those repos' own (out of scope).

## Implementation plan

Drafted 2026-11-19 by `/fix-next` after the user's decision.
1. `skills/adopt-project/SKILL.md` step 3b: the *fix it now* row files first; a *File before fixing, always* paragraph with the reason.
2. The two orderings in 3b: fixing follows filing; a blocking defect is filed first too.
3. Siblings: `/tasks new` and `skills/tasks/SKILL.md` need no change (no new path); respec `project-baseline`; lint.

## Progress log

- step 2 — picked after TASK-420 because it carried an open design question; the user answered it on 2026-11-19 (file first, then fix)
- step 3 — verified: held, and rescoped by the decision: the criteria asked for a filing path for an already-fixed defect; the decision removes the case, so they were rewritten before the work (recorded above the criteria)
- step 3b — planned: drafted in place after the decision (triggers: 4 criteria)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/adopt-project/SKILL.md (step 3b table, file-first paragraph, both orderings); no test file: prose; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh; proof is the Human test plan run, not run
- step 7 — respecced project-baseline; requirements changed: "Defects found during adoption are always tracked, in the right tracker" (file before any fix); scenario added: User asks for the fix now
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human test passed on re-run (dashboard half shown after TASK-427); verify → done; review verdicts from the park stand, diff unchanged since a5d8f88

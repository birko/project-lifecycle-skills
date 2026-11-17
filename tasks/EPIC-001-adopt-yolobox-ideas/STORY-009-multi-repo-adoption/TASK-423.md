---
id: TASK-423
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

## Acceptance criteria

- [ ] `skills/tasks/verbs/new.md` (or a verb it names) states how a caller files a defect whose fix already exists: the status it is written at, how its criteria and `## Human test plan` read, and where *what changed* and *how it was verified* go
- [ ] The path names who may use it (`adopt-project` step 3b's *fix it now*) and why that is not the after-the-fact authoring `skills/tasks/SKILL.md` § *Lifecycle* forbids
- [ ] `skills/adopt-project/SKILL.md` step 3b points at that path by name, and any flag it passes is one the receiving verb declares (lint check 4)
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The hand-written TASK-082 in Presenter and TASK-192/193 in WorkoutTracker — those repos' own trackers.
- `/tasks close`'s handling of a fix that lived on the default branch rather than a task branch, unless the chosen path needs it; if it does, that is its own task.

## Human test plan

- [ ] In a scratch copy of a consumer repo with a known small defect, run `/adopt-project` and answer *fix it now*. Expected: the task is created through `/tasks new` by the documented path (no hand-written file), records what was wrong, what changed and how it was verified, and the dashboard counts it

## Implementation plan

_Populated by `/tasks plan TASK-423` — leave empty until then._

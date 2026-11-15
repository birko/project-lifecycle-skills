---
id: TASK-388
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P1
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-S4, CR-1115-S5, CR-1115-P1]
pr: null
github-issue: null
jira-key: null
---

# TASK-001's story edges: two readers treat only `done` as satisfied, and a story's wait is promised to its first task by nothing

## Context

From the independent review (EPIC-011), all from TASK-001.
- **S4** `slicing.md` says a task waiting on a story waits until it is `done` **or** `cancelled`, as `audit` and
  `init` already read it; `fix-next/SKILL.md:119` and `pick.md:575` still say `done` only, so a task depending on a
  cancelled story leaves the `/fix-next` pool for good.
- **S5** `tasks/verbs/init.md:134` writes a blocked reason from *"its `depends-on` tasks"*, with no word on story ids.
- **P1** `new.md` steps 8 and 13 tell the user a new story's wait *"its first task will carry `depends-on: [<id>]`"*,
  but nothing reads the story's `Waits on STORY-NNN.` line when that task is created; the same paragraph also gives an
  epic a wait, which `slicing.md` never defines.

## Acceptance criteria

- [ ] `fix-next` and `pick` read `cancelled` as satisfied, as `slicing.md` says
- [ ] `init`'s blocked-reason row covers story ids
- [ ] Either `new` copies a story's recorded wait onto the story's first task, or the promise is removed and the wait
      is recorded somewhere a reader acts on; the epic case is stated or removed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: create a story with a stated wait, then its first task, with `/tasks new`. Expected: the task's
      `depends-on` carries the wait, or the confirmation no longer promises it

## Implementation plan

_Populated by `/tasks plan TASK-388` — leave empty until then._

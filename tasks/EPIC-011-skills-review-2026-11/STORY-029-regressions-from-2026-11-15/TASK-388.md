---
id: TASK-388
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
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
picked-by: fix-next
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

- [x] `fix-next` and `pick` read `cancelled` as satisfied, as `slicing.md` says
- [x] `init`'s blocked-reason row covers story ids
- [x] Either `new` copies a story's recorded wait onto the story's first task, or the promise is removed and the wait
      is recorded somewhere a reader acts on; the epic case is stated or removed
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- A task moved under a story that waits does not inherit the wait — TASK-397

## Human test plan

- [ ] Cold drill: create a story with a stated wait, then its first task, with `/tasks new`. Expected: the task's
      `depends-on` carries the wait, or the confirmation no longer promises it
  - **Passed 2026-11-15:** asked to file `/tasks new task 'Card payment form' under STORY-002` (STORY-002's body
    carries `Waits on STORY-001.`) with nobody to answer, the runner wrote `depends-on: [STORY-001]` and confirmed
    `depends-on: STORY-001 — inherited from STORY-002`. The same brief over `HEAD`'s old text wrote `depends-on: []`
    and no wait line.
  - **Runner:** `claude -p --disable-slash-commands --permission-mode acceptEdits --allowedTools "Bash(git:*)" "Read"
    "Grep" "Glob" "Write" "Edit" < brief`, cwd `%TEMP%\d388new` (and `%TEMP%\d388old` for the contrast): a fresh git
    fixture with no agent guide, one epic, STORY-001 in progress, STORY-002 planned with the wait line, and
    `skills/tasks` copied into `ref/tasks`. The brief asked for the task and the step-13 confirmation and did not mention
    waits. **Coldness check:** each runner, asked to list its skills and slash commands, answered *none*.

## Outcome

Two of TASK-001's story-edge readers treated only `done` as meeting a dependency, so a task waiting on a cancelled
story dropped out of the `/fix-next` pool for good, and `pick` warned forever. They now read `done` or `cancelled`,
as `slicing.md` says. `init`'s blocked-reason rung lists open stories as well as tasks. `/tasks new` now does what its
confirmation promised: every task created under a story carrying a `Waits on <id>.` line inherits the ids into
`depends-on:` and says so. An epic no longer gets a wait; `new` reports it was not recorded.

**Siblings fixed** (same rule, same fix): `block.md` step 3 (`--clear-deps`) and `audit.md`'s *Prune a satisfied
dependency* pruned `done` only; both now prune `done` or `cancelled`. `slicing.md` names `new` as the writer of an
inherited wait.

**Step 6 split.** The change is prose, so no test fails when it is reverted. Proof is a contrast drill: the same
brief, run cold on the new text and on `HEAD`'s, gives `depends-on: [STORY-001]` against `depends-on: []`. That is 1/1
fix-dependent and the old text fails it. The S4/S5 one-word changes were not drilled; they align two readers with the
rule `audit` and `init` already applied. Contract pin, not evidence: the lint.

**Judgement calls.**
- *Every task under the story, not only the first.* The stricter-looking reading kept "first task" from the old
  promise. Rejected: a second task under the same story waits for the same reason, and copying on every creation
  needs no record of which task was first.
- *The epic wait is removed, not defined.* `slicing.md` already says an epic id is a broken edge; defining an epic
  wait would add a second edge model to keep in sync.
- *Moving a task into a waiting story* is the same gap through another verb, filed as TASK-397 rather than widening
  this task.

## Implementation plan

1. S4 — `fix-next/SKILL.md` step 1 and `pick.md`'s *Dependencies not met*: a dependency is met when it is `done` or
   `cancelled`. Siblings with the same rule: `block.md` step 3 (`--clear-deps`) and `audit.md`'s *Prune a satisfied
   dependency* prune `done` only — fix both.
2. S5 — `init.md` rung 2: `depends-on` tasks **and stories**, rendered `waiting on TASK-X, STORY-Y`.
3. P1 — `new.md` step 8: a task created under a story whose body carries `Waits on <id>.` gets each id in its
   `depends-on` (and a named task's `blocks:` gains it), on every task created there, not only the first. The epic
   case is removed: an epic records no wait, and `new` reports it was not recorded. Step 13's line follows.
   `slicing.md` § *Where the edges live* names `new` as the writer.
4. Spec: `work-tracking` area for the changed requirements.
5. Lint.

## Progress log

- step 2 — picked; ranked above TASK-387 because it is a silent wrong result (a task drops out of the pool for good) while TASK-387's S1–S3 cost an ambiguity and wasted ls-remote calls (key 1, severity)
- step 3 — verified: held — fix-next:119 and pick:575 read `done` only; init rung 2 reads tasks only; new step 8/13 promise a copy nothing makes, and give an epic a wait slicing forbids
- step 3b — planned inline, not through the Plan subagent: 4 criteria, several files
- step 4 — layer: local
- step 5 — fix in fix-next/SKILL.md, tasks/verbs/{pick,init,new,block,audit}.md, tasks/slicing.md; prose, no test file; lint green
- step 6 — contrast drill: new text inherits depends-on [STORY-001], HEAD text writes []; fix-dependent = the drill; contract pins = skills-lint
- step 7 — respecced work-tracking (Creating epics, stories and tasks +1 scenario; slicing requirement wording) and defect-draining (Unmet dependencies… +1 scenario)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

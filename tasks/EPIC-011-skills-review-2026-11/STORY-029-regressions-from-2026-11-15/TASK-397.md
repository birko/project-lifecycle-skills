---
id: TASK-397
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-P1]
pr: null
github-issue: null
jira-key: null
---

# `/tasks move` puts a task under a story that waits, and the task does not inherit the wait

> Spawned from TASK-388 on 2026-11-15.

## Context

TASK-388 made `new` step 8 copy a story's `Waits on <id>.` line into the `depends-on:` of every task created under
that story, and `slicing.md` § *Where the edges live* now says the story's tasks carry its wait. A task can also
arrive under a story through `/tasks move <id> --to STORY-NNN`. `move.md` says nothing about the destination's wait,
so a moved-in task can be picked before the story it should wait on is closed. The same question applies in
reverse: should a task moved **out** of a waiting story drop the inherited id? Nothing records which `depends-on`
ids were inherited.

## Acceptance criteria

- [ ] `move` states what a task moved under a story carrying a `Waits on` line does with that wait, and reports it
- [ ] `move` states what happens to an inherited id when a task leaves such a story, or says why it is kept
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: move a task into a story with a `Waits on STORY-NNN.` line. Expected: the outcome `move` states,
      with its report line. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-397` — leave empty until then._

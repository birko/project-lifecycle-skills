---
id: TASK-429
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: [TASK-428]
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: []
pr: null
github-issue: null
jira-key: null
---

# `depends-on:` and `blocks:` accept another repo's task as `<repo>/TASK-NNN`, resolved read-only through the family root

## Context

STORY-009's decisions (2026-11-19): cross-repo pointers become machine-readable in the two link fields only. Today about 420 task files across the `C:\Source\Birko` family cite another repo's ids in prose, and none in a field, so no verb can see that a task waits on another repo (BardStudio's TASK-005 is blocked on *Birko TASK-672* in its `blocked:` reason alone). Decided: `depends-on:` and `blocks:` accept `<repo>/TASK-NNN`, with `<repo>` the folder holding that repo's `tasks/` (TASK-428). An unmet one counts like a local unmet dependency. A reference whose repo or task cannot be found counts as still waiting and is reported, never as an error and never as satisfied. Prose `blocked:` reasons stay prose, and existing prose references are not swept (only writers switch).

## Acceptance criteria

- [ ] [[tasks]] `slicing.md` § *Where the edges live* states the qualified form, which fields take it, and that it is resolved read-only through the declared family root (TASK-428), never written across
- [ ] Every reader of `depends-on:` (the collection pass's next-up exclusion, `pick`'s unmet-dependency check, `/fix-next` step 1's pool exclusion, `audit`'s `broken-links`, `cycles` and `out-of-order`) treats a qualified id as unmet until that task reads `done` or `cancelled`, and reports an unresolvable one by name
- [ ] A repo with no declared family root reports a qualified id as unresolvable rather than guessing where its siblings live
- [ ] `audit`'s `broken-links` does not flag a qualified id as a dangling local id
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Rewriting the existing prose references (decided: no sweep).
- `blocked:` reasons, which stay prose.

## Human test plan

- [ ] In two scratch sibling repos under one scratch family root, give a task in repo A `depends-on: [B/TASK-001]` while B's TASK-001 is `todo`, and run `/tasks` in A. Expected: A's task is not offered as next work, and the reason names `B/TASK-001`; flip B's task to `done` and it is offered
- [ ] Point a `depends-on:` at `Nowhere/TASK-001`. Expected: one line reports it unresolvable, and the task counts as still waiting

## Implementation plan

_Populated by `/tasks plan TASK-429` — leave empty until then._

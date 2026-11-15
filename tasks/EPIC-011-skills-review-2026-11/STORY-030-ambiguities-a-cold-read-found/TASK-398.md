---
id: TASK-398
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-L20, DRILL-1115-A19]
pr: null
github-issue: null
jira-key: null
---

# `LAYER.md`'s "not a delegation" kinds miss rows that name a verb for an offer, and `adopt-project` calls the Owner column "the list"

> Spawned from TASK-390 on 2026-11-15.

## Context

Two leftovers from TASK-390's cold drills of `skills/new-project/LAYER.md` § *Delegation follows the row*, each
raised by one runner. They are grouped because both are about how a reader tells a delegating row from one that
merely names a verb.
- **L20** (second runner, on the fixed text): the section says *"Two kinds of row are **not** delegations at all"*,
  a verb named only inside a prohibition, or no verb at all. The glossary, ADR and CHANGELOG rows fit neither: they
  name a verb or owner for an **offer** or for ownership while their cells say *leave*. Their cells settle it, but the
  two-kinds list reads as exhaustive.
- **A19** (first runner): `skills/adopt-project/SKILL.md` (around line 28) says *"LAYER.md's **Owner** column is the
  list"*, while TASK-390 made the section say which rows delegate is read off their cells, *"never off a list or a
  count"*. The Owner column also names owners whose rows do not delegate (`new-project`'s seed, `domain`,
  `roll-changelog`).

## Acceptance criteria

- [ ] The section's non-delegation kinds cover a row that names a verb only to offer it or to name its owner, or
      the list says it is not exhaustive and points at the cell
- [ ] `adopt-project`'s sentence about the Owner column says what that column is the list **of**, so it cannot be
      read as the list of delegating rows
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: give a runner `LAYER.md` and `adopt-project/SKILL.md` and ask which rows delegate and whether
      anything contradicts that. Expected: the four delegating rows, with no gap or contradiction raised. Record how
      the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-398` — leave empty until then._

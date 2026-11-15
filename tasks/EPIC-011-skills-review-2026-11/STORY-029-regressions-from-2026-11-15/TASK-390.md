---
id: TASK-390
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
findings: [DRILL-1115-L1, DRILL-1115-L2, DRILL-1115-A3]
pr: null
github-issue: null
jira-key: null
---

# LAYER.md still names two delegating rows, and test files alone are both a working runner and `unknown`

## Context

From the cold reads of `LAYER.md` and `adopt-project` (EPIC-011).
- **L2/A3** `LAYER.md:43` says *"`/tasks init` and `/specs init` are the two rows that work this way today"*, while the
  `docs/features/` row is a delegation (TASK-024) and the test-harness row now delegates with a working runner too
  (TASK-382, which edited the sentence just below and missed this one).
- **L1** the test-harness row says *"any rung present is a working runner"* and, in the same cell, that test files with
  no config, no manifest runner and no step that runs them make the row `unknown`; test files anywhere are themselves a
  rung (`LAYER.md` around 534).

## Acceptance criteria

- [ ] The delegation section names every row that delegates regardless of presence, or points at the rows instead of
      counting them
- [ ] One answer for a repo whose only evidence is test files
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: `/adopt-project` survey on a fixture with test files only. Expected: one state for the harness
      row, and the delegation list is not raised as contradictory

## Implementation plan

_Populated by `/tasks plan TASK-390` — leave empty until then._

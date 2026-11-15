---
id: TASK-392
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-V1]
pr: null
github-issue: null
jira-key: null
---

# `change-review` and `skill-authoring-rules` are stale: TASK-385 and TASK-384 changed their sources unrestamped

## Context

From the cold `/specs verify` (EPIC-011): `change-review` (its source `skills/tasks/verbs/close.md` changed in
`2e5e9cc`, TASK-385) and `skill-authoring-rules` (`skills-lint.sh` and `skills-lint-test.sh` changed after `9fb8237`,
TASK-384). Neither change was checked against the spec text.

## Acceptance criteria

- [ ] Each spec states what its changed source now does (TASK-385's single-branch scope in `change-review` if the gate
      text reaches it; TASK-384's inline-fence rule in `skill-authoring-rules`), or the change is recorded as touching no
      requirement
- [ ] `/specs verify` reports both fresh
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

N/A — verified by `/specs verify` reporting both areas fresh

## Implementation plan

_Populated by `/tasks plan TASK-392` — leave empty until then._

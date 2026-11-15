---
id: TASK-386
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
findings: [DRILL-1115-R1]
pr: null
github-issue: null
jira-key: null
---

# `/specs regen --all` skips an area whose sources have uncommitted edits

## Context

From the cold read of `regen` (EPIC-011), point 1, a regression from TASK-288. `regen` step 3 skips an area that
`verify`'s staleness check reports fresh with an unchanged file list. But `verify.md` says *"Uncommitted source edits
are not counted"*, and `regen`'s own Edge cases call regenerating after editing *"the normal case"*. So `--all` run
after editing code reports exactly the edited areas `already current` and never re-harvests them. Nothing limits the
skip to a re-run after an interruption.

## Acceptance criteria

- [ ] The skip never applies to an area with an uncommitted edit to any of its sources (or to the map)
- [ ] The rule says how a re-run after an interruption is recognised, if the skip stays limited to that case
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: on a fixture whose spec is fresh, edit a source without committing and run `/specs regen --all`.
      Expected: the area is harvested, not reported `already current`. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-386` — leave empty until then._

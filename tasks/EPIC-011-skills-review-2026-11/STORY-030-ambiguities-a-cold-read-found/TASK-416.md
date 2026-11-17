---
id: TASK-416
parent: STORY-030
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
findings: [DRILL-1117-T1]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `init`: no argument says a question was asked and went unanswered, so a front door's unanswered mode or integration is asked again

> Spawned from TASK-396 on 2026-11-17.

## Context

Found by TASK-396's close review and one of its cold readers (`%LOCALAPPDATA%/Temp/drev/layer/report-2r-b.md`, item 3).
Both front doors now say a question their round put and got no answer to "is not put again by `init`; it takes its own
no-answer path" (`skills/new-project/SKILL.md` step 4, `skills/adopt-project/SKILL.md` step 2). But
`skills/tasks/verbs/init.md` has no argument for "asked, unanswered":

- step 2, with no `mode=` and no `.config.yml`, runs the mode-detection flow, which asks the user;
- step 3, with no `integration=`, puts its integration question ("asked, never defaulted").

So the promise cannot hold through any argument `init` accepts: an attended run is asked twice, and the front doors'
"init writes `mode: local # defaulted`" happens only after `init` asks again.

## Acceptance criteria

- [ ] `init` accepts a way to say a question was put and went unanswered (for example `mode=unanswered` /
      `integration=unanswered`), and then takes its own no-answer path without asking: `mode: local  # defaulted — nobody
      was asked`, and `integration:` left absent and reported unresolved
- [ ] new-project and adopt-project pass it when their round's question went unanswered, and their text no longer claims
      a behaviour `init` lacks
- [ ] The cross-skill flag check (lint check 4) passes for the new argument form, and `bash .github/workflows/skills-lint.sh`
      passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Run `/tasks init mode=unanswered integration=unanswered` in a scratch repo with no `tasks/`. Expected: no question is
      put; `.config.yml` reads `mode: local  # defaulted — nobody was asked` and has no `integration:` line; the report
      names integration as unresolved

## Implementation plan

_Populated by `/tasks plan TASK-416` — leave empty until then._

---
id: TASK-415
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-16
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1116-S1]
pr: null
github-issue: null
jira-key: null
---

# `specs` `init`: the adopt-hand-written-specs question has no wording and no answer-less path

> Spawned from TASK-395 on 2026-11-16.

## Context

Found while doing TASK-395 (its plan, point 4): `adopt-project` now hands every delegated verb's own questions to that
verb, "in its wording, taking its own no-answer outcome". `skills/specs/verbs/init.md` § *Edge cases*, *Existing
hand-written specs/docs*, says only "ask whether to adopt them as areas (add frontmatter + map entry) or leave them
outside the map" — a described question with no words and no outcome when nobody answers, which AGENTS.md § *Output /
prose rules* makes not a step. Reached from `/specs init` directly and from `/adopt-project`'s delegation.

## Acceptance criteria

- [ ] The question is stated in its words, with both answers' outcomes
- [ ] Its answer-less path is a reported unresolved state (leave the files outside the map, unchanged, and report them),
      never an adoption nobody chose
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] N/A — a one-question wording fix; the two-reader cold read of `/specs init` that a later task runs covers it

## Implementation plan

_Populated by `/tasks plan TASK-415` — leave empty until then._

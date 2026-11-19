---
id: TASK-430
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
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

# `/adopt-project` asks once for the family root when the survey sees sibling git repos

## Context

STORY-009's decisions (2026-11-19): the family root is a declaration (`siblings.root`, as TASK-428 redefines it), and `/adopt-project` is what writes it, so a dozen configs are not hand-edited into disagreement. It is asked once, when step 1 sees other git repos beside the adopted one under a common parent. With no answer nothing is written and the repo stays standalone.

## Acceptance criteria

- [ ] `skills/new-project/LAYER.md`'s `tasks/` row names `siblings.root` as a declaration its owner reads, probed in step 1 like `integration:`, with the evidence that raises it (sibling git repos under a common parent, found by the walk TASK-428 defines)
- [ ] `skills/adopt-project/SKILL.md` step 2 carries the question word for word (*Is `<parent>` a family of related repos? If so, which folder is the family root?*), its answer-less path (nothing written, reported undeclared), and a dated declination marker so a *no* is not asked again
- [ ] The answer is passed to `/tasks init` (a `siblings-root=` argument the verb declares) rather than written by hand, and lint check 4 passes
- [ ] [[new-project]] is checked for the same case (layer parity) and changed or named as different
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Adopting the real family repos (each repo's own run).

## Human test plan

- [ ] Run `/adopt-project` survey-only in a scratch copy of one family repo placed next to another scratch repo under a scratch parent. Expected: the round lists the family-root question, unasked, in its own words; in a repo with no sibling repos the question does not appear

## Implementation plan

_Populated by `/tasks plan TASK-430` — leave empty until then._

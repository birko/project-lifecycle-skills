---
id: TASK-387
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
findings: [CR-1115-S1, CR-1115-S2, CR-1115-S3, CR-1115-C2]
pr: null
github-issue: null
jira-key: null
---

# TASK-385's meaning of "with an upstream" never reached `pick` step 8, the tasks router, or the unlanded-record checks

## Context

From the independent review (EPIC-011). TASK-385 defined "with an upstream" in `close` step 10 as a remote **and**
`integration: pr-per-task`, and said it holds wherever another verb points at that step. Siblings still use the old
rule:
- **S1** `skills/tasks/verbs/pick.md` step 8 says *"The rule is close.md step 10's"*, yet its table row defines an
  upstream as `@{upstream}` succeeding, so on a single-branch repo with a remote two rows match.
- **S2** `skills/tasks/SKILL.md` (around line 431) states unconditionally that with an upstream nothing is committed on
  the local default branch.
- **S3** the unlanded-record check (`tasks/SKILL.md` around 615, `new.md:226`, `move.md:55`, `close.md:242`) still runs on
  `@{upstream}` alone, making useless `git ls-remote` calls under single-branch.
- **C2** `AGENTS.md`'s bullet title still reads *"Whether there is an upstream is derived, not declared"* above the
  sentence TASK-385 added saying the rules also read the declared `integration:`.

## Acceptance criteria

- [ ] Every site that gates on an upstream either points at `close` step 10's definition or states it, and none
      defines it as `@{upstream}` alone
- [ ] The AGENTS.md bullet's title agrees with its body
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: `/tasks pick` then `/tasks close` on a single-branch fixture with a bare local remote. Expected:
      the dashboard is regenerated and committed on `main`, and no `record/` check or branch appears

## Implementation plan

_Populated by `/tasks plan TASK-387` — leave empty until then._

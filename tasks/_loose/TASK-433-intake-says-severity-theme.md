---
id: TASK-433
parent: null
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-031]
pr: null
github-issue: null
jira-key: null
---

# `/tasks intake` opens by saying STORYs are grouped by severity theme, while its own ladder groups by subject

## Context

Found while doing TASK-432 (the README rewrite), when an audit of the `tasks` skill compared the router with the
verb file.

- `skills/tasks/verbs/intake.md` line 4 says intake files *"STORYs by severity theme"*.
- The same file's theme ladder (around lines 141–165) groups by **subject**: security-tenancy,
  correctness-invariants, data-integrity, contract-drift, performance, reuse-dead-code, docs-i18n-coverage. Severity
  sets a task's **priority** instead (around lines 171–173).
- The router, `skills/tasks/SKILL.md` line 24, says *"STORYs by subject theme"*, and `SKILL.md` line 631 calls it
  `intake`'s subject ladder.

An agent that reads only the opening of `intake.md` may group a pass by severity, producing stories whose `theme:`
slugs don't match the ladder that `fix-next` reads as tie-break key 6.

## Acceptance criteria

- [x] `intake.md`'s opening paragraph describes the stories as grouped by subject theme, consistent with its ladder and
      the router.
- [x] A grep for "severity theme" across `skills/` finds no other description that contradicts the subject ladder (the
      sibling search AGENTS.md § Working rules asks for). Each hit is either fixed or explained in the Outcome.
- [x] `bash .github/workflows/skills-lint.sh` passes.

## Out of scope

- Changing the ladder itself, or how severity maps to priority.

## Human test plan

N/A — a one-phrase wording fix. Nothing changes in how the ladder behaves, so there is nothing for a human to run.

## Implementation plan

_Populated by `/tasks plan TASK-433` — leave empty until then._

## Outcome

`skills/tasks/verbs/intake.md` line 4 now reads "STORYs by subject theme", matching its ladder and the router.

Sibling search: `grep -rni "severity theme\|by severity" skills/ docs/specs/`.
- `audit.md:96`, `verify-conventions/SKILL.md:191` and `review-comments/SKILL.md:279` group *findings* by
  severity in a report. None of them is about intake's stories, so no change.
- `docs/specs/change-review.md:401` still says "stories by severity theme". It is a generated spec, owned by
  `/specs regen`, so it is not hand-edited. The next regen of that area picks up the corrected wording.

Lint: `skills-lint: OK (20 skills)`.

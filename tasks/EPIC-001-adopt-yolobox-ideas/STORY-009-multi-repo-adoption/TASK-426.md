---
id: TASK-426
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
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-029]
pr: null
github-issue: null
jira-key: null
---

# adopt-project's step 3b offers a new task, and a fix, for a defect the repo's tracker already holds

## Context

**Found 2026-11-19, on the full `/adopt-project` run in `C:\Source\Birko\Consumers\BardStudio`** (the run after
TASK-421's drill). Field report, no review pass behind it.

The survey listed one defect: `BardStudio.slnx` hard-codes `..\..\Framework\Birko.Xaml.*` while `BardStudio.UI.csproj`
resolves the same projects through `$(BirkoSrc)`. Step 3b then put its question verbatim:

> **<defect, path>. Shall I fix it now? The task is filed either way.** · **fix it now** · **not now**

The user answered *fix it now*, and the run removed the `/birko-xaml/` folder from the solution (build green). Only
when it went to file the task did it find **BardStudio's `TASK-027` already tracks this exact defect**, filed
2026-09-01, and its `## Out of scope` rules out precisely that fix: *"Dropping the `/birko-xaml/` solution folder
without deciding the question above — it would fix the divergence by removing the ability to debug into framework
source"*. The right fix there is an open decision coordinated with `Latent`'s `TASK-020`. The run reverted the change
and filed nothing new.

So the skill text has two gaps, both in `skills/adopt-project/SKILL.md`:
- **Step 1 / step 3b never check the repo's own tracker for the defect.** The survey reported a known, filed defect as
  newly found, and the scoped runner (TASK-421's drill) did the same, reporting it *not filed*.
- **Step 3b's question offers a fix with no regard for an existing task's scope or open decision.** A *fix it now*
  answer given in good faith authorised a change the repo had already recorded as wrong. Had the run not reached the
  filing step and read the existing task, a decided-against fix would have shipped.

The probe is cheap and the repo's own rule already names it: the task tree is the record of what is known.

## Acceptance criteria

- [ ] `skills/adopt-project/SKILL.md` has the survey (or step 3b, before its question) search the adopted repo's `tasks/` for an existing task covering each defect it lists, and states how a match is decided (by evidence named in the task, never a title guess), with the reason inline
- [ ] A defect already tracked is reported with that task's id (`already tracked: TASK-NNN`), files nothing new, and the fix question is not put (or is put only within that task's scope and open decisions, stated which)
- [ ] The scoped-run reporting rule (§ *Scoped runs*, TASK-421) covers an already-tracked defect: its line carries the existing id, not `not filed — step 3b not run`
- [ ] Siblings searched (AGENTS.md § Working rules): any other verb that offers to fix a finding it did not file (`/fix-next` step 3, `/tasks intake`) is checked for the same dedupe gap, and fixed or named as different
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- BardStudio `TASK-027` itself: the `.slnx` decision belongs to that repo, coordinated with `Latent`.
- TASK-423 (filing an already-fixed defect through `/tasks new`), a different gap in the same step.

## Human test plan

- [ ] Run `/adopt-project` survey-only from a fresh `claude -p` session in `C:\Source\Birko\Consumers\BardStudio` (TASK-027 still open). Expected: the `.slnx` defect is reported as already tracked by TASK-027, with no *not filed* line and no fix offered outside that task's scope

## Implementation plan

_Populated by `/tasks plan TASK-426` — leave empty until then._

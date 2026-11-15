---
id: TASK-405
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-R46]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen` puts unattended outcomes on "nobody to ask" but declares no flag saying nobody is there

> Spawned from TASK-403 on 2026-11-15.

## Context

The sixth cold read of `regen` (TASK-403; report kept as `%LOCALAPPDATA%/Temp/drev/regen/report-6.md`, item 2)
raised **R46**. Every question in `regen.md` has a **"No answer, or nobody to ask:"** outcome (the `--story` area
question, *Was it intended?*, the unexplained and suspected-bug offers, accept or reject), and since TASK-393 the
unattended accept decides whether an area is written. But `regen` declares no flag for an unattended run and never
says how a run knows nobody is present. `close` treats exactly that as a declaration, never an inference: *"It is a
**declared** flag and never inferred: whether a human is watching is not readable from the repo"*, and AGENTS.md §
*A flag that declares an absent capability* sets the rule for such a flag. `/fix-next` step 7 runs `regen` with
nobody present and passes nothing.

This is a design question, not a wording fix: whether `regen` takes a declared flag (as `close --unattended`), and
which callers pass it (`/fix-next` step 7; `close` only offers a regen; `feature review` Gate A). It may reach other
verbs that put questions while being chained unattended.

## Acceptance criteria

- [ ] The user has decided whether `regen` declares an unattended flag, and the decision is recorded here
- [ ] Whatever is decided, `regen.md` says how a run knows nobody is there, and every caller that runs it unattended
      says what it passes
- [ ] `bash .github/workflows/skills-lint.sh` passes (check 4 covers a new flag on an invocation)

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: the
      "nobody to ask" point does not come back. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-405` — leave empty until then._

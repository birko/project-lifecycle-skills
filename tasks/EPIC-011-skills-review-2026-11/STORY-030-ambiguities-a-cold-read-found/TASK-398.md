---
id: TASK-398
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-L20, DRILL-1115-A19]
pr: null
github-issue: null
jira-key: null
---

# `LAYER.md`'s "not a delegation" kinds miss rows that name a verb for an offer, and `adopt-project` calls the Owner column "the list"

> Spawned from TASK-390 on 2026-11-15.

## Context

Two leftovers from TASK-390's cold drills of `skills/new-project/LAYER.md` § *Delegation follows the row*, each
raised by one runner. They are grouped because both are about how a reader tells a delegating row from one that
merely names a verb.
- **L20** (second runner, on the fixed text): the section says *"Two kinds of row are **not** delegations at all"*,
  a verb named only inside a prohibition, or no verb at all. The glossary, ADR and CHANGELOG rows fit neither: they
  name a verb or owner for an **offer** or for ownership while their cells say *leave*. Their cells settle it, but the
  two-kinds list reads as exhaustive.
- **A19** (first runner): `skills/adopt-project/SKILL.md` (around line 28) says *"LAYER.md's **Owner** column is the
  list"*, while TASK-390 made the section say which rows delegate is read off their cells, *"never off a list or a
  count"*. The Owner column also names owners whose rows do not delegate (`new-project`'s seed, `domain`,
  `roll-changelog`).

## Acceptance criteria

- [x] The section's non-delegation kinds cover a row that names a verb only to offer it or to name its owner, or
      the list says it is not exhaustive and points at the cell
- [x] `adopt-project`'s sentence about the Owner column says what that column is the list **of**, so it cannot be
      read as the list of delegating rows
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Cold drill: give a runner `LAYER.md` and `adopt-project/SKILL.md` and ask which rows delegate and whether
      anything contradicts that. Expected: the four delegating rows, with no gap or contradiction raised. Record how
      the runner was obtained
      **Passed 2026-11-17**, with two readers. Runners: `cd %LOCALAPPDATA%/Temp/drev/<deleg-a | deleg-b> && claude -p
      --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each a fresh copy of `skills/`;
      coldness check: both said no skills were loaded and no Skill tool. Both named the same four delegating rows
      (`docs/features/`, `docs/specs/.map.yml`, `tasks/`, the test harness). Both raised six places still blurring
      *delegates* with *names a verb* (adopt-project's opening sentence, its survey's "names a verb" trigger, step 3c
      reading verbs off the Owner column, the ADR row's "hands it to", the CHANGELOG summary, the spec map's
      `areas: []` sentence), all fixed here. **Those fixes were not re-read.**

## Implementation plan

Drafted inline 2026-11-17 (two sentences in two files): widen LAYER § *Delegation follows the row*'s non-delegation
kinds with an offer-or-owner kind and say the list is not exhaustive; make adopt-project's Owner-column sentence say
what the column lists and that delegation is read off cells.

## Outcome

A reader can now tell a delegating row from one that only names a verb: LAYER's section says a row delegates only
when its cell asks adoption to run the verb, its list of non-delegating kinds says it is not exhaustive and gains the
offer-or-owner kind (glossary, ADR, CHANGELOG), and adopt-project says the Owner column lists owners while delegation
is read off each cell. The drill's shared points made the same distinction hold in adopt-project's survey and step
3c, the ADR row and the spec map row.

- **Step-6 split:** 0/0 — prose; the lint is a contract pin. Evidence: the two-reader drill named the expected four
  rows.
- **Judgement calls:** the kinds list is declared non-exhaustive rather than made exhaustive, so a future row type
  is still settled by its cell.
- **Close review:** inline (a few sentences): conventions — no restated list, the cell stays the authority; intent —
  both criteria met; correctness — the drill's six shared contradictions fixed; security and comments not
  applicable.
- **Flagged, not fixed:** none; one-reader points (A's step-3c grammar, B's CHANGELOG backfill runner) stay in the
  reports.

## Progress log

- step 2 — picked; the only unparked task left in the pool (TASK-413/414 rank higher by the keys but are parked by the user's direction). TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: LAYER's two-kinds list read as exhaustive while glossary/ADR/CHANGELOG fit neither; adopt-project called the Owner column "the list"
- step 3b — planned inline (two sentences)
- step 4 — layer: local
- step 5 — fix in skills/new-project/LAYER.md (§ Delegation follows the row; the ADR, spec-map rows; present, outdated) and skills/adopt-project/SKILL.md (the Owner-column paragraph, the survey's delegation trigger, step 3c); lint OK (20 skills)
- step 6 — 0/0 (prose); evidence the two-reader drill (record under Human test plan)
- step 7 — project-baseline restamped (no requirement contradicted)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

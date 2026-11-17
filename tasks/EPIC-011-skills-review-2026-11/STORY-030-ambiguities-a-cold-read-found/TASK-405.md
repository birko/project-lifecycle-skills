---
id: TASK-405
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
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

- [x] The user has decided whether `regen` declares an unattended flag, and the decision is recorded here — yes: a
      declared `--unattended`, as `close` has (2026-11-17; see the Outcome)
- [x] Whatever is decided, `regen.md` says how a run knows nobody is there, and every caller that runs it unattended
      says what it passes — `regen`'s Args declare the flag with a per-question table; `/fix-next` step 7 passes it;
      `/feature review`, `close` (offer only) and a person pass nothing
- [x] `bash .github/workflows/skills-lint.sh` passes (check 4 covers a new flag on an invocation) — check 4 accepts
      `/specs regen <area> --unattended` because regen now declares the flag

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: the
      "nobody to ask" point does not come back. Record how the runner was obtained
      **Passed 2026-11-17**, with two readers. Runners: `cd %LOCALAPPDATA%/Temp/drev/<regen405-a | regen405-b> && claude
      -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each a fresh copy of `skills/`;
      coldness check: both said no skills were loaded and no Skill tool. Neither raised the "nobody to ask" point; both
      found every question covered. Four points both raised were in text this task or TASK-417 wrote ("not put" against
      the calling verb's answer; the spawn bullet unreachable under the flag; step 3 listing `close` as a caller; the
      per-area count with no rule), all fixed here. **Those fixes were not re-read.** One-reader points stay in
      `report-405-a.md` / `report-405-b.md` under `drev/regen`.

## Implementation plan

Drafted inline 2026-11-17 after the user's decision: declare `--unattended` in regen's Args with a row per question
(its no-answer outcome taken at once, nothing put to a person); `/fix-next` step 7 passes it; AGENTS.md's
absent-capability convention names regen beside close; respec specs-from-code and defect-draining.

## Outcome

`/specs regen` declares an `--unattended` flag, as `/tasks close` does (decided by the user, 2026-11-17): with it no
question is put to a person and each takes its no-answer outcome at once; without it each question is put and waited
on. A table in its Args names every question and its unattended outcome, so a new question needs a row. The run still
classifies *Was it intended?* from a calling verb's acceptance criteria, which asks nobody. `/fix-next` step 7 passes
the flag and spawns regen's findings itself; `/feature review`, `close` (which only offers a regen) and a person pass
nothing. AGENTS.md's rule for a flag declaring an absent capability names regen beside close.

- **Step-6 split:** 0/0 — prose; lint check 4 now verifies `/fix-next`'s `--unattended` is declared by regen (a
  contract pin). Evidence: the two-reader drill no longer raises the "nobody to ask" point.
- **Judgement calls:** the user's decision, over inheriting the caller's state by prose (inference) and over never
  running regen unattended (which would leave `/fix-next`'s respec to a person).
- **Close review:** inline: conventions — the flag is declared, never inferred, and its table enumerates every
  question (AGENTS.md's absent-capability rule); intent — all three criteria met; correctness — the drill's shared
  points fixed; security and comments not applicable.
- **Flagged, not fixed:** none.

## Progress log

- step 2 — picked by the user ("lets do the decision"); a decision task, so outside fix-next's own pool — the decision was put to the user first
- step 3b — decision answered by the user (2026-11-17): add a declared `--unattended` flag to `regen`, as `close` has; `/fix-next` step 7 passes it, `/feature review` and a person running regen pass nothing
- step 4 — layer: local
- step 5 — fix in skills/specs/verbs/regen.md (Args: the flag and its table; steps 3 and 4), skills/fix-next/SKILL.md (step 7 passes it), AGENTS.md (the absent-capability convention); lint OK (20 skills)
- step 6 — 0/0 (prose); evidence the two-reader drill (record under Human test plan)
- step 7 — respecced specs-from-code (regen's declared flag) and defect-draining (fix-next passes it)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

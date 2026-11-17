---
id: TASK-417
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1117-R49]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: four older points two independent cold readers both raised once TASK-414's were fixed

> Spawned from TASK-414 on 2026-11-17.

## Context

TASK-414 verified its fix with the two-reader rule: two cold readers, each `cd %LOCALAPPDATA%/Temp/drev/<regen414-a |
regen414-b> && claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, a fresh copy of
`skills/` in each; coldness check: both said no skills were registered and no Skill tool. Reports kept as
`%LOCALAPPDATA%/Temp/drev/regen/report-414-a.md` and `report-414-b.md`. Neither raised TASK-414's three. Eight points were
raised by both; four were in text TASK-404 or TASK-414 wrote and were fixed there. These four are in older text (reader
items in brackets):

1. **(A2, B2b)** Step 5a builds the task → files map **once**, before the per-area loop, and checks reachability against
   "the sha step 2 recorded" — a HEAD recorded per area, which under `--all` can differ between areas; and `--story` /
   `--feature` resolution (Args) runs that check before any area has been harvested. Which sha the check uses is unstated.
2. **(A5, B3e)** "Write each area as soon as its review is accepted" sits under step 3's `--all` fan-out; a multi-area run
   without `--all` (`regen a b`, or `--story` resolving several areas) is not told whether to write as it goes.
3. **(A6, B3f)** `--story` and `--feature` passed together: the Args and step 1 never say; the report templates read
   `<STORY-NNN | FEATURE-NNN>`, assuming one.
4. **(A7, B3d)** The missing-reference question's answers: what `none` does (the `unresolved for` line, or no line), and
   what a reply naming an unmapped area does (step 1's "unknown area → stop" covers arguments only).

**Not filed: points only one reader raised** — A: 4; B: 1a (fixed in TASK-414 anyway), 1b, 3a, 3b.

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405

## Human test plan

- [x] Re-run the two-reader drill (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, two cold readers, `skills/` at the fix).
      Expected: none of the four raised by both. Record how each runner was obtained
      **Passed 2026-11-17.** Runners: `cd %LOCALAPPDATA%/Temp/drev/<regen417-a | regen417-b> && claude -p
      --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each a fresh copy of `skills/` and the
      same brief; coldness check: both said no skills were registered and no Skill tool. Neither raised the four as filed.
      Five points were raised by both: four in text this task or TASK-414 wrote (the reachability sentence that split an
      older clause; step 7's "last two from Edge cases"; whether `--all --story` asks the missing-reference question; the
      same-count claim for `shaped-by-unresolved`) and one older (what expected-but-missing checks and where it is
      reported, raised by both readers of TASK-414's drill too); all five fixed here. **Those fixes were not re-read.**
      One-reader points stay in `report-417-a.md` / `report-417-b.md` under `drev/regen`, unfiled.

## Implementation plan

Drafted inline 2026-11-17 (four points in one file): reachability against the run's starting HEAD, recorded at step 1,
with a per-area re-check after a mid-run commit; write-as-you-go for every multi-area run; `--story` with `--feature` is
their union; the `none` answer and an unmapped name each get an outcome.

## Outcome

`regen` settles four older points and five from its drill. Reachability is checked against the HEAD the run started at
(recorded at step 1), and an area harvested after a mid-run commit re-checks only its own tasks. Every multi-area run
writes each accepted area at once. `--story` with `--feature` resolves their union. The missing-reference question's
`none` and an unmapped name each have an outcome. From the drill: `--all --story` puts no missing-reference question;
`shaped-by-unresolved` is per area when it differs; step 7 names where each report line comes from; and
expected-but-missing checks the new spec, not only the diff, and is reported in step 7.

- **Step-6 split:** 0/0 — prose; the lint is a contract pin. Evidence: the two-reader drill raised none of the four.
- **Judgement calls:** expected-but-missing was older text, but both readers of two successive drills raised it, so it
  was fixed here rather than filed again.
- **Close review:** inline (a few sentences): conventions — no new ask-step without its outcomes; intent — all four met;
  correctness — the drill's shared points fixed; security and comments not applicable.
- **Flagged, not fixed:** none; one-reader points stay in the reports.

## Progress log

- step 2 — picked by the user ("417"); the only defect left in the pool. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: all four hold at HEAD as filed
- step 3b — planned inline (one file, four points)
- step 4 — layer: local
- step 5 — fix in skills/specs/verbs/regen.md (Args, steps 1, 3, 4, 5a, 5b, 7); lint OK (20 skills)
- step 6 — 0/0 (prose); evidence the two-reader drill (record under Human test plan)
- step 7 — respecced specs-from-code (story with feature; the none answer; write-as-you-go; reachability's HEAD; expected-but-missing)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

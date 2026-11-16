---
id: TASK-412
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
findings: [DRILL-1116-C10]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: eight older points the eleventh cold read found once TASK-411's were fixed

> Spawned from TASK-411 on 2026-11-16.

## Context

TASK-411 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-411's seven came back. Its points in text TASK-411, TASK-410 or TASK-408 wrote were fixed there (and one, the
single-branch stop clashing with the not-checked-out stop, the close review had caught too). These eight are in older
text (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-411.md`; abridged, with its item numbers):

1. **(4.1, type 4)** `spawn.md`'s edge case "Discovered during `/tasks close` — spawn first, *then* re-ask whether the
   origin can close" names a question close.md never puts, with no answer-less outcome.
2. **(2.3, 4.2, type 4)** Step 6's deferral runs `block --on <TASK-NNN>`; `block.md`'s "Blocking on a cancelled task —
   warn … Confirm intent" has no answer-less outcome, and close's `block` exception covers only its in-progress
   confirmation.
3. **(1.3)** Step 7's empty reply: "no answer → commit" against "Accept empty input as skip", unconditional although
   Skip is not offered on a task branch.
4. **(2.2)** Step 2's 5d row names "spawn's three exits that would leave no id"; spawn has more (step 1's "just do it"
   exits, step 3's back-to-`/feature decide` lane) with no path from a close.
5. **(3.1)** A deferral on a task reading `verify` (a re-close) or `todo` (no `HEAD` copy): "`status:` stays
   `in-progress`" does not say whether to write `in-progress`.
6. **(3.2)** "A reset step an automated check proved is re-run": nothing in the plan format records which tick came
   from which check.
7. **(3.3)** 5d's spawn can block the closing task (spawn's prerequisite lane, its step 5); step 6 then writes `done`
   beside the new `blocked:`.
8. **(minor)** Step 12's `out-of-scope:` line on an unmerged-close resume, which skips 5d: zeros, omitted, or
   "skipped".

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the eight points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-412` — leave empty until then._

---
id: TASK-411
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
findings: [DRILL-1116-C9]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: seven older points the tenth cold read found once TASK-410's were fixed

> Spawned from TASK-410 on 2026-11-16.

## Context

TASK-410 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-410's fourteen came back as filed, and it found no question without an answer-less path. Its points in text
TASK-410, TASK-409 or TASK-408 wrote were fixed there. These seven are in older text (report kept as
`%LOCALAPPDATA%/Temp/drev/close/report-410.md`; abridged, with its item numbers):

1. **(6, a command bug)** Remote merge's no-PR path undoes a refused push with `git reset --merge`, "back to
   `<upstream>`", but `git reset --merge` with no commit resets to `HEAD`, the merge commit: it undoes nothing. The
   command needs `<upstream>`.
2. **(2)** A re-close of a task under an all-`cancelled` STORY that ends `done` "reopens nothing" (step 5's park
   roll-up), while the container rule makes a mix of `done` and `cancelled` children `done`; the parent stays
   `cancelled` beside a `done` child, and triage does not flag it.
3. **(4)** A `single-branch` project holding a `task/TASK-NNN` branch (the declaration changed after a pick) matches
   the *single-branch* and *in place* rows; step 7's table says commit "on `<default>`", its bullet "to the current
   branch".
4. **(7)** The early 5b checks at a park: "an interactive closer may decide to leave them" gives no criterion.
5. **(8)** 5b's **Record it** names no section for the deferral.
6. **(9)** Step 5's "prove a tool can't assert it" and "Authoring belongs to [[populate-tests]] — chain it": whether
   `close` itself writes the check, and chaining `populate-tests` has no row in step 2's `--unattended` table.
7. **(10)** `triage.md:10-12`'s "Skip it and say so in one line" — which it, and which case.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-411` — leave empty until then._

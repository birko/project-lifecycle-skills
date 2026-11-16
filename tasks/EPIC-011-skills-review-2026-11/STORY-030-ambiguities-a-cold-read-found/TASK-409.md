---
id: TASK-409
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
findings: [DRILL-1116-C7]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: seven older points the seventh cold read found once TASK-408's were fixed

> Spawned from TASK-408 on 2026-11-16.

## Context

TASK-408 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-408's nine came back, and again it found no question without an answer-less path. Of its eight points, one was in
text TASK-408 wrote and was fixed there (the worktree tail now closes a park's PR and deletes the remote branch, as
**local merge** does). These seven are in older text (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-408.md`;
abridged, with its item numbers):

1. **(1)** Step 1's unattended mode path writes `.config.yml` (`mode: local`, annotated), while 4b says "nothing has
   been written yet" at its stops; an in-place unattended change set would then commit that file on the task branch.
2. **(2)** A container close with an upstream writes its files (steps 2–4) before step 5.2's branch check, which says
   a wrong branch "stops here, with nothing changed"; SKILL.md says it stops "before anything is written".
3. **(3)** A `verify` park in a worktree: step 5 opens a draft PR on "any shape with a task branch" whose remote takes
   PRs, while step 8's *worktree* parked cell says only **keep**.
4. **(4)** Step 5's "after the three bullets above" before the park commit — four bullets precede it (roll-up, 5b,
   5a, 5d), and the roll-up stages into that commit.
5. **(5)** 4b's worktree-close checks use `<default>` (`<default>@{upstream}`, "on the default branch") before the
   shape list derives it; an undetermined default there has no stated line.
6. **(6)** Step 4's "`HEAD`'s copy reads anything else" — `done` in the working copy over `verify` in `HEAD` reads two
   ways; and "run this close as usual from step 4b" skips step 4's cancelled-reopen and blocked checks on `HEAD`'s copy.
7. **(8)** Step 9's table has no non-git row, and its *single-branch* row ("run, after step 7") does not say whether a
   `done` never committed (`--no-pr`, step 7's **Skip**) closes the remote issue.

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

_Populated by `/tasks plan TASK-409` — leave empty until then._

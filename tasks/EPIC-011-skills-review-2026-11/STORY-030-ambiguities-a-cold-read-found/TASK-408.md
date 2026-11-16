---
id: TASK-408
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
findings: [DRILL-1116-C6]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: nine older points the sixth cold read found once TASK-407's were fixed

> Spawned from TASK-407 on 2026-11-16.

## Context

TASK-407 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-407's twelve came back, and it found no question without an answer-less path. Of its eleven points, two were in
text TASK-407 wrote and were fixed there. These nine are in older text (report kept as
`%LOCALAPPDATA%/Temp/drev/close/report-407.md`; abridged, with its item numbers):

1. **(1)** Step 5's unfilled-plan **Pause** says "nothing is written", after step 5 has already run an unblock or a
   reopen's plan reset.
2. **(2)** SKILL.md § Conventions calls step 7's commit "optional"; close.md offers no Skip on a task branch and
   commits with no answer.
3. **(3)** The container close's step 4 reads step 11's "*merged* column" (step 11's columns are `done` / parked or
   deferred / queued …) and its single-branch row's "before step 7's commit" (a container has no step 7).
4. **(4)** After 4b resumes into a worktree, nothing says to re-read step 4's status there; a deferred merge's
   `blocked:` exists only on the task branch, so step 6 can write `done` beside it.
5. **(7)** Whether an unattended close may fix a 🛑 blocker itself before refusing ("neither addressed nor recorded"
   against "Fix it" being only an answer to the question).
6. **(8)** The optional early 5b checks at a park: "the closer's choice" against "No answer … runs them", with no
   question written.
7. **(9)** "A remote that takes PRs" / "uses PRs" has no test or fallback outside **remote merge**.
8. **(10)** An in-place PR opened by a park or deferral, then a re-close by **local merge**: what happens to the open
   PR, and `pr:`'s PR number is overwritten by the SHA.
9. **(11)** `--unattended`, an upstream and an already-`done` task: the upstream rule prints 4b's stop line, the
   unattended bullet "refuse and report" gives none.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the nine points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-408` — leave empty until then._

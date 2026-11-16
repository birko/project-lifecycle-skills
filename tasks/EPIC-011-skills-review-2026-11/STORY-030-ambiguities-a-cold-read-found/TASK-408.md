---
id: TASK-408
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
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

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      nine fixed (see the plan)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — point 8 was put to the user and answered (close the PR with a note); the others follow a rule already stated
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-409 — seven older points the re-read of this fix found in text this task did not write

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the nine points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no skill list was loaded and it had no Skill tool. It raised none of the nine, and again
      reported no question without an answer-less path. Of its eight points, one was in text this task wrote, fixed
      here (the worktree tail now closes a park's PR and deletes the remote branch, as local merge does). **That fix
      was not re-read.** Seven older points went to TASK-409 (report kept as `report-408.md`).

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). One point needed an owner's decision
(point 8), put to the user and answered; the rest follow a rule already stated.

- **1** — Pause says nothing *more* is written, and names an unblock or plan reset step 5 already made.
- **2** — SKILL.md: "the commit `/tasks close` step 7 makes".
- **3** — the container close reads step 11's `done` column, and its own step 5 where the row says step 7.
- **4** — 4b's resume row runs step 4 again on the worktree's copy.
- **5** — *addressed* means fixed before the close ran; an unattended close fixes nothing, its caller re-runs
  (fix-next step 8 already says so).
- **6** — the early 5b checks at a park ask nothing: the closer runs them or leaves them; unattended runs them.
- **7** — *open the PR* settles "takes PRs" by attempting; a park or deferral that cannot open one pushes and reports
  `PR not opened: <reason>`, never stops.
- **8** — decided by the user (2026-11-16): local merge closes a PR a park or deferral opened, with a note naming the
  merge commit, and `pr:` keeps the SHA.
- **9** — the unattended refusal prints `not closed: TASK-NNN is already <status>`, or the 4b stop line with an
  upstream and the branch gone.

## Outcome

`close` settles nine older points. Whether a remote takes PRs is settled once, by **open the PR** attempting it: a park
or deferral that cannot open one pushes the branch and reports `PR not opened`, never stops, while a merge still
stops on an unclear remote (AGENTS.md's rule now says it is about merges). A local merge, and the worktree tail's,
closes a PR a park or deferral left open, with a note naming the merge commit, and `pr:` keeps the SHA (decided by
the user). After 4b resumes into a worktree, step 4 runs again on the branch's copy, so a deferral's `blocked:` is
seen there instead of `done` being written beside it. An unattended close fixes no blocker itself and prints a line
when it refuses a closed task. Smaller: Pause names what step 5 already wrote; the early review at a park asks
nothing; the container close reads step 11's `done` column and its own step 5; SKILL.md no longer calls step 7's
commit optional.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the sixth read raised the nine, and a read of this fix raised none of them.
- **Judgement calls:** point 8 was the user's (close the PR with a note), over leaving it open with a report. A park's
  PR that cannot be opened does not stop the close, because nothing is merged; stopping would strand finished work
  unpushed, which step 5 exists to prevent. An unattended close never fixes a blocker itself, because its caller
  (fix-next step 8) already owns the fix-and-re-run loop.
- **Siblings fixed:** the worktree tail's step 3 (the same PR close and remote-branch delete as local merge); AGENTS.md's
  settled-by-attempting rule, now scoped to a merge.
- **Close review:** no blocker. Fixed its warnings: the unattended table names the non-stopping PR path; the PR close
  says plainly that any open PR on the branch is closed, and has a no-client line; step 4's deferred-merge sentence is
  scoped to the main copy; a no-remote park reports nothing, agreeing with step 12 and the in-place cell; the spec's
  clause moved out of the upstream sentence.
- **Flagged, not fixed:** seven older points → TASK-409. The re-read's fix and the review's fixes were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and point 4 lets step 6 write `done` beside a deferred merge's `blocked:` after 4b resumes into a worktree (silent, key 3), while TASK-404's points are places to guess in `regen`, which runs at story close; above TASK-395/396, which run once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All nine hold as written: Pause's "nothing is written" after step 5's unblock or reset; SKILL.md's "optional" step-7 commit; the container's "*merged* column" and "step 7's commit"; step 4 read from the main copy before 4b resumes into a worktree; "addressed" undefined unattended; the early 5b checks' unwritten question; "takes PRs" with no test; an in-place PR left open by a local merge; the unattended already-done refusal with no line
- step 3b — planned: /tasks plan --no-grill (two files, three criteria)
- step 3b — decision put to the user (point 8, the open PR after a local merge): answered "close it with a note"
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 4, 4b's resume row, 5's Pause and park bullet, local merge, open the PR, step 12, the container close's step 4) and skills/tasks/SKILL.md (point 2); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the nine (record under Human test plan); its one finding in new text was fixed, seven older ones spawned as TASK-409
- step 7 — respecced work-tracking (local merge closes an open PR; a park's PR that cannot be opened does not stop); change-review restamped
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

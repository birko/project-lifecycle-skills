---
id: TASK-409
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

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      seven fixed (see the plan)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows a rule already stated
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-410 — fourteen older points the two re-reads of this fix found in text this task did not write

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: both runs said no skills were loaded and they had no Skill tool. Run twice: the first, on a draft of point
      1 (deferring the mode write to step 5), re-raised point 1 against that draft, which the close review had also
      caught, so it was replaced; the second, on the fix as committed, raised none of the seven and no question without
      an answer-less path. Their points in text this task or TASK-408 wrote were fixed here (when a park's PR opens and
      against what test). **The last of those was not re-read.** Fourteen older points went to TASK-410 (reports kept
      as `report-409.md` and `report-409b.md`).

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision: each
fix follows a rule already stated.

- **1** — `.config.yml`, written at step 1 (asked or defaulted), is the project's configuration, not the close's
  record: 4b's "nothing written" names it as the one exception, every stop names it, and step 7 commits it as a file
  the close wrote. (First drafted as a deferral to step 5; the close review showed the resume and container paths never
  reach step 5, so it was replaced.)
- **2** — a container close with an upstream runs step 5's checks 1–3 before writing; step 5 runs them again.
- **3** — the *worktree* parked cell opens the draft PR as the *in place* cell does, then **keep**.
- **4** — "four bullets above".
- **5** — the worktree-close checks derive `<default>` first, with item 1's stop.
- **6** — "a different status" (a `done` over a committed `verify` included), and the rest of step 4 applies to
  `HEAD`'s status.
- **7** — step 9 gains a no-git row; single-branch closes the remote issue only once `done` is committed, and reports
  it otherwise.

## Outcome

`close` settles seven older points. A `.config.yml` step 1 creates is named as the project's configuration, the one
write 4b's "nothing written" stops exclude, and every stop names it. A STORY or EPIC close with an upstream checks
its record branch before writing anything. A worktree park opens its draft PR as an in-place park does, and every
park runs that step-8 cell right after its commit. 4b's worktree checks derive the default branch before using it.
Step 4's uncommitted-status rule says what "a different status" means and runs step 4's other checks on the
committed status, reading `blocked:` from the working copy. Step 9 has a no-git row, and a single-branch close with
nothing committed reports the remote issue not closed instead of closing it. Smaller: "four bullets".

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the seventh read raised the seven, and a read of the committed fix raised none of them.
- **Judgement calls:** no owner decision. Point 1 first deferred the mode write to step 5 (the unblock's precedent);
  the review showed the resume and container paths never reach step 5, so the file stays written at step 1, as new.md
  and SKILL.md already say, and the stops name it — the stricter option (forbidding the write) would leave an
  unattended close with no mode on disk. Step 9 reports rather than closes a remote issue for an uncommitted `done`,
  failing toward not telling the tracker something the repo does not hold.
- **Siblings fixed:** step 12's uncommitted-files line names a created `.config.yml`.
- **Close review:** no blocker. Its warnings drove the point-1 rewrite and the working-copy `blocked:` read; the early
  container check no longer fast-forwards before a stop that may follow.
- **Flagged, not fixed:** fourteen older points → TASK-410, one of them a question with no answer-less path under
  `--unattended` (`spawn`'s scope escalation, reached from step 6). The last re-read's fix was not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and point 1 lets an unattended in-place close commit an unasked `.config.yml` onto the task branch (silent, key 3), while TASK-404's points are places to guess in `regen`, which runs at story close; above TASK-395/396, which run once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All seven hold as written: step 1's unattended mode write before 4b's "nothing has been written"; the container close with an upstream writing before step 5.2's branch check; step 5's PR for a worktree park against the *worktree* cell's **keep**; "three bullets" over four; `<default>` used by 4b's worktree checks before item 1 derives it; step 4's "anything else" read two ways and skipping step 4's other checks; step 9 with no non-git row and an uncommitted single-branch `done`
- step 3b — planned: /tasks plan --no-grill (one file plus a spec, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 4, 4b's worktree checks and item 1, 5, step 8's table, step 9's table, the container close's step 1); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 7 — respecced work-tracking (step 9's remote close for single-branch and no git; the container close's upstream checks before writing); change-review restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read of the committed fix raised none of the seven (record under Human test plan); its findings in new text were fixed, fourteen older ones spawned as TASK-410
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

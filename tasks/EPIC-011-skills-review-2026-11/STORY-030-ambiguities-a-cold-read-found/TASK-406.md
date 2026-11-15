---
id: TASK-406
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
findings: [DRILL-1115-C4]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: seven older points the fourth cold read found once TASK-401's restructure was in

> Spawned from TASK-401 on 2026-11-15.

## Context

TASK-401 restructured `close.md` around one named shape and re-ran its cold read (`claude -p --disable-slash-commands
--allowedTools "Read" "Grep" "Glob" < brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`;
the runner listed no skills). None of TASK-401's eleven came back, and the points about text TASK-401 wrote were fixed
there. These seven are in older text (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-401.md`, items 2, 3, 8,
9, 11, 15, 16; abridged):

1. **Mode detection writes `.config.yml` unattended, while shape detection forbids writing it unasked** (SKILL.md §
   *Mode* against § *Shape detection* step 4); an unattended close with no config and no root meets both.
2. **Step 2's contract table claims to be complete, yet three asks reachable under `--unattended` are missing**: the
   shape-detection root question, mode detection, and the default-branch question.
3. **Where a worktree re-close resumes**: step 4 and 4b's table say the worktree tail's step 2; its step 3 says
   "Re-closing resumes at this merge … It re-enters here".
4. **`git commit --only` for files that may be new** (10b, the container close's no-upstream step 5), while the
   record-branch step notes `commit --only` refuses a new file — a first `tasks/README.md` or `status.md`.
5. **The contract table's step-5 interactive cell** says "user proceeds or pauses"; step 5 says there is no "proceed as
   it is".
6. **Re-closing a `done` task with an upstream**: step 4's reopen proceeds, but the task branch was deleted at the merge,
   so 4b stops ("pick the task again"), and nothing says whether `pick` accepts a `done` task.
7. **5b runs [[review]] "if a PR exists"**, but on the upstream shapes the PR is created in step 8, after the gate, so a
   first close never has one at 5b.

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — point
      2's default-branch half was already a row of step 2's table (added by TASK-401), so not a defect
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows from a rule already stated (see the plan)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Older points the re-read found in text this task did not write: TASK-407

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained
      **Passed 2026-11-15.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no skills were loaded and it had no Skill tool. It raised none of the seven. It raised
      eight points in text TASK-401 or this task wrote, fixed here (an unblock before 4b's stops, step 4 needing the
      default branch first, the upstream-worktree no-PR merge before leaving, *keep*'s second commit, the in-place park's
      PR, local merge's phantom push, step 11's missing `--no-pr` row). **Those fixes were not re-read.** Twelve older
      points went to TASK-407 (report kept as `report-406.md`).

## Implementation plan

Drafted by the Plan subagent, 2026-11-15 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an
owner's decision.

- **1** — `new.md`'s mode flow (the owner) and SKILL.md § *Mode*: on a root § *Shape detection* inferred, write nothing,
  use `local` for this run, report both as inferred.
- **2** — step 2's table gains rows for the root question and mode detection, as pointers; the default-branch half is
  already a row (not a defect).
- **3** — the worktree tail's step 3: re-entry is at step 2's check.
- **4** — `git add -- <each written file git does not track yet>` before `commit --only`: close 10b (both rows),
  container step 5, fix-next's two record commits.
- **5** — the step-5 contract cell: N/A with a reason, the steps written, or pause.
- **6** — 4b's upstream-no-branch stop, when step 4's reopen led there, names `/tasks new` (pick refuses a closed task).
- **7** — 5b: before step 8 opens the PR there is none, so `review: not applicable — no PR until step 8`; drop the
  parenthetical implying every PR-per-task close has one.

Risks: new.md must carry point 1, not only SKILL.md; 5c's "every verdict" must carry the not-applicable line.

## Outcome

`close` settles seven older points. An unattended close on an inferred root no longer writes `.config.yml`, so the root
question can come back (new.md's mode flow owns the rule; SKILL.md points at it). Step 2's unattended contract names
the root and mode questions. Every `git commit --only` of files that may be new stages them first, as the feature verbs
already did, so a close writing a first `tasks/README.md` no longer fails at its commit. A worktree re-close re-enters
at the tail's step 2. The step-5 contract cell no longer offers "proceed". Re-closing a merged task under an upstream
ends at a stop naming `/tasks new`, since `pick` refuses a closed task. 5b reports the PR-diff review not applicable
until step 8 opens the PR.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the fourth read raised the seven, and a read of this fix raised none of them.
- **Judgement calls:** no owner decision. Point 7 keeps the gate's order and says the review is not applicable rather
  than moving a review into step 8, which would have been a decision. Point 6 names `/tasks new` rather than letting
  `pick` accept a closed task, which would also have been one. The unblock now waits for step 5, as a reopen does, so
  every 4b stop stays true.
- **Siblings fixed:** `fix-next`'s two record commits (`git add` first); `new.md`'s mode flow and SKILL.md § *Mode*.
- **Beyond the criteria, from the re-read** (text TASK-401 or this task wrote, so the same fix): the unblock waits
  for step 5; step 4's default-branch derivation and its contract row; the upstream-worktree no-PR merge resumes the
  tail correctly; *keep* no longer commits twice; the in-place park's PR follows step 5's offer; local merge's phantom
  push; step 11's `--no-pr` row.
- **Close review:** no blocker. Fixed its notes: 10b's worktree row stages in the main copy; new.md's write-and-mark
  sentence scoped to a found root; the container's `git add` on the no-upstream path only; the in-place park cell
  honours a declined offer; the no-PR tail resumes at step 4; step 4 no longer offers a reopen that can only stop.
- **Flagged, not fixed:** twelve older points → TASK-407. The re-read's eight fixes were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and point 4 makes a close that writes a first `tasks/README.md` or `status.md` fail at its commit (`git commit --only` refuses a new file), point 1 writes `.config.yml` unasked under `--unattended`, while TASK-404's points are places to guess in `regen`; also above TASK-395/396 (`adopt-project`, `new-project`), which run once per repo. Keys 6 (`contract-drift`) and 7 (P2) did not discriminate. TASK-405 is out of the pool (a decision)
- step 3 — verified: held. All seven hold: (1) SKILL.md § Mode writes `mode: local` unattended where § Shape detection step 4 forbids writing `.config.yml` on an inferred root; (2) step 2's table lacks the root and mode asks; (3) the worktree tail's step 3 says re-entry lands there while step 4 and 4b say step 2; (4) `git commit --only` refuses an untracked path — the feature verbs (decide, prototype, review) already `git add` first, close's 10b and container step 5 and fix-next's record commits do not; (5) the step-5 contract cell says "proceeds"; (6) `pick` errors on a `done` task (its edge case suggests `/tasks new`), so close's reopen under an upstream with the branch gone cannot be carried out; (7) 5b's [[review]] has no PR on the upstream shapes until step 8. Each fix follows from a rule already stated; siblings: fix-next's two `commit --only` sites
- step 3b — planned: /tasks plan --no-grill (more than one file, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 4, 4b, 5b, the worktree tail's step 3, 10b, container step 5), skills/tasks/verbs/new.md and SKILL.md § Mode (point 1), skills/fix-next/SKILL.md (point 4's siblings); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the seven (record under Human test plan); its findings in new text were fixed, older ones spawned as TASK-407
- step 7 — respecced work-tracking (mode detection; the unattended contract's root and mode paths) and change-review (scope routing: the PR-diff review before a first PR); defect-draining restamped
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

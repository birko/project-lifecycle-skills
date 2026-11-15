---
id: TASK-401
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
findings: [DRILL-1115-C3]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: eleven older points the third cold read found once TASK-400's were fixed

> Spawned from TASK-400 on 2026-11-15.

## Context

TASK-400 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%TEMP%/d400`, the brief of `%LOCALAPPDATA%/Temp/drev/close`; the runner listed no skills). None of
TASK-400's six came back, and three new points about wording TASK-394 and TASK-400 wrote were fixed there. The eleven
below are in older text, so they are filed here. The reader's claims, abridged:

1. **An undetermined default branch at step 8 cannot stop "before anything is written"**: in place, steps 6–7 have
   already committed `done` on the task branch, and `nothing was closed` is then false.
2. **`--no-pr` means two things**: step 2 says it skips "the PR/commit prompt"; step 7 and step 10's table read it as
   no commit at all.
3. **A worktree park "ends there", yet 5d's ids and the park's rollup lines go to step 12.**
4. **A deferred merge's path lists steps 7 → 8 → 10**, leaving out step 11, whose feature rollup covers a deferred task.
5. **Step 11 suggests an EPIC close the gate will refuse** when tasks parented directly to the epic are open.
6. **"Open the PR as the PR path above does" points at nothing**: no command, title, body or base; nor a message for
   the commit that writes `pr:` on the task branch.
7. **`gh pr merge`'s strategy flag is not named**, and the in-place upstream path does not say whether to delete the
   local task branch.
8. **Step 9 (hybrid issue close) never runs for a queued or pull-failed merge**: the first run stops at step 8, and the
   resume runs only the tail.
9. **Is `/tasks close STORY-001` the same as `--story`?** `<ID>` can resolve to a story, and step 11 and triage suggest
   the bare form.
10. **Step 7's commit question has no answer-less path** for an interactive run nobody answers.
11. **5b's interactive blocker cell has no answer-less path** either.

**A note for whoever picks this.** Three cold reads of `close.md` have each found 11–31 points; fixing one round
surfaces the next in older text. The file is about 730 lines covering in-place, worktree, upstream, unattended and
container closes in one sequence. Before fixing point by point again, consider whether the file should be split by
path (a table routing to one file per close shape) — that is a design question, so it goes to the user as an open
decision rather than being decided here.

## Decision (2026-11-15, the user): restructure in place before fixing points

Of the three options put to the user — **A** one file with the close shape named once and per-shape tables,
**B** a split into a shared gate plus one landing file per shape, **C** keep fixing point by point — the user chose
**A**. Why it was recommended: about half of the ~55 points across three cold reads sit where one shape's rule was
written inside another shape's bullet, and a table makes a missing rule an empty cell instead of an exception
nobody wrote. A keeps every step number, so the 37 references from 22 files that cite `close` steps stay valid. B
stays available if A leaves the file too long for one reader; A's rows are then B's files. The other half of the
points (questions with no answer-less path, stale references) is a sweep that applies under any layout.

## Decisions (2026-11-15, the user) — during the work

- **`--no-pr` on a task branch is refused** before anything is written: its merge is what makes `done` true, so a
  `done` left uncommitted on a branch nothing merges is a status no gate checked. Rejected: flipping uncommitted.
- **An in-place close on a branch that is neither `<default>` nor `task/TASK-NNN` stops**, as the container close
  already does. Rejected: committing where it stands, which lands or vanishes with that other branch.

## Acceptance criteria

- [x] Step 4b names the close's shape once, from a fixed list (single-branch; PR-per-task in place; worktree;
      upstream in place; upstream from a worktree), and every later step reads it by name rather than restating
      the conditions
- [x] Steps 7–12 carry one table each keyed by that shape, replacing their per-shape prose exceptions; no cell is
      left empty, and a cell that does nothing says so
- [x] Every question `close.md` puts (ask, offer, prompt) states its outcome when nobody answers
- [x] Step numbers are unchanged, so no reference in another file needs editing (checked by grep) — `SKILL.md`'s
      default-branch sentence was edited for point 1's content, not for a step number

- [x] Each of the eleven points is fixed (after the restructure) in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed — the two that
      arose were put to the user instead and are recorded under *Decisions … during the work*
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Older points the re-read found in text this task did not write: TASK-406

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the eleven points in its report. Record how the runner was obtained
      **Passed 2026-11-15.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no skills were loaded and it had no Skill tool. It raised none of the eleven, and found
      every question had an answer-less path. It raised thirteen points in text this task wrote or renamed, fixed here
      (4b's "nothing written" against an unblock, "stops the close" against step 12, the park's step-8 cell, `pr:`
      staging against *Reference*, where an unmerged close resumes, SKILL.md's 5a fallback, a renamed-bullet pointer, a
      leftover shape phrase, a branch that fits no shape, an upstream resume with no PR, 5b's *fix it* path, in-place
      report lines, a container's step 10–11 reading). **Those fixes were not re-read.** Seven older points went to
      TASK-406 (report kept as `report-401.md`).

## Implementation plan

Drafted by the Plan subagent, 2026-11-15 (`/tasks plan --no-grill`, from `/fix-next` step 3b).

> ⚠ Acceptance criteria question: a non-git close and `--no-pr` fit none of the five shapes. Answer taken: non-git
> stays outside 4b (whose header already scopes it to git repos) and `--no-pr` is a modifier, refused on a task branch.

### Shapes (4b, first match wins)

1. Resolve `<default>` for every git close (point 1). 2. Upstream, by step 10's definition (kept there: cited widely).
3. A task branch: step 4's unmerged-close result or a local `task/TASK-NNN`, never the checkout alone (a failed in-place
merge leaves it on `<default>`). 4. Which tree, by 4b's existing table.

| Shape | Evidence |
|---|---|
| single-branch | `single-branch`, or no upstream with the checkout on `<default>` and no task branch |
| in place | no upstream; the main copy holds the task branch |
| worktree | no upstream; a linked worktree holds it |
| upstream in place | upstream; the main copy holds it |
| upstream worktree | upstream; a linked worktree holds it |

New stops: upstream with no task branch; the main copy on a branch that is neither (Decision B).

### Tables

Second key for outcome (merged / parked / deferred / queued / pull-failed) wherever it changes what happens. Step 7:
where the commit lands, backfill, Skip offered, 10–11 first. Step 8: shape × merge now / defer / park, cells calling
named procedures (local merge; worktree tail 1–5 as numbered now; remote merge; open the PR; keep). Step 9: shape ×
outcome. Step 10: re-keyed table, name kept. 10b: shape → commit. Step 11: shape × outcome. Step 12: always runs.

### Points

1 4b · 2 step 2 · 3 park bullet · 4 step 6's deferred path · 5 step 11 and container step 3 · 6 "open the PR"
procedure, subject `TASK-NNN: pr <n>` registered in AGENTS.md · 7 `gh pr merge --merge`, local `branch -d` · 8 landed
resume runs 9–12 · 9 step 2 · 10 step 7 · 11 5b. Sweep: step 5's optional early 5b, step 11's regen offer.

### Risks

Length (signals option B); procedures regaining per-shape exceptions; step 2's contract table must gain any ask the
sweep finds; every external citation of a step number re-grepped after.

## Outcome

`close.md` now names the close's shape once, in step 4b — single-branch, in place, worktree, upstream in place or
upstream worktree — and steps 7, 8, 9, 10, 10b, 11 and 12 each carry a table keyed by it, with a second key for how the
merge ended (merged, parked, deferred, queued, failed) where that changes what happens. Step 8's mechanics are named
procedures with no shape conditions of their own. Every step number is unchanged. The eleven points are fixed:
the default branch is settled in 4b, before anything is written; `--no-pr` means no commit and no merge, and is
refused on a task branch; a park and a deferral reach step 12; the EPIC hint counts tasks parented to the epic; *open
the PR* gives its commands and its `TASK-NNN: pr <n>` commit; the remote merge names `--merge`; a queued or pull-failed
merge still closes the remote issue; a bare STORY id is `--story`; step 7's and 5b's questions have answer-less paths.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the third read raised the eleven points, and a read of the restructured file raised none of them.
- **Judgement calls:** the five-shape list could not cover a non-git close or `--no-pr`; non-git stays outside 4b (whose
  header already scopes it to git repos) and `--no-pr` is a modifier. Two behaviour changes went to the user, both
  accepted as recommended (*Decisions … during the work*). The `pr:` commit leads with the id, like `pick`'s, because it
  touches only the task tree; registered in AGENTS.md's commit-shape list.
- **Siblings fixed:** `tasks/SKILL.md`'s default-branch sentence; AGENTS.md's commit list; the container close's EPIC
  hint and its step 10–11 reading; `fix-next`'s landing reads step 10's *merged* column (defect-draining restamped).
- **Size:** `close.md` grew from about 740 to about 870 lines — tables add rows faster than the prose they replace
  shrinks. The decision named that as the signal for option B (one landing file per shape); the tables' rows are
  already B's files if the user wants it.
- **Close review:** no blocker. Fixed its warnings: step 2's contract table gains 4b's default-branch question;
  three older lines still said a landed resume runs "only the tail"; 4b's resume row now branches on landed;
  "the tail" is defined per shape; plus four notes (step 11's pull-failed cell, step 7's *Reference* offer, a
  repeat `pr:` commit, `/fix-next`'s step-10 column).
- **Flagged, not fixed:** seven older points → TASK-406. The re-read's thirteen fixes were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and two of its points fail silently — a queued or pull-failed merge never reaches step 9, so a hybrid project's remote issue is never closed, and an undetermined default branch at step 8 prints `nothing was closed` after `done` was committed — while TASK-404's points are places to guess in `regen` text with no reported failure behind them. Keys 6 (both `contract-drift`) and 7 (both P2) did not discriminate. TASK-405 is out of the pool: its acceptance is a decision for the user
- step 3 — verified: held. All eleven hold against close.md: (1) step 4 needs <default> only when the branch copy reads done, so in place the default branch is first needed at step 8, after step 7 committed; (2) step 2 calls --no-pr a skipped prompt while steps 7, 8, 10 and the container close read it as no commit; (3) the worktree park 'ends there' but step 12 must still print; (4) the deferred path omits 11 and 12; (5) step 11's EPIC hint ignores tasks parented to the epic; (6) no PR command or pr:-commit subject; (7) no gh merge strategy, no local branch delete in place; (8) a queued or pull-failed merge never reaches step 9; (9) a bare STORY id is undefined; (10) step 7's ask and (11) 5b's interactive blocker have no answer-less path. Point 6's commit subject is new, so AGENTS.md's commit-shape list gains it (register-on-introduce)
- step 3b — planned: /tasks plan --no-grill (more than one file, seven criteria, a decision already recorded)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2, 4, 4b's shape, 5, 5b, 5c, 6, 7–12 and the container step 3), skills/tasks/SKILL.md (the default-branch sentence) and AGENTS.md (the commit-shape list gains `TASK-NNN: pr <n>`); every step number kept; no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read of the restructured file raised none of the eleven (record under Human test plan); its findings in new text were fixed, older ones spawned as TASK-406
- step 7 — respecced work-tracking (requirements changed: new *A task close settles its shape before anything is written*; close commit; merge gate; post-close tracker sync and hints) and change-review (scope routing: an unanswered blocker refuses the close)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

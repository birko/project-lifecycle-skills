---
id: TASK-400
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-C2]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# `tasks` `close`: six older points the second cold read found once TASK-394's were fixed

> Spawned from TASK-394 on 2026-11-15.

## Context

TASK-394 fixed the first cold read of `close` and re-ran it on the fixed text (`claude -p --disable-slash-commands
--allowedTools "Read" "Grep" "Glob" < brief.txt`, cwd `%TEMP%/d394`, the same brief as `%LOCALAPPDATA%/Temp/drev/close`;
the runner listed no skills). None of the first read's points came back. The six below are in text TASK-394 did not
touch, so they are filed as a group here rather than widening it. Line numbers are the fixed text's, at TASK-394's
commit. The reader's words, abridged to the claims:

1. **A deferred merge cannot re-enter at step 8.** Edge cases and step 8 say a deferred close resumes with
   `/tasks unblock` and a re-close that "re-enters at step 8 and merges". A deferred task reads `in-progress` on its
   branch, and step 4 jumps to step 8 only when the branch copy reads `done`, so the re-close runs 5, 5b and 5c again,
   merge question included.
2. **Chained verbs write the dashboard onto a task branch.** Step 10's table writes nothing for a task branch left
   unmerged, but step 6's deferral runs `/tasks block`, which regenerates the dashboard and leaves it for "the caller's
   own commit", and 5d's spawn chains triage and `/feature status`. In place on `task/TASK-NNN` triage's worktree guard
   does not apply, so `tasks/README.md` lands on the task branch; in a worktree `status.md` is written there. Step 7's
   unattended staging does not say whether these files belong in the commit.
3. **The SHA backfill cannot ride in the merge as described** (step 7): a staged edit to the task file blocks checking
   out the default branch, and cannot ride in a host-side `gh pr merge`.
4. **The verify-park bullets are out of order.** "Commit the finished work" comes before "run 5a/5d before parking";
   5d spawns files and edits the origin task, so either the bullets are out of order or 5d's files miss the park commit.
5. **Two report rules point at nothing definite.** The 5d contract row says "both report lines go in step 12" over a
   cell naming three outcomes; a STORY/EPIC close confirms "(step 12 format)", which requires a 5d line though 5d is
   tasks only.
6. **A missing `.config.yml` has no answer-less path on the close route.** SKILL.md says another verb running first
   "asks the user"; the unattended fallback (`local`, annotated) lives only in `new.md` § *Mode detection flow*, and
   nothing on the close path points there.

## Acceptance criteria

- [x] Each of the six points is fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the six points in its report. Record how the runner was obtained
      **Passed 2026-11-15:** `claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, cwd
      `%TEMP%/d400` holding only `skill/` (a copy of `skills/` with the six fixes) and the original brief; coldness
      check: "None. There's no Skill tool here". None of the six came back. It raised 12 new points: three about
      wording TASK-394 and this task wrote (the `pr:` backfill pointer in step 6, the *nowhere* rows against triage's
      new `task/*` rule, and the 5b refusal's "nothing written" after step 5 has written) were fixed here and not
      re-read cold; the other eleven are older text, filed as TASK-401

## Outcome

| Point | Fix |
|---|---|
| 1 | The deferred-merge resume (step 8 and Edge cases) now says what happens: the task reads `in-progress`, so the re-close runs the gate again from step 5 and 5c asks again (merging with no answer), and step 8 merges what that decides. The gate re-running is right: the default branch may have moved while the merge waited |
| 2 | triage refuses a `task/*` checkout in place as well as a linked worktree (same per-branch conflict); `spawn` step 6 skips `/feature status` on a task branch and names the command for after the merge; close step 7's staging says no generated file is written there |
| 3 | The in-place SHA backfill moves to step 8: merge `--no-commit`, write the SHA, `git commit --no-edit`, as the worktree path already did; step 7 stages nothing for it. Step 6's pointer follows |
| 4 | The park bullets run in order: 5b checks, 5a, 5d, then the park commit, which therefore carries what 5d spawned |
| 5 | The 5d contract row says every line its answer-less paths print goes to step 12; a container close's confirmation drops the task-only `out-of-scope:` and `ci:` lines |
| 6 | SKILL.md § *Mode* points at `new.md` § *Mode detection flow* for the answer-less path (`mode: local`, annotated) |

**Siblings.** The triage rule's other statements: SKILL.md (*No verb regenerates*), AGENTS.md (*Two exceptions*),
`feature` `review` step 5b's pointer, and the `work-tracking` dashboard requirement, all now name the in-place
`task/*` case.

**Step 6 split.** The guard is the cold re-read: before, the six points; after, none of them. Prose, so no lint case.

**Judgement calls.**
- *Document the deferred re-close as re-running the gate, rather than teach step 4 to skip to step 8.* A shortcut
  would merge code whose gate ran before the wait; re-running is the stricter reading and costs only time.
- *A task branch in place is treated like a worktree for generated files*, because the conflict the worktree rule
  prevents is per branch, not per folder.
- *Converging.* Three cold reads of `close.md` found 31, 12 and 12 points. TASK-401 carries the eleven older ones and
  a note that splitting the file by close shape may beat another point-by-point round; that is the user's call.
- *Specs*: `work-tracking` (spawn, close commit, merge gate, test plan, containers, unattended, dashboard) and
  `feature-lifecycle` (no requirement change) restamped to `97c1ab7`; neither had source drift.

## Implementation plan

_Populated by `/tasks plan TASK-400` — leave empty until then._

## Progress log

- step 2 — picked; ranked above TASK-393 because it is the merge gate again (key 1/2: point 1 makes a deferred re-close ask the merge question the text says it skips), and its six points are already narrowed to one verb (key 4); keys 6–8 tie
- step 3 — verified: all six held against close.md, block.md, spawn.md, triage.md and SKILL.md
- step 3b — planned inline: one fix per point, siblings of the triage rule, cold re-read, respec
- step 4 — layer: local
- step 5 — close.md, triage.md, spawn.md, SKILL.md fixed; triage-rule siblings in SKILL.md, AGENTS.md, feature review
- step 6 — cold re-read: none of the six back; 12 new, 3 own-wording fixed here, 11 older to TASK-401
- step 7 — work-tracking and feature-lifecycle respecced/restamped to 97c1ab7
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

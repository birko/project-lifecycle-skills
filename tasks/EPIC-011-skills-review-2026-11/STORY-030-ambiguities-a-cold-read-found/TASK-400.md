---
id: TASK-400
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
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

- [ ] Each of the six points is fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the six points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-400` — leave empty until then._

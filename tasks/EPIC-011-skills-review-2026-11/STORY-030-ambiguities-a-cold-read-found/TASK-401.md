---
id: TASK-401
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

## Acceptance criteria

- [ ] Each of the eleven points is fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the eleven points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-401` — leave empty until then._

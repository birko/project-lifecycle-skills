---
id: TASK-406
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

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-406` — leave empty until then._

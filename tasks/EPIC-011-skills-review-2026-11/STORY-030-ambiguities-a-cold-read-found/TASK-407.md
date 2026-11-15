---
id: TASK-407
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
findings: [DRILL-1115-C5]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: twelve older points the fifth cold read found once TASK-406's were fixed

> Spawned from TASK-406 on 2026-11-15.

## Context

TASK-406 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-406's seven came back; the points about text TASK-406 and TASK-401 wrote were fixed there. These twelve are in
older text (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-406.md`; abridged, with its item numbers):

1. **(1.1)** SKILL.md says `close` regenerates `tasks/README.md` on the default branch; step 10 writes nothing there
   with an upstream.
2. **(1.2)** A 5b blocker while parking at `verify` refuses with "status unchanged", but step 5 has already written
   `verify`, which the refusal's list of uncommitted writes leaves out.
3. **(1.4)** 5c's unattended merge rests on "every gate has already run", while 5b skips "docs/renames/one-liners".
4. **(1.5)** 5d's "never close with the bullet unowned" against `spawn`'s own exits (a Context note when acceptance
   cannot be stated; `/feature new` for a capability).
5. **(2.1)** `--force` points at *Edge cases*; its behaviour is in § *Closing a STORY / EPIC* step 2.
6. **(2.4)** SKILL.md counts "eleven files" refusing `--across`; there are fifteen.
7. **(3.1)** Unattended, step 7's "the change set" is undefined.
8. **(3.2)** An unmerged-close resume goes "straight to step 8": whether 4b, 5a's `ci:` line and step 12 run is unstated.
9. **(3.3)** A resumed merge's `pr:` backfill needs the work commit's SHA, which nothing recovers in a new session.
10. **(3.7)** "Non-trivial" (5b) has no test, even unattended, and skipping 5b removes the verdicts 5c relies on.
11. **(3.8)** A container close never reads the container's own status; re-closing a `done` STORY has no path.
12. **(4.1, 4.2)** `spawn`'s `/feature new` offer and chain, reachable from an unattended 5d, have no answer-less path,
    and step 2's 5d row covers only `spawn` step 4 and `new.md`.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the twelve points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-407` — leave empty until then._

---
id: TASK-412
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
findings: [DRILL-1116-C10]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: eight older points the eleventh cold read found once TASK-411's were fixed

> Spawned from TASK-411 on 2026-11-16.

## Context

TASK-411 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-411's seven came back. Its points in text TASK-411, TASK-410 or TASK-408 wrote were fixed there (and one, the
single-branch stop clashing with the not-checked-out stop, the close review had caught too). These eight are in older
text (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-411.md`; abridged, with its item numbers):

1. **(4.1, type 4)** `spawn.md`'s edge case "Discovered during `/tasks close` — spawn first, *then* re-ask whether the
   origin can close" names a question close.md never puts, with no answer-less outcome.
2. **(2.3, 4.2, type 4)** Step 6's deferral runs `block --on <TASK-NNN>`; `block.md`'s "Blocking on a cancelled task —
   warn … Confirm intent" has no answer-less outcome, and close's `block` exception covers only its in-progress
   confirmation.
3. **(1.3)** Step 7's empty reply: "no answer → commit" against "Accept empty input as skip", unconditional although
   Skip is not offered on a task branch.
4. **(2.2)** Step 2's 5d row names "spawn's three exits that would leave no id"; spawn has more (step 1's "just do it"
   exits, step 3's back-to-`/feature decide` lane) with no path from a close.
5. **(3.1)** A deferral on a task reading `verify` (a re-close) or `todo` (no `HEAD` copy): "`status:` stays
   `in-progress`" does not say whether to write `in-progress`.
6. **(3.2)** "A reset step an automated check proved is re-run": nothing in the plan format records which tick came
   from which check.
7. **(3.3)** 5d's spawn can block the closing task (spawn's prerequisite lane, its step 5); step 6 then writes `done`
   beside the new `blocked:`.
8. **(minor)** Step 12's `out-of-scope:` line on an unmerged-close resume, which skips 5d: zeros, omitted, or
   "skipped".

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      eight fixed (see the plan)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows a rule already stated
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Nine older points the re-read of this fix raised (report kept as `%LOCALAPPDATA%/Temp/drev/close/report-412.md`,
  items 1, 3, 4, 6–11), **not filed**: the user asked whether the `close` re-reads were going in circles (they find
  8–11 new points a round without converging), and whether to file them, apply AGENTS.md's two-reader rule, or split
  `close.md` is the user's call, put to them in the run's report

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the eight points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said it had no Skill tool and no skills loaded. It raised none of the eight. Of its eleven points,
      two were in text this task wrote: one the close review had already caught (the reset bullets' pointer), one fixed
      here (step 6 runs spawn's scope steps 2–4, not 1). **That fix and the review's were not re-read.** The other nine
      are listed under Out of scope, not filed.

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision.

- **1** — spawn's close edge case asks nothing: the close goes on, and its step 6 judges the origin's criteria.
- **2** — block's cancelled-dependency warning gets its question and an answer-less path: block without the
  dependency, the reason keeping the id, and report it.
- **3** — an empty reply at step 7 is Skip only where Skip is offered; elsewhere it is no answer (commit).
- **4, 7** — spawn gains one *From a close* table: every lane and exit ends with an id, the do-it-now exits are
  unavailable, a prerequisite never blocks the origin, a decision to reopen is filed blocked like a capability; close's
  5d row points at it.
- **5** — a deferral writes `status: in-progress` whatever the task read.
- **6** — a check-proved step names its check in its `Passed` line, and a reopen re-runs only those.
- **8** — step 12's `out-of-scope:` line on an unmerged-close resume says it was not swept.

## Outcome

`close` settles eight older points, two of them questions an unattended close reached with no answer-less path.
`spawn`'s close edge case no longer re-asks anything: the close goes on and step 6 judges the origin. `block`'s
cancelled-dependency warning has its question and an answer-less path (block without the dependency, the reason
keeping the id), is checked before anything is written, and `close` never passes a cancelled task to it. `spawn` gains
one *From a close* table: every lane ends with an id, the do-it-now exits are unavailable, and nothing it does blocks
the closing task. A deferral writes `in-progress` whatever the task read. A check-proved step names its check in its
`Passed` line, so a reopen knows what to re-run (never a drill). Step 7's empty reply and no reply are told apart, and
step 12 says when a resume did not sweep.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the eleventh read raised the eight, and a read of this fix raised none of them.
- **Judgement calls:** no owner decision. A prerequisite found at close never blocks the origin (step 6 already judges
  the origin's criteria, and blocking would put `done` beside `blocked:`). A cancelled dependency is dropped, not
  written, when nobody answers: a dependency that can never clear is a decision nobody made.
- **Close review:** no blocker. Fixed its warnings: block's question is anchored in its step 4 and has all three
  outcomes, and close never reaches it; no reply versus an empty one at step 7; the check-proved rule reads the latest
  `Passed` line and excludes drills; the spec covers every close, not only unattended; 5c says step 6 *writes*
  `in-progress`; block's confirm line names a dropped dependency.
- **Flagged, not fixed:** nine older points from the re-read, listed under Out of scope and not filed, pending the
  user's call on how to stop the `close` re-read chain.

## Progress log

- step 2 — picked by the user ("pick 412"); it also ranks first by the keys: key 2 (reachability), `close` runs on every task and points 1 and 2 are questions an unattended close reaches with no answer-less path, above TASK-404's places to guess in `regen`
- step 3 — verified: held. All eight hold as written: spawn's close edge case re-asks a question close never puts; block's "Confirm intent" has no answer-less path; step 7's empty reply is both no answer (commit) and Skip; spawn's do-it-now exits and decision-reopen lane have no close path; a deferral on a `verify` or `todo` task leaves the status unstated; no record says which tick a check proved; spawn can block the closing task before step 6 writes `done`; step 12's `out-of-scope:` on a resume that skipped 5d
- step 3b — planned: /tasks plan --no-grill (three files, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 5, 6, 7, 12), skills/tasks/verbs/spawn.md (step 3's *From a close* table, the close edge case), skills/tasks/verbs/block.md (the cancelled-dependency edge case); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 7 — respecced work-tracking (spawn from a close: every lane ends with an id, none blocks the closing task); change-review restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the eight (record under Human test plan); its one finding in new text was fixed, nine older ones listed and not filed (the user's call)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

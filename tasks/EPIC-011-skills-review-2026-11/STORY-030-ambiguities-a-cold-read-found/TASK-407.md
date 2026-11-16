---
id: TASK-407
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

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      twelve fixed (see the plan)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows a rule already stated (the plan names the precedent)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-408 — nine older points the re-read of this fix found in text this task did not write

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the twelve points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no skills were registered and it had no Skill tool. It raised none of the twelve, and
      reported no question without an answer-less path. Of its eleven points, two were in text this task wrote, fixed
      here (the container's own-status check ran before the children check; whether step 12 reports after a refusal).
      **Those fixes were not re-read.** Nine older points went to TASK-408 (report kept as `report-407.md`).

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision: each
fix follows a rule already stated (the precedent is named per point).

- **1** — SKILL.md's dashboard sentence: `close` regenerates it on the default branch only with no upstream (step 10).
- **2** — 5b's refusal and its contract row: no status is *committed*; a `verify` park's status joins the list of
  uncommitted writes, which step 4 then reads as unwritten.
- **3, 10** — 5b's skip gets a test (*trivial* = the diff changes nothing anyone runs or follows: a pure rename, formatting,
  a meaning-preserving typo; prose a reader follows as instructions is code). `--unattended` never skips (a contract
  row). A skip prints `review axes: skipped — trivial: <which>`, and 5c's "every gate" reads "every gate that applies".
- **4, 12** — spawn's exits reached from close 5d get answer-less paths that still leave an id: the capability lane
  files the task `todo` with `blocked: decision pending: /feature new …` (spawn step 6's own precedent for an undecided
  row); the "cannot state acceptance" exit, from 5d, files the task with one criterion — write its criteria or cancel
  it — since a note on a closing origin is read by nobody; step 6's `/feature new` offer is not run and is reported.
  Close's 5d row names all three.
- **5** — `--force` points at § *Closing a STORY / EPIC* step 2.
- **6** — SKILL.md drops the count ("each refusing verb's file").
- **7** — the unattended change set: on a task branch, every dirty path in that checkout but generated files; on the
  default branch, the paths the task file names as changed. A dirty path it cannot attribute there → refuse and report,
  as 5b's refusal does.
- **8** — step 4's unmerged-close resume: 4b and 5a run; 5, 5b–7 do not; then 8 from where step 4 says, then 9–12 by
  how the merge ended. 5a's parenthetical names the resume.
- **9** — the work commit is `task/TASK-NNN`'s tip on the no-upstream shapes (nothing commits on the branch after
  step 7), so local merge and the tail's step 3 read it with `git rev-parse --short task/TASK-NNN` in any session.
- **11** — a container close reads its own status first: already the status step 2 would write → `nothing written`,
  stop (no question, so no contract row).

Risks: the 5b test must not loosen this repo's own practice (prose is the product, so almost nothing here is trivial);
point 7's refusal leaves step 6's status uncommitted, which step 4 already handles.

## Outcome

`close` settles twelve older points. The review gate's skip now has a test: a diff is *trivial* only when it changes
nothing anyone runs or follows (a pure rename, formatting, a typo that keeps the meaning), prose a reader follows as
instructions never is, an unattended close never skips, and a skip is printed rather than read as a pass. That also
makes 5c's unattended merge rest on verdicts that actually ran. A resumed merge recovers the work commit for `pr:`
from the task branch's tip, which nothing commits past on the no-upstream shapes, so a new session reads the same
SHA. The unattended commit says what its change set is, and refuses rather than staging a dirty path the task file
does not name. An unmerged-close resume says which steps run (4b and 5a; not 5 or 5b–7). `spawn`'s three exits that
would leave a 5d bullet without an id (a new capability, acceptance it cannot state, the `/feature new` offer) each
have an answer-less path from a close that still files a task. A container already at its status writes nothing.
Smaller: 5b's refusal says no status is committed and names a park's `verify`; `--force` points at the step that says
what it does; SKILL.md's dashboard sentence names the upstream case and drops a count that was wrong.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the fifth read raised the twelve, and a read of this fix raised none of them.
- **Judgement calls:** no owner decision. The trivial test was written narrow (the stricter option), and unattended
  never skips, rather than leaving "non-trivial" to the closer's judgement. The capability lane from a close files a
  blocked task (spawn step 6's precedent for an undecided row) rather than minting an unblocked one, which would
  implement unapproved scope, or leaving the bullet unowned, which 5d forbids. The unattended change set refuses on an
  unattributable dirty path rather than staging everything.
- **Siblings fixed:** `CONVENTIONS-universal.md`'s copy of the old skip list ("docs, renames, one-liners").
- **Close review:** no blocker. Fixed its warnings: spawn blocks through `/tasks block` instead of writing
  `blocked:` by hand; the container's own-status check reads `HEAD`'s copy, so an uncommitted flip is committed rather
  than stranded, and names `--force`; the change set is settled before steps 10–11 on *single-branch*; step 7's "no
  generated file" is scoped to a task branch; the resume's skip reads "5 and 5b–7"; the specs carry the full SHA.
- **Flagged, not fixed:** nine older points → TASK-408. The re-read's two fixes and the review's fixes were not
  re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and point 9 leaves a resumed merge unable to recover the work commit's SHA for `pr:` (a silently wrong record, key 3), while TASK-404's points are places to guess in `regen`, which runs at story close; above TASK-395/396, which run once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All twelve hold as written: SKILL.md:440's dashboard sentence; 5b's "status unchanged" after step 5 wrote `verify`; 5c's "every gate has run" beside 5b's untested skip; 5d's "never unowned" against spawn's Context-note exit, its capability lane and step 6's offer (none with an answer-less path, and 5d's contract row names only spawn step 4 and new.md); `--force`'s pointer; SKILL.md's "eleven files" (no fixed count is true); step 7's unattended "change set"; step 4's resume skipping 4b, 5a and 12 unstated; the `pr:` SHA unrecoverable across sessions (fixable: the branch tip is the work commit on the no-upstream shapes); a container close reading no own status
- step 3b — planned: /tasks plan --no-grill (three files, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 4, 5a, 5b, 5c, 7, local merge, the worktree tail's step 3, the container close's step 1), skills/tasks/verbs/spawn.md (steps 3, 4, 6), skills/tasks/SKILL.md (points 1, 6); sibling: skills/new-project/templates/CONVENTIONS-universal.md's copy of 5b's skip list; no automated test reads prose, so the check is the cold re-read
- step 7 — respecced work-tracking (the review's trivial skip; spawn's exits from a close; the unattended refusal, skip and change set; a container already at its status) and change-review (the trivial skip); project-baseline restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the twelve (record under Human test plan); its two findings in new text were fixed, nine older ones spawned as TASK-408
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

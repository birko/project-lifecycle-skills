---
id: TASK-411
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
findings: [DRILL-1116-C9]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: seven older points the tenth cold read found once TASK-410's were fixed

> Spawned from TASK-410 on 2026-11-16.

## Context

TASK-410 re-ran the cold read of `close` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-410's fourteen came back as filed, and it found no question without an answer-less path. Its points in text
TASK-410, TASK-409 or TASK-408 wrote were fixed there. These seven are in older text (report kept as
`%LOCALAPPDATA%/Temp/drev/close/report-410.md`; abridged, with its item numbers):

1. **(6, a command bug)** Remote merge's no-PR path undoes a refused push with `git reset --merge`, "back to
   `<upstream>`", but `git reset --merge` with no commit resets to `HEAD`, the merge commit: it undoes nothing. The
   command needs `<upstream>`.
2. **(2)** A re-close of a task under an all-`cancelled` STORY that ends `done` "reopens nothing" (step 5's park
   roll-up), while the container rule makes a mix of `done` and `cancelled` children `done`; the parent stays
   `cancelled` beside a `done` child, and triage does not flag it.
3. **(4)** A `single-branch` project holding a `task/TASK-NNN` branch (the declaration changed after a pick) matches
   the *single-branch* and *in place* rows; step 7's table says commit "on `<default>`", its bullet "to the current
   branch".
4. **(7)** The early 5b checks at a park: "an interactive closer may decide to leave them" gives no criterion.
5. **(8)** 5b's **Record it** names no section for the deferral.
6. **(9)** Step 5's "prove a tool can't assert it" and "Authoring belongs to [[populate-tests]] — chain it": whether
   `close` itself writes the check, and chaining `populate-tests` has no row in step 2's `--unattended` table.
7. **(10)** `triage.md:10-12`'s "Skip it and say so in one line" — which it, and which case.

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      seven fixed (see the plan)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows a rule already stated, or takes the stricter option
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-412 — eight older points the re-read of this fix found in text this task did not write

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said it had no Skill tool and no skill list. It raised none of the seven. It read the fix before
      the close review's blocker was fixed and raised that same clash (the new single-branch exemption against the
      not-checked-out stop). Its points in text this task, TASK-410 or TASK-408 wrote were fixed here (spawn's steps 1–4
      do ask, on their answer-less paths; the deferred-merge sentence per shape). **Those fixes and the review's were not
      re-read.** It raised two questions with no answer-less path, both in older text; with seven others they went to
      TASK-412 (report kept as `report-411.md`).

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision.

- **1** — `git reset --merge <upstream>`, with why the target matters.
- **2** — a `done` re-close under a parent `cancelled` by its children: step 5's roll-up names the exception, step 11
  suggests the parent's own close (which flips it by the container rule) and prints a line.
- **3** — a fifth non-shape stop: `single-branch` declared with the checkout on `task/TASK-NNN`; a branch not checked
  out does not stop and is named. Step 7's bullet points at the settled row.
- **4** — the early 5b checks at a park always run (the stricter option: no test existed for the choice).
- **5** — a recorded deferral goes in `## Outcome` as a fixed line.
- **6** — `close` writes no check; it chains [[populate-tests]] attended and nothing unattended (a contract row), and
  an unautomated assertable step parks the close and is reported `automatable`.
- **7** — triage's sentence: who runs the check where, and that the regen is what is skipped.

## Outcome

`close` settles seven older points. Remote merge's undo after a refused push now names its target
(`git reset --merge <upstream>`); without it the reset kept the unpushed merge it claimed to undo. A `single-branch`
project whose checkout or session sits on `task/TASK-NNN` stops with a line instead of matching two shapes, and a
leftover branch elsewhere is named. A `done` re-close under a parent `cancelled` by its children gets a suggestion to
close that parent, and triage gains the matching *parents out of step* row. The early review at a park always runs; a
recorded deferral has a fixed line in `## Outcome`; an unattended close writes no check and reports an assertable step
it could not automate; triage's skipped-regen sentence says what it skips.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the tenth read raised the seven, and a read of this fix raised none of them.
- **Judgement calls:** no owner decision. The park's early review always runs and an unattended close authors no
  check (both the stricter option: neither choice had a test). The single-branch stop leaves the task branch to a
  person rather than merging or deleting it.
- **Siblings fixed:** triage's audit table (the `cancelled`-with-`done`-child row); the Edge cases' deferred-merge
  resume line.
- **Close review:** one blocker (the single-branch exemption against the not-checked-out stop), fixed by scoping that
  stop. Its warnings fixed: step 12 defines the `automatable` and leftover-branch lines; the stop covers a worktree
  session; triage gains the row; the duplicate parent hint is folded. It confirmed `--merge <upstream>` is the right
  reset here.
- **Flagged, not fixed:** eight older points → TASK-412, two of them questions with no answer-less path (a `spawn`
  edge case and a `block` edge case reached from close). The re-read's fixes and the review's were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 1 (severity): point 1 is a wrong result — after a refused push, `git reset --merge` with no target leaves the unpushed merge on the local default branch, which the text says it undoes — and key 2: `close` runs on every task, while TASK-404's points are places to guess in `regen`; above TASK-395/396, which run once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All seven hold as written: `git reset --merge` with no commit resets to `HEAD` (the merge commit); a `done` re-close leaves a `cancelled` parent beside a `done` child; a single-branch project's checkout on `task/TASK-NNN` matches two rows; the park's early-review choice has no test; **Record it** names no section; `close` vs `populate-tests` authoring, with no unattended row; triage's "Skip it" has no clear antecedent
- step 3b — planned: /tasks plan --no-grill (two files, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 4b's stops, 5, 5b, 7, remote merge, step 11) and skills/tasks/verbs/triage.md; no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 7 — respecced work-tracking (an unattended close authors no check); change-review restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the seven (record under Human test plan); its findings in new text were fixed, eight older ones spawned as TASK-412
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

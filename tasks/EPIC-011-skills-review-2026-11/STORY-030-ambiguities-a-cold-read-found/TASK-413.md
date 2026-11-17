---
id: TASK-413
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
findings: [DRILL-1116-C11]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: the eight points two independent cold readers both raised

> Filed 2026-11-16 from a two-reader drill of `close`, run at the user's request to stop the one-reader chain
> (TASK-406 → TASK-412), whose reads each found 8–11 new points without converging.

## Context

**Why two readers.** Each one-reader cold read of `close` since TASK-406 fixed its points and found 8–11 new ones, about
one or two in the previous round's own text: a 1000-line procedure has far more weak spots than a reader reports, so each
read samples a different ten. AGENTS.md § Comments already names the fix for exactly this ("'no finding from anyone' never
terminates"): a point counts when two independent cold readers both raise it. The user chose that rule over filing
every point (2026-11-16).

**The drill.** Two readers, each `cd %LOCALAPPDATA%/Temp/drev/<close-a | close-b> && claude -p
--disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each folder holding a fresh copy of `skills/`
at `d9a7af7` and the same brief as every earlier `close` read; coldness check: both said no Skill tool and no skills
were registered. Reports kept as `%LOCALAPPDATA%/Temp/drev/close/report-2r-a.md` and `report-2r-b.md`. TASK-412's
re-read (`report-412.md`), a third cold reader of nearly the same text (before TASK-412's last two review fixes), is
counted as an independent reader too; points 4–8 below rest on it plus one of A or B.

**Shared points** (reader items in brackets):

1. **(A3, B3a, 412-7)** *Upstream in place* with the task branch in the main copy but the checkout on `<default>`:
   the not-checked-out stop is scoped to no upstream, so nothing stops, and step 7 would commit on the tracked default
   branch.
2. **(A5, B1b)** 5c's scope does not exclude a `verify` park, which skips it; read alone, 5c asks the merge question on
   a park.
3. **(A8, B2a)** 4b's resume row says "step 8's step 2"; step 8 has no step 2 — it means the **worktree tail**'s.
4. **(B1a, 412-3)** A worktree close with the main copy on another branch meets two stops with different lines: the
   worktree check's **failed-close** line and the unrelated-branch stop.
5. **(A1, 412-4)** *Upstream worktree*: the tail runs after **remote merge** has landed, but its step 1 (**not left**,
   "nothing was merged") and step 2 (**merge-failed**, "`<default>` does not") print lines that are false then, and
   step 9 skips the remote close as for an unmerged close.
6. **(B1c, 412-10)** Step 6's scope question: close.md gives no outcome for any of its three attended answers, and
   "fold the residue back in now" is an option the *From a close* table says is unavailable.
7. **(B3e, 412-11)** 5d's attended offer to spawn a work bullet: no outcome when the user answers **no**.
8. **(B3c, 412-9)** Remote merge's no-PR path runs "as **local merge** does", whose branch delete, remote-branch delete
   and PR close then precede the push; a refused push and the reset could leave the work on no branch, and the
   *upstream in place* cell deletes the branch a second time.

**Not filed: points only one reader raised** — A: 2, 4, 6, 7, 8 (the deferred-cell and Pause/5d references), 9; B: 1d,
2b, 2c, 2d, 3b, 3d, 3f, 3g, 3h; 412: 1, 6, 8. By the rule they are a reader's sample, not findings; they stay in the
reports, and a later drill that raises one again under the same rule files it.

## Acceptance criteria

- [x] Each of the eight points is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The one-reader points listed above (not findings under the two-reader rule)
- Restructuring `close.md` so its shapes × outcomes are explicit tables — a separate decision, not filed yet

## Human test plan

- [x] Re-run the two-reader drill (two cold readers, the same brief, `skills/` at the fix). Expected: none of the eight
      raised by both; a new point counts only if both raise it. Record how each runner was obtained
      **Passed 2026-11-17.** Runners: `cd %LOCALAPPDATA%/Temp/drev/<close413-a | close413-b> && claude -p
      --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each a fresh copy of `skills/` and the
      same brief; coldness check: both said no skills were loaded and no Skill tool. Neither raised any of the eight. They
      read the fix before the close review's corrections; one point both raised (step 12's out-of-scope line for a close
      that stopped before 5d), in recent text, is fixed here. **The review's corrections and that fix were not re-read.**
      One-reader points stay in `report-413-a.md` / `report-413-b.md` under `drev/close`, unfiled.

## Implementation plan

Drafted inline 2026-11-17 (eight points in one file, each fix following a rule close.md already states; no owner
decision). 1: the not-checked-out stop applies with or without an upstream. 2: 5c skips a park. 3: name the worktree
tail's step 2. 4: the unrelated-branch stop is for a session in the main copy; a worktree close prints its failed-close
line. 5: after the PR path's landed merge, a tail stop is *pull failed*. 6: step 6's three scope answers get outcomes.
7: a No to 5d's spawn offer is *decided not to do*, with the user's reason. 8: the no-PR path deletes the branch only
after its push.

## Outcome

`close` settles the eight points two cold readers both raised. An upstream task branch that is not checked out now
stops the close instead of letting it commit on the tracked default branch. A park skips 5c's merge question; the
worktree tail's step 2 is named; a worktree close with the main copy elsewhere prints one stop line. After a PR merge
lands, a stop in the upstream worktree's tail reports the landed *pull failed* outcome, with a fix fitting the step.
Step 6's scope answers each have an outcome; a No to 5d's spawn offer, now worded, records a decision with the user's
reason. Without a PR mechanism the task branch is deleted only after the push succeeds.

- **Step-6 split:** 0/0 — prose; the lint is a contract pin. Evidence: the two-reader drill raised none of the eight.
- **Judgement calls:** *fold the residue back in* stops the close rather than doing the work (nothing more is done once
  the gate has run, as spawn's *From a close* table says).
- **Close review:** no blocker; its warnings fixed (the 5d offer's words; the fold stop's uncommitted files named; the
  no-PR worktree delete left to the tail's step 5; *pull failed* scoped to the PR path; the pull-failed line's fix per
  step; a wrong shape sentence removed; step 12's pick line).
- **Flagged, not fixed:** none filed; one-reader points stay in the reports under the two-reader rule.

## Progress log

- step 2 — picked by the user ("413"); it also ranks first by the keys: key 1/2, point 1 lets `close` commit onto the tracked default branch on an upstream project, and `close` runs on every task; above TASK-414 (`regen`). TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: all eight hold at HEAD as filed
- step 3b — planned inline (one file, eight points with stated precedents)
- step 4 — layer: local
- step 5 — fix in skills/tasks/verbs/close.md (4b's resume row, stops, 5c, 5d, step 6, step 8's upstream worktree cell and no-PR path, the pull-failed line, step 12); lint OK (20 skills)
- step 6 — 0/0 (prose); evidence the two-reader drill (record under Human test plan)
- step 7 — respecced work-tracking (the no-PR delete order, the not-checked-out stop with an upstream, a landed tail stop); change-review restamped
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

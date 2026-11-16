---
id: TASK-413
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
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

- [ ] Each of the eight points is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The one-reader points listed above (not findings under the two-reader rule)
- Restructuring `close.md` so its shapes × outcomes are explicit tables — a separate decision, not filed yet

## Human test plan

- [ ] Re-run the two-reader drill (two cold readers, the same brief, `skills/` at the fix). Expected: none of the eight
      raised by both; a new point counts only if both raise it. Record how each runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-413` — leave empty until then._

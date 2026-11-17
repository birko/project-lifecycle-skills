# /tasks close — the merge gate (→ `done`, or `verify`)

Flip a TASK to `done` — or to `verify` when its Human test plan hasn't been run yet (step 5). In hybrid mode, also close the linked remote issue.

## Steps

1. **Find task root**: [SKILL.md](../SKILL.md) § *Shape detection*.

2. **Parse args**:
   - `<ID>` — required. Can be `TASK-001` or just `001` if unambiguous across all task IDs in the project.
     When `001` names more than one item (`TASK-001` and `STORY-001`, say), list them and stop: nothing is written,
     and the close is re-run with the full id. **An id that resolves to a STORY or an EPIC is exactly `--story` or
     `--epic`** (§ *Closing a STORY / EPIC*), so the bare `/tasks close STORY-NNN` that step 11 and triage suggest
     runs the container close.
   - `--no-pr` — **commit nothing and merge nothing**: step 7 and step 8 are skipped, and the files the close writes
     are left uncommitted and named in step 12, as step 10's table says. **Refused on a task branch** (shape *in
     place*, *worktree* or either *upstream* shape, step 4b): print `close: --no-pr cannot close TASK-NNN on
     task/TASK-NNN — its merge is what makes done true` and write nothing, since a `done` left uncommitted on a branch
     nothing merges is a status no gate checked (decided by the user, 2026-11-15, TASK-401).
   - `--story <STORY-NNN>` — close a STORY instead.
   - `--epic <EPIC-NNN>` — close an EPIC instead.
   - `--force` — with `--story`/`--epic`, close even when open children remain (§ *Closing a STORY / EPIC* step 2 says what it writes).
   - `--unattended` — **no user is present to answer anything.** Passed by [[fix-next]], which drives
     this verb as its merge gate. It is a **declared** flag and never inferred: whether a human is
     watching is not readable from the repo, and a close that guesses wrong either hangs on an offer
     nobody can take or silently drops work.
     **Every step below that can stop for input defines its unattended behaviour, and this list is the
     contract** — a flag that promises "nobody is present" while one step still asks is worse than no
     flag, because the run blocks in the one configuration nobody tested:

     | Step | Interactive | `--unattended` |
     |---|---|---|
     | 4 | already `done`/`cancelled` → ask "reopen and re-close?" | **refuse and report.** Never silently reopen a closed record |
     | 4 (uncommitted `done`/`verify`) | read `HEAD`'s status and run the close again, gate included | **the same.** It is not the closed record the row above refuses |
     | 4 (blocked) | ask "Unblock it and close?" | **refuse and report** (`not closed: … is blocked`), write nothing. Never clear a block nobody asked to clear |
     | 5 | unfilled plan → "confirm it's `N/A` or fill it": the user answers `N/A` with a reason, has the steps written, or pauses — there is no "proceed as it is" | **resolve it**: write the steps, or `N/A` with the reason. Ask nothing about whether a step ran: real manual steps not run, or failed, ⇒ `verify`, never `done` |
     | 5 (a step a tool could assert, not yet automated) | chain [[populate-tests]] to author the check, with its own questions | **chain nothing**: the step stays *not run*, the close parks at `verify`, and step 12 names it `automatable` |
     | 5 (a drill pass with no acquisition line) | ask how the runner was obtained | **untick it, add the `Incomplete` line, and park at `verify`.** Never write an acquisition line nobody gave: a guessed one is the false record the check cannot catch |
     | 5 (`verify` park) | offer to push and open the PR "awaiting sign-off" | **push and open it.** A PR it cannot open (no PR mechanism, no client here) → the branch pushed and `PR not opened: <reason>` reported, never a stop (**open the PR**). And run **5d before parking** |
     | 5a | prints the `ci:` line; a red one never holds the close | **the same.** Listed although it never asks, because a red result looks like a reason to stop, and an unattended run must not invent a hold or a question |
     | 5 (`verify` park, the early 5b checks) | nothing is asked: **run them** | **run them**, so the person who runs the plan tests reviewed code |
     | 5b (a 🛑 blocker or an intent failure, neither addressed nor recorded as deferred — *addressed* meaning fixed before this close ran; an unattended close fixes nothing itself, and its caller fixes and re-runs, as [[fix-next]] step 8 does) | the user fixes it or records why it is deferred | **refuse and report** (`not closed: TASK-NNN — <pass>: <finding>`), no status committed, nothing further written: what step 5 already wrote (a resolved plan, a reset, a park's `verify` status and its reopen) stays uncommitted and is named in the report, and the next close's step 4 reads such a status as unwritten. Never record a deferral nobody chose: that is the *decided not to do* 5d forbids unattended |
     | 5b (whether the diff is trivial enough to skip the axes) | the closer applies 5b's test | **never skip.** Run every pass that applies: 5c's merge rests on verdicts, and a skip nobody judged leaves it resting on none |
     | 5c | ask "merge as part of this close?" | **merge.** See the note in 5c for why, and what was rejected |
     | 5d | work bullet → offer `spawn` | **spawn** it; *decided not to do* is unavailable |
     | 5d (the spawn's own questions) | [spawn.md](spawn.md) step 4 asks to confirm its defaults; [new.md](new.md) asks for any field spawn did not set, and whether to reopen a `cancelled` parent | **each question's own answer-less path**: spawn's defaults stand unmarked, the inferred fields are marked in the new file (new.md § *Unanswered questions*), a cancelled parent is not reopened, and every line those paths print goes in step 12. Every spawn lane or exit that would leave no id, or block this task, takes the path [spawn.md](spawn.md) § *From a close* gives it, each of which still files a task and none of which blocks the closing task |
     | 6 (an unmet criterion → [spawn.md](spawn.md) § *Scope escalation*'s ask) | close on delivered scope, fold the residue in, or close and pick the residue next | **refuse and report**, as step 6 says: the residue is filed and the criterion annotated first (spawn's steps 2–4, each question on its answer-less path), and which option applies is a person's call |
     | 7 (dirty tree) | ask commit / reference / skip | **commit**, with step 7's explicit staging — never blanket `git add -A`. The change set is step 7's unattended definition; a dirty path it cannot attribute refuses the close |
     | 7 (clean tree) | optionally ask for an existing PR / SHA; no answer → skip, `pr:` as-is | **skip it**; leave `pr:` as-is |
     | 11 spec regen | offer `/specs regen --story`, whose own question covers missing references | **do not run it**; report the offer and any `unresolved for STORY-NNN` line. Guessing an area writes a spec diff nobody asked for |
     | Jira not authenticated | prompt, and pause until confirmed | **skip the remote step and report it.** An unattended run cannot authenticate |
     | 5b [[review-comments]] | an only-copy finding asks whether to file its content and leave a pointer | **no answer is given, and that is already the right outcome** — the skill's own answer-less path leaves the comment untouched, creates nothing, and reports the finding `unresolved` with the unanswered question. So **no flag is passed and none is needed**: `review-comments` deliberately declares no `--unattended`, because a flag asserting an absent capability with no step of its own to govern promises a behaviour it has nowhere to deliver. What this row forbids is the tempting shortcut — deleting the comment because nobody was there to object, or dropping the finding so the report reads clean |
     | 1 (no `tasks/.config.yml`, solution file or `.git` above the cwd) | ask where `tasks/` lives ([SKILL.md](../SKILL.md) § *Shape detection* step 4) | **that step's answer-less path**: use `<cwd>/tasks/`, report the root as inferred, and write no `.config.yml` |
     | 1 (`.config.yml` missing, a root found) | ask the task mode ([new.md](new.md) § *Mode detection flow*) | **that flow's answer-less path**: `mode: local`, written annotated as defaulted — or, on a root the row above inferred, written nowhere. The file is the project's configuration, not this close's record: a later stop leaves it in place and names it, and step 7 commits it as a file this close wrote |
     | 4b's default-branch derivation (or step 4's, for its unmerged-close check), when the evidence leaves several candidates | ask which branch is the default ([SKILL.md](../SKILL.md) § *The default branch is derived*) | **stop** with its `nothing was closed` line, nothing written: an answer nobody gave is never recorded |
     | 4b (the shape and its stops), 8 (every shape's merge and tail — a park's or deferral's PR that cannot be opened is the one failure that does not stop, by **open the PR**), 9, 10b | nothing is asked — every failure prints its line and stops, and a landed merge that cannot be tidied prints its outstanding commands | **nothing is asked**; each failure prints its line and stops. Recorded rather than assumed, for the reason the next row gives |
     | 5b [[verify-intent]] | its no-task branch asks what the change was meant to do | **cannot fire here** — a close always supplies the closing task, so its intent source is resolved. Recorded rather than assumed: adding a pass that *can* ask into a step this flag governs is how the gap this table exists to close would come back |

     **Step 7 is the row that matters most, and the first version of this table omitted it.** Step 6 has
     just rewritten the task's frontmatter, so `git status --porcelain` is *never* clean when step 7
     runs — the ask fired on **every** unattended close, on every project shape, including the
     `single-branch` repos that never reach 5c. A flag whose contract table omits the one ask that always
     fires is worse than no flag. **An ask reachable under `--unattended` and absent from this table is a
     defect in the table, not a judgement call to improvise at runtime.**

3. **Locate the file** — Grep `^id: TASK-NNN[[:space:]]*$` (or STORY/EPIC variant) across `tasks/`. If not found, print `close: <ID> not found under tasks/ — nothing was closed` and stop, writing nothing; `/tasks` lists
   what exists. (A dashboard refresh cannot help: this Grep reads the task files, not `tasks/README.md`.)

4. **Read current status**:
   - **A `done` or `verify` that no commit carries is not a closed record.** In a git repo, when the working
     copy reads `done` or `verify` and `HEAD`'s copy (`git show HEAD:<task file>`) reads a different status (a `done`
     over a committed `verify` included), or `HEAD` has no copy, an earlier close wrote its status (step 6, or step 5's `verify` park) and stopped
     before the commit that carries it. A status written by hand looks the same. Either way, read the status
     from `HEAD`'s copy (`todo` when it has none), apply the rest of this step to it (its already-`done` and `cancelled`
     bullets included; its blocked bullet reads the working copy, since an uncommitted `block` or `unblock` is a
     decision a person just made), and run this close as usual from step 4b,
     review passes included. Step 6 then writes the status again. This applies under `--unattended` too: the
     already-`done` refusal below is for a closed record, and this is not one.
     - **Why the gate runs again rather than resuming at the commit:** the working copy cannot prove the
       gate ran before the status was written, and a hand-written `done` must not commit without a review.
       Running the passes twice costs time. Skipping them would merge unreviewed work under a status that
       claims otherwise.
     - **Only `done` and `verify`**, the two statuses this verb writes in place. An uncommitted `in-progress`,
       `cancelled` or `blocked:` is the normal output of `pick`, `cancel` and `block` on an in-place
       project, none of which commits. Reading past it would undo their work.
   - **Except an unmerged close**: the task branch's copy reads `done` (`git show task/TASK-NNN:<task file>`)
     while the default branch's copy still reads otherwise (`git show <default>:<task file>`; `<default>` is
     [SKILL.md](../SKILL.md) § *The default branch is derived*). Read both with
     `git show`, never by path: branches are shared by every tree, so it works from the worktree and from
     the main copy alike, and it never reaches into another tree. An earlier run committed `done` on the
     task branch and then failed at the merge. This is not a closed record, so resume it, asking nothing, under `--unattended` too: run 4b (step 8 reads its shape, and its stops still apply) and 5a (its `ci:` line), skip steps 5 and 5b–7 (the gate ran at the close that committed `done`), run step 8 from where this bullet says to begin, then steps 9–12 by how step 8 ended. For the *in place* shape (step 4b reads it off the
     branch, not the checkout) that is step 8's **local merge**, run from whichever branch the checkout is on (a
     failed merge leaves it on the default branch). From the task's worktree, begin at the **worktree tail**'s step 1
     (leave). From the main copy, with a worktree on the branch, begin at its step 2.
     **With an upstream this exception fires on the task branch's copy reading `done`, whatever the default
     branch says** — a squash merge leaves the upstream reading `done` with no ancestry to test. Then
     `git fetch --prune` and decide which half is left. If `git show <upstream>:<task file>` reads `done`,
     or `git merge-base --is-ancestor task/TASK-NNN <upstream>` holds, the merge **landed**: run step 8's
     tail (from leaving, or from the main copy), with the pull, and then steps 9–12, and **never push the task branch, open
     a PR or merge again**, which would recreate a deleted remote branch (the "taken" signal) and retry a
     merge that already happened. Otherwise the merge has not happened yet: go to step 8's **open the PR**, which reuses a PR the branch
     already has and pushes nothing new when the branch is already on the remote, then its **remote merge**.
     `done` is already committed, so no check restarts.
   - **Blocked**, in either form ([SKILL.md](../SKILL.md) § *Reading a task's status*) → a blocked task
     cannot be finished while it carries the flag; closing it anyway writes `done` beside a
     `blocked:` field, the contradiction `audit` reports. Put this question:
     > **TASK-NNN is blocked: "<reason>". Unblock it and close?**
     > · **Yes** — run [`unblock`](block.md) once 4b has settled the shape (at the start of step 5, where a reopen is
     > written too), then continue this close. · **No** — leave it blocked; nothing is written.

     Deferring the unblock keeps every 4b stop true when it says nothing was written.

     An old-form `status: blocked` shows `prior state unknown` as its reason. **No answer, nobody to ask, or
     `--unattended`:** refuse — print `not closed: TASK-NNN is blocked: <reason>` and write nothing. Clearing
     a block nobody asked to clear overrides a decision a person made.
     A deferred merge resumes with `/tasks unblock` first (§ Edge cases), so the re-close usually arrives unblocked. In
     place, the checkout is the task branch, so this step reads its `blocked:` directly. Under the *worktree* shapes the
     main copy's file never carries it: run `unblock` and the re-close from the worktree (**keep** says so), or let 4b's
     resume row enter it, after which step 4 reads the branch's copy and asks the question above.
   - Already `done` → warn, ask "reopen and re-close?" or abort. **With an upstream and the task branch gone** (a merged
     task), do not ask: a reopen could only end at 4b's *upstream, no task branch* stop, so print that stop's line, which
     names `/tasks new`, and write nothing. **No answer, or nobody to ask:** abort and
     write nothing, since a reopen nobody chose overrides a closed record.
   - `cancelled` → the same question and the same answer-less path: ask "reopen and re-close?", and with no
     answer, or nobody to ask, abort and write nothing.
   - **A reopen resets the plan** — written at the start of step 5, after 4b has settled where this close
     runs, since nothing is written before that.
   - **`--unattended` → refuse and report; do not reopen**: print `not closed: TASK-NNN is already <done | cancelled>`
     and write nothing — or, with an upstream and the task branch gone, the 4b stop line the bullet above names, which
     is that refusal's report. Reaching here means something upstream is
     wrong — [[fix-next]]'s step 0 resume exists precisely so a drain never re-picks a closed task — and
     silently reopening a closed record to re-close it would erase the evidence of that.

4b. **Where this close runs** (tasks in a git repo). Settle it **before anything is written**: steps
   5–7 commit on the task branch, and a close that fails must leave that branch untouched. Work from
   evidence, recomputed every run — never from memory of where `pick` put things:
   - **In a linked worktree** means `git rev-parse --path-format=absolute --git-dir` differs from
     `git rev-parse --path-format=absolute --git-common-dir`. Both sides must be absolute: from a subfolder, the
     plain forms print one path absolute and the other relative. **The main copy** is the first `worktree` entry of `git worktree list --porcelain` —
     git always lists it first, whereas the parent of the common dir is wrong under `--separate-git-dir`.

   | Where | Do |
   |---|---|
   | main copy, and no **linked** worktree holds `task/TASK-NNN` (the main copy's own entry in the list does not count — on an in-place close it is the one on that branch) | no worktree check; settle the shape below and go on |
   | a linked worktree on `task/TASK-NNN` | the **worktree close**: check the main copy now (the part the runtime allows — below), then steps 5–7 here, and step 8's worktree branch |
   | a linked worktree on any other branch | the **wrong-tree** line; stop, nothing written |
   | main copy, a linked worktree holds `task/TASK-NNN`, **and** step 4 found an unmerged close | resume at step 8's **worktree tail**, its step 2 (check the main copy, merge, remove, delete), from here; **with an upstream**, as step 4 says: landed → the tail, then steps 9–12; not landed → **open the PR**, then **remote merge** |
   | main copy, while a `git worktree list --porcelain` entry **other than the first** shows `branch refs/heads/task/TASK-NNN`, and no unmerged close | **resume into it** through [[tasks]] `pick` step 6b's resume (locate, enter, prove, or its prunable/not-resumed stop), then run step 4 again on the worktree's copy, since a park's `verify` and a deferral's `blocked:` exist only on the task branch, and run this close as the worktree close above. A close from a new session lands here. When that resume stops, print **its** line (prunable or not-resumed), plus the `.config.yml` note item 1 below requires when step 1 created one, and write nothing |

   **Worktree close — check the main copy before writing.** Derive `<default>` first, by the shape list's item 1 below,
   with its `nothing was closed` stop: these checks name it. Then three conditions, and two of them are
   readable from any tree:
   - **Upstream or no upstream** — `git rev-parse --abbrev-ref <default>@{upstream}`, which is shared config and
     needs no reach into the main copy, read with the declared `integration:` by step 10's definition. It fails, or
     the project declares `single-branch` → no upstream, as written. It names an upstream on a `pr-per-task`
     project → **upstream**,
     the rule and reason `pick` step 6b gives: nothing is committed on the local default branch, so
     step 8 merges through the remote and steps 10–11 commit nothing (below).
   - **The main copy is on the default branch** — read it from the first entry of
     `git worktree list --porcelain`, which also works from any tree. Otherwise → the **failed-close**
     line: nothing written, status unchanged, worktree and branch untouched.
   - **The main copy is clean** — `git -C "<main>" status --porcelain` must be empty; otherwise the
     **failed-close** line. **This one needs the main copy itself, and a runtime that isolates the
     session in its worktree refuses it.** Measured: Claude Code, after `EnterWorktree`, refuses every
     `git -C <main copy>`, reads included. It is a safety guard, never to be worked around. There,
     skip only this check. Step 8 runs it right after leaving, where a failure is the **merge-failed**
     case, which re-closing resumes.
   Steps 5–7 then edit and commit **in the worktree, on the task branch**, and the merge carries `done`
   to the default branch. The branch forks from `pick`'s own commit (the upstream tip when there is an upstream), and the default branch never touches
   this task file after it, so the status line merges cleanly. **Never regenerate `tasks/README.md` in
   the worktree**: every task branch rewriting one generated file is a conflict per parallel task.
   Steps 10–11 regenerate it on the default branch after the merge instead.

   **The close's shape — named once here, read by name in every later step.** Steps 5c–12 do different things
   depending on where the task's work sits, and each used to restate the conditions in its own words, so a rule
   one shape needed was written inside another shape's bullet or nowhere. Settle the shape now, before anything is
   written, from evidence read in this order — the first that settles it wins:
   1. **The default branch** — derive `<default>` ([SKILL.md](../SKILL.md) § *The default branch is derived*) for
      every close in a git repo, here rather than when a later step first needs it. Undetermined → print its
      `nothing was closed` line and stop. Settled here, the stop is true: nothing has been written yet (step 4's unblock and
      reopen both wait for step 5). The one exception is a `.config.yml` step 1 created, asked or defaulted: it is the
      project's configuration rather than this close's record, so it stays, and every stop here and below names it
      (`; tasks/.config.yml created (mode: <mode>)`). **Step 4's unmerged-close check** and **its already-`done` bullet's upstream case**, which run before this,
      derive it the same way when they need it (the first only when the task branch's copy reads `done`; the second to
      read `<default>@{upstream}`), with the same stop.
   2. **Upstream or no upstream** — by step 10's definition (a remote **and** `integration: pr-per-task`).
   3. **Is there a task branch?** — step 4's unmerged-close result, or a local `task/TASK-NNN`, or a linked worktree
      holding it. Never the checkout alone: a failed in-place merge leaves the checkout on `<default>` with the
      close commit still on the branch.
   4. **Which tree holds it** — the table above.

   Between items 1 and 2, on every project (a declared `single-branch` included), the main copy on a branch that is
   neither `<default>` nor `task/TASK-NNN` settles nothing and stops: the second case below.

   | Shape | Evidence |
   |---|---|
   | **single-branch** | `integration: single-branch`; or no upstream, the checkout on `<default>`, and no task branch (a `pick` that cut none) |
   | **in place** | no upstream; the task branch is in the main copy, checked out — or not, when it holds the close commit a failed merge left (step 4) |
   | **worktree** | no upstream; a linked worktree holds the task branch |
   | **upstream in place** | upstream; the task branch is in the main copy (a `pick` whose worktree fell back) |
   | **upstream worktree** | upstream; a linked worktree holds the task branch |

   Five cases are not shapes, and each stops here with nothing written:
   - **Upstream, no task branch** → `close: TASK-NNN not closed — <default> tracks <upstream> and no task/TASK-NNN
     exists, so nothing may be committed here; pick the task again to cut one`. A commit on a tracked default branch
     diverges from the remote the moment a PR merges there. **When step 4's reopen led here** (the task read `done`
     or `cancelled`, and its merged branch is gone), end the line `…; pick refuses a closed task, so file the redo
     with /tasks new` instead: `pick` errors on a closed task (its § *Edge cases*).
   - **The main copy on a branch that is neither `<default>` nor `task/TASK-NNN`, with this session in the main copy**
     (a worktree close meets the same condition in its own check above and prints the **failed-close** line), on every
     project, a declared `single-branch` included: read between the evidence list's items 1 and 2, before the shape table → `close: TASK-NNN not closed —
     the checkout is on <branch>, not <default> or task/TASK-NNN; switch and re-run`, as a container close stops.
     A status committed there lands, or vanishes, with that other branch (decided by the user, 2026-11-15, TASK-401).
   - **A task branch in the main copy that is not checked out and holds no close commit** (with or without an upstream,
     on a project not declared `single-branch`, whose own case is the last bullet) →
     `close: TASK-NNN not closed — task/TASK-NNN exists but the checkout is on <default>; switch to it and re-run`.
     Committing on the default branch would leave the branch behind holding nothing the close wrote, and with an upstream
     would put a commit on the tracked default branch.
   - **`--no-pr` with a task branch** → step 2's refusal.
   - **`integration: single-branch` with the checkout on `task/TASK-NNN`, or this session in a linked worktree holding
     it** (the declaration changed after a pick) →
     `close: TASK-NNN not closed — integration: single-branch, but the checkout is on task/TASK-NNN; switch to <default>,
     merge or keep the branch as you choose, and re-run`. The declaration says nothing lands through a task branch, and
     a commit on one would sit where nothing merges it; what happens to the branch is a person's call. A `task/TASK-NNN`
     branch that is not checked out does not stop a single-branch close: it closes on `<default>`, and the branch is
     named in step 12.

   A project that is not a git repo has no shape: step 7 skips itself, step 8 has nothing to merge, and step 10's
   table names where its files are left. **Every later step reads the shape by these names.**

5. **Verify the Human test plan** (tasks only):
   - **After step 4's *Yes* to unblock, run [`unblock`](block.md) first**, now that 4b has settled the shape and no 4b
     stop can follow it.
   - **After step 4's reopen, reset the plan first.** Set every ticked `## Human test plan` step, and every failed one (a
     reopened `cancelled` task can carry one), back to **not run**: untick it and append `**Reopened YYYY-MM-DD:** re-close — re-run before closing`, keeping its
     earlier lines as history. This is the reset [SKILL.md](../SKILL.md) § *Lifecycle* gives a feature change
     landing on a closed task, applied to every step, because a re-close says nothing about which behaviour
     moved. Without it this step reads the old ticks as current, never asks, and the task is `done` again on a
     test of whatever shipped before. Then:
     - **A reset manual step is asked below**, like any step not run, and its answer-less path (*not run* →
       `verify`) is the safe outcome. **A reset step an automated check proved is re-run by this close, not
       asked**: run the check, and tick it only when it passes again. A step was proved by a check when its latest `Passed`
       line names an automated check (a test, a script, a lint: the bullet further down says to write it), never a
       drill, whose record names a runner rather than a check and which a closer cannot re-run cold. A ticked step whose
       record names no check is asked, like a manual one. A re-run pass names the check again, so the next reopen finds it.
     - **A pass on a reset step appends `**Passed YYYY-MM-DD:** <what was seen>`** beside the tick, so its last
       line is the current state rather than the reset.
     - **A resumed re-close keeps today's fresh passes.** A ticked step whose last two lines are a `Reopened`
       line and then a `Passed` line, both dated today, is this re-close's own result from a run that stopped
       before its commit: leave it ticked. A step already reset and not yet re-run is unticked, so the reset
       skips it.
     - An `N/A` plan has nothing to reset.
   - Read the `## Human test plan` section. If it still holds the template placeholder text (un-filled), put this question:

     > **TASK-NNN's Human test plan was never filled. Is it genuinely `N/A` (say why a human adds nothing), should I
     > write the steps it needs, or pause this close?**

     **`N/A` with a reason** → write it, and the close goes on toward `done`. **Write the steps** → write them, and
     read each as below (a real step nobody has run parks the close at `verify`). **Pause** → stop; nothing more is
     written. An unblock or a reopen's plan reset this step already made stays uncommitted and is named: a re-close
     finds the task unblocked, and a reset step is asked again. There is no "proceed as it is": a placeholder is the absent section of the next bullet in another
     form. **No answer, or nobody to ask:** resolve it as `--unattended` does, below.
     - **`--unattended` → resolve it rather than proceeding past it**, exactly as the absent-section rule
       below requires: write the manual steps the task actually needs, or write `N/A` with the reason a
       human adds nothing. If real manual steps exist and have not been run, the close lands at
       `verify`. "Proceed anyway" is not an unattended option — it is how a task reaches `done` with its
       verification neither run nor recorded.
   - **A section that is ABSENT is not the same as one that says `N/A`, and must never default to
     `verify`.** When the task has no `## Human test plan` heading at all, stop and resolve it: either
     write the manual steps, or write `N/A — fully covered by automated tests` **with the reason a human
     adds nothing**. Only then decide `done` vs `verify`.
     - Rationale, from a real occurrence: three tasks with every acceptance criterion ticked and full
       automated evidence were closed to `verify` because the closer found no plan and treated the
       absence as "sign-off pending". They sat for weeks on a step that did not exist. An explicit `N/A`
       closes straight to `done`; a missing section is indistinguishable from an unrun one to the next
       reader *and* to this gate, so it silently becomes debt.
     - Write the reason, not just the verdict. "N/A" alone is re-litigated by the next person who reads
       the task; "N/A — the tick maths is exported and asserted numerically, so eyeballing the chart adds
       nothing" is not.
   - **Automate before you accept a manual step.** Before *any* step is treated as human-only, prove a
     tool can't assert it — ask of each remaining step: *"can a machine check this instead of a
     person?"* Most can, and parking a mechanically-verifiable step as `[manual]` is how a task closes
     to `verify` and then sits there. Pick the right instrument:
     - **Protocol / API / service-layer behaviour** (a handshake, request binding, a round-trip) → a
       script or integration test against the project's test environment.
     - **Anything that only manifests in a rendered UI** (a duplicated event handler firing N times, a
       column bound to the wrong key, a display transform) → a **browser-level** test. A pure-HTTP
       check *cannot* catch these; the defect lives in the rendered output, not the response.
     - Authoring belongs to [[populate-tests]] — chain it; `close` writes no check of its own. This step is the gate, not
       the how. **`--unattended` chains nothing**: a step a tool could assert that nobody has automated stays *not run*, so
       the close parks at `verify`, and step 12 names it `automatable: "<step>"` for the next person or run to automate.
     **A step that stays manual because the product *is* prose has its own instrument** — a cold drill,
     [[populate-tests]] § *The cold drill*: the instructions executed by a reader denied the expected
     answer, because an author cannot un-know their own intent. That section owns the brief's shape,
     the fixture-contamination rule and the warranted-when test; this step only requires that a manual
     step which qualifies actually gets it rather than a re-read by the author.
     A step stays `[manual]` **only** when it needs genuine human judgement (visual layout and feel,
     whether copy reads naturally, UX polish) or **physical hardware**. Both are legitimate; "I didn't
     get round to automating it" is not.
     - Wrote the check, ran it green, and **proved it can fail** ([[populate-tests]] § *Prove the guard
       can fail*) → tick the box and append `**Passed YYYY-MM-DD:** <the check, by name or command> green`; it counts
       toward `done`, and a reopen re-runs that check rather than asking.
     - Genuine human-judgement / hardware step still unrun → the task closes to `verify`, below.
   - **Read each step's state as passed, failed or not run**, by [[tasks]] § *Lifecycle*'s table: `[x]` is
     passed; `[ ]` whose last nested line starts `**Failed YYYY-MM-DD:**` is failed; any other `[ ]` is not
     run. Only passed counts toward `done`. Never tick a failed step to let the close through: the tick
     means *passed*, and a ticked failure turns a failing test into permission to close.
   - **A failed step ⇒ `verify`, never `done`.** Report it as
     `verify — human test failed: "<step>" (<date>); findings → <task ids>` and park as below. A `Failed`
     line that names no task is work nobody owns: `/tasks spawn` it and add the id to the line before
     parking (`--unattended` does the same). The task leaves `verify` when a re-run passes and ticks the box.
   - **A drill step's pass counts only with its acquisition line.** A ticked step that was passed by a cold
     drill (the step or its `Passed` line says a drill or a cold runner ran it) must name, in its `Passed`
     line or the lines nested under it, **the command, the working directory and the result of the coldness
     check** — the record [[populate-tests]] § *The cold drill* requires (*Record how the runner was
     obtained*); the rule lives there, and this is the point that consumes it. This is the moment it matters:
     after it the task is `done` and the record is never read again by a gate. When one of the three is
     missing, put this question:

     > **The drill step "<step>" is ticked passed, but its record does not name <the missing parts>. How was
     > the runner obtained?**

     An answer is written into the step's record and the step stays passed. **No answer, or nobody to ask:**
     untick it and append `**Incomplete YYYY-MM-DD:** drill record names no <missing parts> — add them and
     re-close`; it now reads *not run*, so the close parks at `verify`, never `done`. **What this catches and
     what it does not:** it tells a record that omits the line from one that has it; it cannot tell a true line
     from a false one, which only the record's reader can judge.
   - If it has real steps that are not run, **don't close to `done`** — the manual/visual sign-off hasn't happened. Ask, once per such step: *"Did you run "<step>"? Answer passed, failed and what you saw, or not run."* **Passed** → tick it. **Failed** → leave it unticked, append the `Failed` line with what the user saw, and treat it as the failed case above. **Not run, or no answer** → leave it as it is. `--unattended` asks nothing and leaves every such step not run. Then: every step passed → proceed to `done`. Otherwise set **`status: verify`** (code complete, awaiting sign-off), then **park the work properly before skipping ahead**:
     - **Roll the park up first when the task read `done` or `cancelled` before this close** (step 4's reopen
       and re-close). Only that park takes a task out of a closed status; every other close starts from an open
       one, and a re-close that ends `done` reopens nothing, because its parents never stopped being right — except a
       parent that reads `cancelled` because every child was: a `done` child now makes it `done` by the container rule
       (§ *Closing a STORY / EPIC* step 2), which only its own close writes, so step 11 suggests that close and reports
       `<ID> is cancelled beside done TASK-NNN — /tasks close <ID> flips it`. Apply
       the reopening direction of [SKILL.md](../SKILL.md) § *Roll status up to parents* to its parent (a STORY,
       or an EPIC it is filed under directly) and the EPIC above a STORY parent, **at the park and not at step
       4**: step 4 runs before 4b settles where the close runs, and before step 5 knows the task will not end
       `done`.
       - **Where the reopened container files go is step 10's table, read for the park commit**:

         | The park commit lands… | Reopened container files |
         |---|---|
         | on the default branch, no upstream | write them and stage them in the park commit |
         | nowhere (`--no-pr`, step 7's **Skip**, no git), off a task branch | write them, leave them uncommitted, and name them in step 12, as step 10 does for its own files |
         | on a task branch, in place or in a worktree | write nothing, and report `<ID> not reopened: <child id> is verify only on task/TASK-NNN`. The default branch still reads the task `done`, so its parents are right there; a later re-close that ends `done` merges with nothing to reopen |
         | anywhere, with an upstream | write nothing, and report `<ID> not reopened: <child id> is verify — with an upstream the reopen lands through a PR` |

         A container file written where the table says nothing rides onto a branch that owns none of it, or
         dirties a copy step 10 keeps clean.
       - **A resumed park finds its own earlier write.** A container that already reads `in-progress` with a
         `> Reopened` line naming this task, uncommitted in the working tree, is this park's reopen from a run
         that stopped before its commit: stage it in the park commit and report it as reopened.
       - **With an upstream, run that section's unlanded-record check too**, which writes nothing anywhere.
       - Step 12 reports each container reopened or not reopened, and every `record/<ID>` line.
     - Run the 5b checks now, so the human tests *reviewed* code. Nothing is asked, attended or not: a choice with no
       test to decide it would be made differently on every run, and the re-close runs them again anyway.
     - **Run step 5a before parking** (before the park commit below), so a parked close still prints its `ci:` line: a red default branch
       matters as much to work awaiting sign-off as to work reaching `done`.
     - **Run step 5d before parking.** The out-of-scope sweep is not part of the close-to-`done` path and must not be skipped with it — parking at `verify` with unowned work bullets is the evaporation 5d exists to stop, and it is worse here than at a `done` close, because nobody returns to a `verify` task's Out of scope section. This was ambiguous before: "skip to step 10" reads as skipping 5d too, since 5d sits between 5c and 6, while the same sentence said only steps 6-9 were skipped.
     - **Then commit the finished work on the task branch**, after the four bullets above so the commit carries
       what 5d spawned and wrote, under step 7's rules whole — its git check, its `--no-pr`
       skip, its question and its `--unattended` row, so a **Skip** or `--no-pr` leaves the park uncommitted (the
       table above's *nowhere* row) — with a message noting the parked state (`TASK-NNN: … (verify — human test plan pending)`, or `failed` in place of `pending` when a step failed), and on a PR project **offer to push and open the PR marked "awaiting sign-off"** (step 8's **open the PR**, as a draft) — `verify` is exactly the moment a PR should exist; finished code must never float uncommitted while a human schedules the test. **No answer, nobody to ask, or `--unattended` → do it rather than offer it**; the reason the offer exists is that finished code must not float, and that is not weaker when nobody is watching. For the *single-branch* shape, whose park commit lands on the default branch, run steps 10–11 before it and stage what they write, per step 10's table. "A PR project" here is any shape with a task branch whose project has a remote; whether that remote takes PRs is what the attempt settles (step 8's **open the PR**), so the offer is made first and its outcome reported. The PR is opened once, by step 8's parked cell, which is this offer carried out.
     - **Then skip to step 10**, and read the *parked* cell of each step from there by the close's shape (4b): steps
       10, 10b and 11 write nothing for a park on a task branch (*in place*, *worktree* and the *upstream* shapes),
       because the parked status exists only on that branch. For a *single-branch* park they already ran at the park-commit
       bullet above, whether or not `--no-pr` or a **Skip** left that commit unmade, so they do not run again here; without them `tasks/README.md` would keep claiming
       `in-progress` while the file says `verify`. A
       park runs its shape's step-8 parked cell first, right after the park commit and before step 10, on every shape:
       the draft PR this bullet's offer took, then, for a worktree, *keep*. **Step 12 runs for every park** — the 5d ids, the
       reopened containers and the **kept** line are reported there, and nowhere else. The whole close-to-`done`
       path (steps 6–9) is skipped, apart from step 8's *parked* cell (*keep*, or *open the PR* as a draft). **Step 9 in particular must not run**: closing the GitHub issue / transitioning the Jira ticket for work whose sign-off hasn't happened tells the remote tracker a lie the local file doesn't. Never mark `done` over an unrun checklist, and never write "done (pending)" — that's what `verify` is for. A genuinely `N/A — fully covered by automated tests` plan closes straight to `done`.
   - This is the same check `/feature review` runs; closing a task is the per-task enforcement point. (To later move `verify → done`, re-run `close` once every human step reads passed.)

5a. **Read the default branch's CI — a warning, never a hold** (every task close, including one
   5b skips, one parking at `verify`, which runs it from step 5, and an unmerged-close resume, step 4). The review axes and the task's own evidence ran on **this** machine;
   the project's CI runs on another, and any difference between the two (GNU against BSD tools, a missing
   binary, a path, a locale, a line ending) passes here and fails only there, where nobody looks.
   - **Read the latest completed run of each CI workflow on the default branch**, with the host's CLI. On
     GitHub: `gh run list --branch <default> --status completed --limit 100 --json workflowName,conclusion,headSha,url`,
     keeping the newest run per `workflowName`. A workflow with no run in that window is not seen, so the
     line counts the workflows it read. Another host: its CLI's equivalent. Read the last
     *completed* run; never wait for one this close's own push triggers.
   - **Print exactly one line, always**, in one of three shapes, so silence never stands in for a result:

     | Result | Line |
     |---|---|
     | every workflow's latest run concluded `success`, `neutral` or `skipped` | `ci: <default> green — <n> workflows read` |
     | any workflow's latest run concluded anything else (`failure`, `cancelled`, `timed_out`, `startup_failure`, `action_required`, `stale`, or a value not listed here) | `ci: <default> RED — <workflow> <conclusion> at <sha>: <url>` (one entry per red workflow, each with its own commit) |
     | not read | `ci: not read — <reason>` (no CI configuration in the repo, no remote, no CLI for this host, not authenticated, offline, no completed run yet) |

   - **A red CI warns and never holds the close or the merge.** The run it reports is about code already
     on the default branch, usually unrelated to this task, so holding would stop every close in the
     project until someone else fixed it. **Rejected: holding** (it turns one unrelated red build into a
     stalled backlog, and an unattended drain stops at every close) **and asking each time** (the
     question has one sensible answer and a run with nobody present cannot put it). What this step
     removes is the silence: a red default branch is named at the gate on its own line, never folded
     into a review verdict and never outranked by a green local run.
   - **It is not a review axis.** 5b's verdicts judge this task's diff; this line reports the state of
     the branch the diff lands on. Print it beside them and keep it out of their ordering.

5b. **The review axes — the merge gate** (every task close, unless its diff is **trivial**):
   - **Trivial**, the only skip, means the diff changes nothing anyone runs or follows: a pure rename (with the
     references it forced), formatting or whitespace, or a typo fix that changes no meaning. Documentation is trivial
     only where no reader follows it as instructions: where the product is prose that an agent or a person executes,
     that prose is the code. Anything else, and anything in doubt, runs 5b. **`--unattended` never skips** (step 2's
     table). A skip is printed in 5c's question and in step 12 as `review axes: skipped — trivial: <rename |
     formatting | typo>`, so no verdict reads as a pass that ran.
   - Run [[verify-conventions]] on the task's diff — does it follow the project's documented rules in `CLAUDE.md § Conventions` (framework/stack, UI/UX, structure, naming, testing)? Address 🛑 blockers before `done`, or record a deferral through the blocker rule below, which says who may.
   - **A 🛑 blocker or an intent failure left open, from any pass below, puts one question:**
     > **TASK-NNN's <pass> review left a blocker: <finding>. Fix it now, or record why it is deferred?**

     **Fix it** → fix it, re-run that pass, and go on from 5b with its new verdict. **Record it** → write the
     deferral into the task's `## Outcome` (created if absent) as `- **Deferred <pass> finding:** <finding> — <why>`,
     and go on. **No answer, or nobody to ask:** refuse exactly as the `--unattended`
     row in step 2 does — `not closed: TASK-NNN — <pass>: <finding>`, no status committed — because a deferral nobody
     chose is the *decided not to do* step 5d forbids without a person.
   - If the work **introduced a new cross-cutting pattern** (new framework/dependency, UI pattern, layer, naming/testing convention), the register-on-introduce rule applies: confirm `CLAUDE.md § Conventions` (and `## Architecture` if structure changed) was updated in the same change — closing without recording it leaves the rulebook lying. `verify-conventions` flags this.
   - Run [[verify-intent]] on the diff against this task's `## Acceptance criteria` — did it build what
     was asked? **Unconditional** for every task reaching this step, and that is the deliberate contrast
     with [[security-review]] below: security is conditional because most diffs have no security surface
     to test for, whereas *every* task has acceptance criteria, so there is no condition to evaluate — a
     task with nothing to check against is a task whose criteria need writing, which is a finding in
     itself. Repo-shipped rather than runtime-provided, so **if the name doesn't resolve, do the pass
     inline** (read the criteria, judge each against the diff, never against its checkbox) — same rule as
     `code-review`: never skip the gate because a skill didn't resolve. A consumer who added the skill
     folder without re-running an installer is the common cause.
   - **Every axis is reported side by side and never merged or reranked into one list.** A change can
     follow every documented standard while implementing the wrong thing, or do exactly what was asked
     while breaking the rulebook. One ordered list lets a convention warning sit above an unbuilt
     requirement and read as the larger problem — so: **one verdict per pass that ran**, each with its own
     findings and its own severity ordering, and nothing sorted across them.
     - **Count the verdicts off the passes that ran, never off a number written here.** Standards,
       fidelity and correctness run unconditionally; [[security-review]] runs **when the diff touches a
       security surface**, and [[review-comments]] **when the diff carries a comment**. A conditional pass still gets its own verdict when it runs,
       and when it does not, the report says *not applicable* and why in one line: silence cannot be told
       apart from a pass that was skipped.
     - Why this is phrased as a rule rather than a count: an earlier version of this step hard-coded the
       number, [[verify-intent]] later arrived as an additional axis, and the arity prose was never updated —
       so the step's own heading listed more passes than its rule demanded verdicts, and a closer following
       the text had documented permission to drop one. A hard-coded count is a fact that rots; the number of
       passes that actually ran is not.
   - Run [[code-review]] on the working diff for correctness (the existing CLAUDE.md rule). The two are complementary: adherence vs. bugs. `code-review` is runtime-provided (a Claude Code built-in); **if this runtime has no such skill, do the pass inline** — read the diff and check for logic errors, unhandled edge cases, regressions, and security-sensitive changes; address blockers before `done`. Never skip the gate because the skill name didn't resolve.
   - **If the diff touches a security surface, run [[security-review]] on it too** — auth/session
     flows, data access queries, user-input or file/path handling, crypto, secrets/config, a new
     dependency, or a newly exposed endpoint/header. This is *conditional*, not every task: most
     diffs have no security surface and say so in one line. But a task that touches one must not
     reach `done` on a correctness pass alone — `/feature review`'s security pass is optional and
     feature-scoped, so it is not a safety net for this. Same runtime-provided/inline-fallback rule
     as `code-review`; exploitable findings are 🛑 blockers and hold the merge.
   - **Run [[review-comments]] on the task's diff — its own axis, whenever the diff carries a comment.**
     One question the other passes do not ask: does a comment this change added or touched carry content
     that already lives somewhere else? `verify-conventions` lints the diff against the whole rulebook and
     will report a comment rule like any other line, but it reads the diff's *lines*; this pass reads the
     comment *blocks* the diff attaches to, including a comment the change just made false without
     editing. **Pass no flag.** The diff is its default scope; `--all` would sweep code this task never
     touched, and a flag this verb does not pass is a contract it cannot break.
     - **Skip conditions, stated because silence cannot be told from a pass.** The step-5b skip applies
       first (a trivial diff). Beyond that: a diff carrying **no comment in range** gets
       *not applicable — no comment in range* in one line, exactly as a conditional pass does above.
     - **🛑 findings hold the merge; `held` findings do not.** A comment whose content demonstrably lives
       at the destination is an ordinary blocker — address it or record why it is deferred. A comment whose
       content lives **nowhere else** is reported `held`, and relocating it is a decision about where that
       content belongs. That is not the merge gate's question, and forcing it here would make every close
       a filing session. Note it in `## Out of scope` with an id if it is work, per step 5d.
   - **Findings outside this task's scope don't block the close and don't get folded in** — the
     review surfacing an adjacent bug or a wanted refactor is a [`/tasks spawn`](spawn.md), not an
     extra commit on this branch. Spawn it, note it in `## Out of scope`, then close on this task's
     own criteria. (Blockers *inside* scope still block.)
   - **If a PR exists**, run [[review]] on the PR diff before merging. Before step 8 opens one there is none — a first
     close of every shape — so report `review: not applicable — no PR until step 8`; the working-diff [[code-review]]
     above is that close's correctness pass, and a re-close after a park or a deferral finds the PR they opened. Run it (runtime-provided; no such skill → read `gh pr diff <n>` and run the same correctness pass at PR altitude). **This per-task pass is where code correctness is reviewed, once, at the right altitude** — `/feature review` then only *confirms completeness*, it does **not** re-review the code wholesale.

5c. **Merge decision — settle it BEFORE writing frontmatter** (every shape with a task branch, step 4b; skip
   entirely for the *single-branch* shape and a non-git project, which have no merge, an unmerged close, whose
   merge step 4 already decided, and a park at `verify`, which step 5 sends to step 10 with no merge to decide):
   - **State every gate verdict in the question**, not one blended summary — *standards pass, intent
     fail* is a different situation from *all pass*, and a merge decision taken from a single merged verdict
     cannot tell them apart. That means each pass 5b actually ran, including [[security-review]] when the
     diff reached it, and step 5a's `ci:` line on its own.
   - Ask (AskUserQuestion): *"Merge `task/TASK-NNN` into the default branch as part of this close?"*
     Default: **Yes, merge now.** Step 8 executes whichever answer you get; this step only decides,
     so that step 6 knows which status is true.
   - **No answer, or nobody to ask → merge**, as `--unattended` does: the default is the outcome, for the reasons
     below.
   - **`--unattended` → merge, without asking.** Every gate that applies has already run and passed by this point (an unattended close never takes 5b's trivial
     skip, and a 🛑 finding left open refuses the close at 5b, by the contract table's rows),
     `done` already means *merged* in this skill set, and [[fix-next]] states that `close` "settles the
     merge decision … and merges". **Rejected: deferring instead — leaving the task `in-progress` with a
     `blocked:` field.** It is the safer-looking option and it makes the drain pointless — every run would
     leave a finished-but-unmerged task for someone to sweep, and the flag would come to mean both
     "waiting on a dependency" and "waiting on a human", which is the kind of overloaded marker this
     vocabulary exists to avoid. **Also rejected:
     a per-repo `unattended-merge:` field** — it needs a default anyway, and the default would be this.
   - **Why here and not at step 8:** `done` means *merged*. If the frontmatter flips to `done` and
     the merge is then declined, the file claims a state the repo doesn't have, and the commit made
     in step 7 bakes that claim into history. Deferral is known at close time (a stacked PR, an
     external reviewer, a batch-merge policy) — so ask before the write, and the committed status is
     accurate either way.
   - **Deferring is a `blocked` task, not a `done` one.** On *no*, the work is finished but held — shown as
     blocked under "In progress", and not closable until it is unblocked — exactly what `blocked` means. Capture the reason
     and, for a stacked PR, the task it waits on; step 6 writes `status: in-progress` and adds the `blocked:`
     field instead of writing `done` (FEATURE-003 D3).

5d. **Out-of-scope sweep — classify every bullet as a boundary or as work** (tasks only, before the
   status flip). Read the closing task's `## Out of scope` (and any `## Notes`-style aside it grew during
   the work). For each bullet, one of exactly three outcomes:
   - **A boundary** — names another task/epic/feature that owns it, or states a deliberate limit of this
     task. Leave as prose; it is doing its job.
   - **Work** — describes something that should later be done and names no owner. It gets an id **now**:
     offer [`spawn`](spawn.md) (or, for several in one family, one grouped task — see below), in these words:
     **"Out of scope says "<bullet>", which no task owns. Spawn it as its own task?"** · Yes · No. Do not close
     with it unowned. **No answer, or nobody to ask:** spawn it, as `--unattended` does below. **A No to the offer** makes
     it *decided not to do* (the next outcome), written with the reason the user gave, or `declined by the user
     YYYY-MM-DD, no reason given` when they gave none.
   - **Decided not to do** — rewrite the bullet to say so *and why*, so the next reader finds a decision
     instead of rediscovering the gap.

   **Group rather than fragment.** Several bullets from the same thread that are individually small and
   share a theme belong in **one** task, because splitting them buries the connection that makes them
   cheap to do together; say in that task's body that it is a group and why.

   **Under `--unattended`, spawn instead of offering.** The three outcomes and the grouping rule are
   unchanged; only the *work* branch differs, because there is nobody to take an offer:
   - **Work** → [`spawn`](spawn.md) it outright, no prompt. Record every id created.
   - **A bullet you cannot confidently classify** → treat it as work and spawn it. The repo's standing
     preference settles the tie: a spare task is cheap noise anyone can `cancel`, an untracked paragraph
     is work that silently disappears.
   - **"Decided not to do" is unavailable unattended.** Interactively it is a legitimate outcome, because
     a human is affirming the decision. Unattended it is a decision nobody sanctioned that *destroys the
     finding* — the bullet gets rewritten and no id is left behind. Spawning is cheap and reversible;
     discarding is neither. A bullet that genuinely reads as a settled non-goal still gets spawned, and
     the task can be `cancel`led by whoever knows.
   - **Never close with the bullet unowned**, and never stop the run to ask. Both readings defeat the
     step — stopping strands a half-closed task in an unwatched session, and closing anyway is the exact
     evaporation this step exists to prevent, now with a rule quoted over the top of it.

   The ids go to step 12 **by id, not only as a count**: a run nobody watched is read later from the
   report alone, and `spawned: 3` tells that reader nothing they can act on.

   Why this is a step and not a habit: `## Out of scope` looks like documentation, so an unowned "X is
   also broken" reads as recorded when nothing ranks it — the same defect as a checklist bullet under a
   STORY (SKILL.md § *Findings become tasks*). It surfaces at close because that is when the section is
   complete and when the judgement is cheapest: the work is fresh, and one grouped task costs a minute.
   **A close that adds an unowned work bullet is not done.**

6. **Edit frontmatter FIRST — the state you commit must be the truth** (tasks only):
   - **Merging now (or no merge step applies)** → `status: ... → status: done`, and tick each acceptance
     criterion the diff meets, judged as 5b's intent pass judged it — never one it does not (below).
   - **Merge deferred at 5c** → run [`/tasks block`](block.md) instead of flipping to `done`. Whatever the task read before
     (`in-progress`; `verify` on a re-close; `done` or `cancelled` after step 4's reopen; `todo` when `HEAD` had no copy),
     write `status: in-progress` here, in the same edit, since a deferred task is work in progress and `block` refuses a
     closed one; written any earlier, a Pause or a refusal would leave it uncommitted for the next close to misread:
     `status:` reads `in-progress`, and the task gains `blocked: 'merge deferred: <reason>; code complete on
     task/TASK-NNN'` — quoted, because the value contains `: ` ([SKILL.md](../SKILL.md) § *Writing a
     `blocked:` value*) — plus the reason note `block` writes from it (`> Blocked {{today}} — merge deferred: <reason>; code complete on task/TASK-NNN`) and `--on <TASK-NNN>` when it's waiting on another task's
     merge (never a `cancelled` task, which can never clear: name it in the reason instead, so `block`'s question about
     one is never reached from here). Check the acceptance boxes that are genuinely met — the work *is* done; only the
     integration isn't. Blocking from `in-progress` is why 5c runs before this step: `block`
     refuses to act on a task already flipped to `done`.
     Then continue through steps 7 → 8 → 10 → 11 → 12, reading each one's *deferred* cell; step 9's skips the
     remote close, and step 11's still refreshes a linked feature wherever step 10's table writes.
   - **Never tick a criterion you didn't meet, soften its wording to fit what you did, or delete it.**
     A criterion quietly rewritten to match the outcome is how a task "passes" without doing its job —
     the acceptance list stops being an independent target and becomes a transcript, which is the exact
     failure the "create the task before implementing" rule exists to prevent. An unmet criterion stays
     **visibly unticked**, annotated in place:
     `- [ ] <criterion> — ⚠ NOT MET — split to TASK-NNN`
     Getting there is [spawn.md](spawn.md) § *Scope escalation*: measure it, record the numbers, file
     the residue as its own task, then close on the scope this task genuinely delivered — or don't
     close it. An unmet criterion nobody has escalated yet gets that section's steps 2–4 here (step 1, finishing more work,
     is not available once the gate has run: spawn's *From a close* table), each question in them (spawn's step 4,
     `new`'s) on its own answer-less path, then its question. **No answer, nobody to ask, or `--unattended`:** refuse —
     `not closed: TASK-NNN — criterion not met: <criterion>; residue filed as <TASK-NNN>; scope question pending` —
     committing no status, and run step 12. Which option applies is a person's call. Its answers: **close on delivered scope** → step 6 writes `done` with the
     criterion left `⚠ NOT MET`; **fold the residue back in now** → not this close's to do (nothing more is done once
     the gate has run): stop with `not closed: TASK-NNN — folding <TASK-NNN> back in; re-close when it is done`, nothing
     committed — the residue task and the `⚠ NOT MET` annotation stay uncommitted and step 12 names them; **close and pick the residue next** → as *close on delivered scope*, and step 12 names `/tasks pick
     <TASK-NNN>`. (Rescoping a criterion *before* the work, when the target itself was wrong, is a
     different and legitimate act — correct it and say so; it's rewriting it *afterwards* to fit the
     result that's forbidden.)
   - `pr:` — fill now when the reference already exists (a PR number, or the SHA of an earlier commit). When the reference will be the commit step 7 creates, leave it null here: step 7's table's `pr:` column names the step that writes it for each shape — never after the merge.
   - Ordering rationale: flipping status *after* the commit means the merged history says `in-progress` forever and the `done` flip floats uncommitted — the tracking files must ride in the same commit as the work. Writing the status *before* the merge is only honest because 5c already settled whether that merge happens; without 5c this step would be committing a guess.

7. **Commit progress / record reference** (tasks only, skip if `--no-pr`). Where the commit lands and what it
   carries is read off the close's shape (step 4b):

   | Shape | The commit lands | `pr:` | **Skip** offered | Steps 10–11 |
   |---|---|---|---|---|
   | single-branch | on `<default>` | left null — the bullet below says why | yes | **run first**, their files staged in this commit |
   | in place | on `task/TASK-NNN`, checked out | null here; step 8's *local merge* writes the work commit's SHA into its merge commit | no — step 8 merges this commit | not here: they run on `<default>` after the merge |
   | worktree | on `task/TASK-NNN`, in the worktree | null here; step 8's *worktree tail* step 3 writes the SHA in the main copy's merge | no | not here |
   | upstream in place | on `task/TASK-NNN`, checked out | null here; step 8's *open the PR* writes the PR number | no | never on `<default>` (step 10) |
   | upstream worktree | on `task/TASK-NNN`, in the worktree | null here; step 8's *open the PR* writes the PR number | no | never on `<default>` (step 10) |

   A park at `verify` and a deferred merge commit in the same place; only the subject changes (step 5's park
   subject). A non-git project skips this step.
   - **Is it git-tracked?** Run `git rev-parse --is-inside-work-tree` from the task root. If it's not a git repo (or the command errors), skip this whole step and leave `pr:` as-is.
   - **Anything to commit?** Run `git status --porcelain`. If the tree is clean, don't offer a commit — just optionally ask for an existing PR number / commit SHA (accept empty as skip) and continue. **No answer, or nobody to ask:** skip it, as empty does. **`--unattended` → skip that prompt** and continue with `pr:` as-is.
   - **`--unattended` → commit, without asking.** Take the "commit the progress now" branch below with its staging discipline intact: stage the task file plus the change set explicitly (including any task file step 5d spawned, and the origin's `Deferred to` line it wrote, but on a task branch no generated file: there the dashboard and feature refreshes a chained `block` or `spawn` would run write nothing, by [triage](triage.md) and [spawn](spawn.md) step 6), never blanket `git add -A`, and sanity-check `git diff --cached --name-only` first. Step 6 has already written the frontmatter, so this is *always* the branch taken — the tree cannot be clean here.
     **The change set, with nobody to confirm it** — settled before steps 10–11 run on *single-branch*, so a refusal
     leaves no dashboard claiming a status no commit carries: on a task branch (every shape but *single-branch*), every path
     `git status --porcelain` lists in that checkout except generated files, since the branch belongs to this task; on
     the default branch, the paths the task file names as changed (a Progress log's fix line, the Outcome, the plan),
     plus the files this close wrote. A dirty path there that the task file does not name may be someone else's work:
     **refuse and report** `not closed: TASK-NNN — cannot tell whether these are its work: <paths>`, as 5b's refusal
     does, leaving the status step 6 wrote uncommitted for the next close's step 4 to read as unwritten.
   - **Steps 10–11 first, where the table says so**: written after the commit, their files are left over with no
     step to commit them.
   - **If there are uncommitted changes, ask the user** (AskUserQuestion) what to do —
     *"Commit TASK-NNN's work now, reference an existing commit or PR, or skip?"*, with **Reference** and **Skip**
     only where they are offered (*Reference* below, *Skip* in the table). **No answer, or nobody to ask** (no reply arrives at all): commit the progress now, as `--unattended` does; a
     *Reference* answer that names no number does the same. A reply sent empty is an answer, read under **Skip** below:
     - **Commit the progress now** → stage the work plus the updated task file (already flipped in step 6 — to `done`, or left `in-progress` with the `blocked:` field when the merge was deferred at 5c) and create one commit.
       - Message: `{{ID}}: {{task title}}`, mirroring the repo's existing style if there is one (e.g. a `@ <area>:` prefix — check `git log --oneline -5`). **Keep the id in the *subject*, ahead of any other task id it mentions** — a prefix before it is fine. [[specs]] provenance attributes a commit to the task whose id leads its subject and treats an id in the body as a cross-reference, so a subject that buries the id makes this task's work invisible to `shaped-by`. Show the message and the file list before committing.
       - **No `Co-Authored-By:` trailer** (skill convention — see SKILL.md › Conventions).
       - Stage explicitly (the task file + the change set the user confirms) — never blanket `git add -A`, so ignored/stray files don't slip in. Sanity-check `git diff --cached --name-only` before committing.
       - **`pr:` is never staged here** — the table's `pr:` column says which step writes it. A staged edit left in a
         worktree would make its removal fail, and in place a staged edit to the task file, which differs between the
         two branches, would stop step 8 checking out the default branch. Where step 8 writes the SHA, it does so
         while its merge is pending, so it rides in the **merge** commit. That works because the merge is a *second*
         object: the work commit's SHA is fixed before the edit naming it is committed.
       - **Why the *single-branch* row leaves `pr:` null — do not attempt a backfill there.** There is no second commit to carry it, and **a commit cannot contain its own hash**: writing the SHA then amending produces a *different* SHA, so `pr:` would name an object that is now unreachable. The amend has no fixed point, so the instruction cannot terminate — and an instruction that cannot be followed gets silently skipped, which is how `pr: null` became the norm on 390 of 392 tasks in the first place.
         - **Provenance is not lost, and this is why the previous bullet is load-bearing.** [[specs]] `regen` falls back to attributing a commit to the task whose id **leads its subject** — precisely the convention the message bullet above mandates. So a single-branch repo resolves through the subject rule by construction, and that rule is *not* optional here: it is the only provenance path this flow has. Anyone tightening or removing it must fix this first.
         - **Rejected: a follow-up commit that records the SHA.** It terminates, and it was how this was worked around by hand. Rejected on two costs: it doubles the commit count on every close, and — worse — the follow-up names the task in its own subject, so `regen` attributes it too and `shaped-by`'s file list gains the task file for a commit containing nothing but one frontmatter line.
       - Commit to the current branch, which step 4b has settled is the one this table's row names. The **merge** itself is a separate hard step (step 8, executing the 5c decision) — don't fold it into the commit. A non-git or local-only project skips step 8 and just records the reference.
     - **Reference an existing commit / PR instead** (the *single-branch* shape only — on a task branch step 8
       writes `pr:`, and an earlier one would be overwritten) → prompt for a PR number or commit SHA (at least seven characters, so it is never read as a PR number), write it to
       `pr:`, then commit exactly as *Commit the progress now* does (the message, the staging, the file list): this
       is the one case where `pr:` is staged here, because the reference already exists.
     - **Skip** → leave `pr:` null and commit nothing. An empty reply is **Skip** where the table offers it; where it is
       not offered, an empty reply is no answer, and the progress is committed. **Offered only where the table
       says so**: on a task branch step 8 merges the close commit, and a close that commits nothing leaves it nothing
       to merge but a branch without the status.

8. **Merge gate — the integration moment** (executes the step 5c decision). What it does is read off the close's
   shape (step 4b) and the 5c decision. Each cell names a procedure below, and **the procedures carry no shape
   conditions of their own** — a rule one shape needs goes in its cell:

   | Shape | 5c: merge now | 5c: defer | parked at `verify` (step 5) |
   |---|---|---|---|
   | single-branch | nothing to merge: step 7 committed on `<default>`, which is what `done` means for this shape | does not occur: 5c does not run for this shape | nothing: step 5's park commit is on `<default>` |
   | in place | **local merge** | **park the branch** | **open the PR**, as a draft, when the project has a remote that takes PRs and step 5's offer was taken (no answer, or `--unattended`, takes it — the offer is this procedure); declined, or no such remote: nothing more |
   | worktree | **worktree tail**, steps 1–5 | **park the branch**, then **keep** | **open the PR**, as a draft, when the project has a remote that takes PRs and step 5's offer was taken (as the *in place* cell), then **keep** |
   | upstream in place | **open the PR**, **remote merge**, then `git switch <default>`, `git pull --ff-only` and `git branch -d task/TASK-NNN` (never `-D`; it refuses after a squash merge: print the **branch kept** line) | **open the PR** | **open the PR**, as a draft |
   | upstream worktree | **open the PR**, **remote merge**, then the **worktree tail** with its step 3 replaced by `git pull --ff-only` — after **remote merge**'s no-PR path, which already ran the tail's steps 1–3, resume it at step 4. After the PR path the merge has landed before the tail starts, so a stop in its steps 1–3 is the *pull failed* outcome, printed as the **pull-failed** line naming the step that stopped, never **not left** or **merge failed**; on the no-PR path the tail's steps 1–2 run before the merge, and their own lines stand | **open the PR**, then **keep** | **open the PR**, as a draft, then **keep** |

   - **STOP HERE until the cell's procedures finish.** Do not silently advance to step 9 — on a task branch the close
     commit is not yet on the default branch, and continuing there bakes a stale branch-state into the refreshes that
     follow. This step is what makes `done` mean *merged* (a precise state, not "committed somewhere").
   - **What happens next is read off how the merge ended**, by name, in steps 9–12: *merged* (landed now, or found
     landed by a later close, step 4) runs steps 9–12; *queued* ends the merge here — steps 9–11 read their *queued* cells, which write nothing, and step 12 reports it —
     and the close that finds it landed runs the tail and then steps 9–12; *pull failed* has landed, so it runs steps 9 and 12 and writes nothing
     in 10–11, which need a current main copy; *merge failed* and *not left* end the merge here the same way, `done` only
     on the task branch, and a re-close resumes at this step (step 4's unmerged close).
   - **"The tail"** in this step and the steps that cite it means what the cell runs after its merge: the **worktree
     tail** for the worktree shapes, and the cell's `git switch`, `git pull --ff-only` and `git branch -d` for
     *upstream in place*. *In place* has none: **local merge** ends it.
   - **Not run** for a non-git project or under `--no-pr` (step 2). An unmerged close always runs it, from where step 4
     says to begin.
   - **[[fix-next]] lands a task branch through this step too**, after a run that ends without a fix (its § *A run that ends without a fix*). That branch holds only a record, so the caller skips every `pr:` write, in **local merge**, **open the PR** and the tail alike. A change to these procedures changes that caller.

   **Local merge.** Check out the default branch, then `git merge --no-ff --no-commit task/TASK-NNN` (`--no-ff`
   keeps the branch identity in history; a project whose log shows another strategy uses that). While the merge is
   pending, write the work commit's short SHA into the task file's `pr:` — `git rev-parse --short=7 task/TASK-NNN`, the
   branch's tip, since nothing is committed on the branch after step 7 on this shape, so a resume in a new session
   reads the same commit — stage it, and `git commit --no-edit`, so
   the backfill rides in the merge commit. **When the branch has an open PR** (a park or a deferral opened it through
   **open the PR**; `gh pr view task/TASK-NNN --json number,state`), close it once the merge commit exists —
   `gh pr close <n> --comment "Merged locally in <merge sha>"` (another host: its CLI's equivalent; no client here →
   report `PR not checked: <reason>` and go on) — and report it, so nothing on the host looks like pending work. Any
   open PR whose head is `task/TASK-NNN` is closed, one a person opened included: the branch is this task's, its
   content has just merged, and a closed PR can be reopened; `pr:` takes the SHA as above (decided by the user, 2026-11-16, TASK-408). A refused close is reported
   with the command, and the merge stands. Then `git branch -d task/TASK-NNN`. **If `task/TASK-NNN` also exists on a
   remote**, delete it there too (`git push <remote> --delete task/TASK-NNN`) unless the host already did, and say
   which: left behind, it builds up there. On an unmerged-close resume, run it from whichever branch the checkout is
   on (a failed merge leaves it on the default branch). Subsequent steps run on the default branch.
   **The merge failing is a failed close**, not a footnote: on conflict (`git merge --abort` first), stop and print
   the **merge-failed** line. The close commit stays on `task/TASK-NNN`, reading `done`; the
   default branch, the copy that counts, keeps the pre-close status, and nothing is written there. Do not undo the
   branch commit: a re-close finds it as an unmerged close (step 4) and resumes here.

   **Park the branch.** Push it and open or update its PR when the project has a remote and uses PRs (through **open
   the PR**, without its `pr:` write: the eventual merge writes `pr:`), because parked work belongs on the remote, not
   only on a local branch. Then note the resume path: `/tasks unblock {{ID}}` and re-run `close` once the blocker
   clears. The task reads `in-progress` on its branch, not `done`, so step 4's unmerged-close shortcut does not fire:
   the re-close runs the gate again from step 5, which is right, because the default branch may have moved while it
   waited, and step 5c asks again (merging with no answer or under `--unattended`).

   **Open the PR.** Push the task branch (`git push -u <remote> task/TASK-NNN`). Reuse a PR the branch already has
   (`gh pr view task/TASK-NNN --json number`); otherwise create one —
   `gh pr create --base <default> --head task/TASK-NNN --title "TASK-NNN: <task title>" --body "<the task's ## Outcome, or its title when it has none>"`,
   adding `--draft` where the cell says *as a draft* (a park, awaiting sign-off). Another host: its CLI's
   equivalent. Write the PR number into the task file's `pr:` **on the task branch** — unless it already holds that number, from an
   earlier park or deferral, when there is nothing to write or commit — commit it alone —
   `git commit --only -m "TASK-NNN: pr <n>" -- <task file>`, leading with the id because it touches only the task
   tree, like `pick`'s commit — and push, so it rides into the merge. **The remote has no PR mechanism at all** (a
   bare or self-hosted plain git server, never a PR host merely lacking a client here) → no PR and no `pr:` write;
   **remote merge** takes its no-PR path.
   **Whether a remote takes PRs is settled here, by attempting, never inferred.** The attempt reads three ways: the PR is
   created (it takes PRs); the client runs, is authenticated, and reports that the remote is not a host it serves (no PR
   mechanism, the case above); or the client is missing, unauthenticated, or fails for another reason (a PR host without
   a client: unclear, so never the no-PR path) — every "a remote that takes PRs" and
   "uses PRs" in this file means this procedure's result. For a park or a deferral, which only shelves the branch, a
   remote with no PR mechanism, or a host whose client is missing or unauthenticated here, ends with the branch pushed
   and `PR not opened: <reason>` reported in step 12; nothing stops, since nothing is being merged. No remote at all →
   nothing is pushed and nothing is reported: there is no PR to open.

   **Remote merge.** Never a local `git merge`, which would put a commit on the local default branch that the remote
   does not have. Merge the PR with the host's own mechanism — `gh pr merge <n> --merge`, a merge commit, mirroring
   **local merge**'s `--no-ff` (`--squash` or `--rebase` where the project's history shows that strategy), and
   **without** `--delete-branch`, which tries to check out the default branch:
   - **Mergeable now** → merge it.
   - **Not mergeable yet** (checks pending, a review outstanding) → **queue it** with the host's auto-merge
     (`gh pr merge <n> --auto --merge`) and print the **merge-queued** line, reading `worktree kept` as `branch kept`
     when there is no worktree. The next close of this task sees the merge landed (step 4) and runs the tail, then steps 9–12.
     `done` rides into the merge. A host that cannot auto-merge → print the **merge-failed** line naming what is
     outstanding. Re-closing once it clears pushes nothing new, so no check restarts.
   - **No PR mechanism** → merge **in the main copy** with **local merge**'s merge and `pr:` backfill only — its branch
     delete, remote-branch delete and PR close wait until the push below has succeeded — from a worktree, after the **worktree
     tail**'s steps 1 and 2 and in place of its step 3, which the cell's `git pull --ff-only` then does not repeat — then
     `git push <remote> <default-branch>`. A refused push (a protected branch) → the **merge-failed** line, and the
     local merge is undone (`git reset --merge <upstream>`: without the target it resets to `HEAD`, which is the merge
     commit, and undoes nothing), so nothing unpushed stays on the local default
     branch, and the task branch is kept. After a successful push, delete the remote task branch and close any open PR as
     **local merge** does; in place, delete the local branch too, and the *upstream in place* cell's own `git branch -d`
     is then skipped; from a worktree, the local delete stays at the tail's step 5, after the worktree is removed. When it is unclear which kind of remote this is, treat it as a PR host without a client (the next bullet), and never push the default branch past a review.
   - **A PR host whose client is missing or unauthenticated here** (for a merge, **open the PR** could not create the
     PR) → print the **merge-failed** line naming that reason. `done` is committed on the task branch and pushed; nothing
     is on `<default>`. Steps 9–12 read their *merge failed* cells, and a re-close resumes here (step 4's unmerged close).
   - **The host refuses the merge** — step 5c judged it mergeable, and something changed since — the **merge-failed**
     case, not a defer: `done` is already on the branch.

   After a merge that landed, **delete the remote task branch** (`git push <remote> --delete task/TASK-NNN`) unless
   the host already did — before the tail's step 5 where there is one. That branch is what tells every clone the task
   is taken. Say which happened on the remote-merged line. A failed `git pull --ff-only` after it still leaves the
   task `done`, because the merge landed: print the **pull-failed** line and stop the tail. The local default branch
   carries no local commits under these shapes, so the pull cannot diverge. **Every unmerged-close resume of an
   upstream shape** (step 4's exception, 4b's resume row, the tail's step 3 re-entry) **comes here, never to a local
   `git merge`**, which would diverge from the remote.

   **Worktree tail.** The default branch is checked out in the main copy and cannot be checked out twice. Print the
   **closing-from** line, then run these **in order, stopping at the first that fails**. Each failure prints its line
   with the **exact outstanding commands**, and nothing is ever forced.
     1. **Leave the worktree first** — you cannot merge from a session the runtime has isolated there,
        and you cannot remove the folder you are standing in. Use `ExitWorktree` with `action: keep`
        when the session entered by `EnterWorktree`, otherwise change directory to the main copy. Prove
        it as `pick` step 6b does: a **separate, later** `git rev-parse --show-toplevel`, normalised, must
        equal the main copy. **Leave and prove in every shell the session has.** Claude Code's Bash and
        PowerShell tools each keep their own working directory, and one left behind still holds the
        folder. Measured: a close that left and proved in one shell had its removal refused by Windows
        because the other was still inside, and git then deleted the files and the registration but not
        the locked folder.
        - **The session cannot leave, and it never entered by `EnterWorktree`** (its directory was pinned at
          launch) → it is not isolated either. Merge from where it stands, reaching the main copy with
          `git -C "<main>"` in the two steps below, then print the **could-not-leave** line. Its
          outstanding commands carry the removal and branch delete. Measured: such a session merged
          cleanly this way.
        - **The session entered by `EnterWorktree` and a proof still fails** (for example `ExitWorktree`
          succeeded but another shell is still inside) → **do not merge**. Every `git -C` into the main copy
          is refused while any part of the session is isolated. Print the **not-left** line naming the
          shell still inside. Nothing is merged, and the task reads `done` only on its branch, so
          re-closing after leaving that shell is an unmerged close and resumes at step 2.
     2. **Check the main copy** — clean and on the default branch, exactly as step 4b
        states — now, even if 4b already ran it, since a parallel session may have dirtied it. A failure
        here comes after step 7 committed `done` on the task branch, so print the **merge-failed** line,
        not the failed-close one, and name the commit left there.
     3. **Merge, in the main copy**: `git merge --no-ff --no-commit task/TASK-NNN`. While that merge is
        pending, write the `pr:` backfill (step 7's work commit, `git rev-parse --short=7 task/TASK-NNN`: the branch's tip, as in
        **local merge**, so a resume reads it too) into the main copy's task
        file, stage it, and `git commit --no-edit`, so the backfill still rides in the merge commit.
        The in-place trick of carrying a staged edit from the task branch cannot work here, because that
        index belongs to the worktree. A conflict → `git merge --abort` and the **merge-failed** line.
        Once the merge commit exists, do what **local merge** does after its merge: close an open PR a park or deferral
        left on the branch, with the same note, and delete `task/TASK-NNN` on a remote where it exists, saying which.
        **Re-closing reaches this merge through step 2's check.** Step 4 finding `done` on the task branch while
        the default branch still reads otherwise means an unmerged close, not a closed record. It neither asks
        to reopen nor refuses under `--unattended`. It re-enters at step 2, from the worktree (step 1 first) or
        from the main copy directly (step 4b's resume row), since a parallel session may have dirtied the main copy. From here on the task is `done`: `done` means merged, and it is.
        What follows is housekeeping.
     4. **Remove** — only a worktree this skill made: `workspace: worktree` declared, and the path
        exactly `<worktree-root>/<repo-name>-TASK-NNN`. Anything else holding the branch is merged,
        left in place and named, never deleted. Name any dirty paths first
        (`git -C "<path>" status --porcelain`), then `git worktree remove "<path>"`. **Never use
        `--force`**: forcing here destroys uncommitted work at the one step meant to be safe.
        **A refused removal can still be a partial one**, so re-read `git worktree list` before printing
        the outstanding commands. If the registration is gone but the folder is left, the outstanding step
        is deleting that (now empty) folder by hand once nothing holds it, then the branch delete. Do not
        print a `git worktree remove` that would now fail.
     5. **Delete the branch** — `git branch -d task/TASK-NNN`, **never `-D`**. It refuses after a squash
        merge; report it and stop.

   **Keep** (a deferred merge or a park, from a worktree; a park reaches it from step 5, which skips steps 6–9 but not
   this): the commit is step 7's (or step 5's park commit), already made in the worktree; run **no tail**, and print the **kept** line naming the path — the re-close starts
   from there, and so does `/tasks unblock`, since the parked status exists only on the task branch. The default
   branch's copy still reads what `pick` left there, which is not free work, so nothing misreads it as available.

9. **Hybrid mode remote close** — **only when the task actually reached `done`**, which for a task branch means
   its merge landed: the remote tracker must not read "closed" for work that isn't signed off or isn't merged. When
   it runs is read off the shape (step 4b) and how step 8 ended:

   | Shape | `done` | parked or deferred | queued | pull failed | merge failed, not left |
   |---|---|---|---|---|---|
   | single-branch | run, after step 7's commit; with `--no-pr` or step 7's **Skip**, skip and report `remote issue not closed — done is not committed; close it after committing` | skip | does not occur | does not occur | does not occur |
   | no git | run, after step 6: the file is the only record there is | skip | does not occur | does not occur | does not occur |
   | in place, worktree | run, after the merge | skip | does not occur | does not occur | skip; the re-close that merges runs it |
   | upstream in place, upstream worktree | run, after the merge | skip | skip; **the close that finds the merge landed runs it** after the tail | **run**: the merge landed | skip; the re-close that merges runs it |

   A resumed close may find the issue already closed by an earlier run: that is § *Edge cases*' *already closed
   remotely* — warn and go on. Then check `mode: hybrid` in `.config.yml`:
   - `github-issue: <N>` set → run `gh issue close <N> --comment "Closed by {{ID}}"`.
   - `jira-key: <KEY>` set → use the Atlassian MCP to transition the issue to Done (search for the transition tool via ToolSearch first; if MCP isn't authenticated, see § Edge cases). Alternatively, if a `jira-task` skill is installed (an optional, environment-specific skill), hand off to it for that environment's full closure workflow.

10. **Regenerate dashboard** ([triage](triage.md)) where step 10's table below says, by the close's shape (step 4b)
    and how step 8 ended.

    **"With an upstream" means a remote and `integration: pr-per-task`, here and wherever another verb points
    at this step.** The default branch tracks a remote (`<default>@{upstream}`, derived every run) **and** the
    project declares `integration: pr-per-task` in `tasks/.config.yml`, read as a declaration and never inferred.
    An absent `integration:` is treated as `pr-per-task`, the stricter reading, so an undeclared project keeps
    today's behaviour. Under `integration: single-branch` there is no task branch and no PR to land anything
    through: the default branch is where all work is committed and pushed, so every rule gated on an upstream
    reads as **no upstream** — the dashboard and rollups, a container close's record and a feature gate's record
    are committed on the default branch like the work itself (TASK-385).

    **Every file steps 10–11 write is committed by a named step, or the close says it was not.** A
    generated file written after the last commit leaves a dirty tree no step owns, and the next `pick`,
    `close` or [[fix-next]] run meets it as somebody's uncommitted work. **Step 10's table** says where steps 10–11
    write and which commit carries it:

    | Shape | merged (`done`) | parked or deferred | queued, merge failed, not left, pull failed |
    |---|---|---|---|
    | single-branch | **run them before step 7's commit** and stage what they write in it, so one commit carries the work, the status and the views of that status | a park: the same, before step 5's park commit; a deferral does not occur | does not occur |
    | single-branch, with `--no-pr` or step 7's **Skip**; or no git | run them, leave them uncommitted, and name the files in step 12 | a park: the same | does not occur |
    | in place | run them on the default branch after the merge; **step 10b commits them** | **write nothing**: the new status exists only on the task branch, which is the checkout, so a regen there commits the dashboard onto one task branch, the per-task conflict 4b names | **write nothing**: the main copy is not current, or the status is only on the branch |
    | worktree | run them **in the main copy** after the merge — from a session that could not leave, chain triage with the main copy as its task root (its `tasks/` by absolute path, every git command `git -C "<main>"`), so triage's worktree guard reads the main copy and lets it run; **step 10b commits them** | **write nothing**, for the same reason | **write nothing** |
    | upstream in place, upstream worktree | **write nothing on the default branch**, which must stay a pure mirror of the remote: print the task's new status, and name `/tasks triage` and `/feature status` for a person to refresh the shared copies through an ordinary PR | write nothing | write nothing |

10b. **Commit what steps 10–11 regenerated after a step-8 merge — the *in place* and *worktree* shapes, where step
    10's table says *step 10b commits them*; every other shape has nothing here; run it after step 11.** The dashboard and the feature
    rollups are written into the main copy after the merge; left uncommitted, they dirty it, and the next
    `pick` falls back while the next `close` fails its clean check. Commit exactly those files and nothing
    else from the index — after `git add -- <each written file git does not track yet>` (`git -C "<main>" add` for the
    *worktree* row; a first `tasks/README.md` or
    `status.md`), since `--only` refuses a path git has never seen — with the subject `chore: dashboard and rollups after TASK-NNN`, which deliberately does not
    **lead** with the id, so [[specs]] attributes no behaviour to this commit:

    | Shape | Commit |
    |---|---|
    | in place | `git commit --only -m "chore: dashboard and rollups after TASK-NNN" -- <the files written>`, from the checkout, now on the default branch |
    | worktree | `git -C "<main>" commit --only -m "chore: dashboard and rollups after TASK-NNN" -- <the files written>` |
    | single-branch | nothing: step 7 (or step 5's park commit) already carried these files |
    | upstream in place, upstream worktree | nothing: step 10 wrote nothing |

    **Report lines for a worktree close** — fixed, one per outcome. The *in place* shape prints **merge failed** and
    **branch kept** too, reading `worktree kept` as `branch kept` and leaving out `removed <path>`:
    - closing from: `workspace: closing from the worktree at <path> on task/TASK-NNN — merging in the main copy at <main>`
    - merge failed: `close failed at the merge: <reason> — task/TASK-NNN carries the close commit <sha> (status done) but <default> (<upstream> when there is one) does not; worktree kept; fix it and re-close — from the main copy or from <path>.`
    - not left: `workspace: could not leave the worktree in every shell (<shell> still in <path>) — nothing was merged; TASK-NNN reads done only on task/TASK-NNN; leave that shell, then re-close.`
    - remote merged: `workspace: upstream — merged task/TASK-NNN through <remote> (PR <n>); pulled <default> fast-forward; remote branch <deleted | already deleted by the host>; shared dashboard and rollups not refreshed — run /tasks triage and /feature status through a PR`
    - merge queued: `workspace: upstream — PR <n> for task/TASK-NNN queued to auto-merge on <remote> (<what is pending>); worktree kept at <path>; close again after it merges to finish.`
    - pull failed: `workspace: upstream — task/TASK-NNN merged on <remote>, but <git pull --ff-only | the tail's step <n>> failed (<git message or reason>); TASK-NNN is done; <the worktree and> branches are kept — fix what stopped it (for the tail's step 1, leave the shell still in <path>; otherwise the main copy), then re-close: it sees the merge landed and runs the tail, then steps 9–12.` (*upstream in place* drops `the worktree and`)
    - failed close: `close failed: the main copy at <main> is <not clean (<n> paths) | on <branch>, not <default>> — nothing was written; TASK-NNN stays <status>; worktree and branch untouched.`
    - wrong tree: `close: this session is in the worktree for <branch> (<toplevel>), not task/TASK-NNN — nothing was changed.`
    - clean tail: `workspace: left the worktree — proved: git rev-parse --show-toplevel = <main>; merged task/TASK-NNN into <default>; removed <path>; deleted task/TASK-NNN`
    - could not leave: `workspace: could not leave the worktree (expected <main>, got <toplevel>); merged from it via git -C — outstanding: cd "<main>" && git worktree remove "<path>" && git branch -d task/TASK-NNN`
    - not removed: `workspace: merged; <path> not removed — <git message | uncommitted: <paths> | not a worktree this skill made>; task/TASK-NNN kept — outstanding: git worktree remove "<path>" && git branch -d task/TASK-NNN`
    - branch kept: `workspace: merged; removed <path>; task/TASK-NNN not deleted — <git message>; never forced`
    - kept: `workspace: worktree kept at <path> on task/TASK-NNN — <verify | blocked: merge deferred>; re-close from there`

11. **Rollup hint** (informational; never auto-close parents). Where its feature rollup writes is step 10's table
    — the same cell, so the dashboard and the rollup never disagree — and which hints fire is read off how the close
    ended:

    | Shape | `done` | parked or deferred | queued, merge failed, not left, pull failed |
    |---|---|---|---|
    | single-branch | write the rollup before step 7's commit; every hint below | write the rollup (a park); no ship-moment hint | does not occur |
    | single-branch, with `--no-pr` or step 7's **Skip**; or no git | write the rollup, leave it uncommitted (step 10); every hint | write the rollup (a park), uncommitted; no ship-moment hint | does not occur |
    | in place | write the rollup on the default branch after the merge; every hint | write nothing (step 10); no ship-moment hint | write nothing; no hint until the re-close that merges |
    | worktree | write the rollup **in the main copy** — change directory there, or address it by absolute path when the tail could not leave — so step 10b finds it; written in the worktree it would be left on a branch about to be deleted; every hint | write nothing; no ship-moment hint | write nothing; no hint until the re-close that merges |
    | upstream in place, upstream worktree | write nothing on the default branch (step 10); print every hint | write nothing; no ship-moment hint | write nothing; no hint until the close that finds the merge landed |

    - **Ship-moment hints fire on `done` only** — the *last-open-task* suggestions, the `/feature review` prompt, and
      the changelog nudge. Nothing has shipped for a park or a deferral, and suggesting otherwise is how a story gets
      closed over an unmerged branch.
    - If this task was the last open task in its STORY → suggest `/tasks close <STORY-ID>`.
    - **A reopened `cancelled` task closing `done` under a parent that reads `cancelled`** → suggest `/tasks close <ID>` for
      that parent, in place of the last-open-task suggestion above when both name it, and print `<ID> is cancelled beside done TASK-NNN — /tasks close <ID> flips it` (step 5's roll-up says why).
    - If this task was the last open task parented straight to its EPIC, or closing a STORY leaves the EPIC with
      **no open stories and no open task parented to it directly** → suggest `/tasks close <EPIC-ID>`. An epic with
      either kind of open child is refused by its own close (§ *Closing a STORY / EPIC* step 1), so never suggest it.
    - But default behaviour for STORY/EPIC is to stay open — areas of concern keep gaining work.
    - **Feature rollup** — any task with `feature: FEATURE-NNN` that changed status here (`done`, parked at `verify`, *or* blocked on a deferred merge) → chain `/feature status FEATURE-NNN` (single-feature mode) so `status.md` and the index row reflect the new task state; the rollup must never lag a close. If it was the last open task for that feature, also suggest `/feature review FEATURE-NNN`.
    - **Spec regen offer** (STORY close only; when the project has real code but no `docs/specs/.map.yml` **or the map's `areas:` list is empty** — the [[new-project]] scaffold seeds exactly such an empty anchor — print one line — *"no usable spec map — run `/specs init` to bootstrap the spec layer"* — instead of skipping silently): map the story's merged work to spec areas — resolve each task's changed files as [[specs]] `regen --story` does: its `pr:`, told apart as a SHA or a PR number by
      `regen` step 5a's rule (`git show -m --first-parent --name-only --format= <sha>` / `gh pr diff <n> --name-only`; on a `--no-ff` merge the bare `git show --name-only` prints no files), or, with a null `pr:`, the reachable commits whose subject leads with its id, which on a `single-branch` project is every task — and match them against the `.map.yml` globs, to name the areas in the offer. **Ask nothing here about a task with
      no resolvable reference**: `regen --story` resolves the same tasks and puts that question itself, with its own
      answer-less path (it regenerates the areas the other tasks resolved and reports the rest, decided by the user,
      2026-11-15, TASK-402), so asking here would ask it twice. Name those tasks in the offer. With no task resolved and
      none missing, there is nothing to offer: say so. Then **offer** — don't auto-run — `/specs regen --story STORY-NNN`:
      *"Run `/specs regen --story STORY-NNN` now? [It regenerates <areas>.][ It asks about <task ids>, which name no
      commit or PR.]"* **No answer, nobody to ask, or `--unattended`:** do not run it, and say in the confirmation
      that it was offered and not run, with `unresolved for STORY-NNN: <task ids> — no resolvable commit or PR; their
      areas were not regenerated` for any task the offer named, in `regen`'s words. The regen's diff review is the "was this behavioral change intended?" check (the [[specs]] skill); an unexpected spec diff at story close is a finding, not churn.
    - **Changelog nudge** (don't auto-run; avoid double-nudging) — only for **task-only work that `/feature review` won't cover**: if the closed item has **no `feature:` link** (a `_loose` task or a feature-less EPIC/STORY) and represents a user-facing change, and the project has a `CHANGELOG.md`, print one line — *"consider `/roll-changelog` to record this for users."* Skip when the task has a `feature:` link (the feature's `/feature review` carries the nudge) or there's no `CHANGELOG.md`. The changelog is human-curated, so suggest, never auto-run.

12. **Confirm** — print (include the step 5d outcome: `out-of-scope: N boundary, M spawned, K decided not to do`, or
   `out-of-scope: not swept — unmerged-close resume; swept by the close that committed done` when step 4's resume skipped 5d,
   or `out-of-scope: not swept — the close stopped before 5d (<a 5b refusal | a Pause>)` when it never reached 5d,
   naming each spawned id — under `--unattended` the report is the only place anyone will see them,
   so the sweep is visibly accounted for rather than assumed — a gate whose output is invisible when it
   passes is indistinguishable from one that never ran):
    - Which file was updated
    - What changed (`status: todo → done`, `pr: null → 123`)
    - **After a re-close parked at `verify`**, each container step 5's rollup reopened or reported not reopened,
      and every `record/<ID> is unlanded …` or `record/<ID> not checked: <reason>` line it produced
    - Step 5a's `ci:` line, verbatim (task closes only; a STORY or EPIC close reads no CI)
    - Remote close result if hybrid, or why step 9 skipped it
    - Every `automatable: "<step>"` line step 5 produced, and, on a *single-branch* close, any `task/TASK-NNN` branch left
      over from before the declaration (`task/TASK-NNN left as it is — integration: single-branch`)
    - After step 6's *close and pick the residue next*, the line `next: /tasks pick <TASK-NNN>`; after its *fold back in*
      stop, the residue task and the annotation it left uncommitted
    - Any regen offered at step 11 and not run, and every file left uncommitted (step 10's table, and a `.config.yml` step 1 created when no commit carried it)

    A park or a deferral that pushed without a PR prints its `PR not opened: <reason>` line too, on any shape.

    **It runs on every close that got past step 4b** — a park, a deferral, a queued merge and a failed one included,
    a refusal at 5b, step 6 or step 7, and a **Pause** at step 5, whose report names every file left uncommitted and, for a
    refusal after 5d (step 6 or step 7), every id 5d already spawned,
    since a run nobody watched is read from this report alone. The lines step 8 and its procedures print are
    reported here too, by the shape:

    | Shape | Also print |
    |---|---|
    | single-branch | nothing more |
    | in place | the **merge-failed** line when the merge failed; the **branch kept** line when `git branch -d` refused; `PR <n> closed — merged locally in <sha>`, or the refused close with its command, when **local merge** closed a PR (the *worktree* row prints the same line when the tail's step 3 closed one) |
    | worktree | the 10b report line for the outcome — **closing-from** and then **clean tail**, **kept**, **merge failed**, **not left**, **could not leave**, **not removed** or **branch kept** |
    | upstream in place | **remote merged**, **merge queued** (`branch kept`), **pull failed** or **merge failed**; the **branch kept** line when the local delete refused |
    | upstream worktree | **remote merged**, **merge queued**, **pull failed** or **merge failed**, then the worktree tail's lines as for *worktree* |

## Closing a STORY / EPIC (`--story` / `--epic`)

Container closes are simpler than task closes — no human-test plan, no merge gate (each child task already passed both at its own close). The procedure:

1. **Children-done check** — every child TASK (and, for an epic, every STORY) must be `done`/`cancelled`; otherwise block by default, listing the open children ("STORY-001 has 2 open tasks; close them first or pass `--force`").
   **In a git repo with no upstream, and `--no-pr` not passed, the checkout must be on `<default>`**, since step 5
   commits to the current branch: a container's record on another task's `task/*` branch would land, or vanish,
   with that task. On any other branch stop before anything is written: `close: STORY-NNN not closed — the
   checkout is on <branch>, not <default>; switch to <default> and re-run`.
   **With an upstream (and `--no-pr` not passed), run step 5's checks 1–3 now**, before anything is written: the
   remote, the main copy on `<default>` with no commit ahead (behind is fine here: the fast-forward waits for step 5),
   and no `record/<ID>` yet. A failure stops here with its
   `record not branched: <reason>` line and nothing written, since a record written first would be left on whatever
   this checkout is. Step 5 runs them again, because a parallel session may have moved things.
   **Then read the container's own status**, from `HEAD`'s copy in a git repo (`git show HEAD:<file>`), as task step 4
   does: a flip an earlier run wrote and never committed is not a closed record, so this close goes on and commits it.
   When the check passed and that copy already reads what step 2 would write (`done`, or `cancelled` when every child
   is; `done` under `--force`), print `<ID> is already <status> — nothing written` and stop: nothing would change, so
   nothing is asked.
2. **Flip `status:` in the STORY.md/EPIC.md frontmatter — to `done`, or to `cancelled` when it has children
   and every one is `cancelled`.** An empty container keeps closing `done`, as before. A mix of `done` and `cancelled` children is `done`; for an epic, "every child" is its stories
   and its directly parented tasks together. A container whose work was all dropped did not get done, and
   writing `done` would contradict [`cancel`](cancel.md), which rolls the same tree up to `cancelled`. Both
   verbs state this one rule, so the tree gets one answer whichever verb closes the last child.
   With `--force` and open children, the result is `done`: forcing closes a container whose remaining work
   is being set aside, and the open children are listed in the confirmation.
3. **Parent rollup** — re-evaluate the parent: a story close may leave its EPIC with no open stories and no open task parented to it directly (suggest closing it, per step 11, and leave its status alone); an epic close ends the chain. Update what the parent's file says about this child — a story list or a requirement table in the EPIC body — so it matches; its `status:` changes only through its own close.
4. **Regenerate the dashboard** (step 10) and run step 11's hints, reading their `done` column: with an upstream, their
   *upstream* rows (a container has no task branch); with none, the second *single-branch* row under `--no-pr` or with
   no git (files left uncommitted), and the first otherwise, where "before step 7's commit" reads this procedure's step
   5 — for a STORY, that's where the **spec regen offer** fires; the changelog nudge applies only to feature-less containers. **With an upstream, step 10 writes no dashboard and step 11 no rollup**, here as for a task: the record carries only the container files steps 2–3 wrote, and the confirmation names `/tasks triage` and `/feature status` for a person to refresh through a PR.
5. **Commit the close** (git repo, `--no-pr` not passed): the container files steps 2–3
   flipped and the files step 4 wrote, and nothing else from the index — with no upstream, `git add -- <each of them
   git does not track yet>` first (a first `tasks/README.md`), since `--only` refuses a path git has never seen, then
   `git commit --only -m "chore: close STORY-NNN" -- <those files>` (`EPIC-NNN` for an epic). The subject
   does not lead with the id, so [[specs]] attributes no behaviour to it: a container close changes no
   code. Without this step the flip floats uncommitted, and the next close's clean-tree check finds it.
   **With an upstream (step 10's definition: a remote and `integration: pr-per-task`), the record goes on a
   branch of its own**, because nothing is committed on the default branch (step 10). Left in the main copy instead, it is carried silently onto the next task branch and back,
   and nothing ever lands it. Measured on TASK-296's fixture: six files sat uncommitted through a close, a
   review, a pick and a merge, and no verb mentioned them again. **This is the record-branch rule, and
   [[feature]] `review` step 5b and `decide` step 6 follow it too**, each with its own files and subject. The commit is made in a
   temporary worktree, so the tree the gate ran in never switches branch. Stop at the first step that fails,
   print `record not branched: <reason>` and every file left uncommitted, and never force:
   1. **The remote** is `git config branch.<default>.remote`, the one the upstream belongs to. Run
      `git fetch --prune <remote>`.
   2. **This tree is the main copy, on `<default>`, with no commit ahead of `<upstream>`.** Check the
      first entry of `git worktree list --porcelain`, `git symbolic-ref --short HEAD` and
      `git rev-list --count <upstream>..<default>`. Behind only → `git merge --ff-only <upstream>` first,
      since a file edited on an older base would otherwise overwrite newer upstream lines. A linked worktree,
      another branch, a commit ahead, or a refused fast-forward stops here, with nothing changed.
   3. **`record/<ID>` does not exist yet** (`record/STORY-NNN`, `record/EPIC-NNN`, `record/FEATURE-NNN`), on
      the remote (`git ls-remote --heads <remote> record/<ID>`) or locally. Otherwise an earlier record of the
      same id has not landed. Stop with `record/<ID> exists, land it first`, naming the files as for any stop. A second `/feature review` or
      `/feature decide` of one feature before the first one's record lands always stops here, and that is correct: two records of one feature must
      not race.
   4. **Commit in a temporary worktree.** `git worktree add --detach <tmp> <upstream>`, with `<tmp>` the
      system temp folder plus `<repo>-record-<ID>`. Not `worktree-root:`: that declares where a task's
      worktree lives for the work, and this one is never entered and lives for one commit. Copy each file steps 2–3 wrote into `<tmp>` at the same
      path, then `git -C <tmp> add -- <those files>` and `git -C <tmp> commit -m "chore: close STORY-NNN"`,
      the no-upstream path's subject. `add` takes a new file, such as a first review's `status.md`, where
      `commit --only` refuses it. A failure here removes `<tmp>` (`git worktree remove <tmp>`) and leaves
      this tree as it was.
   5. **`git -C <tmp> push <remote> HEAD:refs/heads/record/<ID>`.** Refused → stop, and keep `<tmp>` and
      this tree's files as they are: the commit exists only in `<tmp>`. Print its path, the sha and the push
      command still to run.
   6. **Tidy.** `git worktree remove <tmp>`. Then restore each record file in this tree, since the pushed
      branch now holds it: `git restore -- <tracked files>`, and delete the ones this run created. The main
      copy is clean again, and no local branch is left to delete. A refused removal is reported by path.

   A record file is committed whole, as on the no-upstream path, so another edit already sitting in the same
   file rides along with it.

   The confirmation names the pushed branch for a person to open a PR from (`record/STORY-NNN pushed — open
   a PR to land it`). It never opens one: whether a record lands is a person's decision, and the branch keeps
   it safe until then.
6. **Confirm** (step 12 format, without its task-only lines: a container close has no 5d sweep and reads no CI, so
   it prints neither the `out-of-scope:` count nor a `ci:` line).

## Edge cases

- **PR-only close, no GH issue link** — that's fine. `pr:` is just a backreference.
- **GH issue close fails** (e.g. already closed remotely) — log warning, still mark local done.
- **Jira MCP not authenticated** — prompt user to run authentication; pause the verb until they confirm. **No answer, nobody to ask, or `--unattended` → skip the remote step and report it**; an unattended run cannot authenticate, and pausing forever is the failure the flag exists to prevent.
- **Closing EPIC with open children** — block by default ("EPIC-001 has 3 open tasks; close them first or pass `--force`").
- **Merge deferred at 5c** — the task ends the close `in-progress` with `blocked: merge deferred`, not `done`, with the reason recorded. It stays out of "Next up", the remote issue stays open, and the ship-moment hints don't fire. Resume with `/tasks unblock {{ID}}` then re-run `close` (both from the worktree under the *worktree* shapes, where the
  parked status lives) — it runs the gate again from step 5 (the task reads `in-progress`, so it is no unmerged close), and step 8 merges what step 5c then decides. This is the merge-side mirror of parking at `verify` for an unrun Human test plan: both are honest non-completion, neither is `done`.
- **Worktree close, merge landed, tail stopped** — could not leave, removal refused (a dirty worktree, or on Windows another process whose working directory is that folder), or the branch would not delete: the task is `done`. Print the outstanding commands verbatim and **never** `--force`, `-D` or `git worktree prune`; a half-deleted folder is reported by path, not cleaned up by guesswork.
- **Merge conflict / rejected push at step 8** — the close failed. Print the merge-failed line. The task reads `done` only on `task/TASK-NNN`, where step 7 committed it; the default branch keeps its pre-close status and nothing claims `done` there. Re-closing resumes at the merge (step 4's unmerged close).

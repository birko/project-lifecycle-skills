---
id: TASK-394
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-C]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: about two dozen places a cold reader had to guess or found two sentences disagreeing

## Context

From the cold read of this skill, 2026-11-15 (EPIC-011): `claude -p --disable-slash-commands --permission-mode
acceptEdits`, cwd `%LOCALAPPDATA%/Temp/drev/close` holding only a copy of `skills/` and a brief asking for contradictions,
broken pointers, places to guess and questions with no no-answer path; the report says no skills were loaded. Points
already filed elsewhere in EPIC-011 are excluded from this task's scope (TASK-386 for regen's point 1; TASK-389, 390 for
adopt's 2 and 3 and LAYER's 1 and 2). The reader's report, verbatim:

I've finished reading the files. I read `SKILL.md`, `verbs/close.md` and `verbs/triage.md` in full (triage is the file close points to for the dashboard regen), plus `templates/README.md.tmpl` and `pick.md` step 6b, which close sends the agent to. Here are the concrete problems.

## 1. Sentences that contradict each other

**1a. Whether close updates parent files.**
- SKILL.md § Roll status up: "`close` (and any status change): after updating a TASK, re-evaluate its parent STORY, then that STORY's EPIC. A STORY whose every TASK is done should not still read `in-progress` … Update the parent files, not just the leaf."
- close.md step 11: "**Rollup hint** (informational; never auto-close parents)" and "default behaviour for STORY/EPIC is to stay open".
- The container close's step 3 has both at once: "suggest closing it, per step 11 … Update parent files, not just the leaf."

**1b. Whether a parked or deferred task gets a dashboard and feature regen.**
- Step 11: "A task parked at `verify` or blocked (merge deferred) still gets the dashboard regen (step 10) and the feature-status refresh below — the trees must show its real state".
- Step 10's table: "on a task branch left unmerged (parked at `verify`, or merge deferred) | **write nothing.**"
- Step 5 also says a worktree park makes "steps 10, 10b and 11 write nothing".

**1c. In-place close with an upstream.**
- SKILL.md: "When the default branch has an **upstream** … nothing is committed on the local default branch … and `close` merges through the remote".
- close.md step 8, "5c said merge now", tells the agent to "merge with … `--no-ff` … Check out the default branch". That is a local merge, and the same bullet assumes the in-place-with-upstream case ("a pick with an upstream that fell back to in place pushed it").
- The remote-merge rules ("With an upstream (step 4b), the merge goes through the remote") sit only inside the worktree-close bullet.

**1d. What a failed in-place merge leaves behind.**
- Step 8 and Edge cases: "leave the task at its pre-close status — don't leave a file reading `done` over a merge that never landed." But step 7 has already committed `done` on the task branch, and nothing says how to undo that commit.
- Step 4 then treats exactly that state (the branch reads `done`, the default branch reads otherwise) as an unmerged close and says "go straight to step 8's worktree merge", even when there is no worktree.

**1e. Container close with an upstream.**
- Step 10: "With an upstream, nothing is written on the default branch, neither this nor step 11's rollups. A write would dirty a copy that must stay a pure mirror".
- Container close step 5: "Copy each file this run wrote into `<tmp>` … restore each record file in this tree". This assumes the files were written in the main copy, and container step 4 runs step 10 first. It is unclear whether `tasks/README.md` is written and recorded, or not written at all.

**1f. Where an unmerged close resumes.**
- Step 4b's table row: "resume at step 8's step 2 (check the main copy, merge, remove, delete)".
- Step 4 (with an upstream): "go to step 8's remote merge" when the merge hasn't landed, or "run only step 8's tail" when it has.
- Step 8 overrides the 4b row ("every unmerged-close resume (… 4b's resume row …) goes to this paragraph's remote merge"), so 4b is wrong as written.

**1g. Steps 6–9 skipped, but step 8 still reached.**
- Step 5: "the whole close-to-`done` path (steps 6–9) is skipped".
- Step 8: "a park reaches this bullet from step 5, which skips steps 6–9 but not this".

**1h. Regenerating "by absolute path" from inside a worktree.**
- Step 10: "regenerate it in the **main copy** — by absolute path, if the tail could not leave the worktree".
- triage.md: "**Never inside a task's linked worktree** (`git rev-parse … --git-dir` differs …) … Skip it and say so."
- Triage's collection pass also finds the task root "via shape detection", which walks up from the current directory. A session stuck in the worktree would therefore either skip the regen or regenerate the worktree's `tasks/`.

## 2. References that don't say what is claimed

- **2a.** SKILL.md Conventions: "the optional progress commit offered by `/tasks close` step 6". The commit is step 7; step 6 edits frontmatter.
- **2b.** close.md step 6: "check any acceptance boxes the user just confirmed". No earlier step asks the user to confirm acceptance boxes.
- **2c.** Step 12: "`out-of-scope: N boundary, M spawned, K declined`". Step 5d's three outcomes are boundary, work (spawned) and "Decided not to do". Nothing is called "declined", and declining a spawn is forbidden ("Do not close with it unowned").
- **2d.** The default-branch question in SKILL.md is the only source for `<default>`, which close uses in steps 4, 4b, 5a and 8. Its no-answer outcome is written only for pick: "`pick` step 7 cuts nothing, step 6b falls back …". See 4a.

## 3. Points where the agent must guess

- **3a.** Step 5c, `--unattended`: "**`--unattended` → merge, without asking.** Every gate has already run and passed by this point". Nothing says what an unattended run does when 5b found a 🛑 blocker or an intent failure. Step 5b only says "Address 🛑 blockers before `done`, or note in the task why any are deferred", and the contract table has no row for a failed gate.
- **3b.** The park commit in step 5: "**Commit the finished work on the task branch** (same staging discipline as step 7)". It reads as unconditional, yet step 5's own reopen table lists "nowhere (`--no-pr`, step 7's **Skip**, no git)" as a possible outcome. It is unclear whether the park asks step 7's commit/reference/skip question interactively, and whether it commits under `--no-pr`.
- **3c.** Step 7 **Skip**, or **Reference an existing commit / PR**, on a task branch. Step 8 runs "only when the close commit landed on a `task/TASK-NNN` branch", but its skip list (`--no-pr`, non-git, single-branch, not on the task branch) doesn't include Skip. Also, "stage/commit that edit with the close" names no commit that exists on that path.
- **3d.** Step 4: "`cancelled` → warn similarly." It doesn't say whether this asks to reopen, or what happens with no answer.
- **3e.** Step 5: "Optionally run the 5b checks now (recommended)". There is no rule for `--unattended`.
- **3f.** Step 5, unfilled placeholder: "Let the user proceed or pause." It doesn't say what status "proceed" leads to. The absent-section rule next to it forbids proceeding without resolving the plan.
- **3g.** Container close step 5, no upstream: "`git commit --only -m "chore: close STORY-NNN"`" commits to the current branch. Nothing says what to do when the checkout is another task's in-place `task/*` branch.
- **3h.** triage.md: "Skip the dashboard refresh if a chained verb already succeeded but hit an error before file write". "Succeeded but hit an error" can't be evaluated.

## 4. Questions with no stated outcome when nobody answers

- **4a.** The default-branch question (SKILL.md), when asked during close. Its no-answer path is defined only for pick.
- **4b.** Step 5's placeholder warning ("confirm it's genuinely `N/A` or fill it"), interactive with no answer.
- **4c.** Step 5d, interactive: "offer `spawn`". No answer leaves a bullet that "Do not close with it unowned" forbids, and nothing resolves it.
- **4d.** Step 5c, interactive: "Default: **Yes, merge now.**" It doesn't say whether "Default" is also the outcome when nobody answers.
- **4e.** The step 5 verify park: "**offer to push and open the PR**". No outcome is given for no answer, interactively.
- **4f.** Step 11 spec regen: "ask which areas". There is an outcome only for `--unattended`.
- **4g.** Jira not authenticated: "prompt user … pause the verb until they confirm". Interactively with nobody answering, the close pauses indefinitely.
- **4h.** Step 2: "`001` if unambiguous". Nothing says what happens when it is ambiguous.

## Acceptance criteria

- [ ] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it)
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report

## Implementation plan

_Populated by `/tasks plan TASK-394` — leave empty until then._

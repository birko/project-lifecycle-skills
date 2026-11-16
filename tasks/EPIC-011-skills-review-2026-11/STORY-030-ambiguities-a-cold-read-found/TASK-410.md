---
id: TASK-410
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
findings: [DRILL-1116-C8]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: fourteen older points the eighth and ninth cold reads found once TASK-409's were fixed

> Spawned from TASK-409 on 2026-11-16.

## Context

TASK-409 ran the cold read of `close` twice (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills), once on
a first draft of its point 1 and once on the revision. Neither raised any of TASK-409's seven in the form filed. The
points about text TASK-409 or TASK-408 wrote were fixed there. These fourteen are in older text (reports kept as
`report-409.md` (A) and `report-409b.md` (B) in that folder; abridged, with their item numbers). A group because every
one is in `close.md` or a file it chains, and they share the reading this STORY's other tasks fixed:

1. **(A1, type 4)** Step 6 sends an unmet criterion to `spawn.md` § *Scope escalation*, whose step 5 asks a question
   with no answer-less path, and step 2's `--unattended` table has no row for it.
2. **(A4)** A reopen never says what it writes to `status:`; a re-close that then defers at 5c runs `block`, which
   refuses a task reading `done` or `cancelled`.
3. **(A6, B3g)** Step 3's "task not found" says neither stop nor report, and suggests `triage`, which cannot make a
   missing file findable.
4. **(A7)** Step 5's **Pause** is not in step 12's list of closes it runs for, so where its uncommitted files are named
   is unstated.
5. **(A8, B3f)** The container close's step 4 points at "the *single-branch* row", but step 10's table has two, and
   under `--no-pr` the second applies.
6. **(B1a)** Step 4's already-`done` bullet needs `<default>@{upstream}` (the upstream case), while 4b item 1 lets
   step 4 derive `<default>` only when the task branch's copy reads `done`; SKILL.md's list leaves it out too.
7. **(B1b)** 5b's conventions bullet lets the closer "note in the task why any are deferred"; its blocker rule forbids
   a deferral nobody chose.
8. **(B2a)** Step 11's spec-regen offer asks `regen --story`'s question, then offers `/specs regen <areas> --story`,
   which asks it again; `regen.md` does not say what named areas plus `--story` do; the two report lines differ.
9. **(B3a)** A merge-now close with an upstream whose PR host has no usable client: "stop with the reason" names no
   line, no left-over state (`done` committed and pushed on the branch), and no steps 9–12.
10. **(B3b)** A declared `single-branch` against a checkout on an unrelated branch: which wins is unordered.
11. **(B3c)** The default-branch stop line says "no remote HEAD" when the trigger was remotes that disagree.
12. **(B3d)** A single-branch park runs steps 10–11 before its commit and is then sent to step 10 again.
13. **(B4, nearest type 4)** Step 7's clean-tree prompt has its no-answer case spelled out only for `--unattended`.
14. **(A, aside)** SKILL.md's no-trailer convention and a runtime that asks for a trailer: neither text says which wins.

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — all
      fourteen fixed (see the plan; point 2's fix moved to step 6 after the close review)
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows a rule already stated
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-411 — seven older points the re-read of this fix found in text this task did not write

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the fourteen points in its report. Record how the runner was obtained
      **Passed 2026-11-16.** Runner: `cd %LOCALAPPDATA%/Temp/drev/close && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no Skill tool or skill list was given. It raised none of the fourteen as filed and no
      question without an answer-less path. It read the fix before the close review's blocker was fixed, and its first
      point was that same blocker (point 2's reopen status left uncommitted). Its points in text this task, TASK-409 or
      TASK-408 wrote were fixed here (the resume row's `.config.yml` note; how a PR attempt tells no PR mechanism from a
      host without a client). **Those fixes and the moved point-2 fix were not re-read.** Seven older points went to
      TASK-411 (report kept as `report-410.md`).

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision: each
fix follows a rule already stated (the precedent is named where it is not obvious).

- **1** — spawn's scope question gets its words and an answer-less path (decide nothing; the task stays open), and
  close's step 2 table a row: refuse and report, as 5b's refusal does.
- **2** — a reopen writes `status: in-progress` with the plan reset, at the start of step 5.
- **3** — not found → a stop line, nothing written; the triage suggestion goes (sibling: `cancel.md`).
- **4** — step 12 runs after a **Pause** and a step-6 refusal too.
- **5** — the container's step 4 names which *single-branch* row, by `--no-pr`.
- **6** — 4b item 1 and SKILL.md name step 4's already-`done` upstream case as needing `<default>`.
- **7** — 5b's conventions bullet defers to the blocker rule.
- **8** — close asks nothing about missing references and offers `/specs regen --story`, whose own question and
  answer-less path (TASK-402's decision) cover them once; close reports in regen's words.
- **9** — a merge with no usable PR client prints the merge-failed line, names the state left, and resumes.
- **10** — the unrelated-branch stop is read before the shape table, `single-branch` included.
- **11** — the default-branch line takes a `<why>` slot: candidates, or remotes that disagree.
- **12** — a single-branch park does not run steps 10–11 a second time.
- **13** — step 7's clean-tree prompt states its interactive no-answer path.
- **14** — SKILL.md's no-trailer rule says it outranks a runtime's instruction.

## Outcome

`close` settles fourteen older points. The one question an unattended close could reach without an answer-less path,
`spawn`'s scope escalation from step 6, now has its words and one: decide nothing, and the close refuses with the
residue filed. Step 6 owns that refusal and runs the escalation's quiet steps itself when nobody has. The story close's
spec-regen offer no longer asks `regen --story`'s question before `regen` asks it again: it offers
`/specs regen --story` and reports in `regen`'s words. A merge with no usable PR client prints the merge-failed line
and says what is left. A reopened task that defers its merge is set `in-progress` before `block`, which refuses a
closed task. Smaller: a not-found id stops with a line (and `cancel` likewise); step 12 runs after a Pause and a
step-6 refusal; the unrelated-branch stop is placed in the evidence order, `single-branch` included; the
default-branch line says why it is undetermined; a single-branch park does not run steps 10–11 twice; the clean-tree
prompt, the container's step 4 row and 5b's deferral sentence each say what they meant; SKILL.md's no-trailer rule
outranks a runtime's instruction.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the eighth and ninth reads raised the fourteen, and a read of this fix raised none of them.
- **Judgement calls:** no owner decision. The unanswered scope question refuses the close rather than closing on
  delivered scope (the stricter option; closing would be a decision nobody made). Point 2 first wrote the reopen's
  status at step 5; the close review found a Pause or refusal would leave it uncommitted and misread by the next
  close, so it is written at step 6, only where `block` needs it.
- **Siblings fixed:** `cancel.md`'s identical not-found line.
- **Close review:** one blocker (the reopen status, above), fixed. Its warnings fixed too: step 6 owns the scope
  refusal and spawn points there; an un-escalated unmet criterion is covered; a single-branch park under `--no-pr`
  still runs steps 10–11 once; the container's step 4 sentence rewritten; the unrelated-branch stop placed in the
  evidence list; remote merge points at the new bullet; the offer prints no empty area list.
- **Flagged, not fixed:** seven older points → TASK-411, one a command bug (`git reset --merge` with no target undoes
  nothing). The re-read's two fixes and the moved point-2 fix were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-404 because key 2 (reachability): `close` runs on every task, and point 1 is a question an unattended close reaches (spawn's scope escalation, from step 6) with no answer-less path, which stalls the run, while TASK-404's points are places to guess in `regen`, which runs at story close; above TASK-395/396, which run once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All fourteen hold as written (each checked against the cited lines of close.md, spawn.md, SKILL.md and regen.md); point 8's double ask confirmed: regen.md's `--story` asks the same missing-reference question close asked
- step 3b — planned: /tasks plan --no-grill (several files, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/close.md (step 2's table, 3, 4b item 1, 5, 5b, 7, remote merge, step 12, step 11's regen offer, the container close's step 4), skills/tasks/verbs/spawn.md (§ Scope escalation step 5), skills/tasks/SKILL.md (the default-branch line, its list, the trailer rule); sibling: skills/tasks/verbs/cancel.md's not-found line; no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 7 — respecced work-tracking (scope escalation's unanswered question; the unattended refusal for it; the story close's regen offer); change-review restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read raised none of the fourteen (record under Human test plan); its findings in new text were fixed, seven older ones spawned as TASK-411
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

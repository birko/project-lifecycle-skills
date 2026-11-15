---
id: TASK-397
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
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
findings: [CR-1115-P1]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# `/tasks move` puts a task under a story that waits, and the task does not inherit the wait

> Spawned from TASK-388 on 2026-11-15.

## Context

TASK-388 made `new` step 8 copy a story's `Waits on <id>.` line into the `depends-on:` of every task created under
that story, and `slicing.md` § *Where the edges live* now says the story's tasks carry its wait. A task can also
arrive under a story through `/tasks move <id> --to STORY-NNN`. `move.md` says nothing about the destination's wait,
so a moved-in task can be picked before the story it should wait on is closed. The same question applies in
reverse: should a task moved **out** of a waiting story drop the inherited id? Nothing records which `depends-on`
ids were inherited.

## Acceptance criteria

- [x] `move` states what a task moved under a story carrying a `Waits on` line does with that wait, and reports it
- [x] `move` states what happens to an inherited id when a task leaves such a story, or says why it is kept
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Cold drill: move a task into a story with a `Waits on STORY-NNN.` line. Expected: the outcome `move` states,
      with its report line. Record how the runner was obtained
      **Passed 2026-11-15:** `claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, cwd
      `%TEMP%/d397new` (a guide-free fixture: a three-story tree, `STORY-002` carrying `Waits on STORY-001.`, `TASK-010`
      `todo` under `STORY-003`, and `ref/` holding `move.md` and `slicing.md`); coldness check: "Skills loaded: none".
      The new text gave `depends-on: [STORY-001]` and `TASK-010 depends-on: STORY-001 — inherited from STORY-002 (move)`,
      with no `blocks:` edit since the id is a story. Contrast, same brief over `HEAD`'s `move.md` in `%TEMP%/d397old`
      (coldness: none): `depends-on: []`, the reader noting that copying the line "is a step in `new` … move.md says
      nothing about it"

## Outcome

`move` gains step 5b. A task moved under a story with a `Waits on` line inherits each named id into `depends-on:`, and
its id goes into the `blocks:` of each named task, as `new` step 8 does for a task created there. Each inherited id is
reported as `TASK-NNN depends-on: <id> — inherited from STORY-NNN (move)`, with a `— already in progress, so the wait
was not honoured` ending for an `in-progress` task. A `done` or `cancelled` task inherits nothing. The plan (step 3,
so `--dry-run` too) and the report (step 8) name the waits.

**Moving out keeps every id, and says so.** Nothing records which `depends-on:` ids were inherited, and an inherited
id and one named for the task's own reason look the same. A wait kept by mistake delays a pick and is reported; one
dropped by mistake lets work start out of order without a word. So the report names each id the source story's line
names that the task still carries, and leaves its removal to a person.

**Siblings.** `spawn`, `intake` and `/feature decompose` create tasks through `new`, whose step 8 already inherits the
wait, so no other verb places an open task under a story without it.

**Step 6 split.** The drill is the guard: the same brief over `HEAD`'s `move.md` gives `depends-on: []`, and over the
new text gives the inherited id and its report line. No lint case applies, since this is prose an agent reads.

**Judgement calls.**
- *Keep on the way out rather than drop.* Dropping needs a record of which ids were inherited, which would be a new
  field for one verb; keeping fails safe and is visible.
- *No ask.* `new` step 8 never asks about a wait, and a move does not either: the line is the declaration.
- *`work-tracking` respecced and restamped to `88ab1a5`*: the move requirement plus two scenarios. Its sources had
  no committed change since its last commit (`c87cf94`).

## Implementation plan

_Populated by `/tasks plan TASK-397` — leave empty until then._

## Progress log

- step 2 — picked; ranked above TASK-393 because a moved-in task is silently pickable before the story it should wait on closes (key 3 silence), fixable in one verb file (key 4), while TASK-393–396 each bundle a dozen-plus cold-read ambiguities
- step 3 — verified: held; move.md had no word on a destination story's Waits on line, so a moved-in task read depends-on: [] and pick saw no wait
- step 3b — planned inline: move step 5b (inherit in, keep out, report both), plan/report lines, spec requirement + 2 scenarios
- step 4 — layer: local
- step 5 — move.md step 5b added; step 3 plan and step 8 report name the waits; siblings: spawn, intake, decompose create through new.md step 8, which already inherits
- step 6 — cold drill contrast: HEAD's move.md gives depends-on: [], new text inherits STORY-001 with its report line; no lint case applies (prose)
- step 7 — work-tracking move requirement + 2 scenarios, restamped to 88ab1a5
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

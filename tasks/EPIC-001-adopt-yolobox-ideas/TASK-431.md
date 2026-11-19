---
id: TASK-431
parent: EPIC-001
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: []
pr: null
github-issue: null
jira-key: null
---

# *Next up* hides a task whose `depends-on:` is unmet, local or cross-repo, as it hides blocked and taken ones

## Context

Decided by the user 2026-11-19, after TASK-429. The snapshot's *Next up* (the [[tasks]] collection pass's `nextUpTasks[]`)
excludes blocked and taken tasks, but not a task whose `depends-on:` names something still open. So a waiting task can
rank near the top and take a slot from one that can start now, and the reader learns it is waiting only when `pick`
warns. `/fix-next` step 1 already excludes such tasks from its pool, so the two views disagree. TASK-429 made the same true
for cross-repo waits (`<repo>/TASK-NNN`), on the rule *treat it exactly like a local one*. During STORY-009's grill the
behaviour was described as *not offered as next work*, which is what this task makes true for both kinds.

## Acceptance criteria

- [x] `skills/tasks/SKILL.md` § *Collection pass*: `nextUpTasks[]` excludes a task whose `depends-on:` holds an id that is unmet, local or another repo's, an unresolvable one included, all read per `skills/tasks/slicing.md` § *Where the edges live*; the reason is stated inline
- [x] The excluded tasks stay visible: in the dashboard tree and in `pick`'s numbered list, marked as waiting with the ids they wait on, so hiding them from *Next up* never hides them altogether
- [x] The tie line rule (a task left out for being taken, blocked or awaiting verification is not counted in the cut) names a waiting task too
- [x] Siblings checked: `triage`'s dashboard, `pick`'s list, [[roadmap]]'s compact slice and `/fix-next` step 1 agree, and each is fixed or named as already consistent
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- How a cross-repo id resolves (TASK-429).
- `pick` refusing a waiting task: it keeps warning and lets the user start it anyway.

## Human test plan

- [x] In a scratch tree, give TASK-B `depends-on: [TASK-A]` with TASK-A `todo`, both P1, and run `/tasks`. Expected: *Next up* lists TASK-A and not TASK-B, and the tree still shows TASK-B marked as waiting on TASK-A; close TASK-A and TASK-B appears in *Next up*
  - **Passed 2026-11-19:** a scratch git tree `%TEMP%\d431\Proj` with three loose tasks: TASK-001 (P1), TASK-002 (P1, `depends-on: [TASK-001]`) and TASK-003 (P2). Run 1, `/tasks` then `/tasks triage`: *Next up* listed `TASK-001` and `TASK-003` under the heading *"blocked and waiting excluded"*, without TASK-002 (*"missing from Next up because it is waiting on TASK-001, which is still `todo`"*), and the tree read `- [ ] TASK-002 … (P1, agent) ⏳ waits on TASK-001`. Then TASK-001 was flipped to `done` in the file. Run 2, `/tasks`: *Next up* listed `TASK-002` and `TASK-003`. Runner, each: `echo "<brief>" | claude -p --model opus --permission-mode acceptEdits --allowedTools Read Grep Glob Skill Edit Write <git/ls/find/cat/head/grep/wc/test/date> --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd the scratch tree; the briefs asked for the snapshot and the tree, naming no dependency, marker or expected line. Coldness check: **partial**, the skill roster and this repo's skill files reachable; output names no task id or commit of this change. One-reader points, not filed: the marker's order against `(priority, assignee)` in a tree row, and that the waiting rule sends a reader to `slicing.md` even for a local id.

## Outcome

**What changed.**
- **`nextUpTasks[]`** (`skills/tasks/SKILL.md` § *Collection pass*) leaves out a **waiting** task. A task waits when its
  `depends-on:` holds an unmet id: a local task or story that is neither `done` nor `cancelled`, or another repo's id that
  is unmet or cannot be resolved, all read per `slicing.md` § *Where the edges live*. The reason is stated inline.
- **The snapshot's heading** reads *blocked and waiting excluded*.
- **The tie-line rule** counts a waiting task, like a taken or blocked one, as never in the ranking.
- **A waiting task stays visible everywhere else (criterion 2):** `triage`'s tree and `pick`'s list mark it
  `⏳ waits on <ids>`. `pick` keeps it on offer with its existing warning, so a person can still start it.

**Siblings (criterion 4):**
- `/fix-next` step 1 already excluded unmet `depends-on`, and the two views now agree.
- [[roadmap]] has no *Next up* of its own; its compact slice is the snapshot's.
- `block.md` and `close.md` describe blocked tasks leaving *Next up*, which still holds.

**Step-6 split: 0/0.** Prose only; `skills-lint.sh` is a contract pin, not evidence. Proof: the `## Human test plan` runs.

**Judgement call.** *A new marker, `⏳ waits on <ids>`, rather than reusing `⚠ blocked`.* A waiting task is not
blocked (nobody held it, and it starts as soon as its dependency closes), and § *Lifecycle* keeps `blocked` for a
person's hold.

**Spec.** `work-tracking`: the snapshot requirement excludes waiting tasks and names the marker, with a scenario *A task
waiting on an open dependency*.

## Implementation plan

Drafted 2026-11-19 at pick (5 criteria).
1. `skills/tasks/SKILL.md`: `nextUpTasks[]` excludes waiting tasks; the snapshot heading; the tie-line rule.
2. `triage.md` and `pick.md`: the `⏳ waits on <ids>` marker.
3. Siblings: `/fix-next`, [[roadmap]], `block`, `close`. Respec `work-tracking`; lint.

## Progress log

- 2026-11-19 — picked; planned at pick; built and parked at `verify` (76ef383); human test passed on a scratch tree; verify → done

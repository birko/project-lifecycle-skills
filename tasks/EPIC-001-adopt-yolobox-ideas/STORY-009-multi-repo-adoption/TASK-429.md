---
id: TASK-429
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: [TASK-428]
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: []
pr: null
github-issue: null
jira-key: null
---

# `depends-on:` and `blocks:` accept another repo's task as `<repo>/TASK-NNN`, resolved read-only through the family root

## Context

STORY-009's decisions (2026-11-19): cross-repo pointers become machine-readable in the two link fields only. Today about 420 task files across the `C:\Source\Birko` family cite another repo's ids in prose, and none in a field, so no verb can see that a task waits on another repo (BardStudio's TASK-005 is blocked on *Birko TASK-672* in its `blocked:` reason alone). Decided: `depends-on:` and `blocks:` accept `<repo>/TASK-NNN`, with `<repo>` the folder holding that repo's `tasks/` (TASK-428). An unmet one counts like a local unmet dependency. A reference whose repo or task cannot be found counts as still waiting and is reported, never as an error and never as satisfied. Prose `blocked:` reasons stay prose, and existing prose references are not swept (only writers switch).

## Acceptance criteria

- [x] [[tasks]] `slicing.md` § *Where the edges live* states the qualified form, which fields take it, and that it is resolved read-only through the declared family root (TASK-428), never written across
- [x] Every reader of `depends-on:` (the collection pass's next-up exclusion, `pick`'s unmet-dependency check, `/fix-next` step 1's pool exclusion, `audit`'s `broken-links`, `cycles` and `out-of-order`) treats a qualified id as unmet until that task reads `done` or `cancelled`, and reports an unresolvable one by name
- [x] A repo with no declared family root reports a qualified id as unresolvable rather than guessing where its siblings live
- [x] `audit`'s `broken-links` does not flag a qualified id as a dangling local id
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Rewriting the existing prose references (decided: no sweep).
- `blocked:` reasons, which stay prose.

## Human test plan

- [x] In two scratch sibling repos under one scratch family root, give a task in repo A `depends-on: [B/TASK-001]` while B's TASK-001 is `todo`, and run `/tasks` in A. Expected: A's task is not offered as next work, and the reason names `B/TASK-001`; flip B's task to `done` and it is offered
  - **Passed 2026-11-19**, on a scratch family `%TEMP%\d429\fam` holding two git repos, `Core` (TASK-001, `todo`) and `Shop` (TASK-001 `depends-on: [Core/TASK-001]`, TASK-002 `depends-on: [Nowhere/TASK-001]`; `siblings:` / `root: ..` in Shop's config), run from `Shop`, three runs in order. (1) `/tasks audit`: *"TASK-001 depends-on Core/TASK-001 resolved: Core/TASK-001 … is todo"*, and *"Cycles — none found. Note: Core/TASK-001 is a cross-repo edge. The walk treats it as a leaf, so a cycle that crosses repos would not be detected."* (2) `/tasks pick TASK-001`: *"⚠ Dependencies not met: `Core/TASK-001` (resolved through `siblings.root: ..` to `fam/Core`) is still `todo`."* (3) After Core's TASK-001 was flipped to `done` and committed, `/tasks audit`: *"TASK-001 depends-on Core/TASK-001, which is done → drop Core/TASK-001 from TASK-001's depends-on (satisfied dependency)"*. The step's *"not offered as next work"* is tested as `pick`'s warning, because the snapshot hides no unmet dependency, local or cross-repo (Outcome). Runner: `echo "<brief>" | claude -p --model opus --permission-mode acceptEdits --allowedTools Read Grep Glob Skill Edit Write <git/ls/find/cat/head/grep/wc/test> --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills %TEMP%/d429/fam`, cwd `Shop`, briefs standing in for the user. Coldness check: **partial**, the skill roster and this repo's skill files reachable; the briefs named no dependency, qualifier or expected line; output names no task id or commit of this change. `Core` was never written (clean after every run).
- [x] Point a `depends-on:` at `Nowhere/TASK-001`. Expected: one line reports it unresolvable, and the task counts as still waiting
  - **Passed 2026-11-19**, same fixture: both audits reported *"TASK-002 depends-on Nowhere/TASK-001 — cannot resolve: no member named "Nowhere" under the family root fam/ (members: Core, Shop)"*, and run 3 added *"counts as still waiting, never as satisfied"*. Runner and coldness as above. One reader's point, not filed: run 1's (a)1 asks which severity an unresolvable reference takes, since the `broken-links` row is 🔴 and the rule sets it apart from a dangling id.

## Outcome

**What changed.** `depends-on:` and `blocks:` may name another repo's task or story as `<repo>/TASK-NNN` or
`<repo>/STORY-NNN`. The rules live once, in `skills/tasks/slicing.md` § *Where the edges live*, and every reader points
there:
- **Resolution:** read-only, through the declared family root. Step 1b's walk finds the member by its `--across`
  qualifier, then the `^id:` pattern finds the item. Nothing is written into the other repo, so `blocks:` is one-sided
  across repos.
- **Met:** when the item reads `done` or `cancelled`, exactly as a local id.
- **Unresolvable** (no root, no member, no such id): it counts as still waiting and is reported
  `<id> — cannot resolve: <why>`, never as an error and never as satisfied.
- **A bare id always means this repo's item.**
- **Unchanged:** prose `blocked:` reasons stay prose, and existing prose references are not swept.

**Readers updated (criterion 2):**
- `pick`'s *Dependencies not met* warning.
- `/fix-next` step 1's pool exclusion.
- `audit`'s `broken-links`: resolved in its own repo, unresolvable reported as `cannot resolve`, never as dangling.
- `audit`'s `cycles`: a qualified id is a leaf, and the report says once that a cycle crossing repos is not detected.
- `audit`'s `out-of-order`.
- `block --on`: validated in its own repo, with a warning when it cannot be resolved.

`cancel`'s dependents warning, `move` and `new` copy ids without resolving them, so they are unaffected.

**The collection pass has no next-up exclusion for `depends-on:`, local or cross-repo.** Criterion 2 listed one, and the
grill's question 8 described one (*"not offered as next work"*), but none exists: the snapshot's *Next up* never hid a
task with an unmet local dependency. `pick` warns, and `/fix-next` excludes. The controlling decision was *"treat it
exactly like a local one"*, so the cross-repo edge does exactly what the local one does, and the Human test plan's
*"not offered as next work"* is tested as `pick`'s warning instead. Hiding unmet dependencies from *Next up* would
change local behaviour too, so it is left to the user and not built here.

**Criterion 3** (no family root → reported as unresolvable) is the *cannot resolve* rule's first cause. **Criterion 4**
is `broken-links`.

**Step-6 split: 0/0.** Prose only; `skills-lint.sh` is a contract pin, not evidence. Proof: the `## Human test plan` runs.

**Spec.** `work-tracking`: the slicing requirement gains the qualified-edge clause and two scenarios. `defect-draining`:
the pool exclusion names another repo's id and the unresolvable case.

## Implementation plan

Drafted 2026-11-19 at pick (5 criteria).
1. `skills/tasks/slicing.md` § *Where the edges live*: the one definition (fields, qualifier, read-only resolution, met, unresolvable, bare ids).
2. Point every reader at it: `pick`, `/fix-next` step 1, `audit` (`broken-links`, `cycles`, `out-of-order`), `block --on`.
3. Respec `work-tracking` and `defect-draining`; lint.
- re-close 2026-11-19 — human tests passed (three runs on a scratch two-repo family); verify → done; review verdicts from the park stand, diff unchanged since 8eb00db

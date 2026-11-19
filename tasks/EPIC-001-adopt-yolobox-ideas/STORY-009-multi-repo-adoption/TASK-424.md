---
id: TASK-424
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-027]
pr: null
github-issue: null
jira-key: null
---

# A tasks-skill parent check reports a polyrepo's cross-repo story references as missing

## Context

**Found while doing TASK-059** (2026-11-17), named by the full `/adopt-project` run in `C:\Source\Birko\Consumers\WorkoutTracker`
(report: TASK-059 § Outcome, Phase B; one runner): *"`/tasks`: the parent check reports EPIC-002's STORY-037/038 as missing,
but they are references to stories in the framework repo."*

WorkoutTracker's `tasks/EPIC-002-birko-backports/EPIC.md` says its framework-side work was re-homed into
`Framework/Birko.Framework/tasks/EPIC-016-birko-backports-from-reps` *"(STORY-037 / STORY-038)"* — ids that exist only in
the sibling repo's tree, where `--across` (SKILL.md § *Collection pass* step 1b) shows ids collide across repos and
are only unique as `<repo>/STORY-NNN`. The run did not say **which** check fired (`/tasks triage`'s parent check, step 4b;
`/tasks audit`'s `broken-links`; or [[roadmap]]'s divergence audit), nor whether the reference it read was frontmatter or
prose. So the first job is to reproduce it.

## Acceptance criteria

- [x] The check that reports STORY-037/038 is identified by running it on WorkoutTracker (read-only), and the line it prints is quoted here with the verb and step that produced it
- [x] That check either treats a reference to another repo's id as out of scope (not missing), or the task records why reporting it is correct; a reference to a **local** missing id is still reported
- [x] Any sibling check reading the same kind of reference (`triage` 4b, `audit` broken-links, `roadmap`) is searched and fixed or named as different (AGENTS.md § Working rules)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- How a polyrepo family should track cross-repo work in general — STORY-009's model question (and TASK-419).
- Editing WorkoutTracker's own tree.

## Human test plan

- [x] Run the identified check in `C:\Source\Birko\Consumers\WorkoutTracker` from a fresh session. Expected: no `missing` line for STORY-037/038, and a deliberately broken local `parent:` in a scratch copy is still reported
  - **Passed 2026-11-19:** in a scratch copy of WorkoutTracker (`docs/`, `tasks/`, `CLAUDE.md` copied to `%TEMP%\wt424\WorkoutTracker`, with one line added to EPIC-001's body: *"The offline sync follow-up is tracked as STORY-099."*, a story with no file), `/tasks triage` wrote `> Parents out of step (1): EPIC-001 names STORY-099, which does not exist → edit the epic body.` and nothing for EPIC-002's STORY-037/038. Runner: `echo "<brief>" | claude -p --model opus --permission-mode acceptEdits --allowedTools Read Grep Glob Skill Edit Write <ls/find/cat/head/grep/wc/test/git> --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd the scratch copy; brief asked to run `/tasks triage` and print the dashboard, naming no story or check. Coldness check: **partial** — the brief withheld the expected lines; the skill roster and this repo's skill files were reachable; output names no task id or commit of this change. The runner's point (a)5 (it took `Framework/Birko.Framework/tasks/…` as not resolving without testing for the path) is one reader's, so it is not filed.

## Outcome

**The check, identified (criterion 1).** It is `/tasks triage` step 4b, the last row of its parent table (*an epic whose
body names a `STORY-NNN` … that story has no file*). WorkoutTracker's own committed dashboard, `tasks/README.md:39`, quotes it:

> Parents out of step (2): EPIC-002 names STORY-037, which does not exist → edit the epic body — it is hand-owned; EPIC-002 names STORY-038, which does not exist → edit the epic body — it is hand-owned.

The reference it read is **prose**, not frontmatter: `EPIC-002-birko-backports/EPIC.md` lines 13–14, *"re-homed … in the
framework's own tasks tree at `Framework/Birko.Framework/tasks/EPIC-016-birko-backports-from-reps` (STORY-037 / STORY-038)"*.
Read-only: WorkoutTracker was not edited, and the reproduction came from its committed dashboard and epic file.

**What was fixed.** The row now reads only ids this tree could hold. It skips a `STORY-NNN` the body marks as another
tree's, by one of two checkable marks: the id is qualified `<repo>/STORY-NNN` (the form `--across` prints), or it sits in
the same paragraph, list item or table row as a path or link into a `tasks/` tree that does not resolve inside this repo.
An unmarked id with no file here is still reported, so a local missing story is still caught.

**Step-6 split: 0/0.** Prose only. `skills-lint.sh` is a **contract pin, not evidence**. The proof is the
`## Human test plan` run (triage in WorkoutTracker shows no `missing` line for STORY-037/038, and a deliberately broken
local reference in a scratch copy is still reported), not run, so this parks at `verify`.

**Judgement calls.**
- *Mark by evidence in the body, not by narrowing what the check reads.* Rejected: reading only the requirement matrix's
  Story column. Epic bodies name their own stories in prose too (this repo's EPIC-001 sequencing table, DraCode's success
  criteria), so narrowing would drop real detections, which is what TASK-375 added the row for.
- *A path that does not resolve inside this repo* is the test, not "looks like another repo". It can be checked with one
  existence test, so two runs agree.
- *Skipped ids are not reported at all.* Another tree's ids are that tree's to check. Printing them as notes would bring back
  the noise this removes.
- *Siblings:* `/tasks audit`'s `broken-links` reads frontmatter fields only (`depends-on`, `blocks`, `parent`, `feature:`),
  which always name this tree's ids, so it has no prose reference to misread. [[roadmap]]'s divergence audit reads
  folders and frontmatter, not epic bodies. Both are named as different, and neither is changed.

**Spec.** `work-tracking`: the dashboard requirement's parent-check clause states the two marks, and a scenario
*Epic body notes stories that live in another repo* is added.

**Flagged, not fixed.** None. WorkoutTracker's tree is out of scope; its dashboard clears the next time its `triage` runs.

## Implementation plan

Drafted 2026-11-19 by `/fix-next` (step 3b, no grill: nobody present), after step 3 identified the check.

1. `skills/tasks/verbs/triage.md` step 4b, last row: skip a `STORY-NNN` the epic body marks as another tree's (qualified
   `<repo>/STORY-NNN`, or beside a path into a `tasks/` tree that does not resolve inside this repo). Keep an unmarked
   missing id reported. State the reason inline.
2. Siblings: `/tasks audit` `broken-links` and [[roadmap]]'s divergence audit, checked for prose reads of epic bodies.
3. Respec `work-tracking`; run the lint.

## Progress log

- step 2 — picked; ranked above TASK-420 because key 4: TASK-420 and TASK-423 each carry an open design question for the user, where this one starts with a reproduction this run can do; key 1 is weak for all three (a false report, a stop, a missing path); key 6 inert, every candidate is under STORY-009, which declares no theme
- step 3 — verified: held, and identified: `/tasks triage` step 4b's last row, quoted from WorkoutTracker's `tasks/README.md:39`; the reference is prose in `EPIC-002-birko-backports/EPIC.md:13-14`, beside a path into the framework repo's tree
- step 3b — planned: drafted in place after step 3's reproduction, no grill (triggers: 4 criteria)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/tasks/verbs/triage.md (step 4b); no test file: prose; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh; proof is the Human test plan run, not run
- step 7 — respecced work-tracking; requirements changed: the dashboard requirement's parent-check clause; scenario added: Epic body notes stories that live in another repo
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human test passed (scratch WorkoutTracker triage run); verify → done; review verdicts from the park stand, diff unchanged since f25beea

---
id: TASK-424
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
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

- [ ] The check that reports STORY-037/038 is identified by running it on WorkoutTracker (read-only), and the line it prints is quoted here with the verb and step that produced it
- [ ] That check either treats a reference to another repo's id as out of scope (not missing), or the task records why reporting it is correct; a reference to a **local** missing id is still reported
- [ ] Any sibling check reading the same kind of reference (`triage` 4b, `audit` broken-links, `roadmap`) is searched and fixed or named as different (AGENTS.md § Working rules)
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- How a polyrepo family should track cross-repo work in general — STORY-009's model question (and TASK-419).
- Editing WorkoutTracker's own tree.

## Human test plan

- [ ] Run the identified check in `C:\Source\Birko\Consumers\WorkoutTracker` from a fresh session. Expected: no `missing` line for STORY-037/038, and a deliberately broken local `parent:` in a scratch copy is still reported

## Implementation plan

_Populated by `/tasks plan TASK-424` — leave empty until then._

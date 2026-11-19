---
id: TASK-432
parent: null
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: in-progress
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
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

# Rewrite README.md so it describes the skills' current behaviour

> Filed with nobody to answer — inferred, not chosen: parent, priority, assignee.

## Context

The user asked (2026-11-19): *"update readme if necessary rewrite it so it correctly informs about the behaviours of
the lifecycle skills"*.

`README.md` (877 lines) is the front page for people who install these skills, and it has drifted from the skill
definitions over ~430 tasks. Known drift found before filing: the title and §1 name 7 skills while `skills/` holds 17;
the task status `review` was renamed `verify` (FEATURE-003) and `blocked` became a field; `integration:`
(`pr-per-task` | `single-branch`), `workspace: worktree`, pushed-branch-means-taken and `record/<ID>` branches
(FEATURE-001) are missing; §6 claims a project-local skill shadows a same-named global one, which Claude Code does not
do; "This repo runs its own lifecycle" says `docs/features/` is empty by design and describes a three-check lint, while
there are five features and ten checks. The README is hand-owned (not a generated file), so it is edited directly.

Sources of truth for the rewrite: each skill's `SKILL.md` and `verbs/*.md`, the harvested `docs/specs/*.md`,
`CHANGELOG.md`, `AGENTS.md`.

## Acceptance criteria

- [x] Every skill folder in `skills/` and `skills-pi/` is named in the README with what it does, its entry command and
      where it plugs into the lifecycle.
- [x] Every behavioural claim in the README matches the current skill definitions — in particular the task status
      vocabulary (`verify`, the `blocked:` field), the integration model (`pr-per-task` default, `single-branch`,
      worktrees, upstream behaviour), the `/tasks close` gate's passes, the feature decision states and gates, the
      roadmap DV codes, the specs and fix-next behaviour.
- [x] No claim that a project-local skill shadows a global one.
- [x] "This repo runs its own lifecycle" matches the repo as it is (features present, lint checks, `single-branch`).
- [x] The README states rules by pointing at the skill that owns them rather than copying long lists that will go
      stale (AGENTS.md § *Defer to a shared inventory*).
- [x] `bash .github/workflows/skills-lint.sh` passes.

## Out of scope

- Changing any skill's behaviour. A skill found to contradict itself while reading for the rewrite gets its own task
  (`/tasks spawn`), not a fix here.
- `docs/architecture.md`, `AGENTS.md` and `CHANGELOG.md` content.
- Deferred to TASK-433 — `intake.md` line 4 says "severity theme" against its own subject ladder.

## Human test plan

- [ ] Read the new README top to bottom as someone about to install the skills. Expected: you can say which skill to
      reach for to start a project, file a task, take an idea to stakeholders, drain review findings, and what `done`
      means for a task — without opening a `SKILL.md`.
- [ ] Pick five behavioural claims at random and check each against the owning `SKILL.md`/verb file. Expected: all five
      match.

## Implementation plan

1. Gather the drift per skill family (three read-only audits: `tasks`; `feature`/`roadmap`/`specs`; every other skill
   plus install/layering/this-repo sections), each citing file:line.
2. Rewrite the README around the same skeleton (at a glance → how they stack → each skill → worked example → gates and
   satellites → rulebook → install → this repo), shorter, pointing at owning files for long lists.
3. Run the lint; reread against the acceptance list.

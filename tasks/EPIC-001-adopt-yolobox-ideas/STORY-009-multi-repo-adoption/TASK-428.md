---
id: TASK-428
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: verify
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

# `siblings.root` walks down: every git repo below the family root is a member, however deep

## Context

STORY-009's decisions (2026-11-19): family membership is one declared root, with members derived by walking down to each repo's own `.git`. Today `siblings.root` means *the directory whose immediate children are the sibling projects* (`skills/tasks/templates/config.yml`, [[tasks]] § *Collection pass* step 1b). That cannot describe the `C:\Source\Birko` family, whose repos sit one or two levels down (`Framework/`, `Consumers/Symbio/`, `Symbio.Consumers/FlowerFurStudio/`). The decision redefines the field rather than adding one: no repo declares it yet, and a one-level family reads the same, because each child's `.git` stops the walk at once.

## Acceptance criteria

- [x] The `siblings.root` definition (the config template's comment and § *Collection pass* step 1b) reads: members are the git repos found below the root, the walk stopping at each `.git` (a repo's own subfolders are never members), recomputed every run
- [x] A member with no `tasks/` tree is counted as a project without tasks, as the step already does; a folder that is not a repo is walked into, never counted
- [x] The qualifier `--across` prints is the name of the folder that holds the member's `tasks/` (a monorepo whose layer sits in a subfolder is named by that subfolder), stated where `<repo>/TASK-NNN` is defined
- [x] Every reader of the field (`/tasks --across`, `/roadmap --across`, `audit`, and the `pick` / `triage` refusals) is checked against the new definition, and fixed or named as unaffected
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Who writes the field (TASK-430).
- Qualified ids in `depends-on:` / `blocks:` (TASK-429).

## Human test plan

- [ ] In a scratch copy of one family repo with `siblings:` / `root:` set to the family root (relative to its root), run `/tasks --across` from a fresh session. Expected: the members found include repos at both depths (`Framework`'s `Birko.Framework` tree and `Consumers/Symbio`), ids print as `<repo>/TASK-NNN`, and nothing is written outside the scratch copy

## Outcome

**What changed.** `/tasks --across` used to read only the immediate children of `siblings.root`, which cannot describe a
family whose repos sit at different depths. It now **walks down** from the root. A member is a git repo, or a plain folder
holding its own `tasks/` (the case the one-level probe always counted). The walk stops at each member and never enters it,
skips `.`-prefixed folders and `node_modules`, and is recomputed every run. A member's task tree is its top-level `tasks/`
or, for a repo keeping its layer in a subfolder (TASK-420's monorepo shape), the `tasks/` of an immediate subfolder that
holds `tasks/.config.yml`. `<repo>` in `<repo>/TASK-NNN` is now defined: the name of the folder holding that member's
`tasks/`. A one-level family reads exactly as before.

**Criteria.**
- 1–2: § *Collection pass* step 1b and the config template's comment.
- 3: the *Qualify every id* bullet.
- 4, readers: step 1b is the one place the walk is defined. `/roadmap --across` (`roadmap/SKILL.md` § scope, which defers to
  step 1b), `audit --across` and the snapshot header (step 2b's `N projects, M with task trees`) all read its result, so
  they change with it. The `pick` and `triage` refusals reject the switch before any walk, so they are unaffected. `specs init`'s
  *meta-root of a polyrepo* question does not read `siblings.root`, so it is named as different. The invoking-repo bullet's
  *"immediate child"* wording is updated to the walk.

**Judgement calls.**
- *Plain folders holding `tasks/` stay members.* Dropping them would have broken the one-level aggregator families the
  old probe served, which the decision said must read the same.
- *The one-level bound is replaced, not kept as a cap.* The decision was "however deep". The crawl the bound guarded
  against is now covered two ways: by stopping at every repo, and by the header naming the resolved root and the
  member count, so a wrong root shows on the first run.
- *Look one level into a repo for a subfolder task tree, no deeper,* and only where `tasks/.config.yml` marks it. That
  finds the monorepo shape without walking a repo's source tree.

**Step-6 split: 0/0.** Prose only; `skills-lint.sh` is a contract pin, not evidence. Proof: the `## Human test plan` run.

**Spec.** `work-tracking`: the `--across` requirement describes the walk, the member rule and the qualifier, with a
scenario *Family at two depths*.

## Implementation plan

Drafted 2026-11-19 at pick (5 criteria).
1. `skills/tasks/SKILL.md` § *Collection pass* step 1b: replace the immediate-child probe and the *one level, never recursive* bound with the walk down, the member rule and the task-tree rule; define `<repo>`.
2. `skills/tasks/templates/config.yml`: the `siblings` comment.
3. Readers: `roadmap`, `audit`, the snapshot header, the `pick`/`triage` refusals, `specs init`.
4. Respec `work-tracking`; lint.

---
id: TASK-428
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

- [x] In a scratch copy of one family repo with `siblings:` / `root:` set to the family root (relative to its root), run `/tasks --across` from a fresh session. Expected: the members found include repos at both depths (`Framework`'s `Birko.Framework` tree and `Consumers/Symbio`), ids print as `<repo>/TASK-NNN`, and nothing is written outside the scratch copy
  - **Not counted 2026-11-19 (run 1):** a scratch clone of BardStudio (`%TEMP%\d428\BardStudio`, remote removed) with `siblings:` / `root: C:/Source/Birko` added ran `/tasks --across` read-only. The walk found 23 members plus the invoking repo (24 projects, 13 with task trees), at both depths, including `Framework`'s task tree one level inside that repo. But the runner could not render the snapshot: collecting about 4,000 task files needed a script, and Python was not allowed. That is a limit of the test harness, so the step is not counted. Its point (a)1 was a defect this change introduced: two members can share a folder name once the walk reaches several depths (here the scratch `BardStudio` and `Consumers/BardStudio`). It was fixed before run 2 (`0dc6f2d`): such members are qualified by their path from the root.
  - **Passed 2026-11-19 (run 2):** same clone, the runner allowed to write and run a collector under `%TEMP%\d428`. Header: `tasks/  (local; 5 of 13 differ: 4 hybrid, 1 with no .config.yml) · root C:/Source/Birko → C:\Source\Birko\ · 24 projects, 13 with task trees`. Ids print qualified: `Symbio/TASK-777`, `Birko.Framework/TASK-130` (the monorepo's subfolder task tree), and the two colliding copies as `Consumers/BardStudio/TASK-029` and the scratch copy's absolute path. Nothing was written outside the scratch folder: every repo under `C:\Source\Birko` was clean after the run except `Games/Birko.Games`'s `docs/BRIEF.md`, an uncommitted change last modified 2026-10-21, a month before the run. Runner: `echo "<brief>" | claude -p --model opus --permission-mode acceptEdits --allowedTools Read Grep Glob Skill Write <python/git/ls/find/cat/head/grep/wc/test> --disallowedTools Edit NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills C:/Source/Birko %TEMP%/d428`, cwd the clone, `GIT_CONFIG_*` env for `safe.directory`; the brief asked for the full snapshot, naming no member, depth or qualifier. Coldness check: **partial**, the skill roster and this repo's skill files reachable; output names no task id or commit of this change. One-reader points not filed: the header's *"of N"* in the mode slot is undefined; an invoking repo outside the root fits no header example; how the `features/` slice merges under `--across`.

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

**Found by the drill and fixed before closing:** two members sharing a folder name are qualified by their path from the
root (a walk at several depths can meet duplicates; a one-level probe never could).

**Spec.** `work-tracking`: the `--across` requirement describes the walk, the member rule and the qualifier, with a
scenario *Family at two depths*.

## Implementation plan

Drafted 2026-11-19 at pick (5 criteria).
1. `skills/tasks/SKILL.md` § *Collection pass* step 1b: replace the immediate-child probe and the *one level, never recursive* bound with the walk down, the member rule and the task-tree rule; define `<repo>`.
2. `skills/tasks/templates/config.yml`: the `siblings` comment.
3. Readers: `roadmap`, `audit`, the snapshot header, the `pick`/`triage` refusals, `specs init`.
4. Respec `work-tracking`; lint.
- re-close 2026-11-19 — human test passed on run 2 (run 1 not counted: harness lacked python); the drill's name-collision finding fixed before the close (0dc6f2d), re-linted; verify → done

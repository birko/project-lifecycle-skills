---
id: TASK-428
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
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

- [ ] The `siblings.root` definition (the config template's comment and § *Collection pass* step 1b) reads: members are the git repos found below the root, the walk stopping at each `.git` (a repo's own subfolders are never members), recomputed every run
- [ ] A member with no `tasks/` tree is counted as a project without tasks, as the step already does; a folder that is not a repo is walked into, never counted
- [ ] The qualifier `--across` prints is the name of the folder that holds the member's `tasks/` (a monorepo whose layer sits in a subfolder is named by that subfolder), stated where `<repo>/TASK-NNN` is defined
- [ ] Every reader of the field (`/tasks --across`, `/roadmap --across`, `audit`, and the `pick` / `triage` refusals) is checked against the new definition, and fixed or named as unaffected
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Who writes the field (TASK-430).
- Qualified ids in `depends-on:` / `blocks:` (TASK-429).

## Human test plan

- [ ] In a scratch copy of one family repo with `siblings:` / `root:` set to the family root (relative to its root), run `/tasks --across` from a fresh session. Expected: the members found include repos at both depths (`Framework`'s `Birko.Framework` tree and `Consumers/Symbio`), ids print as `<repo>/TASK-NNN`, and nothing is written outside the scratch copy

## Implementation plan

_Populated by `/tasks plan TASK-428` — leave empty until then._

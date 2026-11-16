---
id: TASK-414
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-16
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1116-R48]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: three older points two independent cold readers both raised once TASK-404's were fixed

> Spawned from TASK-404 on 2026-11-16.

## Context

TASK-404 verified its fix with the two-reader rule (adopted 2026-11-16 after the one-reader `close` chain stopped
converging): two cold readers, each `cd %LOCALAPPDATA%/Temp/drev/<regen-a | regen-b> && claude -p
--disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, a fresh copy of `skills/` in each folder;
coldness check: both said no skills were registered and they had no Skill tool. Reports kept as
`%LOCALAPPDATA%/Temp/drev/regen/report-2r-a.md` and `report-2r-b.md`. Neither raised any of TASK-404's seven. Six points
were raised by both; three were in text TASK-404 wrote and were fixed there. These three are in older text (reader items
in brackets):

1. **(A7, B4)** A bare `/specs regen` (no area, no flag), and `--all` combined with named areas or with `--story`: the
   Args and step 1 say nothing.
2. **(A8, B7)** A renamed requirement whose scenario lines also changed: "a rename whose statement and scenarios are
   otherwise unchanged changes none" and the table's "renamed … plus any scenario lines that changed" leave unstated
   whether it is classified, asked about, or can block the unattended accept.
3. **(A6, B9)** `regen.md` cites "SKILL.md's *Untracked files are out*" as a named rule; SKILL.md has no section by that
   name (the sentence sits in its *What the scan covers* bullet).

**Not filed: points only one reader raised** — A: 3, 5; B: 6, 8, 10 (B3 is TASK-405's open decision). By the rule they are
a reader's sample, not findings.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405

## Human test plan

- [ ] Re-run the two-reader drill (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, two cold readers, `skills/` at the fix).
      Expected: none of the three raised by both. Record how each runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-414` — leave empty until then._

---
id: TASK-417
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1117-R49]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: four older points two independent cold readers both raised once TASK-414's were fixed

> Spawned from TASK-414 on 2026-11-17.

## Context

TASK-414 verified its fix with the two-reader rule: two cold readers, each `cd %LOCALAPPDATA%/Temp/drev/<regen414-a |
regen414-b> && claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, a fresh copy of
`skills/` in each; coldness check: both said no skills were registered and no Skill tool. Reports kept as
`%LOCALAPPDATA%/Temp/drev/regen/report-414-a.md` and `report-414-b.md`. Neither raised TASK-414's three. Eight points were
raised by both; four were in text TASK-404 or TASK-414 wrote and were fixed there. These four are in older text (reader
items in brackets):

1. **(A2, B2b)** Step 5a builds the task → files map **once**, before the per-area loop, and checks reachability against
   "the sha step 2 recorded" — a HEAD recorded per area, which under `--all` can differ between areas; and `--story` /
   `--feature` resolution (Args) runs that check before any area has been harvested. Which sha the check uses is unstated.
2. **(A5, B3e)** "Write each area as soon as its review is accepted" sits under step 3's `--all` fan-out; a multi-area run
   without `--all` (`regen a b`, or `--story` resolving several areas) is not told whether to write as it goes.
3. **(A6, B3f)** `--story` and `--feature` passed together: the Args and step 1 never say; the report templates read
   `<STORY-NNN | FEATURE-NNN>`, assuming one.
4. **(A7, B3d)** The missing-reference question's answers: what `none` does (the `unresolved for` line, or no line), and
   what a reply naming an unmapped area does (step 1's "unknown area → stop" covers arguments only).

**Not filed: points only one reader raised** — A: 4; B: 1a (fixed in TASK-414 anyway), 1b, 3a, 3b.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405

## Human test plan

- [ ] Re-run the two-reader drill (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, two cold readers, `skills/` at the fix).
      Expected: none of the four raised by both. Record how each runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-417` — leave empty until then._

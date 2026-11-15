---
id: TASK-404
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-R40…R47]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: seven older points the sixth cold read and TASK-403's review found once TASK-403's were fixed

> Spawned from TASK-403 on 2026-11-15.

## Context

TASK-403 re-ran the cold read of `regen` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/regen` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-403's eight came back; two points about text TASK-403 wrote were fixed there, and the "nobody to ask" point went to
TASK-405. Six are in older text (report kept as `report-6.md`, items 1, 3, 5, 6, 7, 9; abridged):

1. **R40 — named areas plus `--story`**: close step 11 offers `/specs regen <areas> --story STORY-NNN`, but regen's
   Args define the two separately and never say what both together mean (the named areas only, a union, or re-asking).
2. **R41 — the Workflow tool**: step 3 defers to "the runtime's own rule", and a runtime that permits it when a skill
   says to call it defers back; "one agent per area" also exceeds a runtime cap on agents per workflow at 10+ areas.
3. **R42 — PR number or commit SHA in `pr:`**: nothing tells them apart, and an all-digit short SHA looks like a PR
   number, which the text warns must never reach `git show`.
4. **R43 — the project-root walk**: SKILL.md says it is "identical to the [[tasks]] skill's", whose ambiguous branch
   asks where `tasks/` lives and writes `.config.yml`; whether regen asks that, writes that, or uses `docs/specs/` is
   unstated.
5. **R44 — where `decisions.md` is**: step 4 checks "their `decisions.md` rows" with no path or link.
6. **R45 — judgement calls with no fixed test**: two runs can disagree on *too large*; and a spec whose frontmatter
   does not parse (verify's *never generated*) is not said to be a first-ever harvest or not.

7. **R47 — Purpose is outside the stable-wording rule** (raised by TASK-403's plan and its close review): the rule
   covers requirements only, so a harvest that rewords Purpose every run keeps the area from ever being *unchanged*,
   and the rewrite is accepted unattended because a Purpose change is never classified.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of
      the seven points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-404` — leave empty until then._

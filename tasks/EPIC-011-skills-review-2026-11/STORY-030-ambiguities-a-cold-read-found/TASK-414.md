---
id: TASK-414
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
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

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405
- Deferred to TASK-417 — four older points both cold readers of this fix raised

## Human test plan

- [x] Re-run the two-reader drill (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, two cold readers, `skills/` at the fix).
      Expected: none of the three raised by both. Record how each runner was obtained
      **Passed 2026-11-17.** Runners: `cd %LOCALAPPDATA%/Temp/drev/<regen414-a | regen414-b> && claude -p
      --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each a fresh copy of `skills/` and the
      same brief; coldness check: both said no skills were registered and no Skill tool. Neither raised the three. Eight
      points were raised by both: four in text TASK-404 or this task wrote, fixed here (`--all` with named areas against
      the skip rule; `shaped-by not recovered` missing from step 7; "partly parses" undefined; a guideline read as a
      cap), four older ones filed as TASK-417. **Those fixes were not re-read.** One-reader points stay in
      `report-414-a.md` / `report-414-b.md` under `drev/regen`.

## Implementation plan

Drafted inline 2026-11-17 (three points in one file): a bare regen lists areas and writes nothing; `--all` covers named
areas; a rename whose scenario lines changed has those lines classified; the citation names SKILL.md's real section.

## Outcome

`regen` settles three older points and four of its own. A bare `/specs regen` lists the areas and regenerates nothing;
`--all` covers any named areas, which (with a story's or feature's areas) are always harvested. A renamed requirement
whose scenario lines changed has those lines classified like any change. The untracked-files citation names
SKILL.md's real section. From the drill: `shaped-by` is recovered from a broken header only when its own line parses,
step 7 reports when it is not, an unattended run never overwrites an unparseable existing spec, and a runtime's size
guideline is not an agent cap.

- **Step-6 split:** 0/0 — prose; the lint is a contract pin. Evidence: the two-reader drill raised none of the three.
- **Judgement calls:** a bare regen does nothing rather than defaulting to `--all` (a regen of every area is a choice,
  never a default). The unparseable-spec overwrite was raised by one reader only but is fixed, being in TASK-404's text
  and able to drop requirements with nobody reviewing.
- **Close review:** inline (a few sentences): conventions — no new ask-step, reports named; intent — all three met;
  correctness — the drill's shared points in this task's or TASK-404's text fixed; security and comments not applicable.
- **Flagged, not fixed:** four older shared points → TASK-417.

## Progress log

- step 2 — picked by the user ("414"); the only defect left in the pool. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: all three hold at HEAD as filed
- step 3b — planned inline (one file, three points)
- step 4 — layer: local
- step 5 — fix in skills/specs/verbs/regen.md (step 1, step 2's unmapped citation and first-harvest sentence, step 3's cap, step 4's rename and unattended accept, step 7); lint OK (20 skills)
- step 6 — 0/0 (prose); evidence the two-reader drill (record under Human test plan)
- step 7 — respecced specs-from-code (bare regen; `--all` with named areas; a rename's changed scenarios; an unparseable spec not overwritten unattended)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

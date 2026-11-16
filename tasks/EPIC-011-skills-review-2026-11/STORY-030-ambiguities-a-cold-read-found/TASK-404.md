---
id: TASK-404
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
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

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason — six
      fixed; R45's *too large* judgement recorded as not a defect (runtimes differ in what one pass holds), with a
      measured report added
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Whether regen needs a declared unattended flag: TASK-405
- Deferred to TASK-414 — three older points both cold readers of this fix raised

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix) with two independent
      readers (the two-reader rule, adopted 2026-11-16). Expected: none of the seven points raised by both. Record how
      each runner was obtained
      **Passed 2026-11-16.** Runners: `cd %LOCALAPPDATA%/Temp/drev/<regen-a | regen-b> && claude -p
      --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each folder a fresh copy of `skills/`
      and the same brief; coldness check: both said no skills were registered and no Skill tool. Neither raised any of
      the seven. Six points were raised by both: three in text this task wrote, fixed here (`specs/SKILL.md`'s stale
      `<areas> --story` offer; the fan-out opt-in, which misstated the runtime's rule; step 7's missing `outside the
      named areas` line) — **those fixes were not re-read**; three older ones went to TASK-414. One-reader points stay in
      the reports (`report-2r-a.md`, `report-2r-b.md`), unfiled.

## Implementation plan

Drafted 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). No point needs an owner's decision.

- **R40** — Args: named areas plus `--story` regenerate the named areas only; the story adds provenance and reports its
  tasks outside them (close step 11 now offers `--story` alone, TASK-410).
- **R41** — this instruction is never a runtime's fan-out opt-in: fan out only when the user asked, else serially;
  batch within an agent cap.
- **R42** — `pr:`'s form: seven or more hex characters that `git rev-parse --verify` resolves is a SHA, other digits a
  PR number (siblings: close's reference prompt and step 11's resolution).
- **R43** — SKILL.md: the tracker's walk only — no question, no `tasks/.config.yml` write; nothing found → the cwd,
  reported as inferred.
- **R44** — the ledger's path, `docs/features/FEATURE-NNN/decisions.md`.
- **R45** — *too large*: **not a defect** as a judgement (runtimes differ in what one pass holds, so two runs can rightly
  disagree), fixed by reporting what was measured; an unparseable spec counts as a first-ever harvest.
- **R47** — the stable-wording rule covers Purpose.

## Outcome

`regen` settles seven older points. Named areas given with `--story` regenerate the named areas only. A `pr:` value is
told apart by form (seven or more hex characters that resolve to a commit are a SHA), and `close` now writes SHAs with
`--short=7`, since plain `--short` follows `core.abbrev` and can go shorter. The project-root walk is the tracker's walk
only, with no question and no `tasks/.config.yml` write. The decisions ledger has its path. Purpose falls under the
stable-wording rule, so an area stops being reworded into *changed* every run. An unparseable spec is a first-ever
harvest, recovering what `shaped-by` it can. Whether a fan-out counts as the user's opt-in is the runtime's call: a
user's `--all` qualifies under Claude Code, a chaining caller does not. *Too large* stays a run's own judgement and
now reports what it measured.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the two-reader cold read: no point raised by both was one of the seven.
- **Judgement calls:** no owner decision. R45's *too large* is recorded as not a defect rather than given a fixed
  number, which would misfire across runtimes; the report now carries the measurement.
- **Siblings fixed:** `close.md`'s two `pr:` SHA writes (`--short=7`), its reference prompt and its step-11
  resolution; `specs/SKILL.md`'s description of the story-close offer.
- **Close review:** no blocker; its one warning (`--short` under `core.abbrev`) and its notes fixed.
- **Flagged, not fixed:** three older points both readers raised → TASK-414; one-reader points unfiled under the
  two-reader rule.

## Progress log

- step 2 — picked by the user's direction ("two-reader pass, then move on" from the `close` chain); by the keys TASK-413 would rank first (key 2: `close` runs on every task). Ranked above TASK-395/396 because key 2 (reachability): `regen` runs at every story close, they once per repo. Keys 6 and 7 did not discriminate. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All seven hold as written (R40's trigger in close is gone since TASK-410, but the Args still leave both together undefined for a person typing them); R45's *too large* half is a capacity judgement, recorded as not a defect and given a measured report
- step 3b — planned: /tasks plan --no-grill (three files, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/specs/verbs/regen.md (Args, steps 2, 3, 4, 5a, Edge cases), skills/specs/SKILL.md (shape detection); siblings: skills/tasks/verbs/close.md's reference prompt and step-11 resolution; no automated test reads prose, so the check is the two-reader cold read; lint OK (20 skills)
- step 7 — respecced specs-from-code (too large's report; Purpose's wording; named areas with a story; `pr:`'s form; init's root walk); work-tracking and change-review restamped
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the two-reader cold read raised none of the seven (record under Human test plan); its shared points in new text were fixed, three older ones spawned as TASK-414
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

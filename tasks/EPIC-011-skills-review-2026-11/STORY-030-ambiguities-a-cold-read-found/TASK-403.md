---
id: TASK-403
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
findings: [DRILL-1115-R32…R39]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: eight older points the fourth and fifth cold reads found once TASK-402's were fixed

> Spawned from TASK-402 on 2026-11-15.

## Context

TASK-402 re-ran the cold read of `regen` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/regen` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-402's seventeen came back; the points about text TASK-402 wrote were fixed there. Three are in older text, so they
are filed here (the reader's report, items 6, 7 and 10, abridged; kept at `%LOCALAPPDATA%/Temp/drev/regen/report-4.md`):

1. **R32 — do source globs include untracked files?** Step 2 says "Resolve the area's `sources` globs to a concrete
   file list"; SKILL.md says the `:(glob)` pathspec rule "binds every verb that resolves a glob" and "Untracked files
   are out"; step 3 says "Untracked files count as changes"; *Edge cases* says "harvest reads the tree as it is". A new,
   uncommitted source file is harvested or not depending on which is followed.
2. **R33 — the unmapped check in a project without git.** Step 6's scan set is "every file git tracks", and step 7
   still requires the count "even when it is zero". Nothing says whether to skip it, glob the filesystem, or report it
   unknown.
3. **R34 — which *changed* entries change behaviour.** Step 4 classifies "each entry above that changes behaviour" and
   excludes only a pure rename, while a **changed** entry is any line different, rewording included. The unattended
   accept ("or the diff changed no behaviour") turns on that call, with no test given.

The fifth read (same runner and brief, after TASK-402's follow-up fixes; `report-5.md`) repeated R33 and added five
more in older text:

4. **R35 — which HEAD is `generated-at`**: SKILL.md says HEAD at harvest time, step 5d "current `git rev-parse HEAD`";
   under `--all` the reviews and writes come after every harvest, so HEAD can move between them.
5. **R36 — "its step 4" / "verify step 3"** in regen.md point into `verify.md`, which has two numbered lists
   (*Staleness definition* and *Steps*); name the list.
6. **R37 — what a `--all` fan-out agent returns**: "each returning the new spec body" loses the suspected bugs and the
   *too large* signal only the harvesting agent has.
7. **R38 — a renamed scenario**: the lost-scenario rule restores the old one word for word when the code still
   behaves so, which leaves both versions in the block; requirement renames are handled, scenario renames are not.
8. **R39 — is a Purpose change classified?** Step 4 shows it "in one line" but classifies only table entries, and the
   unattended accept and the *unchanged* test both read it.
## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
      — none needed one: each fix follows from a rule the text already states (see the plan)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Older points the re-read found in text this task did not write: TASK-404; whether regen declares an unattended
  flag: TASK-405

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of
      the eight points in its report. Record how the runner was obtained
      **Passed 2026-11-15.** Runner: `cd %LOCALAPPDATA%/Temp/drev/regen && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` first; coldness
      check: the runner said no skills were loaded and it had no Skill tool. It raised none of R32–R39, and found every
      question had an answer-less path. It raised two points in text this task wrote, fixed here (step 4's classify rule
      against the first-harvest exception; step 2's command not re-rooting an external glob). **Those two fixes were not
      re-read.** Points in older text went to TASK-404 and TASK-405 (report kept as `report-6.md`).

## Implementation plan

Drafted by the Plan subagent, 2026-11-15 (`/tasks plan --no-grill`, from `/fix-next` step 3b). All eight are defects
in `regen.md`; each fix follows from a rule the text already states, so no owner decision.

- **R32** — step 2 resolves `sources:` over the tree harvest reads: tracked files on disk plus untracked ones git does
  not ignore (`git ls-files --cached --others --exclude-standard`); SKILL.md's *Untracked files are out* scopes the
  unmapped scan only.
- **R33** — step 6 without git: report `unmapped: not checked — no git`, never a count.
- **R34** — every changed/added/removed entry changes behaviour; a rewording the code does not contradict is restored
  verbatim by the stable-wording rule.
- **R35** — step 2 records the HEAD it read; 5d stamps that, 5a's ancestor check uses it.
- **R36** — name verify's list: *Staleness definition* step 4, *Steps* step 3.
- **R37** — a fan-out agent returns body, file list, recorded HEADs, suspected bugs, or *too large* / *map stale*.
- **R38** — a scenario whose Given/When/Then matches an unpaired new one is a renamed scenario, not lost.
- **R39** — a Purpose change is shown, never classified (cannot be Unexplained), but the area is not *unchanged*.

Risks: a harvest rewording Purpose every run keeps the area from being *unchanged* (stable wording covers requirements
only — a new rule, out of scope); the fan-out return must carry the recorded HEAD.

## Outcome

`/specs regen` settles eight more places a cold reader had to guess. A harvest now reads the working tree, so a new
uncommitted source file is specced rather than silently omitted. `generated-at` is the HEAD the harvest read, not HEAD
at write time. A project without git reports its unmapped check as not checked instead of a count. A reworded but
unchanged requirement is restored, not classified. A renamed scenario keeps its old name. A Purpose change is shown but
never classified. A fan-out agent returns everything the review needs. References into `verify.md` name which list.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: the fourth and fifth reads raised the eight points, and a re-read of this fix raised none of them.
- **Judgement calls:** no owner decision; each fix follows from a stated rule (harvest reads the tree as it is; the
  stable-wording rule; step 4 classifies table entries). R33 reports *not checked* rather than globbing the filesystem,
  because a count over a different set than the git scan set cannot be reproduced. The rejected stricter reading of
  R32, resolving tracked files only, would leave every new file out of the regen that follows the edit adding it.
- **Close review:** no blocker. Fixed its warnings: deleted-but-tracked files left out of step 2's list, steps 6
  and 7 carrying the no-git *not checked*, `SKILL.md`'s *Untracked files are out* scoped to the scan. **Sibling fixed:**
  `verify.md`'s render, which would have printed an all-clear for a project without git.
- **Flagged, not fixed:** seven older points → TASK-404 (the seventh is the Purpose-rewording risk the plan named); whether `regen` declares an unattended flag → TASK-405, a
  design question for the user. **The cold reads of `regen` are not converging**: six reads have each found 8–17 new
  points, each round smaller and further from real use. TASK-405 is the only one of the latest round with behaviour
  behind it.

## Progress log

- step 2 — picked; ranked above TASK-401 because key 3 (silence): R32 leaves open whether a new, uncommitted source file is harvested at all — a spec that silently omits it reads as covering the area — and R35 can stamp a `generated-at` the spec was not written from, while TASK-401's silent case needs hybrid mode plus a queued merge; key 4 also favours it (eight points in one file, against TASK-401's ~730-line restructure). Keys 6 (all share `contract-drift`) and 7 (both P2) did not discriminate
- step 3 — verified: held. R32–R39 hold as written against regen.md (steps 2, 3, 4, 5d, 6 and *Edge cases*) and SKILL.md's `generated-at` line; R33 is the same gap as TASK-402's second re-read item 11. Each fix appears to follow from rules the text already states (harvest reads the tree as it is; the stable-wording rule; step 4 classifies table entries), so no owner decision is expected — the plan is asked to flag any it finds
- step 3b — planned: /tasks plan --no-grill (three criteria, eight points)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/specs/verbs/regen.md (steps 2, 3, 4, 5a, 5c, 5d, 6); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the cold re-read of the fixed text raised none of R32–R39 (record under Human test plan); its findings in new text were fixed, older ones spawned as TASK-404 and TASK-405
- step 7 — respecced specs-from-code (requirements changed: harvest grounding, diff classification, write + stamp, unmapped check, verify's render)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

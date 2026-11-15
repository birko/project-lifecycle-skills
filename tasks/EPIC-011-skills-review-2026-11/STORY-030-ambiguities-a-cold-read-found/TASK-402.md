---
id: TASK-402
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
findings: [DRILL-1115-R15…R31]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: seventeen older points the second and third cold reads found once TASK-393's were fixed

> Spawned from TASK-393 on 2026-11-15.

## Context

TASK-393 re-ran the cold read of `regen` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/regen` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-393's fixed points came back, and three points about wording TASK-393 wrote were fixed there. The thirteen below
are in older text, so they are filed here. The reader's claims, abridged (full report:
`%LOCALAPPDATA%/Temp/drev/regen/report.md`, items 1–4, 6, 8–13, 15, 16):

1. **R15 — "verify it (next paragraph)"** in step 5a points at the missing-`status:` paragraph; the reachability
   check it means is in *Every path: the evidence must be reachable…*, further down.
2. **R16 — step 5b's `shaped-by-unresolved` causes vs step 5a**: read literally, 5b's "no `pr:`" counts every
   null-`pr:` task as unresolved even when the subject fallback found evidence — every task on a `single-branch` repo.
3. **R17 — `--story`/`--feature` features are added to every regenerated area without evidence**, while 5a says
   "Attribute only on evidence".
4. **R18 — missing references: `close` step 11 skips the whole regen; `regen --story` regenerates the resolved areas
   and asks about the rest.**
5. **R19 — Unexplained → `/tasks new` (regen step 4) vs `/tasks spawn` (`fix-next` step 7).**
6. **R20 — an unchanged area**: step 4 runs per changed area, 5a/5d for accepted areas; whether an empty-diff area is
   re-stamped is unstated, and if not it stays stale and is re-harvested on every `--all`. "unchanged" is undefined.
7. **R21 — does step 3's skip apply to `regen <area>`?** It sits under `--all` but argues it is correct on any run.
8. **R22 — which `generated-at` for `git merge-base --is-ancestor <sha> <generated-at>`** before the new stamp exists
   (and with none on a first harvest, or no git).
9. **R23 — is `shaped-by-unresolved` per area or per project?**
10. **R24 — "never a second copy of the list" is followed by the list** (`todo`, `cancelled`), and tasks § *Lifecycle*
    does not say which states mean the work never landed.
11. **R25 — `--story` on a `single-branch` repo** resolves only from `pr:`, which is always null there.
12. **R26 — `--feature` "(same mechanics)"** but the missing-references question and report are worded for a story.
13. **R27 — "huge area" has no threshold.**

TASK-393's third read (same runner and brief, after its follow-up fixes; report `%LOCALAPPDATA%/Temp/drev/regen/report.md`
items 2a, 2b, 3d, 3e, 3f) repeated R16, R20, R21 and R22, and added four more in older text:

14. **R28 — step 4 shows stamp changes** ("Changes outside the requirements (the Purpose, a stamp)") before steps
    5a–5d have computed any stamp.
15. **R29 — `specs/SKILL.md`'s "after step 4's own reconciliation"** names no verb; it means `init` step 4, and beside
    `regen.md` reads as regen's diff review.
16. **R30 — step 3's uncommitted-change skip condition on a non-git project**: no test given, and whether the skip
    applies at all is unstated.
17. **R31 — "for a PR number, resolve its merge commit first"** gives no command; and `--story` does not say what to
    report for a task whose files resolve but match no area.

## Decisions (2026-11-15, the user)

Four points changed behaviour, so each was put to the user with a recommendation; the user chose it every time:

- **R20 — an unchanged area is restamped, not reviewed.** No requirement and no Purpose change → no accept question;
  steps 5a–5d run with the body as it stands, reported `restamped, no requirement changed`. Rejected: leaving it
  untouched, which keeps it stale in `verify` so every `--all` harvests it again.
- **R21 — step 3's skip is `--all`'s only.** A named area, or one `--story`/`--feature` resolved, is always harvested.
  Rejected: skipping on every invocation, which would answer a request for an area with `already current`.
- **R17 — a flag-resolved feature is added only where its tasks' files reach.** An area reached otherwise gets nothing
  from the flag and those tasks count unresolved. Rejected: adding it everywhere, which breaks *Attribute only on
  evidence*.
- **R18 — close offers the regen over the resolved areas.** With references missing and no answer, `close` step 11
  offers `/specs regen <resolved areas> --story` and reports the rest, as `regen --story` does. Rejected: skipping the
  whole offer, which drops areas nobody declined.

## Acceptance criteria

- [x] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed — all four were
      put to the user instead and are recorded under *Decisions*, so nothing is left open
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Older points the re-reads found in text this task did not write: TASK-403

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of
      the seventeen points in its report. Record how the runner was obtained
      **Passed 2026-11-15**, twice. Runner: `cd %LOCALAPPDATA%/Temp/drev/regen && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` before each run;
      coldness check: both runners said no skills were loaded and they had no Skill tool. Neither raised any of
      R15–R31 as written, and both found every question had an answer-less path. Each raised points in text this task
      wrote, fixed here: run 1 the non-git skip claim, *unchanged* against "accepted areas only", the template's pointer
      to 5b, "step 6 lists the files", the state gate missing from `--story`, an unreadable PR, plus two one-line slips in
      lines already edited ("step 5", a "no" answer); run 2 "step 7 reports them", the `ignore:` pointer to verify,
      step 7 missing the unreadable-PR line, 5a's count missing the declared-`pr:` case, and which body an unchanged area
      keeps. **The tick covers R15–R31, read on the text before run 2's fixes; those fixes were not re-read.** Points in
      older text went to TASK-403 (reports kept as `report-4.md` and `report-5.md`).

## Implementation plan

Drafted by the Plan subagent, 2026-11-15 (`/tasks plan --no-grill`, from `/fix-next` step 3b).

> ⚠ Acceptance criteria question: points left under *Open decision* will be raised again by the re-read, so put the
> owner decisions to the user before it, as TASK-393 did.

### Point by point (all in regen.md unless named)

- **R15** — "verify it (next paragraph)" → point at *Every path: the evidence must be reachable…*.
- **R16** — 5b's cause list becomes a pointer to 5a's *Attribute only on evidence* count.
- **R17** — **owner decision**: add a flag-resolved feature only to areas its tasks' files reached (recommended), or keep it and say why.
- **R18** — **owner decision** (close.md step 11 and its table row): offer the regen over the resolved areas and report the missing ones (recommended), instead of skipping it all.
- **R19** — clause: a caller with a task in flight files through `/tasks spawn`.
- **R20** — **owner decision**: an area with no requirement change skips review and is restamped (repo practice).
- **R21** — **owner decision**: step 3's skip is `--all`'s only (recommended) or any invocation.
- **R22** — the ancestor check is against HEAD, the commit step 5d stamps; no git → 5b's `derived: false`.
- **R23** — clause: it counts tasks, not areas — one number per run.
- **R24** — reword "Today it resolves to…" as the test's current result.
- **R25** — `--story` (and close step 11) resolve a null `pr:` through 5a's subject rule.
- **R26** — `<STORY-NNN|FEATURE-NNN>` in the question and report.
- **R27** — too large = cannot be read whole in one pass; the run's own test.
- **R28** — stamps are not shown in step 4; they come after acceptance.
- **R29** — SKILL.md: "init step 4's reconciliation".
- **R30** — non-git: verify finds no anchor, so nothing is skipped; point there.
- **R31** — `gh pr view <n> --json state,mergeCommit`; a task matching no area is reported `no mapped area`.

### Risks

- 5b must stay a pointer to 5a, or the count's meaning drifts again.
- close.md step 11 prose and its unattended table row change together.
- Respec specs-from-code, and work-tracking if close.md changes.

## Outcome

`/specs regen` no longer leaves seventeen places to guess. `--story` (and `close`'s regen offer) resolve a task with no
`pr:` through the subject rule, so a `single-branch` repo no longer sends every story to the "which areas?" question.
`shaped-by-unresolved` is one count, defined only in step 5a and the same on every area a run writes. A
story's feature reaches only the areas its tasks touched. An unchanged area is restamped without review. The re-run
skip applies only under `--all`. Pointers that named the wrong place now name the right one.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the cold re-read: TASK-393's second and third reads raised the seventeen points, and two re-reads of this fix raised
  none of them.
- **Judgement calls:** four behaviour changes (R17, R18, R20, R21) went to the user with recommendations, all accepted
  (see *Decisions*). R19 and R24 were wording, so each got a clarifying clause rather than a "not a defect" record. R24
  kept the minimal rewording instead of adding a "never landed" inventory to `tasks` § *Lifecycle*, which would have
  widened the change into another skill.
- **Siblings fixed:** `tasks/verbs/close.md` step 11 and its `--unattended` row (R18, R25); `specs/SKILL.md` (R29).
- **Close review:** correctness failed once on `work-tracking.md`'s `--unattended` requirement, which still said close
  skips the regen; fixed, with three warnings (close's question pointer, the circular `--story`/5a pointer, step 4's
  heading) and the state-gate note.
- **Flagged, not fixed:** eight older points the re-reads found → TASK-403. Run 2's fixes were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-401 because key 3 (silence): R16 makes `/specs regen` stamp an inflated `shaped-by-unresolved` into every spec on a `single-branch` repo (every task has a null `pr:`), a plausible wrong number DV8 and Gate A read later, while TASK-401's silent case needs hybrid mode plus a queued merge; key 4 also favours it, since TASK-401 must first restructure a ~730-line file. Keys 6 (all share `contract-drift`) and 7 (both P2) did not discriminate
- step 3 — verified: held. R15–R18, R20–R23 and R25–R31 hold as written against regen.md, SKILL.md and close.md; R19 (new vs spawn) and R24 (the "today" list) are wording, not contradictions — a caller with a task in flight files through spawn, and the list is the test's current result — so each gets a clarifying clause rather than a not-a-defect record. Siblings: `close.md` step 11 and its unattended-table row share R18 and R25's resolution
- step 3b — planned: /tasks plan --no-grill (more than one file, three criteria)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/specs/verbs/regen.md, skills/specs/SKILL.md (R29), skills/tasks/verbs/close.md step 11 and its unattended row (R18, R25); no automated test reads prose, so the check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: cold re-reads 1 and 2 of the fixed text raised none of R15–R31 (record under Human test plan); their findings in new text were fixed, older ones spawned as TASK-403
- step 7 — respecced specs-from-code (requirements changed: regen args, fan-out skip scope, classification + unchanged restamp, shaped-by derivation, provenance stamps) and work-tracking (story-close regen offer)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

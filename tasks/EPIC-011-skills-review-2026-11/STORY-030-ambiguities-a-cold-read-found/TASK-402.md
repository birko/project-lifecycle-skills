---
id: TASK-402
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

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of
      the seventeen points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-402` — leave empty until then._

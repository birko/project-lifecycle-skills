---
id: TASK-386
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P1
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-R1]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# `/specs regen --all` skips an area whose sources have uncommitted edits

## Context

From the cold read of `regen` (EPIC-011), point 1, a regression from TASK-288. `regen` step 3 skips an area that
`verify`'s staleness check reports fresh with an unchanged file list. But `verify.md` says *"Uncommitted source edits
are not counted"*, and `regen`'s own Edge cases call regenerating after editing *"the normal case"*. So `--all` run
after editing code reports exactly the edited areas `already current` and never re-harvests them. Nothing limits the
skip to a re-run after an interruption.

## Acceptance criteria

- [x] The skip never applies to an area with an uncommitted edit to any of its sources (or to the map)
- [x] The rule says how a re-run after an interruption is recognised, if the skip stays limited to that case — it does not stay limited: with the third condition the skip is correct on any run, and `regen.md` step 3 says so
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Cold drill: on a fixture whose spec is fresh, edit a source without committing and run `/specs regen --all`.
      Expected: the area is harvested, not reported `already current`. Record how the runner was obtained
  - **Passed 2026-11-15:** the runner decided *harvested and reviewed*. It checked all three conditions with
    git output (fresh: `git diff 976bcd2..HEAD -- ':(glob)src/**'` empty; file list `src/calc.py` equals `sources:`;
    `git status --porcelain` printed ` M src/calc.py`) and quoted step 3's third condition as the reason. Read-only
    decision drill: the runner applied step 3 and wrote nothing, so no harvest ran.
  - **Runner:** `claude -p --disable-slash-commands --allowedTools "Bash(git:*)" "Read" "Grep" "Glob" < brief`, cwd
    `%TEMP%\d386`, a fresh git fixture with no agent guide: one area `calc` (`src/**`), its spec committed fresh,
    then `src/calc.py` edited and left uncommitted; `regen.md` and `verify.md` copied into `ref/`. The brief named
    the two files and asked for skip-or-harvest without saying which was expected. **Coldness check:** asked to
    list its skills and slash commands, the runner answered *none*.

## Outcome

`/specs regen --all` skipped an area whenever `verify` called it fresh. `verify` ignores uncommitted edits on
purpose, so after the usual edit-then-regen the edited areas were reported `already current` and never harvested.
`regen.md` step 3 now adds a third skip condition: no uncommitted change, untracked files included, to any of the
area's sources (each external source checked in its own repo) or to `.map.yml`. `docs/specs/specs-from-code.md`'s
fan-out requirement says the same, gains a scenario, and is restamped.

**Step 6 split.** The change is prose, so no test fails when it is reverted. The proof was a bidirectional run of
the rule's git probes on a scratch fixture (verify diff empty in every case): clean tree → old rule skip, new rule
skip; edited source, new untracked source and edited map → old rule **skip**, new rule **harvest**. That gives 3 of 3 dirty
cases flipping and the clean case unchanged. The cold drill above then showed a reader applies the new prose that way.
Contract pin, not evidence: the lint (10 checks green) shows links and frontmatter only.

**Judgement calls.**
- *Criterion 2.* The stricter-looking option was to keep the skip for re-runs only and define how one is
  recognised (for example, a spec newer than every dirty source by mtime). Rejected: mtime is machine state, and
  with the dirty check the skip is correct on any run, so there is no run to recognise. Cost accepted: an
  interrupted run whose sources are still uncommitted re-harvests those areas, with an empty diff under the
  stable-wording rule.
- *A dirty map turns the skip off for every area*, as the criterion asks. A finer per-area reading of a map diff
  was rejected as parsing for a one-run saving.
- *Step 7* was a scoped regen of `specs-from-code` by hand under the stable-wording rule: the spec's anchor
  (9fb8237) had no committed source change since, so this edit was the only drift.

**Flagged, not fixed.** `show.md`'s freshness footer prints `fresh ✓` for an area with uncommitted edits too.
That follows `verify`'s deliberate rule and suppresses no work, so it is not this defect, and nothing was spawned.

## Implementation plan

1. `skills/specs/verbs/regen.md` step 3, the re-run skip: add a third condition beside *fresh* and *file list equal* —
   no uncommitted change to any of the area's sources (`git status --porcelain -- ':(glob)<glob>' ...`, each external
   source in its own repo) and none to `.map.yml`. Any output, untracked files included, means harvest.
2. State why the condition is needed: `verify` step 4 ignores uncommitted edits on purpose, so `verify`'s verdict
   alone cannot back a skip on the path regen's Edge cases call the normal case.
3. Criterion 2 is conditional: with the dirty check, the skip is correct on **any** run, not only a re-run after an
   interruption, so there is no re-run to recognise. Say so, and give the one cost: an interrupted run whose
   sources are still uncommitted re-harvests those areas, and the stable-wording rule makes that diff empty.
4. Siblings: grep for any other verb that skips on `verify`'s verdict (none expected; `already current` elsewhere is
   `init`'s reconcile vocabulary).
5. Step 7: `/specs regen specs-from-code` for the requirement at `docs/specs/specs-from-code.md:341`.
6. Lint.

## Progress log

- step 2 — picked; ranked above TASK-388 because both are silent wrong results, and key 2 (reachability) separates them: this fires on the normal edit-then-regen path, TASK-388 only once a story is cancelled
- step 3 — verified: held — `regen` step 3 skips on `verify`'s verdict, and `verify` step 4 does not count uncommitted source edits by design, so an edited area reads fresh
- step 3b — planned inline, not through the Plan subagent: 3 criteria; one file plus its spec
- step 4 — layer: local
- step 5 — fix in skills/specs/verbs/regen.md step 3; prose, no test file; lint 10/10 checks green
- step 6 — bidirectional probe on scratch fixture: 3/3 dirty cases flip skip→harvest, clean case unchanged; cold drill passed (runner: no skills); contract pins = skills-lint
- step 7 — respecced specs-from-code; requirements changed: Fan-out harvests in parallel and reviews serially (+1 scenario)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

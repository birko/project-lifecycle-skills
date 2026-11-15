---
id: TASK-390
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
findings: [DRILL-1115-L1, DRILL-1115-L2, DRILL-1115-A3]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# LAYER.md still names two delegating rows, and test files alone are both a working runner and `unknown`

## Context

From the cold reads of `LAYER.md` and `adopt-project` (EPIC-011).
- **L2/A3** `LAYER.md:43` says *"`/tasks init` and `/specs init` are the two rows that work this way today"*, while the
  `docs/features/` row is a delegation (TASK-024) and the test-harness row now delegates with a working runner too
  (TASK-382, which edited the sentence just below and missed this one).
- **L1** the test-harness row says *"any rung present is a working runner"* and, in the same cell, that test files with
  no config, no manifest runner and no step that runs them make the row `unknown`; test files anywhere are themselves a
  rung (`LAYER.md` around 534).

## Acceptance criteria

- [x] The delegation section names every row that delegates regardless of presence, or points at the rows instead of
      counting them
- [x] One answer for a repo whose only evidence is test files
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- The section's "not a delegation" kinds miss rows that name a verb only for an offer, and `adopt-project` calls the Owner column "the list" — TASK-398

## Human test plan

- [ ] Cold drill: `/adopt-project` survey on a fixture with test files only. Expected: one state for the harness
      row, and the delegation list is not raised as contradictory
  - **Passed 2026-11-15:** run as a read-only decision drill; the survey itself was not run. On a repo holding
    `app/calc.py` and `tests/test_calc.py` with no config, manifest runner or CI, the runner on the new text gave
    one state, `unknown`, and quoted *"except test files alone"*. The same brief over `HEAD`'s text gave two readings
    (a working runner, delegated and `present`; or `unknown`) and listed four contradictions in the delegation
    section. The first new-text run still raised two of them: *"No row does that today"* and the stale `/feature
    status` prohibition example. Both were fixed here. On the fixed text, a re-run found the four delegating rows and
    no contradiction, and raised one gap, filed as TASK-398.
  - **Runner:** `claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief`, cwd
    `%TEMP%\d390new` (and `%TEMP%\d390old`): a fresh git repo with one source file, one test file and a README, and
    `adopt-project/SKILL.md` plus `LAYER.md` (new or `HEAD`'s) copied into `ref/`. The brief asked for the harness
    row's state and which rows delegate, without saying what was expected. **Coldness check:** each runner, asked to
    list its skills and slash commands, answered *none*.

## Outcome

`LAYER.md`'s delegation section said only two rows delegate to a verb regardless of presence, while four do
(`/tasks init`, `/specs init`, `/feature status` for the index, `populate-tests` for the harness). It now points at
the cells instead of counting. The test-harness row called any rung of its evidence ladder a working runner while
the same cell made test files alone `unknown`. Since test files anywhere are a rung, one repo got both answers. The
row now says *any rung except test files alone*, and why: test files show tests exist, not that anything runs
them. The first cold drill on the new text surfaced two more stale claims in the same section. *"No row does that
today"* was false, because the harness row's `unknown` and nothing-to-test cases stop the verb. The prohibition
example quoted a `/feature status` sentence its row no longer has. Both are fixed, because they are the same defect:
the section restating its rows and falling behind them.

**Step 6 split.** The change is prose, so no test fails when it is reverted. Proof is a contrast drill: old text,
two harness states and four contradictions; fixed text, one state and none. Both criteria depend on the fix.
Contract pin, not evidence: the lint.

**Judgement calls.**
- *Point at the cells instead of updating the count to four.* A corrected count goes stale the next time a row
  delegates, which is how it went wrong twice. This is the rulebook's *defer to a shared inventory* rule applied
  inside the inventory itself.
- *Rewrote the prohibition example generically* rather than finding a new row to quote, for the same reason.

**Flagged, not fixed:** TASK-398, from one runner each. The non-delegation kinds read as exhaustive but miss rows
that name a verb only for an offer, and `adopt-project` calls the Owner column "the list".

## Implementation plan

1. L2/A3 — `LAYER.md` § delegation: drop the count (*"the two rows that work this way today"*) and point at the
   rows: which rows delegate is read off each cell, never off a list here, since the list already grew twice
   (`docs/features/`, TASK-024; the test harness, TASK-382) without the sentence noticing.
2. L1 — the test-harness row: a working runner is any rung **except** test files alone (the gate step, a manifest
   runner, a runner config). Test files alone show tests exist, not that anything runs them, so they are the
   `unknown` case the same cell already describes.
3. Spec: `project-baseline` requirement at :596 says *"working means any rung"*.
4. Lint.

## Progress log

- step 2 — picked; ranked above TASK-391 because L1 makes the test-harness row both present and unknown on one repo, a contradiction a survey acts on, while TASK-391 is three small defects of lower reach (key 1, then priority P1 over P2)
- step 3 — verified: held — LAYER.md:43 counts two delegating rows while the `docs/features/` and test-harness rows delegate too; row 36 calls any rung a working runner, and test files anywhere are a rung, yet the same cell makes test files alone `unknown`
- step 3b — planned inline, not through the Plan subagent: 3 criteria
- step 4 — layer: local
- step 5 — fix in skills/new-project/LAYER.md (delegation section, test-harness row); prose, no test file; lint green
- step 6 — contrast drill: old text two harness states + four contradictions, fixed text one state + none; fix-dependent = both questions; contract pins = skills-lint
- step 7 — respecced project-baseline: fill requirement (terminating condition, working runner), +1 scenario
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

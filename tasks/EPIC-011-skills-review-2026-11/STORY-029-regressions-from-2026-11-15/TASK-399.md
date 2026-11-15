---
id: TASK-399
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P1
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-022]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# Lint check 10 reports "every spec file is well formed" when its own awk pipeline fails

> Spawned from TASK-391 on 2026-11-15.

## Context

Found while fixing TASK-391. An edit to `strip_noise` in `.github/workflows/skills-lint.sh` put an apostrophe inside its
single-quoted awk program, so awk refused to parse it. Check 10 then printed `awk: … source files / command-line
arguments must contain complete functions or rules` and, on the next line, **`every spec file is well formed`**.
Check 10 reads its findings with `while … done < <(strip_noise "$f" | tr -d '\r' | awk '…')`: a process substitution
whose failure nothing observes, so an empty stream reads as *no findings*. The run as a whole still failed on the
fixture, but only because other checks share `strip_noise`. A failure confined to check 10's own awk program would
pass the gate with a green line. This is the gate passing vacuously, the failure mode the lint's tests exist to
prevent.

The same `< <(…)` shape may exist in other checks. Search them as part of this task, per the rule that a rule fixed in
one place is searched for in its siblings.

## Acceptance criteria

- [x] Check 10 fails, naming itself, when the pipeline that produces its findings exits non-zero
- [x] Every other check that reads findings through a process substitution is checked for the same hole, and fixed or
      stated safe
- [x] A lint case breaks check 10's pipeline and expects a failure, and fails without the fix
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

N/A — fully covered by the lint's own test cases: the failure is a pipeline exit status, which a case asserts directly

## Outcome

The finding understated the hole. With check 10's own awk program broken, **or** with the shared `strip_noise` broken,
the whole lint exited **0** with `skills-lint: OK`: the repo's only gate green while reading nothing. Check 10 read
its findings through a process substitution whose exit status nothing observed. Checks 2 and 3 read every file
through `strip_noise` with a command substitution and a pipe, and would pass the same way.
- Check 10 now captures its pipeline's output and status. A non-zero exit fails the run with `check 10 could not read
  <file> — its pipeline exited <n>`, plus the first line of the error when there is one, and that file is skipped.
- `strip_noise` gets a self-test before any check: a fixed input with a fence and inline code must come out as the
  known text, or the run fails with `strip_noise is broken`. One probe covers all three of its callers.

**The other process substitutions** (checks 8, 9 and 10's own file list; check 8's `git ls-files`) are stated safe:
they list files with `find` or `git`. A failure there is environmental, not a code edit, and `find` exits non-zero on
a partial error while still listing files, so guarding them would produce false failures on a working tree.

**Step 6 split.** Suite 113/113. Fix-dependent, 2: `[10] check 10's own awk failing fails the check` and `[all]
strip_noise failing fails the run`. Against the old lint, both fixtures exit 0 with `OK`, so both cases fail. The
other 111 are contract pins, including TASK-391's line-number case, re-run unchanged (`core.md:17`).

**Judgement calls.**
- *A self-test of `strip_noise`, rather than checking its exit status at each of three call sites.* Its callers use
  three different shapes (a variable, a pipe into `grep`, a pipeline into awk). One probe at the top covers them all,
  including a break that leaves awk running but producing wrong text.
- *The mutation edits the fixture's copy of the lint.* It is the only way to break a check's program in a test
  without breaking the real gate.
- *`skill-authoring-rules` not restamped*, as in TASK-391: the area's TASK-384 drift belongs to TASK-392.
- *AGENTS.md § Comments table* re-measured (twentieth time); TASK-399's three new comments are named as not yet walked
  by a pair.

## Implementation plan

_Populated by `/tasks plan TASK-399` — leave empty until then._

## Progress log

- step 2 — picked; ranked above TASK-397 because it is the repo's only gate passing silently on a broken check (key 1 severity and key 3 silence), while TASK-397 needs a story `Waits on` line no tree has yet
- step 3 — verified: held, and worse — with check 10's awk or strip_noise broken, the whole lint exited 0 `OK` on a fixture
- step 3b — planned inline: 4 criteria, two files
- step 4 — layer: local
- step 5 — fix in .github/workflows/skills-lint.sh (strip_noise self-test, check 10 capture); cases in skills-lint-test.sh; suite 113/113 green
- step 6 — old lint on both new fixtures: exit 0 OK, so both cases fail without the fix; fix-dependent = the two new cases; contract pins = the other 111
- step 7 — skill-authoring-rules check-10 requirement + 1 scenario, not restamped (TASK-392 owns the area's TASK-384 drift)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

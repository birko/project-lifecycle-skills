---
id: TASK-399
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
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

- [ ] Check 10 fails, naming itself, when the pipeline that produces its findings exits non-zero
- [ ] Every other check that reads findings through a process substitution is checked for the same hole, and fixed or
      stated safe
- [ ] A lint case breaks check 10's pipeline and expects a failure, and fails without the fix
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

N/A — fully covered by the lint's own test cases: the failure is a pipeline exit status, which a case asserts directly

## Implementation plan

_Populated by `/tasks plan TASK-399` — leave empty until then._

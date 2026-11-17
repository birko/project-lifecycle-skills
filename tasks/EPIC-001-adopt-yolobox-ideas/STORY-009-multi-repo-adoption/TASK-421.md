---
id: TASK-421
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-024]
pr: null
github-issue: null
jira-key: null
---

# adopt-project's step 1 says "file them per step 3b" with no carve-out for a scoped run

## Context

**Found while doing TASK-059** (2026-11-17), by two independent survey-only runners (separate `claude -p` sessions,
different repos, one on a different model). Reports: TASK-059 § Outcome, rows Symbio.Affiliate and BardStudio.

`skills/adopt-project/SKILL.md` step 1 (around line 155) says: *"A defect the survey turns up does not belong in that
table … List defects beneath the `Detected:` block and file them per step 3b"*. It has no exception for a scoped
run, while § *Scoped runs* says a scoped run executes no step 3b and writes nothing.

Both runners copied the step-1 sentence into a heading that claims filing:
- Symbio.Affiliate: *"**Defects found** (filed under step 3b; see below)"*
- BardStudio: *"**Defects found during the survey (listed here, filed in step 3b):**"*

…and both then said correctly, further down, *"no task id: step 3b not run (scoped run)"*. So each report contradicts
itself, and a reader who stops at the heading believes a defect was filed when it was not. Under the
"report what happened" rule, the heading is the defect, and the step-1 sentence is its source.

## Acceptance criteria

- [ ] `skills/adopt-project/SKILL.md` step 1's defect sentence says what a scoped run does instead (list each defect, no task id, filing left to a full run), or defers to § *Scoped runs*, which states it
- [ ] § *Scoped runs*' list of "four things a full run does not owe" covers the defect section if that is where the rule fits better, and the two places do not both carry the rule (AGENTS.md § Code structure: one owner)
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The consumer defects those runners found (Symbio.Affiliate's Dockerfile path, BardStudio's duplicate `MusicTrackRepository`) — they belong in those repos' trackers, filed by a full run there.

## Human test plan

- [ ] Re-run `/adopt-project` survey-only from a fresh `claude -p` session in `C:\Source\Birko\Consumers\Symbio.Modules\Symbio.Affiliate` (it has one known consumer defect). Expected: the defect section's heading and lines say the defect was listed, not filed, and nowhere claims filing

## Implementation plan

_Populated by `/tasks plan TASK-421` — leave empty until then._

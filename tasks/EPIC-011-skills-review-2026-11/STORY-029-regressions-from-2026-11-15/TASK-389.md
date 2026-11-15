---
id: TASK-389
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P1
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-C1, DRILL-1115-A2]
pr: null
github-issue: null
jira-key: null
---

# The prototype-line rule can pick the template's hint, and the features index is reported both *created* and *regenerated*

## Context

Two rules written on 2026-11-15 that a reader cannot apply as written (EPIC-011).
- **C1** (independent review) `feature/verbs/status.md` step 4 (TASK-381) takes the `## Prototype` state from the first
  paragraph that opens with a state word, bold or plain. The template's own hint (`feature/templates/idea.md:40-43`) is
  a list whose items open with **Built**, **Skipped** and **Pending/N/A**, and it stays above the real line, so a
  feature still at Pending renders the hint.
- **A2** (cold read of `adopt-project`) `adopt-project` step 1 (TASK-379) says a new `docs/features/` reads the folder
  *created* and its index *regenerated*, but `feature/verbs/status.md` step 7 itself reports
  `created docs/features/README.md — it was absent`, and step 3 says to report the outcome the owner reported.

## Acceptance criteria

- [ ] The prototype rule excludes the hint (list items, or the italic placeholder block), stated so a reader cannot
      pick it
- [ ] `adopt-project` and `/feature status` agree on how a newly rendered index is reported
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: `/feature status` on a fixture whose `## Prototype` holds only the template hint. Expected: `none
      yet`. Then `/adopt-project` on a repo with no `docs/features/`: the report and the verb's own line agree

## Implementation plan

_Populated by `/tasks plan TASK-389` — leave empty until then._

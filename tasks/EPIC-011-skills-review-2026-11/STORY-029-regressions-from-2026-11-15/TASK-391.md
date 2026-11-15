---
id: TASK-391
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-P2, CR-1115-W1, CR-1115-W2]
pr: null
github-issue: null
jira-key: null
---

# Three small defects: a section pointer in `domain`, check 10's line numbers after a fence, and the watcher's grep under pipefail

## Context

From the independent review (EPIC-011).
- **P2** `domain/SKILL.md:114` points at *"§ The bar"*; the heading is *"The bar is a conjunction — all three, or no
  record"*.
- **W1** `skills-lint.sh` check 10 reads through `strip_noise`, which drops fenced lines without printing a blank line,
  so awk's `NR` names the wrong line for any error after a fence. No spec has a fence today.
- **W2** `.github/workflows/openspec-watch.yml`: under `set -euo pipefail`, if every labelled tag has left
  `releases.tsv` (a release deleted or re-marked prerelease), the `grep -F -x -f` finding the last seen tag exits 1 and
  ends the job; and `sort -k2,2` on the date alone orders two same-day releases arbitrarily, so the cut after the last
  seen one can skip one.

## Acceptance criteria

- [ ] The `domain` pointer names the heading
- [ ] Check 10 reports the file's own line numbers, with a lint case that fails without the fix
- [ ] The watcher survives a seen tag missing from the releases, and orders same-day releases deterministically
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

N/A — the line numbers are pinned by a lint case; the watcher's two paths are dry-run locally as TASK-291's were

## Implementation plan

_Populated by `/tasks plan TASK-391` — leave empty until then._

---
id: TASK-392
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-V1]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# `change-review` and `skill-authoring-rules` are stale: TASK-385 and TASK-384 changed their sources unrestamped

## Context

From the cold `/specs verify` (EPIC-011): `change-review` (its source `skills/tasks/verbs/close.md` changed in
`2e5e9cc`, TASK-385) and `skill-authoring-rules` (`skills-lint.sh` and `skills-lint-test.sh` changed after `9fb8237`,
TASK-384). Neither change was checked against the spec text.

## Acceptance criteria

- [x] Each spec states what its changed source now does (TASK-385's single-branch scope in `change-review` if the gate
      text reaches it; TASK-384's inline-fence rule in `skill-authoring-rules`), or the change is recorded as touching no
      requirement
- [x] `/specs verify` reports both fresh
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

N/A — verified by `/specs verify` reporting both areas fresh

## Outcome

Both areas were reviewed commit by commit against their specs and restamped at `742ac76`. `verify`'s staleness check
(the later of the stamp and the spec's own last commit, against `git diff --name-only <anchor>..HEAD` over the
`:(glob)` sources) now reports 0 committed source changes for each.
- **`skill-authoring-rules`**: TASK-384's rule was missing. A line opening with a backtick run that has another
  backtick later on the line is inline code, not a fence. It is now part of the wikilink requirement, with a scenario.
  TASK-290's check 10 was already stated. TASK-391's and TASK-399's changes were stated when those tasks closed, and
  are reviewed here.
- **`change-review`**: TASK-385's and TASK-387's changes to `close.md` define *upstream* and where a gate's record is
  committed. This area specs only the review axes (rules, intent, correctness, security, comments, PR-level review),
  so the changes touch none of its requirements. Recorded here, and the area is restamped.

**Step 6 split.** None: this is a respec, with no code change to revert.

**Judgement calls.**
- *A finding about the earlier deferrals.* TASK-391 and TASK-399 edited this spec without restamping it, to keep
  TASK-384's drift visible to this task. That did not work: `verify` anchors on the later of `generated-at` and the
  spec's own last commit, so their commits had already made the area read fresh. The stamp was not what kept the
  drift findable; this task's own record was. A spec edited by hand for one change while other drift is pending looks
  fresh to `verify` either way. That follows from the anchoring rule `verify.md` documents (*The stamp predates its
  own spec*), so it is not filed as a defect. Reviewing the commit list since `generated-at` is the honest check.
- *`change-review` restamped with no text change.* The stricter option, inventing a requirement so the diff shows
  something, would be the churn the stable-wording rule forbids.

## Implementation plan

_Populated by `/tasks plan TASK-392` — leave empty until then._

## Progress log

- step 2 — picked; ranked above TASK-397 because two spec areas state behaviour their sources no longer have, read by every spec reader and by /roadmap DV7, while TASK-397 needs a `Waits on` line no tree has yet (key 2, reachability); its area now also carries the TASK-391 and TASK-399 changes deferred to it
- step 3 — verified: held — change-review stamped 1da066a with close.md changed by 2e5e9cc and c87cf94; skill-authoring-rules stamped da03b90 with the lint changed by 30f464e, 2f099a9, c8b5fdc and 742ac76, TASK-384's rule not stated
- step 3b — not planned: two spec files, a respec with no unknowns
- step 4 — layer: local
- step 5 — respec only: skill-authoring-rules wikilink requirement + 1 scenario; both specs restamped; lint green
- step 6 — none: no code changed
- step 7 — this task is the respec: change-review (no requirement changed), skill-authoring-rules (wikilink requirement: inline triple-backtick)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

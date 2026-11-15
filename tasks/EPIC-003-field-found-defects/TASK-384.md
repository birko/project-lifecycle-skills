---
id: TASK-384
parent: EPIC-003
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-020]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# A line opening with inline triple-backtick code fails the lint as an unbalanced fence

## Context

Found 2026-11-15 while reading OpenSpec v1.16.0's notes for FEATURE-004: OpenSpec fixed a parser that took a line
starting with inline triple-backtick code (```` ```npm test``` ````) for an opening code fence. Ours has the same
reading. `skills-lint.sh`'s `strip_noise` opens a fence on any line starting with three or more backticks or tildes,
so a fixture skill whose body line is ```` ```npm test``` runs the suite. ```` fails the run with *has an unbalanced
code fence — the rest of the file cannot be checked*. Verified 2026-11-15 on a throwaway fixture.

Ours fails loudly rather than hiding the rest of the file, as OpenSpec's did, so nothing passes that should fail. It
is a false alarm: a correct skill is refused, and the message sends the author looking for a fence that is not there.

## Acceptance criteria

- [x] A line whose backtick run is closed by a matching run later on the same line is read as inline code, not a fence
- [x] A real unbalanced fence still fails the run (the existing `[2] unbalanced code fence` case stays green)
- [x] A new `skills-lint-test.sh` case, labelled with its check, fails without the change
- [x] `bash .github/workflows/skills-lint.sh` and `skills-lint-test.sh` pass — lint OK (20 skills), suite 110/110

## Out of scope

- Fence handling in the spec-file check FEATURE-004's TASK-290 adds; it should reuse whatever this settles

## Human test plan

- N/A — fully covered by the lint test case: the behaviour is a parser's verdict on a fixture, which a machine
  checks exactly and a person adds nothing to

## Implementation plan

Not planned (step 3b): one condition in `strip_noise`.

## Outcome

**What was fixed:** `skills-lint.sh`'s `strip_noise` no longer opens a code fence on a line that starts with three
backticks and holds another backtick later on the same line. CommonMark forbids a backtick in a backtick fence's info
string, so such a line is inline code. Tilde fences are unchanged. Every check that reads through `strip_noise`
(2, 3, 4 and the new 10) gets the fix at once.

**Step 6, as a split:** two new cases, `[2,3] inline triple-backtick code is not a fence` and `[2] a link after inline
triple-backtick code is checked` (the second requires the link check's own message, so it cannot pass on the old
"unbalanced fence" failure). Reverting the fix turns both red; 2/2 fix-dependent. The existing fence cases
(`wikilink inside a fence`, `nested fences`, `tilde fence`, `unbalanced code fence`) stay green: contract pins.

**A mistake on the way:** the first version's comment held an apostrophe, which closed the single-quoted awk program;
`bash -n` failed and the suite went 39/110. Caught by the suite before commit, and reworded.

**Close gate (inline; the lint and its tests):** standards and intent met; correctness by the cases and the revert
run; layer parity, security not applicable; comments: one mechanism line citing CommonMark; suite 110/110.

## Progress log

- step 2 — picked; ranked above none — the last task in the pool
- step 3 — verified: held — re-run 2026-11-15 on a throwaway fixture: a body line ```` ```npm test``` runs the suite. ```` fails with *has an unbalanced code fence*
- step 3b — not planned: one function, four criteria, no unknowns
- step 4 — layer: local
- step 5 — fix in .github/workflows/skills-lint.sh strip_noise; two cases in skills-lint-test.sh
- step 6 — fix reverted: 2/2 new cases fail; existing fence cases are pins
- step 7 — no spec affected (the lint's spec describes fences generally)
- step 8 — closed inline; outcome in status:, commit in git log

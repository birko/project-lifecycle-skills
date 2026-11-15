---
id: TASK-385
parent: EPIC-003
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
findings: [FIELD-021]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# The record-branch and nothing-on-the-default-branch rules ignore `integration: single-branch`

## Context

Found 2026-11-15 while recording FEATURE-004's changed decisions. `/feature decide` step 6, `/feature review` step
5b and `/tasks close` § *Closing a STORY / EPIC* step 5 put a record on a `record/<ID>` branch whenever the default
branch has an upstream, for a person to land through a PR; `close` step 10 writes no generated file on the default
branch whenever there is an upstream. None of them reads `integration:`.

This repo declares `integration: single-branch` and has an upstream, so by the text every decide, review and
container close here should go to a record branch and the dashboard should never be committed on `main`. In
practice every one has been committed on `main` and pushed (`b94dd8c` FEATURE-004's own decide, `fd0f3ca` a
container close, today's dashboard refreshes). Either the rules are right and this repo has been breaking them, or
they were written for `pr-per-task` and `workspace: worktree` (FEATURE-001 D23, D25–D29, D31) and their scope was
never stated. AGENTS.md § Conventions states the upstream rule "under `workspace: worktree`" in one entry and
without that scope in the next.

On 2026-11-15 the FEATURE-004 decide record was committed on `main`, following this repo's precedent, and this task
was filed rather than a record branch opened.

## Acceptance criteria

- [x] Each of the four sites states the configuration its record-branch or nothing-on-default rule applies to, read — `close` step 10 defines "with an upstream" once (a remote and `integration: pr-per-task`); the container close, `decide`, `review` and `prototype` point at it, and each no-upstream bullet names single-branch
      from the declarations (`integration:`, `workspace:`), never inferred
- [x] Under `integration: single-branch` the outcome is stated: commit on the default branch, or a record branch, with — the default branch, with the reason (no task branch and no PR to land through); user's decision, option a
      the reason
- [x] The two AGENTS.md entries agree on the scope — both name pr-per-task and point at `close` step 10
- [x] `bash .github/workflows/skills-lint.sh` passes — OK (20 skills)

## Out of scope

- Re-landing any record already committed on `main`

## Human test plan

- [x] Cold-drill `/feature decide` on a single-branch fixture with an upstream (a bare local remote). Expected: it
      commits where the fixed text says, and does not report the scope as undecided
  - **Passed 2026-11-15, after one fix**, cold runner: `claude -p --disable-slash-commands --permission-mode
    acceptEdits` in `%LOCALAPPDATA%/Temp/d385`, the cwd holding only `brief.txt`, copies of `skills/feature`, `tasks`
    and `roadmap`, and an invented `single-branch` repo whose `main` tracks a bare local remote; its report says no
    skills were loaded. It committed `chore: decide FEATURE-001` on `main` and opened no `record/` branch. It did list
    "upstream or not" as undecided, because `decide.md`'s no-upstream bullet was defined by `@{upstream}` failing
    alone and it had to follow the pointer to `close` step 10; each of the three no-upstream bullets now names
    single-branch directly. Single-runner readings recorded only: whether single-branch also pushes; DV5 right after
    a decide.

## Implementation plan

Not planned (step 3b): one definition and its pointers.

## Outcome

**What was fixed, as the user decided (option a):** "with an upstream" now means a remote **and**
`integration: pr-per-task`, defined once in `close` step 10, with an absent `integration:` read as `pr-per-task` so an
undeclared project keeps today's behaviour. Under `single-branch` the upstream rules read as no upstream: the
dashboard, rollups, container-close records and feature-gate records are committed on the default branch with the
work, which is what this repo had always done.

**Step 6:** d385, described in the test plan; the gap it found (the no-upstream bullets) fixed in the same change.

**Judgement calls:**
- Absent `integration:` reads as `pr-per-task`, the stricter side: a project that never declared one should not
  start committing records on its default branch because of this change.
- One definition, pointed at: the container close, `decide`, `review` and `prototype` name `close` step 10 rather
  than restating the rule.

**Close gate (inline; four skill files, AGENTS.md, two specs):** standards and intent met; correctness by d385; layer
parity, security, comments not applicable; local lint passes; work-tracking gained the scoping requirement and a
scenario, feature-lifecycle the clause.

## Progress log

- step 2 — picked; ranked above TASK-384 because keys 1–2 tie and key 3 separates: TASK-384's false alarm fails loudly, while this one lets a record land somewhere the text forbids, silently
- step 3 — verified: held — close.md steps 10, 10b, 11 and § Closing a STORY / EPIC step 5, decide.md step 6, review.md step 5b and prototype.md all gate on an upstream alone, never reading integration:; the upstream rule was introduced for worktree closes (close.md step 4b)
- step 3b — not planned: four files, one rule, the only unknown is the decision below
- step 4 — layer: local; decision asked of the user before editing
- step 4 — decision answered by the user 2026-11-15: option a
- step 5 — close step 10's definition; pointers in the container close, decide, review, prototype; AGENTS.md's two entries
- step 6 — d385; the no-upstream bullets fixed after it
- step 7 — respecced work-tracking, feature-lifecycle
- step 8 — closed inline; outcome in status:, commit in git log

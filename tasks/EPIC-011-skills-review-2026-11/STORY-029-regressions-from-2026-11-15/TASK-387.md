---
id: TASK-387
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
findings: [CR-1115-S1, CR-1115-S2, CR-1115-S3, CR-1115-C2]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# TASK-385's meaning of "with an upstream" never reached `pick` step 8, the tasks router, or the unlanded-record checks

## Context

From the independent review (EPIC-011). TASK-385 defined "with an upstream" in `close` step 10 as a remote **and**
`integration: pr-per-task`, and said it holds wherever another verb points at that step. Siblings still use the old
rule:
- **S1** `skills/tasks/verbs/pick.md` step 8 says *"The rule is close.md step 10's"*, yet its table row defines an
  upstream as `@{upstream}` succeeding, so on a single-branch repo with a remote two rows match.
- **S2** `skills/tasks/SKILL.md` (around line 431) states unconditionally that with an upstream nothing is committed on
  the local default branch.
- **S3** the unlanded-record check (`tasks/SKILL.md` around 615, `new.md:226`, `move.md:55`, `close.md:242`) still runs on
  `@{upstream}` alone, making useless `git ls-remote` calls under single-branch.
- **C2** `AGENTS.md`'s bullet title still reads *"Whether there is an upstream is derived, not declared"* above the
  sentence TASK-385 added saying the rules also read the declared `integration:`.

## Acceptance criteria

- [x] Every site that gates on an upstream either points at `close` step 10's definition or states it, and none
      defines it as `@{upstream}` alone
- [x] The AGENTS.md bullet's title agrees with its body
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Cold drill: `/tasks pick` then `/tasks close` on a single-branch fixture with a bare local remote. Expected:
      the dashboard is regenerated and committed on `main`, and no `record/` check or branch appears
  - **Passed 2026-11-15:** run as a read-only decision drill. The runner applied the text to the fixture's real git
    state and wrote nothing, so `pick` and `close` did not run end to end. On a `single-branch` fixture whose `main`
    tracks a bare local remote (`main@{upstream}` = `origin/main`), the runner chose `pick` step 8's first row
    (*regenerate the dashboard*). For a task reopened under a closed story, it said no `git ls-remote` for a
    `record/` branch runs. The same brief over `HEAD`'s text chose row 4 (*dashboard not refreshed; run /tasks triage
    through a PR*) and said the `record/` check runs. `close`'s own commit on `main` is step 10's, unchanged here and
    drilled under TASK-385.
  - **Runner:** `claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob"` plus read-only `git
    rev-parse/branch/config/remote/status/log` `< brief`, cwd `%TEMP%\d387new` (and `%TEMP%\d387old`): a fresh repo,
    `integration: single-branch`, one loose `todo` task, `main` pushed to a bare remote with upstream set, and
    `skills/tasks` copied into `ref/`. The brief named the two rules to apply and not the expected answer.
    **Coldness check:** each runner, asked to list its skills and slash commands, answered *none*.

## Outcome

TASK-385 defined *upstream* as a remote **and** `integration: pr-per-task`, but four sites still defined it by the
remote alone. On a `single-branch` repo with a remote, `pick` step 8 therefore matched its *with an upstream* row, and
the dashboard was never refreshed. The unlanded-record check ran `git ls-remote` for `record/` branches that cannot
exist there. The tasks router now states the term once for the whole skill, pointing at `close` step 10. `pick`
step 2's fetch line, step 6b's probe and step 8's table row, `close` 4b's probe and the rollup's unlanded-record
check each name the declaration or point at that definition. AGENTS.md's bullet title now says what its body says:
one derived fact and one declared one.

**Siblings:** `new`, `move` and `close` step 5 point at the router's unlanded-record section, so they inherit the fix
without an edit. Left as written, on purpose: `fix-next`'s *push a kept branch when the default branch has an
upstream* and the router's taken-signal note. Both are facts about the remote itself (a push, a remote branch list),
not the upstream gate, and a kept or taken task branch never exists under `single-branch`.

**Step 6 split.** The change is prose, so no test fails when it is reverted. Proof is a contrast drill on a real
remote: the old text chose *dashboard not refreshed* and ran the `record/` check; the new text regenerates and skips
it. Both drill questions depend on the fix. Contract pin, not evidence: the lint.

**Judgement calls.**
- *State the term once in the router, rather than at every one of ~60 "with an upstream" uses.* The stricter option,
  annotating each use, was rejected: sixty copies of one definition is the restated-list defect the rulebook bans.
  Only the sites that spelled out a probe were edited, because those were the ones giving a competing definition.
- *6b and 4b were edited although `workspace: worktree` never applies under `single-branch`.* They stated a
  definition, and a definition that is right only by an unreachable path is still a second definition.

## Implementation plan

1. `tasks/SKILL.md` § workspace paragraph (S2): state the term once for the whole skill: *upstream* is `close`
   step 10's (a remote **and** `integration: pr-per-task`), so every "with an upstream" in this skill means that.
2. Sites that spell out the probe alone get the declaration or a pointer: `pick.md` step 2's fetch line, step 6b's
   *Upstream or no upstream*, step 8's table row (S1); `close.md` step 4b's probe line.
3. The unlanded-record check (S3): `SKILL.md`'s rollup bullet says the check never runs under `single-branch`, where
   the record is committed on the default branch. `new`, `move` and `close` point at that section and inherit it.
4. `AGENTS.md` bullet title (C2): says the rules read a derivation **and** a declaration.
5. Spec: `work-tracking` for the changed requirement text, if any states the old definition.
6. Lint.

## Progress log

- step 2 — picked; ranked above TASK-390 because S1 lets two pick rows match on a single-branch repo with a remote (behaviour reachable on this very repo), while TASK-390 is a stale count and a contradictory cell (key 2, reachability)
- step 3 — verified: held — pick step 8's table row, 6b and close 4b define an upstream as `@{upstream}` alone; SKILL.md's router and its unlanded-record check gate on the remote only; AGENTS.md's title says derived, not declared
- step 3b — planned inline, not through the Plan subagent: several files, 3 criteria
- step 4 — layer: local
- step 5 — fix in tasks/SKILL.md (router term, unlanded-record check), tasks/verbs/pick.md (steps 2, 6b, 8), tasks/verbs/close.md 4b, AGENTS.md; prose, no test file; lint green
- step 6 — contrast drill on a real bare remote: old text row 4 + ls-remote check, new text row 1 + no check; fix-dependent = both questions; contract pins = skills-lint
- step 7 — respecced work-tracking: Upstream requirement and the rollup's unlanded check scoped to pr-per-task; +2 scenarios under "The upstream rules apply only to a pr-per-task project"
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

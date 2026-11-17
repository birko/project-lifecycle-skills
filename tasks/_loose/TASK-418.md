---
id: TASK-418
parent: null
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [SH-1117-1, SH-1117-2, SH-1117-3, SH-1117-4]
pr: null
github-issue: null
jira-key: null
---

# `feature` skill prose: a broken sentence, a bold label, a second task collection — and a spec's misplaced scenario

## Context

Suspected bugs raised by `/specs regen --story STORY-030` (2026-11-17), whose harvest of each area specced the behaviour
as it is and reported these; the user chose to file them. A group because three are in the `feature` skill's prose and
the fourth is spec text the same regen produced.

1. **SH-1117-1** — `skills/feature/verbs/status.md` lines ~120–123: a broken sentence. The `{{TIMESTAMP}}` /
   `{{PROJECT_NAME}}` text is spliced in and the next clause starts in lower case ("the verification-debt note …") with
   no verb before it: the fill instruction for the two notes has lost its opening words.
2. **SH-1117-2** — `skills/feature/verbs/prototype.md` line ~202 writes the deleted form as `**Built, then deleted** — …`,
   in bold, against the "label, ` — `, detail, no emphasis" rule (`new.md` line ~60, `prototype.md` line ~151). Status
   still reads it (`status.md` line ~69 accepts bold), so nothing breaks — the rule and its own example disagree.
3. **SH-1117-3** — `skills/feature/verbs/pick.md` lines ~28–29 and `review.md` lines ~7, ~10 search `tasks/` directly for
   a feature's tasks, while `status.md` lines ~41–43 forbids a second collection because "two collections of one fact can
   disagree". `pick` or `review` can count a feature's tasks differently from `status` (a task taken on a branch, say).
4. **SH-1117-4** — `docs/specs/defect-draining.md`: the scenario "A drained backlog" sits under "Blocked tasks stay
   ranked but are never started" (its own requirement, "An empty pool stops the run without inventing scope", already has
   a drained scenario), and scenario task-ids are reused across requirements (TASK-905, TASK-932, TASK-980/981). Spec text,
   fixed by the next regen of that area under the stable-wording rule, or by hand-editing nothing: a regen owns the body.

## Acceptance criteria

- [ ] `status.md`'s note-fill sentence reads whole, saying what fills each note
- [ ] `prototype.md`'s deleted-form example follows the no-emphasis rule it states
- [ ] `pick` and `review` read a feature's tasks through `status`'s collection (or say why they differ), so the three
      verbs cannot count one feature's tasks differently
- [ ] The defect-draining spec's misplaced scenario and reused ids are corrected through a regen of that area, not by
      hand
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Other `feature` skill behaviour

## Human test plan

- [ ] N/A — wording and one collection pointer; the evidence is the text read against each rule it cites, and a regen
      diff of `feature-lifecycle` and `defect-draining` showing only these changes

## Implementation plan

_Populated by `/tasks plan TASK-418` — leave empty until then._

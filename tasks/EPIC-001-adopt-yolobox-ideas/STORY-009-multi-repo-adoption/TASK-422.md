---
id: TASK-422
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-025]
pr: null
github-issue: null
jira-key: null
---

# The glossary row does not settle whether a vocabulary section in the agent guide is the glossary "present, elsewhere"

## Context

**Found while doing TASK-059** (2026-11-17). Two runs of `/adopt-project` against `C:\Source\Birko\Consumers\Presenter`,
with no change to the repo between them, classified `docs/glossary.md` differently (reports: TASK-059 § Outcome, Presenter
rows, and their Outline pages):

| Run | Glossary row |
|---|---|
| read-only survey, fresh `claude -p`, 14:52 UTC | `present, elsewhere: CLAUDE.md § Domain vocabulary` |
| full run, the user's session, 15:37 UTC | `not applicable yet` — *"the vocabulary already lives in `CLAUDE.md § Domain vocabulary`"* |

The repo carries a `## Domain vocabulary` section in its guide and no `docs/glossary.md`. Both readings can be
argued from the skill text, which is the defect:
- `skills/new-project/LAYER.md` § *`present, elsewhere`* (its state table: *"found at another path, under another name,
  or inside another file"*) and its rule *"'Inside another file' means the artifact's purpose is served there, not that
  its subject is mentioned"* support the survey: a vocabulary table in the guide plausibly serves a glossary's purpose.
- `skills/adopt-project/INFER.md` § *Glossary candidates* writes unresolved candidates into the guide's
  § Conventions › Naming and says to *"retire that copy the moment `docs/glossary.md` exists"*, which treats a list in the guide as
  **not** the glossary, and supports the full run.

The states are meant to be derived from the repo, so two runs on an unchanged repo must agree. `adopt-project` §
*Scoped runs* states it directly: a scoped and a full run *"agree on every other row"*. Here they did not, and the
skill text does not reconcile `LAYER.md`'s *purpose is served* rule with `INFER.md`'s *retire that copy*, which treats a
guide list as a stand-in to be replaced rather than as the glossary itself. That narrower conflict is the defect. The distinction matters: under `present, elsewhere` the
adopter neither offers nor reports the glossary as pending, while `not applicable yet` leaves it to `/domain` as a
file still to come.

## Acceptance criteria

- [x] `skills/new-project/LAYER.md`'s `docs/glossary.md` row states whether a vocabulary section inside the agent guide (or another file) counts as the glossary `present, elsewhere`, and gives the rule's reason inline
- [x] `skills/adopt-project/INFER.md` § *Glossary candidates* agrees with that row: the guide copy of unresolved candidates is either a glossary `present, elsewhere` or explicitly not one, in the same words
- [x] Siblings searched (AGENTS.md § Working rules): any other row whose content may live inside the guide is checked for the same ambiguity, and fixed or named here as already settled (`docs/architecture.md` inside the guide is already a recorded `present, elsewhere` case in `LAYER.md`, so it is the expected settled example)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Writing or moving Presenter's vocabulary — that repo's `/domain` work.
- TASK-059's criterion 4 verdict, which was settled on WorkoutTracker's real `docs/glossary.md`.

## Human test plan

- [x] Run `/adopt-project` survey-only twice in `C:\Source\Birko\Consumers\Presenter` from two fresh `claude -p` sessions. Expected: both give the glossary row the same state, and it is the one the amended row prescribes
  - **Passed 2026-11-19:** two parallel runs, each read the glossary row as `not applicable yet` and named `CLAUDE.md` § Domain vocabulary as where the vocabulary lives (run 1: *"The vocabulary stand-in is `CLAUDE.md` § Domain vocabulary"*; run 2: *"CLAUDE.md § Domain vocabulary stands in for it"*). Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, `GIT_CONFIG_*` env for `safe.directory`; brief as TASK-421's drill, cwd `C:\Source\Birko\Consumers\Presenter`. Coldness check: **partial** — the brief named no row or state; the skill roster and this repo's skill files were reachable (`--add-dir`); output names no task id or commit of this change. Repo untouched (0 dirty paths before and after).
- [x] Run it survey-only in `C:\Source\Birko\Consumers\WorkoutTracker` (has a real `docs/glossary.md`). Expected: `present`, unchanged by this task
  - **Passed 2026-11-19:** the glossary row read `present` (*"Five settled terms. Its cell says leave it, and it counts as current."*). Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, `GIT_CONFIG_*` env for `safe.directory`; brief as TASK-421's drill, cwd `C:\Source\Birko\Consumers\WorkoutTracker`. Coldness check: **partial** — the brief named no row or state; the skill roster and this repo's skill files were reachable (`--add-dir`); output names no task id or commit of this change. Repo untouched (0 dirty paths before and after).

## Outcome

**What was fixed.** Two `/adopt-project` runs on one unchanged repo gave the glossary row different states, because
`LAYER.md`'s general rule (*an artifact inside another file is `present, elsewhere` when its purpose is served there*)
read one way and `INFER.md` (*retire the guide's candidate list once `docs/glossary.md` exists*) read the other. The
glossary row now settles it: a vocabulary section inside another file is a **stand-in, not the glossary
`present, elsewhere`**. The row stays `not applicable yet` and the report names where the vocabulary lives. A standalone
glossary at another path or name is still `present, elsewhere`. `INFER.md`'s **Absent** bullet says the same in the same
words, and § *Location is orthogonal too* names lazy rows as the exception to *purpose is served there*. `docs/adr/` takes
the same rule.

**Sibling fixed: `docs/architecture.md`.** I first marked it *already settled* (the plan's item 5). Two independent
cold readers then contradicted that: TASK-421's Symbio.Affiliate run (its point (a)1) and TASK-426's BardStudio run (its
point (a)2) both quoted the row's *"Absent is `missing` … never created and never offered"* against § *Location is orthogonal
too*'s measured case (*architecture notes in the guide → `present, elsewhere`*), and resolved it by following the section.
The row now says so itself: an account inside another file is `present, elsewhere` because the row is not lazy, and
*absent* means no account anywhere.

**Step-6 split: 0/0.** Prose only. `skills-lint.sh` is a **contract pin, not evidence**. The proof is the two-run drill in
`## Human test plan`, not run, so this parks at `verify`.

**Judgement calls.**
- *`not applicable yet`, not `present, elsewhere`.* Rejected: making the guide section the glossary. Its owner [[domain]]
  reads only `docs/glossary.md` and offers to start one when it is absent, so the other reading would silence that
  hand-off. It would also contradict `INFER.md`'s retirement rule, which treats the guide copy as temporary. Two of three
  texts already said this, so the fix narrows the third rather than inventing a policy.
- *The exception is scoped to lazy rows*, not to every row. `docs/architecture.md` keeps *purpose is served there*,
  because its row has no owner verb that reads one canonical file, and two readers resolve it that way unprompted.
- *TASK-426's drill ran during this task's edits*, so it does not count as evidence for this task, and none is claimed.

**Spec.** `project-baseline`: the lazy-row requirement now covers a stand-in section, with a scenario *Vocabulary lives in
the agent guide*. *No architecture document* now reads *no account anywhere*, and a scenario *Architecture account in
the agent guide* is added.

**Flagged, not fixed.** TASK-426's drill found no defect in BardStudio, so it tested nothing and is recorded *not counted*
on that task. The same run's other (a) points come from one reader each, so none is filed (two-reader rule).

## Implementation plan

Drafted 2026-11-19 by `/fix-next` (step 3b, no grill: nobody present).

**The reading chosen, and why it is derived rather than new:** a vocabulary section inside another file is **not** the
glossary `present, elsewhere`; the row stays `not applicable yet` and the report says where the vocabulary lives. Two of
the three texts already say so: `INFER.md` calls a guide list a copy to *retire* once `docs/glossary.md` exists, and
[[domain]] reads only `docs/glossary.md` (no file → it offers to start one). Only `LAYER.md`'s general *purpose is served*
rule reads the other way, so the fix narrows that rule for lazy rows. A standalone glossary at another path or name
(`docs/terms.md`) is still `present, elsewhere`.

1. `skills/new-project/LAYER.md` glossary row: state the rule and its reason.
2. `skills/new-project/LAYER.md` § *Location is orthogonal too*, the *inside another file* paragraph: one line saying a
   lazy row is the exception, pointing at the glossary row.
3. `skills/new-project/LAYER.md` `docs/adr/` row: the same rule (a decisions section in the guide is not the ADR folder),
   one sentence pointing at the glossary row.
4. `skills/adopt-project/INFER.md` § *Glossary candidates*, **Absent** bullet: the same words, *a stand-in, not the glossary*.
5. Siblings: `docs/architecture.md` is the settled `present, elsewhere` example and stays (superseded: see Outcome, it was fixed); `docs/BRIEF.md` is settled by
   *never reconstruct*. Record both as already settled.
6. Respec `project-baseline`; run the lint.

## Progress log

- step 2 — picked; ranked above TASK-425 because key 1: two runs on one unchanged repo disagree on a state, which the survey promises cannot happen, where TASK-425 misreads one older file's line; key 4 is weaker here (a reading had to be chosen) but the texts already settle it two to one; key 6 inert, every candidate is under STORY-009, which declares no theme
- step 3 — verified: held. `skills/new-project/LAYER.md` § *Location is orthogonal too* (*"purpose is served there"*) admits `present, elsewhere` for a guide vocabulary section; `skills/adopt-project/INFER.md` § *Glossary candidates* (*"retire that copy"*) and `skills/domain/SKILL.md` (reads only `docs/glossary.md`; none → offers to start one) treat it as not the glossary
- step 3b — planned: drafted in place, no grill (triggers: 4 criteria, more than one file)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/new-project/LAYER.md (glossary row, adr row, § Location is orthogonal too, architecture row as sibling) and skills/adopt-project/INFER.md (§ Glossary candidates, Absent); no test file: prose; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh; proof is the Human test plan drill, not run
- step 7 — respecced project-baseline; requirements changed: the lazy-row requirement (stand-in section clause; scenario Vocabulary lives in the agent guide); architecture scenario reworded and one added
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human tests passed (two Presenter runs, one WorkoutTracker run); verify → done; review verdicts from the park stand, diff unchanged since 5663666

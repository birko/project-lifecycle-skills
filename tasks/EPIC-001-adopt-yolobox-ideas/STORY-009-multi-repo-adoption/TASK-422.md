---
id: TASK-422
parent: STORY-009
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

- [ ] `skills/new-project/LAYER.md`'s `docs/glossary.md` row states whether a vocabulary section inside the agent guide (or another file) counts as the glossary `present, elsewhere`, and gives the rule's reason inline
- [ ] `skills/adopt-project/INFER.md` § *Glossary candidates* agrees with that row: the guide copy of unresolved candidates is either a glossary `present, elsewhere` or explicitly not one, in the same words
- [ ] Siblings searched (AGENTS.md § Working rules): any other row whose content may live inside the guide is checked for the same ambiguity, and fixed or named here as already settled (`docs/architecture.md` inside the guide is already a recorded `present, elsewhere` case in `LAYER.md`, so it is the expected settled example)
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Writing or moving Presenter's vocabulary — that repo's `/domain` work.
- TASK-059's criterion 4 verdict, which was settled on WorkoutTracker's real `docs/glossary.md`.

## Human test plan

- [ ] Run `/adopt-project` survey-only twice in `C:\Source\Birko\Consumers\Presenter` from two fresh `claude -p` sessions. Expected: both give the glossary row the same state, and it is the one the amended row prescribes
- [ ] Run it survey-only in `C:\Source\Birko\Consumers\WorkoutTracker` (has a real `docs/glossary.md`). Expected: `present`, unchanged by this task

## Implementation plan

_Populated by `/tasks plan TASK-422` — leave empty until then._

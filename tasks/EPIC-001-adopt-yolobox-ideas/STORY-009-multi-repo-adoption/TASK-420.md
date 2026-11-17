---
id: TASK-420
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
findings: [FIELD-023]
pr: null
github-issue: null
jira-key: null
---

# adopt-project's ancestor-repo question has no answer for a monorepo whose layer lives in a subfolder

## Context

**Found while doing TASK-059** (2026-11-17), on the read-only survey of `C:\Source\Birko\Framework\Birko.Framework`
(report: TASK-059 § Outcome, Birko.Framework row). Runner: `claude -p` started in that folder, read-only tools,
brief *"Run /adopt-project as a survey-only, read-only run on this repo…"*.

`skills/adopt-project/SKILL.md` (the git-root step, around line 316) puts this question when
`git rev-parse --show-toplevel` resolves to an ancestor of the adopted directory:

> **git already tracks this via `<ancestor>` — is that the intended repo root?** · **(a)** give the project its own
> repo (`git init <project-dir>` — becomes nested inside the ancestor) · **(b)** the ancestor is an accidental repo
> … remove its stray `.git` · **(c)** stop here; run `/adopt-project` from `<ancestor>`

It is preceded by the claim that *"adoption cannot write into a repo whose root is somewhere else"*.

Birko.Framework is the case none of the three fits. Measured (TASK-419's Context carries the full table): the
ancestor `C:\Source\Birko\Framework` is **one deliberate monorepo** (remote `Birko-Framework/Birko.Framework`,
4939 commits, no nested repos), and its guide states that `Birko.Framework/` is the monorepo's **aggregator**,
holding `tasks/`, `docs/` and the guide on purpose. So:
- (a) nests a second repo inside a working monorepo;
- (b) is destructive, and its own safety checks fail (the ancestor has history and a remote);
- (c) adopts from a root that holds none of the layer.

The runner's own conclusion: *"a full run would always stop before step 3 on this repo. The question needs a fourth
option, 'the ancestor is the intended monorepo root; adopt this subdirectory'."* Its `docs/BRIEF.md § Origin` says
it **was** adopted on 2026-10-20, so a person evidently answered outside the three options then; the skill gives the
next run no way to record that answer.

`new-project`'s equivalent case (step 6 case 3) offers *leave as-is*; the adopter's divergence from it is the
sentence quoted above, which this task should test rather than assume.

## Acceptance criteria

- [ ] `skills/adopt-project/SKILL.md`'s ancestor-repo question offers an answer for *the ancestor is the intended root; adopt this subdirectory in it*, and states what step 3 then does (writes land in the subdirectory; commits are made at the ancestor's toplevel)
- [ ] The sentence *"adoption cannot write into a repo whose root is somewhere else"* is corrected or removed, with the reason stated inline
- [ ] The question's answer-less path still ends in a reported unresolved state (`step 3 not run — …`), per `AGENTS.md` § Output / prose rules
- [ ] Whether the answer is remembered between runs is decided and stated: a declaration read next run (where it lives), or re-asked each run — never inferred from `.git` layout
- [ ] `new-project`'s ancestor case is searched for the same gap (AGENTS.md § Working rules, sibling search) and fixed or named here as different
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- STORY-009's model decision for polyrepo families (aggregate / per-member / hybrid) — the story's grill. This task covers only the monorepo-with-subfolder-layer shape, which is measured and exists.
- TASK-419's premise correction.

## Human test plan

- [ ] Re-run `/adopt-project` (survey only) in `C:\Source\Birko\Framework\Birko.Framework` from a fresh `claude -p` session. Expected: the setup block offers the new answer, and the report says what a full run would do with it rather than `step 3 not run`
- [ ] Re-run it in a repo whose git root is its own folder (`C:\Source\Birko\Consumers\Presenter`). Expected: no ancestor question at all, report otherwise unchanged

## Implementation plan

_Populated by `/tasks plan TASK-420` — leave empty until then._

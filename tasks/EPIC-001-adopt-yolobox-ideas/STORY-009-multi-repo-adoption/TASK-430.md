---
id: TASK-430
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: verify
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: [TASK-428]
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: []
pr: null
github-issue: null
jira-key: null
---

# `/adopt-project` asks once for the family root when the survey sees sibling git repos

## Context

STORY-009's decisions (2026-11-19): the family root is a declaration (`siblings.root`, as TASK-428 redefines it), and `/adopt-project` is what writes it, so a dozen configs are not hand-edited into disagreement. It is asked once, when step 1 sees other git repos beside the adopted one under a common parent. With no answer nothing is written and the repo stays standalone.

## Acceptance criteria

- [x] `skills/new-project/LAYER.md`'s `tasks/` row names `siblings.root` as a declaration its owner reads, probed in step 1 like `integration:`, with the evidence that raises it (sibling git repos under a common parent, found by the walk TASK-428 defines)
- [x] `skills/adopt-project/SKILL.md` step 2 carries the question word for word (*Is `<parent>` a family of related repos? If so, which folder is the family root?*), its answer-less path (nothing written, reported undeclared), and a dated declination marker so a *no* is not asked again
- [x] The answer is passed to `/tasks init` (a `siblings-root=` argument the verb declares) rather than written by hand, and lint check 4 passes
- [x] [[new-project]] is checked for the same case (layer parity) and changed or named as different
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Adopting the real family repos (each repo's own run).

## Human test plan

- [ ] Run `/adopt-project` survey-only in a scratch copy of one family repo placed next to another scratch repo under a scratch parent. Expected: the round lists the family-root question, unasked, in its own words; in a repo with no sibling repos the question does not appear

## Outcome

**What changed.** The family root is now a declaration the layer asks for, following `integration:`'s pattern exactly:
- **The `tasks/` row in `skills/new-project/LAYER.md`** names `siblings.root` as a third declaration, outstanding only on
  evidence of a family. The evidence: the folder holding the repo's git root also holds another git repo, directly or
  below a folder that is not a repo (step 1b's walk).
- **No evidence** → the repo is settled as *not a family member* and never asked.
- **`adopt-project` step 1** lists that evidence in the `Detected:` block.
- **Step 2** puts the *Family root* question in fixed words in the setup block (outside the round's five), and passes
  the answer as `siblings-root=`: a path, `declined` (*no*), or `unanswered` (nothing written, reported undeclared).
- **`/tasks init`** declares `siblings-root=`. A path writes a live `siblings:` block. `declined` writes
  `# siblings: declined YYYY-MM-DD — standalone`, which the template now documents and which stops the question
  coming back. A live block already in the file wins. Init never asks this itself.
- **Layer parity (criterion 4):** `new-project` intake item 7c puts the same question on the same evidence and passes
  the same argument in its `init` chain.

**Step-6 split: 0/0.** Prose only; `skills-lint.sh` is a contract pin, not evidence (lint check 4 governs `--flags`, and
`siblings-root=` is a `key=value` argument like `integration=`). Proof: the `## Human test plan` runs.

**Judgement calls.**
- *The question names `<parent>` and offers another folder.* The family root may be two levels up (the Birko consumers'
  parent is `Consumers/`, its root `C:\Source\Birko`), so the answer cannot be a yes/no about the parent alone.
- *Asked in the setup block, not the round's five,* like the other declarations: fixed-choice, with an answer-less
  outcome that records nobody chose it.

**Spec.** `project-baseline`: the named-declarations requirement covers the family root, and the round requirement's
`init` arguments list `siblings-root=`. `work-tracking`: `init`'s reconcile requirement covers the argument.

## Implementation plan

Drafted 2026-11-19 at pick (5 criteria), following `integration:`'s pattern.
1. `skills/new-project/LAYER.md` `tasks/` row: the conditional declaration and its evidence.
2. `skills/adopt-project/SKILL.md`: step 1's `Detected:` fact; step 2's declaration list, the question's words, the answers and `siblings-root=`.
3. `skills/tasks/verbs/init.md` Args and `templates/config.yml`: the argument and the declination marker.
4. `skills/new-project/SKILL.md` intake 7c and the `init` chain (layer parity).
5. Respec `project-baseline` and `work-tracking`; lint.

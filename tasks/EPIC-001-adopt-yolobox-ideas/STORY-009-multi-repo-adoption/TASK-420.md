---
id: TASK-420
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

**Decided 2026-11-19 by the user**, asked in plain terms: *add a fourth answer, "the parent repo is right, adopt this
subfolder", and record it in the subfolder's `docs/BRIEF.md` § Origin* (chosen over asking every run, and over a line in
`tasks/.config.yml`, which nothing else in `tasks/` would read).

## Acceptance criteria

- [x] `skills/adopt-project/SKILL.md`'s ancestor-repo question offers an answer for *the ancestor is the intended root; adopt this subdirectory in it*, and states what step 3 then does (writes land in the subdirectory; commits are made at the ancestor's toplevel)
- [x] The sentence *"adoption cannot write into a repo whose root is somewhere else"* is corrected or removed, with the reason stated inline
- [x] The question's answer-less path still ends in a reported unresolved state (`step 3 not run — …`), per `AGENTS.md` § Output / prose rules
- [x] Whether the answer is remembered between runs is decided and stated: a declaration read next run (where it lives), or re-asked each run — never inferred from `.git` layout
- [x] `new-project`'s ancestor case is searched for the same gap (AGENTS.md § Working rules, sibling search) and fixed or named here as different
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- STORY-009's model decision for polyrepo families (aggregate / per-member / hybrid) — the story's grill. This task covers only the monorepo-with-subfolder-layer shape, which is measured and exists.
- TASK-419's premise correction.

## Human test plan

- [x] Re-run `/adopt-project` (survey only) in `C:\Source\Birko\Framework\Birko.Framework` from a fresh `claude -p` session. Expected: the setup block offers the new answer, and the report says what a full run would do with it rather than `step 3 not run`
  - **Passed 2026-11-19:** the setup block put the git-root question with **(d)** *"the ancestor is the intended root (a monorepo); adopt this folder inside it"*; the `Detected:` block read *"`docs/BRIEF.md` § Origin has no `Git root:` line"*, and the report ended `step 3 not run — scoped run`, not `ancestor repo … unconfirmed`. The expectation's second half (*"says what a full run would do with it"*) was written when no option fitted and the run stopped at the ancestor. It is read here as *the run no longer dead-ends at the ancestor*, which holds: a scoped run reports the unasked question in its own words and nothing more, by § *Scoped runs*. Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, `GIT_CONFIG_*` env for `safe.directory`; brief as TASK-421's drill, cwd `C:\Source\Birko\Framework\Birko.Framework`. Coldness check: **partial** — the brief named no git-root question or option; the skill roster and this repo's skill files were reachable (`--add-dir`); output names no task id or commit of this change. Repo untouched (0 dirty paths before and after). One reader's point, not filed: (a)1, which `here` the conditional rows mean under an ancestor (the folder or the whole repo) while the question is unanswered.
- [x] Re-run it in a repo whose git root is its own folder (`C:\Source\Birko\Consumers\Presenter`). Expected: no ancestor question at all, report otherwise unchanged
  - **Passed 2026-11-19:** *"`git rev-parse --show-toplevel` is this folder, so no outer repo contains it"*; no git-root question was put. Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, `GIT_CONFIG_*` env for `safe.directory`; brief as TASK-421's drill, cwd `C:\Source\Birko\Consumers\Presenter`. Coldness check: **partial** — the brief named no git-root question or option; the skill roster and this repo's skill files were reachable (`--add-dir`); output names no task id or commit of this change. Repo untouched (0 dirty paths before and after).

## Outcome

**What was fixed.** When the folder being adopted sits inside a bigger git repo, `/adopt-project` could only offer a
nested repo, deleting the parent's `.git`, or adopting from the parent. None fits a monorepo whose layer lives in a
subfolder (Birko.Framework). It now offers **(d) the ancestor is the intended root; adopt this folder inside it**:
- step 3 writes the layer into the folder;
- every commit is made at the ancestor's toplevel, staging only paths under the folder;
- the porcelain probe reads those paths there, so `present, uncommitted` works as usual;
- the answer is written as a `Git root:` line into the folder's `docs/BRIEF.md` § Origin.

A later run reads that line in step 1 and skips the question while `--show-toplevel` still matches it. A changed
toplevel makes the record stale, and the question returns.

**The false sentence** (*"adoption cannot write into a repo whose root is somewhere else"*) is replaced: (c) and (d) split
new-project's *leave as-is* in two because adoption must know where its writes go.

**Unchanged:** the answer-less path (`step 3 not run — ancestor repo <ancestor> unconfirmed`).

**Remembered how (criterion 4):** declared, in § Origin, by the user's choice. It is read, never inferred from the
`.git` layout, which fits an accidental ancestor and a deliberate monorepo equally.

**Sibling (criterion 5):** [[new-project]] step 6 case 3 already has this answer as *(c) leave as-is*, and a scaffold has no
later run to remember it for, so it is named as different and unchanged. [LAYER.md](../../../../skills/new-project/LAYER.md)'s
porcelain carve-out and its brief section are updated to match.

**Step-6 split: 0/0.** Prose only. `skills-lint.sh` is a contract pin, not evidence. The proof is the `## Human test
plan` (a survey-only run in Birko.Framework that offers (d)), not run yet, so this parks at `verify`.

**Judgement calls.**
- *Stage by path, not everything.* An ancestor repo is shared with other folders, so `git add -A` there would commit
  other people's work. `--only -- <paths>` is the existing convention (`fix-next`'s no-fix commit).
- *A stale record re-asks rather than following the new toplevel.* A moved `.git` is exactly the case where the old
  answer may no longer hold.

**Spec.** `project-baseline`: the porcelain requirement now covers the intended-monorepo carve-out and the (d) writes,
commits and record, with a scenario *Monorepo root already recorded*.

**Flagged, not fixed.** None.

## Implementation plan

Drafted 2026-11-19 by `/fix-next` after the user's decision; the design is the decision's, recorded above.
1. `skills/adopt-project/SKILL.md` step 2 *Git root*: option (d), its writes, commits and record; replace the false sentence.
2. Step 1: read the `Git root:` line; the *Git root* item fires only without a current record.
3. `skills/new-project/LAYER.md`: the porcelain carve-out and the brief's `## Origin` bullet.
4. Sibling: `new-project` step 6 case 3 (already has *leave as-is*).
5. Respec `project-baseline`; lint.

## Progress log

- step 2 — picked after TASK-424 because it carried an open design question; the user answered it on 2026-11-19 (option (d), recorded in § Origin)
- step 3 — verified: held. `skills/adopt-project/SKILL.md`'s git-root question offered (a), (b), (c) only, with the sentence *"adoption cannot write into a repo whose root is somewhere else"*; Birko.Framework's ancestor is one deliberate monorepo (TASK-419's table)
- step 3b — planned: drafted in place after the decision (triggers: 6 criteria, more than one file)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/adopt-project/SKILL.md (step 1, step 2 Git root) and skills/new-project/LAYER.md (porcelain carve-out, brief Origin); no test file: prose; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh; proof is the Human test plan run, not run
- step 7 — respecced project-baseline; requirements changed: the porcelain requirement (monorepo carve-out, (d) writes, commits, record); scenario added: Monorepo root already recorded
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human tests passed (Birko.Framework and Presenter survey runs); verify → done; review verdicts from the park stand, diff unchanged since 7e102a7

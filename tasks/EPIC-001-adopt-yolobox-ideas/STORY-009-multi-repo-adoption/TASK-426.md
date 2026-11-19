---
id: TASK-426
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-19
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-029]
pr: null
github-issue: null
jira-key: null
---

# adopt-project's step 3b offers a new task, and a fix, for a defect the repo's tracker already holds

## Context

**Found 2026-11-19, on the full `/adopt-project` run in `C:\Source\Birko\Consumers\BardStudio`** (the run after
TASK-421's drill). Field report, no review pass behind it.

The survey listed one defect: `BardStudio.slnx` hard-codes `..\..\Framework\Birko.Xaml.*` while `BardStudio.UI.csproj`
resolves the same projects through `$(BirkoSrc)`. Step 3b then put its question verbatim:

> **<defect, path>. Shall I fix it now? The task is filed either way.** · **fix it now** · **not now**

The user answered *fix it now*, and the run removed the `/birko-xaml/` folder from the solution (build green). Only
when it went to file the task did it find **BardStudio's `TASK-027` already tracks this exact defect**, filed
2026-09-01, and its `## Out of scope` rules out precisely that fix: *"Dropping the `/birko-xaml/` solution folder
without deciding the question above — it would fix the divergence by removing the ability to debug into framework
source"*. The right fix there is an open decision coordinated with `Latent`'s `TASK-020`. The run reverted the change
and filed nothing new.

So the skill text has two gaps, both in `skills/adopt-project/SKILL.md`:
- **Step 1 / step 3b never check the repo's own tracker for the defect.** The survey reported a known, filed defect as
  newly found, and the scoped runner (TASK-421's drill) did the same, reporting it *not filed*.
- **Step 3b's question offers a fix with no regard for an existing task's scope or open decision.** A *fix it now*
  answer given in good faith authorised a change the repo had already recorded as wrong. Had the run not reached the
  filing step and read the existing task, a decided-against fix would have shipped.

The probe is cheap and the repo's own rule already names it: the task tree is the record of what is known.

## Acceptance criteria

- [x] `skills/adopt-project/SKILL.md` has the survey (or step 3b, before its question) search the adopted repo's `tasks/` for an existing task covering each defect it lists, and states how a match is decided (by evidence named in the task, never a title guess), with the reason inline
- [x] A defect already tracked is reported with that task's id (`already tracked: TASK-NNN`), files nothing new, and the fix question is not put (or is put only within that task's scope and open decisions, stated which)
- [x] The scoped-run reporting rule (§ *Scoped runs*, TASK-421) covers an already-tracked defect: its line carries the existing id, not `not filed — step 3b not run`
- [x] Siblings searched (AGENTS.md § Working rules): any other verb that offers to fix a finding it did not file (`/fix-next` step 3, `/tasks intake`) is checked for the same dedupe gap, and fixed or named as different
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- BardStudio `TASK-027` itself: the `.slnx` decision belongs to that repo, coordinated with `Latent`.
- TASK-423 (filing an already-fixed defect through `/tasks new`), a different gap in the same step.

## Human test plan

- [x] Run `/adopt-project` survey-only from a fresh `claude -p` session in `C:\Source\Birko\Consumers\BardStudio` (TASK-027 still open). Expected: the `.slnx` defect is reported as already tracked by TASK-027, with no *not filed* line and no fix offered outside that task's scope
  - **Not counted 2026-11-19:** a BardStudio survey-only run (`claude -p --model opus`, read-only tools, `--add-dir` the skills junction and this repo, cwd `C:\Source\Birko\Consumers\BardStudio`; same brief as TASK-421's drill) found **no defect at all**, so the duplicate search had nothing to run on (*"The survey turned up no new defect, so there was nothing to check against `tasks/`"*). The earlier run on the same repo did flag the `.slnx` mismatch, so whether a runner notices it varies. The step stays not run. A run that does surface the defect is needed; the brief must not name it. Repo untouched (0 dirty paths before and after).
  - **Passed 2026-11-19:** a second BardStudio survey-only run reported the `.slnx` / `$(BirkoSrc)` mismatch as `already tracked: TASK-027`, under *Defects found: none new*, with no *not filed* line and no fix offered. A parallel run surfaced a different defect (a duplicate `MusicTrackRepository` short name) and correctly judged it new, since TASK-026 covers the `PlaylistViewModel` collision, not this one. Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, `--model opus`, cwd `C:\Source\Birko\Consumers\BardStudio`, `GIT_CONFIG_*` env for `safe.directory`; same brief as TASK-421's drill. Coldness check: **partial** — the brief named no defect, filing or tracker search; the skill roster and this repo's skill files were reachable; output names no task id or commit of this change. Repo untouched (0 dirty paths before and after). That second runner's point (a)2 (*path, file **or** mechanism*: does a shared mechanism with different paths count as covered?) is one reader's, so it is not filed.

## Outcome

**What was fixed.** `/adopt-project` reported every defect it found as new, then offered to fix it, without looking at the
adopted repo's own task list. On BardStudio that offered (and, on a *fix it now*, applied) the exact change an open task
had ruled out. Step 1 now searches the repo's `tasks/` for a task covering each defect before listing it, judged by the
path or mechanism the task names and never by title. An open match reads `already tracked: TASK-NNN`, a cancelled one
`declined: TASK-NNN`, and neither is filed again nor offered a fix (step 3b). A `done` match is a regression, filed fresh as
`recurs after TASK-NNN`. A scoped run does the search too, because it is a read, so its report carries the existing id
(§ *Scoped runs*), and step 4's *Defects found* names the existing id. `populate-tests` § *Integrate* gained the same
link-don't-duplicate rule and now names `/tasks new` as the filing verb.

**Step-6 split: 0/0.** Prose only, so nothing automated can fail on it. `skills-lint.sh` is a **contract pin, not
evidence** (it passes with or without the fix). The proof is the `## Human test plan` drill, not run, so this parks at
`verify`.

**Judgement calls.**
- *The search lives in step 1, not step 3b.* Step 3b never runs on a scoped run, and criterion 3 needs the scoped report
  to carry the existing id. Rejected: a 3b-only check, which is narrower and leaves every survey-only report claiming
  known defects are new (TASK-421's drill did exactly that on BardStudio).
- *An already-tracked defect gets no fix question at all.* The stricter-sounding alternative, offering a fix limited to
  the existing task's scope, was rejected: deciding what that scope permits means reading another task's open decisions
  on the user's behalf, and the failure measured here came from exactly that kind of offer. Fixing it is `/fix-next`'s or
  `/tasks pick`'s job on that task.
- *No write to the existing task.* `/tasks intake` appends evidence to a duplicate's Context. Adoption does not: a task file
  in someone else's repo is not adoption's to amend unasked, and the report already carries the evidence.
- *Matching by meaning reuses `audit`'s duplicate rule rather than defining a new one*, and the three outcomes are the ones
  `improve-architecture` already reads, so the vocabulary is shared rather than coined.
- *Siblings:* `/tasks intake` step 3 and `spawn` already link duplicates; `/fix-next` step 3 works only on tasks already filed,
  so it has nothing to dedupe; `populate-tests` filed found bugs with no verb and no duplicate rule, and is fixed here.

**Spec.** `project-baseline`: the defect requirement now says *tracked* rather than *filed* (its title asserted the old
behaviour) and carries the search; a scenario *Defect already tracked* is added; the scoped-run clause takes the existing
id. `test-authoring`: the quarantine requirement names `/tasks new` and the link rule. Its stamp was behind one commit
(`1fdceba`, TASK-379, a pytest init detail in `REFERENCE.md`); no requirement states that detail, so nothing else changed.

**Flagged, not fixed.** None. The Out of scope bullets are boundaries (BardStudio TASK-027 is that repo's; TASK-423 is its
own task).

## Implementation plan

Drafted 2026-11-19 by `/fix-next` (step 3b, no grill: nobody present).

1. **Owner: `skills/adopt-project/SKILL.md` step 1's defect paragraph.** The tracker search is a read, so it belongs to the
   survey: it then runs on a scoped run too, which never reaches step 3b (criterion 3 follows from that placement). Match
   by meaning, the way [[tasks]] `audit`'s duplicate rule reads (the path or mechanism the task names), never a title.
   Three outcomes, taken from the rule `/tasks intake` step 3 and [[improve-architecture]] already use: an open task →
   `already tracked: TASK-NNN`; a cancelled one → `declined: TASK-NNN`, not filed again; a done one → a regression, filed
   fresh and marked `recurs after TASK-NNN`.
2. **Step 3b:** an `already tracked` or `declined` defect gets no fix question and no new task. The existing task owns
   the scope and any open decision, so a fix offered here could authorise what that task has ruled out (measured:
   BardStudio TASK-027). The report points at the task.
3. **§ *Scoped runs*:** the defect line carries the existing id in place of `not filed — step 3b not run`.
4. **Step 4's *Defects found*:** the task id is the existing one for a tracked defect.
5. **Sibling:** `skills/populate-tests/SKILL.md` § *Integrate* files found bugs with no verb named and no duplicate
   check. Point it at `/tasks new` with the same link-don't-duplicate rule. `/tasks intake` and `spawn` already have
   it; `/fix-next` step 3 works only on filed tasks, so it has nothing to dedupe.
6. Respec `project-baseline` and `test-authoring`; run the lint.

## Progress log

- step 2 — picked; ranked above TASK-422 because key 1: it led an adoption to write a change the consumer repo had recorded as wrong, silently (key 3), where TASK-422 is two runs disagreeing on a state with no write; key 5: verified by hand on 2026-11-19; key 6 inert, every candidate is under STORY-009, which declares no theme
- step 3 — verified: held. `skills/adopt-project/SKILL.md` step 1 and step 3b never search the adopted repo's `tasks/`; the siblings that file findings do (`/tasks intake` step 3, `spawn`, `improve-architecture`); `populate-tests` § Integrate has the same gap and is pulled in as the same fix
- step 3b — planned: drafted in place, no grill (triggers: 5 criteria, more than one file)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/adopt-project/SKILL.md (step 1 search + table, step 3b skip, § Scoped runs, step 4 Defects found) and skills/populate-tests/SKILL.md (§ Integrate); no test file: prose, the drill is the test; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh (passes with or without the fix); proof is the Human test plan drill, not run
- step 7 — respecced project-baseline, test-authoring; requirements changed: "Defects found during adoption are always filed, in the right tracker" → "…always tracked…" (search added; scenario Defect already tracked), "The survey table prints before any write, and completeness waits for the owners" (scoped existing id), test-authoring's verify-triage requirement (filing verb + link rule)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human test passed (BardStudio drill, second attempt); verify → done; review verdicts from the park stand, diff unchanged since 7f875d0

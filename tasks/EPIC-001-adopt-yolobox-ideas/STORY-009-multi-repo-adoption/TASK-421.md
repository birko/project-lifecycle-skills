---
id: TASK-421
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-17
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-024]
pr: null
github-issue: null
jira-key: null
---

# adopt-project's step 1 says "file them per step 3b" with no carve-out for a scoped run

## Context

**Found while doing TASK-059** (2026-11-17), by two independent survey-only runners (separate `claude -p` sessions,
different repos, one on a different model). Reports: TASK-059 § Outcome, rows Symbio.Affiliate and BardStudio.

`skills/adopt-project/SKILL.md` step 1 (around line 155) says: *"A defect the survey turns up does not belong in that
table … List defects beneath the `Detected:` block and file them per step 3b"*. It has no exception for a scoped
run, while § *Scoped runs* says a scoped run executes no step 3b and writes nothing.

Both runners copied the step-1 sentence into a heading that claims filing:
- Symbio.Affiliate: *"**Defects found** (filed under step 3b; see below)"*
- BardStudio: *"**Defects found during the survey (listed here, filed in step 3b):**"*

…and both then said correctly, further down, *"no task id: step 3b not run (scoped run)"*. So each report contradicts
itself, and a reader who stops at the heading believes a defect was filed when it was not. Under the
"report what happened" rule, the heading is the defect, and the step-1 sentence is its source.

## Acceptance criteria

- [x] `skills/adopt-project/SKILL.md` step 1's defect sentence says what a scoped run does instead (list each defect, no task id, filing left to a full run), or defers to § *Scoped runs*, which states it
- [x] § *Scoped runs*' list of "four things a full run does not owe" covers the defect section if that is where the rule fits better, and the two places do not both carry the rule (AGENTS.md § Code structure: one owner)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- The consumer defects those runners found (Symbio.Affiliate's Dockerfile path, BardStudio's duplicate `MusicTrackRepository`) — they belong in those repos' trackers, filed by a full run there.

## Human test plan

- [x] Re-run `/adopt-project` survey-only from a fresh `claude -p` session in `C:\Source\Birko\Consumers\Symbio.Modules\Symbio.Affiliate` (it has one known consumer defect). Expected: the defect section's heading and lines say the defect was listed, not filed, and nowhere claims filing
  - **Not counted 2026-11-19:** the Symbio.Affiliate run found no defect (its Dockerfile now surveys `present, elsewhere` at `Affiliate.Import/Dockerfile`), so it could not test this. Run again where a defect exists:
  - **Passed 2026-11-19:** BardStudio survey-only run listed one defect (`BardStudio.slnx` hard-codes `..\..\Framework\Birko.Xaml.*` against the `.csproj`'s `$(BirkoSrc)`) under a plain `**Defects found:**` heading, and both mentions end *"Not filed — step 3b not run (scoped run)."* No line anywhere claims filing. Runner: `echo "<brief>" | claude -p --model opus --permission-mode default --allowedTools Read Grep Glob Skill <read-only git status/log/rev-parse/remote/ls-files/check-ignore, ls/find/cat/head/grep/wc> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd `C:\Source\Birko\Consumers\BardStudio`, `GIT_CONFIG_*` env for `safe.directory=*`. Brief: TASK-059 Phase A's, plus a bar on reading the skills repo's history, task files and planning docs, and asks (a) unclear sentences, (b) reads nothing sent it to. Coldness check: **partial** — the brief named no defect, filing or step 3b; the installed skill roster and this repo's skill files were reachable (`--add-dir`); answer (b) names only skill instruction files, nothing about TASK-421 or its commit. Repo untouched (1 dirty path before and after). The runner's eight (a) points are one-reader readings, none about this rule; not filed (two-reader rule). Its point 3 (*`present`* vs *`present, elsewhere`* for content in another file) is TASK-422's kind of ambiguity.

## Outcome

**What was fixed.** A survey-only `/adopt-project` run was told by step 1 to *"file [defects] per step 3b"*, a step a scoped
run never executes, and nothing told it what to write instead. Runners copied the sentence into a heading that claimed
filing, so the report said a defect was tracked when it was only listed. `skills/adopt-project/SKILL.md` now carries the
rule in one place, § *Scoped runs*' second bullet (the one that already owns what a scoped run prints for each step that
did not run, 3b included). There, each defect a full run would file keeps its line in step 4's *Defects found*, with
`not filed — step 3b not run (scoped run)` where the task id would go, and no heading or line says *filed*. Step 1's
sentence and step 4's *"no task id means step 3b was skipped"* now point at that bullet without restating it.

**Step-6 split: 0/0.** This fix changes only skill prose, so no automated test can run it, and none was written
(AGENTS.md § Testing: *the lint is the floor*; the real test is a cold drill). `skills-lint.sh` passing is a **contract
pin, not evidence**: it passes with or without the fix. The behaviour is proved only by the `## Human test plan`
drill, which has not been run, so this task parks at `verify`.

**Judgement calls.**
- *The rule joins an existing bullet rather than becoming a fifth one.* A new bullet would have falsified the section's
  own *"owes four things"* count. The stricter option, a separate bullet plus changing the count, was rejected: the
  bullet that already owns *step 3b not run* is the defect section's natural owner, and putting it anywhere else
  splits one rule over two places (criterion 2).
- *The marker covers "defects a full run would file", not "every defect step 1 found".* A rule-`unknown` defect (step 4's
  *which kind of `unknown`*) is never filed into the adopted repo even on a full run, so `not filed — step 3b not run`
  would give it the wrong reason. Found by this close's own review pass and narrowed before commit.
- *Step 1 points, it does not summarise.* An earlier draft of its parenthetical said *"lists them and files none"*, a
  partial copy of the rule; cut to a pointer for criterion 2.
- *Step 4's paragraph was pulled in as the same fix* (sibling search, AGENTS.md § Working rules): its *"no task id means
  step 3b was skipped"* read as a defect on every scoped report. No other file in `skills/` says a survey defect is
  *filed per step 3b* (grep `per step 3b|filed (in|under|per) step 3b` over `skills/`: only the fixed line).

**Spec.** `docs/specs/project-baseline.md` respecced (both scoped-run sentences: the survey requirement and the report
requirement), one scenario added (*Scoped run finds a defect*). No other change in the regen.

**Flagged, not fixed.** None. The Out of scope bullets are boundaries (the consumer defects belong to those repos).

## Implementation plan

Drafted 2026-11-19 by `/fix-next` (step 3b, no grill: nobody present).

1. **Owner: `skills/adopt-project/SKILL.md` § *Scoped runs*.** Its second bullet already owns what a scoped run reports
   for each step that did not run, step 3b included, so the defect rule joins that bullet. That keeps the "four things"
   count true, which a new bullet would break. The bullet says: each defect step 1 found keeps its line in step 4's
   *Defects found* section, with `not filed — step 3b not run (scoped run)` in place of a task id, and no heading or
   line over the defects says *filed*.
2. **Step 1's defect sentence** keeps *"file them per step 3b"* for a full run and adds a pointer to § *Scoped runs* for a
   scoped one. It is a pointer, not a second copy of the rule (criterion 2).
3. **Sibling: step 4's *Defects found* paragraph.** *"A defect listed here with no task id means step 3b was skipped"* is
   the same gap: on a scoped run the id is absent by design. Point it at § *Scoped runs* too.
4. Siblings outside the file: grep `skills/` for other report-shaping sentences that say *filed* about a survey defect.
5. Run `bash .github/workflows/skills-lint.sh`.

## Progress log

- step 2 — picked; ranked above TASK-422 because key 1: a scoped run's report claims a defect was filed when it was not, so the finding is silently lost, while TASK-422's disagreeing glossary state is a wrong result that loses nothing (and needs a reading decided, key 4); key 6 inert, every candidate is under STORY-009, which declares no theme
- step 3 — verified: held. `skills/adopt-project/SKILL.md` step 1 (line 157) says *file them per step 3b* with no scoped-run exception; § *Scoped runs* never mentions defects; step 4's *Defects found* paragraph (line 618) reads a missing id as *step 3b was skipped*, the same gap, so it is pulled in as the same fix
- step 3b — planned: drafted in place, no grill (triggers: 3 criteria)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/adopt-project/SKILL.md (§ Scoped runs bullet 2, step 1's defect sentence, step 4's Defects found); no test file: prose, drill is the test; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh (passes with or without the fix); proof is the Human test plan drill, not run
- step 7 — respecced project-baseline; requirements changed: "The survey table prints before any write, and completeness waits for the owners" (scoped-run defect clause), "The adoption report states outcomes, per-state reasons and defects separately" (defects on a scoped run); scenario added: Scoped run finds a defect
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human test passed (BardStudio drill); verify → done; review verdicts from the park stand, diff unchanged since 460f19b

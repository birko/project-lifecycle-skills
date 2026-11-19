---
id: TASK-425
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
findings: [FIELD-028]
pr: null
github-issue: null
jira-key: null
---

# /feature status reads an older idea.md whose prototype line is a list item as having no prototype

## Context

**Found while doing TASK-059** (2026-11-17), named by the full `/adopt-project` run in `C:\Source\Birko\Consumers\WorkoutTracker`
(report: TASK-059 § Outcome, Phase B; one runner): *"`/feature status`: it doesn't count FEATURE-003's prototype because
the line is written as a list item, so a feature that has one shows `pending`."*

`skills/feature/verbs/status.md` step 4 is deliberate: *"A list item is never the line, and neither is a paragraph wrapped in
`_…_` italics"* — the template's hint is a list whose items open with the state words, so taking a list item would render
the hint. *"Every writer puts the line as a plain paragraph."* But WorkoutTracker's
`docs/features/FEATURE-003-*/idea.md` § Prototype reads `- **Built** — [prototype.html](prototype.html) (clickable mobile HTML
mockup)…` — written by an earlier writer, as a list item. So a correct rule misreads an older instance, and the stakeholder
rollup says *no prototype* for a feature that built one.

This is AGENTS.md § Code structure's *"An owner verb reconciles; it does not assume"*: existing is not current, and an
instance written before a rule existed has to be read or brought up to date, not misread.

## Acceptance criteria

- [x] `skills/feature/verbs/status.md` states how an older `## Prototype` section whose state is a list item **outside** the template hint is read — or which verb brings it to the plain-paragraph form — without letting the template hint's list be taken as the line
- [x] The two shapes are told apart by a stated rule (for example, the hint's exact wording or its position), not by judgement
- [x] Siblings searched (AGENTS.md § Working rules): every other reader of the prototype line (`/feature pick`, `review`, `show`, [[roadmap]]) is checked for the same reading and fixed or named as different
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Editing WorkoutTracker's FEATURE-003 — that repo's own work, after this lands.

## Human test plan

- [x] Run `/feature status FEATURE-003` read-only against a scratch copy of `C:\Source\Birko\Consumers\WorkoutTracker`. Expected: the rollup shows the prototype as built, and a feature whose section holds only the template hint still reads **Pending**
  - **Passed 2026-11-19:** in a scratch copy of WorkoutTracker (`docs/`, `tasks/`, `CLAUDE.md` copied to `%TEMP%\wt425\WorkoutTracker`, plus a staged `FEATURE-008-hint-only` whose `## Prototype` section is the template hint alone, its prototype file removed), `/feature status` linked FEATURE-003's prototype (`[html](FEATURE-003-composable-routines/prototype.html)`, rollup `[html](prototype.html)`; the runner noted the cell had read `pending` before), and FEATURE-008 read `pending` / *none yet*. Runner: `echo "<brief>" | claude -p --model opus --permission-mode acceptEdits --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat/head/grep/wc> Edit Write --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd the scratch copy; brief asked to run `/feature status` and quote each feature's index row and Prototype section, naming no expected state. Coldness check: **partial** — the brief withheld the expected outcome; the installed skill roster and this repo's skill files were reachable (`--add-dir`); its output names no task id or commit of this change.

## Outcome

**What was fixed.** `/feature status` reads a feature's prototype state from one line of `idea.md`'s `## Prototype`
section, and refused every list item so it would not mistake the template's hint for that line. An older `idea.md` whose
real line was written as a list item (`- **Built** — [prototype.html](…)`, WorkoutTracker FEATURE-003) therefore rendered
as *no prototype*. Status step 4 now reads that older form: when the section holds no plain-paragraph line, the first list
item opening with a state word **followed by ` — `** is the line. The separator tells the two apart by rule: ` — ` is
what every writer puts between label and detail, and the hint's items put ` → ` after the state word or run into prose.
The writers that rewrite the line (`prototype` step 4b, `decide`'s supersede) find it by the same rule and replace the
older item with the plain paragraph, so an older instance is brought to the current form the next time it is written.

**Step-6 split: 0/0.** Prose only. `skills-lint.sh` is a **contract pin, not evidence**. The proof is the
`## Human test plan` run on a scratch copy of WorkoutTracker, not run, so this parks at `verify`.

**Judgement calls.**
- *Read the older form rather than only rewriting it.* Rejected: a reconcile-only fix, where `status` stays strict and a
  writer migrates the line. `status` is read-only on `idea.md`, and an instance nobody re-prototypes would misread forever.
  AGENTS.md § *An owner verb reconciles* allows reading the older shape, and the writers' rewrite is the reconcile half.
- *A plain paragraph still wins over a list item*, so a file holding both reads exactly as before.
- *Known limit:* an older line using another separator (`- **Built**: …`) is still not read. Widening to any punctuation
  would need judgement, which criterion 2 forbids, and the one measured instance uses ` — `.
- *Siblings:* `pick.md` row C restated the old rule word for word and is now a pointer to status step 4, so it cannot drift.
  `show` names the artifact from the folder, not the line, so it is unaffected. [[roadmap]]'s cross-tree pass reads the
  prototype through `status`'s rule (status step 4 is the one stated owner; `roadmap/SKILL.md` names no rule of its own).

**Spec.** `feature-lifecycle`: the `/feature status` requirement states the older list-item form and the separator, and
a scenario *Older line written as a list item* is added.

**Flagged, not fixed.** None. Editing WorkoutTracker's FEATURE-003 is out of scope (that repo's own work).

## Implementation plan

Drafted 2026-11-19 by `/fix-next` (step 3b, no grill: nobody present).

**The rule that tells the two shapes apart:** the template's hint list puts ` → ` after its state words (`**Built** →`,
`**Skipped** →`) or runs straight into prose (`**Pending/N/A** for`). Every writer separates label from detail with
` — ` (`prototype` step 4b: *label, ` — `, detail*). So a list item that opens with a state word **followed by ` — `** is an
older writer's line, and the hint cannot match it.

1. `skills/feature/verbs/status.md` step 4 (the owner of "the line"): a plain paragraph still wins; when the section holds
   none, the first list item opening with a state word and ` — ` is the line. State the reason inline.
2. Writers bring it to the current form: `prototype` step 4b and `decide`'s supersede rewrite *the line*, found by status
   step 4's rule, so they replace an older list-item line in place (as a plain paragraph) rather than adding a second.
3. Sibling readers: `pick.md` row C restates the rule. Cut it to a pointer at status step 4, so it cannot drift. `review`,
   `show` and [[roadmap]] read the phase through `status` / the cross-tree pass; confirm and name them.
4. Respec `feature-lifecycle`; run the lint.

## Progress log

- step 2 — picked; ranked above TASK-424 because key 3: the stakeholder rollup silently says *no prototype* for a feature that built one, a plausible wrong answer, where TASK-424 prints a `missing` line a reader can see and check; key 4: one owner rule, no open design question; key 6 inert, every candidate is under STORY-009, which declares no theme
- step 3 — verified: held. `skills/feature/verbs/status.md` step 4 says *"A list item is never the line"*; WorkoutTracker's `docs/features/FEATURE-003-composable-routines/idea.md` § Prototype is `- **Built** — [prototype.html](prototype.html) …`; the template hint (`skills/feature/templates/idea.md`) is `- **Built** → …`, so the em dash separates them. `pick.md` row C restates the same rule
- step 3b — planned: drafted in place, no grill (triggers: 4 criteria, more than one file)
- step 4 — layer: local (the defect is this repo's skill prose)
- step 5 — fix in skills/feature/verbs/status.md (step 4), prototype.md (4b), decide.md (supersede), pick.md (row C pointer); no test file: prose; lint green
- step 6 — no automated guard possible: 0/0; fix-dependent = none; contract pins = skills-lint.sh; proof is the Human test plan run, not run
- step 7 — respecced feature-lifecycle; requirements changed: the `/feature status` rollup requirement (older list-item line); scenario added: Older line written as a list item
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log
- re-close 2026-11-19 — human test passed (scratch WorkoutTracker run); verify → done; review verdicts from the park stand, diff unchanged since 89b8020

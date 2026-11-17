---
id: TASK-425
parent: STORY-009
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P3
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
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

- [ ] `skills/feature/verbs/status.md` states how an older `## Prototype` section whose state is a list item **outside** the template hint is read — or which verb brings it to the plain-paragraph form — without letting the template hint's list be taken as the line
- [ ] The two shapes are told apart by a stated rule (for example, the hint's exact wording or its position), not by judgement
- [ ] Siblings searched (AGENTS.md § Working rules): every other reader of the prototype line (`/feature pick`, `review`, `show`, [[roadmap]]) is checked for the same reading and fixed or named as different
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Editing WorkoutTracker's FEATURE-003 — that repo's own work, after this lands.

## Human test plan

- [ ] Run `/feature status FEATURE-003` read-only against a scratch copy of `C:\Source\Birko\Consumers\WorkoutTracker`. Expected: the rollup shows the prototype as built, and a feature whose section holds only the template hint still reads **Pending**

## Implementation plan

_Populated by `/tasks plan TASK-425` — leave empty until then._

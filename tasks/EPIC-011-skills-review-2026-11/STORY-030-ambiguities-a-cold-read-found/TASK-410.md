---
id: TASK-410
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-16
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1116-C8]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `close`: fourteen older points the eighth and ninth cold reads found once TASK-409's were fixed

> Spawned from TASK-409 on 2026-11-16.

## Context

TASK-409 ran the cold read of `close` twice (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/close` with a fresh copy of `skills/`; the runner listed no skills), once on
a first draft of its point 1 and once on the revision. Neither raised any of TASK-409's seven in the form filed. The
points about text TASK-409 or TASK-408 wrote were fixed there. These fourteen are in older text (reports kept as
`report-409.md` (A) and `report-409b.md` (B) in that folder; abridged, with their item numbers). A group because every
one is in `close.md` or a file it chains, and they share the reading this STORY's other tasks fixed:

1. **(A1, type 4)** Step 6 sends an unmet criterion to `spawn.md` § *Scope escalation*, whose step 5 asks a question
   with no answer-less path, and step 2's `--unattended` table has no row for it.
2. **(A4)** A reopen never says what it writes to `status:`; a re-close that then defers at 5c runs `block`, which
   refuses a task reading `done` or `cancelled`.
3. **(A6, B3g)** Step 3's "task not found" says neither stop nor report, and suggests `triage`, which cannot make a
   missing file findable.
4. **(A7)** Step 5's **Pause** is not in step 12's list of closes it runs for, so where its uncommitted files are named
   is unstated.
5. **(A8, B3f)** The container close's step 4 points at "the *single-branch* row", but step 10's table has two, and
   under `--no-pr` the second applies.
6. **(B1a)** Step 4's already-`done` bullet needs `<default>@{upstream}` (the upstream case), while 4b item 1 lets
   step 4 derive `<default>` only when the task branch's copy reads `done`; SKILL.md's list leaves it out too.
7. **(B1b)** 5b's conventions bullet lets the closer "note in the task why any are deferred"; its blocker rule forbids
   a deferral nobody chose.
8. **(B2a)** Step 11's spec-regen offer asks `regen --story`'s question, then offers `/specs regen <areas> --story`,
   which asks it again; `regen.md` does not say what named areas plus `--story` do; the two report lines differ.
9. **(B3a)** A merge-now close with an upstream whose PR host has no usable client: "stop with the reason" names no
   line, no left-over state (`done` committed and pushed on the branch), and no steps 9–12.
10. **(B3b)** A declared `single-branch` against a checkout on an unrelated branch: which wins is unordered.
11. **(B3c)** The default-branch stop line says "no remote HEAD" when the trigger was remotes that disagree.
12. **(B3d)** A single-branch park runs steps 10–11 before its commit and is then sent to step 10 again.
13. **(B4, nearest type 4)** Step 7's clean-tree prompt has its no-answer case spelled out only for `--unattended`.
14. **(A, aside)** SKILL.md's no-trailer convention and a runtime that asks for a trailer: neither text says which wins.

## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/close/brief.txt`, `skills/` at the fix). Expected: none of
      the fourteen points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-410` — leave empty until then._

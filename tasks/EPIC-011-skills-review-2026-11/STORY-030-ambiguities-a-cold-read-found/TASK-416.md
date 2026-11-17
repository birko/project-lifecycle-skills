---
id: TASK-416
parent: STORY-030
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
findings: [DRILL-1117-T1]
pr: null
github-issue: null
jira-key: null
---

# `tasks` `init`: no argument says a question was asked and went unanswered, so a front door's unanswered mode or integration is asked again

> Spawned from TASK-396 on 2026-11-17.

## Context

Found by TASK-396's close review and one of its cold readers (`%LOCALAPPDATA%/Temp/drev/layer/report-2r-b.md`, item 3).
Both front doors now say a question their round put and got no answer to "is not put again by `init`; it takes its own
no-answer path" (`skills/new-project/SKILL.md` step 4, `skills/adopt-project/SKILL.md` step 2). But
`skills/tasks/verbs/init.md` has no argument for "asked, unanswered":

- step 2, with no `mode=` and no `.config.yml`, runs the mode-detection flow, which asks the user;
- step 3, with no `integration=`, puts its integration question ("asked, never defaulted").

So the promise cannot hold through any argument `init` accepts: an attended run is asked twice, and the front doors'
"init writes `mode: local # defaulted`" happens only after `init` asks again.

## Acceptance criteria

- [x] `init` accepts a way to say a question was put and went unanswered (for example `mode=unanswered` /
      `integration=unanswered`), and then takes its own no-answer path without asking: `mode: local  # defaulted — nobody
      was asked`, and `integration:` left absent and reported unresolved
- [x] new-project and adopt-project pass it when their round's question went unanswered, and their text no longer claims
      a behaviour `init` lacks
- [x] The cross-skill flag check (lint check 4) passes for the new argument form (it checks `--flags` only, so a
      `key=value` argument is out of its reach, as every other `init` argument is), and `bash .github/workflows/skills-lint.sh`
      passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Run `/tasks init mode=unanswered integration=unanswered` in a scratch repo with no `tasks/`. Expected: no question is
      put; `.config.yml` reads `mode: local  # defaulted — nobody was asked` and has no `integration:` line; the report
      names integration as unresolved
      **Passed 2026-11-17**, by a cold agent. Runner: `cd %LOCALAPPDATA%/Temp/drev/init416/repo && claude -p
      --disable-slash-commands --permission-mode acceptEdits --allowedTools "Read" "Grep" "Glob" "Write" "Edit"
      "Bash(git *)" "Bash(ls *)" "Bash(mkdir *)" < ../brief.txt`, a fresh `git init` repo with no `tasks/` and a copy of
      `skills/` beside it; coldness check: the runner said no skills were registered and it had no Skill tool. It put no
      question; `.config.yml` read `mode: local  # defaulted — nobody was asked` with no live `integration:` line (its
      comment block kept); the report said `integration: unresolved — left undeclared (nobody answered)`. The
      review's later fixes (a standing declaration wins; the annotation's full wording) were not re-run.

## Implementation plan

Drafted 2026-11-17 (from `/fix-next` step 3b; one owner file plus its two callers, so planned inline rather than by the
Plan subagent).

- `init`'s `mode=` and `integration=` gain the argument value `unanswered` (like `declined`, never a field value):
  `mode=unanswered` writes the mode flow's annotated default without asking; `integration=unanswered` takes the
  question's no-answer outcome without asking. A declaration already in the file (a mode, a live key, a marker) wins.
- new-project and adopt-project pass `unanswered` for a question their round put and nobody answered, replacing "pass no
  `mode=`" / "omit `integration=`", which made `init` ask again.
- Lint check 4 checks `--flags` only; `key=value` arguments stay unchecked (existence only), as for every other `init`
  argument — not widened here.

## Outcome

`/tasks init` can now be told a question was asked and went unanswered: `mode=unanswered` writes the annotated
`local` default and `integration=unanswered` leaves the field undeclared and reported, neither asking again. A mode,
live key or declination marker already in the file wins. new-project and adopt-project pass these values instead of
omitting the argument, which had made `init` ask a second time.

- **Step-6 split:** 0/0 automated — no automated test reads prose; the lint is a contract pin. The evidence is the
  Human test plan's run by a cold agent: no question put, the expected config and report.
- **Judgement calls:** a new argument value rather than a flag or a separate argument, matching `declined`; lint
  check 4 not widened to `key=value` (new scope, not this defect).
- **Close review:** no blocker; its warnings fixed (a standing declaration beats `unanswered`; a config with no
  `mode:` line gets the annotated line; `repo=`/`project=` ignored under `mode=unanswered`; the annotation's wording
  matches new.md's).
- **Flagged, not fixed:** none.

## Progress log

- step 2 — picked; ranked above TASK-415 and TASK-398 because key 2 (reachability): `/tasks init` runs on every scaffold and every adoption, and its gap makes a person answer the mode and integration questions twice, while TASK-415 is one `specs init` edge case and TASK-398 a P3 wording point; TASK-413/414 rank higher by the keys but are parked by the user's direction. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: init.md step 2 runs the mode-detection flow (which asks) with no `mode=`, and step 3 puts the integration question with no `integration=`, so neither front door's no-re-ask promise could hold
- step 3b — planned inline (one owner file and its two callers)
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/tasks/verbs/init.md (Args, steps 2 and 3), skills/new-project/SKILL.md (items 6, 7, step 4), skills/adopt-project/SKILL.md (step 2's mode and integration pass rules); lint OK (20 skills)
- step 6 — the Human test plan's run, done by a cold agent (record under Human test plan): no question put, the config as expected; it is the evidence, the lint a contract pin
- step 7 — respecced work-tracking (init's `unanswered` values) and project-baseline (the scaffolder passes them)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

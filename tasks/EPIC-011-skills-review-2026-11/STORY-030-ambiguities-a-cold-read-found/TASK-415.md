---
id: TASK-415
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-16
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1116-S1]
pr: null
github-issue: null
jira-key: null
---

# `specs` `init`: the adopt-hand-written-specs question has no wording and no answer-less path

> Spawned from TASK-395 on 2026-11-16.

## Context

Found while doing TASK-395 (its plan, point 4): `adopt-project` now hands every delegated verb's own questions to that
verb, "in its wording, taking its own no-answer outcome". `skills/specs/verbs/init.md` § *Edge cases*, *Existing
hand-written specs/docs*, says only "ask whether to adopt them as areas (add frontmatter + map entry) or leave them
outside the map" — a described question with no words and no outcome when nobody answers, which AGENTS.md § *Output /
prose rules* makes not a step. Reached from `/specs init` directly and from `/adopt-project`'s delegation.

## Acceptance criteria

- [x] The question is stated in its words, with both answers' outcomes
- [x] Its answer-less path is a reported unresolved state (leave the files outside the map, unchanged, and report them),
      never an adoption nobody chose
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] N/A — the change puts one question's words and its answer-less outcome where a description stood; what a person
      would check (that the question is stated and that silence adopts nothing) is read off the text, and running `/specs
      init` on a repo with hand-written specs adds no behaviour beyond it (corrected 2026-11-17: the earlier reason named a
      later drill that no task holds)

## Implementation plan

Drafted inline 2026-11-17 (one file, one question): put the question in its words over all hand-written files at once,
with *adopt* and *leave* outcomes and an answer-less path that leaves every file outside the map and reports it.

## Outcome

`/specs init` now puts its adopt-hand-written-specs question in words, once over every such file, with what *adopt* and
*leave* each do; with no answer every file stays outside the map, unchanged, and is reported.

- **Step-6 split:** 0/0 — prose; the lint is a contract pin. Evidence: the text now states the question and the
  outcome the criteria name (read against AGENTS.md's ask-step rule).
- **Judgement calls:** one question over all files rather than one per file (the unmapped-files question's shape in
  the same verb); silence adopts nothing, the stricter outcome.
- **Close review:** inline (a five-line wording change): conventions — question and answer-less path stated, report
  line given; intent — all three criteria met; correctness — consistent with step 4's unmapped question and with
  adopt-project handing delegated questions to the verb; security and comments not applicable.
- **Flagged, not fixed:** none.

## Progress log

- step 2 — picked; ranked above TASK-398 on key 7 (P2 over P3; keys 1–6 do not separate two wording defects in the same theme); TASK-413/414 rank higher by the keys but are parked by the user's direction. TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held: init.md § Edge cases described the question with no words and no no-answer outcome
- step 3b — planned inline (one file, one question)
- step 4 — layer: local
- step 5 — fix in skills/specs/verbs/init.md § Edge cases; lint run below
- step 6 — 0/0 (prose); evidence is the stated question and outcome
- step 7 — respecced specs-from-code (init's hand-written specs question)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

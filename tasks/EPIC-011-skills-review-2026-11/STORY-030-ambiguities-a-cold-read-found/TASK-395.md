---
id: TASK-395
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-A1, DRILL-1115-A4…A18]
pr: null
github-issue: null
jira-key: null
---

# `adopt-project`: places a cold reader had to guess or found two sentences disagreeing

## Context

From the cold read of this skill, 2026-11-15 (EPIC-011): `claude -p --disable-slash-commands --permission-mode
acceptEdits`, cwd `%LOCALAPPDATA%/Temp/drev/adopt` holding only a copy of `skills/` and a brief asking for contradictions,
broken pointers, places to guess and questions with no no-answer path; the report says no skills were loaded. Points
already filed elsewhere in EPIC-011 are excluded from this task's scope (TASK-386 for regen's point 1; TASK-389, 390 for
adopt's 2 and 3 and LAYER's 1 and 2). The reader's report, verbatim:

I read both files in full, plus the files they send the agent to: INFER.md, CLAUDE.seed.md, tasks `init`/`new`, specs `init`, populate-tests REFERENCE § Adopt, feature `status` step 7 and grill-me. I found 18 concrete problems. Every cross-reference I checked points at a section that exists, so the problems are in what the sections say.

## Contradictions (1)

**1. When an uncommitted file gets landed.**
- Step 2 puts it in the opening question round: the fill item includes *"the paths of a `present, uncommitted` row to land"*.
- Step 3 moves it to the end: *"Offer it in the adoption commit"*, and step 2 says that offer *"is the run's closing question, after the report"*.
- But step 3 also requires *"Order the landing before any re-run that would rewrite the same file — step 3c's included"*, and 3c says *"Land before you regenerate … the commit goes first"*.

If landing happens in the closing commit, it cannot come before 3c. Nothing says how a mid-run landing commit would be made. Related: step 3 hands `/specs init` only *"the paths this run created"*, so an untracked leftover the user agrees to land never reaches the spec scan.

**2. What `docs/features/` reports.**
- adopt-project step 1 says the index part *"keeps the verb's own outcome, so a new `docs/features/` reads the folder *created* and its index *regenerated*"*.
- feature `status` step 7 actually reports *"`created docs/features/README.md — it was absent`"*.
- Step 3 says *"Report the outcome the owner reported … *created* → created"*.

**3. Which rows delegate even when present.**
- LAYER § Delegation says *"`/tasks init` and `/specs init` are the two rows that work this way today."*
- The test-harness row says *"Delegate to `populate-tests` in `adopt` mode, **with a working runner too**"*.
- The `docs/features/` row (*"render the index by running `/feature status`"*) is also absent from that list. Its own § Delegation example says a prohibition *"does not ask adoption to run `/feature status` over someone's present index"*.

**4. Which questions a delegated verb may ask after the round.** Step 2 gives a closed list: *"Today these are [[specs]] `init`'s blessing and [[populate-tests]] `adopt`'s § Testing question … This is the one exception to the round."* But:
- `/specs init` also asks the polyrepo scope question, one drop question per area being removed, and the unmapped-files question.
- `/tasks init` with a hybrid mode asks for the GitHub repo or the Jira key. Step 2 passes only *"`mode=`, `integration=`, `workspace=` and `worktree-root=`"*, never `repo=` or `project=`.

**5. Empty Conventions subsections vs the leftover-token check.**
- INFER § *When nothing can be inferred*: *"leave the subsections empty, and record that they are empty … never in the guide"*.
- LAYER § Filling tokens: a leftover `{{` *"is a defect: fill it or remove its section"*.

An unanswered round on a guide with no `## Conventions` therefore ends in either an empty subsection or a deleted section. That section is the one the row calls *"the highest-value gap"*.

**6. The licence answer has nowhere to go.**
- Step 2 asks *"What licence is this repo under? · MIT · Apache-2.0 · proprietary · none"*. Its no-answer rule, *"write nothing"*, implies an answer writes something.
- The `LICENSE` row says open posture with no file is *"**missing** — report it; filling is out of scope here"*.

## Pointers that don't say what's claimed (2)

**7. A missing agent guide.** Step 3: *"Where the row's cell says to create it, create it."* The guide row's cell covers only the present case (*"Merge by section…"*) and never says to create a missing guide. Step 2 still assumes creation (*"Ask the choice an artifact the survey found missing needs (which guide file…), never whether to create it"*).

**8. Tokens for a whole new guide.** LAYER's token table covers only `{{ARCHITECTURE_NOTES}}`, `{{BUILD_RUN_COMMANDS}}` and `{{STAKEHOLDERS}}`. It sends the Conventions tokens to INFER.md (*"the adopter through `INFER.md`"*), but INFER.md never mentions tokens. A new guide also needs `{{PROJECT_NAME}}`, `{{ONE_LINE_PURPOSE}}`, `{{STACK}}`, `{{KIND}}`, `{{TASK_MODE}}`, `{{TEST_CONVENTION}}` and `{{UNIVERSAL_CONVENTIONS}}`. None has an adopter source or a no-source outcome, so step 3's `{{` grep is certain to fail.

## Points where the agent must guess (3)

**9. A scoped run needs step 2's work.** *"A scoped run executes step 1 and step 4"*, yet it must report *"any inference proposal step 2 would make … each in the words step 2 would use"*. That requires running INFER's reading, which belongs to step 2.

**10. Which rows count as `present, owner not asked`.** The rule is *"A present row whose owner verb would answer currency"*. It is unclear whether a present `docs/features/` qualifies: its row has a verb, but the row says it *"has no older shape to call current"*.

**11. The verdict ignores some states.** It reads *"`complete`; `nothing missing`; or `not complete: <n> missing, <n> unknown, <n> owner not asked`"*. Nothing says how to count:
- a row left `present, outdated`, for example populate-tests reporting *"left as it is"*;
- an `integration:` that was asked and stayed unresolved.

**12. `tasks/` with task files but no `.config.yml`.** LAYER says *"Presence asks for the named members"*. It is unclear whether the row is `present` or `missing`, and so whether the task-mode question goes in the round (step 2 triggers on *"the missing row"*).

**13. A `docs/BRIEF.md` that has neither an `## Origin` stamp nor a dated verbatim ask.** Step 3 says *"Stamp the adoption instead"*, which adds a section to a file the repo owns. But the step 2 fill list offers only *"the `## Amendments` heading"*, not `## Origin`. The agent cannot tell whether to stamp it unasked, offer it, or skip it.

**14. The licence posture is never recorded.** No file stores the answer, and step 2 *"never re-asks a declaration the file already carries"*. The agent cannot tell whether a repo answered "proprietary" last time, so it will ask again on every run.

**15. An ancestor repo.** The rule is *"surface the resolved root when an ancestor repo already tracks the directory"*. Nothing says whether the run goes on. `/tasks init` and `/specs init` find their root by walking up to `.git`, which would put the fills in the ancestor.

## Questions with no stated no-answer outcome (4)

**16. Questions with no wording and no no-answer outcome:**
- *"Ask before `git init` on an untracked repo"*.
- The ancestor case in 15: *"only the user knows whether that ancestor is intended"*.
- An unclear section match: *"Report that one as *undetermined, and why*, and let step 2's round settle it"*.
- A `.env.example` or `Dockerfile` row that reads `unknown`: *"Cannot tell → **unknown**, resolved in step 2's round"*.

**17. Offers whose table has no no-answer row:**
- 3b's defect fix: *"Offer the fix; the user decides that."* The table has only *fix it now* and *not now / never*.
- 3c's content-loss case: *"**stop.** Report what would be lost … offer, never assume"*.

**18. Two more offers that say nothing about silence:**
- INFER's thin subsection: *"**offer** that single-subsection round rather than launching it"*.
- Step 3's never-overwrite conflict: *"Report the conflict; let the user resolve it"*.

## Acceptance criteria

- [x] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it) — all sixteen in-scope
      points fixed (points 2 and 3 were TASK-389/390's)
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed — four were put to
      the user and answered (D1–D4 under the plan)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-415 — `specs init`'s adopt-hand-written-specs question has no wording, found by this plan's point 4

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/adopt/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report
      **Passed 2026-11-16**, under the two-reader rule. Runners: `cd %LOCALAPPDATA%/Temp/drev/<adopt-a | adopt-b> &&
      claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each folder a fresh copy of
      `skills/` and the same brief; coldness check: both said no skills were loaded and no Skill tool. Neither raised any
      of the sixteen. Nine points were raised by both, nearly all in text this task's first edit wrote (the follow-up
      round, the git answers, the stopped-run report, the test convention's order, the brief's re-run case, the licence
      states, conditional letters, "declined its fill"); with the close review's warnings they were fixed in a second
      edit. **That second edit was not re-read.** One-reader points stay in the reports (`report-2r-a.md`,
      `report-2r-b.md` under `drev/adopt`), unfiled.

## Implementation plan

Drafted by the Plan subagent, 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b). Every in-scope point
holds at HEAD (the report postdates TASK-379; only TASK-390's LAYER § Delegation change followed it, which is points 2–3).
Files: S = `skills/adopt-project/SKILL.md`, I = `skills/adopt-project/INFER.md`, L = `skills/new-project/LAYER.md`.

- **1** — the landing offer is a letter in step 2's fill item; landing per **D1**. Sibling: S Conventions' "never commit unasked".
- **4** — step 2's delegated-question bullet points at each verb's own questions instead of listing two; the task-mode item
  carries hybrid's repo / project-key follow-up and passes `repo=` / `project=`; a round question left unanswered is not
  re-asked by the delegation. Sibling to spawn: specs `init`'s adopt-hand-written-specs question has no wording.
- **5, 8** — L's token table gains the guide's preamble and Conventions tokens, each with an adopter source and a
  no-source outcome (an empty subsection keeps its heading); "remove its section" becomes "write the row's no-source
  outcome"; I § *When nothing can be inferred* points at it.
- **6, 14** — per **D2**.
- **7** — L's guide row: absent → created whole from the seed in the file step 2 chose.
- **9** — a scoped run does step 2's reading without its round.
- **10** — `present, owner not asked` = a row whose cell **delegates** to a verb this run did not invoke.
- **11** — the verdict counts outdated, undeclared and uncommitted rows too (**D4**).
- **12** — the task-mode question only when `tasks/.config.yml` is absent; a named member absent ⇒ the row is `missing`.
- **13** — a present brief with neither stamp nor verbatim ask: `## Origin` (and `## Amendments`) offered as letters.
- **15, 16a** — git root questions per **D3**, reusing new-project's wording; the same no-answer clause in new-project.
- **16c, 16d, 17, 18** — each question gets its wording and answer-less outcome (the unclear section match; the
  `.env.example` / `Dockerfile` unknowns; 3b's fix offer; 3c's content-loss stop; INFER's thin-subsection offer); step 3's
  never-overwrite conflict becomes report-only.

### Decisions (put to the user and answered, 2026-11-16)

- **D1** — a separate landing commit at the start of step 3, consented to by step 2's fill letter.
- **D2** — a licence answer is recorded as a README `## License` line through a fill letter, **and** for MIT or
  Apache-2.0 adoption also offers to write the `LICENSE` file (a letter of its own, naming the holder and year it would
  write); unanswered → neither is written.
- **D3** — no answer to `git init` or to an ancestor root → write nothing and finish as a scoped run; an intended
  ancestor is adopted from there. new-project's identical questions get the same no-answer clause.
- **D4** — outdated, undeclared and uncommitted rows make the verdict `not complete`.

### Open decision (as first drafted)

- **D1** — can an adoption make a separate landing commit at the start of step 3 (recommended), or only stage, or defer?
- **D2** — where a licence answer is recorded: a README `## License` line through a fill letter (recommended), the guide,
  a manifest, or nowhere; and whether adoption may write `LICENSE` (recommended: no, still out of scope).
- **D3** — the answer-less path for `git init` and an ancestor repo: write nothing and finish as a scoped run, pointing
  at adopting the ancestor when it is intended (recommended), or a `root=` arg through `/tasks init` and `/specs init`.
- **D4** — outdated, undeclared and uncommitted rows make the verdict `not complete` (recommended: yes).

## Outcome

`adopt-project` settles sixteen older points, four of them by the user's decision. An earlier pass's uncommitted files
are landed as their own commit at the start of filling, on a yes in the round (D1). A licence answer is recorded as a
README line, and for MIT or Apache-2.0 the `LICENSE` file is offered too, so the question is not asked every run (D2).
An unanswered `git init` or ancestor question writes nothing; every git answer now has an outcome (D3). The verdict
counts outdated, undeclared and uncommitted rows (D4). A missing agent guide is created whole, every token of the seed
has an adopter source and a no-source outcome, and an empty Conventions subsection keeps its heading. The round stays
one round of at most five, reporting the overflow for next run; a delegated verb puts its own questions; hybrid's
repo or project key is asked and passed. Every remaining question (an unclear section match, the env and Docker
unknowns, 3b's fix offer, 3c's content-loss stop) has its words and an answer-less path; a never-overwrite conflict is
report-only. The brief has a case for each state, and `present, owner not asked` means a delegating cell.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the two-reader cold read: neither reader raised any of the sixteen.
- **Judgement calls:** the four decisions were the user's. The thin-subsection offer was dropped rather than kept as
  a second question, because it opened a second round; its proposals join the one round. A No to tracking with git
  continues as a non-git project rather than stopping, as new-project does. Implemented by a general-purpose agent
  from the Plan subagent's plan, in two edits, and reviewed here.
- **Siblings fixed:** new-project's identical git questions get the same no-answer clause (layer parity).
- **Close review:** no blocker. Its warnings (the licence letter restated in LAYER, the test convention rendered before
  the runner, the scoped-run verdict, the stopped-run report, the one-round conflict, other open licences, the brief's
  stamped case, INFER's overstatement) were fixed in the second edit, with the readers' shared points.
- **Flagged, not fixed:** TASK-415 (`specs init`'s unworded question). The second edit was not re-read.

## Progress log

- step 2 — picked by the user's direction (move on from the `close` and `regen` chains: "continue" after TASK-404's report named TASK-395 next); by the keys TASK-413 and TASK-414 rank higher (key 2: `close` and `regen` run more often than `adopt-project`, which runs once per repo and on upgrades). Above TASK-396 by id (key 8; keys 1–7 tie: same skill family, same theme, P2). TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held. All sixteen in-scope points hold at HEAD (checked by the Plan subagent against the current text; none overtaken by TASK-379/382/383/390)
- step 3b — planned: /tasks plan --no-grill (three files and a sibling, sixteen points); four decisions put to the user (D1–D4)
- step 3b — decisions answered by the user: D1 own landing commit first; D2 README line plus a LICENSE offer for MIT/Apache; D3 write nothing, scoped run; D4 count them
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/adopt-project/SKILL.md (scoped runs, the verdict, step 2's setup items, fill list, delegated questions and args, step 3's landing, conflict and brief bullets, 3b, 3c, Conventions), skills/adopt-project/INFER.md (the thin-subsection offer; empty Conventions), skills/new-project/LAYER.md (the guide row, the LICENSE, .env.example and Dockerfile rows, the state table and owner-not-asked, the companion table, section matching, the token table, the brief, § Rule), skills/new-project/SKILL.md (the git questions' no-answer clause, layer parity); implemented by a general-purpose agent from the plan and reviewed here; no automated test reads prose, so the check is the two-reader cold read; lint OK (20 skills)
- step 7 — respecced project-baseline (the landing commit; the brief's third case; git-root no-answer and the landing exception to never-commit-unasked; the task-mode trigger, hybrid follow-ups, repo=/project= and no re-ask; the licence record; the verdict's six counts)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the two-reader cold read raised none of the sixteen (record under Human test plan); its shared points, all in this task's new text, were fixed in a second edit with the close review's warnings
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

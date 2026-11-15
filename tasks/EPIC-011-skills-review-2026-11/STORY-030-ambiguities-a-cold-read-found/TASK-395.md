---
id: TASK-395
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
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

- [ ] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it)
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/adopt/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report

## Implementation plan

_Populated by `/tasks plan TASK-395` — leave empty until then._

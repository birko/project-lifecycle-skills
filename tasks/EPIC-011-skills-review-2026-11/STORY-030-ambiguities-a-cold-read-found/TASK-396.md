---
id: TASK-396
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
findings: [DRILL-1115-L3…L19]
pr: null
github-issue: null
jira-key: null
---

# `new-project` and `LAYER.md`: places a cold reader had to guess or found two sentences disagreeing

## Context

From the cold read of this skill, 2026-11-15 (EPIC-011): `claude -p --disable-slash-commands --permission-mode
acceptEdits`, cwd `%LOCALAPPDATA%/Temp/drev/layer` holding only a copy of `skills/` and a brief asking for contradictions,
broken pointers, places to guess and questions with no no-answer path; the report says no skills were loaded. Points
already filed elsewhere in EPIC-011 are excluded from this task's scope (TASK-386 for regen's point 1; TASK-389, 390 for
adopt's 2 and 3 and LAYER's 1 and 2). The reader's report, verbatim:

I read both files in full, plus the files they point to: the three `templates/` seeds, `tasks/verbs/init.md`, `adopt-project/SKILL.md`, and the named sections in `feature`, `specs`, `verify-conventions` and `roll-changelog`. Most cross-references check out. These are the ones that don't hold.

## (1) Sentences that contradict each other

**1. Test-harness row: test files alone are both "a working runner" and `unknown`.** LAYER.md:36:
- "Working means … read off § *Detect what the repo has*'s evidence ladder for this row: **any rung present is a working runner**."
- Same cell: "**When the ladder cannot tell** (test files with no config, no manifest runner and no step that runs them), the row is `unknown`".

"Test files anywhere" is itself a rung of that ladder (LAYER.md:534). So a repo with only test files is both `present` and `unknown`.

**2. How many rows delegate regardless of presence.** LAYER.md:43–44 says "`/tasks init` and `/specs init` are **the two rows** that work this way today". But LAYER.md:27 says the `docs/features/` row "is a delegation, and its outcome is always **regenerated**", and LAYER.md:50 says the test-harness row "now delegates in that case too". That makes four. LAYER.md:47 also says "No row does that today" (a delegating row with its own stopping condition). Yet the `.map.yml` row has one ("Seed `areas: []` only when the repo has no code yet"), and so does the test-harness row ("No answer, wire nothing"; "nothing to test yet").

**3. LICENSE when it is `missing`.**
- LAYER.md:32: "Open posture and no `LICENSE` file → **missing** — *report it; filling is out of scope here*."
- adopt-project/SKILL.md:211: "Ask the choice an artifact the survey found **missing** needs (which guide file, **which licence**)".
- adopt-project/SKILL.md:263: "**Licence**, only when the `LICENSE` row is `unknown`".

**4. new-project step 1 versus step 3 on repos with history.** Step 1 item 1 says: "If the directory already holds a project (source files, **git history**), stop and use [[adopt-project]] instead." Step 3 then has a branch for exactly that case: "**A repo with existing history** and no surviving original ask takes the adopted-repo form instead". After step 1 stops, that branch can never run.

**5. "Change only token lines" versus the rules that change other lines.** Step 3 says: "Copy the file, then change only lines carrying a `{{…}}` token, plus the hint comment". But the same step requires:
- "retitled **Output / UX rules**": a heading with no token;
- "**UI/UX:** removed", or "Delete the whole subsection";
- "name the foundation + the approved libraries", where the template has a single `{{STACK}}` line and the libraries need extra lines.

**6. Task mode is written into the guide before it is settled.** Step 3 fills `{{TASK_MODE}}` in the guide from intake. Step 4 then says: "A new one, or no answer → initialise `local` now". So a "hybrid (GitHub)" answer leaves the guide saying hybrid while `tasks/` is local. LAYER.md:907 relies on the guide here: "`/tasks init` may need the task mode the guide records".

**7. Does `init` re-ask integration?** new-project step 4 says: "omit `integration=` only when intake item 7 got no answer at all; `init` then leaves the field out and reports it unresolved". But init.md step 3 says "Put the question below; with no `integration=` and no answer, leave the field out". So `init` asks again.

## (2) References that don't say what is claimed

**8. Wrong step number.** LAYER.md:489, the `{{STAKEHOLDERS}}` row, gives the scaffolder's source as "step 3: intake". Intake is step 1. Step 3 derives the value "from the brief/intake".

**9. A merge rule that points at a round new-project doesn't have.** new-project step 1 says: "merge, don't clobber — LAYER.md's *already present?* column says what merging means for each artifact, so it is documented behaviour rather than a judgement call." The agent-guide cell (LAYER.md:22) then says to put the offer in "[[adopt-project]] step 2's round", which new-project has no equivalent of. The README cell says to "Offer to append" and gives no place to put the offer.

**10. "The seed EPIC" that nothing creates.** Step 3 says: "The requirement→feature traceability table (**in the seed EPIC**)" and "Write a requirement → feature matrix in the **seed EPIC**". No step creates an EPIC. Step 3 also seeds "`planned` STORY stubs" before step 4's `/tasks init` has created `tasks/`. It doesn't say whether to write them by hand or through `/tasks new`, which needs a config to exist.

**11. Folding grill results into the README.** Step 2 says: "Fold its `## Resolved decisions` lines into `README.md` (overview)". README.seed.md has no overview section or token. Step 2 also runs before step 3 has copied either template.

## (3) Places where the agent has to guess

**12. Does the declared kind settle the `.env.example` and `Dockerfile` conditions?**
- Step 3 says: "a declared kind is the strongest signal you have", and "`declared` when the user stated it".
- LAYER.md:151 says kind is "never as the answer", and LAYER.md:310 says "evidence merely consistent with an answer cannot settle it".

So when intake says "service" and the skeleton's entry point does nothing yet, the agent can't tell whether that is Yes/declared, a derived No (the run-mode rule), or `unknown` (which means asking).

**13. The `!.env.example` line in `.gitignore`.** `.gitignore` is written in step 3 with "every entry LAYER.md's `.gitignore` row checks for". But `.env.example` is "Settle[d] … AFTER the step-5 stack scaffolder". Nothing says to go back and add the negation if the answer turns out Yes. Separately, step 3's `.env.example` bullet doesn't say where in step 5 that settling happens.

**14. Is `.env.example` created or offered when missing?** LAYER.md:33 says "Yes → absent is **missing**" and says neither "create" nor "offer". The Dockerfile row does say "offered and never forced". LAYER.md:31 assumes an offer: "its row is `missing` **and offered**".

**15. CI stub: write it, or offer it?** "When the check allows it, the creation detail is this step's: a minimal `.github/workflows/ci.yml`" doesn't say whether to ask first. Its commands also always include a test step, while LAYER.md:827 says "A repo with no tests yet gets a workflow whose test step is left out". The skeleton is "an entry point + empty test", and whether an "empty test" gives the runner anything to collect is unstated.

**16. .NET with no stack scaffolder.** Step 5 says: "Skip it … for .NET (where named project folders are the convention and `dotnet new` / a stack scaffolder owns them)". The "Other stacks" table has no .NET row. Test wiring is gated on "(any stack with a source root)", so it is unclear whether .NET gets a test harness.

**17. `{{LICENSE_LINE}}`.** README.seed.md has this token, and no source is given anywhere. Step 3 only says "Skip for proprietary/none (note it in README instead)."

**18. When to offer `AGENTS.md`.** Intake item 9 says: "Only surface this if it's **plausibly multi-tool**". No test for "plausibly multi-tool" is given.

**19. Intake order versus the workspace skip rule.** Step 1 says "Gather in one or two question batches", but item 7b must be put "with its skip rule" (skip under `single-branch`). That can't be applied if 7 and 7b are in the same batch. adopt-project solves this with the `If you chose pr-per-task:` prefix; new-project doesn't.

## (4) Questions with no stated outcome when nobody answers

All quoted from new-project/SKILL.md:
- Step 1: "confirm before writing" (non-empty directory); **project name and location**; **purpose** ("genuinely has none" is covered, silence is not); **kind**; **tech stack**; "ask whether to chain it" (stack scaffolder); **task tracking mode**; **license**.
- Step 2: the scope-grill offer.
- Step 3: "**ask one targeted question**" (UI/UX); the copyright holder ("only ask if that's empty").
- Step 5: "other | ask the user for the conventional layout" (a default is given, but not tied to silence); "Confirm the layout with the user if the stack's convention is ambiguous"; "ask before assuming a non-GitHub CI host"; the Dockerfile "Offer it; don't force it" once the condition is Yes (only the *condition* question has a no-answer path).
- Step 6:
  - "Track this project with git?": the text says "Default suggestion: Yes" without saying whether silence means Yes.
  - The ancestor-repo options (a/b/c).
  - "Commit the scaffold now … — default Yes". Same problem as above; "declines" is covered, silence is not.
  - The `gh repo create` offer: covers "creation declined", not no answer.
  - The `/tasks migrate` offer.

## Acceptance criteria

- [ ] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it)
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/layer/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report

## Implementation plan

_Populated by `/tasks plan TASK-396` — leave empty until then._

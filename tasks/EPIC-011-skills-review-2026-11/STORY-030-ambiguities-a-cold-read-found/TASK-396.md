---
id: TASK-396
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

- [x] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it) — all in-scope points fixed
      or settled: point 3 and the git questions already fixed (TASK-395), point 8 not a defect (see the plan)
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed — six were put to
      the user and answered (D1–D6 under the plan)
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Deferred to TASK-416 — `/tasks init` has no argument for "asked, unanswered", so both front doors' no-re-ask promise
  cannot hold (found by the close review and one cold reader)

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/layer/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report
      **Passed 2026-11-17**, under the two-reader rule. Runners: `cd %LOCALAPPDATA%/Temp/drev/<layer-a | layer-b> &&
      claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief.txt`, each folder a fresh copy of
      `skills/` and the same brief; coldness check: both said no skills were registered and no Skill tool. Neither raised
      any of the fixed points. Points both raised were nearly all in this task's first edit (the last fills' order, the
      workspace on a declined integration, docs-only conditional rows, existing files in a non-empty folder, a derived
      `.env.example` Yes, architecture without a grill, `see LICENSE` with no file, the mode's direction) plus four older
      ones (the leftover-token rule, the UI kind, the GitHub-repo no-answer, the hint comment's place); all fixed in a
      second edit with the close review's warnings. **That second edit was not re-read.** One-reader points stay in
      `report-2r-a.md` / `report-2r-b.md` under `drev/layer`, unfiled.

## Implementation plan

Drafted by the Plan subagent, 2026-11-16 (`/tasks plan --no-grill`, from `/fix-next` step 3b), at f85d0a7.
Report points 1–2 are TASK-390's (fixed in a98e56d). Point 3 (LICENSE when `missing`) **already fixed** by f85d0a7;
the git questions of section 4 too. Point 8 (`{{STAKEHOLDERS}}`'s step) **not a defect**: the table's header says the
scaffolder column names the step that fills the token. The rest hold:

- **4** — delete step 3's unreachable history sub-bullet; step 1's existing-project test per **D1**.
- **5** — "change only token lines" names the other edits the bullets below make (a token line may become several, the
  UI/UX subsection retitled or deleted).
- **6** — `{{TASK_MODE}}` waits for step 4 (the mode `/tasks init` ran with); its no-source cell becomes the defaulted
  line.
- **7** — step 4: a question intake put and got no answer to is not put again by `init` (adopt-project's rule).
- **9** — an existing README / guide per **D2**; the guide cell names both doors' guide-file question.
- **10** — the seed EPIC is created in step 4 after `init`, through `/tasks new`, with its matrix and one STORY per feature.
- **11** — grill results feed `docs/architecture.md` and `{{ARCHITECTURE_NOTES}}`, not a README overview the seed lacks.
- **12** — a skeleton this run wrote settles neither run mode nor env vars; only a stack scaffolder's wiring or a stated
  answer does, else ask.
- **13** — step 5 gains an `.env.example` bullet; the `!.env.example` line arrives with its Yes.
- **14** — per **D3**.
- **15** — the skeleton's test is a trivially passing one; the CI test step follows LAYER § *CI a repo cannot pass*;
  writing CI per **D4**.
- **16** — step 5's table gains a .NET row (named project folders, `X.Tests`).
- **17** — LAYER's token table gains `{{LICENSE_LINE}}` and `{{AGENT_GUIDE_FILE}}`.
- **18** — the guide-file question per **D5**.
- **19** — item 7b is conditional on item 7 in the same batch (adopt-project's rule).
- **Section 4** — every remaining ask gets its words and an answer-less outcome (non-empty directory, name/location,
  purpose, kind, stack per **D6**, stack scaffolder, task mode, licence, guide file, scope grill, UI/UX, copyright holder
  — with adopt-project's empty-holder sibling — layout, CI host, Dockerfile, initial commit, `gh repo create`,
  `/tasks migrate`).

### Decisions (put to the user and answered, 2026-11-16)

- **D1** — git history with no code is not an existing project: only source files or a build manifest send a folder to
  adopt-project; new-project scaffolds the rest.
- **D2** — an existing README or agent guide is left untouched and listed in the closing checklist as
  `present — left alone; /adopt-project offers what it lacks`.
- **D3** — a needed `.env.example` is offered, never forced (in new-project a Yes to its condition question accepts it).
- **D4** — the CI workflow is asked first; no answer → not written, reported.
- **D5** — the guide-file question is always asked; no answer → `CLAUDE.md`, reported as the default nobody chose.
- **D6** — no answer to the stack question → a docs-only scaffold, reported as not stated.

## Outcome

`new-project` settles its older points, six by the user's decision. A folder with git history but no code is scaffolded,
not sent to adoption (D1); every existing file in a non-empty folder is left untouched and listed for `/adopt-project`
(D2); a needed `.env.example` and the CI workflow are offered, never forced (D3, D4); the guide-file question is always
asked (D5); an unanswered stack scaffolds a documents-only project (D6). Every intake and later question has its words
and an answer-less outcome with report wording. The skeleton tokens and the test convention are rendered last, after
every step-5 fill; the task mode comes from `/tasks init`; the seed EPIC is created through `/tasks new`; .NET gets
named project folders; LAYER's token table gains `{{LICENSE_LINE}}` and `{{AGENT_GUIDE_FILE}}`.

- **Step-6 split:** 0/0 — no automated test reads prose, so the lint is a contract pin, not evidence. The evidence is
  the two-reader cold read: neither reader raised any of the fixed points.
- **Judgement calls:** the six decisions were the user's. A declined integration keeps the workspace answer, as
  `/tasks init` already does, rather than skipping it. A docs-only scaffold settles the conditional rows `not
  applicable`, as LAYER's no-components rule says, instead of asking. Implemented by a general-purpose agent from the
  Plan subagent's plan, in two edits, and reviewed here.
- **Siblings fixed:** adopt-project's LICENSE holder with both sources empty (no letter offered, reported).
- **Close review:** no blocker. Its warnings (report words for unanswered items, an existing `.gitignore`, the mode's
  direction in § Ordering, `see LICENSE`, the mode text after migrate is noted, a derived `.env.example` Yes, item 1
  checking before asking) were fixed in the second edit with the readers' shared points; `init` asking again went to
  TASK-416.
- **Flagged, not fixed:** TASK-416. The second edit was not re-read.

## Progress log

- step 2 — picked by the user's direction (new ground after the `close`/`regen` chains; "continue" after TASK-395's report named TASK-396 next); by the keys TASK-413 and TASK-414 rank higher (key 2: `close` and `regen` run more often). Above TASK-398 on key 7 (P2 over P3). TASK-405 is out of the pool (a decision); TASK-124 is verification debt, blocked by its owner
- step 3 — verified: held, with two exceptions: point 3 and section 4's git questions already fixed by f85d0a7 (TASK-395); point 8 not a defect (the table's header defines the column). Checked by the Plan subagent at f85d0a7
- step 3b — planned: /tasks plan --no-grill (two files and a sibling, sixteen points); six decisions put to the user (D1–D6)
- step 3b — decisions answered by the user: D1–D6 all as recommended
- step 4 — layer: local (this repo's own skill prose)
- step 5 — fix in skills/new-project/SKILL.md (intake items 1–9, steps 2–6), skills/new-project/LAYER.md (README and guide cells, `.env.example` row, token table: TASK_MODE, LICENSE_LINE, AGENT_GUIDE_FILE, purpose, kind, UI/UX cells), skills/adopt-project/SKILL.md (the empty-holder sibling); implemented by a general-purpose agent from the plan, reviewed here; lint OK (20 skills)
- step 7 — respecced project-baseline (the existing-project test and left-alone docs; intake's answer-less outcomes and the always-asked guide file; grill results' destination; the seed EPIC through /tasks new; .NET folders and the trivial test; CI asked first; the `.env.example` offer)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: the two-reader cold read raised none of the fixed points (record under Human test plan); its shared points were fixed in a second edit with the close review's warnings; TASK-416 spawned
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

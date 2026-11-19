# The universal layer — the inventory both front doors work from

The single definition of what a lifecycle-ready repo contains. [[new-project]] **creates** this
for a new repo; [[adopt-project]] **reconciles** an existing one against it. One list, two verbs —
a second copy is exactly the drift the layer-parity rule exists to prevent.

**What lives here vs. in SKILL.md.** This file is the *inventory*: which artifacts, who owns each
shape, and what to do when one already exists. [[new-project]]'s `SKILL.md` step 3 carries the *creation detail* —
how to seed the Conventions rulebook, what to put in the architecture overview. Two axes, not two
copies: add an artifact here, describe how to fill it there.

**Changing this file changes both skills.** That is the layer-parity rule, and it is the whole
point of the file existing.

Each row states what the artifact is, which skill owns its shape, and — the part that only matters
for adoption — **what to do when the repo already has one**. An owner of `—` means no skill owns the shape: the
file is the project's own, and the row says only what each front door does with it.

| Artifact | Owner | Already present? |
|---|---|---|
| `README.md` | — | **Leave it.** [[adopt-project]] offers, in its step 2 round, to append a short "How we work" pointer at the end; [[new-project]] leaves an existing README alone. Never rewrite a human's README. |
| Agent guide (`CLAUDE.md`, or `AGENTS.md` + one-line `@AGENTS.md` bridge) | [[new-project]] seed | **Absent → create it whole** from the seed, in the file the guide-file question chose ([[new-project]] intake item 9, [[adopt-project]] step 2) (`AGENTS.md` also writes the one-line `@AGENTS.md` bridge in `CLAUDE.md`), every token rendered per § *Filling a seed section's tokens*; created, not offered. **Present → merge by section** — in [[adopt-project]]'s round; [[new-project]] leaves an existing guide alone. Offer the missing `##` sections, rendered per § *Filling a seed section's tokens*; never touch an existing one's content. **Adding a section amends a file the repo owns, so it is offered, never written unasked:** one itemised offer naming each missing section, **one letter per section** so a subset is picked by letter, put in [[adopt-project]] step 2's round, since step 1 already knows which sections are missing. **`## Commands` is offered by name**, because § *Ordering* renders it after every fill: `add ## Commands to <guide> — filled in at the end of this run from what the repo then has`. The person approves the section, not its text, and the report shows the text written. No answer, or nobody to ask → append nothing, and report each section under *left alone* as `offered, unanswered`. **The section inventory is [templates/CLAUDE.seed.md](templates/CLAUDE.seed.md)'s own `##` headings — read them off it, and match by meaning per § *Matching a guide's sections*.** **A companion the guide links (`CLAUDE-*.md` and the like) is part of this one artifact** — not a separate row, not `present, elsewhere` — and is classified by **existence and role only** — its prose is content, not shape. See § *Location is orthogonal too*. A guide with no `## Conventions` block is the highest-value gap in an adoption — flag it loudly. **The rules *inside* a present section are content, and this row does not survey them** — see § *A guide's vintage is not surveyable*. |
| `docs/BRIEF.md` | [[new-project]] | **Never reconstruct.** See *The adopted-repo brief* below. |
| `docs/architecture.md` | — | Leave it; report if absent. **An architecture account inside another file (the agent guide's § Architecture, a README section) is this artifact `present, elsewhere`**, not absent: this row is not lazy, so § *Location is orthogonal too* applies to it, and the report says where the account lives. **Absent, meaning no account anywhere, is `missing`, worded for a re-run like any other missing row, never created and never offered**: its content is the project's own account of its structure, which adoption cannot write. So nothing will ever offer it, and `missing, not offered` (an offer suppressed while evidence holds) does not fit. **[[new-project]] differs on purpose**: it writes the file at birth from the scope grill's resolved decisions, an account the project gives in that same run. |
| `docs/glossary.md` **(lazy)** | [[domain]] | **Never create.** The layer includes a glossary; the file appears on the first term worth recording — see § *Lazily-created rows*. Absent → **not applicable yet**. **A vocabulary section inside another file (a `## Domain vocabulary` in the agent guide, a README glossary) is a stand-in, not the glossary `present, elsewhere`**: the row stays `not applicable yet` and the report says where the vocabulary lives. A standalone glossary file at another path or name (`docs/terms.md`) is `present, elsewhere` as usual. The reason is the owner: [[domain]] reads and holds people to `docs/glossary.md` alone, and with no file it offers to start one from the real terms, while [[adopt-project]]'s `INFER.md` writes candidates into the guide only until the file exists and then retires that copy. Calling the section the glossary would silence that hand-off, and two runs on one unchanged repo split between the two readings until this was settled (TASK-422). Present → **leave it, and it is current**: the shape is free prose, so there is nothing an owner could find out of date. Whether its *content* still matches the code is `/domain`'s cross-reference pass — a content audit, offered, never run by a fill. |
| `docs/adr/` **(lazy)** | [[domain]] | **Never create the directory.** It appears with its first record, and only [[domain]]'s three-part bar can justify one. Absent → **not applicable yet**: nothing observable at scaffold or adoption time can decide that a past decision *owed* a record — that is a judgement, not a probe. A decisions section inside another file is a stand-in, not this folder `present, elsewhere`, for the reason the glossary row gives. Present → **leave it.** Each record's four parts are checked when that record is written, so adoption has no shape to reconcile and runs no sweep. **That is a narrower claim than "current"**: a record can carry all four parts and still cite a rule that has since changed, or state a decision the code no longer matches — drift a parts-check cannot see, because nothing is missing. Adoption does not audit that (it is content, not shape — see § *Presence and shape, not content currency*), and its records are [[domain]]'s, which owns them in two light forms: a cold `/domain` run lists the records whose cited paths changed since they were written, as facts, and a grill or design that touches a record re-reads it and asks whether it still holds (§ *A record the code has moved past*). Nothing sweeps the records for a verdict. Measured 2026-08-22: a cold read of seven records found three such drifts, none of them a missing part. |
| `docs/features/` + `README.md` index | [[feature]] | Create the folder if absent, then render the index by running `/feature status`, which owns the file and renders it whole when it is absent (its step 7). This row is a delegation, and its outcome is always **regenerated**: a generated file is re-rendered whole, so it has no older shape to call current. Rendering [[feature]]'s own template with the same rules is the same thing. Never compose the index in other words, new or existing. |
| `docs/specs/.map.yml` | [[specs]] | Delegate to `/specs init`, which re-discovers and proposes a delta rather than dropping areas. `/specs init` itself writes `areas: []` when the repo has no code yet (its own edge case) — that is the verb's outcome, not a condition ending the delegation. |
| `tasks/` (`.config.yml` + `README.md`) | [[tasks]] | Delegate to `/tasks init` — it adopts a pre-skill tree without disturbing it, **and reconciles a config written by an older version**, adding fields it predates and asking for any that are a real choice. Never write these shapes by hand. **Declarations this owner needs: `integration:` and `workspace:` in `.config.yml`.** `worktree-root:` is **not** one of them at adoption: under `workspace: worktree`, `pick` asks for the root when the first task needs it, so an absent root is a settled state here, never an outstanding one ([[adopt-project]] § 2). Probe for each in the survey per § *A named declaration is not a version*, since the owner cannot be handed an answer nobody was asked for. An absent `workspace:` is asked with [[tasks]] `init`'s workspace question. Its answer-less state is `in-place`, reported as undeclared, never as chosen. **Under `integration: single-branch` an absent `workspace:` is settled, never outstanding**: `init` skips the question there, since there is no task branch to put in a worktree. Report it on the row as `workspace undeclared — tasks work in place (not asked: single-branch)`, and never put it in the question round. **`siblings.root` is a third declaration, outstanding only on evidence of a family**: the folder holding this repo's git root also holds another git repo, directly or below a folder that is not a repo (the walk [[tasks]] § *Collection pass* step 1b defines). With that evidence and neither a live `siblings:` block nor a `# siblings: declined <date>` marker in `.config.yml`, it is asked ([[adopt-project]] step 2, *Family root*); without the evidence it is settled as *not a family member* and never asked, and the `Detected:` block says which. Nothing in the repo determines which folder is the family root (one level up, two, or none), which is why it is declared and not inferred (STORY-009). |
| `CHANGELOG.md` | [[roll-changelog]] | Present → leave: no verb is asked whether it is current, since its content is the repo's history ([[roll-changelog]] § *File shape*). Absent → seed the skeleton [[roll-changelog]] § *File shape* defines, and **offer** a backfill from history; do not backfill unasked, it is a judgement call about what mattered. |
| `.gitignore` | — | Present → check that `.env` / `.env.*` are covered **and** that agent-tool local state is (`.claude/settings.local.json` at minimum); offer the lines if not. **Covered means covered by the repo's own ignore file, not the machine's** — see § *Covered means covered in the repo*, which also settles how this composes with `present, uncommitted`. Absent → create for the detected stack: its usual ignores, **plus every entry the Present check looks for** — `.env` and `.env.*`, agent-tool local state, and the `!.env.example` negation only where the check below asks for it — so a repo this row created never fails its check and never carries a negation the check would not offer. The `.env` check pairs with the `.env.example` row below: `.env.*` **matches `.env.example` too**, so a `!.env.example` negation must follow it or the committed template is ignored and every later survey reports it `present` without it ever reaching history. Check for the negation wherever that row applies: when `.env.example` is present, or its row is `missing` and offered. When that row is `not applicable` there is no template to protect, so the negation is not offered; when it is `unknown` it is not offered either, and arrives with the Yes that settles the row. Creating and checking read the same answer. |
| `LICENSE` **(conditional — on licensing posture, not kind)** | [[new-project]] seed | **The condition is not the project kind**, so the kind detection cannot answer it. Evidence for the posture, **either posture**: an explicit statement — a licence line or a *proprietary* / *all rights reserved* line in the README, a `license:` field in a package manifest, an SPDX header in sources. **A bare copyright notice is not evidence of anything**: project templates emit `<Copyright>` unconditionally, so it is *consistent with* both postures and settles neither. Reading it as proprietary is how the one gap this row exists for disappears — measured, a runner met exactly that and correctly landed `unknown`. Open posture and no `LICENSE` file → **missing**, and **offered** as a `LICENSE` letter in the fill item, with no question put; a posture the round's licence question settled also offers a README licence line. [[adopt-project]] step 2's **Licence** item owns both letters, its own holder source, the licences the letter covers and every no-answer outcome. [[new-project]] states its own holder source and writes the same full text at birth for an open licence (its step 3). Proprietary or explicitly unlicensed → **not applicable**. **No evidence either way → `unknown`, and ask in step 2's question round** — never `not applicable`, which is how the one gap this row exists for disappears. Present → **leave it**: a licence is a legal choice, not a shape an owner verb reconciles. |
| `.env.example` **(conditional — does anything here *require* an environment variable to run?)** | [[new-project]] seed | Yes → absent is **missing**, **offered** and never forced; it is the documented, valueless template of required env vars, and the real `.env` stays ignored *except for this file* (see the `.gitignore` row). No → **not applicable** — *typically* a library, a CLI or a desktop app, but **read those as evidence, not as the answer**: a CLI that will not start without an API key is a Yes, and answering from the kind is the defect § *Conditional rows* opens on. Cannot tell → **unknown**, resolved in step 2's round with **"Would a new contributor be unable to run `<component>` without being told an environment variable's value?"** · **Yes** · **No**. No answer, or nobody to ask → the row stays `unknown`, nothing is created or offered (the `!.env.example` negation included), reported `asked, unanswered`. A Yes settled in that round is offered as a conditional letter (`If you answered Yes to <n>:`), with the `!.env.example` negation beside it, never created unasked; the file holds the variable names the code reads, values blank. **A build-time variable is not a Yes, and "here" stops at this repo** — § *Conditional rows* owns both, with `BIRKO_SRC` as the worked example. Present → **leave it**; whether it still lists the right variables is content, not shape. |
| `Dockerfile` (+ `.dockerignore`) **(conditional — is anything here deployed as a running service?)** | [[new-project]] seed | Yes → absent is **missing**, offered and never forced. No → **not applicable** — *typically* a library, a CLI or a desktop app, but **read those as evidence, not as the answer**: a CLI shipped as a hosted container job is a Yes. Cannot tell → **unknown**, resolved in step 2's round with **"Is `<component>` deployed as a running service?"** · **Yes** · **No**. No answer, or nobody to ask → the row stays `unknown`, nothing is created or offered, reported `asked, unanswered`. A Yes settled in that round is offered as a conditional letter (`If you answered Yes to <n>:`). **A container job is a Yes only on evidence of one** (a job or scheduler manifest, a deploy workflow, a container reference in CI). Without such evidence, a component whose entry point does its work and exits is a derived No, by the run-mode rule in § *Conditional rows*. Present → **leave it.** Where a stack scaffolder documents its own Docker pattern, that pattern owns the shape and this row only asks whether one exists. |
| `.gitattributes`, `.editorconfig` | — | Create if absent; leave if present. **Content:** [[new-project]]'s step 3 bullets for each, the one shape both doors write (`* text=auto eol=lf`, plus binary markers the stack needs; UTF-8, a final newline, the stack's idiomatic indent). |
| Test harness | [[populate-tests]] | Delegate to `populate-tests` in `adopt` mode, **with a working runner too**: there it builds and runs nothing and writes nothing, and checks the harness against its invariants by reading, answering *already current* (→ `present`) or *left as it is* with each visible miss named (→ `present, outdated`). Stopping at "a runner exists" would report the harness current with nobody having looked (TASK-382). **Working means the repo already uses a runner, read off § *Detect what the repo has*'s evidence ladder for this row: any rung present is a working runner, except test files alone.** A gate step that runs tests, a runner in the manifest or a runner config each shows something runs them; test files show only that tests exist. Nothing is built or run to decide it. Whether the build succeeds on a clean machine is a different question, and the CI gate row answers it (§ *CI a repo cannot pass*), so a repo can be `present` here and `missing, not offered` there with no contradiction. **When the ladder cannot tell** (test files with no config, no manifest runner and no step that runs them), the row is `unknown`, and step 2's round asks **"Does this repo already run its tests? If so, how?"**. With no answer, wire nothing. This reverses the usual *when you cannot tell, the action fires*, on purpose: the action here wires a second runner, which is harder to undo than one question. **A repo with no source code to test** (docs or prose only, and no checks script) is `missing, not offered`, with the reason `nothing to test yet`, re-derived every run. |
| CI gate | — | Present → leave. Absent → offer a minimal install→build→test workflow for the detected stack — **but only if the repo can build in isolation**; see *CI a repo cannot pass* below. |

## Delegation follows the row, not the artifact's appearance

**The *already present?* column is the authority; read the whole cell, per row.** Where it names **a
verb to delegate to**, that delegation applies **whether or not the artifact is present**, because
only the owner knows its own current shape. **Which rows do this is read off their cells, never off a list or a
count here**: this sentence once said *two*, and stayed two while the `docs/features/` row (TASK-024) and the
test-harness row (TASK-382) became delegations too.

Read the *whole* cell, though, because a cell can name a verb **and** state its own terminating
condition, and then that condition wins: honour it rather than running the verb. The test-harness row
does, in two cases its cell names: the ladder cannot tell (`unknown`, asked, never wired without an answer)
and there is no source to test (`missing, not offered`). It once had a third, *"a repo with a working runner
is already adopted — move on"*, until TASK-382 found that it reported the harness current with nobody
having looked, so the row now delegates in that case too and the verb reads the harness. Like the list of
delegating rows, which cells carry such a condition is read off the cells, not off this paragraph.

A row is **not** a delegation unless its cell asks adoption to run the verb. These kinds are the common ones, not the
whole list — the cell decides, as above:

- a row that names a verb only inside a **prohibition** — a cell saying *never hand-edit this, it is `<verb>`'s job* forbids hand-editing; it does not ask adoption to run that verb over what is there;
- a row that names a verb or an owner only to **offer** it or to say **who owns** the file — the glossary and
  `docs/adr/` rows name [[domain]] while their cells say *leave it*; the `CHANGELOG.md` row names [[roll-changelog]]
  while its cell leaves a present file alone and, when absent, seeds the skeleton itself and offers a backfill;
- a row that names **no verb** — `docs/BRIEF.md` says *never reconstruct*, the README says *leave it*.

There is no blanket "every owner has an init", and reading one into this rule would send a present
brief to the greenfield scaffolder.

Skipping a delegation because the artifact "looks right" substitutes a shape check for a version
check, and the two differ exactly where it matters: a `tasks/` tree with epics, a README and a
`.config.yml` looks complete from outside while missing a field added since it was written. Presence
is not a version, and the survey cannot see inside someone else's shape.

So **presence decides whether to *create*, never whether to *delegate*** — with one caveat that
bites today: **"nothing to do" is not "up to date."** An init that declines to touch an existing file
has told you it did not act, not that the file matches the current shape. Where that is the whole
answer available, report the row **unknown** and name the init that could not answer; do not upgrade
its silence into a clean bill of health. An init that cannot express a delta is a defect in **that**
skill, and it gets its own task rather than a workaround here.

### A named declaration is not a version — and the survey owns it

The deferral above is about an artifact's **version**, and it must not be read as covering a
**declaration**. The two are different objects, and conflating them left `integration:` with no owner
at all — three steps each handing the question to another, which is TASK-035's whole subject.

| | A version | A named declaration |
|---|---|---|
| The question | *does this artifact match the shape its owner writes today?* | *is this specific field in this specific file?* |
| Who can answer from outside | **nobody** — you would have to know the whole current template, which is the owner's knowledge | **anybody with a grep** |
| Who owns finding out | the owner verb, at the delegation | **the survey**, step 1 |
| What absence means | `present, outdated`, and only once the owner reports the delta | a **choice nobody has made yet**, carried into the one frontier round |

A declaration is as observable as a git remote, and the survey already probes facts of exactly that
kind. Deferring it to the delegation costs the run the only round in which it could have been asked
alongside everything else, so the question either migrates into the fill — breaking the one-round rule
— or falls out of the pass entirely and gets guessed from `git log` later.

**Read which declaration a row needs off the row itself**, never off a list kept here or in a front
door: a row added tomorrow would not be on such a list, and the probe would go quietly narrow. Today
the `tasks/` row is the one that names one.

**A declaration the file already carries is settled — do not ask about it.** That is the whole reason
the probe belongs in the survey rather than in the round: without it the round asks blindly, and a repo
that answered the question months ago gets asked again, on every re-run.

**Carries means a live, uncommented key — a commented example is the question, not an answer.** The probe
is a grep, so it sees text rather than meaning, and the templates deliberately ship the field **commented
out** so that a render cannot mint a declaration nobody made: a live value in a template is reproduced
faithfully by every correct render, so it becomes a fact nobody chose. Those two facts collide unless this is stated: `# integration:
<pr-per-task|single-branch>` is in every config the skills create, so a probe matching the bare word
reports **settled** on a repo where nobody has chosen, the frontier round never asks, and the backfill
never fires — turning a defect that used to reach only configs written before the field existed into one
that reaches every repo these skills scaffold. Match the field **anchored and uncommented**
(`^integration:`, `^workspace:`), and read a commented line as **absent**.

**A recorded declination settles the question without declaring the field.** When `^integration:` misses,
grep `^# integration: declined [0-9]{4}-[0-9]{2}-[0-9]{2}`, the marker [[tasks]] `init` writes when someone
answers "no opinion". Absent plus the marker ⇒ **settled, not asked**, reported `integration: declined
<date>`; absent with no marker ⇒ outstanding, asked in the one round. Both are greps, so the survey stays the
owner of finding out. A marker in any other form (no date, other wording) reads as never asked, which fails
toward asking once. The field itself stays absent, and every consumer applies the documented default.

## Lazily-created rows

A row marked **(lazy)** is part of the layer, and **nothing creates it** — not the scaffolder, not
the adopter. The file appears the first time there is something real to put in it, and its owner
decides when that is.

**Why, since every other row is created on sight:** an empty instance of a lazy artifact is not a
neutral placeholder, it is a **claim**. An empty `docs/glossary.md` says the vocabulary was examined
and found thin; an empty `docs/adr/` says nothing here was hard to reverse. Both are false in a young
repo, and both are the kind of false that stops anyone looking again. [[domain]] carries that
argument; the row only has to stop both front doors seeding one.

So absence is the **expected** state of a lazy row, which is why § *Detect what the repo has* gives
it a state of its own — `not applicable yet` — instead of `missing`.

## Conditional rows

A row marked **(conditional)** is part of the layer for **some projects and not others**, and it names
its own condition. Where the condition does not hold, the honest state is **not applicable**, and the row
is reported that way rather than quietly dropped from the survey.

**The condition is never the kind, and assuming it is was a real defect — twice.** No row above turns on
the project kind. `.env.example` and `Dockerfile` turn on questions about what this repo's components
*do*; `LICENSE` turns on **licensing posture** — a proprietary service and an open-source service are the
same kind and want opposite answers. A marker that said *kind-conditional* invited an agent to reach for
the kind, get "library", and report an unlicensed open-source library **not applicable** — laundering away
the single gap this section was written for.

**The second time it was this paragraph, and that is why the sentence above is absolute.** It used to read
*"`.env.example` and `Dockerfile` turn on the project kind"* — contradicting the two rows it names and
§ *Ask the artifact's own question* below — and [[new-project]] was still gating both on a
`service / API / web / worker` list long after those rows became questions, citing this file as the
authority both now matched. A repo of kind `other`, or the **desktop app** kind the intake enum does not
offer, therefore got no `.env.example` from the scaffolder while [[adopt-project]] walking the same row
called it `missing` — the two front doors disagreeing about one repo, which is the failure layer parity
exists to prevent. An inventory that half-licenses kind-gating produces a creator that fully does it, so
each row states the condition it turns on and the evidence that settles it, and kind enters only as
evidence toward an answer (§ *Kind is evidence toward that question*), never as the answer.

**Why they are rows at all, rather than left to the scaffolder:** the alternative was to keep them out
of this inventory on the grounds that they are conditional — which is what the file did until
2026-09-01, and it made the opening claim above false by three artifacts. **The cost was one-directional
and that is what made it a defect rather than an untidiness:** [[adopt-project]] walks these rows and
nothing else, so it could never notice a repo with no `LICENSE`. An artifact the scaffolder creates and
the adopter cannot see is a gap that only ever appears in greenfield repos.

**Why not plain rows:** a plain row means *absent ⇒ missing*, so adoption would report a missing
`Dockerfile` on every CLI and every library — a false gap on the majority of real repos, and the fastest
way to teach a reader to skim the survey. Measured 2026-09-01 across seven consumer repos: three are
library/CLI shaped and would each have shown two false gaps on their first run.

**`not applicable` is not `not applicable yet`.** The lazy rows above are *waiting*: the artifact may
appear the moment there is something to put in it, and the state says so. A conditional row whose condition
does not hold is **settled** — a library does not acquire a `Dockerfile` by aging. Reporting either one
as `missing` is the same false-gap error; collapsing the two into one state loses whether anybody should
ever look again.

**Ask the artifact's own question, not "what kind is this repo".** A kind is a label, and the labels run
out: `new-project`'s intake offers *library / service-or-API / web app / CLI / worker / other*, which has no
slot for a **desktop app** — and a real repo declares its kind as *"desktop app + CLI + core library"*, three
at once. Measured 2026-09-01: of three consumer repos surveyed, **all three were compound** — a web app plus
a console importer, an API host plus a frontend, a desktop app plus a CLI plus a library. A row that
demanded one kind would have had to pick one and discard the rest. So each row above asks a question the
repo can answer directly — *does anything here require an environment variable to run?*, *is anything here
deployed as a running service?* — and **any** component answering yes settles it.

**Classify each component from what this repo holds, and a component you cannot settle is *unclassified*,
not a *no*.** An answer is **determined** only when the repo itself contains what settles it; where the
repo is merely *consistent with* an answer, that component is unclassified and row 3 below is the one you
are in. Stated here rather than only in the table because the failure is never "I read row 3 and chose
wrong" — it is arriving at row 2 believing every component was classified. Three signals that look like
classification and are not:

- **An entry point says a component *can be started*, never *how it runs*.** A `[project.scripts]` console
  script, a `main`, a `Program.cs` — daemons and one-shot jobs ship identically. Run mode is settled by
  what the entry point *does*: a request loop, a scheduler, a blocking consumer — against an argument
  parsed, work done, exit.
- **Behaviour that hinges on code outside this repo is not readable from this repo.** Where an entry point
  delegates to an absent dependency, the run mode is that dependency's and you cannot see it. **Measured
  2026-09-19 (DRILL-138-1):** a package whose `main` called `dispatch(channel, plan.steps)` from an
  uninstalled library was classified *"a CLI, invoked on demand"*, and both conditional rows were then
  derived as settled `not applicable` — in the report **and** in a generated `docs/architecture.md`, which
  is the worse half. That call is equally consistent with a batch job that returns and a consumer that
  blocks forever, so the correct state was `unknown` for both rows.
- **Naming a component is not classifying it.** A README line — *"`feedsync` — feed reconciliation"* — says
  what a component is for. What it is for does not say whether it runs as a service or requires env vars.

**The test is the same one applied to the repo as a whole below** (§ *A repo with no components of its
own*), and to a derived state anywhere: does the evidence **determine** the answer, or is it merely
consistent with several? One test, two altitudes — per component here, per repo there.


**The two directions are not symmetric, and the No is the one that has to be spelled out.** One component
answering *yes* is enough, because the artifact is then owed whatever the others do. **No is a claim about
every component**, so it requires that every component was actually *classified* — and *"no component
answered yes"* is **not** the same sentence as *"every component answered no"*. They differ exactly when
some component could not be classified at all, which is the case that matters:

| What you found | State |
|---|---|
| at least one component answers **yes** | **Yes** — settled, whatever the rest do |
| every component was classified and each answers **no** | **No** → `not applicable`, settled |
| no component answers yes, but **one or more could not be classified** (by the determinacy test above) | **`unknown`** — name the component and what was missing, and ask in step 2's round |
| the repo has **no components of its own** | **No** → `not applicable` (§ *A repo with no components of its own*) |

**Read row 3 twice, because it is the one every reader reconstructs from scratch**, and the failure there
is to collapse it into row 2. Reaching `not applicable` in row 3's situation is not a near-miss — it is the
*worst* outcome the row can produce, and the one nothing else will surface: `not applicable` is
**settled**, so it suppresses the fill, the offer and any later re-ask. A wrong **Yes** gets looked at,
because an artifact appears or a survey reports `missing`; a wrong **No** is invisible by construction.

**So a No that was *derived* is reported, and a No that was *declared* is not.** Rows 2 and 4 are the
derived ones — row 2 by classifying every component, row 4 because there are none to classify — and both
get one line naming what carried the answer. **Row 4 is included deliberately**: an aggregator whose root
holds only `docs/` and `tasks/` settles *both* conditional rows with no components at all, and excluding it
would make the one repo shape with the least evidence behind its answer the one shape that reports nothing.
A No the user stated, or the repo declares, stays silent — it was decided. (Row 3 produces `unknown`, never
a No; it is reported through the `unknown` line, not this one.)

**Where that line is printed is per door, and both doors have it.** [[new-project]] step 6's closing
checklist carries it, and [[adopt-project]] step 4's report has a `not applicable` entry for it. Each door
states its own place, because this file is read by both, and a promise made once reads as a promise kept
everywhere.

Measured on **the rows this section corrects**, not on this section — a cold drill of TASK-110,
2026-09-17, which ran before this text existed and is what showed the No direction was missing: its runner
reached the right No, justified it by naming each component's run mode, then said it was *"the judgement
I'm least able to point at a sentence for"*, adding that it would have asked had the brief been vaguer. It
was right on both counts and had to derive both. **This section itself is undrilled**; its drill is
TASK-138's `## Human test plan`.

**"Here" is the repository being surveyed — the git work tree whose root the survey resolved, and nothing
outside it.** A component in a sibling directory is not evidence, however tightly this repo's build depends
on it. The reason is what the answer is *for*: the layer is per-repo, so a `Dockerfile` a sibling needs is
an artifact nobody adopting *this* repo can supply, and reporting it here produces a gap with no owner.

**This scopes an *obligation*, not every question about out-of-root files — and the difference is load-bearing.**
A conditional row asks *would this repo need us to create X?*, and a sibling's needs cannot create an
obligation here. Other rows ask *does this repo already have a working Y?*, and there a component outside
the root can be perfectly good evidence: the test-harness row says `*.Tests` files count **anywhere** and
calls sibling `X.Tests` projects *the* .NET convention, which is deliberate — a parallel test tree this
repo's own solution registers **is** this repo's harness, and reporting it `missing` would invite
[[populate-tests]] to wire a second runner over a working one. So the rule is: **an out-of-root component
never creates an obligation, and may still evidence a capability.** A drill runner hit the two sentences
together, spotted that this one is scoped to conditional rows while the harness row's own word is
"anywhere", and resolved it correctly to `present, elsewhere` — but it had to reason it out, which is what
this paragraph removes.

**This is a different question from § *CI a repo cannot pass*, and the two must not be collapsed.** That
section asks whether a build input is **obtainable** on a runner, and answers *blocker* for a path escaping
the repo root. This one asks whether an out-of-root component **counts as evidence** about the layer, and
answers *no*. The same fact — a sibling source tree — is therefore load-bearing there and irrelevant here.
Measured 2026-09-01 on an aggregator repo whose root holds only `docs/` and `tasks/` while its solution
registers 343 projects, every one in a sibling git repo: its runner scoped "here" to the adopted repo,
reached the right states, and said *"nothing in the instructions settles whether an aggregator surveys its
aggregate."* It was deciding, not reading.

**A repo with no components of its own answers *no*, and that is settled rather than `unknown`.** Nothing
that does not run can require an environment variable, and nothing without an entry point is deployed — so the
evidence **determines** the answer rather than merely being consistent with several. That is the same
test § *Classify each component from what this repo holds* states above, at the other altitude, and it
is why a derived state is recomputed every run, never cached as a decision. Do not read
"no source to inspect" as "cannot tell": that is the route by which an aggregator's correct
`not applicable` would become an `unknown` and a question nobody can answer.

**The condition means *requires*, not merely *reads* — the row's own definition says so and the question did
not.** `.env.example` is *"the documented, valueless template of **required** env vars"*, so an optional
override with a committed default needs no template and does not trigger the row. Measured 2026-09-01 on a
web app that reads three runtime environment variables — a framework environment selector, an app-specific
seed toggle documented in a comment, and a test base URL written `?? 'http://localhost:5170'` — while
booting correctly with **none** of them set, because every value lives in committed `appsettings*.json`.
Read as *reads*, the row triggers and reports a missing template for variables nobody must supply; read as
*requires*, it is `not applicable`. Its runner spotted the mismatch between the condition and the
artifact's own definition and had to reason past the text to resolve it, which is what this paragraph
removes. **Ask: would a new contributor be unable to run this without being told a value?**

**A build-time environment variable does not satisfy the condition either.** The
question is whether a **running** process needs its configuration from the environment; a variable consumed
by the build system — a path locator, a toolchain switch — is not that, and `.env` files are not how a
build reads one. Worked example: every repo in this fleet reads `BIRKO_SRC`, an MSBuild property resolving
the framework checkout, and none of them has runtime environment config at all. **Three separate drill
runners each derived this from scratch and each logged it as an inference**, one adding that *"the row does
not distinguish build-time from runtime env vars in so many words"* — a rule three readers must each
reconstruct is a rule that is not written down, and the fourth is the one who reports a
`missing .env.example` on a desktop app that has no runtime configuration.

**Kind is evidence toward that question, and a declaration beats a signal.** Read the kind where the repo
states it: `new-project` knows it because intake asked, and a repo already carrying an agent guide often
declares it outright, and a declaration is read, never re-inferred from signals that only fit it. Only where nothing declares it do you fall back on signals: a listening port and an entry
point say service; a console entry point or a `bin` mapping with no server binding says CLI; a published
package manifest with no host says library; a long-running entry point with neither says worker; a
windowing/UI toolkit dependency with no server binding says desktop.

**Treat signals as evidence, never as an answer.** They are *consistent with* several readings — a library
shipping a sample server, a CLI that also serves — which is the shape that **had to be declared**: evidence merely
consistent with an answer cannot settle it. So where they conflict
or run out, the state is **unknown**, the row names the fact that was missing, and step 2's question round
settles it alongside the other choices. Do not default to *not applicable*: that is the reading which makes
a real gap disappear. Measured on the same three repos — one had no licence evidence in any direction and
correctly landed `unknown`, while another was settled `not applicable` by one line in its README. The
difference between those two is the whole point of the state.

## A guide's vintage is not surveyable

The agent guide is the artifact the layer grows fastest, so *"this guide is a 2026-08 vintage and the rules
have moved on"* is the single most valuable thing an upgrade run could report. **It is also the one thing
this survey must not attempt**, and saying so plainly is better than leaving a gap that looks like an
oversight.

**Measured on `WorkoutTracker`, 2026-09-01:** 342 lines, every one of the seed's `##` sections present, and the task-first
gate, `/verify-conventions` in the close gate, *generated files are owned by their verbs* and *status
changes go through their verbs* all absent. It is genuinely an older vintage, it surveys as `present`, and
that is the correct answer for reasons that only appear when you try to build the alternative.

**Why a rule-list diff against the seed does not work — attempted, measured, rejected 2026-09-01.** The
seed carries named rules, so "which of these is absent?" looks like a list-membership test rather than a
judgement. Three measurements say otherwise:

- **It is a check for the shape we would have made**, which is what this file's own § *Detect what the
  repo has* forbids by name. `Symbio`'s guide is a 239 KB Slovak document with **40 `KRITICKE` rule
  sections and 345 mentions of tasks**; a membership test for four English phrases reports it missing all
  four and offers to append them. A repo stating the same rule *in its own words* is the normal case, not
  the exotic one.
- **The negative control fails.** This repo's own `AGENTS.md` — current, dense, the thing an upgrade run
  must **not** flag — omits two of the seed's named items. The test flags the guide it was built to leave
  alone.
- **The inventory is not reproducible.** `templates/CONVENTIONS-universal.md`'s `### Working rules` holds **eight** bullets, plus the
  skills its close gate names; two runs picking different subsets produce different "missing" lists, so
  the state fails its own test — *could you write the missing items down before looking at the repo?*

**So the honest outcome is a limitation, and the advertising now matches it.** The skill's description says
the upgrade path reconciles the layer's **shape**, not the currency of anyone's prose. Report the guide
`present`, name any missing `##` section — § *Matching a guide's sections* owns the inventory and the
by-meaning rule, and explains why a section diff is allowed where this rule-list diff was not — and leave
the rules inside alone. **What a reader gets instead**
is [[verify-conventions]], which lints real diffs against whatever the guide records — so a rule the guide
never adopted shows up the moment code contradicts it, judged against that project's own rulebook rather
than against ours.

## Covered means covered in the repo

Wherever a row asks whether something is *covered* — today the `.gitignore` row's `.env` / `.env.*` and
agent-tool local state — the question is **which file carries the line: the repo's own, or the machine's**.
The repo's own counts. A user-level or global ignore does **not**, however genuinely it works right now.

**Whether that file is committed yet is a different question, and the two compose.** A repo's `.gitignore`
carrying the right lines but never landed is **covered *and* `present, uncommitted`** — per
§ *Detect what the repo has*, tracking is orthogonal to the row's own content check, so report both rather
than letting either answer suppress the other. Reading "covered" as "committed" would double-report a
single gap and, worse, would tell a developer their lines are wrong when what is missing is the commit.

**The reason is the row's entire purpose: the next clone.** A global ignore lives in one developer's
`core.excludesFile` and travels nowhere. The repo it protects today ships without that protection, and the
person it fails is whoever clones it next — which is exactly who the row exists for. So a survey that
accepts a global hit inverts the row rather than merely being lenient.

**This makes the obvious probe the wrong one.** `git check-ignore <path>` answers *"is this ignored on this
machine"*, which is not the question. Use `git check-ignore -v <path>` and read the **source** it names:
a line in the repo's own tracked ignore file counts, anything under the user's home or global config does
not. Measured on a real consumer repo: `.claude/settings.local.json` came back ignored, sourced from
`~/.config/git/ignore`, while `git ls-files .claude` was empty — the file was genuinely unprotected in the
repo and genuinely ignored on that machine, and only the `-v` source distinguishes the two.

**Report it as a gap and offer the line, saying that nothing is currently at risk.** Both halves matter:
the gap is real for a clone, and a reader who is told they have a problem they cannot reproduce locally
stops believing the survey.

## Matching a guide's sections

The guide row asks which of the seed's `##` sections a repo's guide is missing. Two things make that
answerable, and leaving either unsaid is how a survey reports a guide complete when it is not.

**The inventory is the seed's own headings** — [templates/CLAUDE.seed.md](templates/CLAUDE.seed.md), whose
`##` headings *are* the list. Read them off that file every run; do not keep a copy of them here, in a front
door, or in a survey's prose. **Read each section's body too, not only its heading** — matching by meaning
means asking what question a section exists to answer, and a heading alone does not say. Two drill runners
reached for the bodies unprompted and one said so outright: *"matching by meaning is impossible without
knowing what question each heading covers."* A copy goes silently wrong the day the seed gains a section, and the survey
would then report a guide complete against a list one section short — the failure this section exists to
prevent, arriving by the tidy route. **Measured 2026-09-01: nothing in the survey's reading set named this
file at all**, and one cold runner reached into it uninstructed while another projected that a run which did
not *"would report the guide `present` with no missing sections named"* on a repo whose guide was missing the
one section explaining the 18 features it already kept.

**Match by meaning, never by heading text.** A repo states the same thing in its own words and its own
language, and § *Detect what the repo has* forbids checking for the shape we would have made. So:

| Seed section | What decides whether a guide answers it |
|---|---|
| `## Conventions` | **[[verify-conventions]] § *Finding the rulebook*'s ladder owns this one** — do not write a second test. `INFER.md` already defers to the same ladder, so all three skills agree on what a rulebook is. |
| every other section | *Does the guide answer the question this section exists to answer?* — not *does a heading resemble ours*. |

**Why this coarse test is allowed where § *A guide's vintage is not surveyable* rejected a finer one.** That
section measured a **rule-list** diff against the seed and rejected it on three grounds. A **section** diff
survives all three, and the difference is granularity rather than luck:

- **The negative control passes.** The rule-list test flagged this repo's own current guide, which is the
  thing an upgrade run must leave alone. On sections, that guide answered **every section the seed carried
  when this was measured (2026-09-01)**, and so did `WorkoutTracker`'s. *The score is deliberately not
  written as a number here:* a count is exactly what the pointer above exists to avoid, and a reader who
  trusts a stale one stops checking the sections added since. Measured instance — a drill run against a
  five-section seed met "4 of 4" in this very paragraph and had to choose between the number and the
  instruction; it chose the instruction and reported *"had I trusted the number, the fifth would never
  have been checked."*
- **The shape-we-would-have-made objection is real, and by-meaning matching answers it.** `Symbio`'s guide
  is 19 `##` sections of Slovak with **not one** matching a seed heading by text — a text match reports all
  four missing, which is precisely the rejected behaviour. By meaning it resolves three (`Architektura —
  vrstvy`; the `smerovnik` router plus eleven `Pravidla … (KRITICKE)` sections; `Dev tools`) and leaves one
  honest judgement.
- **Four whole topics are reproducible where eight-plus named rules were not.** *Does the guide answer this
  at all* has one answer per section; *which of these rules is absent* had two runs producing two lists.

**Where the meaning-match is genuinely ambiguous, name it in the report — never decide it silently.**
The coarse test removes most of the judgement, not all of it: on `Symbio`, three sections resolve cleanly
and whether `Ako pouzivat s AI agentom` answers the lifecycle section is a real call. Report that one as
*undetermined, and why*, and let step 2's round settle it — the same treatment a conditional row's
unsettled condition gets. Put this question:

> **Does `<guide>` § `<their heading>` already answer what the seed's `## <seed heading>` is for — <one-line purpose>?**
> · **Yes** — nothing appended · **No**

A No makes that section's fill letter conditional (`If you answered No to <n>:`). **No answer, or nobody to ask:**
append nothing, and report the section `undetermined — <reason>; asked, unanswered`. A silent yes appends nothing and hides a gap; a silent no offers to append a
section the guide may already answer, and neither is recoverable from the table.

**A shallow answer is not an ambiguous one, and does not go to *undetermined*.** Ambiguous means it is unclear
*whether* the guide answers the section's question; shallow means it plainly does, but reaches less than the
seed (measured: `Symbio`'s `README.md` § *How we work* carries the flow and the altitude map, not the
`/feature` verbs, the review gate or the task-first gate). Resolve a shallow answer as **`present`, naming
what it does not reach**: depth is content, which the survey does not grade. **Why this differs from
[[adopt-project]]'s `INFER.md` thin route, which puts proposals in the round:** a thin rulebook subsection has a remedy
short of duplication, rules proposed into it and confirmed one by one, while this row's only remedy is to
*append* a section, and appending beside one that already answers creates the second home the next
paragraph forbids. `## Conventions` stays the exception: its depth is that thin check, not this table's.

**A guide whose rules are woven through it rather than sectioned is not missing `## Conventions`.** That is
the ladder's own rung 4, and it matters here because the row's remedy is to *append*: appending a
`## Conventions` block to a guide that already states its rules elsewhere in itself creates a second home
for rules, and the next task gets to pick which one wins. Answered is answered, wherever it sits inside the
guide.

**A section whose content lives in another file is `present`, and the report says where.** Measured:
`BardStudio`'s guide has no `## Commands` counterpart while its `README.md` §§ Build / Run carry exactly
that content. Reporting it missing would offer to append a second copy of something the repo already
documents, which is the false-`missing` this file calls the dangerous direction — and *"a repo that solved
it differently has solved it"* is the standing rule. **`## Conventions` is the one section with a narrower
test**, and the test is **reachability from the guide**, not residence in it. [[verify-conventions]] reads
the guide at every gate *and* — by its own § *Finding the rulebook* — *"any project-specific checklist the
guide links to"*. So rules in a **companion the guide links** are enforced and count as answering; rules in
a file nothing links, or in a `README.md` the ladder never treats as a rulebook, are not reachable by the
thing that enforces them and do **not** count. Flag that case loudly, as the row says.

*Stated this way because the two readings collide and one is wrong.* An earlier wording said the guide must
carry its conventions **itself**, which contradicts § *Location is orthogonal too*'s rule that a linked
companion is part of the one artifact — and a drill runner hit both sentences together on a repo holding
fourteen UI rule sections in a linked companion. It resolved the case only because that guide *also* carried
forty rule sections of its own, and said so: *"had the rules been only in the companion, the two sentences
would genuinely conflict and the text does not say which wins."* Reachability is what both sentences were
reaching for.

## Filling a seed section's tokens

Both front doors write seed sections into a guide: the scaffolder writes all of them, and the adopter adds the
ones a guide is missing. **A section is written rendered, never as copied.** Fill each token from its row
below, delete the hint comment (`<!-- … -->`) that follows it (for a token inside a code block, the comment after the closing fence; a code-block token's no-source outcome removes that comment too), then grep **what this run wrote** for `{{`:
the whole file for the scaffolder, only the sections it added for the adopter. A hit there is a defect: fill
it from its row, or write that row's no-source outcome, before the run ends. The adopter never greps the rest of the guide, because a
repo's own sections can legitimately hold `{{` (a guide documenting a template engine), and the guide row
forbids touching them. A token that reaches a repo unrendered reads as a
broken template. A plausible value invented to fill one is worse, because nothing marks it as a guess.

The two doors have different evidence, so each has its own source column. The scaffolder's column names the step of its flow that fills the token. The scaffolder has a skeleton it
just wrote; the adopter has a repo that already holds code. **No source means the no-source outcome, written
as given, never a guess.**

| Token | File | Scaffolder's source | Adopter's source | No source |
|---|---|---|---|---|
| `{{ARCHITECTURE_NOTES}}` | agent guide | step 5: the scope grill's resolved decisions (its step 2) | a `docs/architecture.md` the repo already has (point at it), else the units the build declares (solution projects, workspace packages, crates), each named with its path | scaffolder: one line pointing at `docs/architecture.md`, which its step 3 wrote. Adopter: one line, *Not described yet: nothing in the repo documents its structure.* |
| `{{BUILD_RUN_COMMANDS}}` | agent guide | step 5: the skeleton's build and test commands, the same ones the CI stub runs | the commands the repo's CI runs, else the build and test entry points its manifest declares (`package.json` scripts, `Makefile` targets), else the command a runner config implies (`pytest.ini` → `pytest`) | scaffolder: one line, *None yet — no code.* Adopter: one line, *None found — no CI workflow or manifest declares a build or test command.* |
| `{{STAKEHOLDERS}}` | agent guide | step 3: intake | the audience the README or the existing guide names | scaffolder: its step 3's default. Adopter: `stakeholders not yet named` |
| `{{PROJECT_NAME}}` | agent guide | step 3: intake | the manifest's name, else the README's H1, else the directory name | always has a source: the directory name |
| `{{ONE_LINE_PURPOSE}}` | agent guide | step 3: intake | the manifest's description, else the README's first paragraph, quoted | scaffolder: a line saying the purpose was not stated, pointing at `docs/BRIEF.md` (intake item 2). Adopter: *Purpose not stated yet: nothing in the repo describes it.* |
| `{{STACK}}` | agent guide | step 3: intake | the manifests step 1 detected | always has a source: step 1 reads the stack before anything is written |
| `{{KIND}}` | agent guide | step 3: intake | the kind the repo declares, else § *Conditional rows*' signals | `not determined`, for both |
| `{{TASK_MODE}}` | agent guide | step 4: the mode `/tasks init` was run with (a deferred hybrid as `local (hybrid GitHub deferred: /tasks migrate switches it)`) | `tasks/.config.yml`'s `mode:`, else the answer step 2's round got | `local (defaulted — nobody was asked)`, for both |
| `{{TEST_CONVENTION}}` | agent guide | step 5's last bullet: the runner the harness wired | the runner the test-harness row found, or wired this run | scaffolder: step 3's docs-only line (*none yet; there is no code to run …*). Adopter: *none found — no runner configured* |
| `{{UNIVERSAL_CONVENTIONS}}` | agent guide | step 3: replaced by [templates/CONVENTIONS-universal.md](templates/CONVENTIONS-universal.md), byte for byte, at the token's position | the same splice, exactly as [[new-project]] step 3 does it | always has a source: the template file; unreadable → stop and report, as [[new-project]] step 3 does |
| `{{CODE_STRUCTURE_RULES}}`, `{{NAMING_RULES}}`, `{{UI_UX_RULES}}` | agent guide | step 3: the stack's idiomatic defaults; UI/UX from its targeted question | the rules the user confirmed in step 2's round (`INFER.md`) | scaffolder: the stack's defaults always answer; UI / UX is deleted whole for a kind with no human-facing surface (step 3), and an unanswered UI / UX question keeps the subsection with *Not decided yet: the first UI feature records the design system, tokens and accessibility bar here.* Adopter: delete the token's bullet and keep the subsection heading, so it is empty, recorded in step 4 per `INFER.md` § *When nothing can be inferred*; a UI / UX subsection `INFER.md` dropped is deleted whole |
| `{{GETTING_STARTED_COMMANDS}}` | README | step 5: the install and run commands of the skeleton just written | never: the adopter leaves the README (the README row) | replace the code block with one line: *No code yet — this repository holds documents only.* |
| `{{LAYOUT_TREE}}` | README | step 5: the top two levels of the tree as it now stands | never, as above | always has a source: the universal layer itself |
| `{{LICENSE_LINE}}` | README | step 3: intake item 8, rendered as one of `MIT`, `Apache-2.0`, `Proprietary — all rights reserved` or `No licence granted`, plus `see LICENSE` when step 3 actually wrote the file | never: the adopter leaves the README (the README row) | `Licence not chosen yet.` |
| `{{AGENT_GUIDE_FILE}}` | README | step 3: intake item 9 | never, as above | always has a source: item 9's no-answer outcome is `CLAUDE.md` |

## The adopted-repo brief

`docs/BRIEF.md` stores the user's requests **verbatim**, and an existing repo usually has no
surviving original ask. **Do not reconstruct one from the README** — a paraphrase presented as
ground truth is precisely what the verbatim rule exists to prevent, and it is worse than an
absent file because it reads as authoritative.

Instead, stamp the adoption. **Absent → create the file with both sections:**

- An `## Origin` section recording the adoption date, that no original brief exists, and where the project's actual history lives (README, commit log). When the git-root question was answered *(d) the ancestor is the intended root*, it also carries the `Git root:` line [[adopt-project]] step 2 words, since nothing else in the repo records that choice. Writing that line into an existing `## Origin` is part of the answer, not a separate offer.
- An empty `## Amendments` section. The append-only log starts from the **first request made after adoption**.

Four cases, read off the file. In every one, an existing `## Amendments` is never offered again:

| `docs/BRIEF.md` | Do this |
|---|---|
| absent | create it with both sections above |
| present, carrying a dated verbatim ask | `present`; leave the ask alone, and offer `## Amendments` only when absent (below) |
| present, carrying an `## Origin` stamp (a re-run) | `present`; offer `## Amendments` as a letter only when absent |
| present, with neither a dated verbatim ask nor an `## Origin` stamp | **offer `## Origin`, and `## Amendments` if absent, as letters in [[adopt-project]] step 2's round, never written unasked** — the file is the repo's own |

**Where a real opening ask *has* survived, the stamp does not fire — but the log still does.** A repo whose
`docs/BRIEF.md` already carries a dated verbatim request has the thing `## Origin` substitutes for, so
stamping one beside it would announce that no original exists next to the original. Report the row `present`
and leave the text alone; the general rule is § *A prescribed action is suppressed when the repo has already
done it*, and this is its sharpest instance because the artifact is **ground truth** — the one file the layer
is least entitled to edit.

**`## Amendments` is owed either way, and that is a decision rather than a consequence.** The stamp's two
halves answer different questions: `## Origin` explains *why there is no original*, which a surviving ask
makes moot; `## Amendments` is where the **next** requirement-changing request lands, which every adopted
repo will eventually have. So offer the empty heading even when the ask survived — **as an item in step 2's one frontier round**, never appended unasked and never queued as a separate ask afterwards. It is a yes/no about writing to a file, which is exactly what that round is for. Measured twice: two repos with real verbatim asks, neither carrying the log,
and both runners left it alone while flagging that nothing told them what to do.

## Detect what the repo has — never check for the shape you would have made

The survey's job is to find out what a repo already solved, **not** to check whether it looks like
a repo `new-project` built. Those are different questions, and confusing them produces the one
error adoption must never make: reporting something as missing when it is present in another form.

**A false "missing" is the dangerous direction.** Fill acts on the survey, so "missing" invites
writing — and writing over a working setup is the never-overwrite rule defeated from underneath
rather than broken outright. Observed on real repos: a project with **54 test files** across
sibling `*.Tests` projects reported as having no test harness, because the probe looked only for a
top-level `tests/`; a guide with `## Key Conventions` reported as having no rulebook.

So detect by **evidence**, not by path:

| Row | Evidence, in order |
|---|---|
| Test harness | **what the gate actually runs** — read the CI workflow (or task-runner target: a `Makefile`, `justfile`, `package.json` script) and see what it invokes; a repo's suite is whatever its gate executes, whatever the file is called. Then a test runner in the manifest (xunit, vitest, pytest, `go test`); then `*.Tests`/`*_test.*`/`test_*.*`/`*.spec.*`/`*Test*.cs` files **anywhere**; then a runner config. Sibling `X.Tests` projects are *the* .NET convention — a missing `tests/` folder means nothing on its own |
| Rulebook | whatever [[verify-conventions]]'s ladder accepts. The two skills must agree on what a rulebook is, rather than each guessing separately |
| Docs | `docs/` is a convention, not a requirement — architecture notes may live in the README, a `wiki/`, or `Documentation/` |
| Changelog | `CHANGELOG.md`, but equally `HISTORY.md`, `NEWS.md`, or a releases section in the README |
| Task tracking | `tasks/`, but a repo may track work in GitHub Issues or Jira alone — that is *tracking*, not an absence |

**Why the test-harness row leads with observed execution rather than a name.** The other three entries are
**declarations of intent** — a manifest says a runner *should* exist, a filename says a file *is* a test.
Reading the gate is **observed execution**: if CI invokes it, the suite exists, whatever anyone called it.
That direction cannot false-positive, which is why it goes first.

It is also the entry whose absence produced the worst possible instance. **Measured on this repo, 2026-08-23:**
no manifest, and `.github/workflows/skills-lint-test.sh` matches **none** of the four globs — hyphen-`test`,
not underscore; `.sh`, not a test extension. Applied literally the ladder returned **`missing`** for the test
harness of the repo that *defines the ladder*, with a 36-case suite that CI runs before every lint. That is
the **false `missing`** this whole section calls the dangerous direction — fill acts on the survey, so
`missing` would have invited [[populate-tests]] to wire a runner over a working suite.

**The generalisation is deliberate, not a glob bolted on for `.sh`.** What the new entry covers is *any*
project whose checks are invoked rather than named — shell suites, `Makefile` targets, `just` recipes, npm
scripts, a compiled test binary called from CI. Adding `*-test.sh` to the glob list would have fixed this
repo and left the next non-conventional stack to rediscover it.

**Report the state precisely.** The distinctions matter, the number of them does not: the list grows as real
repos turn up conditions it cannot yet express. **Pick the state from the table; its subsection below carries the
probe, the guards and the reasons, and wins wherever the table is shorter.** Each artifact gets one state, except
that `present, outdated` composes with `present, uncommitted` and the report says both.

| State | Applies when | What it suppresses or adds | Claim it only where |
|---|---|---|---|
| `present` | found where expected, and (in a git work tree) fully tracked | nothing | — |
| `present, uncommitted` | on disk, and the porcelain probe prints anything for it that is neither a deletion nor an unmerged path | adds one itemised offer to land it, on top of the row's own content action; claims nothing about whose work it is | inside a git work tree whose top level is the directory being adopted, never an ancestor's |
| `present, outdated` | there, in an earlier version of its own shape | nothing; the owner verb's delta is the finding | the row names a verb that can tell you; otherwise `present` with the gap named |
| `present, owner not asked` | there, its cell **delegates** to a verb (§ *Delegation follows the row*) and this run did not invoke it; a regenerated index counts, since only the re-render shows whether it is stale | the word *complete*: such a table is *nothing missing* at most | a scoped run |
| `present, elsewhere` | found at another path, under another name, or inside another file | relocating it, and any offer of a second one | say where |
| `unknown` | the survey could not determine it | the fill | name what was missing, and whether evidence or the rule ran out |
| `missing` | genuinely absent | nothing | you actively looked |
| `missing, not offered` | genuinely absent, and the skill decided not to offer it | the offer, never the check or the status line; re-derived from its evidence every run | the reason travels with the state |
| `not applicable` | a conditional row whose condition does not hold | the fill, the offer and any later re-ask | the row declares itself conditional and evidence settled it; else `unknown` |
| `not applicable yet` | a lazy row with no instance, in a repo with nothing to record | the fill and the offer; never reported as drift | the row declares itself lazy; else `missing` |

### `present`

Found where expected, and (in a git work tree) fully tracked.

### `present, uncommitted`

Found on disk, but git does not have all of it. **Only meaningful inside a git work tree**: in a directory with no repo yet every path is untracked, which is what the `git init` offer is for, not this state. Probe with `git status --porcelain --untracked-files=all -- <path>` (`--untracked-files=all` matters: plain `--porcelain` collapses an untracked directory to `?? docs/specs/` without naming the member, and the member is the thing you have to offer to land).

**Read the result as a rule, never as a list of line prefixes: the artifact is on disk *and* the probe prints anything ⇒ this state.** Porcelain is two columns — **XY**, X the index and Y the work tree — so every *list of shapes* written here has been one column short: `??` (untracked) and ` M` (tracked, modified, unstaged) are the *unstaged* half only, while a pass that wrote the layer **and staged it** prints `A ` for a new file and `M ` for an amendment, matches neither, and is reported plain `present`. Measured 2026-08-31: `A  tasks/config.yml`, `M  README.md`. (A staged **rename** shows as `R  old -> new` when the pathspec is the *directory*; probed by the new member's own path it is an ordinary `A `. Which one you see is a property of the pathspec, not of the change.)

**Two output kinds are *not* this state, and both must be excluded by name** — this is what the presence conjunct above is for, and dropping it is how a widened rule turns destructive:

| Output | Why it is not `present, uncommitted` |
|---|---|
| a **deletion** — `D ` (staged) or ` D` (unstaged) | the path is going away, not sitting unlanded. For a *directory* artifact a staged member deletion prints `D  tasks/.config.yml` while `tasks/` itself is still on disk, so without the conjunct the row reads `present, uncommitted` and the offer to land **commits the removal** — under a message claiming to protect an artifact the next clone would not have. Verified 2026-08-31. |
| an **unmerged** path — any `U` in either column (`UU`, `AA`, `DU`, …) | a conflict in progress. Nothing should offer to commit one, and the user is mid-operation |

The shapes stay worth knowing as **illustrations, never as the rule** — the untracked member is what matters most for the layer's *directory* artifacts, where a pass may have committed `tasks/README.md` and left `tasks/.config.yml` behind; the tracked-but-uncommitted amendment is the more common one on the upgrade path, since a pass that appended `## Conventions` to an already-tracked guide leaves nothing untracked at all. (`git ls-files -- <path>` answers "is any of it tracked", a different and useless question here; `git ls-files --others` sees that amended guide as a clean repo and loses the work just as quietly.)

**The git-ignored carve-out holds for free**: an ignored path produces *no* output, so it falls through to plain `present` with no exception written for it. **The no-repo carve-out does not, and must be checked explicitly.** It is tempting to say the probe simply fails outside a work tree — it does in a bare directory, printing nothing to stdout — but the case this pair actually meets is a directory **captured by an ancestor repo**, where `git rev-parse --is-inside-work-tree` says `true` and the probe happily prints `?? subproject/CLAUDE.md` for every layer artifact. Reported as this state, adoption would offer to land the whole layer **into the ancestor's** history. So compare `git rev-parse --show-toplevel` with the directory being adopted: equal ⇒ this state is meaningful; the ancestor that this folder's `docs/BRIEF.md` § Origin records as the intended monorepo root, or that this run's git-root question was answered (d) for ⇒ meaningful too, for paths under the folder only ([[adopt-project]] step 2, *Git root*); any other ancestor ⇒ it is not, and [[adopt-project]]'s surface-the-resolved-ancestor offer owns the case, because only the user knows whether that ancestor is intended. Verified 2026-08-31. This state is **often** an earlier adoption pass that wrote files and stopped before committing — *the* reason someone re-runs an idempotent adoption, so it belongs on the main path. **But the probe cannot see provenance, so the state must not claim any** — see § *`present, uncommitted` says nothing about whose work it is*. Reported as plain `present` it hides an artifact the next clone will not have and the next pass will write over, so **offer to land it** instead of counting it done.

### `present, outdated`

There, but in an earlier version of its own shape: a config missing a field the current template has. **Claim it only where something can tell you** — a row whose *already present?* cell delegates to a verb, whose delta then *is* the evidence. Where nothing can answer (an agent guide missing a section, whose shape no init owns), the honest label stays `present` with the gap named: reading a schema and judging someone's prose are not the same act. It **composes** with `present, uncommitted` rather than competing — a config that predates a field *and* was never committed is both, and the report says both. Observed in `Presenter`, whose `tasks/.config.yml` predates the `integration:` field: surveyed `present` from the outside, skipped as "already skill-shaped", and the missing field then inferred from `git log` instead — see § *Delegation follows the row, not the artifact's appearance*.

### `present, owner not asked`

There, its cell **delegates** to a verb (§ *Delegation follows the row*) and this run did not invoke it; a
regenerated index counts, since only the re-render shows whether it is stale. So `docs/features/` is in, and
`docs/glossary.md` and `docs/adr/`, whose cells delegate to nothing, are out. The case is a scoped run ([[adopt-project]] § *Scoped runs*). **It certifies presence and
nothing else.** Distinct from `present, outdated`, which is what the owner answered, and from an `unknown` that came
from a verb's silence, which is an owner that ran and gave no answer: this one was never asked, and printing one
word for both situations is the collapse this list exists to prevent. A table carrying any row in this state may be
reported as *nothing missing*, never as *complete*.

### `present, elsewhere`

Found at another **path**, under another **name**, or inside another **file**. **Say where.** Never silently relocate it, and never offer to create a second one. **Any deviation from the row's canonical path or name lands here** — see § *Location is orthogonal too*, which also settles that this composes with every row rather than only the ones whose cells mention it.

### `unknown`

You could not determine it. Honest, and it stops the fill. **Name what was missing, and say which kind of missing** — evidence, or the rule itself. See § *Two things reach `unknown`*.

### `missing`

You actively looked and it is genuinely absent.

### `missing, not offered`

Genuinely absent, and the skill has decided **not** to offer it; the reason travels as part of the state (the CI case below is the standing example). Distinct from plain `missing` because the absence is *adjudicated* rather than merely observed. **The adjudication is re-derived from its evidence on every run, never remembered** — nothing persists it and nothing needs to: the survey and the report are stdout, and the evidence (below) is cheap to re-read. So the moment the evidence changes, the offer comes back on its own, with no bookkeeping. What the state suppresses is the **offer**, not the check and not the status line: re-deriving costs nothing, printing one line of status is not a question, and re-asking *"shall I add this?"* every run is the only thing that was ever the annoyance. A derived state cached as a decision can never expire. It is the mirror of the declaration rule: a fact the evidence determines is recomputed, and a fact it merely fits is declared.

### `not applicable`

A **conditional** row (§ *Conditional rows*) whose condition does not hold for this project: a `Dockerfile` in a CLI, an `.env.example` in a library, a `LICENSE` in a proprietary repo. **Settled, not pending** — unlike the state below, nothing will change it, so it suppresses the fill, the offer, and any later re-ask. Claimable only where the row declares itself conditional **and** its condition was actually settled by evidence; where the evidence ran out the state is `unknown`, naming what was missing, because defaulting to this one is how a real gap is laundered into a design choice.

### `not applicable yet`

A **lazy** row (§ *Lazily-created rows*) with no instance, in a repo that has nothing to record. **This is not a gap and is never reported as drift.** It suppresses both the fill *and the offer*: asking *"shall I create a glossary?"* is how the empty file the lazy rule exists to prevent arrives **with** the user's consent instead of without it, so the offer is the defect here, not the fill. **Claimable only where the row declares itself lazy** — an absent artifact whose row creates it is `missing`, and relabelling it here would launder a real gap into a design choice, which is the false-`present` failure pointing the other way. Distinct from `missing, not offered`: that is a genuine gap *adjudicated* unfillable for now, so its offer returns when the evidence changes; this one has nothing to fill and no evidence that could change.

### Reading the states together

*"I could not tell"* is a legitimate answer; *"you don't have it"* when you merely failed to look
properly is a lie that invites a destructive fill. When in doubt, report **unknown** and ask.

**Tracking is orthogonal to the *Already present?* column.** That column decides what to do with an
artifact's **content** — leave it, merge into it, delegate to its owner — and a row reading
*"Present → leave"* still leaves it: landing an untracked file changes nothing inside it. So
`present, uncommitted` adds the offer to commit **on top of** whatever the row says, and never
overrides it. Without this line the two instructions read as a contradiction, and the row wins,
which is how the artifact stays out of history. **Composed, but ordered** — where the row's content
action *rewrites* the file rather than leaving it (a generated artifact whose owner verb gets re-run),
the commit happens first, since that is the only order in which a mistake survives. [[adopt-project]]
step 3 owns that rule and its reason; this is the pointer, not a second copy.

**Location is orthogonal too.** Exactly as tracking is: the *Already present?* column decides what to do
with an artifact's **content**, and *where* the artifact sits is a different axis. So the location states
compose with **every** row — conditional or plain — and a row whose cell never mentions them still gets
them. Without this line each row cell would have to enumerate them, which is the restated-list defect, and
the rows that forgot would silently report `missing`.

**Measured across three row kinds, by four independent runners:** a conditional row's artifact at another
**path** (`deploy/Dockerfile` rather than root); a conditional row's artifact under another **name**
(`License.md` rather than `LICENSE`); and a **plain** row's artifact inside another **file** (architecture
notes living in the agent guide and README, with no `docs/architecture.md`). The plain-row case is why this
is stated here rather than in § *Conditional rows* — the gap was never specific to them.

**A deviation in name lands in `present, elsewhere` just as a deviation in path does, and this had to be
decided rather than left open.** Two runners met the same `License.md` and split: one reported
`present, elsewhere` naming the file, the other reported plain `present`, reasoning that the file is in the
expected *location* and differs only in name — and said outright that *"the text does not draw"* that
distinction. Both reasoned soundly, which made the survey non-reproducible on that row. **The tie is broken
by what the state is *for*:** its load-bearing half is *never offer to create a second one*, and a repo with
`License.md` is exactly a repo that must not be offered a `LICENSE`. Plain `present` carries no such guard,
so it loses the only consequence that matters. Directory depth was never the question.

**"Inside another file" means the artifact's *purpose* is served there, not that its subject is mentioned.**
Prose describing what an artifact would contain is not that artifact: a deployment guide naming a required
environment variable, with a recipe for generating it, does not stand in for the valueless template a
contributor copies. Such a row is **`missing`** — and the report **says where the fact is already
documented**, so the fill adds the artifact without duplicating the explanation. That last clause is the
point: the *never offer a second one* guard is what tempts the other reading, and it is satisfied by
reporting the location rather than by mislabelling the state. A drill runner reached exactly this fork and
named it: *"the text does not settle which wins when another file documents the **fact** but not the
artifact's **form**."* **A lazy row is the exception to *purpose is served there*:** a section inside another file
never stands in for a lazy artifact, because its owner reads only the canonical file. The glossary row gives the reason.

**A guide that delegates to sibling files is one artifact, not several.** The agent-guide row names the
canonical entry point (`CLAUDE.md`, or `AGENTS.md` + bridge); files that entry point **links** —
`CLAUDE-maintenance.md`, `CLAUDE-projects.md` and the like — are part of the same artifact, not extra rows
and not `present, elsewhere`. They are where a section's content may legitimately live, which
§ *Matching a guide's sections* already allows. Two measured instances had four and two such siblings, and
a survey that treated them as unclassified would either ignore rules the repo really has or offer to append
sections it has already written down. **Classified by existence and role, never by quality** — whether a
companion's prose is current or good is content, which § *A guide's vintage is not surveyable* excludes; a
companion is part of the artifact because the entry point links it, not because it reads well.

**The link is what makes it a companion — a shared name prefix does not.** A `CLAUDE-*.md` the entry point
links from nowhere is **not** part of the guide: it is a separate document that happens to share a prefix,
and the survey neither folds it into the guide row nor reports it as a gap. Measured on the same repo: of
four `CLAUDE-*.md` files beside the guide, **three are linked** from it (a routing table sends UI work and
new-module work to two of them, and a documentation index names a third) and **one is not** — a
copy-paste prompt template for humans, referenced by nothing. Treating it as part of the rule surface
because of its filename would have the survey judging a document the guide never adopted; treating its
absence of a link as a defect would invent a requirement nobody stated. **This branch is stated because the
rule above is otherwise silent on it**, and silence is how the fourth file stayed unclassified while the
other three were resolved.

**A companion in parentheses is part of its row, never a row of its own.** Two rows name one —
`Dockerfile` (+ `.dockerignore`) and `tasks/` (`.config.yml` + `README.md`) — and each reports **one** state,
decided by the artifact outside the parentheses. The parenthesis says what that artifact's shape includes. What
differs between companions is only **where to look**, and the tooling or the link decides that, never the survey:

| Companion | Found | Example |
|---|---|---|
| **a sibling the tooling pairs by name** (`.dockerignore`) | wherever the tooling reads it, under any name it accepts. Docker takes `<Dockerfile>.dockerignore` beside the Dockerfile over the context root's `.dockerignore` | `docker/api/Dockerfile` with `docker/api/Dockerfile.dockerignore` is one `present, elsewhere` row naming both files, **never** a missing root `.dockerignore`: offering one would add an ignore file the build does not read |
| **members of a directory the row names** (`.config.yml`, `README.md`) | inside that directory. Presence asks for the named members, and a named member absent ⇒ the row is `missing`, naming the member (`missing — /tasks init creates .config.yml in step 3`); tracking (`present, uncommitted`) probes the whole directory | a clean `.config.yml` and `README.md` beside a modified task file is `present, uncommitted` |
| **a file the entry point links** (the agent guide's companions, above) | by following the entry point's links | `CLAUDE-ui.md`, linked from the guide's routing table |

With the primary present and the paired sibling found nowhere the tooling looks (a directory's named member is the table's own case), the row keeps the primary's
state and notes `<companion> absent` on it, never a separate `missing`: *Present → leave it* covers the pair.
**Never split such a row into two.** One concern would then report two states for one decision, and a conditional
marker would have to be copied to both and kept in sync, the restated-list defect at row granularity.

**Two things reach `unknown`, and only one of them is ignorance.**

| | **Evidence ran out** | **The rule ran out** |
|---|---|---|
| What happened | the survey could not find the fact | the survey found **every** relevant fact and the row still does not say which side they fall on |
| Who can resolve it | the **user**, in step 2's round | **nobody in this repo** — the row needs amending |
| What the report owes | the fact that was missing | the facts you *did* gather, and what the row fails to decide about them |

**They are the same state and different findings, which is why this is a reporting rule and not another
state.** The artifact's condition is identical in both — the survey cannot say — and a state describes the
artifact, not who can fix it. The list is states an agent picks exactly one from, and adding a
label that does not describe the artifact would make that branch worse while answering a question about
routing. `unknown` already requires naming what is missing; this only says that when the named-missing-thing
is **the row itself**, the finding goes somewhere else as well.

**A rule-ran-out `unknown` is a defect in the layer, and the layer is not the adopted repo's to fix.**
Report it to the user as a finding against these instructions — naming the row, the evidence gathered, and
the question the row leaves open — and **do not file it into the adopted repo's tracker**: [[adopt-project]]
§ 3b files defects belonging to *that* repo, and a row that cannot decide belongs upstream, exactly as
[[fix-next]] § *Fix at the right layer* sends a symptom here to the defect there. Sending it to step 2 alone
is the failure this rule exists to stop: the user answers, the run proceeds correctly, and the row stays
broken for the next repo with nothing anywhere recording why.

**You may only claim the second kind if you can say what you read.** A runner who stopped looking and a
runner who read everything both feel certain, and only one of them is entitled to blame the rule. So the
claim requires the gathered evidence *in the report*; without it the state is plain `unknown` and the round
asks. Measured: the runner that produced this distinction had grepped every config source and every
environment read in the repo before saying *"no fact is missing here… what is unsettled is the row's own
boundary, not my knowledge."* That is the bar — an enumeration, not a feeling.

**`present, uncommitted` says nothing about whose work it is.** The probe answers one question — *is all of
this in history?* — and every reason for *no* looks identical to it:

| Why the path is unlanded | What adoption should do |
|---|---|
| an earlier pass wrote it and stopped | land it — the state's whole purpose |
| **the user has work in progress** under a layer path | **nothing.** Not adoption's to commit |
| **another verb is mid-regeneration** — a dashboard, a spec body, a feature status | nothing, and landing half of it is worse than leaving it |

**So the state is kept and its *claim* is dropped.** The old remedy asserted *"the file is already right;
what is missing is the commit"* — true for the first row and **false** for the other two, which is why the
offer was wrong: the premise was. A drill runner put it exactly, having found seven modified files that were
none of them an adoption's leftovers: *"'the file is already right' is an assumption that does not hold for
someone's WIP, and 'offer it in the adoption commit' would sweep unrelated work into an adoption commit."*

**Three consequences, and the third is the one that bites.**

1. **One offer, itemised — not one question per path, and not one blind question for all of them.** The
   user is the only party who knows whose work it is, and they cannot answer a question that does not name
   what it would commit; equally, a queue of single questions is the interrogation the one-frontier-round
   rule exists to prevent. So: list the paths in a single offer and let the answer take a **subset**.
2. **Say what you cannot tell.** The report states that adoption cannot determine provenance, so a *yes* is
   the user's judgement rather than a confirmation of adoption's.
3. **A directory row lists its members individually.** This is where a wholesale offer does its damage:
   `tasks/` with one leftover from an old pass and one file the user is editing produces **one** row, and a
   single *yes* commits both. The probe already names members (that is what `--untracked-files=all` is for),
   so the offer follows the probe's granularity, not the row's.

**Self-attribution is evidence, never a licence.** Some artifacts say who wrote them — measured on a real
repo, a `.gitignore` block reading *"added by adopt-project 2026-08-18"* and a `.map.yml` header reading
*"Proposed by adopt-project 2026-08-18"*. Report that beside the path; it is exactly what lets a user answer
quickly. It does **not** authorise sweeping the file in unasked, because the same file may have been edited by
hand since, and nothing in the probe would show it.

**Rejected: restricting the state to artifacts this run created.** It reads as the clean fix and it destroys
the state's purpose — the whole case is a *previous* run's leftovers, which this run did not create. Also
rejected: diffing each file against what the fill *would* write, which needs the fill to have already run and
so cannot inform the decision that precedes it.

**Presence and shape, not content currency.** These states answer *does the artifact exist, and is
it in the shape its owner currently writes* — never *is its prose still true*. A README whose status
section describes the repo three releases ago is `present`: adoption does not fill it, does not
rewrite it, and at most notes the staleness as an aside in the report. The line between the two is
**who can settle it**: a schema delta is read back from the artifact's owner, which is what
`present, outdated` reports, while whether a paragraph still describes reality is a judgement about
content — a content audit, a different job with a different appetite for editing files the repo
owns.

**A count in evidence names where the count came from.** "148 test methods" read off a grep for
`[Fact]`/`[Theory]` is a different claim from 143 tests a runner actually discovered — both were
reported for the same repo, an hour apart. Either name the source ("148 `[Fact]`/`[Theory]`
attributes") or give no number; a bare count reads as verified.

**Never move a repo's files into the canonical layout.** The layer says what a project needs, not
where it must live. A repo that solved it differently has *solved it*.

**And a prescribed action is suppressed when the repo has already done it.** The sentence above covers a
repo that solved something *differently*; this covers one that solved it **already**. Where a row says
*offer X*, *stamp Y*, *append Z*, and the repo turns out to carry the thing that action would produce, the
action does not fire — and the **report says so**, because a silently suppressed offer is indistinguishable
from a step that was skipped.

**Measured four times across three repos, and every runner decided it alone.** A `README.md` already
carrying its lifecycle pointer, met by a row that says *offer to append one*. A `docs/BRIEF.md` carrying a
real dated verbatim ask, met by a section written entirely for the repo that has none — twice, in two
repos. Each runner suppressed correctly and each said the text did not license it: *"Nothing in the row says
the offer is suppressible."*

**Why suppression is the right default and not laziness.** Firing anyway produces the false-`missing` fill
this file calls the dangerous direction — a second "How we work" pointer beside the first, an `## Origin`
section announcing that no original ask exists **beside the original ask**. Both are worse than doing
nothing, and both are hard to undo once the user has said yes to a question that looked routine.

**The limit, so this is not a licence to skip work.** *Already satisfied* means the artifact carries what the
action would have produced — not that something nearby is close enough, and never that the row looks
tedious. When you cannot tell, the action fires: an unnecessary offer costs the user one *no*, and a
suppressed necessary one costs them the artifact.


## CI a repo cannot pass

**Never offer a workflow step the repo cannot pass today.** A repo with no tests yet gets a workflow whose test step is left out, and the offer says
so: `CI offered without a test step — no tests yet; add it with the first test`. **No tests yet** means the repo
holds no test file its runner would collect, whatever the test-harness row says: `missing`, wired this run, or
`present` because a runner is configured with nothing to run. A test runner that collects
nothing fails (`pytest` exits 5), so including the step would land a red gate on its first run. A repo with
nothing to build and no tests is `missing, not offered: nothing to run yet`, re-derived every run. **Nothing to
build** means the stack needs no compile or package step: an interpreted script with no manifest has none.

**Never offer CI to a repo whose build depends on paths outside itself.** Check before offering:
an MSBuild `Import` or `ProjectReference` that escapes the repo root, a `path =` dependency in
`Cargo.toml`, a `file:` dependency in `package.json`, an editable local install in a Python project.

**Resolve the path; do not count the dots.** A reference is only a problem if the resolved target
lands outside the repo root. `..\..\src\Foo\Foo.csproj` from `tests/Foo.Tests/` goes up two
levels and back down *inside* the repo — perfectly normal, and flagging it would skip CI on repos
that could run it fine. (Written down because counting `..` is the obvious implementation and it is
wrong — it over-reported on the first repo it met.)

**A variable in the path is not the test either — obtainability is.** Ask: *can the repo tell a runner
how to get the target?* A restore feed can; a developer's sibling checkout cannot. So an unresolvable
path blocks CI only when nothing in the repo would put the target on the runner:

| Target | Runner obtains it? | Blocks? |
|---|---|---|
| `$(NuGetPackageRoot)…` | yes — `dotnet restore`, which is the workflow's own first step | **no** |
| `$(MSBuildExtensionsPath*)`, `$(MSBuildThisFileDirectory)`, `$(MSBuildProjectDirectory)`, `$(MSBuildSDKsPath)` | yes — the SDK defines them | **no** |
| `$(SharedSrc)`, `%SOME_SRC%` — a sibling source tree named by an env var | no | **yes** |
| a relative path resolving outside the repo root | no | **yes** |

Judge an unfamiliar variable by the question, not by whether it appears above. **And never scan `obj/`
or `bin/`** — they are build output, not source manifests: `obj/*.nuget.g.props` is written *by* restore
and is full of `$(NuGetPackageRoot)` imports that mean nothing about isolation.

(Measured on `Symbio`, a real consumer: applying the old blanket clause over
`*.props`/`*.csproj`/`*.projitems`/`*.targets` gave **318** variable-rooted hits; excluding build output
and obtainable variables left **99**, every one of them the genuine `$(BirkoSrc)`. The 219 difference is
why this is spelled out. The false negative was measured too, and it is cheaper to trigger than it
looks: a plain `dotnet new console` plus **one** ordinary package reference
(`Microsoft.Extensions.Configuration.UserSecrets`) is enough — restore then writes an
`<Import Project="$(NuGetPackageRoot)…buildTransitive…props">` into `obj/`, and the old clause denied that
repo a workflow it would have passed. A *bare* console app with no packages does not trigger it, which is
exactly why eyeballing a trivial fixture would have missed this. That is the false negative on CI, the
direction this whole section exists to avoid.)

**Other ecosystems: unverified.** The `Cargo.toml` `path =`, `package.json` `file:` and editable-install
cases above are resolvable paths, so the obtainability test applies to them unchanged. Whether those
ecosystems have their own *obtainable-variable* equivalents has not been measured on a real repo — treat
it as unknown rather than assuming they do or don't.

When you find one, **skip the offer and say why** — name the dependency and what would have to
exist on a runner for the build to work. A workflow that is red on its first run and stays red is
worse than no workflow: a permanently-failing gate teaches people to ignore CI, and that habit
costs more than the missing gate.

This is the common case, not an edge case, wherever a team shares framework source through an
aggregator rather than a package feed. Observed in `Latent`, a clean .NET solution whose
`Latent.Birko.csproj` imports `$(BirkoSrc)\Birko.Helpers\Birko.Helpers.projitems` — source from a
sibling tree that a runner has no way to obtain.

Making such a repo CI-able is a distribution decision (publish the framework as packages, vendor
it, or check it out in the workflow), not something an adoption pass can settle. Report it as
**missing, not offered** with the offending dependency named, and move on.

**Re-run this check every time; do not remember its verdict.** The three acts come apart:

| Act | Every run? |
|---|---|
| Resolving the dependency paths again | **yes** — it is a manifest read, and it is the only thing that can notice the blocker was fixed |
| Re-opening the offer (*"shall I add a workflow?"*) | **no**, while a path still escapes the root |
| One line of status naming the offending dependency | **yes** — a status line is not a question, and silence would hide a real gap |

So a team that vendors the framework, publishes it, or deletes a dead mapping gets the CI offer back
on the next run without anyone recording anything. **Do not gate the re-offer on a task's state**: a
task can be closed while the dependency is still unresolved, and the manifest cannot be fooled that
way. Where a task does own the blocker, name it in the status line as information — never read it back.

## Ordering

Ground truth and the agent guide first (later steps read them), then **`docs/features/`**, then
`tasks init`, then every other fill, then `specs init` — the spec map wants the guide's architecture vocabulary,
and, for [[adopt-project]], `/tasks init` may need the task mode the guide records. [[new-project]] runs it the other way round: the guide's `{{TASK_MODE}}` comes from the mode `/tasks init` was run with (its step 4).

**`specs init` comes after the other fills** because its map must cover the files they create. The adopter hands it
the paths this run wrote (§ *The area map*'s exception in [[specs]]), since none of them is committed yet. Mapped
before them, the map would report the run's own files as drift on the first commit.

**Except the guide's `## Commands` section, which comes last.** Its token reads the build and test commands
(§ *Filling a seed section's tokens*), and the test harness ([[populate-tests]] `adopt`) and the CI stub are
fills that create them. Rendered with the rest of the guide, it says *None found* on the same run that goes on to
write `pytest.ini` and a workflow. So render it after every fill, from what the repo holds by then. **The Testing
subsection's `{{TEST_CONVENTION}}` waits with it**, for the same reason: a runner wired this run must be named. Both
are rendered after `specs init`, as the very last fill — that is [[adopt-project]]'s order. [[new-project]] runs no `specs init`, so it renders them, with the README's skeleton tokens, as its step 5's last bullet, after every step-5 fill.

**`docs/features/` before `tasks init`, not after**, because `tasks/README.md`'s content depends on it:
[[tasks]] `triage` renders a feature-aware slice and a drift callout **only when `docs/features/`
exists**, so a dashboard generated first is stale the moment the folder appears. `new-project` already
does this in bullet order; recording it here is what makes it true for the adoption path too, and stops a
later reordering from silently reintroducing it. (Where an ordering cannot be arranged — an artifact
created, landed or amended after its consumer — [[adopt-project]] § 3c re-runs the owning verb instead;
ordering is the cheaper guarantee, so prefer it.)

## Rule

**Never overwrite a file the repo already owns.** A conflict is reported in the run's report — [[adopt-project]]'s *left alone*, [[new-project]]'s closing checklist — as `conflict — <file>
exists; not written`, never resolved silently, and no question is put: resolving it is the user's, outside this run. An adoption that quietly rewrites someone's work is worse than one that
does nothing, because it destroys the thing it was meant to preserve.

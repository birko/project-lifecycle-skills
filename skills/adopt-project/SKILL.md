---
name: adopt-project
description: Bring an EXISTING repo onto the project lifecycle layer — survey what it already has, fill only what is missing, and report both. Use when the user says "adopt this repo", "adopt-project", "set up the lifecycle here", "add tasks/docs to this project", "init the skills in this repo", "we already have code, wire up the lifecycle", "rescan this project", "bring this repo up to date with the skills", "adoptuj projekt", "nastav lifecycle v tomto repe", "doplň chýbajúce časti", or points at a codebase that does not yet use these skills. Also the UPGRADE path — re-run it whenever the universal layer grows, to reconcile a repo that adopted an older version. That reconciles the layer's SHAPE — which artifacts exist and whether each is in the form its owner writes; it does NOT judge whether the prose inside a hand-written document is still current. Tech-agnostic. This is the brownfield counterpart to [[new-project]] (greenfield) — same layer, opposite starting point.
---

# adopt-project

The **brownfield front door**. [[new-project]] creates the universal layer for a repo that has
nothing; this reconciles a repo that already has code, history, and opinions of its own against
that same layer — see [LAYER.md](../new-project/LAYER.md), the single definition both skills work from.

**One skill covers both cases**, because they differ only in how much is missing:

- *"We have code and none of this."* — first adoption.
- *"We adopted this months ago and the layer has grown since."* — the same run, fewer gaps.

So it is **idempotent by design**: re-run it any time. Nothing is ever overwritten, and nothing the repo
already owns is changed unasked. An artifact the layer lacks is created, because creating it is what the
invocation asked for (step 3). *Idempotent* is not *read-only*: a repo with nothing **missing** can still have
an artifact landed (present on disk, never committed) or reconciled by its owner (present in an older
shape). A re-run that finds neither writes nothing of its own. The owner verbs it chains still regenerate their
generated files by their own rules (a dashboard's `_Generated …_` timestamp), and the report lists those under
*regenerated*, as the verb's write, never as an adoption change.

## What it does not do

It does not reimplement the shapes another verb owns. Where a row delegates, that verb creates or reconciles the
artifact; where a row does not, this skill writes what the row's cell says, in the shape the cell names.
[LAYER.md](../new-project/LAYER.md)'s **Owner** column names who owns each artifact ([[tasks]] `init`, [[specs]]
`init`, [[populate-tests]] `adopt` among them). Which rows adoption actually **delegates** to that owner is read off each
row's cell, never off this column (LAYER.md § *Delegation follows the row*), and the owners it delegates to are already
delta-based and safe to re-run. This skill decides *what is missing and in what order*, then delegates. Hand-rolling
those shapes here is how the two versions drift.

## Process

### Scoped runs

A **scoped run is supported**: a pre-flight before touching anything, a re-survey to see whether a blocker has
cleared, a read-only audit of a repo you will not write to. Take one when the request says so (*"survey only"*,
*"read-only"*, *"just tell me what's missing"*); any other request is a full run, as before. A scoped run executes
step 1, step 2's reading ([INFER.md](INFER.md)'s coverage judgement and proposals) without putting its round, and
step 4, writes nothing, and owes four things a full run does not:

- **A present row whose cell *delegates* to a verb is `present, owner not asked`** when this run did not invoke it
  ([LAYER.md](../new-project/LAYER.md) § *Delegation follows the row, not the artifact's appearance*, and its
  § *Detect what the repo has*); a regenerated index counts, since only the re-render shows whether it is stale: step 3's delegation is what answers, and it did not run. Never `present`, which claims
  currency nobody checked, and never `unknown`, which means an owner ran and gave no answer.
- **One line per step that did not run**, in step 4's report: `step 2's round not put — scoped run`, then
  `step <n> not run — scoped run` for each of steps 3, 3b and 3c. That line is the step's
  output. Where this page says a step's result must also appear in step 4 (step 2's stated skip of the inference
  round, the glossary candidates the `not applicable yet` bucket mentions), the line is what appears, so a scoped
  report is not defective by this page's own rules. **Step 3b's line covers the defects a full run would file,
  and they are still reported**: each keeps its line in step 4's *Defects found*, with `not filed — step 3b not run (scoped
  run)` where the task id would go, and no heading or line over them says *filed*. A defect step 1 found already
  tracked or declined keeps the line step 1 gave it, with the existing id. Step 1's instruction to file
  per step 3b is a full run's. Measured on TASK-421: two runners copied it into a heading (*"filed under step
  3b"*), then said *no task id* further down, so a reader who stopped at the heading took an untracked defect
  for a tracked one.
- **Every question step 2 would have put is still reported, marked unasked**: an `unknown` row's question, an
  outstanding declaration's question, any inference proposal step 2 would make, and step 2's fill item with its
  lettered changes (the `.gitignore` lines among them), under `asked by a full run, not this one:`, each in the words step 2 would use.
  A scoped run that drops them reports a repo as settled where a full run would have stopped to ask.
- **"Nothing missing", never "complete"**, while any row reads `present, owner not asked`. With any other count
  step 1's verdict line names (missing, unknown, outdated, undeclared, uncommitted) above zero, say `not complete: …`
  with the same counts. A full run on the same repo then asks those owners and settles them, and the two reports
  agree on every other row.

**A run that stops after the round is not a scoped run, and is reported its own way.** Where step 2's round was put
but step 3 does not run (the git-root question unanswered, or its option (c)), print `step 3 not run — <reason>`,
`step 3b not run — <reason>` and `step 3c not run — <reason>`, and give the verdict as a scoped run does. Report the
round's other answers under their items, marked `answered — not applied, step 3 did not run`. *Scoped run* stays the
word for a run that never puts the round.


### 1. Survey — read before writing anything

Walk [LAYER.md](../new-project/LAYER.md) and classify every artifact by the states its
§ *Detect what the repo has* defines — that section is the definition and carries the evidence to
check per row. The states are deliberately **not** listed here: the list grows whenever a real repo
turns up a condition it could not express (it has grown twice already), and a copy here goes wrong
silently the next time, with nothing to signal it.

**Pick each state from that section's table, never from a rule restated here.** Its *suppresses* and *claim it
only where* columns are what this run obeys: they settle when a doubt is reported rather than read as an absence,
when a thin artifact is still present, and how a **(lazy)** or **(conditional)** row's absence reads. The rows
carry their own markers and conditions, so read those off the row too. What this skill adds is how a row it hands
to an owner verb reads before that verb answers:

- **From outside you cannot see a version.** An artifact another skill owns may be present in an
  older shape than the layer now expects — a config written before a field existed looks complete
  from the outside. Where the artifact's row **delegates** to a verb (its cell asks adoption to run it, LAYER.md § *Delegation follows
  the row*), step 3's delegation is what answers, so
  leave the version question to it rather than guessing here. In a full run's table such a row reads `present — <verb>
  answers in step 3`, and the report carries what it answered (on a scoped run, which reaches no step 3, the row is
  `present, owner not asked`, per § *Scoped runs*). **Every missing row whose cell delegates to a verb that creates it, wholly or in part** (`docs/specs/.map.yml` by
  `/specs init`, and any other delegating row whose verb writes the artifact, one that scaffolds it included) reads
  `missing — <verb> creates it in step 3` in the same table, naming the part when the verb writes only part of it
  (`missing — /feature status creates its index in step 3`, the folder being this run's own write). In the report the
  part this run writes is *created* and the part the verb renders keeps the verb's own outcome, so a new `docs/features/`
  reads the folder *created* and its index *regenerated*, the outcome that row always has.
  The report carries every other verb's outcome the same way. On a re-run the dated wording below comes first and
  this clause follows it after `; `, as a `not offered` reason does; where no verb owns the shape,
  the artifact is `present` with its gap named, [LAYER.md](../new-project/LAYER.md)'s `present, outdated` guard, and that
  is the whole answer (see its § *Delegation follows the row, not the artifact's appearance*).
  - **This does not defer a declaration the row names.** *Is field X in file Y* is a grep, not a
    version judgement, and this step owns it — see [LAYER.md](../new-project/LAYER.md) § *A named
    declaration is not a version*. Deferring it is how `integration:` ended up with no owner: step 2
    was told to ask for it, step 1 was read as forbidden to look, so the question migrated into the
    fill or was guessed from `git log` afterwards.
**Resolve these before the table prints, not after** — the conditional rows cannot be stated without them, so detecting them late means printing `unknown` on every run and calling it a survey.
Detect the stack (manifests, source layout); **what the repo's components do** — whether anything listens,
is deployed, requires an environment variable to run, or ships as a package, which is what the conditional rows actually ask;
**read a declared kind off the agent guide where the repo states one**, and fall back on
[LAYER.md](../new-project/LAYER.md) § *Conditional rows*' signals only where nothing declares it; **the
licensing posture** (a README licence line, a manifest `license:` field, an SPDX header) — a different
question from the kind, and the one the `LICENSE` row turns on; whether a
test runner already works, whether a git remote exists, whether the repo is captured by an
ancestor git repo (and, if so, whether `docs/BRIEF.md` § Origin records that ancestor as the intended root: step 2's
*Git root* item), and whether anything the layer owns is on disk but **not yet in history** — the
signature of an earlier pass that wrote and never committed. *Untracked is only half of that*, and
the staged half is the easier one to miss, so read the probe and its rule off
[LAYER.md](../new-project/LAYER.md) § *Detect what the repo has* (the `present, uncommitted` state)
rather than restating either here. Last, **for every present artifact whose row names a declaration its
owner needs, probe whether the file actually carries it** — read the declaration off the row, not off a
list here. An outstanding one is a choice nobody has made, so it is step 2's to ask; a carried one is
settled and must not be asked again, which is the half a blind round gets wrong. **It is not a new
survey state**: report it on the row it belongs to as `present`, with the outstanding declaration named
as the gap, exactly as [LAYER.md](../new-project/LAYER.md)'s `present, outdated` guard reports a thin artifact. A row of its own would say the artifact is
missing something structural, when what is missing is an answer.

**Print the survey as a table before anything is written.** The user sees the whole picture first.

**Head the table with what kind of run this is — a property of the run, never a row.** Read it off
`docs/BRIEF.md`, which the survey visits anyway, by *opening* it rather than checking it exists:

| `docs/BRIEF.md` | Line above the table |
|---|---|
| carries an `## Origin` section stamping an adoption date | `run: re-run — this repo was adopted <date> (docs/BRIEF.md § Origin)` |
| exists with no `## Origin` stamp | `run: cannot tell whether this repo was adopted before — docs/BRIEF.md has no § Origin stamp` |
| is absent | `run: cannot tell whether this repo was adopted before — no docs/BRIEF.md` |

**Never assume a first adoption.** A repo scaffolded by [[new-project]] carries a verbatim brief and no stamp, and a
repo whose brief was deleted looks new; both read as `cannot tell`, which is the honest answer.
**It changes how a `missing` row reads.** On a re-run, write each one as
`missing — this repo was adopted <date>, so the layer gained it since or it was removed`, because a reader handed a
table of bare `missing` rows reads a young repo being onboarded, not a mature one that drifted or a layer that grew.
Under `cannot tell`, a `missing` row stays plain `missing`. **`missing, not offered` takes the same wording**, with its
reason after it (`missing, not offered — this repo was adopted <date>, …; <reason>`): the artifact is just as absent,
and the reason says why nothing is offered.

**That is a barrier on *writes*, not the end of the run** — and it has to be said, because "stop" reads as
both. A drill runner obeyed the earlier wording, nearly ended its run at the table with three real defects
listed and unfiled, and recovered only by reading later paragraphs: *"a literal reading of 'stop' would
have ended this run at the table … which is the exact untracked outcome § 3b exists to prevent."* Steps 2
and 3 follow; when the run may genuinely finish is settled below and at step 3b, not here.

**Facts step 1 detected that are no row go in one `Detected:` block directly beneath the table**: the stack,
each component and its run mode, the declared kind, the licensing posture, the git remote, an ancestor repo, a family's
evidence (the other git repos beside this one, or none), and whether anything the
layer owns is uncommitted. One line each, so a reader can check the evidence a row's state rests on without
re-running the probes.

**A defect the survey turns up does not belong in that table.** It is not a layer row, and the user
needs to see it before deciding anything about the fill. List defects beneath the `Detected:` block and file them
per step 3b, or on a scoped run as § *Scoped runs* says — **including when the table comes back complete**, which does not end the run if a defect
is outstanding.

**Before listing a defect, search the repo's own `tasks/` for a task that already covers it.** Judge by meaning,
the way [[tasks]] `audit`'s duplicate rule reads a pair: the path, file or mechanism the task names, never a title
match alone. It is a read, so a scoped run does it too. Three outcomes, the ones [[improve-architecture]] reads a
candidate against (`/tasks intake` step 3 has the open and done rows):

| The covering task is | The defect's line reads | Filed by step 3b? |
|---|---|---|
| open (any status but `done` and `cancelled`) | `already tracked: TASK-NNN` | no |
| `cancelled` | `declined: TASK-NNN`, with that task's reason | no |
| `done` | `recurs after TASK-NNN`: the fix did not hold, so this is a regression | yes, as a new task |

No covering task → the defect is new, and step 3b files it. Skipping the search reports a known defect as new,
and step 3b then offers a fix nobody has checked against the existing task. Measured on BardStudio: the run offered,
and was told to apply, the exact fix the open `TASK-027` had ruled out pending a decision (TASK-426).

**A repo can only be called complete once the owners have spoken.** Finishing at the survey is right
when nothing is left to ask — but *present* is not *current*, and for any row whose column names a
verb to delegate to, the survey has not established completeness; only that verb can. So a
"complete" table is the end of the run only when **no row names a verb to delegate to, or every such
verb has already answered**. A scoped run cannot meet that, so it reports *nothing missing* (§ *Scoped runs*). Otherwise continue: step 3's delegations are the rest of the survey, not
extra work beyond it. (Skipping them on a repo whose artifacts are all present is how `Presenter`
kept a `tasks/.config.yml` with no `integration:` field through a full pass that reported it
complete.)

**Every run ends its report with one verdict line**: `complete`; `nothing missing` (a scoped run with owners not
asked); or `not complete: <n> missing, <n> unknown, <n> outdated, <n> undeclared, <n> uncommitted, <n> owner not
asked`, listing only the counts that are not zero. It counts rows, and for *uncommitted* the paths offered for
landing and not landed. *Outdated* is a row left `present, outdated`; *undeclared* is a named declaration still
outstanding after the round (a dated declination counts as settled, and so does a `workspace:` not asked under
`single-branch`). A row both outdated and uncommitted counts in each. **It counts the rows as this run leaves them**, after step 3's fills, never the survey's states: a row filled
this run is no longer missing, and the verdict says whether the layer is complete now. A `missing, not offered` row
counts under *missing*: the artifact is still absent, whatever the reason. A full run uses the same line as a scoped one, so two reports on one repo can be compared.

### 2. Infer the conventions, then confirm them

This is the step that makes adoption worth doing. The repo has already answered most convention
questions in its own source — read the answers out and put them to the user **with the evidence
that suggested them**. See [INFER.md](INFER.md) for what to read per subsection, how to tell a
convention from an accident, and how to collect glossary candidates.

**The *proposals* are scoped to what the guide does not already answer, and may be skipped entirely** —
`INFER.md` § *When the rulebook already answers it* owns the conditions. A repo whose rulebook
already exceeds the layer gets no proposals, because proposals there dilute a finished guide rather
than filling a gap.

**That skip reaches the proposals and nothing else.** This step carries two kinds of item and only one
of them is the coverage judgement's to silence:

| | Proposals | Declarations |
|---|---|---|
| What they are | conventions inferred from the repo's own source | facts that are **choices**, not observations — listed below |
| Skipped by a dense rulebook? | **yes** — the guide already answers | **never.** No amount of rulebook density answers a question the repo was never asked |
| Where the gap is found | `INFER.md` § *What to read, per subsection* | **step 1's declaration probe** |

So a repo whose rulebook covers every subsection **and** whose `tasks/.config.yml` predates
`integration:` still gets exactly one round, carrying that one question. Announcing the proposal skip
and then opening a round for an outstanding declaration is not a contradiction — they are different
items, and `INFER.md` says so at its own § *When the rulebook already answers it*.

**Say when you skip, and name what covered it** — in this step's own output, and again in step 4's
report, which is the part that outlives the conversation. Not in the survey table: coverage is judged
here, after that table has printed. A silent skip is indistinguishable from a skill that forgot the
step, and the user cannot ask for a round they never knew was declined.

Two rules govern it: **propose, never assert** — an unconfirmed inference is dropped, not written
as a guess — and **show the evidence**, so the user can disagree specifically rather than
rubber-stamp.

Alongside the inferences, a few facts are choices rather than observations — **this is the declaration
list the table above points at**: task-tracking mode (local / hybrid), the integration model
(`pr-per-task` / `single-branch`), the task workspace ([[tasks]] `init`'s workspace question, put verbatim with its skip rule; **not** its
root question, on this pass or any re-run — a follow-up would break the one-round rule, and `pick` asks
the root when the first task needs it, so a `workspace: worktree` with no root is a settled state here,
never an outstanding one),
whether the canonical guide is `CLAUDE.md` or `AGENTS.md` + bridge,
and the license posture. Which of them are outstanding is **step 1's answer, not a fresh judgement
here**: for a choice about an artifact the survey found missing, the missing row is the whole trigger;
for one that lives *inside* a present artifact — today `integration:`, `workspace:` and, on evidence of a family,
`siblings.root`, and their row in [LAYER.md](../new-project/LAYER.md) is what names them — the declaration probe is.

Ask the choice an artifact the survey found **missing** needs (which guide file), never
whether to create it, or about **a declaration step 1 reported
outstanding** — a repo that already has a guide is not asked which guide it wants, but a repo whose
`tasks/.config.yml` predates the `integration:` field *is* asked for it, because nothing in the repo
answers and the alternative is guessing from `git log`. **Step 1 is what establishes which of the two
that repo is**, so this step never asks blindly and never re-asks a declaration the file already
carries or records as declined ([LAYER.md](../new-project/LAYER.md) § *A named declaration is not a version*). An answer of "no opinion" passes `integration=declined`; an integration question put and left unanswered passes
`integration=unanswered`, so `init` reports it unresolved without asking. Pass the answers to the owning verb (`/tasks init` takes `mode=`, `integration=`, `workspace=`, `worktree-root=`, `siblings-root=`, `repo=` and `project=`) so
nobody is asked twice — and pass them **from here**, so the question stays in this round instead of
surfacing inside step 3's delegation, which is the one-round rule below breaking by another route.

Put the inferences and the choices in **one frontier round** ([[grill-me]]'s shape), not a queue of
single questions. A 15-rule proposal asked one at a time becomes an interrogation, and the answers
stop being considered somewhere around round six.

**The fill offers join that round as one item.** Every offer that step 1 can foresee goes in: each change to
a file the repo already owns, and each offer a row's cell makes about a file this run creates. Today these are:
- a guide section to append;
- the README pointer;
- `.gitignore` lines;
- the brief's `## Origin` stamp or `## Amendments` heading;
- the paths of a `present, uncommitted` row to land;
- any other offer a [LAYER.md](../new-project/LAYER.md) row's cell makes, such as the CI workflow or a
  changelog backfill.

Put them as a single itemised question:

> **Shall I make any of these changes?**
> a) <the change, and the file it changes>
> b) …

It counts as **one** question toward [[grill-me]]'s limit of five, so the fills never push an inference
or a declaration out of the round. **No answer, or nobody to ask:** make none of them, and report each
under *left alone* as `offered, unanswered`. A change to someone's own file is never made by default.

**When the open items exceed the round's five, there is still one round.** Ask first the items the most others wait
on ([[grill-me]]'s order), and report the rest `not asked — over the round's five; asked next run`. Never open a
second round for them.

**The setup questions do not count toward the five.** These are the declarations listed above (task mode,
integration model, task workspace, guide file, licence posture), plus the git root question below. Each is fixed-choice, and each has a stated no-answer outcome that
records nobody chose it, so they go in as one short block that [[grill-me]]'s limit does not cover. The licence question is one
of them even when it reaches the round through the `LICENSE` row's `unknown`. The limit
protects attention for open questions: inference proposals, `unknown` rows and the fill item, which share the
five. A first adoption of a bare repo needs every declaration at once, so counting them would push the fills out
or split the setup over two rounds, the interrogation this round exists to prevent.

Their words, so no run composes its own:
- **Task mode**, only when `tasks/.config.yml` is absent: [[tasks]] `new`'s mode-detection question, verbatim, with its suggestion. No answer: `/tasks init`
  writes `mode: local` marked as defaulted. Pass `mode=unanswered` when it went unanswered, so `init` does not ask again.
  Its follow-up goes in the same block, put conditionally, verbatim from [[tasks]] `new` § *Mode detection flow*:

  > **If you chose hybrid (github):** **Which GitHub repository should issues sync to?** (`owner/name` — `<parsed default>`)

  No answer: take the parsed default when there is one; with no remote and no answer, `mode=local`, reported with
  the reason. Pass the result as `repo=`.

  > **If you chose hybrid (jira):** **Which Jira project key should issues be created under?** (e.g. `SUP`)

  No answer: `mode=local`, no `project=`, and the key reported unresolved. Pass the answer as `project=`.
- **Integration and workspace:** [[tasks]] `init`'s questions, verbatim, with workspace conditional (below).
- **Family root**, only when step 1 found a family's evidence and no declaration or declination (the `tasks/` row in
  [LAYER.md](../new-project/LAYER.md)), where `<parent>` is the folder holding this repo's git root:

  > **`<parent>` holds other git repos. Is it part of a family of related repos? If so, which folder is the family root?**
  > · **yes, `<parent>`** · **yes, another folder:** a path · **no — this repo stands alone**

  **yes** → pass `siblings-root=<the folder, relative to this repo's root>`; **no** → `siblings-root=declined`, which
  writes the dated declination marker so the question is not put again; **no answer, or nobody to ask** →
  `siblings-root=unanswered`: nothing is written, and the row reports `siblings.root undeclared`. A family root is
  never guessed from the folder layout, and an unasked repo stays standalone, which is a defined state (STORY-009).
- **Guide file**, only when the guide is missing:

  > **Which file should hold this repo's agent guide?** · **CLAUDE.md** — read by Claude Code. · **AGENTS.md**, with
  > a one-line `CLAUDE.md` that imports it — for a repo other agent tools also work in.

  No answer: `CLAUDE.md`, reported as `guide file: CLAUDE.md — the default; nobody chose it`.
- **Licence**, only when the `LICENSE` row is `unknown`:

  > **What licence is this repo under?** · **MIT** · **Apache-2.0** · **proprietary** — all rights reserved · **none**

  No answer: write nothing, and the row stays `unknown`. A licence is a legal statement, never a default.

  An answer adds letters to the fill item, put conditionally: `If you answered the licence question:` → `append to
  README.md: ## License — <MIT | Apache-2.0 | Proprietary — all rights reserved | No licence granted>`; and for MIT
  or Apache-2.0 a second letter → `write LICENSE: the <MIT | Apache-2.0> text, copyright <year> <holder>`, the holder
  taken from the manifest's author field, else `git config user.name`, and shown in the letter so the user sees what
  would be written. When both are empty, no `LICENSE` letter is offered, reported `LICENSE not written — no copyright
  holder`. A letter left unanswered writes nothing, reported `licence: <answer> — stated this run, not
  recorded; asked again next run`; a proprietary or none answer whose README letter goes unanswered leaves the row
  `unknown` this run. Once the README line is written, the next survey reads the posture off it (the row's first
  evidence) and does not ask. Outcomes: proprietary or none recorded → `not applicable`; MIT or Apache-2.0 with
  `LICENSE` written → `present (created)`; with the `LICENSE` letter declined → `missing`, reported.

  **A `missing` row asks nothing**: the survey found an open posture and no file, so it goes straight to the fill
  item's `LICENSE` letter. That letter supplies only the MIT and Apache-2.0 texts. Any other open licence gets the README line's
  letter only, where the README does not already state it, and the row stays `missing`, reported `LICENSE: <licence> — text not supplied by adoption; add it by hand`.
- **Git root**, only when step 1 found the directory untracked, or captured by an ancestor repo that no current
  `Git root:` line in `docs/BRIEF.md` § Origin records (below). Only the user knows
  whether an ancestor is intended, so surface the resolved root rather than assuming. Captured by an ancestor —
  [[new-project]] step 6's question with its options (a) and (b). (c) and (d) are adoption's own, and split
  new-project's *leave as-is* in two, because adoption has to know where its writes go: to the ancestor (c), or here,
  inside the ancestor's repo (d). A monorepo whose layer lives in a subfolder is the (d) case, and before (d) existed
  none of the options fitted it (TASK-420):

  > **git already tracks this via `<ancestor>` — is that the intended repo root?** · **(a)** give the project its own
  > repo (`git init <project-dir>` — becomes nested inside the ancestor) · **(b)** the ancestor is an accidental repo
  > over a folder of sibling checkouts → offer to verify it's empty (`rev-list --all --count` = 0, no `remote -v`, no
  > `ls-files`) and remove its stray `.git` so each project tracks itself · **(c)** stop here; run `/adopt-project`
  > from `<ancestor>` · **(d)** the ancestor is the intended root (a monorepo); adopt this folder inside it

  (a) is carried out before step 3; (b) too, but only after its own confirmation, as [[new-project]] words it.
  (c) → nothing is written, and the report prints the survey and `stopped — adopt from <ancestor>`.
  (d) → step 3 writes the layer into this folder, and every commit this run makes (the landing, the adoption commit)
  is made at the ancestor's toplevel, staging only paths under this folder (`git add -- <paths>`, then
  `git commit --only -- <paths>`). Nothing outside the folder is touched. The porcelain probe then reads paths under
  this folder at that toplevel, so `present, uncommitted` applies as usual ([LAYER.md](../new-project/LAYER.md)
  § *Detect what the repo has* names the carve-out). The answer is **recorded**, because nothing in the repo determines
  it: the same `.git` layout fits an accidental ancestor and a deliberate monorepo. Step 3 writes it into this folder's
  `docs/BRIEF.md` § Origin as `Git root: <ancestor> — the intended monorepo root; this folder is adopted inside it
  (answered <date>).` (the brief row in [LAYER.md](../new-project/LAYER.md) says where). **On a later run, step 1 reads
  that line**: while `git rev-parse --show-toplevel` still resolves to the recorded ancestor, the question is not put
  and the `Detected:` block reads `git root: <ancestor> — recorded in docs/BRIEF.md § Origin`. A toplevel that no
  longer matches the line makes the record stale, and the question is put again.

  Untracked, no ancestor:

  > **Track this project with git?** · **Yes** · **No**

  **Yes** → `git init` before step 3. **No** → the run goes on without git: no landing commit and no adoption commit
  offer, while `/tasks init` and the other fills work on a non-git project as they are; reported `git: declined — not
  tracked`.

  **No answer to either question, or nobody to ask:** step 3 does not run and nothing is written, reported
  `step 3 not run — <git init offered, unanswered | ancestor repo <ancestor> unconfirmed>` (§ *Scoped runs*, *a run
  that stops after the round*).

**A question or letter that depends on another answer in the same round is put conditionally** (`If you answered Yes
to <n>:`). That covers the workspace question, the licence letters, a `Dockerfile` or `.env.example` letter whose
`unknown` row the round may settle Yes, and the `!.env.example` negation with it. A settled Yes offers the artifact,
never creates it unasked; an `.env.example` holds the variable names the code reads, with blank values. The workspace
question is needed when integration is asked too, because [[tasks]] `init` skips workspace under `single-branch`:
prefix it `If you chose pr-per-task:`. Use its answer only when integration ends up `pr-per-task`, answered now or already
declared. Otherwise write nothing for it, and report `workspace undeclared — tasks work in place (not asked:
single-branch)`, or `(integration unanswered)`. **That is the one line for the fact**: it is [[tasks]] `init`'s own
wording, so the report prints it once, never beside a second wording of the same skip.

**Three kinds of question are not this round's, and each is stated rather than left to the run:**
- **Creating an artifact the survey found missing is not an offer.** Running `/adopt-project` asked for
  the layer, and a new file touches nothing the user wrote. Where the row's cell says to create it, create
  it (step 3), report it as *created*, and leave committing to the adoption commit offer. **The row's cell
  still decides what happens:** a cell that says *offer* stays an offer, in the item above, and a cell that
  says *leave it* or *report* (`docs/architecture.md`) is left and reported, never created.
- **The adoption commit offer is the run's closing question, after the report**, never in this round. It is
  about what this run wrote, which does not exist yet when the round is put:

  > **Shall I commit what this adoption wrote and changed as one commit? <the files>**

  No answer, or nobody to ask: commit nothing, and end the report with `adoption commit: offered,
  unanswered — nothing committed`.
- **A question a delegated verb puts itself is asked at that delegation**, after this round. That is
  every question the delegated verb's own file puts, in its wording, taking its own no-answer outcome when
  nobody answers (for example [[specs]] `init`'s blessing, whose outcome is the map written `unverified`).
  Such a question cannot exist before the verb has run. A question this round put and got no answer to is
  not put again at the delegation; the verb takes its own no-answer path. This is the one exception to
  the round, and it is narrow: a **declaration** an owner needs is still passed from here (above), never
  left for its verb to ask. An offer that turns up only inside a delegation is not asked late either. Report it
  under *left alone* as `offered, not asked — found after the round`. **Foresee what you can:** when step 1 knows the
  runner, whether it found the test harness missing (the runner this run will wire) or present (the runner already
  there), that runner's output directories (`.pytest_cache/`, `coverage/`) that the repo's `.gitignore` does not
  cover are foreseeable, so they join the fill item's `.gitignore` letter. `populate-tests` `adopt` then names the
  same miss on an existing harness, and the report points at the letter rather than offering the line twice. Only a line step 1 could not predict, such as one
  for a runner chosen on a stack step 1 left undetermined, is the late case.

### 3. Fill the gaps, in dependency order

Follow [LAYER.md](../new-project/LAYER.md) § *Ordering* — later steps read what earlier ones write,
so the sequence belongs to the inventory rather than being restated here. For each artifact follow
its **"already present?"** column in the same file.

The rules that bind the whole step:

- **Never overwrite a file the repo already owns.** Report it under *left alone* as `conflict — <file> exists; not
  written`; resolving it is the user's, outside this run. No question is put.
- **Hand `/specs init` the paths this run created**, all of them untracked (a tracked file this run changed is
  already in its scan), so its scan covers the repo the adoption
  commit will make. [LAYER.md](../new-project/LAYER.md) § *Ordering* puts it after the other fills so the list is complete.
- **A verb this step chains writes nothing into another file the repo owns.** Its own artifact is its to write.
  Lines it would add elsewhere come back as an offer and are reported with that file's row, under the same
  consent rule as every other amendment. Today the case is [[populate-tests]] `adopt`'s `.gitignore` entries for
  the runner's output. Writing them would make a delegation the one path that amends a user's file unasked.
- **A missing guide section is offered, not appended** — [LAYER.md](../new-project/LAYER.md)'s agent-guide row
  owns the offer and its no-answer outcome.
- **A row's action does not fire when the repo already carries what it would produce** — and the report says it was suppressed and why. See [LAYER.md](../new-project/LAYER.md) § *A prescribed action is suppressed when the repo has already done it*. Where you cannot tell, it fires: an unnecessary offer costs one *no*, a suppressed necessary one costs the artifact.
- **A seed section this run adds to the guide is rendered, never copied raw.** Fill each `{{…}}` from the
  adopter's column of [LAYER.md](../new-project/LAYER.md) § *Filling a seed section's tokens*, write its
  no-source outcome where the repo holds no evidence, and delete the hint comment beneath it. Then grep **the sections
  you added** for `{{`, never the rest of the guide, whose own `{{` is the repo's content: a hit is a
  defect, fixed before the report. An adopted repo already has code, so a token
  left raw here had a real source and nobody read it.
- **Never reconstruct `docs/BRIEF.md`** from an existing README. Stamp the adoption instead (created, or offered when the brief exists; see [LAYER.md](../new-project/LAYER.md) § The adopted-repo brief).
- **An `unknown` row is not filled — ask instead**, the fill its row in [LAYER.md](../new-project/LAYER.md)'s state
  table suppresses. The survey never established that artifact was
  absent, so writing it is a guess aimed at the user's own files: the false-missing defect with one
  extra step.
- **Never skip a delegation because the artifact looks right.** Presence decides whether to
  *create*, never whether to *delegate*, and the owner is the only thing that knows its own current
  shape. Skipping one is how `Presenter` kept a `tasks/.config.yml` with no `integration:` field
  through a full adoption pass.
- **Report the outcome the owner reported, not the state you found.** The survey may have recorded
  `present, outdated`; what the report says is what happened to it. Map the verb's answer: *already
  current* → `present`; *brought up to date* → **`amended`**, naming what the owner added — the file
  is current now, so calling it `outdated` states the opposite of the truth, and it is the repo's own
  file that changed, which is precisely what `amended` exists to surface; *created* → created. A row
  stays `present, outdated` only when the reconciliation was **declined or impossible**. Only a verb
  that **cannot answer** — it declined to look, or cannot tell an old shape from a current one —
  leaves the row `unknown`, with that verb named as the reason. Never upgrade silence into a clean
  bill of health, and never downgrade a real reconciliation into "I could not tell".
  - **An `unknown` that came from a verb's silence is report-only** — it is *not* subject to the
    ask-to-fill rule above. The artifact is sitting right there; asking whether to create it is
    absurd, and the honest output is "present, and `<verb>` could not tell me whether it is
    current".
- **A `present, uncommitted` row is landed, not rewritten.** What is missing is the commit, not the
  content. The offer is its letter in step 2's fill item, and a yes consents to committing exactly the paths that
  letter names. Land them as their own commit, on the checked-out branch (the one the adoption commit goes to), at the start of this step, before any fill, delegation or 3c re-run,
  with the message `adopt-project: land <n> paths an earlier pass left uncommitted`. Unanswered → land nothing, and
  report the paths `offered, unanswered`. Landed paths are tracked, so `/specs init`'s scan sees them. Rewriting it discards an earlier pass's work
  to produce, at best, the same bytes.
  - **One itemised offer — the paths listed, a subset acceptable — and say you cannot tell whose work it is.** The probe
    answers *is all of this in history?* and nothing more — an earlier pass's leftovers, the user's work
    in progress, and another verb's half-finished regeneration are indistinguishable to it, so a
    wholesale *shall I land these?* asks the user to consent to a set they cannot see. **A directory row
    lists its members**, because that is where the damage happens: one leftover plus one file the user is
    editing is a single row, and a single yes commits both. [LAYER.md](../new-project/LAYER.md)
    § *`present, uncommitted` says nothing about whose work it is* owns the rule; this is the pointer.
  - **Order the landing before any re-run that would rewrite the same file — step 3c's included.**
    3c derives its set from what this run *touched*, not from survey rows, so it never passes this
    bullet and will otherwise regenerate a file whose only copy is on disk. A landing is itself a touch,
    so it can put a file into 3c's set, and the regeneration still comes after the landing. The order is the whole
    difference between reversible and not: landed-then-overwritten is a `git revert` away,
    overwritten-then-landed is gone with nothing to restore from. Land first even when the
    regeneration looks certain to be a no-op — *"it'll be a no-op"* is precisely the reasoning that
    skips the cheap irreversible step.
- **A defect that blocks a delegation is handled at that delegation**, not deferred to the end — a
  broken build stops [[populate-tests]] `adopt` from wiring anything. Step 3b owns the rule and what
  the report then owes.

### 3b. Defects found along the way

Adoption reads a whole unfamiliar codebase, which makes it the highest-yield finder of defects that
have nothing to do with the layer: a path aimed at a directory that moved, a build broken by a
reference nothing declares, a script that cannot have run in months. [[tasks]] § *Findings become
tasks, or they evaporate* governs these, and it governs them **whatever the user decides about
fixing**.

**A defect step 1 read as `already tracked` or `declined` is not this step's.** File nothing and put no fix
question: the existing task owns the defect's scope and any decision still open on it, so a fix offered here can
authorise a change that task has ruled out. Report it under its id. Only a new defect, or one marked `recurs after`,
goes on below.

**Filing is not the same decision as fixing.** Offer the fix; the user decides that. The task is not
theirs to decline. Put this question:

> **<defect, path>. Shall I fix it now? The task is filed either way.** · **fix it now** · **not now**

| The user says | What the run produces |
|---|---|
| *fix it now* | the task **first**, then the fix as that task's work: file it through `/tasks new` at `todo`, `/tasks pick` it, make the fix, and `/tasks close` it, so its Outcome records what changed and how the fix was verified |
| *not now* / *never* | the task, and that is the whole outcome; a defect nobody plans to fix still costs the next reader a rediscovery |
| *no answer* / *nobody to ask* | the task only, reported `fix offered, unanswered` |

**File before fixing, always.** The task-first rule ([[tasks]] § *Lifecycle*: never author a task after the code is done
and drop it into `verify` with its boxes pre-ticked) binds adoption too. Fixing first left a fixed defect with no verb
that could file it, since `/tasks new` writes only `todo`, so runs hand-wrote task files that skipped the id scan, the
parent rollup and the dashboard (TASK-423). Filing first needs no new path: the fix runs through `pick` and `close` like
any other task, under the integration model the round just settled. Its staging names the fix's own files, so the
adoption's uncommitted fills stay out of it and land in the adoption commit.

There is no third outcome. **"Fixed, mentioned in the report, untracked" is the failure this section
exists to stop** — measured: an adoption run found two real defects in a consumer repo, fixed both,
verified them against a passing suite, said out loud that it would rather file them than fix them
silently, and filed nothing. What it handed back was a repo that now had a rulebook and a lifecycle,
so the next agent to read it will take anything untracked as something that was never wrong.

**Two orderings apply, and they are not the same ordering.**

1. **Fixing** — the layer fill is what adoption is *for*, so a found defect never displaces it:
   finish step 3, then deal with defects. **Unless the defect blocks the fill** — a repo whose build
   is broken cannot have [[populate-tests]] `adopt` wire a runner — in which case handle it at the
   delegation it blocks, and say in the report why it jumped the queue. It is still filed first: `/tasks init` runs
   before every fill a defect can block ([LAYER.md](../new-project/LAYER.md) § *Ordering*), so the tree is there.
2. **Filing** — a task needs a `tasks/` tree to land in, and `/tasks init` runs *inside* step 3 (see
   [LAYER.md](../new-project/LAYER.md) § *Ordering*). So filing always follows that delegation, and fixing
   always follows filing. A defect found while surveying a repo with no `tasks/` yet is
   **reported at step 1 and filed later in the same run** — never dropped for want of somewhere to
   put it.
   - **A found defect suspends step 1's complete-table exit.** That exit assumes the only thing left
     undone was the fill; a defect is not layer work, so it outlives a complete layer. On an
     already-adopted repo `tasks/` is already there, so the task is filed straight away — and the run
     still owes step 4's *Defects found* section. Ending at the survey table with a defect listed
     under it and no id is the untracked outcome arriving by a second route.

**File through the owning verb, never by hand — and into the adopted repo's tracker.** The defect
belongs to that repo, so the task lands in *its* `tasks/`, never the caller's: use `/tasks new` there.

**One defect is not that repo's, and must not be filed there: a row that cannot decide.** Where a survey
row reached `unknown` because *the rule* ran out rather than the evidence ([LAYER.md](../new-project/LAYER.md)
§ *Two things reach `unknown`*), the defect is in **these instructions**. Nobody in the adopted repo can fix
it, and filing it there buries an upstream problem in a tracker whose owners cannot act on it — while the
next repo meets the same row. Report it to the user in step 4's *Defects found* and leave it out of
`/tasks new` entirely.
[[tasks]] `spawn` is right **only** when the origin task already lives in the repo being adopted —
spawn resolves the origin from the in-flight task and inherits *its* parent and `feature:`, so run
from a different repo it files the defect into the wrong tree entirely. Hand-writing the file skips
the id allocation and the plan both.

**A fix to shipped behaviour carries a regression check**, per [[tasks]]'s standing rule — or the task
records why one is impossible, naming the reason. Expect the obvious check to be unavailable in
exactly these repos: a consumer that cannot build in isolation gets no CI gate at all (see
[LAYER.md](../new-project/LAYER.md) § *CI a repo cannot pass*), so *"cannot be verified apart from its
framework tree"* is a legitimate recorded answer. Silence is not.

**Repairing a file the repo owns does not breach step 3's never-overwrite rule.** That rule stops the
layer's version of a file from displacing the repo's own; a defect fix brings no layer version
with it. It still needs the user's go-ahead on the specific change, exactly like an amendment — show
what is wrong, offer the repair, and never fix a file unasked.

### 3c. Regenerate what this run invalidated

Adoption is the one pass that reshapes several trees at once, which makes it the likeliest thing in the
set to leave a **stale generated file** behind it. The repo's rule is that generated files are owned by
their verbs and *"keep it current"* means run the owning verb — so:

**An adoption that touches an input to a generated file owes a re-run of that file's owning verb.**

**Touched means this run changed what the repo holds for the artifact**: its content on disk, or whether
history carries it. Creating a file touches it. So does **landing** one: a `present, uncommitted` file
gains no new bytes, but a generated file built before it existed is stale the moment it is committed. And
so does an **amendment**, whether the user consented to it or an owner verb reconciled the file in place
(*brought up to date*). The test is what changed, never which act changed it. Spelling it *created* is how a
landing passed through this step with an empty set and a stale dashboard behind it.

Derive the set from what this run **actually touched**, not from a list here: walk
[LAYER.md](../new-project/LAYER.md)'s rows, whose cells name the verb (or this skill) that writes each shape,
and ask of each artifact you touched *"is anything's output computed from this?"*. A list in this file would
go silently wrong the day the layer gains a row. Today's real edges: creating `docs/features/` makes
`tasks/README.md`'s feature slice and drift callout renderable, so [[tasks]] `triage` is re-run; landing an
untracked task file adds a task the dashboard does not list, so `triage` is re-run too; `CHANGELOG.md` and
`.gitignore` feed nothing, so landing or amending them puts nothing in the set; and `docs/specs/.map.yml`
feeds the spec **bodies**, which stay an offer rather than a tail step — `/specs regen` is real token spend. It also
feeds both dashboards' drift callouts ([[roadmap]] reads the map), and `specs init` runs after the other fills, so a
new or changed map re-runs `triage` and `/feature status` too.

**Land before you regenerate.** A file in this set may also be `present, uncommitted`, and then the
commit goes first — step 3's *landed, not rewritten* bullet owns that ordering and the reason it is not
a preference. It is easy to miss from here, because this step is reached through the Owner column rather
than through a survey row.

**Render, compare, and only then write.** The obvious implementation regenerates and diffs afterwards,
by which point anything lost is already gone. Produce the new content first, compare it with what is on
disk, and branch:

| The comparison shows | Do this |
|---|---|
| a pure no-op, including a re-render that differs from the file on disk **only in its `_Generated …_` timestamp line** (this governs 3c's own re-runs; an owner verb chained in step 3 regenerates by its own rules, as `/tasks init` rewrites its dashboard every run, and that write is reported under *regenerated* as the verb's) | **write nothing, and say nothing.** A re-run that finds nothing to do writes nothing of its own — that invariant outranks the tidiness of mentioning it. A landing or an amendment whose re-run turns out to be a no-op is this row too |
| only added or updated **derivable** rows | regenerate, and report it under `regenerated` |
| content the verb **cannot reproduce** would be removed | **stop.** Report what would be lost and where it belongs; offer, never assume, with the question below |

> **Re-running `<verb>` would remove from `<file>` content it cannot reproduce: <lines>. It belongs in <place>. Move
> it there, then regenerate?** · **move, then regenerate** · **leave `<file>` as it is**

**No answer, or nobody to ask:** write nothing to either file, and report under *regenerated*: `<file> — not
regenerated: would lose <n> lines <verb> cannot reproduce; offered, unanswered`.

That last row is not a new rule — it is step 3's *"never overwrite a file the repo already owns"* applied
to a file whose shape a verb happens to own. **The repo still owns the content**, and a consumer's
dashboard may legitimately carry provenance no verb can recompute (a tree imported from a spec document
is the standing case). Where such content should live instead is the agent guide's rule — nothing in a
generated file that its verb cannot derive — so the report has somewhere concrete to point.

This also covers a generated file written by an **older template**, with nothing else needed: re-running
the owner brings it to the current shape, and the gate above is what stops that from eating content on
the way. A *current-looking* generated file is not evidence it is current, exactly as a present config is
not evidence it carries today's fields.

**Never hand-shape a generated file to satisfy this step.** It is a verb re-run or it does not happen; a
row whose verb cannot be invoked is reported unregenerated. Hand-writing the shape is the same violation
one layer along, and it is the tempting shortcut when a verb is awkward to call.

**The regenerated files ride in the adoption commit.** A dashboard landing one commit later is a diff
nobody reviews and one the user did not ask for.

### 4. Report what changed

Open the report with step 1's `run:` line, unchanged. Then report by outcome. Four buckets for what this run **did**:

| Bucket | Carries |
|---|---|
| **created** | what was written |
| **amended** | a file the repo already owned, changed with the user's consent — and *what* changed inside it: a section appended, a section replaced, lines added. **Never report an amendment as a creation**; on the upgrade path amendment is the normal outcome, so this is the busiest bucket, not an exotic one |
| **left alone** | why — "present already", "you declined", `offered, unanswered` (step 2's fill item got no answer), `offered, not asked — found after the round` (an offer a delegation turned up) |
| **regenerated** | a generated file this run re-derived because it touched one of its inputs (step 3c) — name the file *and* the verb that produced it. It needs its own name because the user did not write these files and should not have to work out why they moved; folding them into `amended` says they changed someone's own work, which is the opposite of true. **Report a declined or blocked regeneration here too** — silence reads as "nothing needed" |

Then **one bucket per surveyed state the four above do not already absorb** — `present` is
*left alone*, and a `missing` row you filled is *created*. [LAYER.md](../new-project/LAYER.md) owns
the state list, so a state added there that no outcome bucket absorbs gets a bucket here named after
it, whether or not this page mentions it. What follows is **what the report owes for the states that
exist today**, not a copy of the list — when that file gains a row, the rule above covers it and this
page does not need editing:

- `present, elsewhere` — **where**: the paths or form actually found, since [LAYER.md](../new-project/LAYER.md)'s guard
  on that state forbids offering a second one.
- `present, owner not asked` — **which owner would have answered, and that this run did not ask it**: `present —
  currency not checked; /<owner verb> would answer (scoped run)`. Never folded into *left alone*, which reads as
  checked.
- `present, outdated` — **what the owner's init reported as the delta, and whether it was reconciled.** "Brought up to date" and "nothing to do" are different outcomes; blurring them is how an old shape survives a pass that claims to reconcile it.
- `present, uncommitted` — **each path, and whether its offer was taken** — not a count and not one line for the row. Silence loses the artifact at the next clone; a wholesale line loses which of them the user actually consented to. Where a path self-attributes to an earlier pass, say so; where adoption could not tell whose work it was, say that too.
- `unknown` vs `missing` — **which of the two, and why**: "could not determine X", "needs a decision", "blocked on a remote". *"I could not tell"* and *"you don't have it"* are different claims, and collapsing them here re-introduces one layer later the defect the survey just avoided.
  - **And which kind of `unknown`** — evidence, or the rule (see [LAYER.md](../new-project/LAYER.md) § *Two things reach `unknown`*). An evidence one goes to step 2's round as it always has. A **rule** one also goes in *Defects found* as a finding **against these instructions**, naming the row, the evidence you gathered and the question the row leaves open — and it is the one defect that does **not** get filed into this repo's tracker by step 3b, because the row belongs upstream and nobody here can fix it. Claim it only with the enumeration; without it the state is plain `unknown`.
- `missing, not offered` — **the reason**, re-derived this run rather than recalled from the last one (the survey and this report are stdout; nothing persists a verdict, and [LAYER.md](../new-project/LAYER.md) § *Detect what the repo has* explains why nothing needs to). Print it every run: the line is status, not a question, and the offer stays suppressed only while the evidence still holds. Where a task owns the blocker, name it here as information — a re-run re-reads the evidence, never that task's state.
- `not applicable` — **for a No this run derived, what carried it**: one line per row, as
  [LAYER.md](../new-project/LAYER.md) § *Conditional rows* words it (`.env.example — derived No: the only
  component reads no environment variable`). A No the user stated, or the repo declares, stays silent, because it
  was decided. Never under a heading that reads as a gap: it is settled, unlike `not applicable yet` below.
- `not applicable yet` — **that the artifact is part of the layer, and that its absence is correct.** Never under a heading that reads as a gap, and never with an offer attached. Where the inference round's glossary-candidate pass turned up recurring nouns or suspected synonyms, they travel as a **finding handed to [[domain]]**, not as drift against this row: a candidate list is evidence about the code, not a missing artifact. Say this explicitly, because adoption *does* produce glossary input, and a reader who sees candidates plus an absent glossary will otherwise read the pair as a gap the pass declined to fill.

**Defects found** get their own section, never a bucket. The buckets describe what this run did to
the **layer**; a defect is the repo's own code, so `created` and `amended` would each state something
false about it. One line per defect: what was wrong, whether it was fixed and verified or left as
found, its task id (the existing one for a defect step 1 found already tracked or declined), and — if it jumped
the fill queue — why. A defect listed here with no task id
means step 3b was skipped. On a scoped run that is by design, and the line says so in § *Scoped runs*' words.

**Content** staleness inside a present artifact — prose that no longer describes the repo — is an
**aside**, never a bucket. A stale *shape* is the opposite: it gets its bucket, because an owner
reported it. See [LAYER.md](../new-project/LAYER.md) § *Presence and shape, not content currency*
for the line between them.

Then the next step: `/feature new` for stakeholder-facing work, `/tasks new` for a defined unit, and `/specs regen
--all` when this run wrote a spec map (its first harvest, which `/specs init` hands back rather than asking). **When `tasks/` does
not exist when the run ends**, there is nothing for either to write into, so name the adoption instead:
`/adopt-project` to fill the layer, beginning with `tasks/`. That happens when a scoped run found it missing, or
when step 3 did not run. A run that found `tasks/` present prints the line above, scoped or not.

The report is the deliverable as much as the files are. An adoption whose output is "done!" leaves
the user unable to tell what was touched in their own repo.

## Conventions

- **No `Co-Authored-By:` trailers** in any commit it might create.
- PowerShell-compatible commands.
- Offer the adoption commit; never commit unasked, except the landing commit step 2's letter consented to.
- **Git policy is read, not inferred.** Whether to cut a branch, and whether to merge, comes from
  `tasks/.config.yml`'s `integration:` field. Absent with no declination marker → **ask, and backfill it** as part of the
  adoption; an absent declaration is the thing this skill reconciles. Never infer the policy from
  `git log` — a squash-merge repo and a commit-straight-to-main repo produce the same history, which
  is why [[tasks]] forbids the inference outright. And **never delete a branch on inference**:
  cleanup is its own ask, however tidy the log looks. (Adoption-side only — `new-project` has no
  history to misread.)

## Related skills

- [[new-project]] — the greenfield front door. Same layer, opposite starting point; both work from [LAYER.md](../new-project/LAYER.md), and **the layer-parity rule means a change to one is a change to both**.
- [[tasks]] — `init` creates `tasks/`; adopts a pre-skill tree without disturbing it.
- [[specs]] — `init` re-discovers the area map and proposes a delta.
- [[populate-tests]] — `adopt` mode wires a runnable test harness.
- [[verify-conventions]] — the payoff of adoption: it reads the `## Conventions` block this skill makes sure exists.
- [[roll-changelog]] — offered for the changelog backfill.

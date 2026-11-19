# Reading conventions out of a codebase

[[new-project]] **asks** for conventions because there is no code to read. An existing repo has
already answered most of those questions in its source — this is how to read the answers out,
propose them, and let the user confirm or correct.

This is the part of adoption worth the most **on a repo whose rulebook is thin or absent** — an
adopted repo whose `## Conventions` block is empty gets nothing from [[verify-conventions]], which is
the single biggest payoff of adopting at all. On a repo whose rulebook already answers what the layer
asks, the same step is worth the most by **declining**: see § *When the rulebook already answers it*.
Both readings are the same rule — fill what is missing, touch nothing else.

## The two rules

**Propose, never assert.** Every inferred rule is shown to the user and confirmed before it is
written. An inference the user does not confirm is **dropped, not written as a guess** — a
plausible-but-wrong rule is worse than an absent one, because the next task follows it and
`verify-conventions` enforces it. You are proposing a rulebook the project will be held to.

**Show the evidence.** Every proposal carries the count and two or three representative paths that
suggested it. Without evidence the user can only rubber-stamp; with it they can disagree
specifically — *"that's 12 old files we're migrating away from"* is the answer you need and will
never get from a bare assertion.

```
Handlers return a Result type rather than throwing     [24/26 files]
  src/Orders/CreateOrderHandler.cs, src/Billing/ChargeHandler.cs
  → record as a Code structure rule?
```

## Convention or accident?

The distinguishing question is **prevalence among files the rule could apply to** — not raw count.

Take the **first row that matches**, top to bottom, so every share and file count lands in exactly one:

| # | Applicable files and share | Treat as |
|---|---|---|
| 1 | fewer than 3 files, at any share | stay silent, unless it is structural or security-relevant |
| 2 | under ~20% | stay silent, with the same exception |
| 3 | ~80%+ **and** at least 5 files | propose as a rule |
| 4 | ~80%+ across 3 or 4 files | **ask** — "<n> of <m> files do this; is it the rule, or too few to say?" |
| 5 | anything else (roughly 20–80%) | **ask**, don't assert — "these two shapes both appear; which is the intent?" |

Row 4 asks rather than proposes because 3 or 4 files is too small a sample to tell a convention from a
coincidence, and stays out of silence because a consistent shape is still evidence worth putting to the user.

A split codebase is a **finding, not a failure**: mixed shapes usually mean a migration in flight,
and the useful output is "you have two patterns here — which one wins?" That question is often
worth more to the user than the rule itself.

## What to read, per subsection

Mirror the agent guide's `## Conventions` subsections, so proposals land where they belong.

- **Framework / stack** — manifests are authoritative: `package.json`, `*.csproj`, `pyproject.toml`, `go.mod`, `Cargo.toml`. Separate *direct* dependencies from transitive ones, and rank by import frequency: a dependency nothing imports is a leftover, not a convention. Note anything that looks deliberately absent (no ORM, no DI container) only if the code shows a consistent hand-rolled alternative.
- **Code structure & patterns** — the folder layout itself; dependency direction (does the domain import the web layer, or only the reverse?); error handling (a result type, exceptions, error returns); how boundaries are crossed (repository, direct queries, a mix).
- **Naming** — file naming (kebab, Pascal, snake), symbol casing per kind, test file naming, and any suffix convention (`*Handler`, `*Service`, `*Repository`) worth stating.
- **Testing** — the runner actually present, where tests live relative to source, the file naming, and whether integration tests are separated. **What the repo runs beats what its docs claim.**
- **UI / UX** — only when a human-facing surface exists. The component library actually imported, a design-token source, and whether accessibility attributes appear consistently. Whether one exists, and how a subsection that does not apply is counted, is settled in § *When the rulebook already answers it*; where it does not apply, drop the subsection rather than filling it emptily.

## Glossary candidates

Recurring domain nouns in type and module names are the project's vocabulary, and adoption is the
cheapest moment to capture them. Collect two kinds:

- **Recurring nouns** — the entities the code is organised around.
- **Suspected synonyms** — two names that appear to mean one concept (`Tenant`/`Organization`, `User`/`Account`, `Customer`/`Client`). These are the valuable ones: ask *"same thing, or genuinely different?"*. A "yes, same" is a real defect surfaced, and it is nearly invisible from inside the project.

Hand these to [[domain]], which owns the glossary and the four behaviours that keep it honest — the
**suspected synonyms** are what it most wants, since *"same thing, or genuinely different?"* is the
question a project cannot answer from the inside.

**Write them into the agent guide only when a round runs and the user confirms the list**, under its
§ Conventions › Naming subsection, and say plainly that they are unresolved candidates rather than settled
vocabulary. Nothing else writes them: on the skip path (§ *When the rulebook already answers it*) and when a
round gets no answer, they are **reported only**. Writing them unconfirmed would assert vocabulary nobody
agreed to, which is what *propose, never assert* forbids. **Retire that copy the moment
`docs/glossary.md` exists** — two records of one vocabulary drift apart silently, each read as current,
and nothing else will prompt the removal. Naming the subsection matters
because two adoptions of one repo must land the list in the same place for `domain` to find it later.

The layer now carries the glossary as a **lazy** row — see
[LAYER.md](../new-project/LAYER.md) § *Lazily-created rows* for what that means, and its
§ *Detect what the repo has* for how an absent one is reported. So **branch on the file's existence**:

- **Present** → append confirmed terms through [[domain]] rather than to the guide, and retire the
  guide-side copy per the paragraph above.
- **Absent** → the candidates are a finding for [[domain]], and the row itself is `not applicable yet`, also when the
  guide already carries a vocabulary list, whoever wrote it: that list is a stand-in, not the glossary `present, elsewhere`
  ([LAYER.md](../new-project/LAYER.md)'s glossary row), so the report names where it lives.
  Never report the pair as a gap: a candidate list is evidence about the code, not a missing artifact.

## Asking

Use the frontier-round shape from [[grill-me]]: ask every question whose prerequisites are settled
in **one numbered round**, each with your recommended answer, then recompute from the replies.
One-at-a-time turns a 15-rule proposal into a 15-round interrogation, and the user stops answering
honestly around round six.

Facts are yours to find, decisions are the user's: never ask what reading the code would answer.

## When the rulebook already answers it

The opposite failure to the one below, and the more common one on a repo that has been running for a
while: proposing rules to a guide that already has better ones. **The unit of this step is the
subsection, not the round.**

- **Count applicable subsections, not five.** UI / UX applies only where a human-facing surface exists, the
  same test [[new-project]] uses to keep or drop that subsection: a pure library or headless worker has none;
  a CLI or TUI whose output people read has one, read as *Output / UX*. Evidence that settles it: a UI
  framework or component library the source imports, view, template or markup files, or output formatted for
  a reader → applies; none of these → dropped.
  **A program that prints for a person to read has a surface, however plain its lines**, as [[new-project]] keeps
  Output / UX for any CLI whose output humans read. So a `print` to the console settles it as applying, read as
  *Output / UX*. Only output nobody reads directly (a log file, machine output piped to another program) leaves it
  dropped. A dropped subsection is **neither covered nor outstanding**: it
  counts toward neither side, and the announcement names it with its evidence (`UI / UX — dropped: no
  human-facing surface; no UI import, no view files`). Evidence that settles neither way → **count it as
  applicable**, and say applicability was undetermined: including it costs one scoped item, while dropping it
  on a guess hides a gap.
- **Judge coverage per subsection** from § *What to read, per subsection* above, and propose only for
  the ones nothing answers.
- **"Covered" means the guide carries normative content answering that subsection — wherever it
  sits.** Use [[verify-conventions]]'s ladder rather than a heading match, so the two skills agree on
  what a rulebook is. A flat list of rules under one `## Conventions` heading can answer every
  subsection; five tidy headings can answer none. (Measured: WorkoutTracker's rulebook is ~24 flat
  bold rules with no subsections at all, covering testing, code structure, framework and UI.)
- **Every applicable subsection covered → skip the round.** Say so, name the covered subsections with the
  evidence that covered them and any dropped subsection with its reason, and write nothing. A guide denser than the layer asks for is a *finished* guide.
- **Some covered → run a round scoped to the rest.** One uncovered subsection is a one-subsection round, whether it is one of five or one of four —
  and it is worth more than a five-subsection one, because the user actually reads it.
- **Covered means *answered*, not exhausted — and a thinly answered subsection gets proposals in the one round.**
  Thin is a judgement, not a count: a subsection is thin when the code shows conventions in it that the
  guide's answer does not reach. Name those conventions as the evidence every time, and put a proposal for each
  straight into [SKILL.md](SKILL.md) step 2's one round, as an ordinary proposal with its evidence and your
  recommended answer — never as an offer that opens a second round. **When unsure whether it is thin or covered,
  propose**: that is the stated default for the borderline case, so two runs that disagree on the word still put
  the same items. **Deliberately not a rule count**: a count rewards padding and penalises one rule that
  settles a subsection, and three vague rules can still be thin. (Measured, borderline: Birko.Framework's
  `### Naming` carries three real rules — the `*All` suffix, the `Birko.{Project}` scheme, the GUID format —
  and two 2026-09-01 drills split on calling it covered; under the default it gets proposals. Measured on WorkoutTracker:
  testing, structure, framework and UI are answered by a dozen rules each; naming is answered by one
  file-naming rule, `one <Entity>Endpoints.cs per resource`. Skipping silently hides a real gap; each proposal is
  still confirmed before it is written, per *propose, never assert*.)
- **Never propose a rule beside an existing rule to strengthen it.** That is how a rulebook acquires
  two answers to one question, and the next task gets to pick.

**Two outputs still run even when every subsection is covered.** Recorded as a decision so it is not
re-litigated: **glossary candidates** and the **20–80% split finding**. Neither is a rule proposal.
Two names for one concept, and a migration caught in flight, are *findings about the code* — a
complete rulebook does not answer them, and the densest guide in a fleet can carry both.

On the skip path they are **reported, not asked.** § *Convention or accident?* turns a 20–80% split
into a question because a round is running and the answer shapes a proposal; when the round is
skipped there is no proposal to shape, so the split is stated as a finding and left with the user.
Announcing "skipping — your rulebook answers every applicable subsection" and then opening a question round anyway is
the contradiction this paragraph exists to prevent.

**This skip is over *this file's* proposals. It does not reach a declaration.** The two are separated in
[SKILL.md](SKILL.md) § 2, which owns the declaration list and the reason coverage cannot silence one: a
rulebook answers what the repo has *decided*, and a declaration is a decision nobody has been asked for
yet. So a repo that skips every subsection here and still owes one declaration gets a one-question round,
and that is **not** the contradiction above — the paragraph forbids re-opening the *proposals* it just
declined, not carrying an item this file never governed. Read the distinction as load-bearing: reading it
the other way is what left `integration:` with three steps each deferring to another, and the question
then either migrated into the fill or was guessed from `git log` after the pass.

## When nothing can be inferred

A repo too small, too new, or too inconsistent to read rules from is a legitimate outcome. Say so,
leave the subsections empty, and record that they are empty **pending a real decision**, in step 4's report on the
inference round's line, never in the guide: writing it there would amend the guide unasked — do not
invent rules the project never agreed to. An added `## Conventions` keeps its headings; only each token's own bullet is deleted
([LAYER.md](../new-project/LAYER.md) § *Filling a seed section's tokens*). An empty subsection is honest; a fabricated one is a
trap that `verify-conventions` will enforce against every future change.

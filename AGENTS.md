# The Project Lifecycle Skills

A single-source-of-truth repository of agent skills that carry a raw idea to shipped, reviewed,
tested code without losing the paper trail — installed into Claude Code and the pi runtime.

- **Stack:** Markdown skill definitions (YAML frontmatter + `[[wikilink]]` cross-references), with Bash/PowerShell installers. No compiled code, no runtime dependencies.
- **Kind:** agent skill library (consumed by tools, read by humans)
- **Task tracking:** `tasks/` (local) — see [tasks/README.md](tasks/README.md)
- **Feature lifecycle:** `docs/features/` — see "How we work" below
- **Specs:** `docs/specs/` — capability specs harvested *from* the skill definitions via `/specs` (never hand-written; regen offered at story close)
- **Changelog:** `CHANGELOG.md` — what changed for people who install these skills (Keep a Changelog); updated via `/roll-changelog`
- **Ground truth:** `docs/BRIEF.md` — verbatim user requests, append-only

> **This repo eats its own cooking.** Every rule below is a rule these skills impose on their
> consumers. If a rule is impractical here, that is evidence the rule is wrong — fix the skill,
> don't exempt the repo.

## How we work — feature lifecycle

Real work flows through a repeatable lifecycle so it stays **tracked, testable, reviewable, and
visible** to the developers and agents who install these skills. Don't jump straight to editing a
`SKILL.md` for anything non-trivial.

```
idea ─▶ prototype ─▶ decisions ─▶ tasks ─▶ human-test ─▶ review
```

1. **Capture + grill the idea** — `/feature new`. The idea is interrogated until every branch is resolved; each branch becomes a *decision*.
2. **Prototype** — `/feature prototype`. For a skills repo the usual form is a markdown wireframe of the proposed SKILL.md shape, or a spike branch. Often legitimately `Skipped` — record the reason, never leave the line blank.
3. **Record decisions** — `/feature decide`. Every decision gets a state: **approved / deferred / changed / removed**, with rationale and date. The ledger in `docs/features/FEATURE-NNN/decisions.md` is append-logged.
4. **Decompose into small tasks** — `/feature decompose` → `/tasks new`. **Before any editing, always** — see the task-first gate under Working rules.
4b. **Entering an existing feature** — `/feature pick FEATURE-NNN` resolves what stage it is really at and offers the verb that unblocks it.
5. **Make it testable** — every task carries a `## Human test plan`. Here that usually means *installing the changed skill and running it against a real repo*; a skill that only reads well has not been tested.
6. **Status** — `/feature status` regenerates the plain-language rollup.
7. **Review gate** — `/feature review`: completeness (every decision built, every task merged) + every human-test plan run + sign-off. Correctness was already reviewed per task at `/tasks close`.
8. **Changing something already shipped** — a later change to a `done` feature is still a recorded **`changed`** decision, logged in the feature that owns the behaviour, with the ripple traced.
9. **Spec check at story close** — `/tasks close STORY-NNN` offers a scoped `/specs regen`; the spec **diff** is reviewed as "was this behavioural change intended?".
10. **Field feedback re-enters the pipeline** — a skill that misfires in real use is a `tasks/` bug that ships with a regression check, not a note. `done` is never the terminus.

**Ground truth & altitude — what gets recorded where.** `docs/BRIEF.md` stores requests
**verbatim**: the opening ask is immutable, later requirement-changing requests are appended
verbatim (dated, naming the feature they became). Every distilled doc reconciles *against* it — if
they disagree, the brief wins.

| The change… | …is recorded in |
|---|---|
| introduces/alters a **requirement or scope** | a `docs/BRIEF.md` amendment → new/changed feature |
| alters **how an already-requested capability behaves** | that feature's `decisions.md` (a `changed` decision) |
| is a pure **implementation detail** | commits / `docs/architecture.md` |

### The five records — which one am I writing to?

This repo keeps five distinct written records. Putting something in the wrong one is the most
common way the trail rots, so route by the question being answered:

| Record | Answers | Scope |
|---|---|---|
| `docs/glossary.md` | *what a word means* | vocabulary only — never decisions |
| `docs/adr/` | ***why* we chose it** | technical, repo-wide, hard to reverse |
| `AGENTS.md § Conventions` | *what we do now* | the standing rule, linted by `/verify-conventions` |
| `docs/features/*/decisions.md` | *what was agreed* | per-feature, append-logged |
| `docs/specs/` | *what the code actually does* | harvested, never hand-written |

An ADR that hardens into a standing rule gets a **one-line entry in § Conventions pointing back at
it** — the ADR carries the trade-off and the alternatives, the convention carries the enforceable
one-liner. Offer an ADR only when all three hold: **hard to reverse**, **surprising without
context**, and **the result of a real trade-off**. **"Hard to reverse" is not the cost of editing the
sentence — it is what was produced under the decision;** [[domain]] § *The bar is a conjunction* owns the
full test and this line is the pointer, not a second copy.

## Architecture

Three trees, one install path.

- **`skills/`** — the generic, stack-agnostic skill set. **Every new skill lands here**, because this is the only tree linked into *both* `~/.claude/skills` and `~/.pi/agent/skills`.
- **`skills-pi/`** — **frozen**. Fallback definitions of review skills that Claude Code ships natively but pi does not (`code-review`, `review`, `security-review`). Linked into pi only; installing them into `~/.claude/skills` would shadow the native passes ([ADR 0010](docs/adr/0010-skills-pi-is-frozen-and-pi-only.md)). Do not add new skills here.
- **`docs/`, `tasks/`** — this repo's own lifecycle artifacts, produced by the skills it ships.

A skill is a folder: `SKILL.md` (the router — kept small) plus optional `verbs/*.md` (one file per
verb, standalone and directly readable) and `templates/*` (the file shapes the skill writes).
Skills reference each other by `[[name]]`; those links are load-bearing and CI-checked.

Both installers **link** rather than copy ([ADR 0009](docs/adr/0009-installers-link-rather-than-copy.md)), so an edit here is live in every consuming project
immediately. The corollary bites: a link is created per *folder*, at install time, so **a new skill
folder needs an installer re-run** before either runtime can resolve it — editing an existing one
never does. The installers only ever *add*, so renaming or deleting a skill also needs a manual
sweep of both roots; nothing prunes the old junction. See `docs/architecture.md` for the fuller
picture.

## Conventions

This section is the project's **canonical, living rulebook**. It is auto-loaded into every task's
context (as `AGENTS.md`, behind a one-line `CLAUDE.md` import bridge), which is what makes "the
next task follows the same pattern" actually true. `/verify-conventions` lints diffs against
exactly these rules.

**Almost none of these has a decision record, and that is correct — stated once here rather than on every
bullet.** These are **rulebook entries**: a convention's footprint is the prose it will shape, so there is no
artifact outside the rulebook for a record to explain. [[domain]]'s bar is scoped to **project decisions** —
a stack choice, a repo layout, a per-repo policy, a schema, a strategy — and a rulebook entry keeping its
trade-off inline is the intended shape, not a defect. **Where a bullet does have a record it points at it**,
and where one might plausibly be expected and was declined for a reason of its own, the bullet says so.
Saying it once is deliberate: the same clause repeated on twenty bullets is a restated list, which is the
defect two of those bullets exist to prevent.

### Framework / stack
- **Markdown + YAML frontmatter only.** A skill is prose an agent reads; it has no runtime, no build step, and no dependencies. Don't introduce a language, package manager, or generator without an ADR.
- **Frontmatter is mandatory** on every `SKILL.md`: `name` (matching the folder) and `description` (carrying the trigger phrases users actually type, including the Slovak ones this team uses).
- **Frontmatter must load in pi, which is stricter than Claude Code.** pi parses it with a real YAML
  parser and validates the fields (`@earendil-works/pi-coding-agent`, `dist/core/skills.js`). Claude Code
  accepts all of the cases below, so a skill that works here can quietly go missing in pi. Measured on
  TASK-190: seven skills broke these rules and all of them passed CI, because the lint only checked that
  the lines existed.

  | Rule | What pi does if it is broken | Lint |
  |---|---|---|
  | An unquoted `description:` contains no `: ` — reword it (` — ` works), or quote the whole value | YAML parse error, and the skill is **not loaded** | check 1 |
  | An unquoted `description:` contains no ` #` | nothing visible: YAML reads a comment, and the description is **silently cut off** there | check 1 |
  | `description` is present and not empty | skill not loaded | check 1 |
  | An unquoted `description:` does not end in `:`, and does not start with `#`, a flow or reserved character (`[ ] { } * % @` `` ` `` `,`), `- `, `? `, or a bare `\|`/`>` that is not a block-scalar header | YAML parse error or an empty value, and the skill is **not loaded** | check 1 |
  | An unquoted `description:` does not start with `&` or `!` | nothing visible: YAML reads an anchor or a tag, and the **first word is silently dropped** | check 1 |
  | `description` is text, not a bare number or boolean (`42`, `true`) | skill not loaded: pi requires a string | check 1 |
  | `description` is at most **1024 characters** | warning under `[Skill conflicts]` on every start | check 1 |
  | `name` matches the folder, is at most **64 characters**, uses only `a-z`, `0-9` and `-`, with no leading, trailing or doubled hyphen | warning | check 1 |
  | A skill name exists in only one of `skills/` and `skills-pi/` | both trees link into pi's single root, so the second can't be linked; pi drops the second of two skills with the same name | check 1 |

  **Keep the description on a budget, not at the limit.** Include: what the skill does, when to use it
  (the trigger phrases), and which skill it should not be confused with. Anything the body already says
  (behaviour, guarantees, edge cases) does not belong in the description, because the body is loaded
  anyway once the skill is chosen. Prefer ` — ` to `:` inside the description, and keep it on one line
  so the lint can read it.
- **Cross-skill references use `[[skill-name]]`**, never a bare path — the link is the contract. **CI resolves it inside `skills/` and `skills-pi/`, and nowhere else.** That scope is deliberate, not an oversight:
  - **Elsewhere the form is documentation, not a contract.** `tasks/`, `docs/` and this file all use it for readability, and a broken one there costs a reader one lookup rather than breaking a skill at runtime. Write it freely; do not rely on it being checked.
  - **Widening the check was measured and rejected.** Outside the two trees: **170 wikilinks, 24 unresolved, and every one of the 24 is a syntax placeholder** — `[[wikilink]]`, `[[link]]`, `[[skill-name]]`, `[[name]]`, `[[not-a-skill]]` — written by prose that has to name the syntax to discuss it. Zero are genuine broken references. A check at 24:0 gets muted, and a muted check is worth what an unrun one is. (First measured at 19:1 when `[[domain]]` was still a forward reference; that one resolved when the skill shipped, taking the ratio to 24:0.)
  - **A skill not built yet is named in plain text, and the task that builds it upgrades every mention.** Check 2
    fails a link to a missing folder, and it should: the link is the contract, so there is no planned-link form.
    Write the name bare (`domain`, not `[[domain]]`), and give the task that creates the skill a criterion to turn
    each plain-text mention in `skills/` into a `[[link]]`, found by one grep for the name. A planned-skills list, a
    `[[name?]]` syntax and a frontmatter declaration were each rejected: all three add a declaration that can outlive
    its reason, plus a check against that, for a case measured once (`domain`, three days). The workaround's real
    cost was that nothing prompted the upgrade, and the building task is where that prompt belongs (TASK-074).
  - **Three names resolve in one runtime only, and that is not a defect either.** `[[review]]`, `[[code-review]]` and `[[security-review]]` exist as folders in `skills-pi/` alone — Claude Code provides them as built-ins, so installing copies would shadow the natives (see § Architecture). A link to one is correct in both runtimes and *resolvable as a folder* in only one.

### Output / prose rules
The skills *are* the product, so their prose is the user interface. This subsection is what
`/verify-conventions` lints a wording change against.

- **Imperative and addressed to the agent.** "Read the map, then pick the ticket" — not "the agent should read the map".
- **Ship no unrendered placeholder tokens.** *Naming* a template token in instructions is correct and necessary ("set the feature token to FEATURE-NNN"). The defect is a token that reaches a consumer's repo **unrendered** — a template that forgot to fill one, or prose copied out of a template with its tokens still in it. Not machine-checkable without false positives, so it is on the reviewer.
- **Tables and short lists beat paragraphs** for anything an agent must branch on. Reserve prose for the *why*.
- **State the rationale for a non-obvious rule inline**, briefly. A rule an agent doesn't understand is a rule it will route around under pressure.
- **Router `SKILL.md` files stay small**; detail lives in the verb that owns it. A verb file must be readable standalone — never "see the section above" across files.
- **An ask-step carries the question it puts and the answer-less path, or it is not a step.** Where skill
  prose tells an agent to ask the user something, it states **the question actually put** — the words, not
  a description of them — **and** what the run does when no answer comes. Both halves, every time, because
  they fail differently. A *described* question is re-invented on every run, so two runs of one verb ask
  materially different things and neither is reproducible. A missing answer-less path is worse: it leaves
  the run choosing between stalling and promoting its own **suggestion** into a written **declaration**,
  which is the defect § *Read the declaration, never infer it* exists to prevent, arriving through the
  interaction instead of through the file. So the unattended outcome is always a **reported unresolved
  state** — never a value that *reads as decided*, and never silence, which the next reader cannot tell
  from a decision either. That takes one of two shapes, and which one is read off the schema, exactly as
  § *A template ships nothing a render cannot make true* reads it: where the field **may be absent**,
  leave it absent and name it in the report; where it **cannot** be — a field every other verb reads —
  write the safest fallback **and record beside it that nothing chose it**, the shape `/specs init`
  already uses when it writes a map stamped `coverage: unverified`. In `tasks/.config.yml` the two shapes are
  `mode: local  # defaulted — nobody was asked` and, for a field someone *declined* to answer, an absent
  `integration:` with a dated `# integration: declined …` marker that only the re-ask checks read. A fallback written bare is the
  defect wearing a different hat. Measured (DRILL-109-1 and -2, two cold runners, 2026-09-16): told to quote their questions
  verbatim and continue as if unanswered, **neither could** — *"no question text is supplied … the
  instruction **is** the prompt"* — and one, reaching `/tasks init`'s ambiguous branch with no user, picked
  a task root by inference from its brief, while the other wrote `/specs init`'s blessing question itself
  and proceeded as if blessed. **The rule is the authoring rule and lives here only**; each site's question
  text is per-site data, not a restatement of it, and a skill file cannot point back at this file without
  breaking in a consumer install. **Not machine-checkable** — a detector for *"this sentence is an
  ask-step"* is prose-shaped and would carry the same false-positive profile § *Framework / stack* already
  measured and rejected at 24:0 — so it is on the reviewer. *No record: a rulebook entry whose footprint is
  the prose it shapes.*

### Code structure & patterns
- **New skills go in `skills/`.** `skills-pi/` is frozen (see § Architecture).
- **A verb owns its rules.** If a rule only matters to one verb, it lives in that verb's file, not the router.
- **Generated files are owned by their verbs** — see Working rules.
- **Defer to a shared inventory — never restate its lists.** Where a skill points at a shared file
  (`LAYER.md` today), any list that can *grow* — states, artifacts, owners, an ordering — must be a
  pointer, not a copy: when the inventory gains a row the copy becomes wrong silently, with nothing
  to signal it. A single **invariant** restated where it is load-bearing is fine, since there is no
  list to fall out of sync. The test is one question — *would this sentence become wrong if the
  shared file gained a row tomorrow?*
- **An owner verb reconciles; it does not assume.** A verb that owns a file shape must be able to answer *"is this instance current?"* — not only *"does it exist?"*. Existing is not current: the shape gains fields, and an instance written before one existed looks complete from outside. So an owner verb reconciles an older instance in place (add what is missing, never re-decide what is there), and reports **already current** distinctly from **brought up to date** — a caller cannot tell "your file is fine" from "I declined to look" when both print the same line. Applies to every row of `LAYER.md` whose *Already present?* cell hands the artifact to a verb, not just the one that exposed it. A row that says *leave it* (a changelog, a brief) has no verb to ask, and a generated file is re-rendered whole, so it reports *regenerated*, never *current* (TASK-024).
- **Read the declaration, never infer it.** Where one skill *records* a policy in a file (today `tasks/.config.yml`'s `integration:`), every other skill **reads that field** rather than deducing the policy from observable state — git history, folder shape, what the last commit happened to do. The failure is not that inference is usually wrong; it is that the two situations producing identical evidence are exactly where it breaks (a squash-merge history and a commit-to-main history are the same log), and an inference that happens to be right is still unreproducible. A field that is *absent* is a gap to ask about and backfill, never a licence to guess.
  - **And someone must own *finding out* that it is absent, which is not the same rule.** A declaration
    and an artifact's *version* look alike and are not: *is field X in file Y* is a grep, while *does this
    file match the shape its owner writes today* needs the owner's own knowledge. So the survey owns the
    first and the owner verb owns the second — and where a step is told to **ask** for a declaration, the
    step that **discovers** it is outstanding is named too. Leave that unnamed and three steps each defer
    to another: measured on `integration:`, where the survey deferred the question as a version, the
    inference round was told to ask for knowledge it had no licence to gather, and a dense-rulebook repo
    then either lost the question or had it surface inside the fill, breaking the one-round rule. **The
    absent case must be written where the value is first created, not only where it is reconciled** — the
    scaffolder minted `integration: pr-per-task` from a template default while the adopter's rule against
    defaulting read *"into an existing repo"*, so the field this repo forbids inferring was itself created
    by inference. Which declaration a row needs is read **off the row** (`skills/new-project/LAYER.md`),
    never off a list in a consumer.
  - **`workspace:` and `worktree-root:` are declarations of the same kind** — where a task's work
    happens and where worktrees live. Nothing in a repo determines either, and `git worktree list` is
    evidence consistent with several answers. Detail: [[tasks]] § *Where the work happens is declared
    too*; record: FEATURE-001 D2, D5, D11, D12.
- **A repo-level check is answered by what the repo tracks, never by the machine it runs on.** Where a
  skill asks whether a repository *has* something — today [[adopt-project]]'s survey asking whether `.env`
  and agent-tool local state are covered — the evidence must be the repository's own file rather than the machine's (whether that file is *committed* yet is a separate, composing question). A
  developer's global `core.excludesFile`, an installed tool, an exported variable: all genuinely true, none
  of them travelling to the next clone, which is the party every such check exists to protect. Accepting
  machine state does not make a check lenient, it **inverts** it — the repo that most needs the finding is
  the one where a local convenience hides it. The corollary is that the obvious probe is usually the wrong
  one: `git check-ignore <path>` answers *"ignored on this machine"*, and only `git check-ignore -v`'s
  **source** answers the question actually asked. **The apparent counter-example confirms the rule:**
  `skills-lint.sh`'s install-roots check *does* read machine state and is for that exact reason
  **advisory** — machine state may be reported, never converted into a verdict about the repo. Owner of the
  detail and the measured instance: `skills/new-project/LAYER.md` § *Covered means covered in the repo*;
  this entry is the pointer.
- **A derived state must never be cached as a decision.** The mirror of the rule above: where a value is
  *computed from evidence the repo still holds* — today `missing, not offered`, computed from whether a
  build's dependencies resolve inside the repo root — recompute it every run instead of remembering the
  verdict. A remembered derivation cannot expire, so it goes wrong precisely when the underlying fact is
  fixed, which is the one moment anybody cares. Two corollaries, both load-bearing: recomputing is not
  the same as re-asking (suppress the *offer*, keep printing the *status*), and **never gate the
  recomputation on a task's state** — a task can be closed while the fact is unchanged, and the evidence
  cannot be fooled that way. Deciding whether something is a declaration to read or a derivation to
  recompute is the actual judgement; getting it wrong in either direction is the same defect. **The
  counter-example is `integration:`, and it matters**: that is a *declaration*, so it is read, never
  re-derived — deducing it from `git log` is the defect TASK-021 and TASK-023 exist to have killed. The
  test is whether the repo still holds evidence that *determines* the answer (a manifest path either
  escapes the root or does not) or merely evidence *consistent with* several answers (a squash-merge
  history and a commit-to-main history are the same log). Determined ⇒ recompute. Merely consistent ⇒
  it had to be declared.
- **A template ships nothing a render cannot make true.** The two rules above govern a *run*; this governs
  the *file a run renders from*. A template is read as a thing to reproduce faithfully, so a plausible value
  in one is minted as fact by a **correct** render rather than by a mistake — which is also why it survives
  review, where an obvious stub would not. Which shape is right is read off the **schema's own** encoding of
  "nobody established this" — **per field, not per file**: `map.yml` uses both shapes at once, a value for
  `coverage:` and absence for its two companions, so a template is walked field by field:
  - Where the schema says it with the **line's absence**, the field ships **commented out**, comment left in
    place. `skills/tasks/templates/config.yml`'s `integration:` shipped a live `pr-per-task` while the comment
    directly above it said an absent line means undeclared — so a render following `init.md` correctly minted
    a declaration nobody made, re-creating DRILL-053-6 (a PR-per-task policy in a repo with no git). The
    commented example carries a **choice** (`<pr-per-task|single-branch>`), never a value: a commented
    concrete value rebuilds the same trap one keystroke away.
  - Where the schema has its own **"not determined" value**, the template ships that and never a
    determination. `skills/specs/templates/map.yml` shipped `coverage: verified` beside
    `tracked-files-at-scan: 0` — a pair `/specs init`'s own verdict table calls impossible — and now ships
    `unverified`, the one verdict a render can make true, because rendering scans nothing.

  **Not machine-checkable** without a marker convention and its false positives, so it is on the reviewer —
  the same disposition § Output/prose rules gives an unrendered token. And a `{{TOKEN}}` is the right shape in
  a markdown template and the wrong one in YAML, where unrendered it is a parse error rather than a readable
  gap. *No record: this is a rulebook entry whose footprint is the prose it shapes — reversing it is editing
  the two template lines back, so the ADR bar's hard-to-reverse arm fails.*
- **Independent review axes are reported side by side and never merged or reranked.** Where a gate runs
  more than one pass answering a *different* question — today the passes `close` step 5b runs, whose own
  text is the list, because a copy here goes stale the day an axis is added — each keeps its
  own verdict and its own severity ordering, and nothing sorts across them. Merging is tempting because one
  ranked list is easier to read, and that ease is exactly the harm: a convention warning placed above an
  unbuilt requirement reads as the larger problem, and "blocker" from a lint is not the same quantity as
  "blocker" from a correctness pass. A *weighted* merge is worse, not better — any fixed weighting that puts
  correctness first buries the case this axis exists to catch, a change that is perfectly correct while
  implementing the wrong thing. So a merge decision states each verdict, because *standards pass, intent
  fail* is a distinct outcome a single summary cannot express. *No record: this is a rulebook entry — a
  convention about how a result is presented — so its reasoning belongs here, whole.*
- **A vocabulary shared by several skills has one owning file, and the owner is wherever it already lives.**
  Today the code-smell inventory sits in `skills/tdd/refactoring.md`, written for the TDD refactor step and now
  also read by [[verify-conventions]] as its baseline for a repo that documented nothing of its own. The pull
  toward a second copy is strong, because the two skills use the list for different jobs — one prescribes a
  refactoring, the other reports a finding — and that difference is exactly what makes a copy look justified.
  It is not: the *list* is one inventory, and the job-specific part is the handful of rules around it, which is
  what each consumer adds locally. **Expand the existing owner rather than starting a neutral one**; moving a
  list to a "better" home breaks its current readers for no gain, and a partial copy is worse than either —
  it diverges like a full copy while also being silently narrower. **The second instance is
  `skills/tasks/slicing.md`**, the slicing doctrine: where nothing owned a vocabulary yet, the owner is the
  skill an existing pointer already named (`decompose` cited a "[[tasks]] granularity rule" that did not
  exist), not a neutral new home. **The third is `skills/verify-conventions/ux-baseline.md`**, the
  interaction-design heuristics (TASK-293). It follows the same rule: the owner is the skill whose rulebook
  already named *UI / UX rules* and which already ran a baseline. [[feature]]'s `prototype` reads it too. *No record: this is a rulebook entry, not a
  project decision — its footprint is a file that did not move, so there is no artifact outside the rulebook
  for a record to explain.*
- **A flag that declares an absent capability must define behaviour at every point that needs it.**
  Where a skill takes a flag asserting something is *not available* — today `close`'s `--unattended` and
  `/specs regen`'s, each meaning no user is present to answer — the flag's definition enumerates **every** step that would
  otherwise depend on it, and adding such a step means adding a row. A flag scoped to one step while
  three others still ask is worse than no flag: the caller reads the promise, not the scope, and the run
  blocks in whichever configuration nobody tested. Measured instance: `--unattended` shipped covering
  the out-of-scope sweep alone while the merge question still fired on PR-per-task projects — the
  documented default — and the defect was invisible here only because this repo declares
  `single-branch`. The configuration that hides such a gap is usually the one it was written on. The
  trade-off that produced the flag is [ADR 0001](docs/adr/0001-unattended-close-merges.md); this rule is its
  enforcement half.
- **A runtime-provided capability degrades the means or the delivery, never the pass.** Where a step uses
  something only some runtimes offer (a review skill, a surface that publishes a page), the step names its
  fallback, and the result is the same either way: a missing capability changes who does the work or how the
  result reaches the user, never whether there is one. Today: `close` step 5b runs a review the runtime does not
  provide inline; [[feature]] `prototype`'s state-model playground and [[improve-architecture]]'s report always
  write a file, and add a link only when something can publish it. Detail: [[improve-architecture]] § *Delivery*. *No record: a rulebook
  entry whose footprint is the prose it shapes.*
- **A ranking key that cannot discriminate must say so, not pass quietly.** Where one skill orders work by
  several keys in sequence (today [[fix-next]]'s eight), the key's input is **declared in frontmatter, never
  inferred from a title** (`theme:` on a review-intake STORY, written by `/tasks intake`, read by
  `/fix-next`), and the ranking paragraph names the key that actually broke the tie. Degeneracy is normal;
  silent degeneracy is the defect. Trade-off and rejected alternatives:
  [ADR 0008](docs/adr/0008-declare-a-ranking-key-rather-than-infer-it.md).
- **A widening switch is opt-in, read-only, and refused by name where it cannot apply.** Where a verb can
  reach beyond the repo it was invoked in — today `/tasks --across`, which collects a polyrepo's sibling
  projects — three things travel together and dropping any one re-creates the defect the switch was
  built to fix. **Opt-in:** the default run must be byte-for-byte what it is today, because sibling
  projects are independent on purpose and a verb that reaches out unasked takes that from every project
  at once to answer an occasional question. **Read-only:** a view may cross a repo boundary, a write may
  not — `pick` and `triage` therefore *refuse* the flag and **declare the refusal in their own files**,
  since a flag silently ignored by one verb is worse than one it never had (the caller reads the promise,
  not the scope — the same failure § *A flag that declares an absent capability* measures for
  `--unattended`). **Qualified on output:** ids from different repos genuinely collide — measured on a
  real 365-repo family, **343 ids exist in more than one tree and five exist in all seven** — so the
  combined view prints `<repo>/TASK-NNN` and never renumbers a file. And the scope/membership split is
  the two rules above applied together: **where** to look is a declaration (`siblings.root` in
  `.config.yml`, since nothing in a repo determines whether siblings are one level up or at the drive
  root), while **which** siblings participate is derived from the filesystem and so is recomputed every
  run, never listed. *No record: a rulebook entry whose footprint is the prose it shapes; the decision
  that produced it, with both rejected alternatives, is on TASK-130.*
- **A Human test plan step is passed, failed or not run, and only a pass is ticked.** A failed step stays `[ ]`
  with a dated `**Failed YYYY-MM-DD:**` line naming where its findings went. Every gate that reads a plan
  (`close` step 5, [[feature]] `review` Gate B) reads all three, and only *passed* counts toward `done`.
  Ticking a failure makes a failing test into permission to close, and leaving it bare reports a test run
  at real cost as never run. Unticked-plus-line rather than a new marker because it fails safe: a
  reader that predates the rule still refuses `done`. Table and example: [[tasks]] § *Lifecycle*.
  Measured: TASK-161.
- **A move into a worktree is proved, never assumed — and it has one owner.** Any skill that puts a session
  in a worktree (today `pick`, `close`, [[fix-next]]) goes through `skills/tasks/verbs/pick.md` step 6b, which
  owns the enter-then-prove mechanics; the sites point there. Record: FEATURE-001 D4, D14.
- **A divergence that is intended is accepted in the flagged item's own file, never silenced.** One rule on one target,
  with a reason and a date: frontmatter for an epic, story or task, a `decisions.md` History line for a feature.
  Accepted findings leave every warning and stay in every audit. Owner: [[roadmap]] § *Accepted divergences*. Record:
  TASK-032.
- **A pushed `task/TASK-NNN` branch means the task is taken, in every clone.** `pick` writes the signal when
  the default branch has an upstream, and [[tasks]]' Collection pass, `pick` and [[fix-next]] read it, recomputed from the branches,
  never stored. Detail: [[tasks]] § *Collection pass*. Record: FEATURE-001 D25.
- **With an upstream on a `pr-per-task` project, a gate's record goes on a `record/<ID>` branch, never into the main copy.** Under `integration: single-branch` the default branch is where everything is committed, records included, so these rules read as no upstream; the definition is `skills/tasks/verbs/close.md` step 10's (TASK-385). A container close,
  `/feature decide`, `/feature prototype` and `/feature review` commit what they wrote in a temporary worktree at the upstream and push it as `record/STORY-NNN`,
  `record/EPIC-NNN` or `record/FEATURE-NNN`. A person lands it through a PR. Left uncommitted, the record rides silently
  onto the next task branch and is never landed (measured on TASK-296). Owner of the mechanics:
  `skills/tasks/verbs/close.md` § *Closing a STORY / EPIC* step 5. Record: FEATURE-001 D31.
- **Whether there is an upstream reads one derived fact and one declared one — and each passes its own test.** The remote is derived; whether the upstream rules then apply also reads the declared `integration:`, and under `single-branch` they never do (`close` step 10, TASK-385). Under
  `workspace: worktree`, whether the default branch tracks a remote (`<default>@{upstream}`) decides whether
  `pick` and `close` may commit on it, and it is recomputed every run. The upstream **determines** the one fact
  the behaviour turns on: a local commit on a tracked default branch diverges from the remote the moment a PR
  merges there. It does not have to determine the merge policy. Whether a remote has pull requests at all is
  settled by attempting, never by inference, and an unclear case stops a merge (a park or deferral that cannot open
  its PR pushes the branch and reports it instead, since nothing is merged). Detail: `skills/tasks/verbs/pick.md`
  step 6b and `close.md` step 8. Record: FEATURE-001 D23, D25–D29.
- **Never force, prune or delete what this run did not create.** Worktree and branch removal in `pick`, `close`
  and drill cleanup uses `git worktree remove` and `git branch -d`, never `--force` or `-D`, and never
  `git worktree prune`. A refusal is reported with the path and the outstanding commands, because what a
  refusal protects (uncommitted work, a hand-made checkout, drill evidence) is exactly what forcing destroys.
  Each site restates it as a one-line invariant, which is allowed. Record: FEATURE-001 D8, D21.
- **A format one skill reads is a contract the writing skill must state too**, and where the contract is a **flag**, the lint enforces it (check 4: every flag passed to a skill verb in `skills/` must name a flag the receiving verb declares — every flag on the invocation **up to its first bare lowercase word**, and arguments of the shapes the check admits (a `<placeholder>`, a `{{TOKEN}}`, a capitalised id, `...`) may sit between the verb and the flag, so `/tasks move <ids> --to` and the `--no-plan` in `/tasks new task --from-feature FEATURE-NNN --no-plan` are both checked. Existence only, never semantics, and matched **anchored**, so `--unattend` does not satisfy a receiver declaring `--unattended`. The narrower `/skill verb --flag` form this sentence used to describe left 8 of 39 real invocations unchecked while still claiming enforcement. A flag after a bare word, as in `/beta go --real value --nosuch`, is not checked: admitting bare words would let prose match. No real invocation has that shape (TASK-278)). When a skill parses another's output, both sides record the shape — today `/specs regen` attributes a commit to the task whose id **leads the commit subject** (an id further along the subject, or anywhere in the body, is a cross-reference), so `/tasks close` says that where it composes the message. Ten further commits follow from it:
  `pick`'s **`TASK-NNN: pick`** under `workspace: worktree`, which leads with the id on purpose because it
  touches only the task tree; `close`'s **`TASK-NNN: pr <n>`**, which records a PR number on the task branch and
  leads with it for the same reason; [[fix-next]]'s **`TASK-NNN: cancelled — not a defect`** and **`TASK-NNN: blocked —
  fix belongs upstream`** and **`TASK-NNN: blocked — decision pending`**, which lead with it for the same reason (the last also
  carries the task's non-controversial work, which is that task's behaviour); `close`'s **`chore: dashboard and rollups after TASK-NNN`** after a step-8
  merge; a container close's **`chore: close STORY-NNN`**; `/feature decide`'s **`chore: decide FEATURE-NNN`**;
  `/feature prototype`'s **`chore: prototype FEATURE-NNN`**; and `/feature review`'s **`chore: review FEATURE-NNN`**.
  The last five deliberately do not lead with a task id, so no behaviour is attributed to a refresh, a container flip,
  a verdict, a prototype or a review record. Recorded on the reading side alone, the writing side changes it without ever seeing the consequence, and the reader degrades silently instead of failing. The same holds for [[improve-architecture]], which reads an
  earlier run's `### Findings dropped at intake` entries and finds that run by its `source:`, so `/tasks intake`
  steps 3 and 5 state both shapes.
- **A renamed value is read in both forms permanently; only writers switch.** Where a stored value changes its
  spelling — today task status `review` → `verify` — every reader accepts the old and the new form for good, and only
  the verbs that write it move to the new one. Files written before the rename are never migrated by a sweep, and a
  reader that knew only the new form would misread every one of them silently. The sequencing is [[tasks]]
  `slicing.md` § *Wide refactors* (expand on the read side, then switch the writer; the read-side alias is permanent
  wherever some copies are out of reach, as files in consumer repos always are); the forms in force are tabled once, in `skills/tasks/SKILL.md` § *Lifecycle* → *Reading a task's
  status*. This entry is the pointer. Measured: FEATURE-003 applied it across five skills and 14 files.
- **Every `^id:` pattern ends `[[:space:]]*$`, never a bare `$`.** Task files may carry CRLF endings, and a bare `$`
  misses the `\r` in ripgrep and `git grep`, so an id scan silently undercounts and the next id minted reuses a
  number. Owner of the measurement and of why `\r?` is not the fix: `skills/tasks/SKILL.md` § *ID generation*;
  lint check 7 enforces it (TASK-206).
- **A layer artifact that would lie when empty is declared `(lazy)`, and nothing creates it.** Most of the
  universal layer is created on sight, so the exception needs saying: where an empty instance would make a
  **claim** rather than hold a place — an empty `docs/glossary.md` asserts the vocabulary was examined and
  found thin — the inventory marks the row `(lazy)` and both front doors leave it to its owner, who writes
  it on first real content. Two consequences travel with the marker, and skipping either is the whole
  defect: the scaffolder must **read the marker off the inventory**, never a copied list of which artifacts
  are lazy, or a row added later gets seeded by a door that never heard about it; and the adopter reports an
  absent one `not applicable yet`, which suppresses **the offer as well as the fill** — asking *"shall I
  create a glossary?"* is how the empty file arrives with the user's consent instead of without it. The
  marker and the state are defined once, in `skills/new-project/LAYER.md` (§ *Lazily-created rows*, and its
  § *Detect what the repo has*); this entry is the pointer, not a second copy. Claimable **only** where the
  row declares itself lazy — relabelling an ordinary absence launders a real gap into a design choice.
- **A layer artifact that only some projects take is declared `(conditional)`, and the row names the
  condition it turns on.** The sibling of the `(lazy)` rule above, and it exists because the alternative was
  measured: `LICENSE`, `.env.example` and `Dockerfile` sat outside the inventory *because* they were
  conditional, which made `LAYER.md`'s "single definition" claim false by three artifacts and — the part that
  made it a defect rather than an untidiness — left [[adopt-project]], which walks those rows and nothing
  else, permanently unable to notice a repo with no licence. **Measured 2026-09-01: five of seven consumer
  repos have none, and the survey could not raise the question.** Plain rows were rejected for the
  mirror-image reason: *absent ⇒ missing* would report a missing `Dockerfile` on every CLI and library, two
  false gaps each on three of those same seven.
  - **The condition is not always the kind, and a marker that said so was itself the defect.** `LICENSE`
    turns on **licensing posture** — a proprietary and an open-source service are the same kind and want
    opposite answers. So each row states its condition and the evidence that settles it, rather than every
    consumer reaching for one shared fact.
  - **A row asks a question about the artifact, not "what kind is this repo".** Kind labels run out and
    repos are compound: measured 2026-09-01, all three consumer repos surveyed were two or three kinds at
    once, and one declares a kind (*desktop app*) the intake enum does not offer. So a row asks *does
    anything here require an environment variable to run?* and any component answering yes settles it.
    Kind is **evidence** toward that answer, and a kind the repo **declares** outranks one inferred from
    signals — the same precedence § *Read the declaration, never infer it* sets everywhere else.
  - **`not applicable` is not `(lazy)`'s `not applicable yet`** — a library does not acquire a `Dockerfile` by
    aging, so one state is settled and the other is pending, and collapsing them loses whether anyone should
    look again. **Undetermined evidence yields `unknown` and a question in the adopter's frontier round, never
    `not applicable`** — defaulting there is how a real gap is laundered into a design choice, and the kinds
    hardest to evidence (CLI, `other`) are exactly the ones these rows exclude.
  - Marker, states and the kind signals are defined once, in `skills/new-project/LAYER.md` § *Conditional
    rows*; this is the pointer. **A row's condition and its creator must agree** — the same change that adds a
    row fixes the scaffolder line that contradicts it.
- **Universal prose ships as a token-free template, spliced verbatim — never as static text inside a
  tokened one.** Where a template mixes per-project fields with rules every project must receive
  identically, the two halves live in separate files: the tokened one is filled, the token-free one
  (today `skills/new-project/templates/CONVENTIONS-universal.md`) replaces a token at its position and
  is copied byte for byte. **Measured 2026-09-18, and the failure is invisible rather than loud:** with
  both halves in one file, two scaffold runs three months apart produced guides carrying every universal
  rule *in reworded form* — nothing missing, nothing to notice, and [[verify-conventions]] then lints
  each project against slightly different words. Splitting them took both stacks to byte-identical.
  Three corollaries, each measured the hard way: the splice happens **at the token**, because `cat >>`
  appends at end-of-file and lands the rules outside `## Conventions` where nothing lints them; the
  token-free file carries **no scaffolder-facing comments**, because "verbatim" then ships this repo's
  process notes into a consumer's rulebook (observed leaking in two of two runs); and a run that
  **cannot read** the file must stop and report rather than compose a substitute, since prose describing
  the rules is exactly what lets an agent write a plausible guide holding none of them.
  - **Where the same prose must exist in two files, both copies are marker-delimited and the lint
    compares them.** Today `<!-- comment-rule:start -->` / `<!-- comment-rule:end -->` wrap the comment
    rule in `AGENTS.md` and in `templates/CONVENTIONS-universal.md`; `skills-lint.sh` check 5 asserts
    they are byte-identical and **names which side is missing** when one is, because *"they differ"*
    sends a reader to diff two files one of which is empty. **Byte-identical rather than something
    looser, deliberately:** the whole purpose is that the fleet's rules are the *same words*, so the day
    the two must legitimately diverge is the day somebody should be stopped and made to decide, not the
    day a tolerance quietly absorbs it. The markers are the contract, so they are declared here and
    **never explained inside the shipped template** — a comment telling a consumer about a lint in a
    repo they cannot see is the defect the rule itself defines.
  *No record: a rulebook entry whose footprint is the prose it shapes; the measurements are on
  TASK-147, the check and its eight cases on TASK-146.*
- **Layer parity (hard rule):** any change that extends the **universal project layer** must update **`new-project`** *and* **`adopt-project`** in the same change. The scaffolder creates the layer for new repos; the adopter reconciles it for existing ones. Extending one without the other silently strands every project already using the skills. In practice that means editing **`skills/new-project/LAYER.md`**, the single inventory both skills consume — if a layer change does not touch that file, it is being copied somewhere instead of shared.

### Naming
- Skill folders are **kebab-case** and match their frontmatter `name`.
- **Verb-noun for action skills** (`verify-conventions`, `verify-intent`, `review-comments`, `populate-tests`, `roll-changelog`, `fix-next`, `new-project`, `adopt-project`, `improve-architecture`); **bare noun for disciplines and trees** (`tasks`, `feature`, `specs`, `roadmap`, `tdd`, `domain`).
- Verb files are named for the verb (`verbs/close.md` corresponds to `/tasks close`). **A verb whose whole behaviour fits its router row has no file** (today `/tasks help`): the File cell reads `— (this row is the whole verb)` and the row states everything the verb does. Keep a file wherever it holds text that lives nowhere else, such as a fixed menu (`/specs help`, `/feature help`); folding that only moves it (TASK-261).
- Artifacts use `EPIC-NNN` / `STORY-NNN` / `TASK-NNN` / `FEATURE-NNN`, zero-padded to three digits.

### Testing
- Tests: **`.github/workflows/skills-lint.sh`**, run by CI — ten numbered checks: frontmatter (1), every `[[link]]` resolves (2), files a `SKILL.md` references exist (3), cross-skill flags (4), the two universal-conventions copies match (5), install roots (6, advisory), `^id:` patterns survive CRLF (7), shell scripts stored as LF (8), `.ps1` files ASCII or BOM-marked (9), and `docs/specs/` files well formed (10, FEATURE-004 D4). The script's `== N.` headers are the list; this line names them so a reader knows a check exists. Run it locally with `bash .github/workflows/skills-lint.sh`.
- **The lint may carry *advisory* sections; they never change its exit code.** A check whose remedy
  lives **outside the repo** — today check 6, install-root drift, fixed by re-running an installer —
  cannot be a blocker: no diff can clear it, and the roots do not exist on the CI runner, so making it
  fatal would leave the gate meaning different things on different machines. An advisory section still
  has to be *tested*, on its output rather than the exit code, and its negative assertions must require
  the section to have run — a "must not appear" check passes trivially when the section is deleted.
- **The bash test suite may shell out to PowerShell for Windows-only setup.** `skills-lint-test.sh`
  creates link fixtures with `ln -s`, then falls back to a PowerShell junction when that produced a
  copy — MSYS `ln -s` copies unless `winsymlinks` is set, and the repo's Windows installer creates
  junctions anyway, so the fallback tests the real artifact rather than a POSIX stand-in. Keep the
  POSIX path first so CI exercises it, and keep the fallback guarded on `cygpath` being present.
- **A green local run is not a green gate, because the gate runs on Linux.** Measured on TASK-252: for
  two weeks every close here passed the lint under Git Bash while CI failed 39 of 67 cases on
  `ubuntu-latest`. A literal carriage return inside `skills-lint.sh` made git class the file as binary,
  so `eol=lf` stopped normalising it and CRLF endings reached the repo. Check 8 now fails on a CR inside
  a line of any `.sh` file and on any script the index stores other than as LF. A CRLF *working copy*
  passes, because git normalises it on commit. In a regex, write a CR or a tab as an escape (`\r`,
  `\t`), never as the raw byte.
- **A `.ps1` is ASCII, or carries a UTF-8 BOM.** Windows PowerShell 5.1, the host a stock Windows machine runs
  `.ps1` files with, reads a BOM-less script in the system code page. One `—` in a string therefore broke both
  installers with 2 parse errors, while every test, run under pwsh 7, passed (TASK-282). Check 9 fails any `.ps1` in
  the tree that has non-ASCII bytes and no BOM (UTF-8 or UTF-16). Prefer plain ASCII: an editor that does not preserve a BOM drops it
  silently, and the check then fires on the next commit rather than on the machine of the next installer.
- **The lint has its own tests** — `.github/workflows/skills-lint-test.sh`, cases over a throwaway fixture, run by CI *before* the lint. **Each case's label opens with the check it pins** (`[2] unknown wikilink`; `[pre]` for the tree and skill-folder guards, `[all]` for a case every check shares), so a case deleted in a refactor leaves its check visibly thinner. **The guide carries no count**: one hand-copied here moved twelve times and was stale between most of them (TASK-029). Count them without running anything: `grep -cE '^ *case_(is|says|silent|fails_saying) ' .github/workflows/skills-lint-test.sh`. A new case takes its check's label. It is the repo's only gate, so a silent regression in it disables checking entirely with no signal. A change to `skills-lint.sh` is not done until a case here fails without it.
- **A skill instruction that names a shell command and a rule for reading its output is pinned by a cold drill,
  never by CI.** The category is narrow on purpose: a command plus a reading rule (`LAYER.md`'s porcelain probe is
  the instance), not skill prose in general, which is judgement. CI cannot run the prose an agent reads, so a
  script would test its own shell copy of the rule and stay green while the prose regressed; a lint tripwire on the
  sentence would fail every legitimate rewording instead. So a change to such an instruction is drilled against its
  recorded cases — for the porcelain rule, the seven in TASK-084's table, where the old prefix-list reading scores
  4/7 and the rule 7/7 (TASK-084).
- **The lint is the floor, not the ceiling.** A skill's real test is a **drill**: install it and run it end-to-end against a real repo. Every non-trivial skill change carries that drill as its `## Human test plan`. **What a drill is, and when it is worth its cost, is `skills/populate-tests/SKILL.md` § *The cold drill*** — this repo's product is prose an agent reads, so the reader must be **cold** and the brief must withhold the plan's expected answer, or the test degrades into a confirmation. That section also owns the fixture rule that bites here constantly: **a change justified by naming a repo cannot be drilled on that repo**, and its twin, **a skill's examples are invented, never copied from a repo it is drilled on**, and this repo's habit of measured justification disqualifies fixtures faster than any other. Pointer, not a second copy.
- Every new skill gets at least one lint-visible invariant (resolvable links, present frontmatter) and a drill recorded on its task. Its task also upgrades every plain-text mention of the new skill in `skills/` to a `[[link]]` (§ *Framework / stack*, cross-skill references).
- **A drill record names how its runner was obtained** — the command, the working directory, and the result of the coldness check. *Cold* is two conditions, not one: the brief withholds the change, **and** the runner's context does not already hold the subject. The second is not controlled by the brief and is not closed by changing repository — this repo's own skills are installed at user level, so every agent on the machine holds them. `skills/populate-tests/SKILL.md` § *Acquiring a cold runner* owns the channels, the confirmation signals and the measured instance; this is the pointer. Recording only the brief is what made TASK-079's first two readers permanently unclassifiable.

<!-- comment-rule:start -->
### Comments

Write the comment the code cannot carry, and nothing else. Judge each line by **what it carries, not how many there are**: a long block where every line earns its place is correct, and a comment restating the line below it is not.

**The test — delete the line, then ask where its content already lives:**

| It already lives… | Then |
|---|---|
| in the code itself — the name, the type, the signature, the line below | delete it; if the comment was compensating for a bad name, fix the name |
| in version history — the commit message, `git blame` | delete it; that is what the history is for |
| in the ticket — `tasks/` | delete it; if the work is not filed yet, file it (`/tasks spawn`) and then delete it |
| in a decision record — `docs/adr/`, the feature's `decisions.md` | delete it, or leave one line pointing at the record |
| in the project's own guide — `CLAUDE.md` § Conventions, or wherever this project records its standing rules | delete it, or leave one line pointing at the section |
| **nowhere** | **keep it, at whatever length it takes** |

Only *nowhere* survives, and it survives at **any** length. *Nowhere* means the content has no home but this comment — not merely that nobody has written it down yet. Content belonging in one of the first five rows goes there first, then the comment goes. Never delete the only copy of something: relocate it, then leave the pointer.

**A pointer is not a copy.** One line naming where the rest lives is what makes the destination reachable, and it always survives — a test comment naming the finding it pins and the mechanism it proves, a line citing the record that explains a choice. What fails the test is reproducing the content here.

**A doc comment is a published output, and its content is still checked.** A docstring, XML doc or JSDoc block is not commentary, so it survives even where it restates the signature — the published documentation needs it and a build may require it. It carries nothing else this section bans: judge each of its lines by what it adds beyond the signature. A line that adds nothing goes — unless the tag is structurally required, and then **fill it rather than delete it**. An empty `@param tolerance the tolerance` is the violation; the fix is saying what the caller cannot read off the type.

**These four are always violations, and none of them is about length:**

- **A changelog** — "2025-03-04 added X; 2025-05-11 renamed Y". Version history already has it.
- **A QA log** — "tested 3.4.2025, works". That belongs in the ticket, or in a test that asserts it.
- **A rationale essay above a declaration** — the paragraph arguing why this approach beat the alternatives. That is a decision record.
- **Ten lines of prose above one property, const, enum member or field.** The length is the symptom; the violation is that nine of them restate the name. The same ten lines above an algorithm whose correctness is not visible from the code are correct.

**Never report a comment for being long.** A thirty-line block explaining a non-obvious algorithm, a protocol quirk, or why the obvious implementation is wrong is compliant — every line carries something the code cannot. Comments that pass this test usually come out short, because most content has somewhere better to live; that is an outcome of the test, never a limit on it. Length is a reason to look, never a finding by itself.
<!-- comment-rule:end -->

**This repo's own scripts have been walked block by block against the rule, and the surviving
findings are named below.** Not an exemption — a measurement anyone can re-run.

**The question this answers is the rule's own: delete the line, then search for where its content
already lives.** Saying so is load-bearing, because the first attempt (2026-09-19) answered a
*different* question — it counted lines and read the two largest blocks for rationale — and passed
everything. The destination search then found four real findings inside `skills-lint.sh` alone, none
of them length findings. A table is evidence for the question it answered and for no other.

**A file passes when no finding is raised by both of two cold readers.** Each reader gets this guide
*minus this whole measurement block* — from *"This repo's own scripts have been walked"* to the record
line below, since the prose
argues particular verdicts as much as the table does — plus all six scripts and nothing else, and applies
§ Comments above. A destination outside what the reader was given is reported *could not find*, never
assumed. A finding one reader raises and the other passes is recorded on the task that
ran the drill, not held against the file. Why agreement and not zero: every drill surfaces something
smaller at the margin, so "no finding from anyone" never terminates, and two independent readers agreeing
is what separates a finding from a taste (FEATURE-002 D10). Obtaining a reader that is actually cold:
`skills/populate-tests/SKILL.md` § *The cold drill*.

| File | Verdict under the destination search | Lines | Comment lines | Longest run |
|---|---|---|---|---|
| `.github/workflows/skills-lint.sh` | **passes** — TASK-252's last reader pair agreed on nothing here; checks 8, 9 and 10 added since, and TASK-278's two check-1 comments (mechanism, and a pointer to the measurement) TASK-290's check-10 pointer and TASK-391's `strip_noise` line-number note and TASK-399's two (the `strip_noise` self-test, check 10's capture) not yet walked by a pair | 443 | 125 (28%) | 22 |
| `.github/workflows/skills-lint-test.sh` | **passes** — TASK-252's last reader pair agreed on one comment (its own check-8 note), cut to a pointer; two more cut by the pair before; TASK-278's two case-group comments, TASK-029's one, TASK-290's one and TASK-399's one not yet walked by a pair | 647 | 105 (16%) | 7 |
| `pi-install.sh` | **passes** — mechanism and pointers only; the restated line removed by TASK-166 | 49 | 6 (12%) | 5 |
| `pi-install.ps1` | **passes** — same shape as `pi-install.sh`; TASK-277's `Resolve-Real` comment is mechanism | 61 | 5 (8%) | 4 |
| `install.sh` | **passes** — mechanism and pointer only (TASK-148); TASK-277's Git Bash line is mechanism too | 46 | 6 (13%) | 5 |
| `install.ps1` | **passes** — same shape as `install.sh` | 55 | 5 (9%) | 4 |

Counts re-measured 2026-11-15 (twentieth time — after TASK-399) with `wc -l` and `grep -cE '^[[:space:]]*#'` — **which counts the
shebang**, so a re-run excluding `#!` gets 124 / 104 / 5 / 5 for the four shell scripts and will look
stale unless it uses the same command. Longest run is the longest unbroken sequence matching that
same pattern. The counts are context for where to look; they are **not** the verdict, and the
2026-09-19 row for `skills-lint.sh` (288 / 123 / 35) had already gone stale through ordinary edits
while its verdict still read as current — which is the second reason a count cannot carry one.

**Nothing here passes or fails on length, and `skills-lint.sh` is the case that shows it.** Its longest
block survives at whatever the *Longest run* column says; the two cut by TASK-154 were 5 and 4; and one-line comments survive
throughout. Length predicts nothing in either direction — which is the point, and is why the verdict
column exists and the count columns are context. The block above `ARG_RE` argues what an argument may
look like and why widening the match would reopen a false positive; the `##`-not-`#` note in
`check_root` explains that shortest-prefix removal takes the *first* occurrence of the repo name, so
a `<repo>/wt/<repo>` layout yields the wrong tree. **Named, not cited by line** — the two previous
versions of this sentence carried offsets, and both went stale inside the very commits that set
them. **Those mechanics live nowhere else, and
the distinction matters:** FEATURE-001's worktree-location *decision* is recorded in its own ledger
(D5/D5a), so claiming the comment is the only copy of *that* reasoning would argue against the very
row of the table — decision records — this rule uses to justify deleting such comments.

**A change to the rule's wording — or to its method — invalidates this table. Re-run it, do not
re-quote it.** The numbers and verdicts are evidence under one specific question; changing the
question makes them evidence for nothing. That is not hypothetical here: it is exactly what happened
between the two runs above.

*Record: FEATURE-002 (D1, D2, D3, D10, D11, D12, D13, D15). The block above is copied verbatim from
`skills/new-project/templates/CONVENTIONS-universal.md` — that file is the source, and the two must
stay byte-identical; TASK-146 makes the lint enforce it.*

### Keeping conventions current (register-on-introduce)
- When a change **introduces a new cross-cutting pattern** — a new artifact in the universal layer, a new cross-skill protocol, a new naming rule — **record it in this section in the same change**. A pattern that lives in one skill is not a convention; it is drift waiting to be copied wrong.
- If the change alters structure, update **§ Architecture** and `docs/architecture.md` too.
- `/verify-conventions` flags a change that introduced a new pattern without recording it here.

### Working rules
- **Task-first gate (hard rule):** for non-trivial work the task exists (`status: todo`, with acceptance criteria) **before any editing**, and work starts by picking it (`/tasks pick`). Editing before the task is a lifecycle violation, not a style choice. If you catch edits already made without a task, **stop**: backfill the task with honest status, then continue.
- **Plan before implementing.** A non-trivial task gets its `## Implementation plan` before work starts.
- **A rule fixed in one verb is searched for in its siblings, in the same change.** Before closing a fix to a
  rule (a command and how to read its output, a floor on a scan, how a glob matches), grep the other verbs and
  skills that do the same job for the same command or rule, and fix each one that has the old form, or say in the
  task why it differs. Measured three times on TASK-084: `/specs init` lacked the empty-scan floor `regen` had been
  given with evidence; `init` and `regen` lacked the `:(glob)` rule `verify` owned; and `LAYER.md`'s porcelain
  rule was fixed one column at a time (TASK-018, then TASK-027). Nothing mechanical notices a sibling left behind,
  so the search is the fixer's. **This does not widen the task:** the same defect in another place is the same fix,
  so the rule below on new scope does not apply to it. Name each sibling fixed in the task's Outcome, so the diff
  beyond the files its criteria named is accounted for.
- **New scope discovered mid-work gets its own task** — offer `/tasks spawn` unprompted. Never widen the task in hand.
- **A task outside a pool is filed but unranked.** A review finding belongs in a `kind: review-intake` epic or carries its `findings:` id; anything else and only `priority:` ranks it, which sinks a P2/P3 defect permanently. Measured here: 17 correct defect tasks sat in `tasks/_loose/` and `/fix-next` saw 2. **The second arm is not a loophole** — tree hygiene and meta-work about the tree *should* stay loose, because filing them into an intake epic makes that pool misreport how much of a review is left. Rule and both arms live in [[tasks]] § *A task outside a pool*; this is the pointer.
- Before flipping a non-trivial task to `done`, run the review passes `/tasks close` step 5b lists, which say which always run and which only when the diff reaches them, then address or record the findings. This `/tasks close` step **is** the merge gate; `done` means merged.
- **Nothing goes in a generated file that its verb cannot derive.** The rule above says who *owns* a
  generated file; this says what may go *in* one. If a sentence cannot be recomputed from the inputs, it
  does not belong in the output — it belongs in one of three hand-owned homes: commentary about **one
  task** goes on that task's file; cross-cutting **state or judgement** goes in the EPIC body
  (`§ State as of`); **tree-level provenance** (where this task tree came from) goes in
  `tasks/.config.yml`'s comments. Same for `/feature status`: per-feature commentary belongs in
  `idea.md` / `decisions.md`, never in the generated `status.md` or index.
  - **Why not simply give the generator a preserved region?** Because a partly-hand-owned generated file
    is the ambiguity that produces the problem: every regeneration becomes a judgement call, and the
    second copy grows back. Measured instance — `tasks/README.md` carried caveats about TASK-004 and
    TASK-018 that were *lossy summaries* of fuller records already on those task files, plus a
    verification-debt count that said "9" while `EPIC.md` said "seven". Two hand-written copies of one
    non-derivable fact, disagreeing. Deleting the copies lost nothing.
  - **Two exceptions to "run the owning verb", both from FEATURE-001.** `/tasks triage` never writes
    `tasks/README.md` inside a task's linked worktree or on a `task/*` checkout in place, whichever verb chained it, because every task branch
    committing its own timestamped dashboard is a conflict per parallel task. And with an upstream `close`
    commits **no** generated file on the default branch (D26), so the shared dashboard and rollups stay stale
    until a person runs the owning verbs and lands the result through an ordinary PR. Both are the owning
    verbs' own rules, stated in `triage.md` and `close.md` step 10.
- **Generated files are owned by their verbs — never hand-edit them.** `docs/features/*/status.md` and `docs/features/README.md` are owned by `/feature status`; `tasks/README.md` by `/tasks triage`; `docs/specs/*.md` by `/specs regen` (only `.map.yml` is hand-edited). "Keep it current" means *run the owning verb*.
- **Status changes go through their verbs, never hand-edits.** Hand-flipping `status: done` skips the gates that make the status trustworthy. **Placement is the same, as of `/tasks move`:** a task's location and its `parent:` field are two records of one fact, so they change together or they disagree — and a move has to roll up the parents on *both* sides, which a hand-edit never does. Moving a file and editing `parent:` by hand is the placement equivalent of hand-flipping a status.
- To see where things stand: `/tasks` (feature-aware snapshot) or `/roadmap` (full epic to feature to task view plus a divergence audit).
- No `Co-Authored-By:` trailers in commit messages.

## Commands

```bash
./install.sh        # link skills/ into ~/.claude/skills            (install.ps1 on Windows)
./pi-install.sh     # link skills/ + skills-pi/ into ~/.pi/agent/skills   (pi-install.ps1)
# Re-run BOTH after ADDING a skill folder — one junction is made per folder, so a new one
# has none and the skill is invisible to both runtimes. Editing an existing skill needs no re-run.
bash .github/workflows/skills-lint.sh    # run the CI lint locally
# The lint's check 6 reports install-root drift — a skill folder with no junction, a junction whose
# source folder is gone, or a junction into a tree that root was never meant to hold (a skills-pi/
# stub shadowing a runtime built-in). Advisory: it never fails the run, because the fix is an
# installer re-run or a junction removal, not a code change. Absent root (no pi installed) => it says so and moves on.
# Override the roots for testing:  CLAUDE_SKILLS_ROOT=... PI_SKILLS_ROOT=... bash .../skills-lint.sh
```

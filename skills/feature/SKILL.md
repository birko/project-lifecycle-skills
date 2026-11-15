---
name: feature
description: Per-feature/idea lifecycle for stakeholder-facing work — capture an idea, grill it into a decision tree, prototype it for stakeholders (PMs / end users), record each decision as approved / deferred / changed / removed, decompose approved ones into tracked tasks, publish a status rollup, and run a review gate. Use when the user says "/feature new", "/feature prototype", "/feature decide", "/feature decompose", "/feature pick", "/feature status", "/feature review", "novy feature", "new feature", "work on a feature", "prototype for stakeholders", "feature decisions", "stakeholder status", or wants to take a raw idea through to tracked, testable, reviewed work. `/feature pick` is the front door for an existing feature — it offers `decompose` when approved decisions have no tasks yet, and won't hand off to implementation until they do. Sits on top of [[tasks]] (decomposition + tracking) and reuses [[grill-me]] (idea interrogation) and [[code-review]] (review gate).
---

# feature

Takes a raw idea through a repeatable lifecycle and leaves a paper trail that serves **two audiences at once**: developers (what to build, how to test it) and stakeholders — project managers, end users (what was decided, why, and where the work stands).

```
new ─▶ prototype ─▶ decide ─▶ decompose ─▶ (work happens in /tasks) ─▶ status ─▶ review
 │         │           │           │                                      │          │
grill-me  pick form  stamp      /tasks new                            rollup    completeness
(interview) HTML/MD/  approved/  --from-feature                      for PMs    + human test
            spike     deferred/                                                   plans + sign-off
                                 (code reviewed per-task at /tasks close, the merge gate)
                      changed/
                      removed
```

The lifecycle is **not strictly linear** — you loop back to `decide` after a prototype demo, re-`prototype` a changed decision, or `decompose` incrementally as decisions get approved. One ordering **is** hard: implementation code never precedes `decompose` — code without a task is a lifecycle violation; stop and backfill (see [verbs/decompose.md](verbs/decompose.md)).

**Entering an existing feature: `/feature pick`.** It resolves which stage the feature is actually
at and offers the verb that unblocks it — undecided rows → `decide`, **approved rows with no tasks
→ `decompose`** (the most common stall; it outranks `/feature review`, the feature-level sign-off, but tasks already awaiting sign-off are still named first, per [verbs/pick.md](verbs/pick.md) step 6), all-tasks-done → `review` — and only hands off to
`/tasks pick` once real tasks exist. Never begin implementation straight from a feature folder;
that's the task-first gate. See [verbs/pick.md](verbs/pick.md).

## The feature list is a living artifact — keep it complete and current

The set of `docs/features/FEATURE-*/` folders **is** the project's feature list;
bare `/feature` renders it live from them. Three standing obligations:

1. **Completeness.** Every committed requirement must exist as a `FEATURE-*`
   folder (even a one-line `idea.md` stub with `status: idea`). A requirement that
   lives only in chat, a roadmap bullet, or a half-remembered plan is *not*
   tracked and will be dropped. Soft/qualitative asks ("make it look good",
   "fast") get their own feature — never fold them into another feature's bullet.
2. **Currency.** The list must reflect reality at all times: `new` adds a folder,
   `decide`/`decompose`/`status`/`review` update that feature's `status` +
   decisions, and the owning EPIC's requirement→feature table is reconciled
   whenever scope is added, changed, displaced, or shipped. Never leave the stored
   state lying about what's planned, in-flight, or done.
3. **Keep the companion docs in sync.** Two files rot silently if you only touch
   feature folders — refresh them as part of every feature transition:
   - **`docs/features/README.md`** — the features *index* (the human entry point),
     rendered from [templates/README.md.tmpl](templates/README.md.tmpl). **`/feature status`
     (all-features mode) owns full regeneration** (its step 7), and **every row write goes through it**:
     `new`, `prototype`, `decide` (a supersede included) and `review` each chain `/feature status FEATURE-NNN`,
     which writes that feature's row with the phase it computes. No verb writes a row by hand. It's the committed counterpart to the computed
     bare-`/feature` view — don't hand-maintain it freeform; it has a template and an owning verb
     now, like `status.md`.
   - **`docs/architecture.md`** — when a feature changes the system's structure
     (a new module, engine, server shape, protocol), update it. It is a *living*
     document; a scaffold-era architecture doc that still describes day-1
     assumptions is a real defect, not stale-but-harmless.

If you ever can't point to *where* a requirement is tracked, that is the bug —
create the feature folder before continuing.

## Verbs (router)

User invokes as `/feature <verb> [args]`. Read **only** the verb file matching the request, then the files it links to, as its steps need them.

| Verb | What it does | File |
|---|---|---|
| `new` | Capture an idea; grill it into a decision tree; create the feature folder | [verbs/new.md](verbs/new.md) |
| `prototype` | Build an interactive prototype for stakeholders (form decided per-feature) | [verbs/prototype.md](verbs/prototype.md) |
| `decide` | Stamp each decision: approved / deferred / changed / removed (+ rationale) | [verbs/decide.md](verbs/decide.md) |
| `decompose` | Turn approved decisions into tracked tasks via `/tasks new --from-feature` | [verbs/decompose.md](verbs/decompose.md) |
| `status` | Regenerate the stakeholder-facing status rollup | [verbs/status.md](verbs/status.md) |
| `review` | Completeness gate: all decisions built + tasks merged + human-test verification + stakeholder sign-off (code already reviewed per-task at `/tasks close`) | [verbs/review.md](verbs/review.md) |
| `pick` | Choose a feature and enter it at the right stage — routes to the verb that unblocks it (most often `decompose`), then hands off to `/tasks pick` | [verbs/pick.md](verbs/pick.md) |
| `show` | Read-only view of a feature by ID | [verbs/show.md](verbs/show.md) |
| `help` | Print the fixed menu its file holds | [verbs/help.md](verbs/help.md) |

If user types `/feature` with no verb → list all features with their decision counts + task progress (the [Collection pass](#collection-pass) rendered to stdout).
If user types `/feature help` → print the menu in [verbs/help.md](verbs/help.md) and exit.

## File layout

Features live in `docs/features/` (stakeholder-facing), **separate from** `tasks/` (dev-facing). This is the deliberate "hybrid" split: stakeholder docs and the executable test plans have different audiences and lifecycles.

```
docs/features/
  FEATURE-NNN-slug/
    idea.md            ← the problem statement + grill-me transcript distilled (stakeholder readable), with the open questions as a table whose frontier `/feature pick` resumes at — see [questions.md](questions.md)
    decisions.md       ← the decision tree with states: approved/deferred/changed/removed (+ history log)
    prototype.html     ← OR prototype.md / prototype-states.html OR a link to a code-spike branch (form decided per-feature; deleted once it has answered its question)
    status.md          ← auto-generated rollup for PMs / non-technical stakeholders (owned by /feature status — never hand-edit; re-run the verb)
```

The **human-test plan does NOT live here** — it lives inside each TASK file (`## Human test plan`), because a test plan must travel with the unit of work and be checkable at `/tasks close`. The feature folder links to tasks; tasks link back via `feature: FEATURE-NNN` frontmatter.

See [templates/](templates/) for exact file shapes.

## ID generation

`FEATURE-NNN` is its own global counter, parallel to (not the same as) EPIC/STORY/TASK. A feature is stakeholder-facing and time-boxed; an epic is an open-ended dev area of concern. To find the next ID, take the max `FEATURE-NNN`, increment, zero-pad to 3 — **over every copy of the tree that can mint one**, as [[tasks]] § *ID generation* names the copies, with its plain command forms and its "say what was unseen" rule. The only differences here are the path (`docs/features/`) and the pattern (`^id: FEATURE-[0-9]+[[:space:]]*$`, the line every `idea.md`/`decisions.md` carries). A max read from one copy gives two features started in parallel the same number.

## Where `docs/features/` lives

Same project-root resolution as the [[tasks]] skill's shape detection: walk up to the project root (`*.slnx`/`*.sln`, then `.git`). Place `docs/features/` under the project root. In a polyrepo family with an aggregator repo (see the tasks skill's shape-detection override), a cross-cutting feature lives in the aggregator's `docs/features/`; a sub-project feature lives in that sub-repo's own `docs/features/`. If `docs/` doesn't exist, create `docs/features/` (don't disturb existing docs).

## Decision states (the core model)

Every idea, after grilling, is a set of **decisions**. Each carries exactly one state:

| State | Meaning | Generates tasks? |
|---|---|---|
| `approved` | Stakeholder said build it | ✅ yes, at `decompose` |
| `deferred` | Good idea, not now (note the unblock condition) | ❌ no (revisit later) |
| `changed` | Approved but altered from the original idea — record the delta | ✅ yes (the changed form) |
| `removed` | Rejected / out of scope / out of budget | ❌ no |
| `proposed` | Default fresh state straight out of `grill-me`, awaiting `decide` | ❌ not yet |

State changes are **append-logged** in `decisions.md` (a history block under the table) — you keep *why it changed and when*, not just the current value. This is the tracking requirement: more than a changelog of code, it's a ledger of intent.

### Tracking decisions as they evolve (any stage, any trigger)

**Track by impact, not by source** — a choice is ledger-worthy if it changes observable
behavior, scope, contract, or a recorded decision, *even when the agent (not a human) made the
call mid-implementation*. Rows stay live (rewritten to the current form); History is append-only;
parameter tuning records only the settled value; reconcile before committing and before
`/feature review`. The full rules live in [decide.md § Deciding rules](verbs/decide.md) — the
verb that owns stamping.

## Feature status (coarse) vs. phase (derived)

`idea.md` carries a coarse `status:` — the single stored lifecycle marker — with exactly these values:

| `status` | Set by | Meaning |
|---|---|---|
| `idea` | `new` (initial); `decide` (a change to a `done` feature that is not built yet) | captured; not yet built |
| `review` | `review` (gate opened, code/tasks complete, human sign-off pending); `decide` (a built change to a `done` feature) | **built but NOT signed off** — verification debt; never call this "done" |
| `done` | `review` (all gates pass + sign-off) | shipped and signed off |
| `dropped` | `decide` (when every decision ends `removed`) | feature killed; no work generated |
| `superseded` | when a feature is re-homed into another (scope moved, not killed), by `/feature decide` step 4 | requirement still lives, but tracked elsewhere; add `superseded-by: FEATURE-NNN` and keep the folder for the audit trail |

A feature whose code/tasks are complete but whose human/visual sign-off hasn't
happened carries **`status: review`** — *not* `idea` (it's built, and `idea` claims nothing is) and
*not* `done` (it's not signed off). This is the first-class coarse marker behind the
no-"done-pending" rule below, and it mirrors the [[tasks]] skill's `verify` task status.

`status.md` shows a richer **phase** (`idea · prototyping · deciding · building · review · done`) that `status` does **not** duplicate — phase is *derived* by the `status` verb from the data (decisions + task progress) and the coarse marker. For a killed or re-homed feature the phase simply **mirrors the coarse marker** (`dropped` / `superseded`) — those two are terminal mirrors, not derivable phases, so the full rendered set is the six derived values plus the two mirrors. Stored marker = `status`; computed display = phase. Don't hand-maintain phase.

### `done` means signed off — there is no "done, pending"

A feature is **`done` only after the `review` gate passes, including the human visual/manual
sign-off** (Gate B/C — enforced in [review.md](verbs/review.md)). Code merged + tests green is
phase `review`, never `done`, and never a hybrid like "✅ done (sign-off pending)" — in *any*
artifact or chat reply. If sign-off hasn't happened, the word is **`review` / "awaiting
sign-off"**.

### Verification debt surfaces first — before any new scope

In every rendering (bare `/feature`, `show`, the `status` digest, the index, [[roadmap]]) and **any
"what's next?" answer**, debt features lead the output, above every other feature. **A debt feature is
one in phase `review`, or one with at least one linked task awaiting sign-off** (`verify`, or the older
`review`, read per [[tasks]] § *Lifecycle*), **whatever its phase.** Within the group, keep the phase
order (`review` before `building`). A line with waiting tasks names their count:
`building · 2 tasks awaiting sign-off` (`1 task` when there is one). Never headline "all shipped" while
a debt feature exists; state the pending sign-off as the next action first.

**Why the lead keys on tasks as well as phase.** The two answer different questions. Phase answers *is
the feature built?*, and [status.md](verbs/status.md)'s rule 2 keeps it honest by reading `building`
while a new row waits to be decomposed. Debt answers *is someone's sign-off waiting?*, which is a fact
about tasks. Keyed on phase alone, a feature parked at `review` with `verify` tasks dropped out of the
lead the moment a stakeholder asked for a change. Keeping `review` until sign-off was rejected because
it lets the label claim an unbuilt change is built. Letting such a feature sort with other `building`
features was rejected because its waiting tests would surface only after decompose. Phase `review`
stays in the set, because a feature whose tasks are all `done` still owes its own sign-off. (TASK-323,
decided by the user 2026-11-04.)

## Collection pass

Shared by the bare-`/feature` listing and `status` — and **owned by [[roadmap]]**, not here.
Run the [[roadmap]] skill's [Cross-tree pass](../roadmap/SKILL.md#cross-tree-pass-shared-engine)
and consume its output model; don't re-implement the enumeration or the join. Its step 2 already
reads each feature's decision counts by state, coarse `status`, phase, title, and `## Prototype`
line; step 3 joins tasks via `feature: FEATURE-NNN` back-links. Two feature-side notes:

- Bucket each feature's tasks by status (todo/in-progress/review/blocked/done/cancelled) from the
  model's task collection, reading each task's status in both forms as [[tasks]] § *Lifecycle* defines
  them: `verify` buckets as `review`, and a blocked task keeps its own state. This is the **task** status,
  not this feature's own `review` marker in `idea.md`, which is a separate vocabulary and does not
  change. The `review` bucket matters: phase derivation needs it, and so does verification-debt
  ordering, which reads its count per feature (§ *Verification debt surfaces first*).
- The model's `divergences` come along for free — the bare-`/feature` listing may surface them
  (one `⚠ DV<n>` mark per affected feature), same rules as `/roadmap --check`.

One engine, many renderers: [[roadmap]] owns the join + divergence rules; this skill only renders
feature-centric slices of the model.

## Conventions

- **No `Co-Authored-By:` trailers** in commits this skill produces (user preference).
- PowerShell-compatible (no `2>/dev/null`, no inline `VAR=x cmd`).
- A decision row is never deleted — `removed` is a state, not a deletion. The ledger must stay auditable for stakeholders.
- Don't invent decisions the user/stakeholder never made. `proposed` rows come only from the grill or explicit user input.
- Stakeholder-facing files (`idea.md`, `status.md`, `decisions.md`) avoid code jargon — a PM or other non-technical stakeholder reads them. Decisions carry no file paths and no code; the one exception, a trimmed and marked prototype-derived snippet, and its four-part test live in [decide.md](verbs/decide.md) § *Deciding rules*.
- **Never silently displace planned scope.** When a new feature reuses a planned slot (an epic's story line, a roadmap entry, an ID) or a feature is renamed/re-scoped, the *original* scope must be **re-homed into its own tracked feature/story**, not overwritten. A requirement that was once on the roadmap and is no longer tracked anywhere is a regression in the plan. (Failure mode this guards against: a planned story's slot is renamed or reused for new scope, and the original requirement silently disappears until someone notices it's gone.) When in doubt, keep a requirement→feature traceability table in the owning EPIC and reconcile it whenever the roadmap shifts.

## Related skills

- [[grill-me]] — idea interrogation; its output is the proposed decision tree at `new`.
- [[tasks]] — decomposes approved decisions into tracked tasks via `/tasks new --from-feature`; `/feature pick` hands work off to `/tasks pick --feature FEATURE-NNN`, and `/tasks spawn` sends mid-work discoveries back into this ledger (new `proposed` row → `/feature decide`).
- [[code-review]] — correctness review at `/tasks close` (per-task merge gate); `feature review` may run cumulative diff for cross-task seams.
- [[security-review]] — security pass. Runs **conditionally per task** at `/tasks close` when that diff touches a security surface; Gate A's cumulative pass here is *optional* and catches cross-task seams only — it never backstops the per-task pass.
- [[verify-conventions]] — adherence lint; runs alongside `code-review` at close and review gates.
- [[review]] — PR diff review at `/tasks close` merge gate.
- [[populate-tests]] — test coverage; field-found bugs route back here as regression specs.
- [[specs]] — harvested capability specs; `/feature review` Gate A checks each decision landed in a spec (`shaped-by:`), treating a spec whose `shaped-by-derived:` is false/absent as *unknown* rather than as a miss.
- [[roadmap]] — owns the canonical Cross-tree pass (collection + divergence rules); this skill's listing delegates to it.
- [[new-project]] — scaffolds `docs/features/` and seeds the lifecycle at project birth.
- [[handoff]] — `idea.md` + `decisions.md` is a feature-scoped handoff.

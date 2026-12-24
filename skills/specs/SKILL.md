---
name: specs
description: Harvest-with-diff-review specification generation — scan the codebase and (re)generate capability specs under docs/specs/ (SHALL requirements + Given/When/Then scenarios grounded in what the code actually does), then review the spec diff as an intended-vs-unintended behavioral-change check. Use when the user says "/specs", "regen specs", "regenerate specs", "write specs for area X", "spec the codebase", "spec an area of concern", "are the specs stale", "spec drift", "vygeneruj specifikacie", "specka", after a story closes ([[tasks]] close offers a scoped regen), or when onboarding/review needs a behavioral map of an area. Specs are generated FROM code (never stale by construction), stamped with generated-at commit + sources + shaped-by feature provenance. Tech-agnostic — works on any project with a docs/ folder. [[roadmap]] audits spec drift; [[feature]] review checks decision→spec landing.
---

# specs

Capability specs **harvested from code, reviewed as diffs**. The code is the source of
truth; each spec is a regenerable behavioral map of one capability ("area of concern").
Regeneration is never a silent overwrite — the spec diff is presented and judged:
*was this behavioral change intended?* An unexpected diff is a **finding**
(unintended behavior change), not documentation churn.

Not spec-first: intent lives in [[feature]] decisions / task acceptance criteria;
this skill records *actuality*.

## Verbs (router)

User invokes as `/specs <verb> [args]`. Read **only** the verb file matching the request, then the files it links to, as its steps need them.

| Verb | What it does | File |
|---|---|---|
| `init` | Discovery pass — propose the area map (`.map.yml`), optionally grill it, write it | [verbs/init.md](verbs/init.md) |
| `regen` | Harvest area(s) from code → rewrite spec(s) → **diff review** → stamp provenance | [verbs/regen.md](verbs/regen.md) |
| `verify` | Read-only staleness check — which specs' sources changed since `generated-at` | [verbs/verify.md](verbs/verify.md) |
| `show` | Print one area's spec + its freshness; with no area, the area list and what is not covered | [verbs/show.md](verbs/show.md) |
| `help` | Print the fixed menu its file holds | [verbs/help.md](verbs/help.md) |

Bare `/specs` → run [verify](verbs/verify.md) in summary mode (the fastest "where do specs stand" answer).
No `docs/specs/.map.yml` in the project, **or one whose `areas:` list is empty** (the [[new-project]] scaffold seeds exactly such an anchor at birth) → print `No usable spec map — run /specs init to bootstrap.` and exit (except for `init` itself, which treats an empty-areas map as a fresh discovery, not a re-discovery, and for `help`, which reads no map and prints its menu wherever it runs: the menu is how a user without a map learns that `init` exists).

## File layout (per project)

```
docs/specs/
  .map.yml            ← area → source-globs index (hand-editable; the only human-owned file here)
  <area>.md           ← one generated spec per capability
```

## The area map — `.map.yml`

The keystone for tech-agnosticism: you can't hardcode what an "area of concern" is
across stacks, so each project declares its own. Shape — this block shows a **populated map, after a run**;
the template itself makes no *determination* — it carries `coverage: unverified` and no scan figures
(see [templates/map.yml](templates/map.yml)):

```yaml
coverage: verified                      # verified | not-applicable | unverified
tracked-files-at-scan: 3884             # tree size when the scan ran — NOT a coverage numerator
coverage-drift: []                      # paths that were behavioural and unmapped; [] = none
areas:
  - name: bulk-filter-updates          # kebab-case, becomes <area>.md
    title: Bulk filter-based updates
    sources:                            # globs, project-root-relative
      - src/AbstractBulkStore.cs
      - src/IBulk*.cs
ignore:                                 # never counts as unmapped
  - "**/bin/**"
  - "**/*.test.*"
not-covered:                            # optional, hand-written: jobs no area covers, and why
  - job: Data migrations
    why: run by hand from the ops runbook; no code here performs them
```

Rules:
- **Granularity = capability**, not class or file — `auth-session`, `lazy-initialization`,
  `bulk-filter-updates`. Typical projects land at ~5–20 areas; that range describes them and is not a target. A
  project with fewer capabilities maps exactly that many — two capabilities is two areas, a legitimate outcome
  the map records by listing them and the [init](verbs/init.md) run states — and never splits by class or file
  to reach the range. Well above it is the signal to revisit granularity. No behavioural code at all is a
  different case, `not-applicable` ([init](verbs/init.md) § *Edge cases*), unchanged.
- **A file may sit in more than one area's `sources:` when it genuinely implements more than one capability**
  — one file hosting two read models, one config file whose sections separate capabilities consume. The test:
  each sharing area must be a capability on its own, without that file; if the areas exist only because of how
  files are split, redraw the areas instead. Two consequences follow and are intended: [regen](verbs/regen.md)
  harvests the file into every sharing area's spec, so those specs may state overlapping requirements; and
  [verify](verbs/verify.md) marks every sharing area stale on a single edit to it.
- **`not-covered:` names the jobs a reader would look for and find no area for, each with why.** Optional and
  hand-written: no verb derives it, and absent means nobody listed any, never *everything is covered*.
  [show](verbs/show.md) prints it under the area list, because that list is where a reader picks an area; a gap
  recorded only in a map comment is invisible to them, and they read it as a hole. It is not `ignore`, which
  holds paths: this holds jobs. Write a job without ` — `: show prints one after it, before the reason.
- **`coverage:` and its two companions record whether the map was ever checked, how big the check was, and what real blindness it found.** Written by every [init](verbs/init.md) run; all three are overwritten each time, so a repo whose discovery is later fixed clears a stale verdict by itself.

  | Key | Value |
  |---|---|
  | `coverage` | `verified` · `not-applicable` (no behavioral code) · `unverified` |
  | `tracked-files-at-scan` | how many files git tracked when the scan ran |
  | `coverage-drift` | **a list of paths** — the files unmapped at first scan that turned out to be *behavioral*, i.e. folded into a capability area rather than into `ignore`. Empty list = none found. Absent = not computed |

  **`coverage` describes the map as written — after [init](verbs/init.md) step 4's own reconciliation, not before.** That has to be said, because step 4 both computes the verdict and fixes what it finds, and the two readings disagree: measured across four consumer maps, the pre-reconciliation reading calls all four `unverified` and the post reading calls all four `verified`. Recording the drift is what makes the choice safe rather than lossy — the earlier moment is not thrown away, it is the list.

  **`coverage-drift` is a list of paths and never a bare count, because the classification behind it is a judgement.** Deciding a file is behavior rather than housekeeping is exactly the call the surrounding rules cannot make for you — measured on `Presenter`, an `appsettings.json` carrying `Fetch.*`, `Session.*` and `Database.*` settings consumed by three existing areas is defensibly either. **A bare number states that judgement with the confidence of a measurement and leaves no trace of what was judged**, so a later reader cannot audit it or disagree with it. The paths make it inspectable; the count is just their length.
  - This is the same failure the raw unmapped count has, one level up, and it is why that count is not stored at all: `Symbio` 33 unmapped with **no** drift and `Latent` 42 with none are pure tidying, while `WorkoutTracker`'s 14 included **six real source files** — `ReplacedPeriod.cs`, `RestPrescription.cs`, `active-plan-mirror.ts`, `session-day-mirror.ts`, `plans-segments.ts`, `vh-debug.ts` — that had shipped since the map was last touched and were invisible to every regen in between. Ranked by raw count those come out backwards. Ranked by the drift list they do not, *and* you can see which files earned the ranking.

  **`tracked-files-at-scan` is the size of the tree, not a coverage numerator.** Named at length on purpose: a `coverage-`prefixed count sitting beside `coverage: verified` reads as *"147 of 147 covered"*, which is not what it says and not a number this file carries at all — the verdict is categorical, and there is no percentage anywhere in the schema. What the size is for is re-running the check by hand later: if the tree is still that size, the scan can be reproduced.

  **An absent key is unknown, never good news.** A map with no `coverage` predates the field and reads `unverified`; missing companions read as *not computed*, not as zero or empty — the same reading `regen` gives a missing `shaped-by-derived`. Keys rather than comments because a consumer must be able to branch on them — **not** because comments are disposable: [init](verbs/init.md) step 6 forbids the re-render that would drop the map's hand-written rationale, and an existing map is edited in place. Distinct from an empty `areas:` list, which is already treated as *absent* everywhere: these exist for a map that looks populated while nothing checked it.
- **What the scan covers: every file git tracks.** Not "the source folders" — the whole tracked tree, `ignore` then removing what does not belong. This has to be stated because *unmapped* is meaningless without it, and every reader so far has had to guess. **Measured 2026-09-01** across four consumer maps: each reaches zero-unmapped only once it explicitly ignores `docs/**`, `tasks/**`, `*.md`, `**/*.csproj` — entries that are pointless unless those files were in scope to begin with. Untracked files are out of this scan (a harvest reads the working tree instead, [regen](verbs/regen.md) step 2): git is the arbiter of what the project consists of, and a build artifact nobody committed is not source. **One exception, and only when a caller names the files:** a verb that has just written files it will offer to commit passes their paths to [init](verbs/init.md), which counts them as tracked. Today the caller is [[adopt-project]], which chains `init` mid-run and commits nothing until its closing offer. Without them, the map is built over a repo the next commit no longer matches. **A count you cannot reproduce is the defect** — two runs disagreeing about the universe disagree about the verdict.
- **Match every glob as a git pathspec with `:(glob)`.** A pathspec is not a glob unless you say so, and the default lets `*` cross `/`, so `src/**/*.cs` silently misses a file sitting directly in `src/`. [verify](verbs/verify.md) § *Pathspecs are not globs* owns this rule and carries the measurement — 47 of 74 source globs in one aggregator had files at their root, 124 files the check could never see. It binds **every** verb that resolves a glob, not just `verify`: the same `**/*.props` either does or does not match a root-level `Directory.Build.props` depending on this one choice, and a map author writing `ignore:` entries assumes the `:(glob)` reading.
- **A dot-prefixed path is an ordinary member of the scan, not implicit noise.** Only `.gitignore`, `.gitattributes` and `.editorconfig` are skipped without being named; everything else needs an explicit `ignore` entry to leave the scan. **Skipped means they need no area and no `ignore` entry, not that they leave the tree**: `tracked-files-at-scan` counts them like any tracked file, so the size is what `git ls-files` counts (plus a caller's written paths) and a later hand check reproduces it without knowing this list. The repos settle this rather than taste: `WorkoutTracker`'s map already carries `.claude/**`, which its author would not have written if dot-directories were skipped anyway — and `Symbio`, whose map lacked that entry, had **12 committed `.claude/skills/*.md` files** sitting unmapped and invisible. Treating them as implicitly out of scope is how a repo that commits real content under a dot-directory gets silently under-covered.
- **Unmapped code is a flag, not a silence.** `regen` and `verify` report project sources
  matched by no area and no `ignore` glob — the map grows with the project instead of
  silently under-covering it.
- The map is **hand-editable**; spec bodies are **generated** — regen overwrites them
  (after diff review). Don't hand-edit spec bodies; fix the code or the map.

## Spec format

See [templates/spec.md](templates/spec.md). Frontmatter carries the machine-checkable stamp:

```yaml
---
area: bulk-filter-updates
generated-at: <commit sha of HEAD at harvest time>
generated-on: YYYY-MM-DD
sources: [<resolved file list>]
source-commits:             # ONLY when sources glob outside this repo (polyrepo aggregator)
  ../Sibling.Repo: <that repo's HEAD at harvest time>
shaped-by: [FEATURE-012]    # append-only feature provenance, machine-written
shaped-by-derived: true     # was the above computed, or never filled? (absent = never)
shaped-by-unresolved: 0     # feature-linked tasks that left no evidence; derived≠complete
harvest: partial            # ONLY on a spec not fully harvested since generated-at (see below)
---
```

**`harvest: partial` keeps an incompletely re-read spec stale.** `generated-at` then names the last *full* harvest,
and [verify](verbs/verify.md) anchors on it alone instead of on the spec's own last commit, so every source change the
partial write did not read is still reported. Without the marker that commit becomes the anchor and the area reads
fresh: measured on Birko.Framework (2026-12-23), a partial respec left `views-and-aggregation` reading fresh for five
weeks while 94 commits touching 46 of its sources went unharvested, and kept requirements contradicted the code.
Write it whenever a spec body is changed by anything short of a full harvest (a respec of named requirements, a
re-read of part of an area) **and** sources changed since the anchor that the write did not read. Leave `generated-at`
where it was. A respec of exactly the change just made, on an area that was fresh before it, reads everything that
changed and needs no marker. Only a full [regen](verbs/regen.md) removes it.

Body: `## Purpose` → `## Requirements` (`### Requirement:` blocks, each stated as
"The system SHALL …", each with one or more `#### Scenario:` Given/When/Then blocks).
Scenarios are **mandatory** — they're the join point [[populate-tests]] will consume
(scenario ↔ test case).

**Stable-wording rule:** when regenerating, read the existing spec first and change
only what the code contradicts. The diff must mean "behavior changed", not
"the harvester rephrased everything" — a noisy diff destroys the review's value.

## Shape detection — where `docs/specs/` lives

The [[tasks]] skill's project-root walk (`tasks/.config.yml` marker → solution
file → `.git`), **the walk only**: never its ambiguous branch's question, and never a `tasks/.config.yml` write — this
skill owns `docs/specs/`, not `tasks/`. When nothing is found, use the current directory, and report the root as
inferred. Polyrepo note: when a repo family has an aggregator (see the [[tasks]]
skill's shape-detection override), each sub-repo carries its **own** `docs/specs/` next
to its CLAUDE.md; cross-cutting specs (contracts spanning projects) live at the
aggregator. A cross-cutting story regens per affected project (driven by its epic's
`affects:` list), never one merged tree.

## Provenance & cross-links

Features are the *why*. The `shaped-by:` link is computed at regen time (regen step 5a)
from tasks' `feature:` frontmatter, joined to the area through **evidence** — the files
each task's commits/PR actually touched, intersected with the area's `sources`. Never
inferred from names or dates: an unresolvable task contributes nothing.

**Evidence means authorship, not mention.** Two independent rules carry that, both stated in
regen step 5a. **Only landed work counts:** the commit must be reachable from the harvested
history — checked, not assumed, since a `pr:` can point at an unmerged branch — and where the
evidence is only *inferred* from a commit message, a task whose state says the work never landed
is not evidence however many commits name it (step 5a resolves those states from [[tasks]]'
vocabulary rather than listing them here). A declared `pr:` outranks the state field: a state that
disagrees with a reference that landed is a contradiction to report, not grounds to discard it.
**Only a subject attributes:** where the trail falls back to commit messages, the task id must
lead the commit **subject** — a body that merely names a task is cross-referencing it,
not implementing it. The strictness is deliberate: a false `shaped-by`
entry makes [[feature]] `review` Gate A **pass** on a decision that never shipped, whereas a
missing one stays visible as a gap and shows up in `shaped-by-unresolved`.

`shaped-by-derived:` records whether that computation ran at all, because `shaped-by: []`
otherwise conflates "no feature shaped this area" with "nobody ever computed it". Absent
key = never derived; consumers must treat it as unknown, not as an empty answer.

`shaped-by-unresolved:` then says **how completely** it ran — the number of feature-linked
tasks that left no evidence at all. `derived: true` is not a completeness claim, and
without the count a list built from a fraction of the trail is indistinguishable from a
thorough one (the same conflation, one level down). Read the two keys together: `true` + `0`
is a real answer; `true` + a large count is a partial one, and DV8 says so rather than
reporting the gap as a feature that never shipped its spec.

Backward: open the feature's `decisions.md`. Forward: [[feature]] `review` Gate A greps
`shaped-by:`. Drift audit rules live in [[roadmap]]; `verify` provides the staleness
primitive.

## Conventions

- **Specs describe what IS — bugs included.** If harvesting reveals behavior that looks
  wrong, spec it as-is *and* raise it in the diff review as a suspected bug (offer
  `/tasks new`); never silently spec around it or "fix" the spec to match intent.
- **Diff review is the point.** Never `regen` with silent overwrite; every behavioral
  change in the diff gets classified: matches an approved decision / intended anyway /
  unexplained → finding.
- Read-only verbs (`verify`, `show`) never write. Stdout only — no persisted status
  mirrors (same rationale as [[roadmap]]'s stdout-only rule).
- **No `Co-Authored-By:` trailers** in any commit this skill produces.
- PowerShell-compatible commands (no `2>/dev/null`, no inline `VAR=x cmd`).

## Related skills

- [[tasks]] — `close` on a STORY offers a scoped `/specs regen --story STORY-NNN`; the bare-`/tasks` snapshot shows the `specs: N stale` slice via [[roadmap]].
- [[feature]] — record of intent; `review` Gate A checks each approved decision landed in a spec (`shaped-by:`). A decision with no spec landing = incomplete feature — **but only once `shaped-by-derived:` is true**; against a never-derived spec the gate has no answer, not a negative one.
- [[roadmap]] — owns spec-drift divergence rules (DV7/DV8) in its Cross-tree pass; calls this skill's `verify` staleness logic. One engine, many renderers.
- [[new-project]] — seeds `docs/specs/.map.yml` at project birth (stack scaffolding skills that chain through it inherit the seed).
- [[grill-me]] — optional interrogation of the proposed area map during `init`.
- [[populate-tests]] — future consumer: spec scenarios as the coverage ledger's source ("scenario with no covering test" as a mechanical gap). Not wired yet — don't couple.

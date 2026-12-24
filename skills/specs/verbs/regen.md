# /specs regen — harvest, diff-review, stamp

Regenerate spec(s) from code, present the spec diff as a behavioral-change review, stamp provenance. This verb is the heart of the skill — **never** a silent overwrite.

## Args

- `<area> [<area> ...]` — regen the named area(s) from `.map.yml`.
- `--all` — every area in the map (fan out; see step 3).
- `--unattended` — **no person is present to answer anything** (decided by the user, 2026-11-17, TASK-405). Passed by
  [[fix-next]] step 7, which runs this verb with nobody watching. It is a **declared** flag and never inferred: whether a
  person is watching is not readable from the repo, and a run that guesses wrong either waits on a question nobody will
  answer or takes a no-answer outcome over a person who would have answered. With it, no question below is **put to a person**: each takes its own **No answer, or nobody to ask** outcome at
  once, except that the run itself — the agent running `regen` for a calling verb that made the change — classifies
  *Was it intended?* from that verb's task acceptance criteria, which asks nobody; without it, each question is put and waited
  on, and its no-answer outcome applies only when no reply comes. **This table is the contract** — a question added to
  this verb without a row here is a defect in the table:

  | Question | `--unattended` |
  |---|---|
  | the missing-reference question (`--story` / `--feature`, below) | regenerate no area for those tasks; the `unresolved for` line |
  | *Was it intended?* (step 4) | the run classifies it from the calling verb's task acceptance criteria where that verb made the change (step 4 allows it; nothing is put to anyone); otherwise **Unexplained** |
  | the Unexplained filing offer (step 4) | regen files nothing; a caller with a task in flight spawns it itself (step 4's caller bullet); reported on step 7's findings line |
  | the suspected-bug offer (step 4) | regen files nothing; a caller with a task in flight spawns it itself, as above; otherwise `suspected bug, not filed: …` |
  | accept or reject (step 4) | the unattended accept: written only with no Unexplained entry (and never over an unparseable spec) |

  A caller with a person present ([[feature]] `review` Gate A, a person typing `/specs regen`) passes nothing. `close`
  only offers a regen and never runs one, so it passes nothing either.
- **Named areas together with `--story` (or `--feature`)** — regenerate the named areas only. The story still resolves
  its tasks, for step 5a's `shaped-by` and for the report, but adds no area and asks no question: a task whose files
  reach no named area is reported `outside the named areas: <task ids>`, and one with no resolvable reference is
  reported `unresolved for <STORY-NNN | FEATURE-NNN>: <task ids> — no resolvable commit or PR`. Naming areas is the narrower request, so it
  wins. (`close` step 11 offers `--story` alone.)
- `--story STORY-NNN` — resolve areas from the story's merged work (the [[tasks]] `close` hook passes this): read the story's tasks and resolve each one's changed files exactly as step 5a does, its state gate and reachability check included, so a `todo` or `cancelled` task leading a commit subject is a missing reference — its `pr:` when it holds a reference, otherwise the reachable commits whose subject leads with its id (on a `single-branch` project that is every task) — then match them against `.map.yml` globs. A task whose files match no area's globs regenerates nothing: report `no mapped area: <task id> — <its files>`. **Missing references** (a task neither path resolves, or one that resolves to no files) → regenerate the areas the other tasks did resolve, and ask about the rest:
  > **<STORY-NNN | FEATURE-NNN>'s tasks <TASK-NNN, …> name no commit or PR I can resolve, so I can't tell which spec areas they changed. Which areas should I regenerate for them? Mapped areas: <area, …>. Answer with area names, or "none".**

  **Area names** → regenerate those for these tasks; a name that is not a mapped area is ignored and reported `not a
  mapped area: <name>`, the rest still used. **`none`** → regenerate no area for them, and report the same `unresolved
  for` line as for no answer, ending `; none named`. **No answer, or nobody to ask:** regenerate no area for those tasks. Report `unresolved for <STORY-NNN | FEATURE-NNN>: <task ids> — no resolvable commit or PR; their areas were not regenerated`, so the caller can rerun `regen <area>` by name. Never pick areas by guessing from a title or a path a task mentions: a guessed area is a respec nobody asked for, and a missed one looks like an area with no changes. Also resolves the story's tasks' `feature:` links for step 5a's `shaped-by`.
- `--feature FEATURE-NNN` — resolve areas from all of the feature's tasks (same mechanics, the feature's id in the question and the report); used by [[feature]] `review` Gate A.
- **`--story` and `--feature` together** — the union of the two resolutions; a task in both is resolved once. The
  missing-reference question and every report line name the source each task came from (`<STORY-NNN | FEATURE-NNN>`,
  one line per source).

## Steps

1. **Find project root + load `.map.yml`**, and record `git rev-parse HEAD` as the run's starting HEAD (step 5a's
   task map is checked against it; without git there is none). Unknown area name → list valid areas and stop. **No area and no flag** (a
   bare `/specs regen`) → list the valid areas, print `nothing regenerated — name areas, or pass --all, --story or
   --feature`, and stop: a regen of every area is a choice the caller makes with `--all`, never a default. **`--all`
   with named areas** → every area, and the named ones are always harvested (step 3's re-run skip spares only areas
   nobody named); **`--all` with `--story` or `--feature`** → every area, the story or feature adding its provenance and
   reports, and the areas it resolves always harvested, as named ones are; its missing-reference question is not put,
   since every area is regenerated anyway, and the `unresolved for` line still reports those tasks.

2. **Per area — harvest:**
   - Resolve the area's `sources` globs to a concrete file list over the tree as harvest reads it (*Edge cases*):
     tracked files still on disk plus untracked ones git does not ignore (`git ls-files --cached --others
     --exclude-standard -- ':(glob)<glob>' ...`, minus what `git ls-files --deleted` lists for the same globs, for an external source run in its repo root with the glob re-rooted and its prefix restored in the paths, as
     [verify](verify.md)'s *External sources* does; a plain filesystem glob
     without git). SKILL.md's *What the scan covers* bullet (its sentence that untracked files are out) scopes the unmapped scan (step 6),
     not this list.
   - Record the HEAD this harvest reads (`git rev-parse HEAD`, and each external repo's): step 5d stamps that sha, never
     HEAD at write time, which under `--all` can come after other areas' reviews.
   - Read the **existing spec first** (if any), then the sources.
   - Rewrite the spec per [templates/spec.md](../templates/spec.md): Purpose → `### Requirement:` blocks ("The system SHALL …") → `#### Scenario:` Given/When/Then blocks. Ground every requirement in the code as it **is** — including behavior that looks like a bug (spec it as-is, flag it in step 4).
   - **Stable-wording rule:** change only what the code contradicts; keep untouched requirements verbatim so the diff means "behavior changed", not "rephrased". **Purpose too**: keep its wording unless the code contradicts it, or an area reworded every run is never *unchanged* (step 4). First-ever harvest of an area has nothing to pair (an existing spec whose frontmatter does not parse, [verify](verify.md)'s *never generated*, counts as one: there is nothing trustworthy to pair it with; step 5a's existing `shaped-by` list is recovered only when its
   `shaped-by:` line parses as YAML on its own, and step 7 reports `shaped-by not recovered: <area>` when it does not;
   with nobody to accept, such an area is not written — step 4), so step 4's review is the whole new spec: every requirement is **added**, so the long-requirement flag measures each one; none is classified or asked
   about, since there was no earlier behaviour for it to change; suspected bugs are raised as step 4 says; and the spec is written only once accepted, as any other area is.

3. **`--all` fan-out:** harvest areas in parallel via the Workflow tool (one agent per area, each returning the new spec body, its resolved file list and recorded HEADs, and its suspected
   bugs — or *too large* / *map stale* (*Edge cases*) in place of a body) where the runtime lets this run use it, by the runtime's own rule; otherwise harvest them one after another in this session, which changes the speed and nothing else.
   **Whether this counts as the opt-in a runtime asks for is the runtime's call**, never this file's: Claude Code's
   Workflow tool counts a skill the user invoked whose instructions say to fan out, so a user's `/specs regen --all`
   qualifies there. A caller that chains `regen` itself ([[fix-next]]; `close` only offers one, and a regen a person accepts from that
   offer is the person's own) is not the user invoking it: harvest those
   areas serially unless the user asked for the fan-out. Where the runtime enforces a hard cap on agents per fan-out, run the areas in batches within the cap; a size guideline,
   or a concurrency limit the runtime queues by itself, is not a cap. Then run the diff reviews **serially** — review is a human conversation, not a fan-out.
   - **Write each area as soon as its review is accepted** — in every run that covers more than one area, with or
     without `--all` (named areas, or a story or feature resolving several). Carry an accepted area through steps 5a–5d (derive,
     stamp, write) before the next review starts, so an interrupted run keeps every area already accepted; a run that wrote
     nothing until the last review loses them all (FEATURE-004 D5, after OpenSpec v1.14.1).
   - **A re-run skips what an earlier run already wrote — under `--all` only.** A named area, or one `--story` or
     `--feature` resolved, is always harvested, because naming it is the request (decided by the user, 2026-11-15, TASK-402). Before harvesting, run [verify](verify.md)'s staleness
     check for each area. An area is skipped only when all three hold: it is fresh; its resolved file list equals its
     spec's `sources:`; and **nothing it is harvested from has an uncommitted change** — `git status --porcelain --
     ':(glob)<glob>' ...` over its in-repo sources prints nothing, the same for each external source in its own repo
     (`git -C <repo root>`), and `.map.yml` itself is unmodified. Untracked files count as changes. A skipped area is
     reported `already current — <area> written by an earlier run, its sources unchanged since` and is neither
     harvested nor reviewed. Any other area is harvested as usual. The file-list comparison is what catches a map
     whose globs changed while no source file did.
     **The third condition is not optional.** `verify` does not count uncommitted edits, deliberately (its *Staleness definition* step 4),
     so its *fresh* says nothing about the working tree. Without the condition, `--all` run right after editing
     code (the normal case, see *Edge cases*) reports exactly the edited areas `already current` and never harvests
     them. With it, the skip is correct on **any** run, not only a re-run after an interruption, so nothing has to
     recognise which run this is. One cost, accepted: an interrupted run whose sources are still uncommitted
     harvests those areas again, and the stable-wording rule makes their diff empty. In a project without git the third
     condition cannot be tested, so no area is skipped.

4. **Diff review (per harvested area):**
   - **Show the diff one requirement at a time**, never as a whole-file diff, where a renamed or reworded requirement
     reads as a large change and hides the one clause that moved. Pair the old spec's `### Requirement:` blocks with
     the new one's, then list each entry under one class:

     | Class | When | Shown |
     |---|---|---|
     | **changed** | the same name in both, with any line of its statement or scenarios different | the name, then only the lines that changed, old and new |
     | **renamed** | an old block and a new block left unpaired by name whose **statements match** (identical once whitespace is collapsed) | `renamed: "<old name>" → "<new name>"`, plus any scenario lines that changed |
     | **added** | a new block still unpaired | its full text |
     | **removed** | an old block still unpaired | its full statement, so the reviewer sees what behaviour is said to be gone |

     **A rename is recognised by its text, never by its name.** Two names that look alike are not evidence: a
     replacement requirement often borrows its predecessor's name, and pairing on that hides a removal and an
     addition behind one rename (FEATURE-004 D2, after OpenSpec v1.15.0). A renamed block whose statement was also
     reworded does not match, so it shows as one removal and one addition, which is what happened to it. A block
     unchanged in name and text is not listed. A Purpose change follows in one line; it is shown and never classified, so it cannot be **Unexplained**, but the
     area is no longer *unchanged*. Stamps are not shown here and
     are never presented as behaviour: steps 5a–5d compute them after acceptance.
   - **Name every scenario a surviving requirement lost.** For each **changed** or **renamed** requirement, compare
     the `#### Scenario:` names under it before and after (a renamed one against the scenarios under its old name).
     An old scenario whose Given/When/Then matches an unpaired new one in the same block (whitespace collapsed) is a
     renamed scenario: by the stable-wording rule, restore its old name, and it is neither lost nor a change. Each other
     old scenario with no same-named scenario in the new block is listed under its requirement as
     `lost scenario: "<requirement>" / "<scenario>"`. Settle each one before anything is written, by reading the code,
     never by leaving it out quietly:
     - **The code still behaves as the scenario says** → the harvest dropped it: restore it to the new body word for
       word. A restored scenario is not a change.
     - **The code no longer does** → the behaviour is really gone: it is a change like any other, classified below
       (asked; unanswered, **Unexplained**).

     A scenario lost with a requirement removed whole is not listed separately: the removal is the change. This is
     the one comparison a whole-file diff never made, so a dropped example used to pass review unless a reader
     happened to spot it (FEATURE-004 D3).
   - Classify each entry above that changes behaviour, one requirement at a time. Every **changed**, **added** or
     **removed** entry does (on a first-ever harvest nothing is classified, step 2): a line the code does not contradict was restored verbatim by step 2's stable-wording rule
     before review, never shown and exempted. A rename whose statement and scenarios are otherwise unchanged changes
     none: it is listed, and not classified. A rename whose scenario lines also changed is a **changed** entry for those
     lines: they are classified and asked about like any change, and can make the area *Unexplained*; the rename itself
     is still only listed.
     - **Matches an approved decision** — when `--story`/`--feature` context resolves to features, check the diff against their `docs/features/FEATURE-NNN/decisions.md` `approved`/`changed` rows (the [[feature]]
     skill's ledger). Match → clean.
     - **Intended anyway** — user confirms it's expected (e.g. covered by task acceptance criteria). Ask, once per change:
       > **This spec change has no approved decision behind it: <the change, one line>. Was it intended? Answer yes (and why, for example the task whose criteria cover it) or no.**

       **No** → **Unexplained**.

       **No answer, or nobody to ask:** classify it **Unexplained**, add `nobody confirmed it was intended` to the
       finding, and report it with the offers below without acting on them. Never classify a change *Intended
       anyway* on the run's own reading: that class means a person confirmed it, and a spec diff marked
       intended is the one nobody looks at again. A task's criteria can support the user's answer, never stand
       in for it.

       **The one caller that may answer** is the verb that made the change in this same run, today [[fix-next]]
       step 7, which respecs the defect it just fixed. It answers from that task's acceptance criteria, and the
       classification names it: `intended anyway — TASK-NNN's criteria, answered by /fix-next`. A change outside
       that task's criteria is still asked, and unanswered it is still **Unexplained**. A story-close chain made
       no change in this run, so it does not answer.
     - **Unexplained** — a behavioral change nobody decided → a **finding**. Offer `/tasks new` (regression or follow-up) or, if it invalidates a `deferred`/`removed` decision, `/feature decide` to reopen it:
       > **This spec change is unexplained: <the change, one line>. File it with `/tasks new`<, or reopen <decision> with `/feature decide`>, or leave it reported?**

       **No answer, or nobody to ask:** file nothing and leave it reported. Either way, record the outcome on step 7's
       findings line — the id it was filed as, or `not filed` — so it is not shrugged past.
   - **Flag a long requirement this diff writes.** For each requirement the diff adds, or whose statement it changes,
     measure its statement: the text between its `### Requirement:` heading and its first `#### Scenario:`. Past
     **500 characters**, report `long requirement: "<name>" — <n> characters; consider splitting into <the parts it
     joins>` beside the review. The flag informs; it never blocks acceptance and never splits anything itself. **Never
     flag a requirement the diff leaves untouched**: the stable-wording rule keeps its text as it is, and a flag on it
     would push the next regen to rewrite what nobody changed. Why 500: past it a statement usually joins several
     behaviours a reader cannot check one at a time, and it is the threshold OpenSpec settled on (v1.14.1); measured
     2026-10-08, 131 of this repo's 383 requirements already exceed it, which is why only new and changed ones are
     flagged (FEATURE-004 D1).
   - **Expected-but-missing:** in `--feature` context, an approved decision whose change appears in neither the diff nor the new spec means the feature isn't done (a decision
     already specced by an earlier regen is in the spec, so an empty diff does not count against it) — report it in step 7
     as `expected but missing: <decision>`, and back to a calling skill ([[feature]] review treats it as a failed
     completeness check).
   - **A caller with a task in flight** (today [[fix-next]] step 7) files what either offer here would produce through
     `/tasks spawn`, which runs `/tasks new` with that task's placement — under `--unattended` too, where regen itself
     files nothing: the finding is in step 7's report, and the caller spawns it from there.
   - Suspected bugs found while harvesting: spec the behavior as-is and raise each one here:
     > **Suspected bug while harvesting <area>: <one line>. File it with `/tasks new`? Answer yes or no.**

     **No answer, or nobody to ask:** file nothing, and list it on step 7's findings line as
     `suspected bug, not filed: <one line>`. A task filed with nobody present is scope nobody chose.
   - **An area whose diff lists no entry and no Purpose change is *unchanged*.** It counts as accepted without a review
     or a question: it goes through steps 5a–5d with the existing spec's body kept as it is (a harvest that only reordered requirements
     does not rewrite it), and step 7 reports it `restamped, no requirement
     changed`. Leaving its stamps behind would keep it stale in [verify](verify.md), and every `--all` would harvest it
     again (decided by the user, 2026-11-15, TASK-402).
   - **Accept or reject, per area**, once its entries are shown and classified:
     > **Write the regenerated spec for <area>? Answer accept or reject.**

     Reject → discard the new body, write nothing. **No answer, or nobody to ask:** the area is accepted only when no
     entry in it is **Unexplained** — every behaviour change matched an approved decision or was classified *intended
     anyway* (by the user, or by the verb that made it, above), or the diff changed no behaviour. A first-ever harvest has nothing to
     classify, so it is accepted on that test too — **except one that would replace an existing spec whose frontmatter does
     not parse**: its earlier requirements are dropped with nobody reviewing them, so it is not written, reported
     `not written: <area> — existing spec unparseable; review the new spec by hand`. An area with any Unexplained entry is not written; report it in step 7
     as `not written — <n> unexplained changes nobody accepted`. Writing it would bury the change in a commit whose
     spec reads fresh, while an unwritten area stays stale where [verify](verify.md) keeps showing it. (Decided by the
     user, 2026-11-15, TASK-393.)

5a. **Derive `shaped-by` (accepted areas only) — every regen, not only the flagged ones.** Union of three inputs, append-only:
   - the existing list (never drop a recorded feature — the spec body may still carry its behavior);
   - any `--story`/`--feature`-resolved FEATURE-NNN, **only for an area its own tasks' resolved files reach**. An area
     the run reached another way (one the user named for tasks with no reference) gets nothing from the flag, and
     those tasks count as unresolved: the flag is a scope, not evidence (decided by the user, 2026-11-15, TASK-402);
   - **features whose tasks touched this area's `sources`** — the evidence pass below.

   This third input is the one the [[roadmap]] DV8 rule reads, and its absence was a real defect: a `--all` regen resolves no flags, so `shaped-by` stayed `[]` on every area of a project and DV8 could only ever report a miss.

   **Build the task → files map ONCE per invocation, before step 2's harvests**, checking reachability against the HEAD
   the run started at (step 1); the Args' `--story` / `--feature` resolution uses the same map. The map does not depend on
   the area, and `regen --all` would otherwise re-resolve every task once per area (measured shape: 31 areas × ~160
   tasks). Then each area is a set intersection against its resolved file list; any overlap → add that task's feature.
   **An area whose harvested HEAD (step 2) differs from the starting one** (someone committed mid-run) re-checks, against
   its own harvested HEAD, the reachability of the tasks its intersection selected — those tasks only, never the whole
   map — before it derives `shaped-by`.

   For each task with a non-null `feature:`:

   **A declared `pr:` outranks the state field; an inferred commit does not.** Where the task declares its reference, the declaration *is* the evidence — verify it (*Every path: the evidence must be reachable…*, below) and, if the state disagrees with a reference that landed, **report the contradiction rather than discarding the strongest link in the trail**. Where there is no declaration and the evidence is inferred from a commit message, the state has to corroborate it: a task whose state says the work never landed contributes nothing, because a commit naming it is then a mention by construction. **Resolve which states those are from the vocabulary [[tasks]] owns** — apply the test to each state's meaning there, rather than keeping a list of states here, which would go quietly wrong the day that vocabulary gains a state. Applied today, the test gives `todo` (never started) and `cancelled` (abandoned), and a state added later is tested the same way; **`in-progress` passes** — work under way has landed whatever it has committed, and reachability is what proves that, not the label. Read the status in **both forms** [[tasks]] § *Lifecycle* defines: `verify` and `review` pass alike; a `blocked:` field changes nothing, since the test reads the state it sits on (a deferred merge is `in-progress` + `blocked`, and passes); an old-form `status: blocked` passes as it always did, because it is neither of the two. **Read the field with an anchored pattern — `^status:` — and take the value before any `#`.** Two comments sit near that field and each defeats a different sloppy read, so the pattern is given rather than the intent:
     - a **trailing** comment on the field itself — a real task file writes `status: done  # merged 5414637e; 6 unit tests`, and a naive *line* match rejects every one of them;
     - a **leading** comment one line above, which the task template emits on every file, listing **every legal value** (`# status — one of: todo, in-progress, …`; its exact wording differs between template versions, and older files carry older wordings, so match it by being a comment, never by its text). Because it lists every value, an unanchored first match returns the comment and parses as `todo` — concluding the work never landed, for *every* template-generated task including the `done` ones. Anchoring to column 0 is **not** sufficient on its own if you scan the whole file, because a fenced example can sit at column 0 too; scope the read to the frontmatter between the first two `---` fences.
     - **The hazard is symmetric, and the write side is worse.** Measured 2026-08-23: a `/fix-next` run set a task to `in-progress` with an unanchored substring replace, hit the enum comment instead of the field, and ran the task to completion — fix, verification, a full `## Outcome` — while its frontmatter still read `todo`. A bad read yields a wrong answer; a bad write silently succeeds against the wrong line and leaves the record and the work claiming different states.

     A `status:` that is missing or unreadable fails the test — count the task unresolved rather than assuming either way. The test is the inferred-evidence gate, so this binds only a task with no `pr:`; a declared `pr:` that landed is evidence with or without a readable state.

   **Every path: the evidence must be reachable from the harvested commit.** `shaped-by` claims a feature shaped *the code this spec was written from*, so a commit outside that history is not evidence however solid the reference looks. The fallback gets this for free — plain `git log`, **never `git log --all`**. The `pr:` paths do **not**, and that is where the rule is load-bearing: `git show <sha>` succeeds for any object in the repo and `gh pr diff <n>` works on a PR that is still open, so a task parked at `review` behind an unmerged branch would otherwise attribute files that are not in the harvested tree — the precise false positive this step exists to stop. Check it: `git merge-base --is-ancestor <sha> <harvested HEAD>` — the sha step 2 recorded, which step 5d stamps as `generated-at`, so a first harvest checks the same way; a project without git runs no evidence pass (step 5b). For a PR number, `gh pr view <n> --json state,mergeCommit` first: a `state` other than `MERGED` is no evidence, otherwise check `mergeCommit.oid`. A PR that cannot be read (no `gh`, not authenticated, offline) is no evidence: count
   the task unresolved and say why in step 7's confirmation. This is also what keeps `review` and `blocked` honest in both directions without a status guess.

   **Do not narrow the inferred-evidence gate to `done` alone.** Measured on a real project, `done`-only drops **27 of 96** attributions that are subject-authored and already in the tree — tasks parked at `review` (merged, manual sign-off open) and `blocked` (merge deferred) — while removing no false positive that the subject rule below had not already removed. Measured the other way: **10** attributions come from `todo`/`cancelled` tasks that nonetheless lead a commit subject. That is a self-contradicting trail, not evidence — count it unresolved and say so in step 7, rather than silently believing one side over the other.

   Then resolve its changed files in this order. **Which form `pr:` holds:** a value of seven or more hex characters that
   `git rev-parse --verify --quiet <value>^{commit}` resolves is a commit SHA (`close` writes SHAs with
   `git rev-parse --short=7`, never fewer than seven characters); any other all-digit value is a PR number. (A PR number
   of seven or more digits that also resolves as a commit prefix is read as a commit; that needs a million PRs, and is
   accepted.) A value that is
   neither is a missing reference.
   - **`pr:` holds a PR number** (hybrid GitHub projects — `close` writes either form) → `gh pr diff <n> --name-only`. Never hand a PR number to `git show`: it resolves to nothing and the task silently contributes no evidence. This step owns the resolution; `--story` at the top of this file uses it.
   - **`pr:` holds a commit SHA** → `git show -m --first-parent --name-only --format= <sha>`. **The `-m --first-parent` is required, not cosmetic:** under the PR-per-task default a task lands as a `--no-ff` merge, and plain `git show --name-only` on a merge commit prints **zero** files (verified on a real merge: `0` vs `7` files). Without it, exactly the tasks that followed the documented merge flow contribute nothing.
   - **`pr:` is null** → fall back to commit messages, but read **only the subject line**: `git log --format='%H%x1f%s' --grep '\bTASK-NNN\b'` — the `--grep` is a cheap prefilter over the whole message, and the `\b` boundaries stay, because without them `TASK-11` also matches `TASK-110`…`TASK-119` (measured: 22 false-positive commits vs 0 bounded). Then keep a commit **only when the first task id in its subject is this task's**, and run the same `git show` form on what survives.
     - **A mention is not authorship.** Message bodies cross-reference other work — a finding citing another finding, an out-of-scope line naming deferred work — so a whole-message match attributes a feature to an area on the strength of a sentence. Measured on the same slice as the table below (1414 first-parent commits, 543 of them naming a task): **197** name more than one task id, and 53 name more than one in the *subject* alone — which is why the tie-break is the id that leads. *Both* attributions this path produced for one area were mentions. A false `shaped-by` entry is worse than a missing one: [[roadmap]] DV8 and [[feature]] `review` Gate A read this field, so a wrong entry makes Gate A **pass** on a decision that never shipped, while a gap stays visible as a gap.
     - **First id in the subject — not merely present in it.** The leading id is the author whether or not a prefix precedes it, so both conventions in the wild resolve: `TASK-411: <subject>` and `fix(area): TASK-411 — <subject>`. Ids *after* it in the same subject are cross-references, not co-authors. Do not tighten this to "the subject starts with the id" — on a repo whose log reads `fix(skills): TASK-017 — …` that attributes nothing at all, and a rule that attributes nothing is not a fix.
     - A project whose commits never name the task in a subject resolves nothing here. That is the honest answer — each such task counts as unresolved instead of inventing provenance. The durable fix is upstream, not a looser match: [[tasks]] `close` writes the commit SHA into `pr:` — **on `pr-per-task` projects**, where the merge commit can carry an edit naming the work commit. It is **not** retroactive — measured on a real project, a run after it shipped still fell back here for 120 of 213 feature-linked tasks — so expect this path to carry old history for a long time.
     - **A `single-branch` project reaches this path on every task, permanently, and that is by design.** There is no second commit to carry the reference and a commit cannot contain its own hash, so `close` deliberately leaves `pr:` null there ([close.md](../../tasks/verbs/close.md) step 7). **So on those repos the subject rule is not a fallback — it is the only provenance path there is.** Do not read a null `pr:` on a `single-branch` repo as a task that skipped its close; read `integration:` in `tasks/.config.yml` before drawing any conclusion from an empty field.

   **Both rules, measured on one real project** (213 feature-linked tasks, 1414 first-parent commits, 32 areas — the same slice as every figure above). Each rule catches the known false positives on its own, which is why both are stated — neither is load-bearing alone:

   | evidence rule | attributions | area/feature pairs | `shaped-by-unresolved` |
   |---|---|---|---|
   | id anywhere in the message, no gate (the defect) | 246 | 82 | 135 |
   | gate only | 164 | 49 | 157 |
   | subject-first only | 106 | 44 | 163 |
   | **both (this step)** | **96** | **36** | **169** |

   96 of 246 attributions survive — a rule that attributed nothing would be a different bug, so report both directions when you change this. The 150 removed were mentions or non-landed tasks, including both known false positives on the area that exposed the defect; `shaped-by-unresolved` rose 135 → 169, which is the honest price of the correction, not a regression.

   **Attribute only on evidence.** A task the state gate rejects, one whose declared `pr:` gives no evidence (not merged, not reachable, or unreadable — *Every path*, above), or one with no `pr:` and no reachable commit leading its subject with the task id, contributes nothing — that is a gap in the trail, not proof that no feature shaped the area. The two rules above narrow what *counts* as evidence; neither licenses the alternative. Never infer provenance from an epic/story name, a folder, or a date range. Count these: that count is `shaped-by-unresolved`.

   **Append-only cuts both ways.** Because the first input never drops a recorded feature, a stricter rule stops *new* bad attributions but cannot unwrite ones already stamped into a spec's frontmatter. Re-deriving an area's `shaped-by` from scratch to clean them breaks the append-only property — that is a separate, explicit decision with its own review, never something a routine regen does quietly.

5b. **Stamp whether derivation ran, and how completely.** Two keys, because "did it run" and "how much did it see" are different questions and a consumer needs both:
   - `shaped-by-derived: true` when step 5a's evidence pass was computed, `false` when it could not be (no task tree, no git history). **An empty `shaped-by` means two very different things** — "derivation ran and found no feature" versus "nobody ever computed this" — and a consumer cannot tell them apart from the list alone. A spec written before this stamp existed has neither key; treat a missing `shaped-by-derived` as `false`.
   - `shaped-by-unresolved: <N>` — how many feature-linked tasks contributed **no** evidence, counted as step 5a's *Attribute only on evidence* paragraph counts them — never restated here, since a second list is what drifted. It counts tasks, not areas, so every area one run writes carries the same number — except an area harvested at a later
     HEAD, whose re-check (step 5a) can resolve its own tasks differently; that area stamps its own count. Keep this count and step 5a in step — a count whose definition drifts from its producer is not reproducible from the file, which is the whole reason it is stamped. **`derived: true` on its own is not a claim of completeness**, and without this number a thin answer is indistinguishable from a thorough one — which is the same conflation `shaped-by-derived` exists to remove, one level down. Reporting it only in step 7's confirmation is not enough: that output is transient, while [[roadmap]] DV8 and [[feature]] `review` Gate A read the *file*, later, and would otherwise treat a 16%-evidence answer as authoritative. Measured shape on a real project: 133 of 159 feature-linked tasks unresolvable — a `shaped-by` derived from 16% of the trail, stamped `true`.
     - `0` means genuinely complete. Omit the key only when `shaped-by-derived` is `false` (nothing ran, so there is nothing to count).
     - **Expect this number to rise** under step 5a's subject-scoped fallback and its state gate, and record the rise rather than reworking the rules to flatten it: the increase is mention-only attributions correctly refused, not evidence lost. A stricter rule that leaves the count untouched is the suspicious result, not the clean one.
     - A high count is **not** a reason to withhold the derived list — it's a reason to say how thin it is. Consumers weigh it; they don't get to be surprised by it.

   Also surface both in step 7's confirmation, so the person running the regen sees the shortfall immediately rather than only on the next audit.

5c. **Stamp each external source repo** — for every source glob that resolves outside this repo, find its repo root (nearest ancestor with `.git`) and record `<prefix>: <that repo's HEAD as step 2 recorded it>` under `source-commits:`. Omit the key entirely when every source is in-repo. **This is not optional bookkeeping where it applies:** `generated-at` measures only this repo, so without it [verify](verify.md)'s staleness check cannot see a sibling repo change and the area reports fresh forever — a guard that is green by construction. If a sibling's HEAD cannot be read (repo absent, not a git checkout), write no entry for it rather than a guess, and say so in the confirmation — `verify` reports a missing entry as *unknown baseline*, which is honest, whereas a wrong sha reads as a measurement.

5d. **Write + stamp** (accepted areas only): write `docs/specs/<area>.md` with frontmatter — `generated-at:` the HEAD step 2 recorded for this area (or omit sha in a non-git project and rely on `generated-on:`), `generated-on:` today, `sources:` the resolved file list, `shaped-by:` per step 5a, `shaped-by-derived:` per step 5b and `shaped-by-unresolved:` per step 5b (absent when derivation did not run), and **`source-commits:` per step 5c** (absent when every source is in-repo).
   **Never `harvest: partial`**: this step writes a full harvest, so it drops the key when the old spec carried it,
   and the area's staleness anchor moves to this write ([SKILL.md](../SKILL.md) § *Spec format*).

   **Keep the file's line endings.** A spec that exists is rewritten with the endings it already has: CRLF when its
   first line ends in `\r\n`, LF otherwise. A new spec takes the endings the repo declares for its path
   (`git check-attr eol -- docs/specs/<area>.md` printing `lf` or `crlf`), and LF when nothing is declared or the
   project has no git. A rewrite that flips them turns the review into a whole-file diff and buries the requirement
   that changed (FEATURE-004 D6).

   > `generated-at` is a **floor, not the staleness anchor.** It records what HEAD was when the harvest read the tree, and the spec is committed after that — usually alongside the very sources it was written from. [verify](verify.md) therefore anchors on the later of this stamp and the spec's own last commit. **Do not try to make the stamp exact by re-stamping after the commit**: it needs an amend or a second commit, neither of which works on a dirty tree or in a non-git project, and the stamp would still be wrong for anyone who commits differently. The stamp stays honest about what it knows; the reader resolves the rest.

6. **Unmapped check:** glob project sources not matched by any area or `ignore` entry; if any, list them and suggest `.map.yml` additions (don't auto-edit the map — it's the human-owned file).

   **The scan set is every file git tracks** — in this repo, and in each external repo under the roots below
   (`git -C <root> ls-files`), as [SKILL.md](../SKILL.md)'s *What the scan covers* rule and the dot-prefixed-path
   rule after it define it — the second is where `.gitignore`, `.gitattributes` and `.editorconfig` leave the check. [verify](verify.md)'s
   *Steps* step 3 runs this same check and points here. **Without git there is no scan set:** report
   `unmapped: not checked — no git`, never a count, zero included.

   **Glob the trees the map's own globs reach — not just the project root.** Derive the search roots from
   the `sources:` entries themselves: each external source's root is its repo root, the nearest ancestor with `.git`
   as step 5c finds it, never its first path segment (for `../Acme.Data.Sql/Sql/Connectors/X.cs` in a repo at
   `../Acme.Data.Sql`, the root is `../Acme.Data.Sql`), then report files under those roots that no glob
   matches. Match each `ignore:` glob, like each `sources:` glob, against the file's path as `sources:` spells it —
   project-root-relative, `../` included — so `**/bin/**` reaches a sibling's `bin/` too, and an entry for one sibling
   only is written `../Acme.Data.Sql/**/*.Designer.cs` (decided by the user, 2026-11-15, TASK-393). A pathspec cannot
   reach outside its repo, so apply that reading per root, re-rooting as [verify](verify.md)'s *External sources* does
   for `sources:` globs: in an
   external root, an entry carrying that root's prefix is matched with the prefix removed, an entry starting `**/` is
   matched as written, and any other entry does not apply, since its spelled path could never start with `../`. Two failure modes
   this closes, both measured on a real project:
   - **A polyrepo aggregator has no sources of its own.** Globbing the project root there finds **zero**
     files, so the check reports "nothing unmapped" on every run, forever — a silent pass that reads as
     coverage. Measured: 0 own sources, while the map's globs reached 97 sibling projects.
   - **A file inside an already-mapped project is the common gap, not an unmapped project.** Areas
     typically list *specific files* (`Connectors/AbstractConnectorBase.cs`) rather than whole trees, so
     a sibling file added later matches nothing. Measured on the same project: **148 unmapped `.cs` inside
     already-mapped projects**, ~18%, concentrated (one project 27/30 unmapped, another 14/17) — and two
     separate defect fixes had already landed in files no glob reached, each caught only because a human
     noticed while reviewing the spec diff.

   Why this matters more than a missing glob: a regen over an under-covered area produces a **clean diff**,
   which reads as "nothing changed" when it means "nothing was looked at". The diff is supposed to be the
   fix's evidence and the unintended-change detector; over an unmapped file it is neither, and it fails
   without saying so.

   Report the count in step 7 even when it is zero (without git, *not checked*, above) — a check whose output is invisible when it passes is
   indistinguishable from one that never ran.

7. **Confirm:** per area — regenerated / restamped, no requirement changed / rejected / already current (step 3's skip) / not written (step 4's unattended accept) / map stale (sources resolve to zero files) / too large (with the files and lines measured, split suggested) / `shaped-by not recovered`, map stale and too large from *Edge cases*, `shaped-by not recovered` from step 2; findings raised, each with its outcome (step 4); each task whose state contradicts a `pr:` that landed (step 5a); under `--story`/`--feature`, the `unresolved for`, `no mapped area` and `outside the named areas` lines; each task counted unresolved because its PR
   could not be read, and why (step 5a); each external repo whose HEAD could not be read (step 5c); a dirty working tree
   (*Edge cases*); unmapped count, or *not checked* without git; and the two provenance numbers from step 5b (`shaped-by-derived`, `shaped-by-unresolved`) plus how many tasks the state gate rejected while a commit led its subject with their id — that last count is a trail contradiction someone should fix at the source, and it is invisible unless this step prints it. Suggest committing the spec changes with the related work (don't auto-commit).

## Edge cases

- **Area's sources resolve to zero files** — the map is stale (code moved/renamed); report it and suggest the map fix instead of writing an empty spec.
- **Dirty working tree** — harvest reads the tree as it is, so `generated-at` names HEAD while the spec was written from content that HEAD does not contain. Note it in the confirmation. This is the normal case, not an unusual one: you regen after editing, and step 7 has you commit the spec with that work. **The staleness math does not fix itself once the work is committed** — [verify](verify.md) compensates by anchoring on the later of `generated-at` and the spec's own last commit. That is where the ordering hazard is handled; do not "fix" it by re-stamping here (step 5d's note says why).
- **Huge area** (sources this run cannot read whole in one pass, so a harvest would have to summarise them; the test is the run's own, as the Workflow tool's is in step 3, not a number: runtimes differ in what one pass holds, so
  two runs can rightly disagree, and the report says what was measured — `too large: <area> — <files> files, <lines> lines`)
  — that's a map-granularity smell; suggest splitting the area rather than spec-ing a summary of a summary. Write no spec for it, report it as step 7's *too large*, and carry on with the other areas.

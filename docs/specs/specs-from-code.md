---
area: specs-from-code
generated-at: 2b42fb2deca87c3d460ae7cb2b9340d9148f5097
generated-on: 2026-11-17
sources:
  - skills/specs/SKILL.md
  - skills/specs/templates/map.yml
  - skills/specs/templates/spec.md
  - skills/specs/verbs/help.md
  - skills/specs/verbs/init.md
  - skills/specs/verbs/regen.md
  - skills/specs/verbs/show.md
  - skills/specs/verbs/verify.md
shaped-by: [FEATURE-003, FEATURE-004]
shaped-by-derived: true
shaped-by-unresolved: 5
---

# Specifications generated from the code itself, so they cannot silently go stale

## Purpose

This capability keeps a project's behavioural specifications honest by deriving them from the code rather than writing them by hand. A project declares its capability areas in a hand-editable area map; each area's spec is harvested from that area's source files, and every regeneration is presented as a diff to be judged as an intended or unintended behaviour change. Each spec carries a machine-checkable stamp (the commit it was harvested at, its resolved sources, and the features that shaped it) so that a read-only check can tell which specs have fallen behind their code, and so that feature review and the cross-tree drift audit can rely on the provenance it records.

## Requirements

### Requirement: Verb routing and the bare command

The system SHALL accept `init`, `regen`, `verify`, `show` and `help` as verbs, read only the instructions for the verb requested, then the files those instructions link to as its steps need them, and treat the bare command with no verb as `verify` in summary mode.

#### Scenario: Bare command gives the compact staleness answer

- **Given** a project with a usable area map of four areas
- **When** the user runs the specs command with no verb
- **Then** the staleness check runs in summary mode, rendering only the counts block and adding per-area detail only if something is stale

#### Scenario: Help prints the verb table and exits

- **Given** any project, including one with no area map
- **When** the user runs the help verb
- **Then** a fixed listing of every verb and the regen flags (`--all`, `--story`, `--feature`) is printed and nothing else happens

### Requirement: No usable map stops every verb except init

The system SHALL, when the project has no area map or has one whose `areas:` list is empty, print `No usable spec map — run /specs init to bootstrap.` and exit, except for `init`, which treats an empty-areas map as a fresh discovery, and `help`, which reads no map and prints its menu wherever it runs.

#### Scenario: Scaffolded empty map

- **Given** a project whose area map exists with `areas: []`
- **When** the user runs `regen --all`
- **Then** the no-usable-map message is printed and no spec is written

#### Scenario: Init over an empty map

- **Given** the same empty-areas map
- **When** the user runs `init`
- **Then** init proceeds with a fresh discovery instead of refusing

### Requirement: The area map declares capabilities, not classes

The system SHALL keep a hand-editable area map in which each area has a kebab-case `name` (which names its spec file), a `title`, and a list of `sources` globs relative to the project root, alongside an optional `ignore` list; a file MAY sit in several areas' `sources` when it implements more than one capability (each area being a capability without it), in which case every sharing area's spec harvests it and every sharing area goes stale on one edit to it; and SHALL treat that map as the only human-owned file among the specs; spec bodies are generated and are not hand-edited.

#### Scenario: Area name becomes the spec file

- **Given** an area named `order-pricing` with title "Order pricing" and two source globs
- **When** that area is harvested
- **Then** its spec is written to a file named `order-pricing.md` beside the map

#### Scenario: Granularity guidance

- **Given** a discovery pass proposing areas for a codebase
- **When** the areas are drafted
- **Then** each one is a capability a stakeholder would recognise, never one per class, the count following the capabilities found (roughly five to twenty describes typical projects and is not a target), so a two-capability codebase gets two areas

### Requirement: Coverage keys record whether the map was checked

The system SHALL carry three coverage keys in the map — `coverage` (one of `verified`, `not-applicable`, `unverified`), `tracked-files-at-scan` (the number of files git tracked when the scan ran, the three dotfiles skipped from mapping counted like any other, never a coverage numerator), and `coverage-drift` (a list of paths, never a count) — and SHALL read an absent `coverage` as `unverified` and absent companions as not computed rather than as zero or empty.

#### Scenario: Map predating the keys

- **Given** a populated map with no `coverage` key
- **When** any verb reads it
- **Then** it is treated as `unverified`, and its missing `coverage-drift` is read as not computed

#### Scenario: Empty drift list is a finding

- **Given** a map carrying `coverage-drift: []`
- **When** a reader interprets it
- **Then** it means the run looked and found no drifted paths, distinct from the key being absent

#### Scenario: Freshly rendered template

- **Given** the map template rendered with no scan having run
- **When** it is written
- **Then** it carries `coverage: unverified`, `areas: []`, no scan companions, and its `ignore:` examples commented out

### Requirement: The scan universe is every file git tracks

The system SHALL take the set of files to cover as every file git tracks, with `ignore` removing what does not belong; untracked files are out of scope, except paths a caller that just wrote them names to `init` (today an adoption, which commits nothing until its closing offer), which `init` counts and reports as written this run. A file that was never project source SHALL go to `ignore` without a question, the user being asked only about files that may be behaviour; chained from an adoption, `init` SHALL hand its first-harvest offer back rather than put it.

#### Scenario: Untracked build artefact

- **Given** a tracked tree of 120 files and an untracked generated file in the working tree
- **When** the scan set is resolved
- **Then** the scan examines the 120 tracked files and does not count the untracked one

#### Scenario: Documentation is in scope unless ignored

- **Given** a tracked `notes/design.md` matched by no area and no ignore entry
- **When** coverage is checked
- **Then** it is reported as unmapped

### Requirement: Globs are matched as glob pathspecs

The system SHALL match every glob — area sources and ignore entries, in every verb that resolves one — as a git pathspec with the `:(glob)` prefix, so that a `**` pattern also matches files sitting directly at its root.

#### Scenario: Top-level file under a recursive glob

- **Given** an area source glob `lib/**/*.py` and a changed file `lib/core.py`
- **When** staleness is computed
- **Then** the change is seen, because the glob is passed as `:(glob)lib/**/*.py`

### Requirement: Dot-prefixed paths are ordinary members of the scan

The system SHALL treat dot-prefixed paths as ordinary scan members, skipping only `.gitignore`, `.gitattributes` and `.editorconfig` without an explicit `ignore` entry.

#### Scenario: Committed files under a dot-directory

- **Given** three tracked files under `.tooling/prompts/` and no ignore entry for them
- **When** coverage is checked
- **Then** all three are reported as unmapped

#### Scenario: The three implicit skips

- **Given** a tracked `.gitattributes` with no ignore entry
- **When** coverage is checked
- **Then** it is not reported as unmapped

### Requirement: Init discovers a capability map

The system SHALL, on `init`, find the project root by the same walk the task tracker uses — the walk only, never its question or a write to the tracker's configuration, falling back to the current directory reported as inferred — read the project's agent guide and readme first and prefer their vocabulary, survey the source structure (fanning out one explorer per top-level source folder for a large codebase), and propose areas with source globs plus an `ignore` list of build output, tests, generated code and vendored dependencies. Hand-written files already in `docs/specs/` SHALL never be overwritten: one question asks whether to adopt each as an area, and with no answer every one stays outside the map, unchanged, and is reported.

#### Scenario: Polyrepo meta-root

- **Given** the working directory is the meta-root of a polyrepo family
- **When** init runs
- **Then** it asks whether to create cross-cutting specs at the meta level or for a specific subproject

#### Scenario: Polyrepo meta-root with nobody to answer

- **Given** the working directory is the meta-root of a polyrepo family, and nobody present
- **When** init runs
- **Then** it writes nothing and reports the scope as not chosen, naming how to rerun it, and never picks meta-level or a subproject

#### Scenario: Inside a subproject

- **Given** the working directory is inside one subproject of a polyrepo
- **When** init runs
- **Then** it initialises that subproject's own specs folder

### Requirement: Init presents the map and reconciles coverage

The system SHALL present the proposed map as a table of area, title, globs and rough file count, always report how many files the scan examined including zero, list every file matching neither an area nor `ignore` as unmapped, and resolve each by extending an area, adding an area, or adding an `ignore` entry; where reconciliation needs the user it SHALL ask once over the whole unmapped list whether each file is behaviour belonging in an area or not project source, and with no answer leave those files unmapped rather than sweeping them into `ignore`.

#### Scenario: Unanswered unmapped question

- **Given** five files unmapped after discovery and no user available to answer
- **When** init reconciles coverage
- **Then** the five files stay unmapped, none is added to `ignore`, and the verdict becomes `unverified`

#### Scenario: Unmapped file folded into an area

- **Given** `src/Billing/Refund.cs` was unmapped at first scan and is folded into the `billing` area
- **When** init records the result
- **Then** that path appears in `coverage-drift`

#### Scenario: Unmapped file sent to ignore

- **Given** `deploy/run.sh` was unmapped at first scan and is added to `ignore` as housekeeping
- **When** init records the result
- **Then** that path does not appear in `coverage-drift`

### Requirement: Init ends with exactly one coverage verdict

The system SHALL end init's coverage step with exactly one verdict describing the map about to be written: `verified` when the scan set is non-empty, nothing is unmapped after reconciliation, and the map was blessed; `not-applicable` when the scan set, measured after `ignore` including this run's own reconciliation entries, is empty and no tracked file, ignored ones included, is behavioural code; and `unverified` in every other case, stated with a one-line reason that names each cause when more than one applies. Because the scan is every tracked file, the system SHALL treat source missing from discovery as source outside the tracked tree, and SHALL never count an uninitialised submodule's gitlink as covered by an area, leaving it unmapped and naming the submodule.

#### Scenario: Gap closed during the run

- **Given** two files unmapped at first scan, both folded into areas, and the map blessed
- **When** the verdict is computed
- **Then** it is `verified`, and the two paths are listed in `coverage-drift`

#### Scenario: Discovery finds nothing while sources exist

- **Given** a repository with source files that the scan failed to discover
- **When** the verdict is computed
- **Then** it is `unverified` with a one-line reason, and fixing the discovery is preferred over writing the map

#### Scenario: Behaviour lives in an uninitialised submodule

- **Given** a repository whose only behaviour is in a submodule that is not checked out, so git tracks it as one gitlink entry
- **When** the verdict is computed, even with the map blessed
- **Then** it is `unverified`, naming the submodule; the gitlink stays unmapped rather than being matched by an area glob, and the verdict is never `not-applicable`

#### Scenario: An unfamiliar stack is still discovered

- **Given** a small tool whose sources are tracked files with an extension no stack table names, and a README saying what they are
- **When** the map is blessed
- **Then** the verdict is `verified`

#### Scenario: Docs-only repository

- **Given** a repository containing only documentation and no behavioural code
- **When** the verdict is computed
- **Then** it is `not-applicable`, and the map is written with `areas: []` and the three coverage keys, with no invented areas and no blessing asked

#### Scenario: Sources swept into ignore

- **Given** a repository whose only source file is matched by a broad `ignore` entry
- **When** the verdict is computed
- **Then** it is `unverified`, because the no-code test reads every tracked file, ignored ones included

### Requirement: Blessing gates writing a verified map

The system SHALL, after an optional grill of area boundaries, ask "Here is the proposed capability map for `<project>` — `<N>` areas over `<M>` tracked files, coverage `<verdict>`. Shall I write it to `docs/specs/.map.yml`?" with the options bless, change, or don't write; SHALL re-ask after any change to the presented map; SHALL put no blessing question when the verdict is `not-applicable`, a map with no areas having nothing to bless, and say so naming the paths the run ignored; and, when no answer comes, SHALL write the map stamped `unverified` with the reason "areas proposed but never blessed" and say in the confirmation that the areas were written unblessed.

#### Scenario: Unattended init

- **Given** init run with nobody present to answer
- **When** it reaches the blessing question
- **Then** it writes the map with `coverage: unverified` and reports that it wrote the areas unblessed and nobody confirmed the boundaries

#### Scenario: Change after a yes

- **Given** the user blessed a map and then renamed one area
- **When** the map is about to be written
- **Then** the amended table is presented and blessing is asked again

### Requirement: Re-discovery edits the existing map in place

The system SHALL, when a map file already exists (including one with an empty `areas:` list), treat init as an edit: show a delta rather than a fresh map, apply only the blessed changes, added ignore entries and the three coverage keys, and preserve every other line including comments and ordering; it SHALL render the template only when no map file exists, writing the proposed ignore list as a live key; and it SHALL report the outcome as created, already current (no area, ignore, coverage or drift change, a refreshed tree size named but not counted as a change), brought up to date (naming each area, ignore entry and coverage key changed) or declined (naming the delta not written).

#### Scenario: Seeded map with comments

- **Given** an existing map with a header comment explaining its origin, `areas: []`, and a commented ignore list
- **When** init writes the discovered areas
- **Then** the header comment and the commented lines survive, and only the areas, any reconciliation ignore entries and the coverage keys change

#### Scenario: Map previously written unverified

- **Given** an existing map stamped `coverage: unverified` with three areas
- **When** init re-runs
- **Then** it says the map was never verified and treats the three areas as proposals to re-confirm, not as a blessed baseline

### Requirement: Init never drops an area without asking

The system SHALL ask once per area proposed for removal, giving the reason, with the options keep or drop, and SHALL keep the area when no answer comes.

#### Scenario: Unanswered removal

- **Given** a re-discovery proposing to drop area `legacy-export` because nothing matches its globs
- **When** nobody answers the removal question
- **Then** `legacy-export` remains in the written map

### Requirement: Init offers but does not run the first harvest

The system SHALL end init by suggesting a full regeneration of every area without running it.

#### Scenario: After writing the map

- **Given** init has written a map of six areas
- **When** it finishes
- **Then** it suggests `regen --all` and does not start a harvest

### Requirement: Regen resolves which areas to harvest

The system SHALL accept named areas, `--all`, `--story STORY-NNN` (areas resolved from each of the story's tasks' changed files — its recorded reference, or else the reachable commits whose subject leads with its id — matched against map globs, a task whose files match no area reported as having no mapped area, asking which areas for the tasks whose references are missing — with a fixed question listing the mapped areas — and, with no answer or nobody to ask, regenerating no area for those tasks and reporting them as unresolved rather than guessing areas from a title or a path), and `--feature FEATURE-NNN` (the same resolution over all the feature's tasks, the feature's id in the question and report), and SHALL list the valid areas and stop when a named area is unknown. It SHALL accept a declared `--unattended` flag, never inferred, under which no question is put and each takes its own no-answer outcome at once; without it each question is put and waited on.

#### Scenario: Unknown area name

- **Given** a map with areas `alpha-sync` and `beta-report`
- **When** the user regenerates `gamma`
- **Then** the two valid area names are listed and nothing is harvested

#### Scenario: Story-scoped regen

- **Given** a story whose two tasks record commits touching files under the `alpha-sync` globs
- **When** regen runs with `--story STORY-042`
- **Then** `alpha-sync` is harvested and the tasks' feature links are carried into its provenance

#### Scenario: Story with no resolvable references, nobody present

- **Given** a story whose only task records no commit or PR, while a recent commit plainly touched the `import` area
- **When** regen runs with `--story STORY-001` unattended
- **Then** no area is regenerated, and the run reports `unresolved for STORY-001: TASK-001 — no resolvable commit or PR; their areas were not regenerated`

### Requirement: Harvest grounds the spec in the code as it is

The system SHALL resolve an area's globs to a concrete file list over the working tree — tracked files on disk plus untracked files git does not ignore — record the HEAD it reads, read any existing spec before the sources, and write a Purpose paragraph followed by requirement blocks stated as "The system SHALL …", each with at least one Given/When/Then scenario, describing behaviour as the code actually has it including behaviour that looks like a bug. An area whose sources exceed one read pass SHALL get no spec: the run reports it as too large, with the files and lines it measured and a suggested split, and goes on to the other areas. A Purpose paragraph SHALL keep its wording unless the code contradicts it, as requirements do. A story and a feature given together SHALL resolve their union, each report line naming its source; a `none` answer to the missing-reference question SHALL regenerate nothing for those tasks and an unmapped name in an answer SHALL be ignored and reported; every multi-area run SHALL write each area as soon as its review is accepted; reachability SHALL be checked against the HEAD the run started at, an area harvested at a later HEAD re-checking its own tasks; and in feature context an approved decision found in neither the diff nor the new spec SHALL be reported as expected but missing. A bare regen with no area and no flag SHALL regenerate nothing and list the valid areas; `--all` SHALL cover any named areas given with it, those and the areas a story or feature resolves always harvested; a first harvest that would replace an existing spec whose frontmatter does not parse SHALL not be written without a person accepting it. A renamed requirement whose scenario lines also changed SHALL have those lines classified as a change. Named areas given together with a story or feature SHALL regenerate the named areas only, the story contributing provenance and a report of its tasks outside them. A `pr:` value of seven or more hex characters that resolves to a commit SHALL be read as a commit, any other all-digit value as a PR number.

#### Scenario: Apparent bug in the source

- **Given** an area whose code rounds totals down where callers expect rounding to nearest
- **When** the area is harvested
- **Then** the spec states the round-down behaviour, and the bug is raised in the diff review with an offer to file a task

#### Scenario: Globs resolve to nothing

- **Given** an area whose globs match zero files
- **When** regen reaches it
- **Then** it reports the map as stale for that area and suggests a map fix instead of writing an empty spec

### Requirement: Regeneration keeps stable wording

The system SHALL, when an existing spec is regenerated, change only what the code contradicts and keep requirements the code still satisfies verbatim; a first-ever harvest of an area SHALL present the whole new spec as its review, every requirement counted as added and none classified, and SHALL write it only once accepted.

#### Scenario: Unchanged behaviour

- **Given** an existing spec whose requirement on retry limits still matches the code
- **When** the area is regenerated
- **Then** that requirement's wording is unchanged and does not appear in the diff

#### Scenario: First harvest

- **Given** a mapped area with no spec file
- **When** it is regenerated
- **Then** the whole spec is shown as its review with no requirement classified, and it is written once accepted

### Requirement: A long requirement the diff writes is flagged, an untouched one never

The system SHALL, in a regen's review, measure the statement of every requirement the diff adds or whose statement it changes — the text between its heading and its first scenario — and report each past 500 characters as a long requirement with its length and a suggested split, without blocking acceptance or splitting it; it SHALL never flag a requirement the diff leaves untouched.

#### Scenario: A new long requirement beside an old one

- **Given** a spec whose untouched `Division` requirement runs 600 characters, and a regen that adds a 550-character `Clamp` requirement
- **When** the review is shown
- **Then** `Clamp` is flagged with its length and a suggested split, and `Division` is not mentioned

### Requirement: Fan-out harvests in parallel and reviews serially

The system SHALL, under `--all`, harvest areas in parallel with one agent per area where the runtime lets the run use a multi-agent tool, and otherwise one after another with the same result, and then run the diff reviews one at a time. Under `--all` each accepted area SHALL be written before the next review starts, so an interrupted run keeps every area already accepted; an `--all` run SHALL report an area `already current` and neither harvest nor review it only when its spec is fresh, its resolved file list equals the spec's `sources`, and none of its sources (each external one checked in its own repo) nor the map has an uncommitted change, untracked files included; a named area, or one a story or feature resolved, SHALL always be harvested.

#### Scenario: Many areas

- **Given** a map of twelve areas
- **When** `regen --all` runs
- **Then** the twelve harvests run in parallel and their diff reviews are presented sequentially

#### Scenario: A fresh area with uncommitted source edits is harvested

- **Given** an area whose spec is fresh and whose file list is unchanged, and a source of it edited but not committed
- **When** `regen --all` runs
- **Then** the area is harvested and reviewed, not reported `already current`

### Requirement: Every behavioural change in a spec diff is classified

The system SHALL present a regen's diff one requirement at a time, never as a whole-file diff: requirement blocks are paired by exact name; a pair that differs is shown as changed with only its changed lines; an old and a new block left unpaired whose statements are identical once whitespace is collapsed are shown as renamed, old name to new name, and never paired because their names look alike; any other new block is shown as added with its full text, and any other old block as removed with its full statement; unchanged blocks are not listed, and frontmatter stamps are never presented as behaviour. For each changed or renamed requirement it SHALL compare the scenario names before and after, a renamed one against the scenarios under its old name, and SHALL name every scenario lost; before writing, a lost scenario whose behaviour the code still shows SHALL be restored word for word, and one whose behaviour is gone SHALL be classified as a change. An old scenario whose Given/When/Then matches an unpaired new one in the same block SHALL keep its old name and count as neither lost nor a change. A pure rename SHALL be listed and not classified; every other changed, added or removed requirement SHALL be classified, a rewording the code does not contradict having been restored verbatim; a Purpose change SHALL be shown and never classified. The system SHALL show each changed area's spec diff and classify every behavioural change as matching an approved decision (checked against the approved and changed rows of features resolved from story or feature context), intended anyway (confirmed by the user in answer to a fixed question, or by the verb that made the change in the same run — today the defect-draining run respeccing its own fix — answering from that task's acceptance criteria and named in the classification), or unexplained — a finding for which it offers a new task or reopening a deferred or removed decision, filing nothing when no answer comes and reporting each finding with its outcome; in feature context it SHALL report an approved decision absent from the diff as an incomplete feature. An area whose diff lists no requirement and no Purpose change SHALL not be reviewed or asked about, and SHALL be restamped with its body unchanged and reported `restamped, no requirement changed`. It SHALL ask whether to write each other area; when the user rejects the regeneration it SHALL write nothing, and with no answer it SHALL write an area only when none of its changes is unexplained, reporting any other area as not written with its count of unexplained changes.

#### Scenario: Unexplained change

- **Given** a regen diff in which a timeout changed from 30 to 10 seconds and no decision covers it
- **When** the diff is reviewed
- **Then** the change is recorded as a finding and a new task is offered

#### Scenario: Nobody confirms an expected-looking change

- **Given** an unattended regen whose diff shows a change a done task's acceptance criteria support, with no approved decision behind it
- **When** the diff is reviewed
- **Then** the change is classified unexplained with `nobody confirmed it was intended`, the offers are reported but not acted on, and nothing is classified intended anyway

#### Scenario: Nobody accepts an area with an unexplained change

- **Given** an unattended regen of an area whose diff holds one change classified unexplained
- **When** the review ends with no answer to whether to write it
- **Then** the area's spec is not written and is reported `not written — 1 unexplained change nobody accepted`

#### Scenario: Expected change missing

- **Given** a feature-scoped regen where approved decision D3 should change the export format
- **When** the diff shows no such change
- **Then** the feature is reported back as not done

#### Scenario: Rejected regen

- **Given** a reviewed diff the user rejects
- **When** the review ends
- **Then** the new body is discarded and the spec file is left as it was

#### Scenario: A harvest drops a scenario the code still honours

- **Given** a `Division` requirement whose old scenarios include `Divide by zero panics`, a harvest that omits it, and code that still panics on a zero divisor
- **When** the review runs
- **Then** it lists `lost scenario: "Division" / "Divide by zero panics"` and restores the scenario before writing

#### Scenario: A replacement borrows its predecessor's name

- **Given** an old `Clamp to range` and a new `Clamp to a range` whose statements differ
- **When** the review is shown
- **Then** `Clamp to range` is listed as removed and `Clamp to a range` as added, never as a rename

### Requirement: Accepted specs are written with a provenance stamp

The system SHALL write each accepted area's spec with frontmatter naming the area, `generated-at` as the HEAD commit the harvest recorded, never HEAD at write time (omitted in a non-git project), `generated-on` as today's date, the resolved `sources`, `shaped-by`, `shaped-by-derived`, `shaped-by-unresolved` only when derivation ran, and `source-commits` only when a source is outside the repository; `generated-at` SHALL be treated as a floor and never re-stamped after the spec is committed. It SHALL rewrite an existing spec with the line endings it already has, CRLF when its first line ends in CRLF and LF otherwise, and SHALL write a new spec with the endings the repository declares for its path, LF when none is declared.

#### Scenario: Dirty working tree

- **Given** uncommitted source edits when the harvest runs at commit `a1b2c3d`
- **When** the spec is written
- **Then** `generated-at` is `a1b2c3d`, the dirty tree is noted in the confirmation, and no re-stamp follows the later commit

### Requirement: External source repositories get their own baseline

The system SHALL, for every source glob resolving outside the project's repository, find that repository's root as the nearest ancestor containing `.git` and record its HEAD under `source-commits` keyed by the path prefix as written in `sources`; it SHALL omit the key when every source is in-repo, and write no entry for a sibling whose HEAD cannot be read, saying so in the confirmation.

#### Scenario: Aggregator area spanning a sibling

- **Given** an area with a source glob `../shared-lib/**/*.go` whose repository HEAD is `9f8e7d6`
- **When** the spec is stamped
- **Then** `source-commits` contains `../shared-lib: 9f8e7d6`

#### Scenario: Sibling not checked out

- **Given** an area globbing `../missing-lib/**` where that directory is absent
- **When** the spec is stamped
- **Then** no `source-commits` entry is written for it and the confirmation says so

### Requirement: Shaped-by is derived from authorship evidence on every regen

The system SHALL, on every regen, compute `shaped-by` as the union of the existing list, any feature resolved from `--story` or `--feature` for the areas its own tasks' evidenced files reach (never an area reached another way), and every feature whose tasks' evidenced changed files intersect the area's resolved sources, building the task-to-files map once per invocation; evidence SHALL be resolved from a recorded PR number via the PR's file list, from a recorded commit via its first-parent changed files, or, when no reference is recorded, from commits whose subject's first task id is that task, matched with word boundaries; and it SHALL never infer provenance from names, folders or dates.

#### Scenario: Flagless full regen still derives

- **Given** `regen --all` with no story or feature flag and a task linked to FEATURE-007 whose commit touched a file in area `alpha-sync`
- **When** provenance is derived
- **Then** FEATURE-007 is added to `alpha-sync`'s `shaped-by`

#### Scenario: Mention in a body is not authorship

- **Given** a task TASK-031 with no recorded reference, and the only commit naming it reads `TASK-030: fix parser` with TASK-031 in its body
- **When** evidence is resolved
- **Then** TASK-031 contributes no evidence

#### Scenario: Leading id after a prefix

- **Given** a commit subject `fix(sync): TASK-031 — retry once, see TASK-029`
- **When** evidence is resolved
- **Then** the commit is attributed to TASK-031 and not to TASK-029

#### Scenario: Merge commit reference

- **Given** a task whose recorded reference is a no-fast-forward merge commit touching seven files
- **When** its files are resolved
- **Then** the seven files are found by reading the merge against its first parent

### Requirement: Only landed work counts as evidence

The system SHALL accept a commit or PR as evidence only if it is reachable from the harvested commit, treating an unmerged PR as no evidence; for evidence inferred from commit subjects it SHALL additionally reject tasks whose state says the work never landed (today `todo` and `cancelled`), read from the frontmatter `status:` field with an anchored match and any trailing comment stripped, accept both current and older status forms, and count a missing or unreadable status as unresolved; a recorded reference that landed SHALL outrank a contradicting state, which is reported rather than discarded.

#### Scenario: Open pull request

- **Given** a task in `review` whose recorded PR has not merged
- **When** evidence is resolved
- **Then** the task contributes no evidence

#### Scenario: Cancelled task leading a subject

- **Given** a cancelled task with no recorded reference whose id leads a commit subject in history
- **When** evidence is resolved
- **Then** the task contributes nothing, is counted unresolved, and is reported as a trail contradiction

#### Scenario: Status line with a trailing comment

- **Given** a task whose frontmatter reads `status: done  # merged abc123` beneath a comment listing every legal status
- **When** its state is read
- **Then** the state is `done`, not the first value listed in the comment

#### Scenario: Blocked work in progress

- **Given** a task `in-progress` with a `blocked:` field and a reachable commit leading its subject
- **When** evidence is resolved
- **Then** the task's files count as evidence

### Requirement: Shaped-by is append-only

The system SHALL never drop a feature already recorded in `shaped-by` during a routine regen, even when a stricter evidence rule would no longer attribute it.

#### Scenario: Previously recorded feature without current evidence

- **Given** a spec whose `shaped-by` lists FEATURE-003 and no task of FEATURE-003 now yields evidence for the area
- **When** the area is regenerated
- **Then** FEATURE-003 remains in `shaped-by`

### Requirement: Derivation and its completeness are stamped

The system SHALL write `shaped-by-derived: true` when the evidence pass ran and `false` when it could not (no task tree or no history), treat a missing key as `false`, and write `shaped-by-unresolved` as the number of feature-linked tasks that contributed no evidence under the evidence rules — a count of tasks, so the same number on every area one run writes except an area harvested at a later HEAD, which stamps its own count — omitting it only when derivation did not run; both values, and the number of tasks rejected by the state gate while leading a commit subject, SHALL be reported in regen's confirmation.

#### Scenario: Thin trail

- **Given** forty feature-linked tasks of which thirty-four leave no evidence
- **When** an area is stamped
- **Then** it carries `shaped-by-derived: true` and `shaped-by-unresolved: 34`, and the confirmation shows both

#### Scenario: No task tree

- **Given** a project with no task tree
- **When** an area is stamped
- **Then** it carries `shaped-by-derived: false` and no `shaped-by-unresolved`

### Requirement: Regen reports unmapped files under every tree the map reaches

The system SHALL, after writing, find files git tracks — in this repository and under the repository root of each source the map's globs reach outside it (not only the project root) — that match no area and no ignore entry, matching ignore entries like sources against each file's path as the map spells it, `../` included, list them with suggested map additions without editing the map, report the count in the confirmation even when it is zero (without git, reporting the check as not checked rather than any count), and end by suggesting the spec changes be committed with the related work without committing them.

#### Scenario: New sibling file in a mapped project

- **Given** an area listing `../shared-lib/conn/base.go` and a later-added `../shared-lib/conn/pool.go` matched by no glob
- **When** the unmapped check runs
- **Then** `pool.go` is reported as unmapped and a map addition is suggested

#### Scenario: Nothing unmapped

- **Given** every reachable file is matched by an area or ignore entry
- **When** the confirmation is printed
- **Then** it states an unmapped count of zero

### Requirement: Staleness anchors on the later of stamp and spec commit

The system SHALL, in `verify`, anchor each spec on the later by committer date of `generated-at` and the spec file's own last commit (the spec commit on equal dates), considering the spec commit only when `generated-at` is its ancestor; it SHALL report the spec stale with a changed-file count when any in-repo source glob changed between that anchor and HEAD — not counting uncommitted edits, which a just-run regen leaves in the tree — stale with an unknown baseline when neither commit resolves, and never generated when the spec file is missing or its frontmatter unparseable.

#### Scenario: Spec committed with its sources

- **Given** a spec stamped at `c0` and committed together with its changed source at `c1`, with no later source change
- **When** verify runs
- **Then** the spec is fresh

#### Scenario: Regenerated but not committed

- **Given** a spec on disk stamped at a commit later than the spec's last commit
- **When** verify runs
- **Then** the anchor is the stamp

#### Scenario: Unrelated history

- **Given** a stamp that is not an ancestor of the spec's last commit
- **When** verify resolves the anchor
- **Then** it uses the stamp

#### Scenario: Neither resolves

- **Given** a spec whose stamp and own commit both fail to resolve
- **When** verify runs
- **Then** the spec is reported stale with an unknown baseline

#### Scenario: Non-git project

- **Given** a project without git
- **When** verify runs
- **Then** it compares source modification times against `generated-on` and says the result is best-effort

### Requirement: External sources are checked against their own baselines

The system SHALL check each external source glob against its own repository from the `source-commits` entry for its prefix, report a missing entry as unknown baseline for that repository without falling back to `generated-at`, report external staleness per repository, and add in-repo and external counts.

#### Scenario: Missing external baseline

- **Given** an area with an external glob under `../shared-lib` and no `source-commits` entry for it
- **When** verify runs
- **Then** the area is reported with an unknown baseline naming `../shared-lib`

#### Scenario: Changes in two siblings

- **Given** three changed files in `../lib-a` and one in `../lib-b` since their recorded commits
- **When** verify reports
- **Then** the counts are shown separately per repository

### Requirement: Verify renders a read-only summary

The system SHALL, in `verify`, never write any file, also count unmapped files over the same scan set and search roots as regen, and render counts of fresh, stale, unknown-baseline, never-generated and unmapped with zero-count lines suppressed, collapsing to a single all-fresh line when everything is fresh and nothing is unmapped — never when the unmapped check could not run for want of git, which it reports as not checked —, every count noun in it and in every other `/specs` count line singular for exactly one and plural otherwise, zero included; when no map file exists or its `areas:` list is empty it SHALL print `No usable spec map — run /specs init to bootstrap.` and exit.

#### Scenario: Everything fresh

- **Given** five areas, all fresh, and no unmapped files
- **When** verify runs
- **Then** one line reports five areas, all fresh

#### Scenario: Mixed state

- **Given** one stale area with two changed sources and one area never generated
- **When** verify runs
- **Then** the stale and never-generated lines are shown with their areas, and the zero-count lines are omitted

### Requirement: Show prints one spec with honest provenance and freshness

The system SHALL, in `show`, exit with the router's no-usable-map message when the map is missing or empty, resolve the area by exact name then by unambiguous prefix or substring (when no area is given, or it is ambiguous or unknown, listing each area as `<name> — <title>` in map order, then each `not-covered:` entry as `not covered: <job> — <why>`, and stopping), print the spec body under a one-line header of the frontmatter's values, `<area> · generated <generated-on> · shaped-by: <ids>` with only `shaped-by` labelled and an empty derived list printed `none`, render provenance as `shaped-by: (never derived — /specs regen <area> fills it)` in that header line when `shaped-by-derived` is false or absent, append the number of tasks that left no evidence when it is non-zero, append a one-line freshness footer from the staleness check naming the anchor that check used, not `generated-at` on its own, abbreviated to exactly seven characters, and say so with a regen suggestion when the area has no spec file.

#### Scenario: Never-derived provenance

- **Given** a spec with `shaped-by: []` and no `shaped-by-derived` key
- **When** it is shown
- **Then** the header reads `shaped-by: (never derived — /specs regen core fills it)`, and no other line suggests a regen for it

#### Scenario: The header line

- **Given** the spec for `core`, generated on 2026-11-02, with `shaped-by: [FEATURE-004]` and `shaped-by-derived: true`
- **When** it is shown
- **Then** the header reads `core · generated 2026-11-02 · shaped-by: FEATURE-004`

#### Scenario: Partial derivation

- **Given** a spec with `shaped-by-derived: true` and `shaped-by-unresolved: 5`
- **When** it is shown
- **Then** the provenance is followed by "(5 tasks left no evidence)"

#### Scenario: Ambiguous prefix

- **Given** areas `report-daily` and `report-weekly`
- **When** the user shows `report`
- **Then** the map's areas are listed and nothing is printed

#### Scenario: A job the map says it does not cover

- **Given** a map whose `not-covered:` holds one entry, `Data migrations`, with its reason
- **When** the user runs `show` with no area
- **Then** the area lines are followed by `not covered: Data migrations — <its reason>`

### Requirement: Jobs no area covers are hand-written, never derived

The system SHALL accept an optional `not-covered:` list in `.map.yml`, each entry a job and the reason no area covers it; no verb SHALL derive, add or drop an entry, a re-discovery SHALL carry the list over as it stands, and an absent list SHALL mean that nobody listed any, not that everything is covered. The map template SHALL ship the key commented out.

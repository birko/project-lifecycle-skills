# /tasks new — create EPIC / STORY / TASK

Interactive scaffold of a new task tree node.

## Steps

0. **Parse flags** the caller may have passed:
   - `--no-plan` — skip the auto-plan step (see step 12).
   - `--from-feature FEATURE-NNN` — this task is being decomposed from a feature (the [[feature]] skill passes this). When present:
     - Set `{{FEATURE}}` frontmatter to `FEATURE-NNN` (otherwise `{{FEATURE}}` is `null`).
     - Skip re-asking for Context — pull it from the feature's `docs/features/FEATURE-NNN/decisions.md` row(s) and `idea.md` that triggered this task.
     - The caller usually also passes `--no-plan` for batch decomposition; respect it.
   - `--from-review <finding-ids> [--source <ref>]` — this task remediates findings from a review /
     audit / spec-harvest pass ([verbs/intake.md](intake.md) passes this, once per task, exactly as
     `/feature decompose` passes `--from-feature`). When present:
     - Set `{{FINDINGS}}` frontmatter to the id list (`[CR-7, CR-9]`); otherwise `[]`.
     - Skip re-asking for Context — write the findings' own evidence into `## Context`: the
       `file:line` each was raised against, the mechanism, and `--source` if the pass left a
       reference. **The task must stand alone** — a reader must not need the review output to work
       it, because that output is transient (stdout / a PR comment) and will be gone.
     - Draft `## Acceptance criteria` from *what must hold once fixed*, not from "apply the
       suggestion" — the criteria are an independent target, and a review's proposed fix is a
       hypothesis until step 3 of [[fix-next]] re-verifies it.
     - The caller passes `--no-plan` for batch intake; respect it.
     - `--from-feature` and `--from-review` compose: a finding inside a feature's surface carries both.
   - `--from-field [--source <ref>]` — this task records a defect found by **using** the product, with no
     review pass behind it. Where `--from-review` receives ids a pass already minted, this one **mints**
     the id, because no pass ran to do it. When present:
     - Mint the next `FIELD-NNN` — take the current max `FIELD-NNN` over every `findings:` list in **every copy
       of the task tree** ([SKILL.md § ID generation](../SKILL.md#id-generation) names the copies, and is searched as that
       section searches for `^id:`, with the pattern `^findings:.*FIELD-[0-9]+`: `git grep -h -E` over the
       branches, the same over this tree's and every other worktree's `tasks/`). Take **every**
       `FIELD-[0-9]+` on each matching line, since one list can hold several (`findings: [CR-1, FIELD-002,
       FIELD-005]`), and compare them as numbers. `^findings:` leaves out the template's `# findings:`
       comment and any `FIELD-NNN` quoted in prose. Then increment,
       zero-pad to three digits — and set `{{FINDINGS}}` to `[FIELD-NNN]`. **When no copy holds any
       `FIELD-NNN`, the first is `FIELD-001`**: never `FIELD-000`, and never unpadded. The
       counter is **tree-wide, not per-epic**; [intake.md](intake.md)'s prefix table owns the prefix and
       the reason the scope differs from every other one.
     - Write the **field evidence** into `## Context`: what was being done, what happened instead, and the
       repo, version or invocation it happened in. `--source` carries a reference if there is one (an issue,
       a transcript, a sibling repo's path). The same standing rule as `--from-review` applies and matters
       more here: **the task must stand alone**, because a field report's context is a conversation that
       will be gone.
     - Draft `## Acceptance criteria` from *what must hold once fixed*. A field report describes a symptom;
       the criteria are the independent target, and [[fix-next]] step 3 re-verifies the mechanism before
       anything is written.
     - **Report the minted id in step 13's summary.** The whole point of the flag is that the task is now
       in [[fix-next]]'s pool, and a caller who is not told the id cannot tell that from a task that merely
       looks like a defect.
     - Composes with `--from-review` only in the odd case where a review *later* confirmed a field report;
       then both ids ride in `findings:`. Do not mint a `FIELD-NNN` for a finding a pass already numbered.
     - **An already-filed task joins the pool through the mint alone.** A defect filed earlier without an
       id, by hand or by `spawn`, is not created again. Only three things run for it, named here so no
       reader has to scope a general sentence:
       - **Runs:** the mint above; adding the id to that task's existing `findings:` list (append it, and
         keep any ids already there); and reporting the id and its consequence as step 13 does.
       - **Does not run:** steps 1–10b, which create a file. The `## Context` and `## Acceptance criteria`
         drafting above also stays out: the task already has both, and someone else wrote them. Step 11 does
         not run either, because no status or placement changed, so the dashboard is still true. Nor does
         step 12, because drafting a plan onto a task somebody filed is not what was asked.

1. **Find task root** — walk up from cwd: a directory containing `tasks/.config.yml` wins; else the project root (`*.slnx`/`*.sln`, then `.git`) → `<root>/tasks/`. A project's CLAUDE.md may override placement (aggregator repos hosting cross-cutting epics for a polyrepo family).
   - If `tasks/.config.yml` is **missing** → run the [mode detection flow](#mode-detection-flow) first. Write `.config.yml` before creating any task files.

2. **Determine level** (skip prompt if user passed it as arg, `/tasks new epic|story|task`, or the request states it in words, § *Unanswered questions*):
   - `epic` — area of concern
   - `story` — user behaviour under an epic
   - `task` — single implementable unit

   **Decision test** — when the user is unsure (or their ask doesn't match the level they picked), walk down:
   - Is it a **lasting area** that will keep accumulating behaviours over time (auth, imports, performance, a migration programme)? → `epic`. Epics are rarely "finished" — only one-shot epics (e.g. a migration) have a concrete done-when.
   - Is it **one observable user behaviour** — can you phrase it as "As a [persona], I want [capability] so that [value]"? → `story`. If you can't fill that sentence, it isn't a story.
   - Is it a **single implementable unit** — completable in one sitting/PR, with acceptance criteria you could check off? → `task`; how to cut one is [slicing.md](../slicing.md). Tasks are the only level that gets *done*; epics and stories mostly stay open.
   - Rules of thumb: too big for one PR but still one behaviour → keep it a `story` and split into tasks; several distinct behaviours → `epic` with stories under it (mirrors [[feature]] decompose: "a feature usually maps to one STORY or a small EPIC"). When genuinely torn between story and task, pick `task` — promoting a task to a story later is cheap; a hollow story is noise.

   Put this question:

   > **Is this an epic, a story or a task?**
   > · **epic** — a lasting area that keeps gaining work. · **story** — one user behaviour. · **task** — one implementable unit.

   **Unless a caller set it or the request states it.** **No answer, or nobody to ask:** apply the decision test above to the request, and mark `level`
   (§ *Unanswered questions*, below).

3. **Ask the title** — short noun phrase. Generate slug: lowercase, hyphens, ASCII only, max 50 chars. Strip stop words only if title would exceed length.
   Put this question:

   > **What should this <level> be called?** A short noun phrase, such as `Password reset email sent twice`.

   **Unless a caller set it or the request states it.** **No answer, or nobody to ask:** write a short noun phrase from the request itself, and mark `title`.

4. **Ask for parent** (story/task only):
   - **story** → list existing epics with their IDs + titles, user picks one (epic must exist; if none, propose `/tasks new epic` first).
   - **task** → list epics and stories under each. User picks story ID, **or** epic ID for a direct-child task, **or** "none" to place in `_loose/`.
   - **List every candidate whatever its status, and mark the closed ones.** Placement follows ownership,
     not status:

     | Candidate reads | Show it as | When chosen |
     |---|---|---|
     | `planned` / `in-progress` | plain | file under it |
     | `done` | `EPIC-009 <title> (done — choosing it reopens it)` | file under it; step 10 reopens it |
     | `cancelled` | `STORY-014 <title> (cancelled — won't-do)` | put the question below |

     Put this question, listing the candidates as the table shows them:

     > **Where does "<title>" belong?**
     > · `1. STORY-001 Password login (done — choosing it reopens it)` · `2. EPIC-002 Reporting` · …
     > · **none** — `_loose/`, for work no epic or story owns (task only).

     **Unless a caller set it or the request states it.** **No answer, or nobody to ask:** choose the candidate whose title and body own the subject, and mark
     `parent`. When none clearly does, a task goes to `_loose/` (a finding gets its `FIELD-NNN` there, as
     the cancelled path below says), and a story is **not created**: report
     `not created: no epic owns "<title>" — /tasks new story again and choose one.`

     **`done` is not a reason to pick `none`.** A done container that owns the work takes it and reopens
     ([SKILL.md](../SKILL.md) § *Roll status up to parents*). `_loose/` would lose the placement and leave
     the task unranked.

     **A `cancelled` candidate** — chosen, or inherited from a caller such as [spawn](spawn.md). Put this question:

     > **STORY-NNN "<title>" is cancelled (won't-do). File the new item under it and reopen it, or file it elsewhere?**
     > · **Reopen and file here** — it goes back to `in-progress`.
     > · **File under <nearest ancestor that is not cancelled, or `_loose/`>** — the cancel stands.

     **No answer, or nobody to ask:** do not reopen. File under the nearest ancestor that is not cancelled
     (the epic above a cancelled story; a `done` one takes it and reopens, as above), else `_loose/`, and report
     `STORY-NNN is cancelled — <new id> filed under <where>; nothing chose to reopen it. /tasks move <new id> --to STORY-NNN reopens it if the cancel no longer holds.`
     - **A task that is a finding and would land in `_loose/`** gets its id here: mint a `FIELD-NNN` exactly
       as `--from-field` does, unless it already carries one. Loose and id-less, it is outside [[fix-next]]'s
       pool ([spawn.md](spawn.md) step 4).
     - **A story has no such fallback**, since it needs an epic and cannot be loose. A story under a cancelled
       epic with no answer is **not created**: report
       `not created: EPIC-NNN is cancelled and nothing chose to reopen it — /tasks new story again and choose it, or another epic.`

5. **Ask priority and assignee** (task only):
   - Priority: P0 / **P1** (default) / P2 / P3. These are the common values, not the only ones: write any `P<n>`
     the user gives exactly as given. The Collection pass buckets whatever priorities are present and `export`
     sends any value, so a value this step refused could still be read and exported but never created.
   - Assignee: a value from the template's `# assignee —` comment ([templates/TASK.md](../templates/TASK.md)); default **`agent`**

   Put this question:

   > **Priority and assignee?** Priority `P0`–`P3` (default `P1`); assignee `agent` (default), `unassigned`, `human`, or an installed agent type's name.

   **Unless a caller set them or the request states them** (each independently). **No answer, or nobody to ask:** `P1` and `agent`, and mark `priority, assignee`.

6. **Generate ID**:
   - Take the max for the requested type over **every copy of the tree**, as
     [SKILL.md § ID generation](../SKILL.md#id-generation) names them; then increment and zero-pad to 3 digits.
   - First of a type: `EPIC-001` / `STORY-001` / `TASK-001`.

7. **Compute file path**:
   - epic: `tasks/EPIC-NNN-slug/EPIC.md`
   - story: `tasks/EPIC-PPP-pslug/STORY-NNN-slug/STORY.md`
   - task with parent story: `tasks/EPIC-PPP-pslug/STORY-PPP-pslug/TASK-NNN-slug.md`
   - task with parent epic (direct child): `tasks/EPIC-PPP-pslug/TASK-NNN-slug.md`
   - task without parent: `tasks/_loose/TASK-NNN-slug.md`

8. **Render the template** from `templates/{EPIC|STORY|TASK}.md`, substituting placeholders:
   - `{{ID}}` — generated ID
   - `{{PARENT}}` — parent ID (or `null` for orphan task / epic)
   - `{{CREATED}}` — today (`YYYY-MM-DD`)
   - `{{STATUS}}` — `planned` for epic/story, `todo` for task; `done` for an epic [intake](intake.md) files as a record of a pass that dropped every finding
   - `{{PRIORITY}}` — `P<n>`, the value step 5 settled (task only)
   - `{{ASSIGNEE}}` — a value from the template's `# assignee —` comment (task only); never write `ai`
   - `{{FEATURE}}` — `FEATURE-NNN` from `--from-feature`, else `null` (task only)
   - `{{FINDINGS}}` — the id list from `--from-review`, or the single `FIELD-NNN` minted by
     `--from-field`, else `[]` (task only)
   - `{{KIND}}` — `review-intake` when [intake](intake.md) is scaffolding a review pass's epic, else omit the line entirely (epic only)
   - `{{SOURCE}}` — provenance for a `review-intake` epic; [intake](intake.md) step 5 owns what it carries, and it always names the pass. Omit the line for a normal epic (epic only)
   - `{{THEME}}` — the subject-ladder **slug** from [intake](intake.md)'s table when it is scaffolding
     a review-intake theme story, else **omit the field and its two comment lines entirely** (story
     only). Same rule as `{{KIND}}`/`{{SOURCE}}`: an ordinary story has no ladder position, and a
     rendered-but-empty `theme:` would read as a declared value rather than an absent one
   - `{{OWNER}}` — human/ai/both (epic only; default `human`)
   - `{{AFFECTS}}` — `[]` unless the EPIC is cross-cutting in an aggregator repo of a polyrepo family (see SKILL.md § Shape detection); then ask the user which sub-projects it affects and write the list. Put this question:

     > **Which sub-projects does "<title>" affect?** Give their folder names, or `none`.

     **Unless a caller set it or the request states it.** **No answer, or nobody to ask:** write `[]` and mark `affects` (§ *Unanswered questions*). The template
     always renders the line, and a bare `[]` reads as "affects nothing". An answer of `none` writes `[]`, unmarked.
   - `{{TITLE}}` — the title from step 3
   - `depends-on:` (not a token; the task template renders `[]`) — left as `[]` unless the request names what the new
     item waits on, and **never asked for**: an unstated wait is no wait. For a **task**, write the named task or
     story ids, and add this task's id to the `blocks:` of each **task** named (a story has no `blocks:`).
     **A task created under a story that waits inherits the wait.** When the parent story's body carries a
     `Waits on <id>[, <id>].` line under its `# Heading`, add each id it names to the new task's `depends-on:`
     (skipping one already there) and treat it as named above, `blocks:` included. Do it for **every** task created
     under that story, not only the first: each one waits for the same reason, and the line is the only record
     of the wait a later task could be created from. A wait the story's line names is copied, never asked about.
     A **story** carries no edge field: write the wait as one line under its `# Heading` (`Waits on STORY-NNN.`),
     naming tasks or stories only, and step 13's confirmation says each task created under it will carry
     `depends-on: [<id>]` ([slicing.md](../slicing.md) § *Where the edges live*).
     An **epic** records no wait, and neither does a story's line name an epic: an epic id is not an edge target.
     Write nothing for it, and step 13 reports `wait not recorded: <id> — an epic neither waits nor is waited on;
     name the story that waits, or the story inside <id> it waits for`

9. **For task: offer to draft body sections** (Context / Acceptance / Out-of-scope / **Human test plan**) using any context already in the conversation. User reviews/edits before writing. If you can't draft confidently, leave the templates' placeholder copy and tell the user to fill it in.
   Put this question, naming only the sections no step-0 flag drafted, in this order: Context, Acceptance
   criteria, Out of scope, Human test plan (`--from-feature` drafts Context; `--from-review` and `--from-field`
   draft Context and Acceptance criteria). Join two names with "and", three or four with commas and a final
   "and":

   > **Shall I draft the <sections> from what we have discussed?** You review them before I write the file.

   With no flag, `<sections>` is all four; with `--from-feature`, `Acceptance criteria, Out of scope and Human
   test plan`; with `--from-review` or `--from-field`, `Out of scope and Human test plan`. **When no section is
   left, put no question and mark nothing.**

   **No answer, or nobody to ask:** draft the sections the question named when the request gives enough to do
   so confidently, and mark `body sections`; otherwise leave the placeholder copy and report them as unfilled.
   - **Human test plan** — draft concrete manual steps only for behaviour automated tests can't cover (UI/UX, edge cases, external integrations). If the task is plainly unit-testable, write `N/A — fully covered by automated tests` rather than inventing filler steps. When `--from-feature` is set, mine the feature's prototype + decisions for the UI/UX flows worth manual-testing.

10. **Write the file** with the Write tool, with the mark line under its heading when any field was
    inferred (§ *Unanswered questions*).
    - **The new item is open** (anything but `done` or `cancelled`) **and its parent reads `done`, or
      `cancelled` and step 4 chose to reopen it** → set the parent to `in-progress` in the same change, with
      its dated `> Reopened` line ([SKILL.md](../SKILL.md) § *Roll status up to parents*). Writing the child
      and leaving the parent for later leaves a `done` container over an open child if the run stops in between.
    - **Then check the epic above a parent story, whether or not the story was reopened.** A `planned` story
      can sit under a `done` epic (left by `close --epic --force`), and an open task in it makes that epic's
      `done` false too. Reopen a `done` epic the same way. A `cancelled` one asks first, for the reason
      step 4 gives, but with its own question: the item is already placed in its open story, so only the
      epic's state is in question. Put this question:

      > **EPIC-NNN "<title>" is cancelled (won't-do), and <new id> goes into STORY-NNN, an open story under it. Reopen EPIC-NNN?**
      > · **Reopen it** — it goes back to `in-progress`, with its dated `> Reopened` line.
      > · **Leave it cancelled** — the cancel stands over open work, and the report names it.

      **No answer, or nobody to ask:** do not reopen, and still file the item in its story. Report
      `EPIC-NNN is cancelled over open work — <new id> filed under STORY-NNN; nothing chose to reopen it. Whether the cancel still holds is a person's call; /tasks move <new id> --to <ID> re-homes the task if it does.`
      Never leave it unreported: a cancelled epic over an open child is a container its children contradict,
      and a run that created it silently hands the next reader a contradiction with no cause.
    - **With an upstream, an open new item also runs the unlanded-record check** of [SKILL.md](../SKILL.md)
      § *Roll status up to parents* on its parent and the epic above a parent story, **whatever they read**.
      The bullets above fire only on a parent reading `done` or `cancelled`, and a container closed on an
      unlanded `record/<ID>` still reads `in-progress` here, so they never reach that check.
    - **A new item that is itself `done` or `cancelled`** ([import](import.md) brings in closed issues this
      way) reopens nothing. A closed child does not falsify a closed parent, as [move](move.md) already says.

10b. **Backfill the feature ledger** — runs whenever the new task carries a non-null `feature: FEATURE-NNN`, **whatever set it**: the `--from-feature` flag, a value inherited from its parent, or one written by hand. Write this `TASK-NNN` into the `→ Tasks` column of the owning decision row(s) in `docs/features/FEATURE-NNN/decisions.md` (idempotent — skip IDs already listed), and append the History line `{{DATE}} — D<n> decomposed → TASK-NNN`. Via `/feature decompose`, leave the batch History line to its step 4 instead.

     **Gate on the link, not on the flag.** That column means *"the tasks realizing this decision"*, so a task carrying a feature link belongs in it regardless of which path minted it. Gating on `--from-feature` left a hole exactly where tasks are filed fastest: work discovered mid-fix is created under an existing parent and **inherits** the feature, so no flag is passed — and it wasn't a `/tasks spawn` either, so [spawn.md](spawn.md) step 6 doesn't fire. Three writers of one column, all keyed on *how the task was created* rather than on *whether it has a feature*, and the busiest path matched none of them. Measured on a real tree: 15 tasks over 5 days, one per fix that uncovered its successor, none of them visible to the feature that owned them until [[roadmap]]'s DV9 caught the lot.

     **Resolving the row when no decision originated the task** (the inherited case — there is no "originating" row to write to): match the task's parent STORY against the decision rows, which name their story (`Spec-harvest — high findings ([[STORY-051]])` → that row); an epic-direct task goes to the row covering work tracked outside any story. If no `approved`/`changed` row covers it, do **not** invent the link — this is new scope arriving through the back door, so follow [spawn.md](spawn.md) step 6's routing (append a new `proposed` row, tell the user it needs `/feature decide`).

     This closes the **creation** path only. A task whose `feature:` is filled in later still slips past it, so DV9 remains the backstop — it is a periodic audit, not a redundant one.

11. **Regenerate dashboard** — chain to [verbs/triage.md](triage.md) logic. Update `tasks/README.md`.

12. **Auto-plan (task only)** — if level is `task` AND user did **not** pass `--no-plan`, chain into [verbs/plan.md](plan.md) for the freshly-created TASK ID. Skip for epic/story (they don't get plans). Skip silently if `--no-plan` was passed (use case: batch-creating tasks without grilling on each one).
    The chained `plan` prints no confirmation of its own: its step 8 lines go into step 13 below, so the run
    ends in one confirmation with one next-step hint.

13. **Confirm** — print the lines below. A verb that prints its own summary in place of this one relays
    every one of them ([SKILL.md](../SKILL.md) § *Roll status up to parents*):
    - File path created
    - **The mark line**, when the file carries one, and any body section left unfilled (step 9)
    - **Each container step 10 reopened**, as `STORY-NNN reopened: <new id> is now <its status>`, and any
      cancelled parent step 4 declined to reopen, and any cancelled epic step 10 left over open work, each
      with its report line
    - **Every `record/<ID> is unlanded …` or `record/<ID> not checked: <reason>` line** step 10's check produced
    - **A wait step 8 recorded**: `depends-on: <ids>` for a task (and each task whose `blocks:` gained it); for a
      story, `waits on <id> — each task created under it carries depends-on: [<id>]`; for a task under a waiting
      story, `depends-on: <ids> — inherited from STORY-NNN`; and step 8's `wait not recorded` line for an epic
    - Next-step hint depending on level:
      - epic → "Add stories with `/tasks new story`"
      - story → "Add tasks with `/tasks new task`"
      - task → "Start work with `/tasks pick {{ID}}`" (or "Plan was skipped — run `/tasks plan {{ID}}` later" if `--no-plan`)
    - **When step 12 ran `plan`, its step 8 lines** above the hint: whether grilling ran, each unspawned split
      signal, any heading demotion, or the plan failure. `plan`'s own hint is not printed; the one above
      replaces it
    - **Any copy of the task tree the id scan could not read** (step 6 — [SKILL.md § ID generation](../SKILL.md#id-generation)),
      by path: the id may still collide there, and nobody else will say so.
    - **The minted `FIELD-NNN`, when `--from-field` was passed**, and what it bought: *"minted FIELD-003 — this
      task is now in `/fix-next`'s pool."* Say the consequence, not just the id. A task that entered the pool
      and one that merely reads like a defect are indistinguishable from the outside, and that ambiguity is the
      whole reason the flag exists.

## Unanswered questions

Every field a question in this verb asks for must exist in the file, so an unanswered one cannot be left
out. It gets the fallback its step names and is **marked as inferred**, or the next reader takes a guess for
a decision.

- **The mark** is one line directly under the new file's `# Heading`, written only when something was
  inferred, naming every such field:
  `> Filed with nobody to answer — inferred, not chosen: <fields>.`
  Step 13 repeats it. Other verbs read it too, and each cites this section, so search for the section's
  name before changing the line's wording. Whoever confirms the values deletes the line.
- **A field a calling verb sets is not asked for here and never marked.** That covers a value passed as an
  argument, one the caller pre-fills or derives by its own rules, one of its stated defaults, and the body
  sections a step-0 flag drafts. A rule chose it, not a guess. Each question below runs only for a field
  still unset. A caller that wants its values confirmed asks that itself ([spawn](spawn.md) step 4).
- **A value the request states is answered, not inferred.** The person who invoked this verb named the
  value itself: an id (`under STORY-001`), a title in quotes under the rule below, a priority or assignee by name, the level in
  words (`file a task for …`). Write it, put no question, and mark nothing: copying a value someone gave is
  not a guess, and marking it makes the record say nobody chose a value somebody did. **A value read off the
  request's subject is still the fallback, and still marked**: choosing the parent whose title fits, or a
  noun phrase this run composes as a title. Nobody named those; this run chose them. Four edges:
  - quoted text is a stated title only when the request introduces it as the title (`called "…"`,
    `titled "…"`, `named "…"`, `title: "…"`) or it is this verb's own argument (`/tasks new task "…"`). Any
    other quoted text, such as `The defect: "export writes a header row even when there are no rows"`, is a
    description: step 3's fallback composes the title from it, and `title` is marked;
  - a stated id that does not resolve, or names the wrong level, is not stated: put the step's question;
  - a stated parent that is `cancelled` still gets step 4's cancelled question, because naming it did not
    choose to reopen it;
  - a stated parent that is `done` reopens as step 10 says, with no `(placement inferred …)` suffix.

  This covers a person's request only. A calling verb's values are the bullet above, whatever they say.
- **An inferred parent that reopens a container says so there too.** Its `> Reopened` line ends
  `(placement inferred — see <new id>)`, since the reopen is a side effect of that guess on another record.
  A parent the request stated reopens without the suffix.

## Mode detection flow

Runs once per project, when `.config.yml` is missing.

1. **Scan signals**:
   - `Test-Path .github/ISSUE_TEMPLATE` → suggest `hybrid (github)`
   - Grep CLAUDE.md + README for `*.atlassian.net/browse/` or another Jira-shaped URL → suggest `hybrid (jira)`
   - Neither → suggest `local`
2. **Ask the user**, via AskUserQuestion, with the scan's suggestion pre-selected. Put this question:

   > **How should this project track tasks?**
   > · **local** — markdown files in `tasks/` only.
   > · **hybrid (github)** — files plus synced GitHub Issues.
   > · **hybrid (jira)** — files plus synced Jira issues.

   **No answer, or nobody to ask:** fall back to **`local`** and write it **annotated**, as

   ```yaml
   mode: local                    # defaulted — nobody was asked; change with /tasks migrate
   ```

   then say in the confirmation that the mode was defaulted rather than chosen. **Unless [SKILL.md](../SKILL.md)
   § *Shape detection* inferred the task root this run** (its step 4's answer-less path): then write nothing, use
   `local` for this run only, and report both the root and the mode as inferred — a written `.config.yml` is the marker
   that makes the root question never come back, so writing it would turn a guess into the permanent answer. `local` is the only
   option that needs no external credential and no remote, so it is the one value a run can pick without
   asserting something about the world. Unlike `integration:`, **omitting `mode:` is not available** where a root was found —
   every other verb reads it — so this is the write-and-mark case rather than the leave-absent one, and
   the annotation is what stops a later reader taking a fallback for a decision. **`/tasks migrate` is what
   clears it**, not a later run of this flow — mode detection runs only when `.config.yml` is missing, so
   once the annotated line exists nothing here revisits it. This annotation and `integration:`'s declination
   marker ([init.md](init.md) step 3) are one convention in its two shapes: a field that cannot be absent is
   written with its fallback and annotated inline; a field that may be absent stays absent, with a marker
   comment when someone declined. Verbs that read the field never read either comment.

3. **For hybrid (github)**: ask for the repo, defaulting to `git remote get-url origin` parsed to `owner/name`:

   > **Which GitHub repository should issues sync to?** (`owner/name` — `<parsed default>`)

   Optionally, and only after that resolves: *"Any default labels to put on every synced issue? (blank for none)"*.
   **No answer:** take the parsed default when there is one; with no remote **and** no answer, fall back to
   `local` and say why (§ Edge cases already owns that fallback).

4. **For hybrid (jira)**: ask for the project key:

   > **Which Jira project key should issues be created under?** (e.g. `SUP`)

   **No answer:** there is no defensible default — a wrong key files work into someone else's project — so
   fall back to `local`, leave `project:` unwritten, and report the key as unresolved.

5. **Write `tasks/.config.yml`** from [templates/config.yml](../templates/config.yml).

## Edge cases

- **Slug collision** — if the slugged folder/file already exists, append `-2`, `-3`, etc. (not `-002` — keep it short).
- **No epics yet, user wants story/task** — prompt "no epics — create one first?" and chain into `/tasks new epic` if confirmed.
- **Cross-cutting EPIC in an aggregator repo** — when the project's CLAUDE.md designates this repo as the polyrepo family's aggregator (see SKILL.md § Shape detection), a new EPIC here is cross-cutting: step 8's `{{AFFECTS}}` question.
- **Existing `tasks/` but no `.config.yml`** — skill was previously used in a different version. Run mode detection to backfill.
- **Parent is `done` or `cancelled`** — step 4's table: a `done` one takes the child and reopens, a `cancelled` one asks.
- **`_loose/` doesn't exist yet** — create it when first loose task is added; never create it eagerly.

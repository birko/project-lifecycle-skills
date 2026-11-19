---
name: tasks
description: Hierarchical task tracking with Epics → Stories → Tasks as markdown files in a project-local `tasks/` folder. Use when user says "/tasks new", "/tasks pick", "/tasks plan", "/tasks spawn", "/tasks close", "new task / epic / story", "novy task / epic / story", "task dashboard", "pick a task", "what's next", "what's planned", "that should be its own task", "import todo", "export to github", "migrate to jira", or any task-management slash command. `/tasks pick` offers to draft the implementation plan before work starts; `/tasks spawn` turns work discovered mid-flight into its own correctly-placed task instead of widening the one in hand. The bare-`/tasks` snapshot is feature-aware — it cross-checks `docs/features/` and flags drift via the [[roadmap]] engine, so "what's next/planned" spans both trees. Supports local mode (files only) and hybrid mode (files + GitHub Issues / Jira sync via gh CLI / Atlassian MCP).
---

# tasks

Hierarchical task tracking: **Epics** → **Stories** → **Tasks** as markdown files under a project-local `tasks/` folder. Every TASK file is self-contained with Context / Acceptance / Out-of-scope so a human or AI agent can pick it without re-discovery.

## Verbs (router)

User invokes as `/tasks <verb> [args]`. Read **only** the verb file matching the request — don't preload all of them — then the files it links to, as its steps need them.

| Verb | What it does | File |
|---|---|---|
| `init` | Bootstrap **or reconcile** `tasks/` — write `.config.yml`, or add fields an older one predates (mode/integration passable as args) + initial dashboard; chained by [[new-project]] and delegated to by [[adopt-project]] | [verbs/init.md](verbs/init.md) |
| `new` | Create EPIC, STORY, or TASK (auto-runs `plan` for TASK) | [verbs/new.md](verbs/new.md) |
| `triage` | Regenerate `tasks/README.md` dashboard | [verbs/triage.md](verbs/triage.md) |
| `audit` | Scan the backlog for duplicates, mergeable/splittable, stale, broken-link, and incomplete tasks (suggest-only; `--fix` to apply safe ones) | [verbs/audit.md](verbs/audit.md) |
| `show` | Read-only view of an EPIC/STORY/TASK by ID | [verbs/show.md](verbs/show.md) |
| `plan` | Draft `## Implementation plan` for a TASK (optional grill) | [verbs/plan.md](verbs/plan.md) |
| `pick` | Pick task, offer to plan it first, mark in-progress, start work | [verbs/pick.md](verbs/pick.md) |
| `spawn` | Work discovered mid-flight → its own task, placed under the right parent, wired into the origin's plan, reconciled with the feature ledger | [verbs/spawn.md](verbs/spawn.md) |
| `intake` | A review/audit/spec-harvest **pass** → a drainable backlog: one EPIC (`kind: review-intake`), STORYs by subject theme, one TASK per fix group | [verbs/intake.md](verbs/intake.md) |
| `close` | Merge gate — task → `done`, or `verify` if sign-off pending (+ close remote in hybrid) | [verbs/close.md](verbs/close.md) |
| `move` | Re-home a task/story under a different parent — file **and** `parent:` together, with both sides' parents rolled up | [verbs/move.md](verbs/move.md) |
| `cancel` | Mark task/story/epic cancelled (won't-do; never deletes — mirrors a `removed` decision) | [verbs/cancel.md](verbs/cancel.md) |
| `block` / `unblock` | Hold a task — it keeps its state and stays on offer, marked, but cannot be started or finished (or release it); optionally wires `depends-on` | [verbs/block.md](verbs/block.md) |
| `import` | Import from file / GH issue / Jira ticket | [verbs/import.md](verbs/import.md) |
| `export` | Push local task to GH/Jira (hybrid only) | [verbs/export.md](verbs/export.md) |
| `migrate` | Bulk export + switch to hybrid mode | [verbs/migrate.md](verbs/migrate.md) |
| `help` | Print the table above as a plain list, one `<verb> — <what it does>` line per row with this row left out, then the line `Bare /tasks shows the status snapshot.`, and exit: no file I/O, no project-root search, no collection pass | — (this row is the whole verb) |

If user types `/tasks` with no verb → render the **status snapshot** (see below).
If user types `/tasks help` → do what its row says.

**`--across`** — widen a *reading* verb to the sibling projects of a polyrepo, per § *Collection pass*
step 1b. Accepted by the bare `/tasks` snapshot, [`audit`](verbs/audit.md), and [[roadmap]].
**Every other verb rejects it rather than ignoring it**: print
`--across is not supported by this verb; it applies to /tasks, audit and roadmap.` and do nothing else.
This is a blanket rule over every verb not named in the sentence above, a verb added later included, so no
list of the refusing verbs is kept here to go stale. `pick` and `triage` also state their own reasons in
their files. A flag a verb silently swallows is worse than one it never had, because the caller reads the
promise, not the scope; and a `show` invocation carrying the flag is both plausible and, given the measured
id collisions, ambiguous by construction (which repo's `TASK-012`?).

**The rule lives here, once, rather than as a declaration in each refusing verb's file.** That is
deliberate: a twelfth verb added tomorrow is covered by a blanket rule and would be missed by a list.
`pick` and `triage` are stated separately because they refuse it for *reasons of their own* — a write
crossing a repo boundary — which a blanket sentence cannot carry.

**Refused with a reason by two more**, because a view and a write are different things:
- **`triage`** owns `tasks/README.md`, a **per-repo generated file** — no repo owns a dashboard of seven,
  and writing one repo's file from another's contents is the drift that rule exists to prevent. Across-mode
  renders to stdout instead; say so rather than silently writing.
- **`pick`** would cut a branch and edit files in a repo the user did not invoke from. Across-mode
  **names the owning repo** so a human can go there and pick it normally.

## Status snapshot (bare `/tasks`)

Compact terminal view — counts, what's active, what's next. Renders to stdout only; does not touch `tasks/README.md` (that's `triage`'s job).

1. Run the [Collection pass](#collection-pass) to enumerate everything and bucket by status.
2. Render. **Reading the template:** print each line as shown with its `<…>` slots filled. Text after `←` is a
   note to you and is never printed. A `...` line stands for more rows of the same shape. The "Next up" heading
   is printed whole, parenthetical included. Fields in a row are separated by two spaces and never padded into
   columns. When a row of the count tree is omitted, the last row printed takes `└─`:
   ```
   tasks/  (<mode>[: <provider details>])

   <E> epics · <S> stories · <T> tasks          ← singular for a count of exactly 1: "1 epic · 1 story · 1 task"
     ├─ todo:        <n>   (<n>× P1, <n>× P2, …)      ← one term per priority present, in order
     ├─ in-progress: <n>
     ├─ verify:      <n>
     ├─ blocked:     <n>
     └─ done:        <n>

   In progress: <list or "(none)">          ← a blocked one carries "⚠ blocked: <reason>", a taken one "taken: <branch>"
   Awaiting verification: <list or "(none)">

   Next up (top 3 in task order, blocked and waiting excluded):
     TASK-NNN  <title>  <priority>  <assignee>
     ...
     ordered by id where priority and created tie: <ids> (+<n> not shown) — nobody ranked them   ← only on a tie, § Collection pass
   ```
2b. **In `--across` mode**, the header names the declared root and how many projects participated, and
   every id in the body is rendered `<repo>/TASK-NNN`. A project without a `tasks/` tree is counted in
   the "of N" and never listed as missing. The header shape, written out so it is not re-invented:

   ```
   tasks/  (local) · root .. → family/ · 4 projects, 2 with task trees
   ```

   **Modes can differ between projects, so the slot renders the invoking repo's mode and says when the
   others disagree** — `(local; 1 of 2 differs)`. One merged header cannot be true for every row, and
   silently printing the first repo's mode makes it false for the rest.
   **Without the switch, print nothing about any of this** — no scope line, no "siblings available" hint,
   even when `siblings.root` *is* declared. The default output stays byte-for-byte what a repo with no
   declaration produces. It is tempting to add one helpful line, and that line is a change to the default
   view of every project in the family; the promise that the default is untouched is the whole thing
   protecting projects that are already correct. Someone who wants the wider view asks for it.
3. Append the `features/` slice — its shape and divergence rules are owned by [[roadmap]] (§ *Render — compact slice*); render that slice, don't re-derive the join here. Tasks awaiting verification are verification debt — surface them, don't bury them. Omit the `verify:` line and the "Awaiting verification" section when no task awaits verification; omit the whole `features/` block when `docs/features/` doesn't exist.
   **Zeros:** the `todo` breakdown has one term per priority that has at least one task, so a priority with none
   gets no term. When `todo` is 0, drop the parenthetical too. Every other status row is printed with its count,
   zero included. Only `verify:` has a rule that omits it, above. `cancelled` has no row in this view.

## Collection pass

Shared by `triage` and the bare-`/tasks` status snapshot. Single-pass enumerate + read + bucket — keep it cache-friendly.

**Default scope is one repo, and `--across` is the only thing that widens it.** Step 1b below is the
entire difference; every other step is unchanged, and a run without the switch must produce
byte-for-byte what it produces today. That is not a nicety — a polyrepo's sibling projects are
independent on purpose, and a collection verb that reaches outside its own repo unasked takes that away
from every project at once to answer a question only occasionally asked.

1. **Find task root** via shape detection.
1b. **`--across` only — widen to the sibling projects.** Skip this step entirely otherwise.
   - **Read `siblings.root` from `.config.yml`.** **A relative root resolves against the repo root — the
     parent of `tasks/` — never against `tasks/` itself.** State it because the two readings produce
     entirely different reports and nothing else in the file settles it: from `family/alpha`, `root: ..`
     means `family/`, not `family/alpha`.
   - **Absent → print exactly this line, first, before the header, then continue single-repo:**
     `siblings.root is not declared in tasks/.config.yml — continuing single-repo; --across did not widen.`
     Never infer the root from the directory layout: nothing in a repo determines whether "siblings" means
     one level up or the drive root, which is exactly why it is a declaration (§ *Read the declaration,
     never infer it* in a seeded project's guide). Sibling folders visibly sitting next to this one are
     **not** evidence of the root — that is the inference this rule exists to forbid.
   - **The invoking repo always participates, and is added explicitly rather than assumed to fall out of
     the probe.** The walk finds it only when the root is *above* it (`root: ..`, `../..`); an
     **aggregator** declaring `root: .` is the *parent* of the probed children and is never returned by
     the probe at all — which would silently drop exactly the cross-cutting epics § *Shape detection*
     sends `--across` here to surface. So: probe the children, then **union the invoking repo in**, and
     de-duplicate. The header counts **projects, not "siblings"** — a repo is not its own sibling, and
     counting it as one made the number read as a contradiction.
   - **Walk down from the root to find the members, and recompute this every run.** A **member** is a folder below
     the root that is a git repository (it holds `.git`) or, short of that, holds a `tasks/` directory (a subproject
     inside a repo, which the earlier one-level probe always counted). The walk **stops at each member and never enters
     it**, so a repo's own subfolders are never members, however deep it sits. A folder that is neither is walked into.
     The root itself is where the walk starts, never a member, even when it is a repo (an aggregator declaring
     `root: .`). Do not enter folders whose name starts with `.`, or `node_modules`. Do not cache which projects
     participate, and do not let `.config.yml` list them: a project that starts tracking tasks tomorrow has to appear
     without anyone editing a file, and a remembered list goes wrong precisely when it changes.
     **Why it walks down rather than reading one level** (decided by the user 2026-11-19, STORY-009): a real family
     puts its repos at different depths, one level down for some (`Framework/`) and two for others
     (`Consumers/Symbio/`), so no single folder's immediate children are the whole family. A one-level family reads
     exactly as before, because each child is a member and stops the walk at once.
   - **A member's task tree** is the `tasks/` directory at the member's top. A repo whose top holds none may keep its
     layer in a subfolder (a monorepo adopted that way, [[adopt-project]]'s git-root option (d)): then its task tree
     is the `tasks/` of an **immediate** subfolder that holds `tasks/.config.yml`, the marker § *Shape detection*
     reads first. Look one level into the repo and no further; a repo with neither participates with no task tree.
   - **Probe for `tasks/`, never for `tasks/.config.yml`.** § *Shape detection* steps 2-3 resolve a task
     root from `*.sln`/`.git` for a tree that has **no** config — a pre-skill or older-version tree, which
     `init`'s own edge cases call out as common. Gating on the config file would exclude a real, populated
     backlog **and then count it under "with task trees" as having none**, which is worse than excluding
     it loudly. It would also contradict the next bullet, which states the rule in terms of `tasks/`.
     A participating project with no `.config.yml` simply has no declared `mode`; say so rather than
     assuming one.
   - **The walk is bounded by its members, not by a depth.** It stops at every repo it meets, so a family root costs
     one pass over its non-repo folders. The hazard the earlier one-level rule was named for, a mistyped root that
     turns into a disk crawl, is now handled by the next bullet for a root that does not resolve, and by the header,
     which names the resolved root and the member count, so a root that resolves somewhere unintended is visible on
     the first run rather than absorbed.
   - **A declared root that does not resolve is reported, never worked around.** Missing, not a directory,
     or resolving outside the filesystem root: print
     `siblings.root '<value>' does not resolve to a directory — continuing single-repo.`
     and continue single-repo. Do not fall back to a parent, and do not retry at another depth — a typo'd
     root is the hazard the bound above is named for, so handle it here rather than letting the bound
     quietly absorb it. A root that resolves but holds **no** project with a `tasks/` tree is a different,
     legitimate outcome: report `0 projects with task trees` and print the invoking repo's own view.
   - **A project with no `tasks/` is not participating — it is not an error and not a gap.** In a real
     family this is the overwhelming *majority*: measured, **358 of 365 repos have no task tree** and only
     7 do. Treating that as a finding produces a report which is 98% noise; treating it as a crash makes
     the switch unusable.
   - Run steps 2-6 **per participating repo**, then merge, tagging every record with its owning repo.
   - **Qualify every id on output: `<repo>/TASK-NNN`**, where `<repo>` is the name of the folder that holds that
     member's `tasks/` (`Birko.Framework/TASK-672` for a monorepo whose layer sits in `Birko.Framework/`). **When two
     members' folders share a name**, which a walk at several depths can meet and a one-level probe never could, both
     are qualified by their path from the root instead (`Consumers/Shop/TASK-012`, `Archive/Shop/TASK-012`), and every
     other member keeps its bare name; a member outside the root (the invoking repo, added explicitly) is then named by
     its absolute path. A qualifier is only useful if it names one tree. Sibling repos have no shared counter, so bare ids
     genuinely collide — measured on a real family, **343 ids are minted in more than one tree and five
     exist in all seven**. That volume is why the alternative (detect and report collisions) was rejected:
     343 findings a run is a muted check. **Qualification is display-only — never renumber a task in a
     file**; independent numbering is the property being preserved, not a defect being worked around.
2. **Glob** in one pass:
   - `tasks/EPIC-*/EPIC.md`
   - `tasks/EPIC-*/STORY-*/STORY.md`
   - `tasks/EPIC-*/STORY-*/TASK-*.md`
   - `tasks/EPIC-*/TASK-*.md`
   - `tasks/_loose/TASK-*.md`
3. **Read each file's frontmatter** (Read the whole file; parse the YAML head between `---` fences). Capture: `id`, `parent`, `feature` (tasks, optional — links to a `docs/features/FEATURE-NNN/`), `status`, `priority` (tasks), `assignee` (tasks), `findings` (tasks, optional), `affects` (epics, optional), `kind` (epics, optional), `theme` (stories, optional), `accepted-divergence` (epics, stories and tasks, optional — read by [[roadmap]] § *Accepted divergences*), `created`,
   `depends-on`, `blocks`, and `blocked` (tasks, optional — its parsed value, never the raw line, per
   § *Lifecycle* → *Writing a `blocked:` value*). Read the first `# Heading` line of the body for the human title.
4. **Bucket** by level + status:
   - Counts: `{epics: {planned, in-progress, done, cancelled}, stories: {...}, tasks: {todo, in-progress, review, blocked, done, cancelled}}`.
     Read each status per § *Lifecycle* → *Reading a task's status*: `verify` counts in the `review` bucket,
     a task carrying the `blocked:` field counts in its own state **and** in `blocked`, which is therefore a
     count of blocked tasks rather than a state, and an old-form `status: blocked` counts in `blocked` only.
     So the rows need not sum to the task total; wherever counts are shown, say so when `blocked` overlaps
     another row (`blocked: 3 (2 also counted in their own state)`), or the table reads as an error.
     A **taken** task (step 5) counts in `in-progress`, **not** in `todo`, and so stays out of the `todo`
     priority breakdown below. Its file reads `todo`, but the branch says the work has started, and counting it
     in both would make the rows sum past the total with nothing to say why.
   - Priority sub-breakdown for `tasks.todo`: **one bucket per priority actually present**, ordered P0→P1→P2→P3→…
     Do **not** hard-code the set. A fixed `{P0, P1, P2}` silently drops any other value in use — measured on
     this repo, which has a `P3` todo task, so a three-bucket breakdown would have counted 21 of 22.
5. **Build indexes** other steps need:
   - `inProgressTasks[]` — TASKs with `status: in-progress`, **plus every taken task** (below), each taken one
     carrying the branch that took it, sorted in **task order** (below)
   - `inReviewTasks[]` — TASKs with `status: review` or `status: verify` (code done, awaiting sign-off). **In any workspace, also any task whose own branch copy reads `verify` or `review`** (`git show task/TASK-NNN:<task file>`, or `git show <remote>/task/TASK-NNN:<task file>` when the branch exists only on a remote, where there is no local ref to read). A close parked in a worktree writes `verify` on the task branch only, so the default branch's copy still reads `in-progress` (or `todo` with an upstream), and the debt would otherwise be invisible.
   - `nextUpTasks[]` — TASKs with `status: todo` (NOT blocked by either form, NOT taken — below, NOT **waiting**), sorted in **task order**.
     **Waiting** means its `depends-on:` holds an id that is unmet: a local task or story that is neither `done` nor
     `cancelled`, or another repo's id that is unmet or cannot be resolved, all read per [slicing.md](slicing.md)
     § *Where the edges live*. *Next up* answers *what can I start now*, and a waiting task cannot; ranking it there let it
     take a slot from startable work, and the reader learned it was waiting only from `pick`'s warning. [[fix-next]]
     already left such tasks out of its pool, so the two views disagreed (decided by the user 2026-11-19, TASK-431).
     A waiting task stays visible everywhere else: the dashboard tree and `pick`'s list mark it `⏳ waits on <ids>`,
     and `pick` still lets a person start it, with its warning.
   - **Task order: one total order, used by every list of tasks**, here and in any verb that lists tasks (`pick`
     points here). Three keys, in order:

     | Key | Order |
     |---|---|
     | `priority` | P0 first, then every other value present in its natural order (P0→P1→P2→P3→…), with no priority last. Never a fixed set: the step-4 rule above, for the same reason |
     | `created` | oldest first |
     | id | the number, lowest first, so `TASK-9` comes before `TASK-10`. Under `--across`, ties on the number break by repo name, since ids collide across repos and only `<repo>/TASK-NNN` is unique |

     **The id key always settles a tie, and that is why it is there.** `created` is a date with no time, and
     `/tasks intake` files a whole pass on one date, so priority and date tie routinely. Without a final key a
     list is not ordered at all, and two runs over one tree show a different "Next up". The id carries no
     judgement: it makes runs agree, nothing more.
     **So a ranked view says when the id decided something a reader can see.** A view that a person reads as a
     ranking (the snapshot's "Next up", `pick`'s numbered list) prints one line under the list whenever two
     tasks tie on priority and `created` and at least one of them is shown:
     `ordered by id where priority and created tie: TASK-012, TASK-013 (+2 not shown) — nobody ranked them`.
     List the tied tasks that are shown. Then count the tasks the cut left out that tie with a shown one: a
     hidden pair that ties only with each other changes nothing a reader sees. **The cut** is the view's own
     length limit (the snapshot's top 3). A task the view leaves out for another reason (taken, blocked, waiting, awaiting
     verification) was never in the ranking, so it is not counted. A list with no length limit counts nothing,
     and a list of one task has no tie to report. A list that is not read as a
     ranking (in progress, awaiting verification, the dashboard tree) uses the same order and prints no line.
   - **Taken** — a `todo` TASK whose `task/TASK-NNN` branch exists, locally (`git branch --list`) or on a
     remote (`git branch -r --list "*/task/TASK-NNN"`). In a project whose default branch tracks a remote,
     another clone's pick shows only as that pushed branch: the default branch's file still reads `todo`
     until the merge. So count it and show it as in progress, and never offer it as next work: it counts in the
     `in-progress` bucket (step 4), is listed in `inProgressTasks[]`, and every view that lists it renders it once,
     marked `taken: <branch>` with the branch as found (`task/TASK-NNN`, or `origin/task/TASK-NNN` for a remote
     one), so a reader can tell it from a task whose own file reads `in-progress`. This is
     derived from branches the repo holds, so it is recomputed every run, never written into the file.
     Without git there is nothing to derive, and the step is skipped.
   - **Branch-only** — a task whose `task/TASK-NNN` branch exists (locally, or on a remote as above) while the tree
     being collected holds **no file for it**. It happens whenever a task is filed with `/tasks new` and picked in place
     before anything committed its file on the default branch: the file rides onto the branch and is committed only
     there, so until the merge the default branch has no record of it (measured, TASK-427: a defect filed and fixed by an
     adoption, parked at `verify`, and on no dashboard). Collect it from the branch: find its file with
     `git ls-tree -r --name-only <branch> -- tasks/`, matching the id in the file name and then `^id: TASK-NNN[[:space:]]*$`
     in `git show <branch>:<path>`, and read its status, parent and title from that copy. It counts in its branch copy's
     status bucket, is listed where that status lists it (`inProgressTasks[]`, `inReviewTasks[]`, the tree under its
     parent), is never offered as next work, and every view marks it `on <branch> only`, so a reader can tell it from a
     task the default branch holds. Like *taken*, this is derived from branches the repo holds, so it is recomputed every
     run and never written into a file. Without git the step is skipped.
   - `byParent` map — for building tree views
6. **Read `.config.yml`** if present, expose `mode` + provider details so the snapshot header can render `(local)` / `(hybrid: github owner/name)` / `(hybrid: jira PROJ)`.

Performance: at hundreds of files, batch the Reads. Don't grep frontmatter line-by-line in separate calls.

## File layout

```
tasks/
  README.md                              ← auto-generated dashboard (owned by triage — never hand-edit; re-run it)
  .config.yml                            ← mode + provider settings
  EPIC-NNN-slug/
    EPIC.md
    STORY-NNN-slug/
      STORY.md
      TASK-NNN-slug.md
  _loose/                                ← orphan tasks (no parent epic)
    TASK-NNN-slug.md
```

See [templates/](templates/) for exact file shapes. Every TASK must have `## Context`, `## Acceptance criteria` (checklist), `## Out of scope`.

## Shape detection — where `tasks/` lives

Walk up from cwd in this order:

1. Directory containing `tasks/.config.yml` → use as task root. **Done.**
2. Otherwise find project root: `*.slnx`/`*.sln` first, then `.git`.
3. Task root is `<project-root>/tasks/`.
4. **Ambiguous → ask the user once** and write `.config.yml` so the choice sticks.

   **Ambiguous means steps 1-3 all fell through**: no `tasks/.config.yml` anywhere up the walk, no
   `*.slnx`/`*.sln`, and no `.git`. Naming the condition is half the fix — a branch whose trigger is only
   the word *"ambiguous"* is never recognised as having fired, which is exactly what happened in the drill
   this rule came from. Put this question:

   > **I can't tell where this project's root is — there's no `tasks/.config.yml`, no solution file and no
   > `.git` above `<cwd>`. Where should `tasks/` live?**
   > · **`<cwd>/tasks/`** — treat the current folder as the project root.
   > · **Somewhere else** — give the path.

   **No answer, or nobody to ask:** use `<cwd>/tasks/`, and **report the root as inferred rather than
   chosen**, naming the three signals that were absent. Do not write `.config.yml`'s marker silently on
   that path — the marker is what makes step 1 skip this question forever, so writing it unasked converts
   a guess into the permanent answer. Never infer the root from the surrounding brief or from what the
   task text happens to mention: that is not evidence about the repo, and it is what a cold runner did
   here when the branch gave it nothing.

A project's own `CLAUDE.md` may override placement — e.g. an aggregator repo that hosts
**cross-cutting epics for a polyrepo family** documents that rule locally (its epics list the
affected sub-projects in `affects:` frontmatter); each sub-repo's own work stays in its own
`tasks/` via the default walk-up. The auto-loaded project guide wins over this default.

**That split is collectable, and `--across` is how.** A rule telling people to file in N places while
every verb reads one of them is a rule the tool cannot execute — so the two halves are stated together:
work is filed per sub-repo, and a combined view is asked for with `--across`, which reads
`siblings.root` from `.config.yml` (§ *Collection pass* step 1b). **Opt-in, and read-only.** Measured on
a real 365-repo family: the per-repo half is already being followed by every independent product in it,
and the aggregator half is executing as written — what was missing was only the view across them.

## Mode (local | hybrid)

Configured in `tasks/.config.yml` (see [templates/config.yml](templates/config.yml)).

`/tasks init` creates it explicitly (a caller like [[new-project]] passes the mode as an arg so nothing is re-asked). If `.config.yml` is missing when any other verb runs first, fall back to the same flow, [verbs/new.md](verbs/new.md) § *Mode detection flow*, answer-less path included (no answer, nobody to ask, or `close --unattended`: write `mode: local` annotated as defaulted, and say so — on a root § *Shape detection* inferred, write nothing; new.md
says why): ask the user, suggesting based on signals:
- `.github/ISSUE_TEMPLATE/` present → `hybrid` (github)
- CLAUDE.md / README mentions a `*.atlassian.net` or other Jira-shaped URL → `hybrid` (jira)
- Neither → `local`

External mode (API-only, no local files) is **deferred to v2** — don't offer it.

## ID generation

Global counters per type — `EPIC-001`, `STORY-001`, `TASK-001` are each unique project-wide.

To find next ID, take the max per type of `^id: (EPIC|STORY|TASK)-([0-9]+)[[:space:]]*$`, increment, zero-pad to 3 digits.
**Every `^id:` pattern ends `[[:space:]]*$`, never a bare `$`.** Task files may carry Windows line endings, and a
bare `$` does not match before the `\r` in ripgrep (what an agent's Grep tool runs) or in `git grep` over a blob
stored with CRLF. Measured on a real tree with mixed endings: the bare form found 35 of 75 ids, so the next id
minted would have reused a number. `[[:space:]]` covers the `\r` in GNU grep, `git grep` and ripgrep alike;
`\r?` does not, because POSIX ERE has no `\r` escape. The lint enforces it (check 7).
**Take the max over every copy of the tree that can mint an id, not only the one you stand in.** Task branches
and worktrees are separate copies of `tasks/`, and each can create a task. With a max read from one copy,
two tasks worked in parallel each give their follow-up the same next id, and the second merge becomes an
add/add conflict or two files with one id. Collect ids from:
1. **this tree's `tasks/`**, including files not yet committed. **Without a git repo, this is the whole scan.**
2. **every local branch.** List them with plain `git branch --list`. Strip each line's leading `* ` (the
   current branch) or `+ ` (checked out in another worktree, the case this rule exists for), and skip a
   `(HEAD detached …)` line. Then run **one**
   `git grep -h -E "^id: (EPIC|STORY|TASK)-[0-9]+[[:space:]]*$" refs/heads/<a> refs/heads/<b> … -- tasks/` over all of
   them. Branches are shared by every tree, so this reaches other tasks' committed ids from anywhere.
3. **every other registered worktree's `tasks/`**, read by path from `git worktree list --porcelain`, which
   catches ids created there and not committed yet.

Use these plain forms and no command substitution or `--format=%(refname)` listing. A runtime that isolates a
session in its worktree refuses those as unverifiable, and accepts the plain ones. Recompute the scan on
every mint and never cache a counter, since the answer changes whenever any tree creates a task. **Write the
new file straight after the scan**, which keeps the window for two simultaneous mints as short as it can be.
**Say what the scan could not see.** A copy it could not read (a prunable worktree, or one the runtime
refuses) and branches that exist only on a remote are unseen, so an id minted there may still collide. The
verb's confirmation names the unreadable copies, or the summary that replaces it does (§ *Roll status up to
parents*). A skipped number is harmless. A duplicated one is the
defect.
`FIELD-NNN` findings ids are minted the same way, over every copy's `findings:` lists, with the pattern
[verbs/new.md](verbs/new.md) step 0 (`--from-field`) gives.

## Lifecycle

**Status vocabularies (normative):** TASKs use `todo` · `in-progress` · `verify` · `done` · `cancelled`, plus the `blocked:` field any open task may carry; STORYs and EPICs use `planned` · `in-progress` · `done` · `cancelled` (containers have no `todo`/`verify` and are never blocked — those belong to leaf tasks). Older files may say `review` or `status: blocked`; how to read them is the table below.
Every status has a verb that sets it — none requires hand-editing frontmatter: `new`→`todo`,
`pick`→`in-progress`, `close`→`verify`/`done` (a deferred merge stays `in-progress` and gains the
`blocked:` field), `block`/`unblock` add or remove the `blocked:` field and never change `status:`,
`cancel`→`cancelled`. (`cancel` and `block` mirror the [[feature]] ledger's `removed`/`deferred`
states — a deliberate, recorded non-completion, never a deletion.)

**Reading a task's status — two forms, both read everywhere, permanently.** The vocabulary is moving to
five statuses (`todo` · `in-progress` · `verify` · `done` · `cancelled`) plus a **`blocked:` frontmatter
field** holding the reason, absent when the task is not blocked (FEATURE-003). Every reader accepts both
forms, and keeps accepting the old one after the writers have moved, because task files in repos nobody
migrates are out of reach:

| In the file | Read as |
|---|---|
| `status: verify`, or `status: review` | awaiting verification: code complete, a manual step not run or failed |
| a `blocked: <reason>` field | blocked, **in the state its `status:` names** |
| `status: blocked` (old form) | blocked, **prior state unknown**: counted as blocked only, never guessed into a state, until a migration reads its history |
| a `blocked:` field on a `done` or `cancelled` task | a contradiction; `audit` reports it |

A task is **blocked** when either the field or the old status says so. A blocked task drops out of the
snapshot's "Next up", but stays on offer, marked with its reason, in `pick` and [[fix-next]]; neither will
start it, and `close` will not finish it, until it is unblocked. **Every writer now writes the new form**; nothing writes `review` or
`status: blocked` any more, and readers keep accepting both for files nobody has migrated.

**Writing a `blocked:` value — one rule for every writer** (`block`, `close`'s deferred merge, `import`,
`init`'s migration). Write the reason as one line, never empty — no reason is `reason unknown`. After any
shaping a writer does (`init`'s ladder), quote the final value: wrap it in single quotes, doubling any `'`
inside, when it
- contains `: ` or ` #`, or ends with `:`;
- opens with one of `` - ? : , [ ] { } # & * ! | > ' " % @ ` ``;
- would read as something other than text: `true`, `false`, `null`, `~`, `yes`, `no`, `on`, `off`, a
  number (`42`, `1.`, `.5`, `+1`, `1e3`, `0x1F`), or a bare date.

**When in doubt, quote** — a quoted plain string reads back unchanged, so quoting is never the mistake.
Measured on the parser pi uses: unquoted, `blocked: merge deferred: waiting on review` is a parse error
("nested mappings are not allowed"), and so is a value opening with `@` or `[`; `blocked: waiting #3`
silently reads as `waiting`, and `&staging down` as `staging down`; an empty value or `~` reads as *null*, a
field whose presence means *blocked* now saying nothing; `true` or `42` stop being text. A YAML 1.1 parser
also reads `no` and `off` as *false*. Example:
`blocked: 'merge deferred: waiting on the vendor''s sign-off; code complete on task/TASK-NNN'`.

**Reading it back: use the parsed value, never the raw line.** A reader that copies the line takes the
quotes with it, and a value round-tripped that way through `export` and `import` gains a layer of quotes
each time.

**Integration model — the task is the unit of work, the PR, *and* the merge gate.** For
git/PR projects the default is **PR-per-task**: `pick` cuts `task/TASK-NNN` from the default
branch, and `close` is the **merge gate** — it runs the convention + correctness checks
([[verify-conventions]] + [[code-review]] on the working tree, [[security-review]] when the diff
touches a security surface, [[review]] on the PR diff), settles the merge decision, writes the
status that decision makes true, and merges. So **`done` means *merged*** — a single precise
state, not "reviewed somewhere."
- The status is written *before* the commit, not after: the tracking file has to ride in the
  same commit as the work, or merged history says `in-progress` forever. That's only sound
  because the merge is decided first — `close` asks "merge now?" ahead of the frontmatter write
  (its step 5c), so the committed status is already true.
- **Declining the merge means the task isn't `done`** — it stays `in-progress` with a `blocked:` field, with the reason and
  any `depends-on` recorded, and re-closes after `/tasks unblock` once the blocker clears. A
  finished-but-unmerged task is real work in a real holding state, not a `done` with an asterisk;
  keeping it out of `done` is what stops the invariant above from decaying into a slogan.

**Declare the integration model, don't infer it.** `.config.yml`'s `integration:` field is
`pr-per-task` (default) or `single-branch`. Reading it beats reading `git log`, which cannot tell a
commit-to-main repo from a squash-merge one. On `single-branch`, `pick` offers no branch and `close`
skips step 8 — `done` still means *on the default branch*, only the mechanism changes.

**The default branch is derived, never read off the checkout.** Every verb that says "the default branch"
(`<default>`, `<default-branch>`) means this. Recompute it every run, in this order, and stop at the first answer:

| Evidence | Default branch |
|---|---|
| a remote `<r>` whose `git symbolic-ref --short refs/remotes/<r>/HEAD` resolves (with several remotes, all that resolve must agree) | that ref minus `<r>/` |
| a remote with no local `<r>/HEAD`, where `git ls-remote --symref <r> HEAD` answers | the branch it names (read-only: never `git remote set-head`, which writes) |
| no remote answers, and exactly one local branch outside `task/*` and `record/*` | that branch |
| an unborn repo (`git rev-parse HEAD` fails) | `git symbolic-ref --short HEAD`; `pick` step 7's unborn rule follows |
| anything else: several candidate branches, or remotes that disagree | ask |

The checked-out branch is not evidence, since during a task it is `task/TASK-NNN`, and `task/*` and `record/*`
are excluded because this skill made them. Several candidates are only *consistent with* several answers, so
the answer is asked for, never guessed. Put this question:

> **Which branch is this repo's default branch, the one task branches are cut from and merged back into? Candidates: `<list>`.**

**No answer, or nobody to ask:** record no default branch, and treat the run as *the main copy is not on the
default branch*: `pick` step 7 cuts nothing, step 6b falls back where it would have used one, and the rest of
the pick goes on in the current checkout (its status flip included, left uncommitted). Print
`default branch: not determined — <why>; no branch was cut and nothing was committed`, where `<why>` is
`<n> candidate branches and no remote HEAD` or `remotes disagree: <remote>/<branch>, …`, whichever the table met.
**`close` reaching a step that needs `<default>`** (step 4's unmerged-close check and its already-`done` upstream case, and 4b, which derives it
for every later step of a task close, step 8 included; a container close's branch check) stops there before anything is written and prints
`default branch: not determined — <why>; nothing was closed`. A task close settles it in its step 4b,
before its step 5a ever reads CI, so that step never meets an undetermined default branch.
An answer applies to this run only and is never written down, since remembering it would record a decision
nobody declared.

**Where the work happens is declared too.** `workspace:` (`in-place` | `worktree`) says whether a task
runs in the one working copy or in its own git worktree; `worktree-root:` says where those worktrees
live, outside the repo, a relative path resolving against the repo root. Absent `workspace:` means
`in-place`; absent `worktree-root:` means undeclared, and nothing may guess it. Never infer either
from `git worktree list` — a worktree that exists may be anyone's checkout. Under `single-branch`
there is no task branch to put in a worktree, so `worktree` has no effect there — `pick` says so on
every run. When the project has an **upstream** (the default branch tracks a remote, `<default>@{upstream}`,
**and** `integration: pr-per-task`, the definition [verbs/close.md](verbs/close.md) step 10 owns; every "with an upstream" in this
skill means that, and under `single-branch` it never holds), nothing is
committed on the local default branch, a task is marked taken by its **pushed task branch**, and `close`
merges through the remote ([verbs/pick.md](verbs/pick.md) step 6b). **No verb regenerates `tasks/README.md` on a task branch (in place) or inside a task's
worktree**; `close` regenerates it on the default branch, and with an upstream writes nothing there
([verbs/triage.md](verbs/triage.md); [verbs/close.md](verbs/close.md) step 10). Detail:
[verbs/pick.md](verbs/pick.md) step 6b owns creating, entering and proving a worktree;
[verbs/close.md](verbs/close.md) steps 4b and 8 own merging from one and removing it.

Code is reviewed **once per task, here, at the right altitude**;
[[feature]]'s `review` gate is then a *completeness* check, not a wholesale code re-review.
(Non-git or local-only projects keep `close`'s flexible commit/reference step — see
[verbs/close.md](verbs/close.md); a tightly-coupled cluster *may* share a feature branch and
defer the single merge to `/feature review`. PR-per-task is the default.)

**Create the task before implementing.** For non-trivial work, write the TASK
(`status: todo`) with its acceptance criteria *first*, then implement, then tick boxes /
advance status as criteria are genuinely met. Don't author a task after the code is done
and drop it straight into `verify` with pre-checked boxes — that turns the acceptance list
into a transcript of what you already did instead of an independent target to verify
against, and skips the `todo → in-progress → verify` lifecycle entirely. Small
conversational fixes can skip the per-change task and track at the parent EPIC level.

**`verify` = code complete, awaiting human/visual sign-off — NOT done.** (Older files call it `review`; it reads the same.) When a task's
code is finished and its automated tests pass but it has a `## Human test plan` with a
real (non-`N/A`) manual/visual step that hasn't been run yet, set `status: verify`, not
`done`. This is the task-level mirror of the [[feature]] skill's `review` phase and its
hard rule: **never mark something `done` with the sign-off still pending, and never write
the hybrid "done (pending)".** A `verify` task is *verification debt* — the snapshot lists
it under "Awaiting verification" and it should be closed (run the test → `done`) before new scope.
- A task whose `## Human test plan` is genuinely `N/A — fully covered by automated tests` skips
  `verify` and goes straight to `done` when the code + tests land (nothing for a human to verify).
  **An absent section is not an `N/A` one** — resolve it (write the steps, or write `N/A` with the
  reason a human adds nothing) *before* choosing the status. Defaulting a missing plan to `verify`
  parks the task on a step that may not exist, and it is indistinguishable from an unrun one
  afterwards, so it becomes debt nobody can clear. `close` step 5 enforces this.
- `verify` → `done` only after the human step is checked off **as passed** (the `close` verb enforces this).

**A Human test plan step has three states, and the box alone records two.** A step that ran and
failed is the ordinary result of testing, and it is the result that produces work. So it needs its own
record: ticking it would let `close` treat a failing test as permission to close, and leaving it bare
makes it look as if nobody ran it. Every reader of a plan (`close` step 5, [[feature]] `review` Gate B)
reads a step like this:

| The step reads | State |
|---|---|
| `- [x]` | **passed**: its latest run matched the expected result |
| `- [ ]` and its **last** nested line starts `**Failed YYYY-MM-DD:**` | **failed**: it ran and did not match |
| `- [ ]` with no such line | **not run** |

```markdown
- [ ] Export a report with an empty date range. Expected: a file with headers and no rows.
  - **Failed 2026-03-14:** the export threw on the empty range → TASK-041
```

- **Tick a box only for a pass.** A failed step stays `[ ]` and gets the `Failed` line. The line says
  what was observed and where the findings went, as task ids. A failure whose findings have no task is
  work nobody owns: file it with `/tasks spawn` before writing the line.
- **A re-run adds a line and never deletes one.** A re-run that passes ticks the box and appends
  `**Passed YYYY-MM-DD:**`. A re-run that fails appends a new `Failed` line. The last line is the
  current state, and the earlier ones are the history.
- **A failed step keeps the box unticked on purpose.** A reader that predates this table sees an
  unchecked box and refuses `done`. So an older reader misreports a failure as not run, but it never
  closes the task on one. A new marker inside the box would not fail safe that way.
- **A change landing on a closed feature reopens the implementing task.** This is the
  *down-the-tree* counterpart to the roll-up rule below: when a post-sign-off change
  with a human-verifiable surface lands on a `done` feature (the [[feature]] skill's
  surface-dependent-revert rule), the TASK(s) that implement the changed surface go
  `done → verify` and their `## Human test plan` is re-run before re-closing. **Reopening resets
  the plan:** every step the change affects is set back to
  **not run**: untick it and append `**Reopened YYYY-MM-DD:** D<n> changed — re-run before
  re-closing`. Its earlier `Passed` lines stay as history. A step the change cannot affect keeps its
  tick; a step you cannot tell about is reset. Left ticked, `close` reads the old pass as current and
  reaches `done` on a test of behaviour that no longer exists. A change **decided but not built yet**
  reopens nothing: the task's work shipped, and the change arrives as a new task through `/feature
  decompose`, whose own plan re-checks the surface. A
  tests-only change (nothing for a human to check) stays `done`. A plain re-close resets every step the same way
  ([verbs/close.md](verbs/close.md) step 5), because it says nothing about which behaviour moved. Don't reopen a task
  without also recording the matching `changed` decision in its feature's ledger —
  the two move together.

**Plan before you implement.** A TASK's `## Implementation plan` is drafted before work starts —
`new` auto-runs [plan](verbs/plan.md) for tasks, and `pick` offers it for any task that reached
work without one (default **yes**; decline only for genuine one-liners). Picking an unplanned
non-trivial task and improvising is how scope quietly grows past the acceptance criteria.

**Scope discovered mid-work gets its own task — never an extra criterion on the one in hand.**
When something surfaces that isn't covered by the current task's acceptance criteria (a refactor
the change exposed, a bug found in passing, a follow-up the plan deferred), **offer
[`/tasks spawn`](verbs/spawn.md) unprompted** rather than widening the task, silently doing the
work, or dropping it. Spawn places the new task under the origin's parent, inherits its
`feature:`, rewrites the displaced plan step to point at the new ID, and reconciles the feature's
decision ledger (a new `proposed` row when no decision covers the discovery, so it returns through
`/feature decide`). Widening an in-flight task destroys its acceptance list as an independent
target — the same failure the "create the task before implementing" rule guards against, arriving
from the other direction.

**Field feedback re-enters as tracked work — the pipeline is a loop, not a line.** A signal
from the field (a user report, an incident, a monitoring alert) gets the same right to
re-enter as a test-found bug does. Triage it into the right lane: a **regression** in shipped
behavior → a `task` (`_loose` or under its epic); a **missing capability** the field exposed →
a [[feature]] (it has open questions again); evidence that a `deferred`/`removed` **decision**
was wrong → reopen it via `/feature decide`. Two standing rules:
- **A fix for shipped behavior isn't `done` until it carries a regression test** — the same
  "quarantine becomes a permanent spec" discipline [[populate-tests]] applies to test-found
  bugs, applied to field-found ones, so the defect can't recur.
- Route a field-found bug through the normal `todo → in-progress → verify/done` lifecycle; don't
  hot-patch and backfill the task — the acceptance list must stay an independent target.

**Findings become tasks, or they evaporate.** [[code-review]], [[security-review]] and
[[verify-conventions]] report to stdout or a PR comment and write no files — so a finding that isn't
turned into tracked work is gone when the conversation ends. Two entry points, by size: a single
adjacent finding surfaced while working → [`spawn`](verbs/spawn.md); a whole review **pass** →
[`intake`](verbs/intake.md), which files it as EPIC → STORY → TASK for [[fix-next]] to drain. Two
non-obvious rules travel with this:
- ***A task outside a pool is filed but unranked — being a task is necessary, not sufficient.*** The rule
  below stops one level short, and this is the level that bites. [[fix-next]]'s pool is **explicit**: a
  `todo` task is in it only if it carries a non-empty `findings:` list **or** sits under an EPIC stamped
  `kind: review-intake`. A task with neither — the usual shape of one dropped in `tasks/_loose/` — is
  ranked by `pick` and the `Next up` snapshot on `priority:` alone, and review findings are filed P2/P3
  almost by definition, so it sinks and stays sunk.
  - **Measured, on this repo:** 17 correctly-written defect tasks accumulated in `_loose/` over three days
    and `/fix-next` could see **2** of them. Nothing was wrong with the tasks; the container put them
    outside the verb built to drain them.
  - **So the routing has two arms, and the second is not a loophole.** A **review finding** goes into a
    `kind: review-intake` epic, or carries its `findings:` id, or both — and **a finding from the field
    rather than from a pass** reaches that same arm through [`new`](verbs/new.md)'s `--from-field`, which
    mints the `FIELD-NNN` no pass was there to issue. Without it the first arm was unreachable for every
    field-found bug, however correctly written. **Work that is not a finding** —
    tree hygiene, scaffolding, a meta-task about the tree itself — legitimately stays loose, *and should*:
    filing it into an intake epic makes that pool misreport what it contains, and the pool's count is what
    tells you how much of a review is left.
  - **Where this bites hardest is a fallback, not a decision.** [`spawn`](verbs/spawn.md) parents a
    discovery to the origin's STORY, else its EPIC, else `_loose` — and a finding spawned from a task that
    is itself loose lands loose by inheritance, with nobody choosing that. When the fallback is reached and
    the discovery **is** a finding, stop and place it in a pool instead.
- ***A checklist line is filed, not scheduled.*** Only `status: todo` **tasks** are ranked by `pick`,
  by the `Next up` snapshot, or by `fix-next`. A finding parked as a bullet under a STORY is invisible
  to all three and will never be worked. If it's worth doing, it's a task.
  - **This is about the CONTAINER, not the container's name — and `## Out of scope` is the one that
    catches people.** That section has two legitimate jobs and only one of them is prose. Recording a
    **boundary** ("this task does not cover X; Y owns it") is exactly what it is for. Recording **work**
    ("Z is also broken, but not here") is the checklist-line failure wearing a different heading: the
    sentence describes something someone should later do, nothing ranks it, and it is discoverable only
    by whoever re-reads a closed task. Same for a `## Notes` aside, a `> ⚠` callout, and a code comment
    that says "should be fixed properly one day".
  - **The test is the sentence's kind, not its size.** "Small", "latent", "nobody hits this yet" and
    "found in passing" are all reasons it feels unworthy of an id — and none of them is a reason it will
    get picked up. Genuinely torn → spawn: a spare task is cheap noise you can `cancel`, an untracked
    paragraph is work that silently disappears. `close` step 5d enforces this mechanically, because
    intentions do not survive a long session — measured instance: one thread produced six such
    paragraphs across five closed tasks while the same session was quoting this very rule.
- **Five optional frontmatter fields are owned by this pair and are not stray keys** — `triage` and
  `audit` must not flag them: `findings:` (task — the ids it remediates; [verbs/intake.md](verbs/intake.md) owns the prefix list, so a new source is one row there),
  `kind: review-intake` + `source:` (epic — the stamp `fix-next` reads to find the pool, so no epic
  id is ever hard-coded, plus where the findings came from), `theme:` (story — its slug on
  `intake`'s subject ladder, which `fix-next` reads as tie-break key 6 instead of inferring the theme
  from a title), `picked-by:` (task — which autonomous
  run owns an in-progress task: `fix-next`, or `tasks-pick` for a detached run started by `pick` step 9b; each resumes only its own), and a
  `## Progress log` body section (task — one line per completed step, written *as it happens*, so an
  interrupted run resumes from disk rather than from conversation memory; on a disagreement with git,
  git wins).

**No archiving.** Status-only. Epics and stories are often open-ended areas of concern that gain new work over time; only TASKs are atomic completable units — [slicing.md](slicing.md) owns how work is cut into them. The dashboard hides done items by default and shows them in a collapsed "Completed" section.

**Roll status up to parents — don't leave them stale.** A child changing status is not done until its parents reflect reality:
- `close` (and any status change): after updating a TASK, re-evaluate its parent STORY, then that STORY's EPIC. **Closing a container is never automatic**: a STORY whose every TASK is closed is reported, `close` suggests `/tasks close <STORY-ID>` ([verbs/close.md](verbs/close.md) step 11) and triage counts it as out of step, but its `status:` changes only through its own close, because areas of concern keep gaining work. When that close runs, a container whose children are all `cancelled` is `cancelled`, and a mix of `done` and `cancelled` is `done` (`close --story`/`--epic` and `cancel` both apply this). What *is* updated at once is what a parent's body says about its children: an EPIC's story list and any requirement→feature table it carries must match them. Update the parent files, not just the leaf + the dashboard. (Real failure this guards: leaves and the dashboard were kept current but `EPIC.md` sat at `in-progress` with a stale prose story list and an obsolete roadmap line.)
- **Starting a task rolls up too.** A task leaving `todo` for `in-progress` (`pick`, and [[fix-next]]'s pick) moves
  its parent STORY to `in-progress` when the story reads `planned`, then the EPIC above it the same way, or the EPIC
  the task is parented to directly. Without it a story reads `planned` while most of its tasks are done. Edit the
  parent files in the same checkout as the task's own flip, so they ride in the same commit, and report
  `<STORY-NNN | EPIC-NNN> started: TASK-NNN is in progress` for each one moved. A parent already `in-progress` is left alone.
- **The rule runs the other way too.** A child that stops being `done` or `cancelled` (parked `done → verify`,
  parked at `verify` by a `close` that reopened it, an open task moved in by `move`, or a new open child **created** under it by the `new` flow, directly
  or through any verb that runs it) reopens its parent to `in-progress` when that parent
  reads `done` or `cancelled`: a STORY, or an EPIC the child is parented to directly. Then re-evaluate the EPIC
  above a STORY parent the same way, **whether or not that story was reopened**: a `planned` or `in-progress`
  story can sit under a `done` epic (left by `close --epic --force`), and the open child makes that epic's
  `done` false too. One left `done` over a `verify` child is a claim its own close gate
  would refuse ([verbs/close.md](verbs/close.md) § *Closing a STORY / EPIC*, its children-done check). Reopen rather than leave it
  for a person: the container's state is derived from its children, and the move that changed them has already
  happened. **A container closed with `--force` is no exception.** Forcing set aside the children open at that
  close; a child that leaves `done` later is new information. Never reopen silently: add a dated line under the
  container's heading, `> Reopened YYYY-MM-DD — <child id> is now <its status> (<the verb that moved it>)`, and
  report `STORY-NNN reopened: <child id> is now <its status>`. Whoever closed it closes it again through
  `close --story` / `--epic` once its children allow.
  - **With an upstream, a parent that reads open may already be closed on an unlanded record branch.** A
    container close commits `done` on `record/<ID>` and leaves the main copy reading `in-progress` until a
    person lands it ([verbs/close.md](verbs/close.md) § *Closing a STORY / EPIC* step 5). So a child that
    leaves `done` in that window reopens nothing here, and landing the record later writes `done` over the
    open child. Whenever a child stops being `done` or `cancelled`, and the project has an upstream (never under
    `single-branch`, where a container close commits its record on the default branch and there is no branch to find),
    check the containers this rule would reopen (the parent, and the EPIC above a STORY parent) for that
    branch on the remote the upstream belongs to:
    `git ls-remote --heads <remote> record/<ID>`. Recompute it every run, never remember it: the branch lands
    or is deleted without this skill seeing it. For each one found, report
    `record/<ID> is unlanded and closes <ID>, which now has an open child <child id> — do not land it as is`,
    and write nothing for it. The branch is a person's to land, discard or re-record, and this run did not
    create it. A check that cannot reach the remote reports `record/<ID> not checked: <reason>` rather than
    passing silently.
  - **The check runs once per run, not once per child.** A run that moves or creates several children (a
    multi-id `move`, a `decide` reverting two tasks under one story, any batch of `new`) checks each container
    at most once and prints each distinct `record/<ID>` line once, naming every open child it found:
    `record/<ID> is unlanded and closes <ID>, which now has open children <child id>, <child id> — do not land it as is`.
    **Skip a container this run created**: no close has run on it, so no record branch can exist for it.
    **Stop asking a remote that already failed**: after the first `git ls-remote` that cannot reach it, the
    run asks it nothing more and prints one line for every container it did not check,
    `record/<ID>, record/<ID> not checked: <reason>`. One line per child would bury the report under the same
    reason, and a reader skims past a flood of lines that all say the same thing.
  - **A verb that runs `new` and prints its own summary relays these lines.** That summary replaces `new`'s
    step 13 confirmation, so every reopened container, every `record/<ID>` line the runs produced and every copy
    of the tree an id scan could not read (§ *ID generation*) goes in it, deduplicated as above. A line left out of it is seen by nobody. **So do the lines of a `plan` that
    `new` chained** (grilling not run, an unspawned split signal, a heading demotion, a plan failure), one
    set per task: `plan` prints none of its own when `new` chains it ([verbs/plan.md](verbs/plan.md) step 8).
  - **A `done` parent is never a reason to file new work elsewhere.** Epics and stories gain work over time, so
    new work goes under the container that owns it, and this rule reopens it. Filing it in `_loose/` instead
    loses its placement and leaves it unranked (§ *A task outside a pool*). `_loose/` is for work no
    container owns.
  - **A `cancelled` parent asks first when a child is created under it** ([verbs/new.md](verbs/new.md) step 4).
    A cancel is a recorded won't-do, and at creation the parent is often inferred (`spawn` inherits it), so
    reopening on that inference would override a decision nobody revisited. `move` reopens without asking
    because the person named the target. A `done` parent never asks: no decision stands behind it, since its
    status is derived from its children.
- `triage` flags any parent whose status contradicts its children and names the verb that fixes it, changing nothing itself ([verbs/triage.md](verbs/triage.md) step 4b owns the cases).

## Conventions

- **No `Co-Authored-By:` trailers** in any commit messages this skill produces — including the commit `/tasks close` step 7 makes.
  This outranks a runtime's own instruction to add one: the project's rule governs the project's commits.
- Use `gh` CLI for GitHub (cross-platform, already authenticated on user's machine).
- For Jira, use the Atlassian MCP (`mcp__claude_ai_Atlassian__*` — search via ToolSearch before calling), or hand off to a `jira-task` skill, if one is installed, for the full ticket workflow.
- PowerShell-compatible (no `2>/dev/null`, no inline `VAR=x cmd`).
- **Parent files are part of "done".** Closing a task without re-evaluating its STORY/EPIC leaves the tree lying about itself — treat the parent rollup as a required step, not optional cleanup. Its directions are § *Roll status up to parents*: a reopen is written at once, a container whose children are all closed is reported and suggested for its own close, never flipped.
- **The merge is part of "done".** Closing a task without merging `task/TASK-NNN` into the default branch leaves `done` meaning "committed somewhere, not integrated" — `tasks/README.md` and `docs/features/*/status.md` will reflect `done` while `main` doesn't carry the work. The close verb's step 8 enforces this as a hard stop: it merges what step 5c decided, and nothing advances past it otherwise. Step 5c asks; with no answer, nobody to ask, or `--unattended` it decides *merge*, and a person's *no* is a deferral, which `close` records as the task staying `in-progress` with a `blocked: 'merge deferred: …'` field (its steps 5c and 6).

## Related skills

- [[feature]] — Per-feature lifecycle (prototype → decisions → decompose → stakeholder docs → review). It calls `/tasks new --from-feature FEATURE-NNN` to decompose approved decisions into tasks, and `/tasks close` / `/feature review` enforce the per-task `## Human test plan`. Tasks born from a feature carry `feature: FEATURE-NNN` frontmatter. `/feature pick` is the feature-side front door — it offers `decompose` when approved decisions have no tasks, then hands off to `/tasks pick --feature FEATURE-NNN`; `/tasks spawn` pushes back the other way, reconciling mid-work discoveries into that feature's decision ledger.
- [[roadmap]] — Unified cross-tree view + drift audit. The bare-`/tasks` snapshot delegates to its Cross-tree pass for the compact `features/ …` slice; `/roadmap` renders the full epic→feature→task tree. The divergence rules live there, not duplicated here.
- [[new-project]] — Generic project scaffolder; creates the `tasks/` folder (this skill) and `docs/features/` (the [[feature]] skill) at project birth, and seeds CLAUDE.md with the lifecycle convention.
- `jira-task` — Jira ticket end-to-end workflow (optional, environment-specific — not part of this skill set). `/tasks pick` on a task with `jira-key:` set hands off here when installed.
- [[verify-conventions]] — adherence lint against `CLAUDE.md § Conventions`; `/tasks close` runs it (with [[code-review]]) before flipping a non-trivial task to `done`.
- [[code-review]] — correctness review; the complement to `verify-conventions` at the close gate. Runtime-provided (a Claude Code built-in); `close` carries an inline fallback for runtimes without it.
- [[security-review]] — the security third of the close gate, run **conditionally**: `close` step 5b invokes it when the task's diff touches auth, data access, user input, crypto, secrets, a new dependency, or an exposed endpoint. Same runtime-provided + inline-fallback rule. `/feature review`'s security pass is optional and feature-wide — it does not backstop this one.
- [[review-comments]] — the comment axis of the close gate: does a comment this diff added or touched carry content that already lives somewhere else? `close` step 5b invokes it **whenever the diff carries a comment**, with no flag, so the diff is its scope. Repo-shipped, not runtime-provided. Its only-copy findings are reported `held` and do **not** hold the merge — where that content belongs is a filing decision, not a gate question.
- [[review]] — reviews the **PR diff** at the `/tasks close` merge gate (the PR-per-task default). Runtime-provided, same fallback rule.
- [[fix-next]] — drains the defect backlog `intake` files. It reads the `kind: review-intake` stamp and `findings:` lists to build its pool, ranks by blast radius rather than `priority:`, and delegates the merge gate straight back to `close`. Where `pick` is interactive and picks *any* task, `fix-next` runs unattended and only ever picks defects.
- [[populate-tests]] — turns each task/surface into standing coverage; a field-found bug routes back as a task that ships with a regression spec (the loop). Owns *Prove the guard can fail*, which `close` step 5 requires before an automated check can retire a `[manual]` step.
- [[specs]] — harvested capability specs (`docs/specs/`). `close` on a STORY offers a scoped `/specs regen --story` so the spec diff confirms the story's behavioral change was intended; the snapshot's `specs: N stale` line comes from [[roadmap]]'s slice of its `verify`.
- [[handoff]] — Same agent-pickable-context principle applied at a different scope.

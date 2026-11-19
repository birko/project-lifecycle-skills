---
id: STORY-009
parent: EPIC-001
# status — one of: planned, in-progress, done, cancelled
status: done
created: 2026-08-18
---

# Multi-repo adoption — one layer over many repositories

## User story

As a developer working in an aggregator tree of many repositories, I want the lifecycle layer to
work across it, so that adopting does not mean either one separate layer per repository or one layer that
lies about which repo it describes.

## Behaviour

- **The premise, as measured 2026-11-19 (TASK-419; it replaces the 2026-08-18 one).** The story was opened on
  *`C:\Source\Birko\Framework` is not git-tracked and holds 177 nested git repositories*. Neither half holds any more:
  - **Framework is one monorepo.** `git rev-parse --show-toplevel` → `C:/Source/Birko/Framework`, remote
    `Birko-Framework/Birko.Framework`, 4944 commits, clean. 0 nested `.git`, no `.gitmodules`, 0 gitlinks; its 199
    top-level folders are plain tracked folders.
  - **Its layer lives in a subfolder.** `Birko.Framework/` holds `tasks/.config.yml`, `CLAUDE.md`, `docs/BRIEF.md`,
    `docs/features/`, `docs/specs/` and `docs/adr/`; the root holds none of them.
  - **The polyrepo case moved up one level.** `C:\Source\Birko` is **not** a repo. Its seven folders are two repos
    (`Framework`, `Web`) and five plain folders holding 22 more (`Consumers` 17, `Org` 2, `Games`, `Symbio.Clients` and
    `Symbio.Consumers` 1 each): **24 repos in all**, each with its own root.
- **The monorepo shape is now supported**, by TASK-420: adopting a folder inside an ancestor repo offers *(d) the ancestor is
  the intended root*, writes the layer into the folder, commits from the ancestor, and records the answer in the folder's
  `docs/BRIEF.md` § Origin.
- **The model options, re-read against that premise** (the choice itself is still the story's grill, not this list's):
  - **Aggregate** — one layer spanning the members. For Framework this is now simply what exists: one repo, one layer,
    versioned, because *"the root becomes a repo"* happened. For the `C:\Source\Birko` family it is as before: the
    family root is untracked, so an aggregate layer there would be unversioned unless that root became a repo.
  - **Per-member** — each repo carries its own layer. This is how the family is set up today (each consumer repo was
    adopted on its own). Its stated cost, that cross-repo work has no home and `roadmap` cannot see the whole picture,
    is now **partly answered**: `/tasks --across` and `/roadmap --across` give a read-only combined view over siblings
    declared by `siblings.root` (and TASK-424 stops triage reporting another tree's ids as missing). Cross-repo **work**
    still has no single home, and a consumer's epic noting where its work moved (WorkoutTracker's EPIC-002) is the
    workaround in use.
  - **Hybrid** — a thin index at the family root pointing at per-member layers. The `--across` views are close to that
    index, computed rather than stored.
- **So the model question is changed, not settled.** For Framework it is answered (aggregate, in a monorepo). For the
  family it narrows to one question: *does cross-repo work need a tracked home beyond `--across`'s read-only view, and
  if so, where?*
- `new-project` and `adopt-project` already surface an ancestor root and ask rather than assume; extend that rather than
  inventing a second detector: **only the user knows whether an aggregator root is meant to be a repo.**
- **`specs` already resolves external sources against their own repo** (a fix landed 2026-08-16), so the spec layer has a
  partial multi-repo story already. Read that before designing.
- Whatever the model, an untracked family root (`C:\Source\Birko` today) must never be silently `git init`-ed. That is an
  outward-facing act on a tree holding 24 repos.

## Decisions (grilled 2026-11-19, with the user)

Every line below was agreed by the user in the grill; none is a recommendation nobody answered. Evidence looked up
first: 12 task trees in the `C:\Source\Birko` family, none declaring `siblings.root`; about 420 task files in 9 repos
citing another repo's ids in prose (*"Symbio TASK-602"*); 17 `blocked:` reasons naming another repo's task; no cross-repo
id in any frontmatter field; repos sitting one or two levels below the family root.

- **A home for cross-repo work** → none added. Work lives in the repo whose code changes; other repos point at it. The family already works this way, and a central tree would duplicate the per-repo layers.
- **Family membership** → one declared family root; members are the git repos found below it, stopping at each `.git`, recomputed every run. The root cannot be derived; membership can.
- **Machine-readable pointers** → `depends-on:` and `blocks:` accept `<repo>/TASK-NNN`, resolved read-only through the family root; an unfound repo is reported, never an error. Prose `blocked:` reasons stay prose.
- **`siblings.root`** → redefined to walk down: every git repo below the folder is a member, however deep. One-level families read the same, no repo uses the field yet, and a second field would be two declarations of one fact.
- **Who writes the root** → `/adopt-project` asks once when its survey sees sibling git repos under a common parent; with no answer it writes nothing.
- **The qualifier** → the name of the folder that holds that repo's `tasks/` (`Birko.Framework/TASK-672`), what `--across` already prints.
- **Existing prose references** → left alone, no sweep; new field entries use the qualified form (only writers switch).
- **An unmet cross-repo `depends-on:`** → treated like a local one; an unresolvable reference counts as still waiting and is reported.
- **How this is built** → the three tasks below; the story closes when they ship. No FEATURE: the affected users are the people building it.

Tasks: TASK-428 (the walk-down), TASK-429 (qualified ids in `depends-on:` / `blocks:`), TASK-430 (`/adopt-project` asks for the family root). All three shipped 2026-11-19, each with its drill passed, and the story closed with them.

**Why this is a story and not a bug:** it is a missing capability, and it needs a decision about
where work is tracked in a polyrepo before any code changes. That decision belongs to a grill, not
to a task's implementation plan.

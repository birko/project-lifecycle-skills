# Architecture

> **Living document.** Update it whenever a change alters the structure — a stale architecture doc
> is a defect, not harmless. Last reviewed 2026-10-06.

## What this repository is

A **single source of truth for agent skills**. It ships no runtime and no build step: every skill
is markdown that an agent reads at invocation time. The installers *link* rather than copy, so an
edit here is live in every consuming project immediately — which is the reason correctness matters
more than it would in a library you version and release. They link one junction *per folder*,
though, so a **newly added skill** is live only after the installers are re-run; until then its
folder exists in this repo and resolves nowhere.

That drift is now **detected rather than merely documented**: `skills-lint.sh`'s install-roots check compares both
install roots back against the trees and reports a folder with no junction, a junction whose source
folder has gone (a rename or delete — the installers only ever add, so nothing prunes), or a junction
pointing into a tree that root was never meant to hold. That last one is why the asymmetry is
enforceable rather than merely written down: a `skills-pi/` stub linked into the Claude root has a
source that exists and is missing from nowhere, so both other conditions pass it as healthy while
`/code-review` silently resolves to the fallback instead of the native pass. It is
deliberately **advisory** and never fails the run: the remedy is an installer re-run, which no diff can
perform, and the roots are absent on the CI runner. It detects; it never repairs, and it ignores links
pointing outside this repo, since those roots also hold the user's own skills.

## The three trees

| Tree | Installed into | Contains |
|---|---|---|
| `skills/` | `~/.claude/skills` **and** `~/.pi/agent/skills` | the generic, stack-agnostic skill set — **all new skills land here** |
| `skills-pi/` | `~/.pi/agent/skills` **only** | fallback definitions of review passes Claude Code ships natively — **frozen** |
| `docs/`, `tasks/` | not installed | this repo's own lifecycle artifacts |

`skills-pi/` exists because a runtime without a built-in `code-review` needs *something* for the
merge gate to call. Installing those definitions into `~/.claude/skills` would shadow the native
passes with strictly worse copies, so the two installers deliberately differ. Adding a new skill
there would make it invisible to Claude Code users — hence "frozen".

## Anatomy of a skill

```
skills/<name>/
  SKILL.md        ← the router: frontmatter (name, description w/ trigger phrases) + dispatch
  verbs/*.md      ← one file per verb; standalone-readable, owns its own rules
  templates/*     ← the file shapes the skill writes into a consumer's repo
  *.md            ← reference material loaded on demand (e.g. tdd/mocking.md)
```

The router stays small; anything that matters to exactly one verb lives in that verb's file. A
verb must read correctly on its own, because that is how an agent loads it — never as a section
that assumes the router is already in context.

**A reference file may be shared across skills, by relative path.** `skills/new-project/LAYER.md` is
read by `adopt-project` as `../new-project/LAYER.md` — the first structural case of one skill's file
being consumed by another rather than duplicated into it. That is deliberate: the alternative is two
copies of the same inventory drifting apart, which is exactly the failure the layer-parity rule exists
to prevent. Two consequences worth knowing before adding another: the path is checked by
`skills-lint`'s file-references check, so a rename breaks the build rather than rotting quietly; and the owning
skill's folder becomes load-bearing for a skill that does not live in it, so it cannot be moved
casually.

## The shared inventory

`skills/new-project/LAYER.md` is the single definition of what a lifecycle-ready repo contains: one row
per artifact, naming the skill that **owns its shape** and what to do when a repo **already has one**.
`new-project` creates that layer; `adopt-project` reconciles an existing repo against it. Both read the
same file, which is what makes the layer-parity rule real rather than aspirational — a change to the
layer is one edit, not two that drift.

It also carries the rules that decide *whether* an artifact is offered at all (the CI isolation test is
the standing example) and the **ordering** between artifacts, since later steps read what earlier ones
write. Where a generated file's inputs are created after it, `adopt-project` re-runs the owning verb
instead; ordering is the cheaper guarantee, so the inventory prefers it.

## How the skills compose

```
new-project ──seeds──▶ the universal layer (agent guide, docs/, tasks/, CHANGELOG)
adopt-project ─reconciles──▶ the same layer, for a repo that already has code
     │
     └── both read LAYER.md, the single inventory (see below)

feature ──rides on──▶ tasks ──tracked by──▶ roadmap (+ divergence audit)
   │                    │
   │                    ├──▶ populate-tests   (the PROVE leg)
   │                    ├──▶ specs regen      (behavioural map, at story close)
   │                    └──▶ the merge gate — verify-conventions · verify-intent · code-review,
   │                         + security-review / review-comments when the diff reaches them
   │
   └──uses──▶ grill-me (interrogation) · prototype (stakeholder artifact)

improve-architecture ──files via tasks/intake──▶ refactor candidates that survived its gate, and the rejections it keeps
fix-next ──drains──▶ what tasks/intake filed from a review pass

roll-changelog ──records──▶ CHANGELOG.md, what shipped for people who install these skills
handoff ──compacts──▶ a conversation into a brief another agent can pick up
```

Two structural rules hold this together:

- **One engine per question.** `roadmap` owns the cross-tree collection + divergence rules; `feature` and `tasks` render slices of it rather than reimplementing it. `specs verify` owns the staleness definition that `roadmap` calls.
- **One owner for moving into a worktree.** Under `workspace: worktree`, a task runs in its own git worktree
  outside the repository, under the declared `worktree-root:`. `tasks` `pick` step 6b is the single owner
  of creating, entering and proving a worktree, and of resuming into one. `close`, `fix-next` and drill
  cleanup (`populate-tests`) go through it rather than restating it. `close` owns merging from a worktree
  and removing it, with no upstream or with one, where the default branch tracks a remote and nothing is
  committed on it.
- **Layer parity.** `new-project` and `adopt-project` must be extended together — one creates the universal layer, the other reconciles it into an existing repo. Extending only the scaffolder strands every project already using the skills.

## This repo's own lifecycle artifacts

`docs/BRIEF.md` (verbatim ground truth) · `docs/features/` (stakeholder-facing features, from FEATURE-001 on) · `docs/specs/` (seeded empty; filled at EPIC-001 / STORY-008) · `docs/glossary.md`
and `docs/adr/` (both arrived with [[domain]] at STORY-003; the layer's two **lazy** rows, written on first
real content rather than scaffolded) · `tasks/` (EPIC-001 and its stories) · `CHANGELOG.md`.

## Verification

There is nothing to compile, so correctness is checked two ways:

1. **`skills-lint`** (CI, and runnable locally) — frontmatter present and matching the folder, every `[[link]]` resolves to a real skill, every file a `SKILL.md` references exists, and the generated specs in `docs/specs/` keep their shape. AGENTS.md § Testing lists every check. It catches the repo's most likely silent defect: a reference to something that was renamed or never written.
2. **Drills** — install a changed skill and run it end-to-end against a real repository. The lint proves the wiring; only a drill proves the prose works. Non-trivial skill changes carry the drill as their task's `## Human test plan`.

## Watching upstream

`.github/workflows/openspec-watch.yml` runs weekly and opens one issue, labelled `upstream: openspec`, per new
OpenSpec release, so someone reads it for lessons worth taking into `/specs`. It changes nothing in the repo by itself;
the issues are the record, and closing one marks the release as read (FEATURE-004 D7, D10).

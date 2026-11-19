---
name: new-project
description: Scaffold a brand-new project of ANY tech stack with a consistent universal layer — README.md, CLAUDE.md (seeded with the team's feature lifecycle convention), .gitignore, docs/ (incl. docs/features/), and a tracked tasks/ folder. Use when the user says "new project", "novy projekt", "start a project", "scaffold a project", "bootstrap a repo", "create a new app/library/service", or wants a fresh repo set up with docs + task tracking. Tech-agnostic (Python, TS, Go, .NET, anything). **For a repo that ALREADY has code, use [[adopt-project]] instead.** The universal front door for new projects — chains a stack-specific scaffolding skill for the code wiring when one is installed. Sets up the [[tasks]] folder and the [[feature]] skill's docs/features/ so the project is ready for the prototype→decide→decompose→test→review lifecycle from day one.
---

# new-project

The front door for a new project. Produces a **consistent universal layer** regardless of language, then optionally chains language-specific wiring. The goal: every new repo starts already wired for tracked, testable, reviewable, stakeholder-visible work.

**Extension hook:** a team may install a **stack-specific scaffolding skill** (a framework's wiring skill — build props, solution/workspace registration, source layout). When one is installed that matches the chosen stack, this skill gathers the basics, scaffolds the universal layer, and then *calls* the stack skill for the code wiring (step 5). The relationship also works inverted: a stack scaffolding skill can be the user's entry point and invoke this one first for its universal layer. Either way the layering holds — the stack skill knows this one; this one only knows the *hook*, never a specific framework.

## What it creates

```
<project-root>/
  README.md                 ← seeded from intake (templates/README.seed.md)
  CLAUDE.md                 ← agent guide w/ feature lifecycle (default), OR a one-line `@AGENTS.md` bridge
  AGENTS.md                 ← only if "AGENTS.md canonical" chosen — holds the content; CLAUDE.md imports it
  CHANGELOG.md              ← Keep-a-Changelog stub (code changelog; decisions live in docs/features/)
  .gitignore                ← stack-appropriate (always ignores .env)
  .gitattributes            ← line-ending normalization (text=auto eol=lf)
  .editorconfig             ← shared editor style
  .env.example              ← only if the LAYER.md row's question says so (real .env stays ignored)
  LICENSE                   ← full text with year+author, if chosen
  docs/
    BRIEF.md                ← the user's ask, VERBATIM (append-only ground truth — written first)
    features/               ← home for the [[feature]] skill (prototype, decisions, status)
    specs/                  ← home for the [[specs]] skill (.map.yml seed; specs harvested later)
    architecture.md         ← short but real overview; a living doc, not a stub
    # nothing LAYER.md marks (lazy) is created here — today glossary.md + adr/, written by [[domain]] on first use
  tasks/                    ← initialized via the [[tasks]] skill (.config.yml, README.md)
  .github/workflows/ci.yml  ← install→build→test gate — offered in step 5, never written unasked
  Dockerfile (+ .dockerignore) ← only if the LAYER.md row's question says so
  # both conditional rows above ask about this repo, not its kind — read the condition off LAYER.md
  .git/ (+ origin remote)   ← git init; remote offered for hybrid task mode
  src/ (+ tests/)           ← stack-idiomatic source root + tests, if a stack was chosen
  <manifest + skeleton>     ← package.json / pyproject.toml / go.mod / Cargo.toml …
  <named project folders>   ← instead of src/, when a stack scaffolder owns the layout (e.g. .NET named projects)
```

## Flow

### 1. Intake (plain `AskUserQuestion` — these are facts, not debates)

Gather in one or two question batches:

1. **Project name** + **location** — **"What is the project called, and where should it live (absolute path)?"**
   **No answer, or nobody to ask:** with no location, stop and write nothing, reported `stopped — no location given`;
   with a location but no name, use the directory name, reported `name: <dir> — derived from the directory`.
   If the dir exists and is non-empty, confirm before writing:
   **"`<path>` already holds <n> files (<first few>). Scaffold into it, leaving every existing file as it is?"** ·
   **Yes** · **No** — pick another location. **No answer, or nobody to ask:** write nothing and stop, reported
   `stopped — <path> not empty; unconfirmed`. On a Yes, merge, don't clobber — [LAYER.md](LAYER.md)'s *already present?* column says what merging means for each artifact, so it is documented behaviour rather than a judgement call. **Every file already there is left untouched**, as the confirmation promised, and step 6's checklist names each: a README or agent guide as `present — left alone; /adopt-project offers what it lacks`; a `.gitignore` missing entries [LAYER.md](LAYER.md)'s row checks for as `present — missing <entries>; /adopt-project offers them` (the `!.env.example` line is then not added either, reported); and an existing `CLAUDE.md` when item 9 picks `AGENTS.md` — write `AGENTS.md`, leave `CLAUDE.md`, report `CLAUDE.md present — add the @AGENTS.md import by hand or with /adopt-project`. Any other conflict ([LAYER.md](LAYER.md) § Rule) is reported `conflict — <file> exists; not written`. **If the directory already holds a project** — source files or a build manifest — stop and use [[adopt-project]] instead: it is built for that case, and it will not ask you to re-answer what the code already shows. **Git history alone does not make it one**: a just-cloned repo holding a README and a licence is scaffolded here.
2. **One-line purpose** — *"in one line, what is this for?"* Both `README.seed.md` and `CLAUDE.seed.md`
   need it, and nothing else asks. **Never invent one:** a plausible-sounding purpose in the two files a
   reader trusts most is the fabrication `docs/BRIEF.md` exists to prevent. If the user genuinely has none
   (a scratch repo), write that the purpose was not stated and point at `docs/BRIEF.md` — an honest absence,
   not a guess. **No answer, or nobody to ask:** the same honest absence as a user who has none, reported `purpose: not stated`.
3. **Kind** — **"What kind of project is this?"** · **library** · **service or API** · **web app** · **CLI** ·
   **worker** · **other** (say what). **No answer, or nobody to ask:** `{{KIND}}` is `not determined`, and kind is no
   evidence for the conditional rows; reported `kind: not determined`.
4. **Tech stack** — **"Which tech stack?"** · **.NET** · **TypeScript/Node** · **Python** · **Go** · **Rust** ·
   **other** (name it) · **none yet / docs-only**. This drives `.gitignore` and which skeleton step 5 creates.
   **No answer, or nobody to ask:** scaffold docs-only, reported `stack: not stated — scaffolded as documents; the
   change that picks a stack wires it`.
5. **Stack scaffolder check** — if a stack-specific scaffolding skill is installed that matches the chosen stack (check the available-skills list for a framework wiring skill), ask **"`<skill>` is installed for <stack>. Use it for the code wiring?"** · **Yes** · **No**. If yes → it runs in step 5. **No answer, or nobody to ask:** not chained; step 5's generic row runs, reported `stack scaffolder <skill> offered, unanswered`.
6. **Task tracking mode** — [[tasks]] `new`'s mode-detection question (§ *Mode detection flow*), verbatim, as
   [[adopt-project]] puts it; its hybrid (jira) follow-up goes in the same batch, verbatim, put conditionally, and
   hybrid (github)'s repository is step 4's question. Passed to the [[tasks]] init. **No answer, or nobody to ask:**
   pass `mode=unanswered`; `init` writes `mode: local  # defaulted — nobody was asked` without asking again.
7. **Integration model** — `pr-per-task` (`/tasks pick` cuts `task/TASK-NNN`, `/tasks close` is the merge gate) / `single-branch` (commit straight to the default branch). Also passed to the [[tasks]] init. **Ask it; never let it default.** This is a *declaration* — the field several skills are required to read rather than infer — so a value nobody chose is indistinguishable in the file from a value someone did, and `close` then reads it as settled policy. Measured (DRILL-053-6): with this question absent, a scaffold told to skip `git init` still shipped `integration: pr-per-task`, declaring a PR-per-task policy in a repo with no git at all. If the user has no opinion, say the field will be left **undeclared** and that the documented default applies until they set it — that is honest where a written default is not — and pass `integration=declined`, so init records the declination and no later run re-asks. **No answer, or nobody to ask:** pass `integration=unanswered`, reported `integration: unanswered — field left out`.
7b. **Task workspace** — put [[tasks]] `init`'s **workspace question** verbatim, then its root question
   if the answer is *its own worktree*, each with its skip rule, its root check and its answer-less path
   as `init` states them. Pass the answers to the init as `workspace=` / `worktree-root=`. It is asked
   rather than left to default so that every new project sees the option. Put it in the same batch as item 7,
   prefixed `If you chose pr-per-task:`. Skip its answer only for `single-branch` or an unanswered item 7: then
   pass no `workspace=`, and report `workspace undeclared — tasks work in place (not asked: single-branch)` or
   `(integration unanswered)`. A declined integration leaves the documented `pr-per-task` default in force, so its
   workspace answer is used, as `init` does.
7c. **Family root**, only when the folder the project is created in already holds another git repo, directly or below
   a folder that is not a repo (the `tasks/` row in [LAYER.md](LAYER.md) names this evidence). Put [[adopt-project]]'s
   **Family root** question verbatim, with `<parent>` that folder, and pass the answer to the init as `siblings-root=`
   (`declined` for *no*, `unanswered` with no answer, which writes nothing). Without the evidence it is not asked: a
   project with no sibling repos is standalone, a defined state.
8. **License** — **"What licence is this repo under?"** · **MIT** · **Apache-2.0** · **proprietary** — all rights
   reserved · **none**. **No answer, or nobody to ask:** no `LICENSE`, and `{{LICENSE_LINE}}` is `Licence not chosen
   yet.`, reported `licence: not chosen — no LICENSE`.
9. **Agent config file** — always asked, in [[adopt-project]]'s words:

   > **Which file should hold this repo's agent guide?** · **CLAUDE.md** — read by Claude Code. · **AGENTS.md**, with
   > a one-line `CLAUDE.md` that imports it — for a repo other agent tools also work in.

   **No answer, or nobody to ask:** `CLAUDE.md`, reported as `guide file: CLAUDE.md — the default; nobody chose it`.

### 2. Offer a scope grill (optional — only for substantial projects)

- If the project is non-trivial (a service, a product, anything with real architecture choices), **offer** — don't force — a scope grill: "Want me to grill you on scope/architecture before scaffolding? A wrong project-level assumption is the most expensive to unwind." **No answer, or nobody to ask:** no grill, and step 6's checklist reports `scope grill offered, unanswered`.
- If yes → invoke [[grill-me]] on the project scope. Keep its `## Resolved decisions` lines for later steps: they are the source of `docs/architecture.md` (step 3) and `{{ARCHITECTURE_NOTES}}` (per [LAYER.md](LAYER.md)'s token table). Fold nothing from `## Still open`: a recommendation there was never chosen. Name each open line in step 6's closing checklist as an open scope question.
- For a throwaway lib or a docs-only repo, skip silently. (Per-*feature* grilling is mandatory later in [[feature]] `new`; per-*project* grilling is opt-in here.)

### 3. Scaffold the universal layer

**[LAYER.md](LAYER.md) is the canonical inventory** — which artifacts make up the layer, who owns each shape, and what to do when one already exists. It is shared with [[adopt-project]], so an artifact added there is added for both skills. The bullets below carry the *creation detail* for the non-obvious ones; they do not redefine the list.

- **`docs/BRIEF.md` — store the user's request VERBATIM (do this first, before any paraphrasing).** Capture the original ask word-for-word (typos and all), with a capture date and a "do not rewrite" note. README/CLAUDE/idea.md are all *distillations*; this is the ground truth they reconcile against. Without it, a paraphrase silently becomes the only record and nuance/requirements drift or vanish (a soft or secondary requirement is the classic casualty). The requirement→feature traceability table (in the seed EPIC step 4 creates) should cite `docs/BRIEF.md` as its source. **Always create it — there is no skip.** `LAYER.md` lists the row unconditionally and this now agrees:
  there is always *an* ask, even if it is "scaffold me a throwaway library", and for a bare scaffold the
  verbatim record is the intake answers themselves. The file is cheap; the failure mode of skipping is that
  the one **immutable** record never exists, and nobody retrofits ground truth later — which is exactly what
  § *The adopted-repo brief* has to work around when a repo arrives without one.
  - **Keep it append-only as the project evolves.** The original block stays immutable, but when the user makes a later requirement-changing request (a new feature, a scope change), append it **verbatim** under an "Amendments" section with a date and the feature it became. The brief is the running ground truth of *everything the user asked for*, not just the opening ask — so a mid-project request (a new feature, mode, or integration) is logged here too, not only as a distilled feature.
- **Templates are copied, not rewritten from this description.** Copy the file, then change only lines carrying a `{{…}}` token, the hint comment (`<!-- … -->`) that follows one (for a token inside a code block, the comment after the closing fence), which is deleted as the token is filled, and the edits the bullets below name: a token line may become several lines (the approved libraries under `{{STACK}}`), and the UI / UX subsection may be retitled **Output / UX rules** or deleted whole. Nothing else changes. Measured over five scaffold runs on 2026-09-18: composing instead produced guides missing the task-first gate and five other universal rules — which is why the agent guide is assembled from **two** files below, one of which has no tokens at all and is appended untouched.
- **`README.md`** — copy [templates/README.seed.md](templates/README.seed.md), then fill its intake tokens now. The two that describe the skeleton, `{{GETTING_STARTED_COMMANDS}}` and `{{LAYOUT_TREE}}`, wait for the last bullet of step 5, because the skeleton does not exist yet. `{{AGENT_GUIDE_FILE}}` is `CLAUDE.md` (default) or `AGENTS.md` (canonical-AGENTS choice), so the "full convention" link points at the real guide.
- **Agent config — two files, spliced. The target is `CLAUDE.md`, or `AGENTS.md` when step 1 chose canonical-AGENTS.**
  1. Copy [templates/CLAUDE.seed.md](templates/CLAUDE.seed.md) to that target and fill its `{{…}}` tokens from intake — stack, naming, testing, stakeholders. `{{ARCHITECTURE_NOTES}}`, `{{BUILD_RUN_COMMANDS}}` and `{{TEST_CONVENTION}}` wait for the last bullet of step 5, and `{{TASK_MODE}}` waits for step 4.
  2. **`{{UNIVERSAL_CONVENTIONS}}` is filled by replacing that one line with the entire contents of [templates/CONVENTIONS-universal.md](templates/CONVENTIONS-universal.md), byte for byte.** It is a **splice at the token's position, never an append** — `cat >>` and `Add-Content` put it at end-of-file, which lands the rules after `## Commands` and outside `## Conventions`, where [[verify-conventions]] will never read them. The file carries no tokens: nothing in it is filled in, adapted to the stack, shortened or improved. A project whose copy differs by one word is a defect, because every project in the fleet is linted against these exact rules.
  3. **If that file cannot be read, stop and report the guide incomplete.** Do not compose a substitute from this description — you would produce a guide that looks finished and carries none of the task-first gate, the merge gate or the register-on-introduce rule, with nothing downstream able to tell. Measured 2026-09-18: a runner without read access to the skill's own `templates/` emitted a plausible guide holding **zero** of the six universal rules. The remedy is read access to the skill directory, not a rewrite from memory.
  - **AGENTS.md canonical + bridge** → the target is `AGENTS.md`; then write `CLAUDE.md` containing exactly the one-line import `@AGENTS.md` (Claude Code pulls AGENTS.md in natively; other tools read AGENTS.md directly). **One source of truth — never duplicate the content into both files** (a divergent CLAUDE.md/AGENTS.md pair is the one genuinely bad outcome). Use the `@import` bridge rather than a symlink — symlinks are fragile on Windows.
  - Both templates are filename-agnostic — the same assembled content goes to whichever file is canonical.
  - **Before finishing, verify the splice**: diff the universal block in the written guide against `templates/CONVENTIONS-universal.md`. Identical, and inside `## Conventions`, or fix it. Do this even when you are sure.
  - **Set `{{STAKEHOLDERS}}`** — the seed names who the stakeholder-facing docs are written for. Derive it from the brief/intake (the brief usually names them: "our stocktakers", "the support team", "clinic staff"); default to `project managers, end users` when nothing is stated. This keeps the persona real per project instead of a hard-coded example.
  - **Fill the `## Conventions` subsections that carry a token — and only those.** That block is the project's canonical rulebook, and a subsection shipped as a bare `{{…}}` teaches the next task nothing. The subsections with no token are universal rules that arrived with the copy: leave them alone.
    - **Framework/stack** — from the chosen stack: name the foundation + the approved libraries, and note "no new framework/major dep without a recorded decision."
    - **Code structure & patterns** and **Naming** — **seed the stack's idiomatic defaults** rather than leaving them blank (e.g. TS: feature-folder or layered `src/`, named exports, `camelCase`/`PascalCase`; Python: src-layout, `snake_case`, type hints; .NET: idiomatic conventions, or the ones a chained stack scaffolder documents; Go: package layout, `MixedCaps`). These are safe starting rules the team edits later — a sensible default beats an empty heading.
    - **UI/UX** — for a UI kind (a web app, or `other` when the user's description names a user interface; for `not determined`, only when the brief names an interface, else drop the subsection), this is the subsection most worth getting right, so **ask one targeted question** in intake's second batch (not a full grill): **"For the interface: which component library or design system, where do the design tokens (colour, spacing, type scale) come from, and what accessibility bar should changes meet?"** Record the answers. **No answer, or nobody to ask:** keep the subsection with *Not decided yet: the first UI feature records the design system, tokens and accessibility bar here.*, reported `UI/UX: not decided`. **Delete the whole subsection only for kinds with no human-facing surface at all** (a pure library, a headless worker). A CLI/TUI whose output humans read — especially when the brief carries a readability/UX requirement — keeps it, retitled **Output / UX rules** (report structure, plain-language error style, loudness conventions), so [[verify-conventions]] has something to lint output changes against; fill its `{{UI_UX_RULES}}` from the same question reworded for output (report structure, error style, loudness), or its no-answer line.
    - **Testing** — `{{TEST_CONVENTION}}` waits for step 5's last bullet: the runner the harness wired.
    - **Stack "none yet / docs-only":** there are no idioms to seed, and deleting the subsections would leave
      [[verify-conventions]] nothing to lint, which is the reason the rule above exists. So the project is documents,
      and its rules are a document repo's:
      - **Framework/stack**, the whole `{{STACK}}` bullet replaced by: *No stack yet; the repository is documents. Adding a language, a build tool or a
        dependency is a recorded decision, and the change that picks a stack rewrites this subsection.*
      - **Code structure & patterns:** *One topic per file; relative links between documents, and every link
        resolves.*
      - **Naming:** *File and folder names are `kebab-case`; ids use the forms the layer defines (`TASK-NNN`,
        `FEATURE-NNN`, zero-padded).*
      - **Testing**, filling `{{TEST_CONVENTION}}`: *none yet; there is no code to run. The rule below applies from the
        change that picks a stack, which also wires a runner. Until then, a change is checked by reading it, and its
        links by following them.* Written this way, the universal line after it reads as a rule waiting for code, not a
        contradiction.
      - **UI/UX:** removed. Documents read in an editor or a browser have no interface the project builds.
    - Fold in any scope-grill output. **Leave every subsection carrying no `{{…}}` token exactly as
      written** — those are universal rules rather than per-project ones, and the token is what marks the
      difference. Stated as a test rather than a list of names, because a list goes one short the moment
      another universal subsection is added, and the loss is silent: the scaffolder simply paraphrases or
      drops a block it was never told to preserve, per project, with no diff to notice.
    - **Rule:** every subsection either carries a real rule or is removed — never a dangling `{{…}}`. From here, [[verify-conventions]] lints diffs against this block and the lifecycle keeps it current.
- **`.gitignore`** — stack-appropriate (e.g. `bin/ obj/` for .NET, `node_modules/ dist/` for Node, `__pycache__/ .venv/` for Python). For "none yet", a minimal OS/editor ignore. **Always include every entry [LAYER.md](LAYER.md)'s `.gitignore` row checks for** — that row is the one list, so a fresh scaffold passes the first adoption survey with nothing reported missing. Copying the entries here is how the two drifted apart before.
- **`.gitattributes`** — `* text=auto eol=lf` line-ending normalization (matters on a Windows shop committing cross-platform). Add stack-specific binary markers if relevant.
- **`.editorconfig`** — basic shared style (UTF-8, final newline, stack-idiomatic indent) so editors agree regardless of contributor.
- **`.env.example`** — a documented (valueless) template of required env vars; the real `.env` stays gitignored (with `!.env.example` so the template itself is not). **Whether to write one is [LAYER.md](LAYER.md)'s row, and its condition is a question about this repo — *does anything here require an environment variable to run?* — not a kind list.** Read the row; obey it, and don't re-argue the case here. Kind is **evidence** toward that answer and never the answer: intake just asked, so a declared kind is the strongest signal you have, but it is a label over a compound repo and the enum has no slot for a desktop app. A repo is a Yes when a new contributor could not run it without being told a value — so a build-time variable is not a Yes, and neither is an optional override with a committed default.
  - ⚠ **Settle this AFTER the step-5 stack scaffolder, not here — it is settled in step 5's `.env.example` bullet, by the rules in this one.** The same ordering the CI bullet in step 5 states, and for the same reason. The row's evidence rules are written for *surveying* a repo that already has code, and one of them (`LAYER.md` § *A repo with no components of its own answers no*) settles `not applicable` the moment nothing is there to inspect. A brand-new repo has nothing to inspect **at this step**, so reading the row here settles every greenfield project `not applicable` and the ask below never fires — reintroducing the missing template for exactly the services this row exists to serve. By the time the scaffolder has run, the manifests and entry points it wrote are the evidence, and intake's answers stand in for the rest. **A skeleton this run wrote from step 5's table is a placeholder and settles nothing**, neither run mode nor env vars: only a chained stack scaffolder's wiring, or an answer stated in the brief or intake, settles the row; otherwise ask. This holds for the `Dockerfile` row too. **A docs-only scaffold is the exception**: it has no components of its own, so [LAYER.md](LAYER.md)'s rule settles both rows `not applicable` and nothing is asked.
  - **Where the evidence does not settle it, ask** — don't default to skipping, which is how a real gap disappears at the one moment the user is present to settle it. Put the question as: *"Will anyone running this project have to be told an environment variable's value before it will start — a connection string, an API key, a host? (Yes → I'll commit a valueless `.env.example` listing them / No → nothing to commit / Not sure yet)"*
  - **Record how the answer was reached, not just what it was** — `declared` when the user stated it or the repo does, `derived` when you settled it by classifying the components the step-5 scaffolder wrote. Step 6's checklist prints a line for a **derived** No and stays silent for a declared one, so a run that keeps only the verdict arrives there with nothing to branch on and defaults to silence — which retires the rule on exactly the case it was written for. Same for the `Dockerfile` bullet in step 5.
  - **No answer — or "Not sure yet", which lands in the same state — → write nothing and report the row `unknown`, naming the evidence you were missing.** An explicit *"not sure"* is a different input from silence and must not be read as a No; both leave the condition unsettled, which is what `unknown` means. The artifact may legitimately be absent, so absence is the honest record and [LAYER.md](LAYER.md)'s row already defines that state — a later `/adopt-project` run re-asks it. Do **not** commit an empty `.env.example`: that file asserts the project has required env vars, which is the decision nobody made. Do **not** silently skip either — an unreported absence reads as a settled `not applicable`, and the next reader cannot tell it from a decision. **Report it in step 6's closing checklist**, which is the surface this skill has; don't print a survey line mid-scaffold.
- **`LICENSE`** — if chosen, write the **full license text** (MIT/Apache-2.0) with the current year and the **copyright holder** filled in — not just a name reference. The holder's source is this skill's own: intake does not ask for it and there is no manifest yet, so derive it from `git config user.name` (and an org if the remote/owner is known), and only ask if that's empty: **"Who should the LICENSE name as copyright holder?"** **No answer, or nobody to ask:** no `LICENSE`, reported `LICENSE not written — no copyright holder`. Skip for proprietary/none (the README's `{{LICENSE_LINE}}` carries it).
- **`CHANGELOG.md`** — the skeleton [[roll-changelog]] § *File shape* defines, written exactly. This is the *code* changelog (maintained by the [[roll-changelog]] skill); it's distinct from the *decision* ledger in `docs/features/` — the lifecycle tracks both.
- **`docs/features/`** — create the directory and a **`docs/features/README.md` features index** (the human entry point: a table of every feature with status, linking each folder), rendered from the [[feature]] skill's `templates/README.md.tmpl`. The table is empty at birth **only when no roadmap stubs were seeded** — when this scaffold seeds `idea.md` stubs (the multi-feature-brief rule below), render one `idea`-phase row per stub so the index never lies about the tree it fronts (equivalently: run `/feature status` all-features mode once, as the last scaffold step). Don't rely on a `.gitkeep` alone — the index doubles as the tracked-dir anchor and the at-a-glance list. From then on `/feature status` (all-features mode) owns regenerating it; don't hand-roll its shape here — use the feature skill's template so the two stay in sync.
- **`docs/specs/`** — create the directory + a starter `.map.yml` from the [[specs]] skill's `templates/map.yml` (the template ships `areas: []` and its `ignore:` line commented out — **write** globs for the stack you just chose rather than uncommenting the examples, which are .NET/JS). Specs are *harvested from code*, so at birth this is just the anchor — once real code exists, `/specs init` proposes the area map and `/specs regen` generates the capability specs. The seed agent-guide template already carries this leg (header bullet + lifecycle step "Spec check at story close") — don't add a duplicate line.
- **Create nothing [LAYER.md](LAYER.md) marks `(lazy)`** — today `docs/glossary.md` and `docs/adr/`, both written by [[domain]] on the first real term or decision record. There is no creation detail here because there is no creation: an empty one is a false claim, not a head start. Read the marker off the inventory rather than this list, or a lazy row added later gets seeded by a scaffolder that never heard about it.
- **`docs/architecture.md`** — write a real (if short) architecture overview, not just a stub, from the scope grill's resolved decisions; when no grill ran or it resolved nothing, a short overview from the intake facts (kind, stack, purpose) stating that no design decisions are recorded yet — never invented components. Mark it a **living document**: it must be updated whenever a feature changes the structure, not left at its scaffold state. (A stale `architecture.md` that still describes day-1 assumptions is a common, silent rot — the [[feature]] skill is responsible for refreshing it as features land.)
- **Requirement traceability + resumable roadmap (do NOT skip for multi-feature briefs).** When the brief lists several capabilities (a real product, not a one-off), **persist the plan as tracked artifacts, never only in chat** — otherwise a brief requirement silently evaporates and a cold-start agent has no map:
  - Write a **requirement → feature** matrix in the **seed EPIC** (the task/feature roll-up rules keep it current): one row per explicit requirement from the brief/grill, each mapped to a tracked feature/story. **Every stated requirement must have a tracked home** — if one doesn't map anywhere, that's a planning bug, not an omission to defer silently. **Don't put a hand-typed status column here** — status is read live from `/roadmap` (the [[roadmap]] skill), never persisted by hand or it rots. If you want a standalone file, a `docs/ROADMAP.md` is fine **only** as a status-free brief→feature coverage map (mapping only, touched on scope changes); never as a status mirror.
  - Seed the **whole planned roadmap** up front as `status: idea` feature folders + `planned` STORY stubs (not just the first one). The repo must be resumable: if the session ends right after planning, the next agent sees the full intent, not one lonely story.
  - Soft/qualitative requirements (e.g. "make it fast", "accessible", "polished/good-looking") are the easiest to drop — give them their **own tracked feature**, don't fold them into a vague bullet that another feature can later overwrite.
  - The durable feature list lives as `docs/features/FEATURE-*/` folders (the [[feature]] skill's home and the thing bare `/feature` renders). Seed every planned requirement as at least an `idea.md` stub here at project birth; from then on [[feature]] owns keeping that list **complete and current** (see its "living artifact" rule). Don't leave the roadmap only in README prose or chat.

### 4. Initialize task tracking

- **Hybrid-GitHub needs a GitHub repository that already exists.** `tasks/.config.yml` stores `repo: owner/name`, and hybrid sync files issues there. **Never create the remote here**: `gh repo create --source=.` needs the git repository that step 6 has not made yet, and whether there will be one is step 6's question. Put this question:

  > **Which GitHub repository should the tasks sync with?** · **An existing one** — give `owner/name`. · **A new one** — I'll create it at the end, after the git question.

  An existing repo → pass `repo=owner/name` and initialise `hybrid`. **A new one → initialise `local` now**, and report that hybrid is deferred. **No answer, or nobody to ask:** initialise `local`, hybrid is not deferred, so step 6 offers no `gh repo create`; reported `hybrid GitHub: repository question unanswered — local`. Step 6 creates the remote after git exists, then offers `/tasks migrate`, the documented path from local to hybrid. A config is never written pointing at a repository that does not exist. (local and hybrid-Jira modes have no such dependency — Jira uses a project key, not a git remote.)
- Chain the [[tasks]] skill's **`init` verb** (`/tasks init mode=<resolved mode> [integration=<resolved model>] [workspace=<in-place|worktree> [worktree-root=<path>]] [siblings-root=<path|declined|unanswered>] [repo=owner/name | project=KEY]`) to create `tasks/.config.yml` and the initial `tasks/README.md` dashboard. Pass the mode **and the integration model** from intake so `init` doesn't re-ask — and so it doesn't write its template default over a question intake was supposed to own. Pass `integration=declined` when the user had no opinion, and `integration=unanswered` when intake item 7 got no answer at all; `init` then leaves the field out and reports it unresolved without asking, which is the state a later `/adopt-project` run reconciles. Don't hand-roll these files — let `tasks` own its file shapes so they stay in sync with that skill.
- **A question intake put and got no answer to is not put again by `init`**: pass `mode=unanswered` / `integration=unanswered`, and `init` takes its own no-answer path (the mode defaulted and annotated; the integration field absent, reported unresolved).
- **When step 3 seeded roadmap stubs**, create the seed EPIC with `/tasks new epic "<project> — initial roadmap"`, write the requirement → feature matrix in its requirements section, then one `planned` STORY per feature with `/tasks new story` under it; never by hand.

### 5. Language-specific wiring + source root (conditional)

Create a **source root** so there's an obvious place for code — but make it **stack-idiomatic**, not a blanket `src/`. Skip it for docs-only; .NET gets named project folders instead (the convention — `dotnet new` per the table's row, or a stack scaffolder, owns them).

- **If a stack scaffolding skill was confirmed at intake** → invoke it now, passing the same name + location + its stack-specific choices. The scaffolder owns its build wiring (props/solution/workspace registration) **and the project/source folders**. Do **not** also create a generic `src/` — the scaffolder's layout wins.
- **Other stacks** → create the minimal idiomatic skeleton AND its source/tests roots:
  | Stack | Source root | Tests | Manifest |
  |---|---|---|---|
  | TypeScript / Node | `src/` (`src/index.ts`) | `tests/` or `src/**/*.test.ts` | `package.json`, `tsconfig.json` |
  | Python | `src/<package>/__init__.py` (src-layout) | `tests/` | `pyproject.toml` |
  | Rust | `src/` (`src/main.rs` or `lib.rs`) | `tests/` | `Cargo.toml` |
  | Go | flat, or `cmd/<app>/main.go` + `internal/` | `*_test.go` beside source | `go.mod` |
  | .NET | `dotnet new <template> -n <Name>`, giving `<Name>/` | `<Name>.Tests/` (`dotnet new xunit`) | `<Name>.sln` |
  | other | ask: **"Where does source go for <stack>, and where do tests go? (Blank: `src/` and `tests/`.)"** **No answer, or nobody to ask:** `src/` + `tests/`, reported `layout: default — nobody confirmed` | | |
  - Keep skeleton files minimal (an entry point + one trivially passing test) — enough to establish the layout, not a full app.
  - Confirm the layout with the user if the stack's convention is ambiguous, e.g. **"Python: src-layout (`src/<package>/`) or flat (`<package>/` at the root)?"** **No answer, or nobody to ask:** the table's row, reported as the default.
- **none / docs-only** → no source root; stop at the universal layer.

**Wire a runnable test harness** (any stack with code: a source root or named project folders): chain [[populate-tests]] in `adopt`
mode so the project has a real runner from day one — not just the `{{TEST_CONVENTION}}` line in
CLAUDE.md and an empty test file. `adopt` is stack-agnostic (it sets up the runner config + a pinned
dev-dep) and, when `CLAUDE.md` § Testing names a shared/in-house toolkit, follows that toolkit's own
adoption doc. (When a chained stack scaffolder already wired a test harness in step 5, `adopt` is a
no-op.) This makes the CI gate and the lifecycle's **PROVE** leg
(`/populate-tests populate`) have something to run. Skip for docs-only.

**CI stub** — **whether to offer one at all is [LAYER.md](LAYER.md)'s CI row, not this step's call.** Read that row and its § *CI a repo cannot pass*: they carry the condition, the check and the reason. Obey them; never write a workflow they forbid, and do not re-argue the case here.
- **Run that check *after* the stack scaffolder, not before.** A brand-new repo has no manifests to inspect at intake, but the scaffolder above has already written them by the time you reach this bullet — a `$(SharedSrc)`-style import, a Cargo `path =`, an npm `file:` — so this is a manifest read here exactly as it is on the adoption side, **not** a question to put to the user.
- **When the check forbids it, skip the stub** — and don't announce it here. Step 6's checklist owns that line; a workflow plus an apology is the outcome to avoid, and so is silence.
- **When the check allows it**, the creation detail is this step's: a minimal `.github/workflows/ci.yml` (or the host's equivalent) running **install → build → test** on push/PR, matched to the stack — `dotnet restore/build/test`, `npm ci && npm run build && npm test`, `uv sync && pytest`, `cargo build && cargo test`, `go build ./... && go test ./...`. Keep it to one job; the user expands it later. Leave the test step out when the repo holds no test its runner collects ([LAYER.md](LAYER.md) § *CI a repo cannot pass*). Skip for docs-only. Offer it rather than writing it: **"Add a CI workflow (`.github/workflows/ci.yml`) that runs <commands> on every push and pull request?"** · **Yes** · **No**. **No answer, or nobody to ask:** not written, reported `CI offered, unanswered`.
- **Only when intake or the brief names a non-GitHub host** (there is no remote yet), ask first; otherwise GitHub Actions: **"Where does CI run for this project?"** · **GitHub Actions** · **another host** (name it). **No answer, or nobody to ask:** no workflow, reported `CI not written — host unconfirmed`.

**`.env.example`** — settle it now, by step 3's bullet. A Yes the user gave accepts the offer; a **derived** Yes (from a stack scaffolder's wiring) puts **"Add a `.env.example` listing the variables <component> reads (names only, values blank)?"** · **Yes** · **No**. **No answer, or nobody to ask:** nothing written, reported `.env.example offered, unanswered`. On a Yes, write it (the variable names the code reads, values blank) and add `!.env.example` directly after `.env.*` in `.gitignore`.

**Dockerfile** — **whether to offer one is [LAYER.md](LAYER.md)'s row, and its condition is a question about this repo — *is anything here deployed as a running service?* — not a kind list.** Read the row; obey it, and don't re-argue the case here. Kind is **evidence** toward that answer and never the answer, exactly as for `.env.example` above, and step 3's `.env.example` bullet says what settles the row (a placeholder skeleton does not; a docs-only scaffold settles it `not applicable`). When the condition holds, the creation detail is this step's: a minimal multi-stage `Dockerfile` + `.dockerignore` for the chosen stack — or, when a chained stack scaffolder documents its own Docker pattern, that pattern instead of the generic template. Offer it; don't force it. A Yes to the condition question below is the consent; a **derived** Yes puts **"Add a minimal Dockerfile + .dockerignore for <stack>?"** · **Yes** · **No**. **No answer, or nobody to ask:** nothing written, reported `Dockerfile offered, unanswered`.
- **Where the evidence does not settle the condition, ask** rather than skipping. Put the question as: *"Is any part of this project deployed as a long-running service someone hosts — rather than consumed as a library or run as a command and exiting? (Yes → I'll add a minimal Dockerfile + .dockerignore / No → skip them / Not sure yet)"*
- **Record how the answer was reached** — `declared` or `derived` — exactly as the `.env.example` bullet in step 3 requires, and for the same reason: step 6 branches on it and cannot recover it later.
- **No answer, or "Not sure yet" → write nothing and report the row `unknown` in step 6's closing checklist, naming the evidence you were missing** — same shape as `.env.example` in step 3, and for the same reasons, including that an explicit *"not sure"* is not a No. Absence is a state [LAYER.md](LAYER.md)'s row defines, while an unreported skip reads as a settled `not applicable` that nobody decided. This bullet sits after the scaffolder already, so the ordering caveat on `.env.example` is satisfied here by position.

**Fill the tokens that describe the skeleton — last, after every step-5 fill above (test harness, CI, `.env.example`, Dockerfile), for every stack, docs-only included.** They are the rows whose scaffolder column in [LAYER.md](LAYER.md) § *Filling a seed section's tokens* reads `step 5` — `{{TEST_CONVENTION}}` among them, since a runner wired above must be named — and that column with the no-source one gives each token's source and outcome. The adopter reads the same table, so it lives there. Step 3 left these tokens because the skeleton did not exist yet. Delete the hint comment that follows each token as you fill it (for a token inside a code block, the comment after the closing fence; a code-block token's no-source outcome removes that comment too); it is a note to you, not part of the project.

**Then grep the README and the agent guide for `{{`. Any hit is a defect: fill it from its [LAYER.md](LAYER.md) token-table row, or write that row's no-source outcome, before step 6.** A token that reaches a consumer's repo unrendered reads as a broken template, and a plausible value invented to fill one is worse, because nothing marks it as a guess.

### 6. Git + remote + finish

- **Ask whether the project should be git-tracked, and confirm the root before touching git.** Never silently `git init`. Run `git -C <project-dir> rev-parse --show-toplevel` first to learn the current state, then drive an `AskUserQuestion`:
  1. **Already its own repo** — `rev-parse` returns the **project dir itself** → tell the user it's already tracked here; nothing to do.
  2. **Untracked, no ancestor repo** — `rev-parse` fails → ask **"Track this project with git?"** (Yes → `git init` in the project dir / No → skip, note they can init later). Default suggestion: Yes.
  3. **Captured by an ancestor repo** — `rev-parse` returns an **ancestor** path (≠ project dir, e.g. `C:\Source` when the project is `C:\Source\MyApp`) → this is the dangerous case. **Surface the resolved ancestor root and ask which is correct**, do NOT assume:
     - *"git already tracks this via `<ancestor>` — is that the intended repo root?"* with options: **(a)** give the project its own repo (`git init <project-dir>` — becomes nested inside the ancestor); **(b)** the ancestor is an accidental repo over a folder of sibling checkouts → offer to verify it's empty (`rev-list --all --count` = 0, no `remote -v`, no `ls-files`) and remove its stray `.git` so each project tracks itself; **(c)** leave as-is (the ancestor really is meant to be the root).
  Only the user knows whether an ancestor root is intended — present the resolved root and let them confirm.
  **No answer to either question, or nobody to ask:** touch no git state — no `git init`, no `.git` removed — and
  report it in the closing checklist as `git init offered, unanswered` or `ancestor repo <ancestor> unconfirmed`.
- **Offer the initial scaffold commit** (right after a fresh `git init`, or when the repo has no commits yet): *"Commit the scaffold now (`chore: initial scaffold`)?"* — default Yes. This matters more than it looks: everything downstream assumes a commit exists — under `pr-per-task`, `/tasks pick` cuts `task/TASK-NNN` from the default branch and `/tasks close` merges into it, and on every project [[verify-conventions]]/[[code-review]] diff against HEAD — all of which are degenerate on an unborn branch over dozens of untracked files. If the user declines, warn that the first `/tasks pick` will need to make this commit first, as `pick` does on an unborn HEAD. **No answer, or nobody to ask:** nothing committed; give the decline's warning, and report `initial commit offered, unanswered`. Beyond this one offered commit, don't commit unless the user asks.
- **Remote (hybrid-GitHub):** `tasks` hybrid sync and `/feature review`'s issue-closing both target it, and it comes **after** the git question above, never before.
  - **Step 4 named an existing repo** → the tracker is already hybrid. If the project is git-tracked, link it (`git remote add origin <url>`); if not, say the remote is not linked locally — issue sync works without it.
  - **Step 4 deferred to a new repo** → only if the project is now git-tracked, **offer** (don't auto-run — it's outward-facing) `gh repo create <name> --private --source=. --remote=origin`: **"Create the private GitHub repository `<name>` and link it as origin?"** · **Yes** · **No**. **No answer, or nobody to ask:** as a decline. Once it exists, offer `/tasks migrate` to switch the tracker to hybrid: **"Switch task tracking to hybrid (GitHub) now with `/tasks migrate`?"** · **Yes** · **No**. **No answer, or nobody to ask:** the tracker stays `local`, and the checklist names `/tasks migrate`. **Git declined, or the creation declined →** nothing is created, and the tracker stays `local`. Say so in the checklist, with `/tasks migrate` as the way back.
  - For hybrid-Jira, no git remote is needed (handled via the Atlassian MCP).
- Print a next-step checklist:
  - "First feature: `/feature new`" (this is the intended entry point for real work)
  - "Ad-hoc task: `/tasks new`"
  - "Vocabulary & decisions: `/domain`" — the layer's glossary and `docs/adr/` are written on first use, not scaffolded, so name them here or the reader concludes the layer has no home for either.
  - Stack-specific build/run hint if a skeleton was created.
  - Each README or agent guide that was already there: `present — left alone; /adopt-project offers what it lacks`.
  - Each unanswered or defaulted question, in the words its own step gives (`… offered, unanswered`, `… — the default; nobody chose it`).
  - CI/Docker reminders if those were generated (e.g. "set repo secrets the CI workflow expects").
  - **If either conditional row ([LAYER.md](LAYER.md)'s `.env.example` or `Dockerfile`) ended `unknown`, state it here — once each — naming the evidence that was missing** (*"no `.env.example`: nobody could confirm whether this needs an env var to start"*). This is the reporting surface those two bullets defer to, and it exists for the reason the CI-skip line further down does: an unexplained absence reads as a decision nobody made.
  - **A row that settled `No` gets a line too, but only when the No was *derived*, not declared.** The
    distinction is the point, and reporting every No would destroy it — most repos are legitimately `No`
    for `Dockerfile`, so a line on each is noise a reader learns to skip, and then the one that mattered
    is skipped with it. So: **No from an explicit statement** (the user said so, or the repo declares it)
    → silent, it was decided. **No derived from classifying components** → one line naming what carried
    it. **Name what each component *does*, against the row's own condition — never a kind label, and
    never a narrower test.** The `Dockerfile` row asks *is anything here deployed as a running service?*,
    so a queue worker or a scheduled container job is a **Yes** while binding no port: "nothing binds a
    port" is a different, narrower question and answering it instead is how a Yes gets missed. And a line
    reading *"desktop app, CLI and library — all no"* carries the verdict on three kind labels, which is
    the defect [LAYER.md](LAYER.md) § *Conditional rows* exists to kill, reproduced by a reader copying
    the example. Write it as: *"no Dockerfile: none of the three components is deployed as a running
    service — the UI app and the importer both run on a machine and exit, the library has no entry
    point."* Longer, and it is the only sentence anyone can check.
    A derived No is the one state that is otherwise invisible — `not applicable` is settled, so it
    suppresses the fill, the offer and any re-ask — and it is the only place a reader can catch a
    component that was classified wrongly. Naming the evidence costs one line and is the only check
    there is; see [LAYER.md](LAYER.md) § *Conditional rows*, the No-direction table.
  - **If the CI stub was skipped under [LAYER.md](LAYER.md)'s isolation rule, state it here — once — with the offending dependency named** (*"no CI workflow: the build imports `$(SharedSrc)`, which a runner cannot obtain"*), so the absence reads as a decision rather than an oversight. This is the greenfield counterpart of the `missing, not offered` row [[adopt-project]] reports, and it exists for the same reason: an unexplained gap gets "fixed" by the next person, who reintroduces the permanently-red workflow.

## What it deliberately does NOT do

- It does **not** reimplement stack/framework wiring — an installed stack scaffolding skill owns that; this skill only chains it via the extension hook.
- It does **not** reimplement task file shapes — that's [[tasks]]'s job.
- It does **not** start building features — it leaves the repo *ready* for [[feature]] `new`.
- It does **not** force a grill for trivial repos.

## Conventions

- **No `Co-Authored-By:` trailers** in any commit it might create (user preference).
- **Always seed an agent guide (CLAUDE.md, or AGENTS.md+bridge) + README + .gitignore** for any new project — these are the non-negotiable universal layer (mirrors the user's "always update docs" preference). The guide file is intake item 9's answer; CLAUDE.md when nobody answers.
- PowerShell-compatible commands.
- Respect existing files on merge into a non-empty dir — merge exactly as [LAYER.md](LAYER.md)'s *already present?* column says, and report any conflict for the user to resolve. **Never overwrite a file the repo already owns**, with or without a confirmation: LAYER.md § Rule.

## Related skills

- Stack-specific scaffolding skills (installed per team — a framework's wiring skill) — chained in step 5 for the code wiring; they may equally invoke this skill as their universal front half. Not part of this generic set.
- [[adopt-project]] — the brownfield counterpart: same universal layer, for a repo that already has code. Both work from its `LAYER.md`, and the layer-parity rule means **a change to the layer here is a change there in the same commit**. Reach for that skill, not this one, when the target directory already holds a project.
- [[tasks]] — initializes `tasks/`; the project's tracking backbone.
- [[feature]] — the per-feature lifecycle this scaffold prepares the repo for (`docs/features/` + CLAUDE.md convention).
- [[populate-tests]] — chained in `adopt` mode to wire a runnable test harness for the stack (the lifecycle's PROVE leg); later authors/maintains the tests + the `[auto]/[manual]` ledger.
- [[roadmap]] — the live cross-tree view of `tasks/` + `docs/features/` with a drift audit. **Distinct from any static `docs/ROADMAP.md` requirement matrix you seed here:** that matrix is a one-time written table; `/roadmap` is the computed, always-current view that flags when the two trees diverge. A scaffolded project gets that drift-checking for free the moment both trees exist.
- [[specs]] — the harvested-spec skill whose `docs/specs/.map.yml` anchor this scaffold seeds; `/specs init` fills the map once the project has real code.
- [[domain]] — owns the layer's `(lazy)` rows. Nothing to create at scaffold time; each appears on first real use. Which rows those are is [LAYER.md](LAYER.md)'s to say.
- [[grill-me]] — optional project-scope interrogation in step 2.
- [[roll-changelog]] — the generic skill that maintains the `CHANGELOG.md` this skill seeds (a project-local variant needs a distinct name, because a same-named copy loses to the user-level one; [[verify-conventions]] § Scope layering).
- [[verify-conventions]] — the generic adherence lint that reads the `## Conventions` rulebook seeded here and checks diffs against it; wired into `/tasks close` and `/feature review`.
- [[init]] — Claude Code's built-in CLAUDE.md generator for an *existing* codebase; this skill is for *new* projects and seeds a lifecycle-aware CLAUDE.md instead.

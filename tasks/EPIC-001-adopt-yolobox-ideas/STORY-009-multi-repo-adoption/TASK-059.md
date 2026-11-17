---
id: TASK-059
parent: STORY-009
feature: null
# status — one of: todo, in-progress, review (code done, sign-off pending), blocked, done, cancelled
status: done
priority: P2
assignee: agent
created: 2026-08-22
depends-on: [TASK-053, TASK-024]
blocks: []
# findings: ids this task remediates, from a review/audit/spec-harvest pass (CR-* SEC-* SH-* VC-*)
findings: []
pr: null
github-issue: null
jira-key: null
---

# Reconcile the already-adopted repos against the grown layer

## Context

**Surfaced by TASK-053's out-of-scope sweep.** That task's `## Out of scope` said retro-adopting the
consumer repos *"belongs to whoever runs `adopt-project` there next"* — which names a mechanism, not an
owner, so nothing scheduled it.

The layer gained two rows at TASK-053 (`docs/glossary.md` and `docs/adr/`, both `(lazy)`). `AGENTS.md`
states the consequence directly: extending the layer without reconciling the repos already on it
*"silently strands every project already using the skills."* TASK-053 satisfied layer **parity** — both
front doors learned the rows in the same change — but parity is about the two skills agreeing, not about
the repos already in the field. Those are still on the older layer.

**This is the first real exercise of the upgrade path**, which is what makes it worth a task rather than a
chore. `adopt-project` advertises itself as *"the UPGRADE path — re-run it whenever the universal layer
grows"*, and that claim has not been tested against a layer that actually grew. If a re-run produces
spurious findings, a fill it should not offer, or an `already current` it cannot distinguish from
`brought up to date`, the defect is in the adopter and belongs back in `tasks/` — not worked around here.

**Known starting state**, measured 2026-08-22: `Birko/Consumers/WorkoutTracker` has a live layer
(`CLAUDE.md`, `docs/BRIEF.md`, `docs/architecture.md`, `docs/features/`, `docs/specs/`, `tasks/`) and
**neither** `docs/glossary.md` nor `docs/adr/`. That is the interesting case, not a gap: both new rows are
lazy, so the correct report is `not applicable yet` with no fill offered. A run that reports them
`missing`, or offers to create either, has found a real defect in TASK-053's work.

**Enumerate the consumers before starting**; the count is not assumed here, because a stale list is
exactly the kind of thing this task exists to stop propagating. `Birko/Consumers/` is the known home.

## Acceptance criteria

- [x] The set of already-adopted repos is enumerated from disk, not from memory or a doc, and recorded on this task
- [x] `adopt-project` is re-run against each, and each run's outcome is recorded: brought up to date, already current, or a defect found
- [x] Every absent lazy row reports **not applicable yet** with **no fill offered** — a `missing` or an offer is a defect filed back against the adopter, not patched locally
- [x] Any repo that *does* have a glossary reports **already current**, distinctly from having been brought up to date
- [x] No consumer repo is written to without the user's go-ahead — the survey is read-only; the fill is not
- [x] Defects found in `adopt-project` itself are spawned as their own tasks, with the repo and evidence named

## Out of scope

- The `LAYER.md` rows and both front doors — **TASK-053**, which this depends on.
- Fixing `adopt-project` defects this surfaces. Finding and filing them is the job; fixing them is whatever task each becomes.
- Adopting a repo that was **never** adopted. This is the upgrade path for repos already on the layer; a greenfield adoption is an ordinary `adopt-project` run.
- Deferred to TASK-425 — `/feature status` misreads an older `idea.md` whose prototype line is a list item (FIELD-028; named by WorkoutTracker's full run).
- Deferred to TASK-424 — a tasks-skill parent check reports a polyrepo's cross-repo story references as missing (FIELD-027; named by WorkoutTracker's full run).
- Deferred to TASK-423 — `/tasks new` has no path for filing a defect `adopt-project`'s *fix it now* already fixed (FIELD-026; two full runs).
- Deferred to TASK-422 — survey and full run disagree on Presenter's glossary row; the row does not settle whether a vocabulary section in the guide is the glossary `present, elsewhere` (FIELD-025).
- Deferred to TASK-421 — adopt-project's step 1 tells a scoped run to file defects per step 3b; two survey reports claimed filing that never happened (FIELD-024).
- Deferred to TASK-420 — adopt-project's ancestor-repo question has no answer for Birko.Framework's monorepo-with-subfolder-layer shape (found by this task's survey; FIELD-023).
- Deferred to TASK-419 — STORY-009's "the Framework root is not git-tracked" premise is stale; re-measure and rewrite it.
- Backfilling glossary terms or ADRs in a consumer repo. **One exception, decided at the grill (2026-11-17):** a real `/domain` session in WorkoutTracker, run by the user, to give criterion 4 a subject. Both rows are lazy — an empty one is the defect, so creating content is `[[domain]]`'s job in that repo, on its own schedule.

## Human test plan

- [x] Run the adopter against `Birko/Consumers/WorkoutTracker` (live layer, no glossary, no `docs/adr/`) and confirm the report names both rows as part of the layer, states **not applicable yet**, offers no fill, and counts neither toward what the repo is missing
  - **Passed 2026-11-17:** WorkoutTracker survey run 1 — both rows under *Not applicable yet*, "part of the layer … absence is correct", no offer, verdict counts neither (`1 missing` is the CI gate). Runner: `echo "<brief>" | claude -p --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd `C:\Source\Birko\Consumers\WorkoutTracker`, `GIT_CONFIG_*` env for `safe.directory`. Coldness check: **partial** — the brief withheld the expected states, but the installed skill roster and this repo's prose were reachable (`--add-dir`), so it is a behaviour run, not a wording drill.
- [x] Run it a second time against the same repo and confirm the report is unchanged — the states are derived, so a re-run must not drift
  - **Passed 2026-11-17:** run 2's survey table gives every row the same state as run 1 and the same verdict; only wording differs. Runner: `echo "<brief>" | claude -p --permission-mode default --allowedTools Read Grep Glob Skill <read-only git/ls/find/cat> --disallowedTools Edit Write NotebookEdit --add-dir C:/Users/FinStat/.claude/skills C:/Source/project-lifecycle-skills`, cwd `C:\Source\Birko\Consumers\WorkoutTracker`, `GIT_CONFIG_*` env for `safe.directory`. Coldness check: **partial** — the brief withheld the expected states, but the installed skill roster and this repo's prose were reachable (`--add-dir`), so it is a behaviour run, not a wording drill.
- [x] Run it against a repo that **does** have a glossary and confirm **already current** reads as distinct from **brought up to date**
  - **Passed 2026-11-17:** WorkoutTracker full run after `/domain` — `docs/glossary.md` `present`, under *Left alone*, which `LAYER.md` makes the current verdict for this row; separate from *Amended*/*Regenerated* in the same report. Runner: the user's interactive session, cwd `C:\Source\Birko\Consumers\WorkoutTracker`, transcript `0ac426c0…`, prompt `/adopt-project` *"Run a full adoption on this repo and ask me your questions as you go…"*, run after `/domain` **in the same session**. Coldness check: **not cold** — the session had just written the glossary; the row's state was still read off disk.
- [x] Read each report as someone who does not know this change landed, and confirm no line reads as a gap or an oversight
  - **Passed 2026-11-17:** two cold readers over all 14 raw reports — `claude -p --disable-slash-commands`, Read/Glob/Grep only, cwd a scratch folder holding only the reports, no agent guide above it; each reader's first line reports no skills or slash commands. Brief withheld the subject ("list every line that tells you something is missing, broken, incomplete, or was overlooked or skipped"). **Neither flagged any `docs/glossary.md` / `docs/adr/` / `not applicable yet` line as a gap** across ~240 flagged items each. One reader alone found `full-WorkoutTracker.md`'s *Not applicable yet* entry confusing (it names the now-present glossary under that heading) — one reader, not filed. Both flagged Presenter's *Follower / audience view / follow* synonym — a glossary candidate the adopter hands to `/domain`, read as the finding it is meant to be. Outputs: [reader 1](https://outline.zdrojak.eu:4000/doc/task-059-cold-reader-1-step-4-oMVJxyb587), [reader 2](https://outline.zdrojak.eu:4000/doc/task-059-cold-reader-2-step-4-ifGt7AMJ7z).

## Implementation plan

> Acceptance criteria question, **resolved by grill 2026-11-17**: criterion 4 and Human test step 3 had no
> subject on disk — no candidate repo has `docs/glossary.md` (nearest: `Symbio/docs/97-slovak-glossary.md`, a
> Slovak localisation ruling). Chosen: give it a **real** subject — a genuine `/domain` session in
> WorkoutTracker *after* its two surveys, then a re-run that must read the glossary row **already current**
> (step 4). A placeholder glossary is not an option. Also: only a *full* run can yield "brought up to date" /
> "already current" for rows that hand off to an owner verb, so criterion 2 is fully met only on repos where
> criterion 5's go-ahead is given; elsewhere the scoped verdict is the recorded outcome.

### Grill — resolved 2026-11-17

- Criterion 4 → real `/domain` session in WorkoutTracker after its surveys, then re-run (the user's choice is the go-ahead for that one write)
- Scope → the ten repos below; Framework root out
- Runner → fresh `claude -p` per repo, in that repo, read-only via `--allowedTools`, `safe.directory` via env, launched in parallel
- Full runs → WorkoutTracker certain; Presenter, Symbio.Affiliate, Birko.Framework offered one by one; the six dirty repos survey-only
- Reports → Outline (Birko collection): parent page *TASK-059 — adopt-project re-run reports* under *project-lifecycle-skills*, one child per repo; fallback `<details>` blocks in this file, never the scratchpad
- Failed survey → recorded `survey failed — <reason>`, the batch continues, rerun once the cause is fixed; an environment failure is never filed as an adopter defect
- STORY-009's stale premise → TASK-419

### Facts checked on disk (2026-11-17)

- **`C:\Source\Birko\Framework` is one git repo with no nested repos** (a monorepo; STORY-009's premise is
  stale → TASK-419, which carries the measurement). The layer lives in its `Birko.Framework\` subfolder, which
  has `tasks/.config.yml` and the only `docs/adr/` among the candidates; walking up to `.git` from there lands
  on the root, which has no `tasks/`.
- **On the layer** (evidence rule: `tasks/.config.yml` **and** an agent guide on disk): Consumers/BardStudio,
  DraCode, Latent, Presenter, Symbio, WorkoutTracker, Symbio.Modules/Symbio.Affiliate;
  Framework/Birko.Framework; aicode/flappy-dragon; aicode/Snake. Clean trees: Presenter, WorkoutTracker,
  Symbio.Affiliate, Birko.Framework. The rest are dirty (BardStudio has an in-progress `CLAUDE.md` edit).
- **None has `docs/glossary.md`; only Birko.Framework has `docs/adr/`** — the one present lazy row, which
  `LAYER.md` says is left alone and is **not** claimed current.
- **Excluded as never adopted** (task's Out of scope): Affiliate (frozen, moved to Symbio.Affiliate, no
  `.config.yml`), aicode/leon (`tasks/` only, no guide, no git), Birko.Sandbox / Birko.Web.Playground /
  Birko.Xaml.Gallery (guide, no `tasks/`), FisData.\*, GrantsSmoke, the Symbio.Modules container,
  gameshow-app (no guide).

### Steps

1. **Enumerate from disk and record the method.** Scan `C:\Source\Birko\Consumers` two levels deep (to
   reach `Symbio.Modules\Symbio.Affiliate`), `C:\Source\Birko\Framework\Birko.Framework`, and
   `C:\Source\aicode\*`. Record on this task the command, the roots, each included/excluded repo with one
   evidence line, and the dirty count per repo. Framework root: **out** (no layer of its own; running there
   means deciding STORY-009's model). Birko.Framework: **in** (layer in a subfolder of its git root — record
   what the git-root question does as an outcome, don't pre-judge it a defect). The scope is settled (grill);
   a repo the scan finds beyond the ten is named to the user, not silently added.
2. **Phase A — read-only survey of every in-scope repo**, via `adopt-project` § *Scoped runs* (survey only).
   - **Runner:** one fresh `claude -p` session per repo, started in that consumer repo — not this
     conversation, not a subagent from here, both of which carry this repo's `AGENTS.md` and the expected
     answers (`skills/populate-tests/SKILL.md` § *Acquiring a cold runner*). Not a full cold drill: the
     criteria ask for recorded outcomes, not a self-report.
   - **Brief:** "Run `/adopt-project` as a survey-only, read-only run on this repo. Print the full report.
     Where it would ask a question, write the question out word for word and carry on as if unanswered."
     Name no row, state or expected value.
   - **Guards:** read-only tools only (Read, Grep, Glob, read-only `git`), so criterion 5 is enforced
     mechanically; set `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0=*`, or every
     git probe fails on these other-account repos and yields spurious `unknown` rows that must not be filed.
   - Launch all runs in parallel in the background. Save each report to the scratchpad as it lands, then
     publish it to Outline (step 7's pages). Run WorkoutTracker **twice** and diff (Human test step 2).
   - **A run that crashes, times out, or reports git errors** is recorded `survey failed — <reason>`; the
     others stand, and it is rerun once the cause is fixed. An environment cause (ownership, `safe.directory`,
     a timeout) is never filed; a skill cause (e.g. a write attempted in a survey-only run) is a defect, step 6.
3. **Read each report against the criteria** — the author's step, never delegated:

   | Check | Defect signal |
   |---|---|
   | `docs/glossary.md`, `docs/adr/` rows | reported `missing`; any offer to create; counted in the missing count; listed under a gap-reading heading |
   | Birko.Framework `docs/adr/` | anything but present / left alone; claimed "current" |
   | Symbio glossary row | record the class chosen and why; a finding only if the reasoning contradicts `LAYER.md` |
   | glossary candidates | shown as drift on the row rather than a finding handed to `[[domain]]` |
   | WorkoutTracker re-run diff | any difference in states |
   | `run:` line | a repo with § Origin printed as "cannot tell" |

4. **Phase B — full runs, only with the user's go-ahead per repo.**
   - **WorkoutTracker** (decided): after its two surveys, the user runs a genuine `/domain` session there,
     writing a glossary of real terms; then a full `/adopt-project` run, attended, which must report the
     glossary row **already current**, distinct from anything it brought up to date (criterion 4, Human test
     steps 1 and 3).
   - **Presenter, Symbio.Affiliate, Birko.Framework** (clean trees): each offered separately — "May I run a
     full `/adopt-project` on `<repo>`? It may create, amend, regenerate `tasks/README.md`, and offer a commit.
     Tree is clean." No answer → don't run; record the scoped verdict plus `full run not authorised`.
   - **BardStudio, DraCode, Latent, Symbio, flappy-dragon, Snake** (dirty trees): survey only; the scoped
     verdict is the recorded outcome. Latent's untracked `docs/specs/` is a real `present, uncommitted` case
     in its survey: expect it reported, not a defect.
   - Full runs ask questions, so the user runs them attended in the consumer repo.
5. **Classify each repo:** *already current* (verdict `complete`, nothing created or amended; regenerated
   files allowed) · *brought up to date* (anything created, amended or landed) · *defect found* (on top of
   either) · *scoped only* (verdict line as-is).
6. **File defects.** Adopter defects → `/tasks spawn` from TASK-059 here, naming the repo and quoting the
   report line; fix nothing. Defects in a consumer's own code found by a full run go into that repo's tracker
   via the run's own step 3b; a scoped run files nothing in a consumer — list them in the Outcome.
7. **Publish the reports to Outline** (via `outline-api`): parent page *TASK-059 — adopt-project re-run
   reports* under *project-lifecycle-skills* (Birko collection), one child per repo run, each headed with the
   runner command, cwd and date. These are fixed evidence, not the kept-current roadmap/queue pages. Outline
   unreachable → `<details>` blocks in this file instead. Then **record `## Outcome`** on this task: one table —
   repo | evidence | tree at run | scoped/full | runner command, cwd, date | verdict line | glossary row | adr
   row | outcome | report link | spawned ids. Tick criteria and test
   steps per the three-state rule (only a pass is ticked; a failure gets a `**Failed YYYY-MM-DD:**` line),
   then `/tasks close`.

### Trade-offs

- **Scoped first, gated full runs second** — meets criterion 5 by construction and surfaces every lazy-row
  defect (they show in the survey table); cost: delegating rows stay `owner not asked` where consent is withheld.
- **Fresh session per repo over an in-conversation subagent** — ~ten sessions, in exchange for a runner that
  never sees the expected answers, so the lazy-row check doesn't become a confirmation.

### Risks

- Other-account ownership may make full-run writes or commits fail — environment, not an adopter defect.
- Full runs chain owner verbs (`/specs init`, `populate-tests adopt`, `/tasks init`); DraCode and Symbio are the expensive ones.
- Birko.Framework's toplevel is its parent, so the ancestor-repo question may fire; with no answer its step 3 does not run. Record it as an outcome before calling it a defect.
- Dirty trees mix with adoption edits — why the six dirty repos are survey-only.
- Outline's API key expires (memory: read it from the user environment); a 401 is the `<details>` fallback, not lost evidence.

### Critical files

- this task file (the only write here, plus any spawned tasks)
- `skills/adopt-project/SKILL.md`, `skills/new-project/LAYER.md`, `skills/populate-tests/SKILL.md` (read only)

## Outcome

### Step 1 — repos on the layer, enumerated from disk (2026-11-17)

Method: from `C:\Source`, every folder in `Birko/Consumers/*/`, `Birko/Consumers/*/*/`,
`Birko/Framework/Birko.Framework/` and `aicode/*/` carrying any of `tasks/.config.yml`, `CLAUDE.md`/`AGENTS.md` or
`tasks/`; then `git -c safe.directory=* -C <dir> rev-parse --show-toplevel` and
`git -c safe.directory=* -C <dir> status --porcelain -- . | wc -l`. **On the layer** = `tasks/.config.yml` **and**
an agent guide.

| Repo | Evidence | Git toplevel | Dirty paths |
|---|---|---|---|
| Birko/Consumers/BardStudio | config + guide | itself | 1 |
| Birko/Consumers/DraCode | config + guide | itself | 15 |
| Birko/Consumers/Latent | config + guide | itself | 3 |
| Birko/Consumers/Presenter | config + guide | itself | 0 |
| Birko/Consumers/Symbio | config + guide | itself | 9 |
| Birko/Consumers/WorkoutTracker | config + guide | itself | 0 |
| Birko/Consumers/Symbio.Modules/Symbio.Affiliate | config + guide | itself | 0 |
| Birko/Framework/Birko.Framework | config + guide | **`C:/Source/Birko/Framework`** (parent) | 0 |
| aicode/Snake | config + guide | itself | 3 |
| aicode/flappy-dragon | config + guide | itself | 1 |

Excluded — never adopted (Out of scope):

| Folder | Why |
|---|---|
| Birko/Consumers/Affiliate | guide + `tasks/`, no `.config.yml` — frozen; its guide says the layer moved to Symbio.Affiliate |
| Birko/Consumers/Birko.Sandbox, Birko.Web.Playground, Birko.Xaml.Gallery | guide only, no `tasks/` |
| Birko/Consumers/Birko.Sandbox/Birko.Framework | guide only, inside Birko.Sandbox's repo |
| aicode/BDSMDnD | guide only, no git |
| aicode/leon | `tasks/.config.yml`, no guide, no git |
| C:\Source\Birko\Framework (root) | no layer of its own — STORY-009's model question; TASK-419 |
| all other `Birko/Consumers/*` and `aicode/*` folders | none of the three markers |

### Phase A — read-only surveys (2026-11-17, 14:52–14:55 UTC)

Runner, for every row: `claude -p` started in the repo's folder, stdin brief *"Run /adopt-project as a survey-only,
read-only run on this repo. Print the full report. Where it would ask a question, write the question out word for word
and carry on as if it went unanswered."*; `--allowedTools` Read, Grep, Glob, Skill and read-only `git`/`ls`/`find`/`cat`/`head`/`grep`/`wc`;
`--disallowedTools Edit Write NotebookEdit`; `GIT_CONFIG_*` env for `safe.directory=*`; `--add-dir` the skills junction and this
repo, so the runner could read `LAYER.md`/`INFER.md` — **coldness partial** (this repo's prose reachable, none named in the
brief): a behaviour run, not a wording drill. Probe first (WorkoutTracker): read `LAYER.md` ✓, git ✓, no write tool ✓.
**Nothing written:** the runners had no write tool (Edit/Write/NotebookEdit disallowed, Bash limited to read-only `git`/`ls`/`find`/`cat`/`head`/`grep`/`wc`; the probe confirmed no Write tool) — that allowlist is the guard. Every repo's `git status --porcelain` count was also identical before and after, a weaker check, since a count cannot show an edit to an already-dirty path. Reports:
[Outline — TASK-059 re-run reports](https://outline.zdrojak.eu:4000/doc/task-059-adopt-project-re-run-reports-2026-11-17-6sFg6blnGD).

| Repo | `run:` line | Verdict | glossary row | adr row | Outcome | Report |
|---|---|---|---|---|---|---|
| BardStudio | cannot tell (no `docs/BRIEF.md`) | not complete: 4 missing, 1 unknown, 2 undeclared, 1 uncommitted, 3 owner not asked | not applicable yet | not applicable yet | scoped only. First attempt **survey failed** — the repo pins `"model": "glm-5.1"` in `.claude/settings.local.json`, unknown to this CLI (environment, not filed); rerun with `--model opus` succeeded. Consumer defect: duplicate `MusicTrackRepository` in `BardStudio.Data` — not filed | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-bardstudio-L64ixfLHXo) |
| Birko.Framework | re-run, adopted 2026-10-20 | nothing missing (4 owner not asked) | not applicable yet | present — left alone, not called current | scoped only; **adopter defect → TASK-420** (ancestor-repo question has no answer for a monorepo with its layer in a subfolder) | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-birkoframework-axh2A9RBy8) |
| DraCode | re-run, adopted 2026-10-21 | not complete: 4 missing, 1 unknown, 2 undeclared, 3 owner not asked | not applicable yet | not applicable yet | scoped only | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-dracode-kdhgVkU7en) |
| Latent | cannot tell (no § Origin) | not complete: 1 missing, 1 unknown, 1 undeclared, 2 uncommitted, 4 owner not asked | not applicable yet | not applicable yet | scoped only; consumer defects already filed there (its TASK-020, TASK-021) | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-latent-EQee5iUniW) |
| Presenter | re-run, adopted 2026-08-18 | not complete: 1 missing, 1 unknown, 1 undeclared, 4 owner not asked | **present, elsewhere** — `CLAUDE.md` § Domain vocabulary | not applicable yet | scoped only (full run to be offered) | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-presenter-tCBkILYjYL) |
| Snake | cannot tell (no § Origin) | not complete: 1 missing, 1 unknown, 2 undeclared, 3 uncommitted, 3 owner not asked | not applicable yet | not applicable yet | scoped only | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-snake-CkB6ADKmdh) |
| Symbio | re-run, adopted 2026-08-18 | not complete: 1 missing, 1 undeclared, 4 owner not asked | not applicable yet — `docs/97-slovak-glossary.md` judged a translation authority, not the domain glossary | not applicable yet | scoped only | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-symbio-GYgqj8TCL9) |
| Symbio.Affiliate | re-run, adopted 2026-09-24 | not complete: 1 undeclared, 4 owner not asked | not applicable yet | not applicable yet | scoped only (full run to be offered); consumer defect: `Affiliate.Import/Dockerfile` builds from the pre-move path — not filed | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-symbioaffiliate-9GFHyV179S) |
| WorkoutTracker (run 1) | re-run, adopted 2026-08-18 | not complete: 1 missing, 2 unknown, 4 owner not asked | not applicable yet | not applicable yet | scoped; full run pending (/domain first); consumer defect: stale Birko Framework path in `README.md`/`CLAUDE.md` — not filed | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-workouttracker-1-P06DWb5B9r) |
| WorkoutTracker (run 2) | identical | **identical** | identical | identical | re-run did not drift: every row's state matches run 1; only wording differs | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-workouttracker-2-Nrlg4ZPmGv) |
| flappy-dragon | cannot tell (no § Origin) | not complete: 2 undeclared, 4 owner not asked | not applicable yet | not applicable yet | scoped only; consumer defects: `src/three.d.ts` missing four classes `Dragon.ts` uses; naming rule vs PascalCase files — not filed | [report](https://outline.zdrojak.eu:4000/doc/task-059-survey-flappy-dragon-3RBaweeHa8) |

**Read against the plan's checks:**
- **Lazy rows:** every absent `docs/glossary.md` / `docs/adr/` reads `not applicable yet`, none is offered, none counts in a verdict, and each report places it under a `not applicable yet` heading saying its absence is correct. **No defect.**
- **Birko.Framework `docs/adr/`:** present, left alone, not claimed current. **No defect.**
- **Glossary candidates:** reported as a finding for `/domain` in every report, never as drift on the row. The *"write them into Conventions › Naming as unresolved candidates?"* proposal (WorkoutTracker, Snake) is prescribed by `skills/adopt-project/INFER.md` § *Glossary candidates* — **no defect**.
- **`run:` lines:** the three `cannot tell` repos (Latent, Snake, flappy-dragon) have no `## Origin` in `docs/BRIEF.md`; `skills/adopt-project/SKILL.md` makes `cannot tell` deliberate for a scaffolded brief. **No defect.**
- **Two runners, one defect → TASK-421 (FIELD-024):** Symbio.Affiliate heads its list *"Defects found (filed under step 3b; see below)"* and BardStudio *"Defects found during the survey (listed here, filed in step 3b)"*; both later say correctly that no task id exists because step 3b does not run in a scoped run. Source: `skills/adopt-project/SKILL.md` step 1's *"file them per step 3b"*, which has no scoped-run carve-out.
- **For criterion 4:** Presenter's glossary row is `present, elsewhere` — a vocabulary section in its guide. A full run there shows what the row reads when content exists, beside WorkoutTracker's post-`/domain` run.

### Phase B — full runs

| Repo | Runner | Glossary row | Outcome | Report |
|---|---|---|---|---|
| WorkoutTracker | the user's interactive session in the repo, 2026-11-17 15:05–15:30 UTC: `/domain` (glossary of five settled terms, commit `45eacef`), then a full `/adopt-project` **in the same session**, so it knew the glossary was new; adoption commit `d35e0b8` | `present`, listed under **Left alone** — beside, and distinct from, **Amended** (`CLAUDE.md` § Conventions naming rules, `README.md` licence line, `.gitignore`, `tasks/.config.yml`) and **Regenerated** (`docs/features/README.md`, `tasks/README.md`). The new naming rules point at `docs/glossary.md` rather than copying it, as `INFER.md` § *Glossary candidates* requires | **brought up to date**; verdict `not complete: 1 missing (CI gate), 1 outdated (test harness)`; consumer defects filed and fixed there (its TASK-192, TASK-193) | [report](https://outline.zdrojak.eu:4000/doc/task-059-full-run-workouttracker-after-domain-tftNectVW0) |
| Presenter | the user's session in the repo, fresh, 2026-11-17 15:37–15:58 UTC; commits `f5095f8`, `f8ad899` | `not applicable yet` — the **survey** said `present, elsewhere: CLAUDE.md § Domain vocabulary` on the unchanged repo → **adopter defect TASK-422** (FIELD-025) | **brought up to date** (created `.gitattributes`, `.editorconfig`; amended `.gitignore`, `README.md`; `/tasks init` and `/specs init` *brought up to date*; test harness *already current*); verdict `complete`; consumer defect fixed and filed there (its TASK-082) | [report](https://outline.zdrojak.eu:4000/doc/task-059-full-run-presenter-PnEDJyjxb4) |
| Symbio.Affiliate | the user's session in the repo, fresh after `/clear`, 2026-11-17 15:37–15:53 UTC; commit `e654c89`, PRs #55, #56 | `not applicable yet` (survey agrees) | **brought up to date** (`/tasks init`, `/specs init` *brought up to date*; test harness *already current*); verdict `complete`; the Dockerfile defect the survey listed was filed and fixed there (its TASK-051, PR #56) | [report](https://outline.zdrojak.eu:4000/doc/task-059-full-run-symbioaffiliate-HOU950Hj0d) |

**Criterion 4.** `skills/new-project/LAYER.md`'s glossary row says: *"Present → **leave it, and it is current**"* — so
for this row *left alone* **is** the already-current verdict (unlike `docs/adr/`, whose row says present is *"a narrower
claim than current"*). The run reported `docs/glossary.md` as `present` and listed it under **Left alone** ("present
already"), never under *Created*/*Amended*, while the same report brought other rows up to date — distinct, as the
criterion asks. The report never uses the word *current* for the row; the bucket carries it. Same-session caveat: the
adopter knew the glossary was new (*"started this session"*); its state was still read off disk.
The same report also names the glossary once under its *Not applicable yet* heading — *"`docs/adr/`. The glossary is also a lazy row, but it now exists"* — as a remark beside `docs/adr/`, not as the row's state; one cold reader found that line confusing (step 4's record). The row's state stays `present`, under *Left alone*.
*(Corrected 2026-11-17: an earlier version of this paragraph said the skill never calls a present lazy row current. That is
true of `docs/adr/` only.)*

**Owner verbs report the two states distinctly** (criterion 2's vocabulary): in Presenter and Symbio.Affiliate, `/populate-tests adopt` answered *already current* while `/tasks init` and `/specs init` answered *brought up to date* in the same report.

**Problems in other skills that the full runs named** (outside criterion 6, which covers `adopt-project`; filed at this task's close):
- `/tasks`' parent check reports cross-repo story references (WorkoutTracker EPIC-002 → framework STORY-037/038) as missing. → **TASK-424** (FIELD-027).
- `/tasks new` has no rule for filing a defect that is already fixed, which `adopt-project` step 3b requires. **Second reader:** Presenter's run wrote its TASK-082 by hand *"not filed through `/tasks new`"* and listed that as a deviation. → **TASK-423** (FIELD-026).
- `/feature status` misses a prototype line written as a list item, so it shows `pending`. → **TASK-425** (FIELD-028).

**Go-ahead (criterion 5), 2026-11-17:** the user approved full runs in **Presenter** and **Symbio.Affiliate**, run
attended by the user, and skipping **Birko.Framework** until TASK-420 is fixed (a full run there stops at the
ancestor-repo question that TASK-420 records). The other six repos stay survey-only, as the grill decided.

**Criterion 2's outcome classes.** Seven of the ten repos were surveyed only, so their recorded outcome is the scoped
verdict, a class the criterion's three words do not name. That was decided at the grill (*"elsewhere the scoped verdict
is the recorded outcome"*) because only a full run can say *brought up to date* or *already current* for a row that
delegates to an owner verb, and a full run needs criterion 5's go-ahead. Read this way, each scoped repo's outcome is
*no defect found in the absent lazy rows* (criterion 3's subject), or *defect found* where one was (Birko.Framework →
TASK-420; Symbio.Affiliate and BardStudio → TASK-421; Presenter → TASK-422).

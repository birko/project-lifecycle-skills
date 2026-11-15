---
id: TASK-393
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
picked-by: fix-next
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-R2…R14]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: thirteen places a cold reader had to guess or found two sentences disagreeing

## Context

From the cold read of this skill, 2026-11-15 (EPIC-011): `claude -p --disable-slash-commands --permission-mode
acceptEdits`, cwd `%LOCALAPPDATA%/Temp/drev/regen` holding only a copy of `skills/` and a brief asking for contradictions,
broken pointers, places to guess and questions with no no-answer path; the report says no skills were loaded. Points
already filed elsewhere in EPIC-011 are excluded from this task's scope (TASK-386 for regen's point 1; TASK-389, 390 for
adopt's 2 and 3 and LAYER's 1 and 2). The reader's report, verbatim:

I read `skill/specs/SKILL.md` and `skill/specs/verbs/regen.md` in full, plus the files regen sends you to: `verbs/verify.md`, `templates/spec.md`, the Lifecycle section of `tasks/SKILL.md`, step 7 of `tasks/verbs/close.md`, and step 7 of `fix-next/SKILL.md`. I found 14 concrete problems.

## (1) Sentences that contradict each other

**1. A `--all` run skips areas whose sources have uncommitted edits.**
- regen.md:29–31 says: "Before harvesting, run verify's staleness check for each area. An area that is fresh, and whose resolved file list equals its spec's `sources:` … is neither harvested nor reviewed."
- verify.md:17 says: "**Uncommitted source edits are not counted**".
- regen.md:197 says: "This is the normal case … you regen after editing".
- Result: `/specs regen --all` run after editing code reports the edited areas as `already current` and never re-harvests them. Nothing limits the skip to an actual re-run, so it applies to every `--all`.

**2. The `--story` resolution and step 5a disagree on how to call `git show`.**
- regen.md:9 (`--story`) uses `git show --name-only <sha>`.
- regen.md:121 says "`-m --first-parent` is required … plain `git show --name-only` on a merge commit prints **zero** files".
- regen.md:120 then claims they are the "Same dual resolution `--story` already uses at the top of this file". They are not the same.

**3. The template's comment and step 5b define `shaped-by-unresolved` differently.**
- templates/spec.md:47 says it counts tasks with "no pr:, no commit naming them".
- regen.md:145 also counts "commits that name the task without leading a subject, or a state that refuses inferred evidence".

**4. The router says to read one file, but regen needs another.**
- SKILL.md:19 says: "Read **only** the verb file matching the request."
- regen.md:29 says: "run [verify](verify.md)'s staleness check". That check is only defined in verify.md.

## (2) References that don't say what is claimed

**5. "See below" points to nothing.** regen.md:197 says: "do not 'fix' it by re-stamping here (see below)". Nothing follows in Edge cases. The explanation is above, in step 5d's note (line 162).

**6. "Step 5" doesn't exist.** regen.md:12 says: "resolves the story's tasks' `feature:` links for step 5's stamp". The steps are numbered 5a–5d.

**7. The scan-set pointer misses the dotfile rule.**
- regen.md:167 says the scan set is "as SKILL.md § *What the scan covers* defines it".
- That bullet (SKILL.md:99) doesn't contain the rule that `.gitignore`, `.gitattributes` and `.editorconfig` "are skipped without being named". That rule is in the next bullet (SKILL.md:101).
- An agent reading only the cited bullet will report those three files as unmapped.

## (3) Places where the agent must guess

**8. First-ever harvest of an area.**
- regen.md:23 says: "First-ever harvest … (no diff review — nothing to compare; just present the new spec for a skim)."
- But step 5 applies to "accepted areas only", and step 2 says suspected bugs are flagged "in step 4".
- Not stated: whether the new spec needs acceptance before it is written, where suspected bugs go, and whether the long-requirement check still runs.

**9. A huge area.** regen.md:198 says: "suggest splitting the area rather than spec-ing a summary of a summary". It doesn't say whether to still write that area's spec, skip it, or stop the run.

**10. A missing `status:` on a task that declares `pr:`.**
- regen.md:113 says: "A `status:` that is missing or unreadable fails the test — count the task unresolved".
- regen.md:108 says: "A declared `pr:` outranks the state field".
- Not stated which rule wins when a task has a landed `pr:` but no readable status.

**11. Where to report a state/`pr:` contradiction, and where to record an outcome.**
- regen.md:108 says: "**report the contradiction**". Step 7's list of things to report has no place for it.
- regen.md:83 says: "Record the outcome". It doesn't say where.

**12. Search roots and `ignore` for external repos.**
- regen.md:171 says: "Derive the search roots from the `sources:` entries themselves (for `../Acme.Data.Sql/Sql/Connectors/X.cs`, the root is `../Acme.Data.Sql`)".
- Not stated whether the root is the first path segment or the git repo root (step 5c uses "nearest ancestor with `.git`"). This matters for nested siblings like `../group/Repo/…`.
- Also not stated: how project-root-relative `ignore:` globs apply to files in those external repos.

**13. Areas with no status in the summary.** regen.md:192 lists per-area states as "regenerated / unchanged / rejected / already current". It has none for an area whose sources resolve to zero files (Edge cases, line 196).

## (4) Questions with no outcome when nobody answers

**14. Three questions have no no-answer rule.** Other questions do: the `--story` area question (line 12) and the *Intended anyway* question (line 72).
- **Accept or reject the regen:** "Write each area as soon as its review is accepted" (line 26) and "User rejects the regen → discard the new body, write nothing" (line 95). In an unattended run, such as one started by `/fix-next` step 7, it isn't stated whether the area is written.
- **Suspected bug:** "raise them here (offer `/tasks new`)" (line 94).
- **Unexplained change after the user answers "no":** the `/tasks new` / `/feature decide` offer (line 83). The "without acting on them" rule at line 73 only covers the no-answer case.

**A note outside the text:** regen.md:25 says to fan out "via the Workflow tool". In this harness that tool needs the user's explicit opt-in to multi-agent orchestration. An agent following `--all` exactly may not be allowed to use it, and the skill gives no fallback.

## Decisions (2026-11-15, the user)

Two points needed an owner's call. Both were put to the user with a recommendation, and the user chose it:

- **Point 14, unattended accept.** With nobody to answer *"Write the regenerated spec for <area>?"*, an area is
  written only when it has no **Unexplained** entry: every behaviour change matched an approved decision or was
  answered *intended anyway* by the verb that made it (today `/fix-next` step 7), or nothing changed behaviour. An
  area with an Unexplained entry is not written and is reported `not written — <n> unexplained changes nobody
  accepted`, so it stays stale where `/specs verify` shows it. Rejected: never writing unattended (would leave every
  `/fix-next` respec unlanded), and always writing (would bury an unexplained change in a commit that reads fresh).
- **Point 12, `ignore:` on external files.** Each `ignore:` glob is matched against the file's path as `sources:`
  spells it (project-root-relative, `../` included). Rejected: globbing a sibling's files by their path inside their
  own repo, where a root-anchored entry like `docs/**` would silently hit every sibling.

## Acceptance criteria

- [x] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it)
- [x] Points that need an owner's decision are listed under an *Open decision* heading, not guessed — both were put
      to the user instead and are recorded under *Decisions* above, so nothing is left open
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Older points the re-reads found in text this task did not write: TASK-402

## Human test plan

- [x] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report
      **Passed 2026-11-15**, twice. Runner: `cd %LOCALAPPDATA%/Temp/drev/regen && claude -p --disable-slash-commands
      --allowedTools "Read" "Grep" "Glob" < brief.txt`, `skill/` replaced by a fresh copy of `skills/` before each run;
      coldness check: both runners said no skills were loaded and they had no Skill tool. Neither run raised any of
      points 2–14 or the Workflow note, and both found every question had an answer-less path. Each run raised points
      in text this task wrote, fixed in this task: run 1 the first-harvest classify wording, the Workflow opt-in and a
      leftover "on a re-run"; run 2 the unattended accept rule leaving out a user's *intended anyway*, `ignore:`'s
      `../` reading against the `:(glob)` pathspec rule, and the Workflow opt-in again. **The tick covers the original
      points, read on the text before run 2's three fixes; those three fixes were not re-read.** Points in older text went to TASK-402.

## Implementation plan

Drafted by the Plan subagent, 2026-11-15 (`/tasks plan --no-grill`, from `/fix-next` step 3b).

### Point by point

- **2** — defect: `--story` (regen.md:9) and the sibling `tasks/verbs/close.md` step 11 use bare `git show --name-only <sha>`; change both to `git show -m --first-parent --name-only --format= <sha>`, step 5a's form.
- **3** — defect: `templates/spec.md`'s comment restates half of step 5b's list; replace it with a pointer to regen step 5a/5b.
- **4** — defect in wording, in all three routers (`specs`, `feature`, `tasks`): *read only the verb file*, then the files it links to as its steps need them.
- **5** — "(see below)" → "(step 5d's note)".
- **6** — "step 5's stamp" → "step 5a's `shaped-by`".
- **7** — the scan-set pointer names the dot-prefixed-path bullet too.
- **8** — first-ever harvest: the whole spec is step 4's review; suspected bugs and long requirements are raised as there; written only once accepted.
- **9** — huge area: write no spec for it, report it, carry on.
- **10** — not a defect: step 5a's "A declared `pr:` outranks the state field" settles it; the missing-status rule belongs to the inferred-evidence test.
- **11** — step 7 reports a state contradicting a landed `pr:`; "Record the outcome" names step 7's findings.
- **12** — search root = each external source's repo root (step 5c's nearest `.git` ancestor). How `ignore:` applies to external files: **owner decision**.
- **13** — step 7 gains the zero-files and too-large states.
- **14** — suspected-bug and post-"no" offers get their question and answer-less path; the accept/reject question's unattended outcome: **owner decision** (it decides whether `/fix-next` step 7 can respec on its own).
- **Workflow note** — fallback: harvest the areas one after another, same result.

### Risks

- Point 14's unattended accept decides whether `/fix-next` can still respec unattended; it is asked, not guessed.
- The close.md sibling is a cross-skill edit; nothing downstream depends on the bare form.

## Outcome

`/specs regen` now settles the thirteen places a cold reader had to guess. `--story` (and `close`'s regen offer) use
the merge-safe `git show -m --first-parent` form. A first-ever harvest is reviewed whole and written only once
accepted. A huge area is reported and skipped. An external source's search root is its repo root. Step 7 reports the
zero-file, too-large and not-written states and contradictions with a landed `pr:`. Every question regen asks now
has an answer-less path: an unexplained change or a suspected bug is reported and not filed, and an unanswered accept
writes an area only when none of its changes is unexplained. `--all` harvests serially where the Workflow tool is
unavailable. The `specs`, `feature` and `tasks` routers say to follow a verb's links.

- **Step-6 split:** 0/0. No automated test can read prose, and lint passes with or without the fix, so lint is a
  contract pin, not evidence. The evidence is the cold re-read: the first read raised the 13 points, and two re-reads
  on the fixed text raised none of them.
- **Judgement calls:** point 10 recorded as not a defect (step 5a's "A declared `pr:` outranks the state field"
  settles it), with one clarifying sentence. Two owner decisions were put to the user rather than guessed (see
  *Decisions*). The stricter unattended rule, never writing, was rejected because it would leave every `/fix-next`
  respec unlanded. The router fix was applied to all three skills carrying the line, not only `specs`.
- **Siblings fixed:** `tasks/verbs/close.md` step 11 (bare `git show`); `feature/SKILL.md` and `tasks/SKILL.md`
  router lines; `fix-next` step 7, which now handles regen's new `not written` outcome (found by the close's
  correctness pass), with `defect-draining` respecced to match.
- **Flagged, not fixed:** seventeen older points the re-reads found → TASK-402. Run 2's three fixes were not re-read.

## Progress log

- step 2 — picked; ranked above TASK-401 because key 3 (silence): point 1 here makes `/specs regen --all` report an edited area `already current` and never re-harvest it — a plausible wrong answer on a common path that `/fix-next` step 7 itself depends on — while TASK-401's silent case (point 8) needs hybrid mode plus a queued merge; key 4 also favours it, since TASK-401 must first restructure a ~730-line file. Keys 6 (all five share `contract-drift`) and 7 did not discriminate
- step 3 — verified: rescoped. Point 1 is already fixed (regen.md step 3's third skip condition, TASK-386) and was excluded from this task's scope by its own Context, so step 2's stated reason does not hold; the pick stands on point 14 instead — whether an unattended regen writes an area is unstated, and `/fix-next` step 7 runs regen unattended on every defect it closes. Points 2–14 and the Workflow note hold as written against regen.md, SKILL.md and templates/spec.md. Siblings with the same text: `tasks/verbs/close.md` step 11 uses the same bare `git show --name-only <sha>` as point 2, and the `Read **only** the verb file` router line of point 4 is also in `feature/SKILL.md` and `tasks/SKILL.md`
- step 3b — planned: /tasks plan --no-grill (more than one file, Context names unknowns)
- step 4 — layer: local (the defects are this repo's own skill prose)
- step 5 — fix in skills/specs/verbs/regen.md, skills/specs/templates/spec.md, the three router lines (specs, feature, tasks SKILL.md) and tasks/verbs/close.md step 11; no automated test can read prose, so the regression check is the cold re-read; lint OK (20 skills)
- step 6 — reverted fix: 0/0 failed (no automated test reads prose); fix-dependent = none; contract pins = skills-lint (passes with and without the fix). Evidence instead: cold re-reads 1 and 2 on the fixed text raised none of points 2–14 (record under Human test plan); their findings in new text were fixed, older ones spawned as TASK-402
- step 7 — respecced specs-from-code (requirements changed: verb routing, stable wording/first harvest, fan-out, classification + unattended accept, unmapped check under every tree), feature-lifecycle (verb routing); work-tracking and change-review restamped, no requirement changed (close.md step 11's git show form is in no requirement); defect-draining (respec requirement gains the not-written log, after the close's correctness pass found fix-next step 7 had no path for it)
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

---
id: TASK-393
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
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

## Acceptance criteria

- [ ] Each point in the report is either fixed in the file that owns it, or recorded here as not a defect with the
      reason (a point is not a defect when the text already settles it and the reader missed it)
- [ ] Points that need an owner's decision are listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of the
      fixed points in its report

## Implementation plan

_Populated by `/tasks plan TASK-393` — leave empty until then._

---
id: TASK-403
parent: STORY-030
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: todo
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [DRILL-1115-R32…R39]
pr: null
github-issue: null
jira-key: null
---

# `specs` `regen`: eight older points the fourth and fifth cold reads found once TASK-402's were fixed

> Spawned from TASK-402 on 2026-11-15.

## Context

TASK-402 re-ran the cold read of `regen` (`claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" <
brief.txt`, cwd `%LOCALAPPDATA%/Temp/drev/regen` with a fresh copy of `skills/`; the runner listed no skills). None of
TASK-402's seventeen came back; the points about text TASK-402 wrote were fixed there. Three are in older text, so they
are filed here (the reader's report, items 6, 7 and 10, abridged; kept at `%LOCALAPPDATA%/Temp/drev/regen/report-4.md`):

1. **R32 — do source globs include untracked files?** Step 2 says "Resolve the area's `sources` globs to a concrete
   file list"; SKILL.md says the `:(glob)` pathspec rule "binds every verb that resolves a glob" and "Untracked files
   are out"; step 3 says "Untracked files count as changes"; *Edge cases* says "harvest reads the tree as it is". A new,
   uncommitted source file is harvested or not depending on which is followed.
2. **R33 — the unmapped check in a project without git.** Step 6's scan set is "every file git tracks", and step 7
   still requires the count "even when it is zero". Nothing says whether to skip it, glob the filesystem, or report it
   unknown.
3. **R34 — which *changed* entries change behaviour.** Step 4 classifies "each entry above that changes behaviour" and
   excludes only a pure rename, while a **changed** entry is any line different, rewording included. The unattended
   accept ("or the diff changed no behaviour") turns on that call, with no test given.

The fifth read (same runner and brief, after TASK-402's follow-up fixes; `report-5.md`) repeated R33 and added five
more in older text:

4. **R35 — which HEAD is `generated-at`**: SKILL.md says HEAD at harvest time, step 5d "current `git rev-parse HEAD`";
   under `--all` the reviews and writes come after every harvest, so HEAD can move between them.
5. **R36 — "its step 4" / "verify step 3"** in regen.md point into `verify.md`, which has two numbered lists
   (*Staleness definition* and *Steps*); name the list.
6. **R37 — what a `--all` fan-out agent returns**: "each returning the new spec body" loses the suspected bugs and the
   *too large* signal only the harvesting agent has.
7. **R38 — a renamed scenario**: the lost-scenario rule restores the old one word for word when the code still
   behaves so, which leaves both versions in the block; requirement renames are handled, scenario renames are not.
8. **R39 — is a Purpose change classified?** Step 4 shows it "in one line" but classifies only table entries, and the
   unattended accept and the *unchanged* test both read it.
## Acceptance criteria

- [ ] Each point is either fixed in the file that owns it, or recorded here as not a defect with the reason
- [ ] Points that need an owner's decision are put to the user, or listed under an *Open decision* heading, not guessed
- [ ] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [ ] Re-run the same cold read (`%LOCALAPPDATA%/Temp/drev/regen/brief.txt`, `skills/` at the fix). Expected: none of
      the eight points in its report. Record how the runner was obtained

## Implementation plan

_Populated by `/tasks plan TASK-403` — leave empty until then._

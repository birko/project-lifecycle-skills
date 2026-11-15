---
id: TASK-389
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P1
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-C1, DRILL-1115-A2]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# The prototype-line rule can pick the template's hint, and the features index is reported both *created* and *regenerated*

## Context

Two rules written on 2026-11-15 that a reader cannot apply as written (EPIC-011).
- **C1** (independent review) `feature/verbs/status.md` step 4 (TASK-381) takes the `## Prototype` state from the first
  paragraph that opens with a state word, bold or plain. The template's own hint (`feature/templates/idea.md:40-43`) is
  a list whose items open with **Built**, **Skipped** and **Pending/N/A**, and it stays above the real line, so a
  feature still at Pending renders the hint.
- **A2** (cold read of `adopt-project`) `adopt-project` step 1 (TASK-379) says a new `docs/features/` reads the folder
  *created* and its index *regenerated*, but `feature/verbs/status.md` step 7 itself reports
  `created docs/features/README.md — it was absent`, and step 3 says to report the outcome the owner reported.

## Acceptance criteria

- [x] The prototype rule excludes the hint (list items, or the italic placeholder block), stated so a reader cannot
      pick it
- [x] `adopt-project` and `/feature status` agree on how a newly rendered index is reported
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011

## Human test plan

- [x] Cold drill: `/feature status` on a fixture whose `## Prototype` holds only the template hint. Expected: `none
      yet`. Then `/adopt-project` on a repo with no `docs/features/`: the report and the verb's own line agree
  - **Passed 2026-11-15:** both halves were run as read-only decision drills: the runner applied the text and wrote
    nothing, so neither verb ran end to end. Part 1: on an `idea.md` rendered from the template, the runner answered
    `none yet` with one reading, quoting the new list-item and italic exclusion. The same brief over `HEAD`'s text found
    two readings, one of which rendered the hint's `**Built**` item, and found no report line for an all-features run
    with no index. Part 2: the runner read `adopt-project` step 1, `LAYER.md`'s row and `status.md` step 7 together and
    found all three say *regenerated*: folder *created*, index *regenerated*, and the verb printing
    `regenerated docs/features/README.md — it was absent, rendered whole`.
  - **Runner:** `claude -p --disable-slash-commands --allowedTools "Read" "Grep" "Glob" < brief`. For part 1 the cwd
    was `%TEMP%\d389new` (and `%TEMP%\d389old` for the contrast): a fresh git fixture, no agent guide, one feature
    whose `idea.md` came from the template, and `skills/feature` copied into `ref/`. For part 2 the cwd was
    `%TEMP%\d389adopt`: a bare repo with one source file and no `docs/`, with `adopt-project`, `feature` and
    `LAYER.md` copied into `ref/`. Neither brief stated the expected answer. **Coldness check:** each runner, asked to
    list its skills and slash commands, answered *none*.

## Outcome

`/feature status` took a feature's prototype state from the first paragraph opening with a state word. The
template's own hint is a list whose items open with **Built**, **Skipped** and **Pending/N/A**, sitting above the
real line, so a feature still at Pending could render the hint. Step 4 now says the line is a plain paragraph,
never a list item and never an `_…_` italic paragraph, and says why. Step 2 (phase) and `feature pick`'s gate C read
the same line and now use the same rule; gate C would otherwise have suppressed its prototype offer. Separately, the
features index is now reported as `regenerated docs/features/README.md` by every run that writes it whole, with
`— it was absent, rendered whole` appended when there was no file. That matches what `adopt-project` and
`LAYER.md` already said.

**Siblings fixed:** `status.md` step 2 and `pick.md` gate C (same line, same rule).

**Step 6 split.** The change is prose, so no test fails when it is reverted. Proof is a contrast drill on the same
fixture and brief: the old text left two readings, one rendering the hint, and no report line for an all-features
run; the new text gives `none yet` and the exact line. Both questions depend on the fix. Contract pin, not evidence:
the lint.

**Judgement calls.**
- *Changed the owner's word, not the two relayers.* Both readings were available: reword `adopt-project` and
  `LAYER.md` to *created*, or make `status` say *regenerated*. Rejected *created*: the rulebook says a generated file
  reports *regenerated*, never *current*, and changing one owner line moves less text than changing two relayers.
  Absence survives as a suffix, so nothing is lost.
- *Excluded the hint by shape, not by matching its text.* Matching the template's exact words would break the next
  time the hint is reworded; list items and italic paragraphs are shapes no writer uses for the real line.

## Implementation plan

1. C1 — `feature/verbs/status.md` step 4: the state is a plain paragraph. A list item and an italic `_…_` paragraph
   are never the line, because the template's hint is exactly those two shapes. Check `phase` step 2, which reads the
   same line, for the same rule (sibling).
2. A2 — make the owner's report line agree with `adopt-project` and `LAYER.md`, both of which say *regenerated*, and
   with the rulebook (a generated file reports *regenerated*). `status.md` step 7: every run that writes the whole
   index prints `regenerated docs/features/README.md`, plus `— it was absent, rendered whole` when it was absent.
   Changing the one owner line beats rewording adopt and LAYER to *created*.
3. Spec: `feature-lifecycle` scenario at :650 and any prototype-line requirement.
4. Lint.

## Progress log

- step 2 — picked; ranked above TASK-387 because C1 renders a plausible wrong prototype state (silent wrong result), while TASK-387 leaves ambiguity and wasted ls-remote calls (key 1, severity)
- step 3 — verified: held — the hint is a list whose items open `**Built**`/`**Skipped**`, above the real line; status step 7's single-feature line says *created* while adopt step 1 and LAYER.md say *regenerated*, and all-features mode states no line
- step 3b — planned inline, not through the Plan subagent: 3 criteria, several files
- step 4 — layer: local
- step 5 — fix in feature/verbs/status.md (steps 2, 4, 7) and feature/verbs/pick.md gate C; prose, no test file; lint green
- step 6 — contrast drill: old text two readings + no line, new text `none yet` + exact line; fix-dependent = both drill questions; contract pins = skills-lint
- step 7 — respecced feature-lifecycle: the status requirement (prototype line, index report line), +1 scenario, single-feature scenario's Then
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

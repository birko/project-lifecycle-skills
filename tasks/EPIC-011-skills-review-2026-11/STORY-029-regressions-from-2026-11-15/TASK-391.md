---
id: TASK-391
parent: STORY-029
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-11-15
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [CR-1115-P2, CR-1115-W1, CR-1115-W2]
pr: null
github-issue: null
jira-key: null
picked-by: fix-next
---

# Three small defects: a section pointer in `domain`, check 10's line numbers after a fence, and the watcher's grep under pipefail

## Context

From the independent review (EPIC-011).
- **P2** `domain/SKILL.md:114` points at *"§ The bar"*; the heading is *"The bar is a conjunction — all three, or no
  record"*.
- **W1** `skills-lint.sh` check 10 reads through `strip_noise`, which drops fenced lines without printing a blank line,
  so awk's `NR` names the wrong line for any error after a fence. No spec has a fence today.
- **W2** `.github/workflows/openspec-watch.yml`: under `set -euo pipefail`, if every labelled tag has left
  `releases.tsv` (a release deleted or re-marked prerelease), the `grep -F -x -f` finding the last seen tag exits 1 and
  ends the job; and `sort -k2,2` on the date alone orders two same-day releases arbitrarily, so the cut after the last
  seen one can skip one.

## Acceptance criteria

- [x] The `domain` pointer names the heading
- [x] Check 10 reports the file's own line numbers, with a lint case that fails without the fix
- [x] The watcher survives a seen tag missing from the releases, and orders same-day releases deterministically
- [x] `bash .github/workflows/skills-lint.sh` passes

## Out of scope

- Findings filed under other tasks of EPIC-011
- Check 10 reports "every spec file is well formed" when its own awk pipeline fails — TASK-399

## Human test plan

N/A — the line numbers are pinned by a lint case; the watcher's two paths are dry-run locally as TASK-291's were

## Outcome

Three small defects, each fixed at its own site.
- **P2**: `domain/SKILL.md`'s *Supersede it* pointer named § *The bar*; it now names the heading in full.
- **W1**: lint check 10 read specs through `strip_noise`, which dropped fenced lines, so every line number after a
  fence was short by the fence's length. `strip_noise` now prints a blank line for each line it drops, so a caller's
  line count is the file's. Checks 2 and 3 share it and only grep its text, so blanks change nothing for them.
- **W2**: the OpenSpec watcher sorted releases on the date alone, so two same-day releases fell back to tag order
  (`v0.10` before `v0.9`), and the cut after the last seen tag could skip one silently. It now sorts on the full
  `published_at`, then the tag. When no seen tag remained among the releases, the `grep` finding the last one exited 1
  under `pipefail` and ended the job. It now files the newest only, as a first run does, and says why.

**Step 6 split.** Lint suite: 111/111 with the fix. The new case `[10] a line number after a fence is the file's own`
is the 1 fix-dependent case: against the old lint it reports `core.md:14` and fails. The other 110 are contract pins,
not evidence for this fix. Watcher, dry-run locally with a stub `gh`, as TASK-291 did:
| Path | Old | New |
|---|---|---|
| v0.9 and v0.10 on one day, v0.9 seen | `no new OpenSpec release` (v0.10 skipped) | files v0.10 |
| the seen tag withdrawn | job exits 1 | files the newest, with a line saying why |
| normal, v0.8 seen | — | files v0.9 then v0.10, in order |

**Judgement calls.**
- *Blank lines rather than a line map.* The stricter option, threading original line numbers through `strip_noise`'s
  output, would change all three callers. Blank lines keep its output a drop-in, and the callers already skip blanks.
- *Withdrawn seen tag → newest only*, not every release (floods the tracker) and not none (silently stops watching).
- *`skill-authoring-rules` not restamped.* Its requirement now states the line-number behaviour, but the area also
  carries TASK-384's unreviewed drift, which TASK-392 owns. A restamp here would mark that drift reviewed when nobody
  reviewed it.
- *AGENTS.md § Comments table re-measured* (nineteenth time) for the two lint scripts, with TASK-391's new comment
  named as not yet walked by a pair.

**Flagged, not fixed:** TASK-399 (P1). While fixing W1, a broken awk program made check 10 print *every spec file is
well formed*: its findings arrive through a process substitution whose exit status nothing reads.

## Implementation plan

_Populated by `/tasks plan TASK-391` — leave empty until then._

## Progress log

- step 2 — picked; ranked above TASK-397 because W2 is reached from external input (the upstream release feed: two same-day releases or a withdrawn one), while TASK-397 needs a story `Waits on` line that exists in no tree yet (key 2, reachability)
- step 3 — verified: held — `domain:114` names § The bar; check 10 reported `core.md:14` for line 17 after a 3-line fence; the old watcher skipped a same-day release and exited 1 on a withdrawn seen tag (both dry-run)
- step 3b — planned inline: 4 criteria, several files (plan in this log and the Outcome)
- step 4 — layer: local
- step 5 — fix in skills/domain/SKILL.md, .github/workflows/skills-lint.sh (strip_noise), .github/workflows/openspec-watch.yml; case in skills-lint-test.sh; suite 111/111 green
- step 6 — new case against old lint: fails (`:14`); fix-dependent = [10] a line number after a fence is the file's own; contract pins = the other 110; watcher dry-run old/new split as tabled
- step 7 — skill-authoring-rules check-10 requirement + 1 scenario, not restamped (TASK-392 owns the area's TASK-384 drift); openspec-watch.yml is on the map's ignore list
- step 8 — handed to /tasks close --unattended; outcome in status:, commit in git log

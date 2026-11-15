---
id: EPIC-011
# status — one of: planned, in-progress, done, cancelled
status: in-progress
created: 2026-11-15
owner: human
affects: []
# kind: omit for a normal epic; `review-intake` marks the epic a review pass was filed into
kind: review-intake
# source: review-intake epics only — the pass that produced the findings, plus where they came from ("security-review <date>", "code-review <PR>")
source: code-review (independent subagent) and cold drill (four cold reads, one cold /specs verify), 2026-11-15, over 248ad8d..2f099a9 — reports in %LOCALAPPDATA%/Temp/drev/<regen|close|adopt|layer|verify>/report.md and the subagent's hand-back, copied into each task
# accepted-divergence: ["DV<x> <date> — <reason>"] — a roadmap rule this epic trips on purpose; see roadmap § Accepted divergences
---

# Skills review 2026-11

## Area of concern

**One pass, 2026-11-15, after about 25 tasks closed in one day with only the author's own inline close gates.** The
owner asked for a review. Three parts ran over the diff `248ad8d..2f099a9` (`skills/`, `AGENTS.md`, `.github/`,
`docs/architecture.md`):
- **An independent code-review subagent**, given the diff and the rulebook and none of the author's conclusions: 11
  findings (0 high, 5 medium, 6 low).
- **Four cold reads** (`claude -p --disable-slash-commands`, each cwd holding only a copy of `skills/` and a brief; each
  report says no skills were loaded) of `specs` `regen`, `tasks` `close`, `adopt-project`, and `new-project` with
  `LAYER.md`: 14, about 24, 18 and 19 points.
- **A cold `/specs verify`** on a clone: 2 specs stale.

Spot-checked at intake against the files: the subagent's S1, S2 and S4, the LAYER "two rows" sentence and the
template hint behind C1 all hold as written. **STORY-029** holds what today's own changes introduced or left behind
(regressions and stale siblings); **STORY-030** holds what the cold reads found in text that predates today, grouped
one task per file.

### Findings dropped at intake

- The `regen` reader's note that *"the Workflow tool needs the user's opt-in"* for `--all`'s fan-out: a property of this
  harness, not of the skill text, which already runs the reviews serially and works without the fan-out.

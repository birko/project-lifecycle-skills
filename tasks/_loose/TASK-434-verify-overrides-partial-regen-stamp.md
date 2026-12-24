---
id: TASK-434
parent: null
feature: null
# status — one of: todo, in-progress, verify (code done, sign-off pending), done, cancelled
status: done
# blocked: <reason> — set by /tasks block, never by hand; status stays as it is; /tasks unblock removes it
priority: P2
# assignee — one of: agent (default), unassigned, human, or an installed agent type's name; ai is read as agent, never written
assignee: agent
created: 2026-12-24
# depends-on: task or story ids this task waits for — see the tasks skill's slicing.md § Where the edges live
depends-on: []
blocks: []
# findings: ids this task remediates — from a review/audit/harvest/drill pass, or from ordinary
# field use with no pass behind it at all. Prefixes: see /tasks intake
findings: [FIELD-032]
pr: null
github-issue: null
jira-key: null
---

# `/specs verify` reads a partial regen as fresh, because the spec's own commit overrides the stamp it kept on purpose

## Context

Field report from Birko.Framework (its TASK-1134 / TASK-1136, 2026-12-23 spec regen). A partial regen of
`views-and-aggregation` (Birko TASK-917, 2026-11-15) re-read two requirements and deliberately left `generated-at` at
the last full harvest (`22cd73f`), so the area would stay stale. `verify` anchors on the later of `generated-at` and
the spec's own last commit (§ *The stamp predates its own spec*), so the partial regen's own commit became the anchor
and the area read fresh while 94 commits touching 46 of its sources went unharvested for five weeks. Kept requirements
contradicted the code.

Nothing in the skill names a partial regen, so nothing could tell `verify` that a commit was one.

## Acceptance criteria

- [x] A partial regen has a declared way to stay stale: a frontmatter marker (`harvest: partial`) that `regen` writes
      when it re-reads only part of an area and removes on a full harvest, recorded in SKILL.md's spec format, the
      spec template and regen's write step
- [x] `verify` anchors on `generated-at` alone for a spec carrying the marker, and says so in its output
- [x] Siblings that compute staleness (`roadmap` DV7, `show`) follow `verify`'s definition and need no own change, or
      are fixed in the same change
- [x] Checked on Birko.Framework: with the marker, `views-and-aggregation` reports stale until its full regen

## Outcome (2026-12-24)

**Fix:** a declared marker, `harvest: partial`, for a spec changed by anything short of a full harvest while sources it
did not read had changed. `verify` step 3 anchors such a spec on `generated-at` alone and tags it `(partial harvest)`;
a full `regen` (step 5d) drops the key. Recorded in SKILL.md § Spec format (when to write it, and when a respec needs
none: exactly the change just made, on an area fresh before it) and in the spec template.

**Siblings:** `roadmap` step 2b reads the frontmatter and defers to verify's definition; its field list now names
`harvest`. `show` runs verify's check, so it follows. `fix-next` step 7 and `tasks close` step 11 run a full regen and
need nothing.

**Checked on Birko.Framework** (`views-and-aggregation`, last full harvest `22cd73f`, a partial respec committed in
`debbba24`): anchored on the spec's own commit, verify saw 4 changed sources; with the marker, anchored on the stamp, it
sees 44, the drift the partial respec never read. Birko TASK-1134 then runs the full regen that removes the marker.

**Rejected:** comparing a spec commit's body against its stamp to detect a partial write mechanically: verify's own
section on the anchor's sharp edge already prices that machinery as not worth it, and a declaration is what the rest of
the set reads.

## Human test plan

1. In a repo with a spec map, add `harvest: partial` to one spec whose sources changed since its `generated-at`,
   commit it, and run `/specs verify`: the area is stale and marked partial.
2. Remove the marker in a full `/specs regen <area>` and commit: the area reads fresh.

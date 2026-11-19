# /feature prototype — build an interactive prototype for stakeholders

Produce something a project manager or end user can look at and react to, so decisions get made against a concrete artifact instead of a description.

## Steps

1. **Locate the feature** — `docs/features/FEATURE-NNN-slug/`. Read `idea.md` + `decisions.md` so the prototype reflects the proposed/approved decisions.

   **`--skip "<reason>"` — record a deliberate skip instead of building.** This verb owns the prototype decision both
   ways. Write the `## Prototype` line as `Skipped — <reason>`, run step 4d, and stop: no form question, no artifact.
   With `--skip` and no reason, put this question:

   > **Why skip the prototype for FEATURE-NNN? One line: it becomes the `Skipped — <reason>` line.**

   **No answer, or nobody to ask:** write nothing, and report `prototype skip not recorded — no reason given; the line
   still reads <its current value>`. A skip with no reason is the unrecorded choice the line exists to prevent.

2. **Decide the form (per-feature — ask each time):** use `AskUserQuestion` with these options unless the user already named one:

   | Form | The question it answers | Produces | Best when |
   |------|------|----------|-----------|
   | **HTML mockup** | *what should this look like?* | self-contained `prototype.html` (clickable, opens in a browser) | UI/UX feature; stakeholder needs to *see and click* a flow |
   | **Markdown wireframe** | *what should this look like?* | `prototype.md` (ASCII/markdown wireframes + user-flow narrative) | layout/flow can be conveyed in text; fastest; diff-friendly |
   | **Code spike** | *can this be built?* | a throwaway/feature-flagged branch in the real app | the risk is technical feasibility, not look-and-feel; stakeholder runs the real app |
   | **State-model playground** | *does this state model feel right?* | one self-contained `prototype-states.html` that drives the proposed states and transitions | the feature adds or changes states (statuses, a workflow, a lifecycle); the risk is a transition nobody thought through, which neither a picture nor prose shows |

3. **Build it:**
   - **HTML mockup** — write `prototype.html` in the feature folder. Self-contained (inline CSS/JS, no build step). If the project ships a component library / design system (check `CLAUDE.md § Conventions → UI/UX`; a team may also install a component-catalogue skill), use its components so the mockup matches the real design language; otherwise plain semantic HTML. Make the key interactions clickable; stub data is fine. Add a banner noting "PROTOTYPE — not wired to real data."
   - **HTML mockup and markdown wireframe: check the flow against the [UX baseline](../../verify-conventions/ux-baseline.md) before showing it.** A prototype is where a confirm dialog, an empty field or a pre-ticked box turns into the default nobody chose, because the stakeholder reacts to what is on screen and not to what is missing. A rule the project recorded wins over the baseline. Where a row applies and the right answer is not obvious, for example undo or confirm on an action whose reversibility is unknown, show it as a choice in the prototype and handle it as step 4 says.
   - **Markdown wireframe** — write `prototype.md`: one wireframe block per screen/state, plus a numbered user-flow walkthrough and the edge cases the stakeholder should weigh in on.
   - **Code spike** — create a branch (`spike/feature-NNN-slug`), keep it behind a flag, do the minimum to demonstrate. Record the branch name in the feature folder (a short `prototype.md` pointing at it) — don't merge it.
   - **State-model playground** — write `prototype-states.html` in the feature folder. It must be a **single file that opens in a browser with nothing installed**: inline CSS/JS, no build step, no server, no framework download. That is a constraint, not a style: the output is the reaction of someone who cannot run the code, so a playground that needs a dev environment never reaches the person whose answer is the whole point. **Publish it** when this session's tool list includes a tool that publishes an HTML page as a link only the user can see — decided from the tools this session actually has, never from the runtime's name — keep it private, and send the user the link; sharing it further is the user's act. No such tool, or a publish that fails or cannot be kept private, is the same as no publishing: the file in the feature folder is the output, and the report says where it is ([[improve-architecture]] § *Delivery* states the same check). It carries **both** of these, because each finds what the other cannot:
     - **Free play:** the current state shown plainly, one control per transition from it (unavailable ones visible but disabled, with the reason), and a reset. It finds the case the author did not think of.
     - **Guided walkthroughs**, one tab each: a named scenario that steps the model through a case that is hard to reason about on paper, ending with a question to the stakeholder (*"Should this be allowed from here?"*). They cover the cases the author knows are hard.

     **Pick walkthrough cases for difficulty, never to demo the happy path.** Candidates:

     | Case | Why it is hard on paper |
     |---|---|
     | A transition from a state people rarely reach (an error, a hold, an edge) | nobody walks it in a spec review |
     | Going back: undo, reopen, cancel mid-way | reverse paths are where models quietly lose data |
     | Two actors acting on one item | each path is fine alone; the interleaving is not |
     | A container whose children change state (a parent's status versus its children's) | rollup rules are invisible until one contradicts |
     | A terminal state, and what may still happen after it | "done" that can be undone is a design choice someone must make |

     Draw them from the decisions being tested: each walkthrough names the decision row it exercises. Label the page "PROTOTYPE — a model of the proposed states, not the product."

4. **Tie prototype choices back to decisions** — if building the prototype surfaced a new branch or made one obviously wrong, add/flag it in `decisions.md` (state stays `proposed`; note it in the History log). The prototype is itself a decision-discovery tool.
   **Every form a stakeholder drives opens by saying what is asked of them**, before any content: what it
   models, what to do with it (a few numbered steps), and what answer is wanted, including what is *not*
   being judged (looks, wording). A prototype without that is explored and not answered. Measured on the
   first state-model playground: a reader who opened it asked what they were supposed to do with it.
   **The output of every form is the stakeholder's reaction, not the file.** Record each reaction where
   decisions go: a History line in `decisions.md` naming the row it bears on, quoting the reaction, and
   saying which form produced it. A reaction left in a chat or on the prototype is lost when the prototype
   is deleted, which it will be.

4b. **Update the `## Prototype` line in `idea.md`** — this verb *is* the prototype decision, so
   record it: find the line by [status](status.md) step 4's rule, and rewrite it, as a plain paragraph, to `Built — <relative link to prototype.html / prototype.md / the
   spike branch name>`, in the one format every writer uses (label, ` — `, detail, no emphasis). (For a regenerated v2, point at the latest and keep the prior per step's
   edge case.) Whether you prototype is an explicit, recorded choice — leaving the line at its
   template placeholder after building one makes an absent line read as an omission, not a
   decision. A deliberate skip is recorded by this verb too, with `--skip "<reason>"` (step 1).

4c. **Update this feature's row in the index** — chain `/feature status FEATURE-NNN` (single-feature mode), which
   writes the row's Prototype link and the phase it computes. Never set the Phase column by hand: phase is derived by
   `status`, and a feature with approved decisions beside a built prototype is not `prototyping` by its rules. The
   index must still never show `Prototype: —` for a feature whose prototype exists, and the chain is what guarantees
   it.

4d. **On `--skip`**, the same chain as 4c, after the line is written, then step 4e, then print
   `prototype skipped for FEATURE-NNN — recorded: Skipped — <reason>` and, on its own line, step 4e's outcome (the
   commit, the pushed `record/FEATURE-NNN` branch, or every file left uncommitted, by path), and stop. Step 5 does not run: there is no
   artifact to show or react to.

4e. **Commit what this run wrote.** Left uncommitted, a prototype and its recorded line sit in a dirty tree no step
   owns, and `/feature decide`, which commits only its own writes, leaves them behind. The files are the ones this
   run wrote: the artifact in the feature folder (`prototype.html`, `prototype.md`, `prototype-states.html`, or the
   spike's pointer note), `idea.md` for the `## Prototype` line, `decisions.md` when step 4 added History lines or
   `proposed` rows, and `status.md` and `docs/features/README.md` from the status chain. A spike's own commits stay on
   its `spike/` branch; this step commits none of them.
   - **Git repo, no upstream** (`git rev-parse --abbrev-ref <default>@{upstream}` fails, **or** the project declares `integration: single-branch`, [[tasks]] `close` step 10, `<default>` as [[tasks]]
     § *The default branch is derived* defines it) → first `git add -- <each written file git does not track yet>`
     (the artifact, and `status.md` on a first run), since `--only` refuses a path git has never seen, then
     `git commit --only -m "chore: prototype FEATURE-NNN" -- <the files written>`. The
     subject does not lead with a task id, so [[specs]] attributes no behaviour to it: a prototype changes no product
     code. No `Co-Authored-By:` trailer.
   - **With an upstream** (as [[tasks]] `close` step 10 defines it: a remote **and** `integration: pr-per-task`) → the same files on `record/FEATURE-NNN`, by the record-branch rule in [[tasks]] `close`
     § *Closing a STORY / EPIC* step 5, with the subject above. It is the branch [decide](decide.md) and
     [review](review.md) use, on purpose: all three write `decisions.md`, so they must not race, and that rule stops
     the second with `record/FEATURE-NNN exists, land it first`.
   - **No git** → commit nothing, and step 5 names each file as uncommitted.
   - **Nothing else in the working tree is committed.**

5. **Confirm + next step:**
   - Name step 4e's commit, the `record/FEATURE-NNN` branch it pushed, or every file left uncommitted, by path.
   - HTML: "Open `docs/features/FEATURE-NNN-slug/prototype.html` in a browser and demo it."
   - "After the stakeholder reacts, stamp verdicts with `/feature decide FEATURE-NNN`."

## Throwaway discipline — all four forms

**A prototype answers its question and is then deleted.** Do not architect it, do not polish it, do not
wire it into the product. A prototype that survives becomes a second implementation nobody maintains,
and it goes on answering a question that has since been decided differently.

- **When:** once `/feature decide` has stamped every row the prototype was built to test. Delete it in
  that change: remove `prototype.html` / `prototype.md` / `prototype-states.html`, and delete the spike
  branch (`git branch -d`, and the remote copy if one was pushed).
- **What remains:** the reactions in `decisions.md` (step 4), any snippet admitted under
  [decide.md](decide.md)'s prototype-derived exception, and the recorded line in `idea.md`,
  rewritten to `Built, then deleted — answered D<n>, D<m>; last version at <commit>` (the one format, no emphasis). Git history
  still holds the file for anyone who needs it; nothing in the repo links to it.
- **A copy shared with a stakeholder cannot be recalled.** A sent file or a published page is dead from
  the deletion on: no updates, and not a source for anything. Unpublish it if the runtime allows; if not,
  say so in the History line, so a later reaction to that stale copy is recognised as stale.
- **Re-prototyping after deletion** builds a new artifact from the current decisions. It is never a
  restore of the old one, which answered a different set.

## Edge cases

- **Re-prototype after a `changed` decision** — fine to regenerate; keep the previous artifact if the stakeholder wants to compare (`prototype-v2.html`), and note it in the History log.
- **No browser available to the stakeholder** — steer toward markdown wireframe.
- **Don't gold-plate** — a prototype exists to provoke decisions, not to be production code. Stub freely; label clearly.

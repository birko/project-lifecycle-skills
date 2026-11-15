#!/usr/bin/env bash
# skills-lint-test — regression tests for skills-lint.sh, the repo's only gate (AGENTS.md § Testing).
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
LINT="$(pwd)/.github/workflows/skills-lint.sh"

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
pass=0; fail=0

# Check 6 (install roots) reads $HOME by default. Point it at nothing so every case below is
# hermetic: a suite whose result depends on which skills the developer happens to have installed
# is not a test. The install-root cases override these per case.
export CLAUDE_SKILLS_ROOT="$WORK/no-such-root" PI_SKILLS_ROOT="$WORK/no-such-root"
bt='`'

build() { # $1 = target dir — a minimal, valid two-tree repo
  rm -rf "$1"; mkdir -p "$1/.github/workflows" "$1/skills/alpha/verbs" "$1/skills/beta" "$1/skills-pi/gamma"
  cp "$LINT" "$1/.github/workflows/"
  printf -- '---\nname: alpha\ndescription: d\n---\n\nSee [go](verbs/go.md) and [[beta]] and [[gamma]].\n' > "$1/skills/alpha/SKILL.md"
  printf -- '# go\n\nSee [back](../SKILL.md).\n' > "$1/skills/alpha/verbs/go.md"
  printf -- '# companion\n\nSee [back](SKILL.md).\n' > "$1/skills/alpha/companion.md"
  printf -- '---\nname: beta\ndescription: d\n---\n\nBeta.\n' > "$1/skills/beta/SKILL.md"
  printf -- '---\nname: gamma\ndescription: d\n---\n\nGamma.\n' > "$1/skills-pi/gamma/SKILL.md"
}

case_is() { # name, expected(0|1), mutation function name
  local name="$1" want="$2" mut="$3" d="$WORK/case"
  build "$d"; "$mut" "$d"
  ( cd "$d" && bash .github/workflows/skills-lint.sh >/dev/null 2>&1 ); local got=$?
  [ "$got" -ne 0 ] && got=1
  if [ "$got" = "$want" ]; then printf '  ok    %s\n' "$name"; pass=$((pass+1))
  else printf '  FAIL  %s (exit %s, wanted %s)\n' "$name" "$got" "$want"; fail=$((fail+1)); fi
}

mk_link() { # $1 = link, $2 = existing target dir. A symlink on POSIX; a junction on Windows.
  ln -s "$2" "$1" 2>/dev/null
  [ -L "$1" ] && return 0
  # `ln -s` copied instead of linking: fall back to install.ps1's junction (why, and the order: AGENTS.md § Testing).
  rm -rf "$1"
  command -v cygpath >/dev/null 2>&1 || return 1
  powershell -NoProfile -Command "New-Item -ItemType Junction -Path '$(cygpath -w "$1")' -Target '$(cygpath -w "$2")' | Out-Null" >/dev/null 2>&1
  [ -L "$1" ]
}

# Check 6 is advisory, so these assert on its output, not the exit code: AGENTS.md § Testing.
roots_run() { # $1 = fixture dir; echoes the lint's combined output
  ( cd "$1" && CLAUDE_SKILLS_ROOT="$1/roots/claude" PI_SKILLS_ROOT="$1/roots/pi" bash .github/workflows/skills-lint.sh 2>&1 )
}
case_says() { # name, mutation, substring that MUST appear
  local name="$1" mut="$2" pat="$3" d="$WORK/case" out rc
  build "$d"; "$mut" "$d"
  out=$(roots_run "$d"); rc=$?
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -qF -- "$pat"; then
    printf '  ok    %s\n' "$name"; pass=$((pass+1))
  else
    printf '  FAIL  %s (exit %s; wanted output to contain: %s)\n' "$name" "$rc" "$pat"; fail=$((fail+1))
  fi
}
case_silent() { # name, mutation, substring that must NOT appear
  local name="$1" mut="$2" pat="$3" d="$WORK/case" out rc
  build "$d"; "$mut" "$d"
  out=$(roots_run "$d"); rc=$?
  # Require check 6 to have RUN before trusting the absence (why: AGENTS.md § Testing).
  if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -qF -- '== 6. install roots' && ! printf '%s' "$out" | grep -qF -- "$pat"; then
    printf '  ok    %s\n' "$name"; pass=$((pass+1))
  else
    printf '  FAIL  %s (exit %s; wanted check 6 to run and output NOT to contain: %s)\n' "$name" "$rc" "$pat"; fail=$((fail+1))
  fi
}

case_fails_saying() { # name, mutation, substring that MUST appear on a FAILING run
  local name="$1" mut="$2" pat="$3" d="$WORK/case" out rc
  build "$d"; "$mut" "$d"
  out=$( cd "$d" && bash .github/workflows/skills-lint.sh 2>&1 ); rc=$?
  # Both halves matter: a check that fails with the wrong message sends the reader to the wrong file,
  # and a check that prints the right message while exiting 0 is not a gate.
  if [ "$rc" -ne 0 ] && printf '%s' "$out" | grep -qF -- "$pat"; then
    printf '  ok    %s
' "$name"; pass=$((pass+1))
  else
    printf '  FAIL  %s (exit %s; wanted non-zero AND output to contain: %s)
' "$name" "$rc" "$pat"; fail=$((fail+1))
  fi
}

m_noop()      { :; }
# check 1 — description as YAML (TASK-190). Each fails a real YAML parser; the quoted one must not.
desc_is()     { printf -- '---\nname: beta\ndescription: %s\n---\n\nBeta.\n' "$2" > "$1/skills/beta/SKILL.md"; }
m_desccolon() { desc_is "$1" 'Do a thing: then another'; }
m_deschash()  { desc_is "$1" 'Review PR #N'; }
m_desclong()  { desc_is "$1" "$(printf '%01025d' 0)"; }
m_nameshape() { mv "$1/skills/beta" "$1/skills/Beta_2"; sed -i 's/^name: beta/name: Beta_2/' "$1/skills/Beta_2/SKILL.md"; sed -i 's/\[\[beta\]\]/[[Beta_2]]/' "$1/skills/alpha/SKILL.md"; }
m_namedash()  { mv "$1/skills/beta" "$1/skills/be--ta"; sed -i 's/^name: beta/name: be--ta/' "$1/skills/be--ta/SKILL.md"; sed -i 's/\[\[beta\]\]/[[be--ta]]/' "$1/skills/alpha/SKILL.md"; }
m_nametwice() { mkdir -p "$1/skills-pi/beta"; cp "$1/skills/beta/SKILL.md" "$1/skills-pi/beta/"; }
m_descquote() { desc_is "$1" '"Do a thing: then #N"'; }
# TASK-278: each of these parses to nothing, to a non-string, or to an error in pi's yaml package.
m_descempty() { desc_is "$1" ''; }
m_descqempty(){ desc_is "$1" '""'; }
m_desctilde() { desc_is "$1" '~'; }
m_descend()   { desc_is "$1" 'Use when:'; }
m_descstar()  { desc_is "$1" '*Review* the diff'; }
m_descbrack() { desc_is "$1" '[draft] Review the diff'; }
m_descat()    { desc_is "$1" '@mention a reviewer'; }
m_descdash()  { desc_is "$1" '- Review the diff'; }
m_descamp()   { desc_is "$1" '&staging Review the diff'; }
m_descbar()   { desc_is "$1" '|x'; }
m_descbool()  { desc_is "$1" 'true'; }
m_descnum()   { desc_is "$1" '42'; }
# These must still pass: a hyphenated first word, a block scalar, and a value continued on indented lines.
m_descdashw() { desc_is "$1" '-v flags'; }
m_descblock() { printf -- '---\nname: beta\ndescription: >-\n  Review the diff: all of it\n---\n\nBeta.\n' > "$1/skills/beta/SKILL.md"; }
m_desccont()  { printf -- '---\nname: beta\ndescription:\n  Review the diff\n---\n\nBeta.\n' > "$1/skills/beta/SKILL.md"; }
# check 4 — cross-skill flags. alpha's router tells you to run beta's verb with a flag; the pair of
# mutations is the point: the first must fail, the second must not, or the check is either blind or
# indiscriminate.
m_flagbad()   { printf -- '
Run `/beta go --nosuch` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
m_flagok()    { printf -- '
Run `/beta go --real` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
# A receiver declaring its flags in a TABLE, not bullets: pins check 4's whole-file read (why: the
# check-4 header in skills-lint.sh).
m_flagtable() { printf -- '
Run `/beta go --tabled` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

| Invocation | Purpose |
|---|---|
| `/beta go --tabled` | a thing |
' > "$1/skills/beta/verbs/go.md"; }
# A flag whose name is a PREFIX of a declared one must NOT pass. `grep -qF` matched --unattend
# inside --unattended, so a truncated flag shipped green on the repo's only gate.
m_flagprefix(){ printf -- '
Run `/beta go --unattend` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--unattended` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
# The two below — an ARGUMENT between the verb and its flag: an id, a placeholder or a subcommand
# before the flag hides the whole invocation from a check matching only `/skill verb --flag`
# (TASK-108). EVIDENCE: the first fails only while the pattern admits an argument before the flag.
m_flagargbad(){ printf -- '
Run `/beta go <target> --nosuch` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
m_flagargok() { printf -- '
Run `/beta go <target> --real` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
# A SECOND flag on the same invocation: `grep -o` ends the match at the first flag, so the second
# goes unchecked. EVIDENCE: fails only while every flag on the match is checked. The first flag must
# be a DECLARED one — only then does a first-flag-only match find the receiver, check `--real`, pass,
# and never reach `--nosuch`.
m_flagsecond(){ printf -- '
Run `/beta go --real VALUE --nosuch` when done.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
# PROSE read as an invocation — the false positive the widening must not introduce (why it outweighs
# the gap: TASK-108). EVIDENCE: passes only while ARG_RE rejects a bare lowercase word. UNBACKTICKED and several lowercase words, both deliberate — backticks make the argument
# repetition unreachable, and the case could then not fail under ANY widening.
m_flagprose() { printf -- '
The /beta go step runs before the --nosuch cleanup in your log.
' >> "$1/skills/alpha/SKILL.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
# The two below — COVERAGE this check already has, against the two easy ways to lose it: skipping
# templates/ (as check 3 does) and filtering to *.md. PIN, not evidence: no defect added them; each
# fails only if one of those two is done. Both guard something real:
# new-project/templates/CLAUDE.seed.md carries `/tasks pick --feature` and SHIPS to consumers, and
# skills/ holds README.md.tmpl files a *.md filter would silently drop.
m_flagtemplatereal(){ mkdir -p "$1/skills/alpha/templates"
                printf -- '# seed

Run `/beta go --nosuch` in the new project.
' > "$1/skills/alpha/templates/seed.md"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
m_flagtmplext(){ mkdir -p "$1/skills/alpha/templates"
                printf -- '# seed

Run `/beta go --nosuch` here.
' > "$1/skills/alpha/templates/README.md.tmpl"
                mkdir -p "$1/skills/beta/verbs"
                printf -- '# go

- `--real` does a thing.
' > "$1/skills/beta/verbs/go.md"; }
m_flagforeign() { printf -- '
Run `/usr/bin/thing go --whatever` first.
' >> "$1/skills/alpha/SKILL.md"; }
m_miscased()  { printf '\nSee [[Beta]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_underscore(){ printf '\nSee [[jira_task]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_bogus()     { printf '\nSee [[no-such-skill]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_mismatch()  { sed -i 's/^name: beta/name: not-beta/' "$1/skills/beta/SKILL.md"; }
m_fencename() { printf -- '---\ndescription: d\n---\n\n%s%s%syaml\nname: beta\n%s%s%s\n' "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" > "$1/skills/beta/SKILL.md"; }
m_nodesc()    { printf -- '---\nname: beta\n---\n\nx\n' > "$1/skills/beta/SKILL.md"; }
m_noskill()   { mkdir "$1/skills/orphan"; }
m_badlink()   { printf '\nSee [x](nope.md).\n' >> "$1/skills/alpha/companion.md"; }
m_notree()    { rm -rf "$1/skills-pi"; }
m_titled()    { printf '\nSee [x](SKILL.md "The title").\n' >> "$1/skills/alpha/companion.md"; }
m_anchor()    { printf '\nSee [x](SKILL.md#a-section).\n' >> "$1/skills/alpha/companion.md"; }
m_fencelink() { printf '\n%s%s%smarkdown\nSee [[my-new-skill]].\n%s%s%s\n' "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" >> "$1/skills/alpha/SKILL.md"; }
m_codespan()  { printf '\nWrite %s[label](example-path.md)%s like so.\n' "$bt" "$bt" >> "$1/skills/alpha/companion.md"; }
m_nested()    { printf '\n%s%s%s%smd\n%s%s%s\nSee [x](inside.md) and [[nope-skill]].\n%s%s%s\n%s%s%s%s\n' "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" >> "$1/skills/alpha/companion.md"; }
m_template()  { mkdir -p "$1/skills/alpha/templates"; printf '# seed\n\nSee [t](tasks/README.md).\n' > "$1/skills/alpha/templates/seed.md"; }

printf 'A clean fixture must pass\n'
case_is "[all] clean fixture"                    0 m_noop
# --- check 7: id patterns survive CRLF (TASK-206: a bare `$` found 35 of 75 ids on a mixed-ending tree) ---
m_idbare()  { printf '\nLocate it: Grep %s^id: TASK-NNN$%s.\n' "$bt" "$bt" >> "$1/skills/alpha/SKILL.md"; }
m_idquote() { printf '\nRun git grep -E "^id: (EPIC|TASK)-[0-9]+$" over the branches.\n' >> "$1/skills/alpha/SKILL.md"; }
m_idok()    { printf '\nLocate it: Grep %s^id: TASK-NNN[[:space:]]*$%s.\n' "$bt" "$bt" >> "$1/skills/alpha/SKILL.md"; }
case_fails_saying "[7] bare \$ id pattern in backticks"  m_idbare  "ends in a bare"
case_fails_saying "[7] bare \$ id pattern in quotes"     m_idquote "ends in a bare"
case_is "[7] CRLF-tolerant id pattern"            0 m_idok
case_fails_saying "[7] bare \$ id pattern ends the run FAILED" m_idbare "skills-lint: FAILED"
printf 'Broken input must fail\n'
case_is "[2] mis-cased wikilink"               1 m_miscased
case_is "[2] underscore wikilink"              1 m_underscore
case_is "[2] unknown wikilink"                 1 m_bogus
case_is "[1] name does not match folder"       1 m_mismatch
case_is "[1] name only inside a fenced block"  1 m_fencename
case_is "[1] missing description"              1 m_nodesc
case_is "[1] unquoted description with ': '"   1 m_desccolon
case_is "[1] unquoted description with ' #'"   1 m_deschash
case_is "[1] description over 1024 chars"      1 m_desclong
case_is "[1] quoted description with ': ' #"   0 m_descquote
case_is "[1] empty description"                1 m_descempty
case_is "[1] quoted empty description"         1 m_descqempty
case_is "[1] description '~'"                  1 m_desctilde
case_is "[1] description ending in ':'"        1 m_descend
case_is "[1] description starting with '*'"    1 m_descstar
case_is "[1] description starting with '['"    1 m_descbrack
case_is "[1] description starting with '@'"    1 m_descat
case_is "[1] description starting with '- '"   1 m_descdash
case_is "[1] description starting with '&'"    1 m_descamp
case_is "[1] description '|x'"                 1 m_descbar
case_is "[1] description 'true'"               1 m_descbool
case_is "[1] description '42'"                 1 m_descnum
case_is "[1] description starting '-v'"        0 m_descdashw
case_is "[1] block-scalar description"         0 m_descblock
case_is "[1] description on indented lines"    0 m_desccont
case_is "[1] name with uppercase/underscore"   1 m_nameshape
case_is "[1] name with a doubled hyphen"       1 m_namedash
case_is "[1] same name in both trees"          1 m_nametwice
case_is "[1] skill folder with no SKILL.md"    1 m_noskill
case_is "[3] broken link in a companion doc"   1 m_badlink
case_fails_saying "[pre] a whole skill tree is missing" m_notree "the lint would pass vacuously"

printf 'Check 4 — cross-skill flags
'
case_is   "[4] flag not declared in receiving verb"  1 m_flagbad
case_is   "[4] flag declared in receiving verb"      0 m_flagok
case_is   "[4] receiver declares flags in a table"   0 m_flagtable
case_is   "[4] flag aimed at a non-skill path"       0 m_flagforeign
case_is   "[4] flag is a prefix of a declared flag"  1 m_flagprefix
case_is   "[4] arg between verb and flag, undeclared" 1 m_flagargbad
case_is   "[4] arg between verb and flag, declared"   0 m_flagargok
case_is   "[4] second flag on one invocation"         1 m_flagsecond
case_is   "[4] prose between verb and distant flag"   0 m_flagprose
case_is   "[4] template naming a real skill is checked" 1 m_flagtemplatereal
case_is   "[4] invocation in a non-.md template file"  1 m_flagtmplext

printf 'Legitimate content must not false-positive\n'
case_is "[3] link with a title"                0 m_titled
case_is "[3] link with an anchor"              0 m_anchor
case_is "[2] wikilink inside a fence"          0 m_fencelink
case_is "[3] link inside an inline code span"  0 m_codespan
case_is "[2,3] nested fences"                    0 m_nested
case_is "[3] link inside templates/"           0 m_template

m_regexlink() { printf '\nSee [[al.ha]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_unbalanced(){ printf '\n%s%s%s\nSee [[definitely-not-a-skill]] and [x](nope.md).\n' "$bt" "$bt" "$bt" >> "$1/skills/alpha/companion.md"; }
m_aliasbad()  { printf '\nSee [[no-such-skill|display text]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_aliasok()   { printf '\nSee [[beta|the beta skill]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_dblspan()   { printf '\nWrite %s%s[[no-such-skill]]%s%s to show a literal link.\n' "$bt" "$bt" "$bt" "$bt" >> "$1/skills/alpha/companion.md"; }
m_tilde()     { printf '\n~~~markdown\nSee [[no-such-thing]].\n~~~\n' >> "$1/skills/alpha/companion.md"; }
m_rootrel()   { printf '\nSee [x](/skills/beta/SKILL.md).\n' >> "$1/skills/alpha/companion.md"; }
m_miscasefil(){ printf '\nSee [x](SKILL.MD).\n' >> "$1/skills/alpha/companion.md"; }
m_sentinel()  { printf 'x' > "$1/.lint-fail"; }

printf 'Regressions from the second review pass\n'
case_is "[2] wikilink with a regex metachar"   1 m_regexlink
case_is "[2] unbalanced code fence"            1 m_unbalanced
case_is "[2] aliased link to a missing skill"  1 m_aliasbad
case_is "[3] mis-cased file link"              1 m_miscasefil
case_is "[2] aliased link to a real skill"     0 m_aliasok
case_is "[2] double-backtick code span"        0 m_dblspan
case_is "[2] tilde fence"                      0 m_tilde
case_is "[3] root-relative link"               0 m_rootrel
case_is "[all] stale .lint-fail in the repo"     0 m_sentinel


# --- check 5: universal-conventions copies ---
# Why two copies: AGENTS.md § "Where the same prose must exist in two files". These cases pin the
# five states the check must tell apart. The bare fixture has neither file, which is itself one of
# the five.
UNIV_REL=skills/new-project/templates/CONVENTIONS-universal.md
mk_rule_block() { # $1 = file, $2 = body line
  printf -- '<!-- comment-rule:start -->\n### Comments\n\n%s\n<!-- comment-rule:end -->\n' "$2" >> "$1"
}
mk_new_project() { # the template lives inside a skill, so that skill must be valid or check 1 fires
  mkdir -p "$1/skills/new-project/templates"
  printf -- '---
name: new-project
description: d
---

Scaffolder.
' > "$1/skills/new-project/SKILL.md"
}
u_pair()        { mk_new_project "$1"
                  mk_rule_block "$1/$UNIV_REL" 'Write the comment the code cannot carry.'
                  printf -- '# guide\n\n## Conventions\n\n' > "$1/AGENTS.md"
                  mk_rule_block "$1/AGENTS.md" 'Write the comment the code cannot carry.'; }
u_drifted()     { u_pair "$1"
                  # A small wording drift must still fail: AGENTS.md § Code structure & patterns.
                  sed -i 's/cannot carry\./cannot carry, and nothing else./' "$1/AGENTS.md"; }
u_no_agents()   { mk_new_project "$1"
                  mk_rule_block "$1/$UNIV_REL" 'Write the comment the code cannot carry.'; }
u_no_template() { printf -- '# guide\n\n## Conventions\n\n' > "$1/AGENTS.md"
                  mk_rule_block "$1/AGENTS.md" 'Write the comment the code cannot carry.'; }

case_is   "[5] identical rule blocks pass"              0 u_pair
case_is   "[5] one word of drift fails"                 1 u_drifted
case_is   "[5] template has the block, AGENTS.md does not" 1 u_no_agents
case_is   "[5] AGENTS.md has the block, template does not" 1 u_no_template
# Naming the missing side is the point (AGENTS.md § "Where the same prose must exist in two files").
case_fails_saying "[5] missing AGENTS.md side is named"    u_no_agents   "AGENTS.md does not"
case_fails_saying "[5] missing template side is named"     u_no_template "consumers would receive nothing"
case_fails_saying "[5] drift names both files"             u_drifted     "differs between AGENTS.md"
# A repo with neither file must pass — but VISIBLY, so assert the message, not only the exit code
# (the vacuous pass `case_silent` guards against).
case_says "[5] no pair present says so rather than passing in silence" m_noop "nothing to compare"
# A file that DOCUMENTS the convention mentions the marker in prose above the block it describes.
# Matching the marker as a substring starts the capture there and reports two identical copies as
# differing.
u_prose_mention() { u_pair "$1"
                    printf -- 'Prose about `%s` and `%s` markers, above the block.

'                       '<!-- comment-rule:start -->' '<!-- comment-rule:end -->' > "$1/tmp.md"
                    cat "$1/AGENTS.md" >> "$1/tmp.md"; mv "$1/tmp.md" "$1/AGENTS.md"; }
case_is   "[5] prose mentioning the marker is not mistaken for the block" 0 u_prose_mention

# --- check 6: install roots (advisory) ---
r_absent()  { :; }                                    # roots/ is never created
r_empty()   { mkdir -p "$1/roots/claude" "$1/roots/pi"; }
r_partial() { mkdir -p "$1/roots/claude" "$1/roots/pi"
              # alpha linked, beta NOT — a partially-linked root is what exercises per-skill naming.
              # A wholly empty root collapses to one summary line by design (see r_empty).
              mk_link "$1/roots/claude/alpha" "$1/skills/alpha"; }
r_linked()  { mkdir -p "$1/roots/claude" "$1/roots/pi"
              # Both roots end up genuinely in sync, so ANY complaint about gamma is the
              # asymmetry bug rather than a true finding about the other root.
              mk_link "$1/roots/claude/alpha" "$1/skills/alpha"
              mk_link "$1/roots/claude/beta"  "$1/skills/beta"
              mk_link "$1/roots/pi/alpha"     "$1/skills/alpha"
              mk_link "$1/roots/pi/beta"      "$1/skills/beta"
              mk_link "$1/roots/pi/gamma"     "$1/skills-pi/gamma"; }
r_stale()   { mkdir -p "$1/roots/claude" "$1/roots/pi" "$1/skills/ghost"
              printf -- '---\nname: ghost\ndescription: d\n---\n\nGhost.\n' > "$1/skills/ghost/SKILL.md"
              mk_link "$1/roots/claude/ghost" "$1/skills/ghost"
              rm -rf "$1/skills/ghost"; }
r_shadow()  { mkdir -p "$1/roots/claude" "$1/roots/pi"
              # The defect TASK-037 names: a skills-pi/ stub junctioned into the CLAUDE root. Its
              # source exists, so the staleness half passes it; it is missing from nowhere, so the
              # missing half passes it too. Only a tree-membership test sees it.
              #
              # The pi root is linked correctly on purpose. Leave it empty and it legitimately prints
              # "nothing is linked into it" for its OWN reasons, which would make the companion
              # assertion below pass or fail for the wrong root.
              mk_link "$1/roots/pi/alpha" "$1/skills/alpha"
              mk_link "$1/roots/pi/beta"  "$1/skills/beta"
              mk_link "$1/roots/pi/gamma" "$1/skills-pi/gamma"
              mk_link "$1/roots/claude/gamma" "$1/skills-pi/gamma"; }
r_nested()  { mkdir -p "$1/roots/claude" "$1/roots/pi" "$1/wt/case/skills/alpha" "$1/wt/case/skills/beta"
              # The fixture dir is $WORK/case, so `case` is the repo name — and this layout repeats it
              # as an ancestor, the way a worktree at <repo>/wt/<repo> or a clone at ~/src/<r>/<r> does.
              # Shortest-prefix removal takes the FIRST `case/` and derives tree `wt`, which is in no
              # root's tree list, so every link here gets reported as a shadow. Longest-prefix derives
              # `skills` and the root is correctly in sync.
              mk_link "$1/roots/claude/alpha" "$1/wt/case/skills/alpha"
              mk_link "$1/roots/claude/beta"  "$1/wt/case/skills/beta"; }
r_foreign() { mkdir -p "$1/roots/claude" "$1/roots/pi" "$WORK/other-repo/skills/foreign"
              mk_link "$1/roots/claude/foreign" "$WORK/other-repo/skills/foreign"
              rm -rf "$WORK/other-repo/skills/foreign"; }   # dangling, but not ours

printf 'Install-root drift (advisory — asserted on output; exit must stay 0)\n'
case_says   "[6] absent root is stated, not silent"   r_absent  "skipped"
case_says   "[6] empty root collapses to one line"     r_empty   "exists but nothing is linked into it"
case_says   "[6] one drifted skill is named"          r_partial "beta is not linked into"
case_says   "[6] junction whose source is gone"       r_stale   "stale junction"
case_silent "[6] a link into another repo is ignored" r_foreign "stale junction"
case_silent "[6] skills-pi absent from claude root"   r_linked  "gamma is not linked into"
case_says   "[6] skills-pi shadowing the claude root" r_shadow  "never linked into this root"
# The false-positive direction, as a POSITIVE assertion (see `case_silent`): `roots/pi is in sync`
# can only print if the loop ran AND cleared every legitimate skills-pi link in the pi root — which
# is the whole real-world install.
case_says   "[6] legit skills-pi link in the pi root"  r_linked  "roots/pi is in sync"
# A root holding only a shadow is not an empty root; the two advisories must not contradict.
case_silent "[6] shadow root is not called empty"      r_shadow  "nothing is linked into it"
# A root holding ONLY shadows still collapses to one line — gating the collapse on shadow==0 printed
# one advisory per skill instead, the wall of text the collapse was measured to remove.
case_says   "[6] shadow-only root collapses, precisely"  r_shadow  "only shadow junctions"
# The repo name repeating as an ancestor component must not turn every in-repo link into a shadow.
case_says   "[6] repo name repeated in the target path" r_nested  "roots/claude is in sync"

# check 8 — TASK-252 (AGENTS.md § Testing).
s_lonecr()  { printf 'echo a\rb\n' > "$1/tool.sh"; }
s_crlf()    { printf 'echo a\r\necho b\r\n' > "$1/tool.sh"; }
s_git()     { git -C "$1" init -q && git -C "$1" config core.autocrlf false && printf '%s\n' "$2" > "$1/.gitattributes"; }
s_stored()  { s_git "$1" '*.sh -text'; s_crlf "$1"; git -C "$1" add tool.sh; }
s_binary()  { s_git "$1" '* text=auto eol=lf'; printf 'echo a\r\n# [ \t\r]\r\n' > "$1/tool.sh"; git -C "$1" add tool.sh; }
case_fails_saying "[8] CR inside a line of a shell script"  s_lonecr "carriage return inside a line"
case_is           "[8] CRLF working copy alone is fine"  0  s_crlf
case_fails_saying "[8] shell script stored as CRLF"         s_stored "stored as crlf"
case_fails_saying "[8] shell script git classes as binary"  s_binary "stored as -text"

# check 9 — TASK-282 (AGENTS.md § Testing).
p_nobom() { printf 'Write-Host "a \xe2\x80\x94 b"\n' > "$1/tool.ps1"; }
p_bom()   { printf '\xef\xbb\xbfWrite-Host "a \xe2\x80\x94 b"\n' > "$1/tool.ps1"; }
p_ascii() { printf 'Write-Host "a - b"\n' > "$1/tool.ps1"; }
p_utf16() { printf '\xff\xfeW\x00\n\x00' > "$1/tool.ps1"; }
case_fails_saying "[9] non-ASCII .ps1 with no BOM"  p_nobom "no UTF-8 BOM"
case_is           "[9] non-ASCII .ps1 with a BOM"  0 p_bom
case_is           "[9] ASCII-only .ps1"            0 p_ascii
case_is           "[9] UTF-16 .ps1 with its BOM"   0 p_utf16

# Branches that had no case until TASK-029 (SH-117 named the first five). Each fails without its branch.
m_nofm()      { printf -- 'name: beta\ndescription: d\n\nBeta.\n' > "$1/skills/beta/SKILL.md"; }
m_namelong()  { local n; n=$(printf 'b%.0s' $(seq 65)); mv "$1/skills/beta" "$1/skills/$n"; sed -i "s/^name: beta/name: $n/" "$1/skills/$n/SKILL.md"; sed -i "s/\[\[beta\]\]/[[$n]]/" "$1/skills/alpha/SKILL.md"; }
m_deshashst() { desc_is "$1" '#draft Review the diff'; }
m_descpipe()  { printf -- '---\nname: beta\ndescription: |\n  Review the diff: all of it\n---\n\nBeta.\n' > "$1/skills/beta/SKILL.md"; }
m_noskills()  { rm -rf "$1"/skills/* "$1"/skills-pi/*; }
m_runtimeref(){ printf '\nSee [[init]].\n' >> "$1/skills/alpha/SKILL.md"; }
m_extlinks()  { printf '\nSee [x](https://example.com), [y](#a-section) and [z](mailto:a@example.com).\n' >> "$1/skills/alpha/companion.md"; }
case_fails_saying "[1] SKILL.md not starting with frontmatter" m_nofm      "does not start with frontmatter"
case_fails_saying "[1] name over 64 characters"               m_namelong  "the limit is 64"
case_fails_saying "[1] description starting with '#'"         m_deshashst "starts with '#'"
case_is           "[1] literal block-scalar description"      0 m_descpipe
case_fails_saying "[pre] no skill folders at all"             m_noskills  "no skill folders found"
case_is           "[2] a runtime-provided skill name resolves" 0 m_runtimeref
case_is           "[3] external, anchor-only and mailto links" 0 m_extlinks

# check 10 — spec files (FEATURE-004 D4). One well-formed spec, then one defect per case.
spec_is() { mkdir -p "$1/docs/specs"; printf '%s\n' "$2" > "$1/docs/specs/core.md"; }
SPEC_HEAD='---
area: core
---

# Core'
SPEC_REQ='## Requirements

### Requirement: Addition

The system SHALL add two integers.

#### Scenario: Add

- **Given** 2 and 3
- **When** added
- **Then** the result is 5'
m_specok()      { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

$SPEC_REQ"; }
m_specpurpose() { spec_is "$1" "$SPEC_HEAD

## Purpose

$SPEC_REQ"; }
m_specplace()   { spec_is "$1" "$SPEC_HEAD

## Purpose

{{One short paragraph}}

$SPEC_REQ"; }
m_specsteps()   { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

## Requirements

### Requirement: Addition

The system SHALL add two integers.

#### Scenario: Add

- **Given** 2 and 3"; }
m_specwhen()    { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

## Requirements

### Requirement: Addition

The system SHALL add two integers.

#### Scenario: Add

- **When** 2 and 3 are added
- **Then** the result is 5"; }
m_speccase()    { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

$SPEC_REQ

### Requirement: ADDITION

The system SHALL add again.

#### Scenario: Add again

- **When** added
- **Then** it is added"; }
m_specunspaced(){ spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

$SPEC_REQ

###Requirement: Subtraction

The system SHALL subtract."; }
m_specclosed()  { spec_is "$1" "$SPEC_HEAD

## Purpose ##

Integer arithmetic.

$SPEC_REQ"; }
m_specunknown() { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

$SPEC_REQ

## Notes

Remember to add division."; }
m_specprose()   { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

## Requirements

These are the arithmetic rules.

### Requirement: Addition

The system SHALL add two integers.

#### Scenario: Add

- **When** added
- **Then** the sum"; }
m_specfenceline() { spec_is "$1" "$SPEC_HEAD

## Purpose

Integer arithmetic.

\`\`\`
x
\`\`\`

## Requirements

These are the arithmetic rules."; }
case_is           "[10] a well-formed spec"                     0 m_specok
case_says         "[10] no docs/specs is stated, not silent"     m_noop        "no docs/specs"
case_fails_saying "[10] an empty Purpose"                        m_specpurpose "Purpose is empty"
case_fails_saying "[10] a placeholder Purpose"                   m_specplace   "Purpose is empty or a template placeholder"
case_fails_saying "[10] a scenario with no When or Then"         m_specsteps   "needs a Given or When line and a Then line"
case_is           "[10] a scenario with When and Then, no Given" 0 m_specwhen
case_fails_saying "[10] requirement names differing in case"     m_speccase    "differing only in case"
case_fails_saying "[10] a heading with no space after #"         m_specunspaced "no space after its # run"
case_is           "[10] a closed heading reads as plain"        0 m_specclosed
case_fails_saying "[10] an unrecognised section"                 m_specunknown "unrecognised section"
case_fails_saying "[10] prose before the first requirement"      m_specprose   "prose before the first requirement"
case_fails_saying "[10] a line number after a fence is the file's own" m_specfenceline "core.md:17 prose before the first requirement"
# A broken awk program must fail the gate, not empty it: the mutation edits the fixture's copy of the lint (TASK-399).
m_check10awk()  { m_specok "$1"; sed -i 's/function endscen() {/function endscen( {/' "$1/.github/workflows/skills-lint.sh"; }
m_stripawk()    { sed -i 's/n = length(f)$/n = length(f/' "$1/.github/workflows/skills-lint.sh"; }
case_fails_saying "[10] check 10's own awk failing fails the check" m_check10awk "check 10 could not read docs/specs/core.md"
case_fails_saying "[all] strip_noise failing fails the run"     m_stripawk    "strip_noise is broken"

# TASK-384: a line opening with inline triple-backtick code is not a fence.
m_inlinefence() { printf '\n%s%s%snpm test%s%s%s runs the suite.\n\nSee [[beta]].\n' "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" >> "$1/skills/alpha/SKILL.md"; }
m_inlinebad()   { printf '\n%s%s%snpm test%s%s%s runs it.\n\nSee [[no-such-skill]].\n' "$bt" "$bt" "$bt" "$bt" "$bt" "$bt" >> "$1/skills/alpha/SKILL.md"; }
case_is "[2,3] inline triple-backtick code is not a fence"      0 m_inlinefence
case_fails_saying "[2] a link after inline triple-backtick code is checked" m_inlinebad "references [[no-such-skill]]"

printf '\nskills-lint-test: %s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]

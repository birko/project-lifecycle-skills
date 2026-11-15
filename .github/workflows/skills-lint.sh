#!/usr/bin/env bash
# skills-lint — the repo's automated gate (AGENTS.md § Testing).
#
# Each check announces itself below as `== N. name ==`; those banners are the inventory — do not
# restate them here (AGENTS.md § Defer to a shared inventory).
#
# The wikilink and file-reference checks ignore fenced blocks and inline code spans: this repo
# teaches its own conventions by example, so illustrative links in samples are content, not defects.
#
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1

# Failures are recorded in a temp file because the checks that run inside `find | while` and
# `grep | while` subshells would lose a plain `fail=1` when the subshell exits. It lives outside
# the repo so an interrupted run can never poison a later one, and can never be committed by
# `git add -A`.
FAILFILE=$(mktemp); trap 'rm -f "$FAILFILE"' EXIT
fail=0
err() { printf '  ERROR %s\n' "$1"; fail=1; }
suberr() { printf '  ERROR %s\n' "$1"; printf 'x' >> "$FAILFILE"; }

# [[link]] targets with no skills/ folder behind them: `init` and `update-config` are Claude Code
# built-ins, and `Explore` is an agent type rather than a skill at all. Without this list the
# wikilink check reports a real, resolvable reference as broken.
# The surrounding spaces are load-bearing — the test below is *" $link "*, so the first and last
# entries match only when the string is padded at both ends.
RUNTIME_REFS=" init update-config Explore "

# Strip fenced blocks (backtick or tilde, tracking fence length so an inner ``` does not
# close a ```` block), then inline code spans (double-backtick first, then single).
strip_noise() {
  awk '
    {
      if (match($0, /^[[:space:]]*(`+|~+)/)) {
        f = substr($0, RSTART, RLENGTH); gsub(/[^`~]/, "", f); n = length(f)
        c = substr(f, 1, 1)
        if (n >= 3) {
          # The info string of a backtick fence cannot hold a backtick (CommonMark), so ```x``` is inline code.
          if (!inblock) { if (!(c == "`" && index(substr($0, RSTART + RLENGTH), "`"))) { inblock = 1; flen = n; fch = c; print ""; next } }
          else if (c == fch && n >= flen)     { inblock = 0; print ""; next }
        }
      }
      # A dropped line still prints as a blank one, so NR in a caller is the line number in the file.
      print (inblock ? "" : $0)
    }
    END { if (inblock) print "SKILLS_LINT_UNBALANCED_FENCE" }
  ' "$1" | sed 's/``[^`]*``//g; s/`[^`]*`//g'
}

# Case-exact existence test: NTFS is case-insensitive, so plain [ -e ] passes a mis-cased
# link locally and fails only on the Linux runner. find's -name is case-sensitive everywhere.
exists_exact() {
  [ -e "$1" ] || return 1
  local d b; d=$(dirname "$1"); b=$(basename "$1")
  [ -n "$(find "$d" -maxdepth 1 -name "$b" 2>/dev/null)" ]
}

# A broken strip_noise prints nothing, and checks 2, 3 and 10 would each read that as a clean file (TASK-399).
probe=$(mktemp)
printf 'a\n```\nb\n```\nc `d` e\n' > "$probe"
if [ "$(strip_noise "$probe" 2>/dev/null)" != "$(printf 'a\n\n\n\nc  e')" ]; then
  err "strip_noise is broken — checks 2, 3 and 10 read every file through it and would pass with nothing read"
fi
rm -f "$probe"

for tree in skills skills-pi; do
  [ -d "$tree" ] || err "expected tree '$tree' is missing — the lint would pass vacuously"
done
skill_dirs=$(find skills skills-pi -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)
n_skills=$(printf '%s' "$skill_dirs" | grep -c .)
[ "$n_skills" -gt 0 ] || err "no skill folders found — refusing to report a vacuous pass"
skill_names=$(printf '%s\n' "$skill_dirs" | sed 's|.*/||' | sort -u)

printf '== 1. frontmatter ==\n'
# The rules below, and what pi does when each is broken: AGENTS.md § Framework / stack.
for dup in $(printf '%s\n' "$skill_dirs" | sed 's|.*/||' | sort | uniq -d); do
  err "skill '$dup' exists in both skills/ and skills-pi/ — names must be unique across trees"
done
for d in $skill_dirs; do
  f="$d/SKILL.md"; base=$(basename "$d")
  [ -f "$f" ] || { err "$d has no SKILL.md"; continue; }
  fm=$(awk 'NR==1 && $0=="---" {infm=1; next} infm && $0=="---" {exit} infm {print}' "$f")
  [ -n "$fm" ] || { err "$f does not start with frontmatter"; continue; }
  name=$(printf '%s\n' "$fm" | grep -m1 '^name:' | sed 's/^name:[[:space:]]*//')
  printf '%s\n' "$fm" | grep -q '^description:' || err "$f has no description:"
  desc=$(printf '%s\n' "$fm" | grep -m1 '^description:' | sed 's/^description:[[:space:]]*//')
  # An empty first line is still a description when the value continues on indented lines below it.
  more=$(printf '%s\n' "$fm" | awk '/^description:/ { if ((getline n) > 0 && n ~ /^[ \t]+[^ \t]/) print "y"; exit }')
  # Each verdict is what pi's YAML parser makes of the value, measured on TASK-278.
  case "$desc" in
    \"\"|\'\') err "$f description is empty — pi does not load the skill" ;;
    \"*|\'*) ;;
    '|'|'>'|'|'[-+1-9]|'>'[-+1-9]|'|'[-+1-9][-+1-9]|'>'[-+1-9][-+1-9]) ;;
    ''|'~'|null|Null|NULL) [ "$more" = y ] || err "$f description is empty — pi does not load the skill" ;;
    '#'*) err "$f description is unquoted and starts with '#' — YAML reads a comment and pi does not load the skill" ;;
    [][*{}%@\`,\|\>]*|'- '*|'-'|'? '*|'?') err "$f description is unquoted and starts with a YAML indicator — invalid YAML; quote it" ;;
    '&'*|'!'*) err "$f description is unquoted and starts with '&' or '!' — YAML reads an anchor or a tag and drops the first word" ;;
    *':') err "$f description is unquoted and ends with ':' — invalid YAML" ;;
    *': '*) err "$f description is unquoted and contains ': ' — invalid YAML" ;;
    *' #'*) err "$f description is unquoted and contains ' #' — YAML truncates it there" ;;
  esac
  printf '%s\n' "$desc" | grep -qxE '[-+]?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][-+]?[0-9]+)?|0x[0-9a-fA-F]+|true|false|True|False|TRUE|FALSE' &&
    err "$f description '$desc' parses as a number or boolean, not text — pi does not load the skill"
  # Under a C locale ${#desc} counts bytes, never fewer than pi's characters: stricter, never looser.
  [ "${#desc}" -le 1024 ] || err "$f description is ${#desc} characters — the limit is 1024"
  case "$name" in *[!a-z0-9-]*|-*|*-|*--*) err "$f name '$name' must be a-z, 0-9 and single inner hyphens" ;; esac
  [ "${#name}" -le 64 ] || err "$f name is ${#name} characters — the limit is 64"
  if [ -z "$name" ]; then err "$f has no name:"
  elif [ "$name" != "$base" ]; then err "$f name '$name' does not match folder '$base'"; fi
done

printf '== 2. wikilinks ==\n'
find skills skills-pi -name '*.md' | sort | while read -r f; do
  body=$(strip_noise "$f")
  # An unclosed fence would swallow the rest of the file and the gate would pass vacuously.
  case "$body" in *SKILLS_LINT_UNBALANCED_FENCE*) suberr "$f has an unbalanced code fence — the rest of the file cannot be checked" ;; esac
  printf '%s\n' "$body" | grep -ohE '\[\[[^]]+\]\]' | tr -d '[]' | cut -d'|' -f1 | sort -u | while read -r link; do
    [ -n "$link" ] || continue
    printf '%s\n' "$skill_names" | grep -qxF -- "$link" && continue
    case "$RUNTIME_REFS" in *" $link "*) continue ;; esac
    suberr "$f references [[$link]] — no such skill"
  done
done

printf '== 3. file references ==\n'
# Companion docs are scanned — a SKILL.md tells agents to read them. templates/ is excluded:
# its links resolve in the *generated* project, not here.
find skills skills-pi -name '*.md' ! -path '*/templates/*' | sort | while read -r f; do
  dir=$(dirname "$f")
  strip_noise "$f" | grep -ohE '\]\([^)]+\)' | sed 's/^](//; s/)$//' | sort -u | while read -r target; do
    case "$target" in http*|\#*|mailto:*|'') continue ;; esac
    target=$(printf '%s' "$target" | sed 's/[[:space:]]*"[^"]*"$//; s/[[:space:]]*'"'"'[^'"'"']*'"'"'$//')
    path="${target%%#*}"
    [ -n "$path" ] || continue
    case "$path" in /*) full=".${path}" ;; *) full="$dir/$path" ;; esac
    exists_exact "$full" && continue
    suberr "$f links to $path — not found (case-sensitively) from $dir"
  done
done

printf '== 4. cross-skill flags ==\n'
# What this enforces, and why it is a contract: AGENTS.md § "A format one skill reads is a contract".
# Preventive rather than remedial — an empty finding list is the expected state here, not a broken
# check (measurement: TASK-045).
#
# The receiving side is read WHOLE rather than from an "## Args" block, because two
# declaration styles are in use — bullets in most verbs, and an invocation table in
# tasks/verbs/import.md. Keying on bullets alone reported import's real flags as missing.
#
# The skill name is NOT a hard-coded list (AGENTS.md § Defer to a shared inventory). The local
# consequence is the reason it matters here: an alternation could not be exercised on a fixture
# whose skills are named something else. Match any `/word verb [args] --flag` and let
# the existence of `skills/<word>/` decide whether it is one of ours; a stray `/usr/bin/x y --z` in
# prose resolves to no skill folder and is skipped.
# Why the pattern is this shape and not a simpler one: TASK-108. The mechanic stays here because it
# lives nowhere else: `grep -o` ends its match at the first flag, so a later flag on the same
# invocation is invisible even when the first one matched.
#
# WHAT AN ARGUMENT MAY LOOK LIKE IS THE WHOLE DESIGN. ARG_RE admits a <placeholder>, a {{TOKEN}},
# a capitalised id or `...` — never a bare lowercase word — and the match allows AT MOST ONE
# lowercase word in the subcommand slot (`/tasks new task ...`). Prose runs several lowercase words
# together, so it cannot match (pinned: skills-lint-test.sh `m_flagprose`); raising that ceiling
# would reopen the false positive.
ARG_RE='(<[^<>]*>|\{\{[^{}]*\}\}|[A-Z0-9][A-Za-z0-9_-]*|\.\.\.)'
grep -rnoE "/[a-z][a-z-]* [a-z][a-z-]*( [a-z][a-z-]*)?( $ARG_RE)*( --[a-z-]+(=[^ ]*)?( $ARG_RE)*)+" skills/ 2>/dev/null \
| while IFS= read -r hit; do
  src=${hit%%:*}
  inv=${hit#*:}; inv=${inv#*:}
  skill=$(printf '%s' "$inv" | sed -E 's|^/([a-z-]+).*|\1|')
  verb=$(printf '%s' "$inv"  | sed -E 's|^/[a-z-]+ ([a-z-]+).*|\1|')
  recv="skills/$skill/verbs/$verb.md"
  [ -e "$recv" ] || recv="skills/$skill/SKILL.md"
  [ -e "$recv" ] || continue
  # ANCHORED, because `grep -qF -- "$flag"` prefix-matches: a shorter flag is found inside a longer
  # one and ships green. Bound both sides by the flag's own character class. The rule and its worked
  # example: AGENTS.md § "A format one skill reads is a contract". A receiver naming a flag only to
  # call it unsupported still satisfies this (TASK-082).
  #
  # Each flag must be SPACE-ANCHORED: grepping `--[a-z-]+` over the whole match reported `--known`
  # out of an argument like `well--known`.
  printf '%s' "$inv" | grep -oE ' --[a-z-]+' | sed 's/^ //' | while IFS= read -r flag; do
    grep -qE -- "(^|[^a-z-])${flag}([^a-z-]|$)" "$recv" || \
      suberr "$src passes $flag to /$skill $verb — not declared in $recv"
  done
done

printf '== 5. universal-conventions copies ==\n'
# FATAL, unlike the advisory install-roots check below — the remedy here is a diff in this repo.
# Why the rule exists in two files and why neither can point at the other: AGENTS.md § "Where the
# same prose must exist in two files", and FEATURE-002 D13.
UNIV_FILE=skills/new-project/templates/CONVENTIONS-universal.md
RULE_START='<!-- comment-rule:start -->'
RULE_END='<!-- comment-rule:end -->'

rule_block() { # Empty output means "no delimited block here".
  [ -f "$1" ] || return 0
  # The marker must be ALONE on its line. A substring match instead captures from the first place the
  # file merely *mentions* the marker — and AGENTS.md documents this very convention in prose above
  # the block it describes.
  awk -v s="$RULE_START" -v e="$RULE_END" '
    # The CR in the trailing class guards an awk that does NOT strip CR, reading a CRLF file.
    # Kept rather than deleted as dead: the platform it guards is the one nobody tests on. Which
    # platforms can currently reach it, and how that was measured: TASK-160.
    function bare(x) { gsub(/^[ \t]+|[ \t\r]+$/, "", x); return x }
    bare($0) == s { inb = 1 }
    inb           { print }
    bare($0) == e { if (inb) exit }
  ' "$1"
}

univ_block=$(rule_block "$UNIV_FILE")
agents_block=$(rule_block AGENTS.md)

if [ -z "$univ_block" ] && [ -z "$agents_block" ]; then
  # Printed rather than skipped in silence — "no pair to check" and "the check did not run" must not
  # look the same (AGENTS.md § "An owner verb reconciles").
  printf '  no universal-conventions pair in this tree — nothing to compare\n'
elif [ -z "$agents_block" ]; then
  err "$UNIV_FILE carries the comment-rule block but AGENTS.md does not — this repo ships a rule it does not follow"
elif [ -z "$univ_block" ]; then
  err "AGENTS.md carries the comment-rule block but $UNIV_FILE does not — consumers would receive nothing"
elif [ "$univ_block" != "$agents_block" ]; then
  err "the comment-rule block differs between AGENTS.md and $UNIV_FILE — they must be byte-identical, or every project is linted against different words"
else
  printf '  AGENTS.md and %s agree (%s lines)\n' "$UNIV_FILE" "$(printf '%s\n' "$univ_block" | wc -l | tr -d ' ')"
fi

printf '== 6. install roots (advisory) ==\n'
# ADVISORY — never touches `fail`, so it cannot change the exit code, and must not be made to.
# Why it has to stay that way: AGENTS.md § Testing. Why the roots are overridable: § Commands.
CLAUDE_SKILLS_ROOT="${CLAUDE_SKILLS_ROOT:-$HOME/.claude/skills}"
PI_SKILLS_ROOT="${PI_SKILLS_ROOT:-$HOME/.pi/agent/skills}"
repo_name=$(basename "$(pwd -P)")

advise() { printf '  ~ %s\n' "$1"; }

# Which trees each root holds: AGENTS.md § Architecture (ADR 0010).
check_root() {
  root=$1; shift
  if [ ! -d "$root" ]; then
    advise "skipped $root — not present on this machine (a runtime you have not installed is not drift)"
    return
  fi
  # `tree` and `d` are also the loop variables of the tree-existence loop and check 1; `local` stops
  # this function clobbering them. Nothing reads them after it today — but that is position, not safety.
  local missing=0 stale=0 shadow=0 total=0 name t tree_of allowed names="" tree d l
  for tree in "$@"; do
    for d in "$tree"/*/; do
      [ -d "$d" ] || continue
      name=$(basename "${d%/}")
      total=$((total+1))
      # -L as well as -e: a link that exists but dangles is stale, not missing, and is reported below.
      if [ ! -e "$root/$name" ] && [ ! -L "$root/$name" ]; then
        names="$names $name"
        missing=$((missing+1))
      fi
    done
  done
  for l in "$root"/*; do
    [ -L "$l" ] || continue
    # Read the RAW target. A dangling link cannot be canonicalised, so resolving here would lose
    # exactly the case this half of the check exists to find.
    t=$(readlink "$l") || continue
    # Only links that point into THIS repo are ours to judge; these roots also hold the user's own
    # unrelated skills, and flagging those would make the check untrustworthy.
    #
    # Matched on the target's TAIL, not a `$(pwd -P)` prefix. A raw link target is not guaranteed to
    # share a path form with pwd: measured under Git Bash, a junction into the Windows temp reads back
    # as /tmp/... while pwd -P gives /c/Users/.../Temp/... — same directory, no common prefix. A prefix
    # test therefore skips the link as "not ours" and silently loses the stale case, which is the whole
    # point of this half. (If two clones share a basename, a link into the other clone is reported here;
    # that is worth surfacing anyway — the installers already warn "links elsewhere" for it.)
    #
    # Which of this repo's trees does the link point into? Derived from the path, never from a list
    # of tree names (AGENTS.md § Defer to a shared inventory). The local consequence is the reason
    # it matters here: a hard-coded alternation leaves this check passing while missing a new tree.
    case "$t" in
      # `##` not `#`: shortest-prefix removal takes the FIRST occurrence of the repo name, so a
      # layout that repeats it as an ancestor (a worktree at <repo>/wt/<repo>, a clone at
      # ~/src/<repo>/<repo>) would yield the wrong tree and report every in-repo junction as a shadow.
      # Longest-prefix matches the tail, which is what this case needs.
      */"$repo_name"/*) tree_of=${t##*/"$repo_name"/}; tree_of=${tree_of%%/*} ;;
      *) continue ;;
    esac
    # A link pointing into a tree this root was NOT asked to hold is a SHADOW, not a stale link: its
    # source exists, so the staleness test below passes it as healthy. That is the whole gap — the
    # Claude root is called with `skills` only, so a `skills-pi` junction there resolves the runtime's
    # own built-in review passes to this repo's fallback stubs. Nothing errors and the output still
    # looks like a review, which is why no other check can see it.
    allowed=0
    # basename: the argument is the caller's string, `$tree_of` is derived from a path. They match
    # today only because both call sites pass bare relative names — `"$PWD/skills"` is an equally
    # valid argument for the loop above, and would leave `allowed` permanently 0, reporting every
    # in-repo junction as a shadow.
    for tree in "$@"; do [ "$(basename "$tree")" = "$tree_of" ] && allowed=1; done
    if [ "$allowed" -eq 0 ]; then
      advise "$(basename "$l") in $root points into $tree_of/, which is never linked into this root — remove the junction (a skills-pi/ stub here shadows the runtime's own review pass)"
      shadow=$((shadow+1))
      # NO `continue`: a shadow can also dangle, and both facts are separately actionable. Skipping
      # the staleness test here would report a junction as shadowing something that is already gone.
    fi
    if [ ! -d "$t" ]; then
      advise "$(basename "$l") in $root points at $t, which no longer exists — stale junction"
      stale=$((stale+1))
    fi
  done
  # Reported AFTER the link loop, because "nothing is linked" is only true if nothing is linked —
  # a root holding nothing but shadow junctions is not empty, and telling the user to run the
  # installer there adds the missing links and leaves the shadow in place. The two advisories would
  # contradict each other.
  #
  # "Nothing is linked" is ONE condition, not N findings. Naming every skill for a root the
  # installer has simply never been run against buries the case that matters — a single skill that
  # drifted — under a wall of text (TASK-016).
  if [ "$missing" -gt 0 ] && [ "$missing" -eq "$total" ]; then
    # A collapse even when a shadow is present (a stale skills-pi junction in a root where skills/ was
    # never linked, TASK-037): the contradiction with the shadow advisory is fixed in the WORDING
    # below, not by gating. Pinned: skills-lint-test.sh "shadow-only root collapses".
    if [ "$shadow" -gt 0 ]; then
      advise "$root has none of the $total expected skills linked (only shadow junctions) — run the installer, and remove the shadows reported above"
    else
      advise "$root exists but nothing is linked into it ($total skills) — run the installer"
    fi
  else
    for name in $names; do
      advise "$name is not linked into $root — re-run the installer so the skill resolves"
    done
  fi
  if [ "$missing" -eq 0 ] && [ "$stale" -eq 0 ] && [ "$shadow" -eq 0 ]; then
    advise "$root is in sync"
  fi
}

check_root "$CLAUDE_SKILLS_ROOT" skills
check_root "$PI_SKILLS_ROOT" skills skills-pi

printf '== 7. id patterns survive CRLF ==\n'
# A bare `$` misses the `\r` of a CRLF task file in ripgrep and in `git grep`; the measured cost and
# the reason for `[[:space:]]*$` rather than `\r?$` live in skills/tasks/SKILL.md § ID generation.
id_hits=$(grep -rnE '\^id: [^`"]*[^*`"]\$' skills skills-pi 2>/dev/null || true)
if [ -n "$id_hits" ]; then
  while IFS= read -r h; do err "$h — an ^id: pattern ends in a bare \$; end it [[:space:]]*\$"; done <<< "$id_hits"
else
  printf '  every ^id: pattern tolerates CRLF\n'
fi

printf '== 8. shell scripts are stored as LF text ==\n'
# Why, and why a CRLF working copy still passes: AGENTS.md § Testing (TASK-252).
sh_bad=0
while IFS= read -r s; do
  if LC_ALL=C grep -aq $'\r.' "$s"; then
    err "$s — carriage return inside a line; git will treat the file as binary"; sh_bad=1
  fi
done < <(find . -name '*.sh' -not -path './.git/*' | sort)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  while IFS=$'\t' read -r eol s; do
    read -r idx _ <<< "$eol"
    [ "$idx" = "i/lf" ] && continue
    err "$s — stored as ${idx#i/}, not LF; bash on Linux cannot run it"; sh_bad=1
  done < <(git ls-files --eol -- '*.sh')
fi
[ "$sh_bad" -eq 0 ] && printf '  every shell script is LF text\n'

printf '== 9. PowerShell scripts are ASCII or carry a BOM ==\n'
# Why: AGENTS.md § Testing (TASK-282).
ps_bad=0
while IFS= read -r s; do
  bom=$(head -c3 "$s" | od -An -tx1 | tr -d ' \n')
  case "$bom" in efbbbf|fffe*|feff*) continue ;; esac
  if LC_ALL=C grep -q $'[\x80-\xff]' "$s"; then
    err "$s — non-ASCII bytes and no UTF-8 BOM; Windows PowerShell 5.1 reads it in the system code page and cannot parse it"; ps_bad=1
  fi
done < <(find . -name '*.ps1' -not -path './.git/*' | sort)
[ "$ps_bad" -eq 0 ] && printf '  every PowerShell script is ASCII or carries a BOM\n'

printf '== 10. spec files are well formed ==\n'
# The rules and why each exists: FEATURE-004 D4 (decisions.md), after OpenSpec's validator.
spec_bad=0
if [ -d docs/specs ]; then
  while IFS= read -r f; do
    # Read into a variable, not a process substitution, so a pipeline that fails is seen rather than read as no findings.
    findings=$(strip_noise "$f" | tr -d '\r' | awk '
      function endscen() {
        if (st == "scen" && !((g || w) && t))
          printf "%d\tscenario \"%s\" needs a Given or When line and a Then line\n", sl, sn
      }
      function endpurpose() {
        if (st == "purpose" && !(pt && !ph))
          printf "%d\t## Purpose is empty or a template placeholder\n", pl
      }
      /SKILLS_LINT_UNBALANCED_FENCE/ { next }
      inc { if (/-->/) inc = 0; next }
      /^[ \t]*<!--/ { if (!/-->/) inc = 1; next }
      /^#+[^# \t]/ { printf "%d\theading has no space after its # run: %s\n", NR, $0; next }
      /^#+[ \t]/ {
        endscen(); endpurpose()
        h = $0; sub(/[ \t]+#+[ \t]*$/, "", h)
        lvl = match(h, /[^#]/) - 1; txt = substr(h, lvl + 1); sub(/^[ \t]+/, "", txt)
        if (lvl == 1) { st = "h1" }
        else if (lvl == 2 && txt == "Purpose") { st = "purpose"; pl = NR; pt = 0; ph = 0 }
        else if (lvl == 2 && txt == "Requirements") { st = "reqs" }
        else if (lvl == 3 && txt ~ /^Requirement: /) {
          n = tolower(substr(txt, 14))
          if (n in seen) printf "%d\trequirement \"%s\" repeats line %d, differing only in case\n", NR, substr(txt, 14), seen[n]
          else seen[n] = NR
          st = "req"
        }
        else if (lvl == 4 && txt ~ /^Scenario: / && (st == "req" || st == "scen")) {
          st = "scen"; sl = NR; sn = substr(txt, 11); g = 0; w = 0; t = 0
        }
        else { printf "%d\tunrecognised section: %s\n", NR, $0; st = "unknown" }
        next
      }
      /^[ \t]*$/ { next }
      st == "purpose" { pt = 1; if (/\{\{/) ph = 1; next }
      st == "reqs" { printf "%d\tprose before the first requirement: %s\n", NR, substr($0, 1, 60); next }
      st == "scen" { if (/\*\*Given\*\*/) g = 1; if (/\*\*When\*\*/) w = 1; if (/\*\*Then\*\*/) t = 1; next }
      END { endscen(); endpurpose() }
    ' 2>&1)
    rc=$?
    if [ "$rc" -ne 0 ]; then
      why=$(printf '%s' "$findings" | head -1)
      err "check 10 could not read $f — its pipeline exited $rc${why:+: $why}"; spec_bad=1
      continue
    fi
    while IFS=$'\t' read -r ln msg; do
      [ -n "$ln" ] || continue
      err "$f:$ln $msg"; spec_bad=1
    done <<< "$findings"
  done < <(find docs/specs -maxdepth 1 -name '*.md' | sort)
  [ "$spec_bad" -eq 0 ] && printf '  every spec file is well formed\n'
else
  printf '  no docs/specs — nothing to check\n'
fi

[ -s "$FAILFILE" ] && fail=1
if [ "$fail" -eq 0 ]; then
  printf '\nskills-lint: OK (%s skills)\n' "$n_skills"
else
  printf '\nskills-lint: FAILED\n'
fi

exit "$fail"

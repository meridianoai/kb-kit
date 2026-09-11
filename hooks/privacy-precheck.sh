#!/usr/bin/env bash
# Generic, public-safe leak detectors for this repo. COMMITTED: keep it publishable,
# so NO specific names/terms here. Whatever is specific to a clone lives OUTSIDE git:
#   - .local/privacy-denylist.txt   (denylist, per-clone; hooks/privacy-patterns.local
#                                    is still read as a fallback by kit-precommit.sh)
#   - ~/bin/privacy-precheck        (personal, optional)
# What is specific to the REPO instead is COMMITTED, and it is one file: `.kit-tier`, read
# below, which carries the tier declaration and the literal values this repo contains by
# design. There is no per-clone allowlist any more: what a repo contains by design is a
# property of the repo, so it is declared once and it holds on every clone.
# Usage: privacy-precheck.sh [staged|tree]   (default: staged)
# Exit:  0 nothing blocking · 1 a detector spoke (`leak:` above) · 3 this file refused its own
#        configuration - the declaration in `.kit-tier`, or a neutralising pass that did not
#        run - and the diagnosis is this file's own, not a leak.
#        THREE DECLARED IS NOT THREE POSSIBLE: `bash` can end this script with a code of its
#        own (2 on a syntax error, and more), so the receiver needs a branch for what this
#        contract does NOT foresee, and `kit-precommit.sh` has one - it cannot fall onto a
#        foreseen case, or a failure arrives dressed as an ordinary diagnosis (#269).
set -uo pipefail
mode="${1:-staged}"

# The tier declaration: under which regime the content of THIS REPO is committed, and which
# literal values that content carries by design.
#
# Every refusal below exits 3 and not 1, and the distinction is not cosmetic: 1 means «a
# detector found something», and `kit-precommit.sh` answers it with the remedy of the layer
# that spoke - declare the value. A declaration this guard cannot resolve is not a leak, so
# that remedy sends whoever is blocked to declare a string that was never printed, chasing a
# `leak:` line that does not exist. The rule outlived the per-clone allowlist that first
# taught it and is the reason for the split: a refusal of one's own configuration must not be
# dressed up as a leak.
#
# 3 and not 2 because 2 is not free: `bash` itself exits 2 on a syntax error in the script
# it is running, so a corrupted copy of THIS file would arrive at `kit-precommit.sh` under
# the code that means «diagnosis already printed» - with nothing printed. The two hooks
# share this contract and are copied together.
#
# Committed and per REPO, not per clone: the tier is a property of the repo, not of the
# machine someone cloned it on. A gitignored declaration would have to be rewritten on every
# clone by every person, and no tool could report its absence - the defect measured on the
# per-clone allowlist, whose file `scripts/template-check` cannot see.
#
# ABSENCE IS NOT A MISSING DECLARATION: it is the default, and the default is the public
# regime, i.e. exactly what this guard did before this file existed. A repo that declares
# nothing behaves as it does today; moving to the private regime is an explicit act of
# whoever owns the repo. Fail closed towards the current behaviour, not towards the
# permissive one.
#
# Everything below asks git about the ROOT of the repo and about the INDEX THIS COMMIT IS
# BEING MADE FROM, and neither half is a detail:
#
#   - the ROOT, because the tier is a property of the repo. Resolved from the caller's cwd,
#     the trigger looked for a `.kit-tier` beside the caller while the reader took the one at
#     the root: from a subdirectory a valid declaration evaporated to the default in silence,
#     and a malformed one stopped being refused. The commit path never sees it (git runs
#     hooks from the root); the manual audit that `README.md` documents does.
#   - the index THIS COMMIT is being made from, which is not always the same file. Git hands
#     the hook an index through GIT_INDEX_FILE, and with `git commit -a` that index already
#     holds the working-tree changes: there the declaration being committed is the one on
#     disk, and reading `.git/index` instead would announce the PREVIOUS regime and print a
#     mismatch line that is false. Measured.
#
#     THAT index is the only one that may answer, and the rule it enforces is one line: a
#     declaration governs a commit only if the commit CARRIES it or it is ALREADY COMMITTED,
#     which is the same thing as being in the index the commit is made from. The case that
#     forces the distinction is the PARTIAL commit (`git commit -- <path>`), whose temporary
#     index holds HEAD plus the named paths: if the declaration is in HEAD it is in there too,
#     so the fallback cannot even be reached; if it is only staged, it is not, and the commit
#     is being made without it. An earlier shape let the repo's own index answer there, which
#     read the staged blob - so a declaration that the commit does not carry, that is in no
#     commit at all and leaves no trace anywhere, governed it: measured on `tier: private`,
#     where a partial commit came out clean that the same payload without the staged file had
#     blocked (#263). The window that matters for the LEAK is the ADOPTION commit, and only
#     that one, which is what makes it ordinary rather than exotic.
#
#     What the repo's index still decides is which of two DIFFERENT states this is, because
#     they need different answers and «absent from the index we were handed» does not tell
#     them apart: an entry there means the path is tracked or staged and this commit simply
#     does not carry it - no declaration governs, i.e. the public regime, said out loud - and
#     no entry means not staged at all, which is the per-clone declaration refused below.
#     Reading HEAD instead would collapse them and bring back the refusal this fallback was
#     born to remove: this guard used to say the file «is not tracked» on a staged one -
#     false, with a remedy already satisfied and `--no-verify` as the only way out.
#
#     The first of those two is NOT adoption-only, and reading it that way is how the first
#     draft of this block shipped a message that asserted «is staged» at a commit REMOVING a
#     tracked declaration. `git commit -a` stages a working-tree deletion, so there the path
#     is gone from the index we were handed and still in the repo's: the same condition, the
#     opposite state. The two are told apart by HEAD, at the branch that prints.
#
# What the two regimes SELECT is at the bottom of this file, where the detectors are called.
# In short: in a PRIVATE tier the personal-data detectors leave the COMMIT path, because a
# form cannot tell «personal data that should not be here» from «personal data that is here
# for work» - only the destination can, and in a private tier the commit is not one. What
# does not move is regime 1: `private-key` here, and the per-clone denylist in
# `kit-precommit.sh`. There the form is enough, because there is no legitimate case to tell
# it apart from.
TIER_FILE=".kit-tier"
tier="public"
# The literal values this repo contains by design, one per line, as declared by `allow:`.
ALLOW_LIT=""
n_allow=0
top="$(git rev-parse --show-toplevel 2>/dev/null || true)"
# In `tree` mode there is no commit, so there is no index to be handed one: an audit is about
# the repo. Inheriting a GIT_INDEX_FILE from whoever invoked the audit would otherwise send it
# down the branch below and print commit-shaped prose at it - «this commit does not carry it» -
# about a commit nobody is making, and downgrade a COMMITTED declaration while saying so. The
# documented audit never sets that variable; a script that wraps it can. Found by a review.
[ "$mode" = tree ] && unset GIT_INDEX_FILE
# The probe decides the state, once, so that the trigger, the content and the working-copy
# comparison cannot disagree - the halves disagreeing is the defect this block has already
# paid for twice. Three answers and not two, and only the FIRST has a read behind it: the
# other two are states, and in both the reads below fail by construction, which is why the
# whole block is plain `git` and no longer routes through a wrapper that picks an index. That
# wrapper existed for the fallback that read `.git/index`, and it went with it - measured on
# 188 calls in the suite, every one of them in a state where unsetting GIT_INDEX_FILE and not
# unsetting it gave the same exit code. Where the choice is still load-bearing is the SECOND
# probe below, and only there.
#
# What is asked is PRESENCE (`ls-files --error-unmatch`, the same predicate the trigger below
# uses), not readability. A `show` that fails is not the same fact as an absent entry, and
# reading it as one costs a refusal: with a DIRECTORY at that path the entry is there and
# `show` still fails, and the same holds for a path left UNMERGED by a conflict - both are
# states the block refuses on purpose, and a probe built on `show` would call them «absent
# from the index we were handed» and skip the refusal. The directory half was caught by the
# suite; the unmerged half has a test of its own since the review of this block.
if git ls-files --error-unmatch -- ":(top)$TIER_FILE" >/dev/null 2>&1; then
  TIER_IDX=handed
elif env -u GIT_INDEX_FILE git ls-files --error-unmatch -- ":(top)$TIER_FILE" >/dev/null 2>&1; then
  TIER_IDX=out-of-commit
else
  TIER_IDX=repo
fi
if [ "$TIER_IDX" = out-of-commit ]; then
  # Said out loud, and it is not politeness: whoever staged the declaration would otherwise
  # read a `clean` produced under a regime they believe they turned on. Silence here is the
  # same silent no-op the announcement of the allows further down exists to refuse.
  #
  # TWO states reach this branch, not one, and the first draft asserted the adoption one for
  # both - «is staged», with a remedy already satisfied, printed at a commit that is REMOVING
  # a tracked declaration. That is the species of #264 rebuilt by the block correcting it, and
  # a review found it. They are told apart by HEAD, and the answer is derived rather than
  # guessed: the commit's tree IS the index we were handed, so if HEAD carries the path and
  # that index does not, this commit removes it; and if neither carries it, it is staged for
  # some later commit and this one leaves it out.
  #
  # What both share is the verdict, and the allows go with it: NOTHING of that file applies
  # here. Saying so is what keeps a blocked `allow:` from reading as «declare it», which is
  # the remedy `kit-precommit.sh` prints for a `leak:` line and the one thing whoever staged
  # the declaration has already done.
  if git rev-parse --verify -q "HEAD:$TIER_FILE" >/dev/null 2>&1; then
    echo "privacy-precheck: this commit REMOVES $TIER_FILE, so it is not in the index the"
    echo "    commit is being made from and the repo declares nothing from here on. The"
    echo "    public regime applies to this commit too, the same regime as no file, and any"
    echo "    'allow:' that file carried does not apply to it either. If you did not mean to"
    echo "    remove it, restore $TIER_FILE and commit again."
  else
    echo "privacy-precheck: $TIER_FILE is staged, but it is not in the index this commit is"
    echo "    being made from, so this commit does not carry it. A declaration a commit does"
    echo "    not carry cannot govern it: the public regime applies here, the same regime as"
    echo "    no file, and any 'allow:' in it does not apply either - so a 'leak:' line below"
    echo "    is NOT asking you to declare a value you have already declared. Commit"
    echo "    $TIER_FILE first, or include it in this commit."
  fi
fi
# The trigger is «there is something to resolve»: a file on disk, or an entry in the index
# for a repo whose working copy no longer has one. What is READ, though, is the index and
# never the disk - see the `show` below. `out-of-commit` is excluded first because there the
# file on disk is exactly what must NOT be read: the state has already been answered above.
if [ "$TIER_IDX" != out-of-commit ] &&
   { [ -e "${top:-.}/$TIER_FILE" ] ||
     git ls-files --error-unmatch -- ":(top)$TIER_FILE" >/dev/null 2>&1; }; then
  # Committed, not per clone, and both halves of that come from the same place: the content
  # is the blob in the INDEX, i.e. the declaration this repo is committing. Asking the index
  # for existence and the disk for content would verify the property only halfway - a
  # `.kit-tier` committed `public` and edited locally to `private` without staging it passes
  # a tracked check and applies on that machine alone, which is the per-clone declaration
  # this file exists to refuse, arrived by another back door. Reading the index closes it by
  # construction, and it also makes the adoption commit work: the file is staged by the time
  # this hook runs.
  #
  # The pipeline counts NUL bytes and does it BEFORE the content is captured, because a
  # command substitution drops them with a warning of bash that prints the absolute path of
  # this script: `tier: pri<NUL>vate` would be announced as `private`, i.e. a regime the file
  # does not declare - the very thing the refusals below exist to prevent. `pipefail` is on,
  # so a `show` that fails still fails the pipeline.
  if ! nul="$(git show ":$TIER_FILE" 2>/dev/null | tr -dc '\0' | wc -c)"; then
    # Two different states, and only one of them is «you forgot to add it». Distinguishing
    # them is not politeness: the message asserts a cause, and a cause the code has not
    # checked is itself a defect. The predicate is the same one the trigger uses.
    if git ls-files --error-unmatch -- ":(top)$TIER_FILE" >/dev/null 2>&1; then
      echo "!!! privacy-precheck: git has an entry for $TIER_FILE but no single file to read"
      echo "    there: it may be a directory, or a path left unmerged by a conflict. The"
      echo "    declaration is ONE file at the root of the repo. Refusing: this guard would"
      echo "    otherwise run under a regime nobody declared."
      exit 3
    fi
    echo "!!! privacy-precheck: $TIER_FILE is not tracked by git, so it is a per-clone"
    echo "    declaration: it would apply on this machine only, and no tool could report"
    echo "    its absence anywhere else. The tier is a property of the repo. Refusing:"
    echo "    'git add $TIER_FILE' and commit it, or remove the file to mean 'public'."
    # The remedy above is the one git itself refuses in a tree that versions text BY
    # EXCEPTION (`*` plus a whitelist), where the declaration is swallowed by the catch-all.
    # Naming the two cases apart matters because the remedies differ: there, one exception
    # line in `.gitignore`; here, `git add`.
    if git check-ignore -q -- "${top:-.}/$TIER_FILE" 2>/dev/null; then
      echo "    A .gitignore rule ignores it, so that 'git add' will refuse it as well: a"
      echo "    tree that versions text by exception needs '!$TIER_FILE' among them."
    fi
    exit 3
  fi
  if [ "$nul" -ne 0 ]; then
    # «the one-line text file» was true while the declaration was `tier:` alone; `allow:` is
    # repeatable, so the schema takes as many lines as a repo needs and a real one has three.
    # A message that asserts a shape the file no longer has reaches whoever must REPAIR that
    # file, and taken literally it makes them delete legitimate lines. (#264)
    echo "!!! privacy-precheck: $TIER_FILE carries NUL bytes, so it is not the plain text a"
    echo "    declaration is written in. Refusing: read as text those bytes just disappear, and"
    echo "    'tier: pri<NUL>vate' would be announced as 'private' - a regime the file does"
    echo "    not declare."
    exit 3
  fi
  decl="$(git show ":$TIER_FILE" 2>/dev/null)"
  # An unstaged edit is not refused - it blocks no one's unrelated work - but it is not
  # silently ignored either: whoever changed the file would otherwise see the old regime
  # reported and conclude the declaration does not work. The wording covers the three states
  # `git diff` reports together (edited, removed, unreadable) instead of asserting the first:
  # measured on a `chmod 000` copy, which is not «edited» at all.
  if ! git diff --quiet -- ":(top)$TIER_FILE" 2>/dev/null; then
    echo "privacy-precheck: the working copy of $TIER_FILE does not match the one being"
    echo "    committed - edited, removed, or unreadable. The version in the index applies,"
    echo "    because the tier is what the repo declares, not what one working copy says."
  fi
  n=0
  declared=""
  # No `|| [ -n "$line" ]` here, unlike the per-clone denylist reader of `kit-precommit.sh`:
  # bash appends a newline to a herestring, so `read` never loses a last line without one.
  # That guard is needed when the source is a FILE - if this ever goes back to reading one,
  # it goes back too.
  while IFS= read -r line; do
    n=$((n + 1))
    # comments and blank lines are not declarations. `[[:space:]]` covers the `\r` that a
    # CRLF clone puts at the end of every line of a hand-written file: without the trim,
    # `private<CR>` is not `private` and this file would refuse a correct declaration.
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" =~ ^[[:space:]]*$ ]] && continue
    if [[ ! "$line" =~ ^[[:space:]]*([A-Za-z0-9_-]+)[[:space:]]*:[[:space:]]*([^[:space:]]*)[[:space:]]*$ ]]; then
      echo "!!! privacy-precheck: $TIER_FILE line $n is not a 'key: value' declaration."
      echo "    Refusing: this guard would otherwise run under a regime nobody declared."
      # «Every line is …» was the same defect as the NUL message two branches up, in the same
      # file and left behind by the round that corrected that one: it enumerates the
      # DECLARATION lines and calls them every line, while comment lines and blank ones are
      # legitimate and skipped three lines above. Taken literally it makes whoever is repairing
      # the file delete them. (#264)
      echo "    A declaration line is 'tier: public', 'tier: private', or 'allow: <literal"
      echo "    value>'; comment lines and empty ones are allowed and ignored."
      # The way one actually gets here is a trailing comment, and without this line the
      # message sends whoever wrote it looking for a typo in a line that has none. `#`
      # opens a comment at the start of a line only, as in the per-clone denylist that
      # `kit-precommit.sh` reads: there too a `#` after a value is part of the value.
      echo "    A '#' opens a comment only at the start of a line: after a value it is part"
      echo "    of the value, so comments go on a line of their own."
      # A value with a space in it also lands here, and it is the shape of an `allow:` that
      # someone wrote as a sentence. Saying so costs one line and saves the search for a
      # typo that is not there: an allow is ONE value, and a value has no spaces. It is
      # printed only where the line ACTUALLY looks like a declaration with a bad value - a
      # hint offered on a line that is not one asserts a shape nobody checked.
      if [[ "$line" =~ ^[[:space:]]*[A-Za-z0-9_-]+[[:space:]]*:[[:space:]]*[^[:space:]] ]]; then
        echo "    A value has no spaces: 'allow:' takes one value, on a line of its own."
      fi
      exit 3
    fi
    key="${BASH_REMATCH[1]}"
    value="${BASH_REMATCH[2]}"
    case "$key" in
      tier)
        # A second declaration is not a duplicate to resolve by precedence: whoever wrote it
        # meant one of the two and the file does not say which. Refusing names the ambiguity
        # instead of silently picking the last one.
        if [ -n "$declared" ]; then
          echo "!!! privacy-precheck: $TIER_FILE declares 'tier' more than once (line $n)."
          echo "    Refusing: picking one of them would apply a regime that the file does not"
          echo "    state. Leave a single 'tier:' line."
          exit 3
        fi
        case "$value" in
          public|private) declared="$value" ;;
          *)
            # Including the empty value: `tier:` with nothing after it is a declaration that
            # declares nothing, in another shape.
            # The value is echoed because the typo is the whole message: a `#` glued to the
            # value, a capital, a translated word. It comes from a committed file of this
            # repo, so there is nothing here that printing could disclose.
            echo "!!! privacy-precheck: $TIER_FILE line $n declares a tier this guard does"
            echo "    not know: '$value'. Valid values, lowercase: public, private."
            echo "    Refusing: an unrecognised value silently falling back to 'public' would"
            echo "    leave whoever wrote it convinced they had declared the other one."
            exit 3 ;;
        esac ;;
      allow)
        # What this repo contains BY DESIGN and is therefore not a leak: the org's own mail
        # domain in a key-holder table, the address on an invoice, the IP of a host the
        # documentation names. It replaces the per-clone `.local/privacy-allowlist.txt`,
        # and the two differences are the whole point.
        #
        # COMMITTED, because what a repo contains by design is a property of the repo and
        # not of a machine: the per-clone file had to be rewritten by every person on every
        # clone, no tool could report its absence, and a clone with a wide declaration
        # looked exactly like one with a narrow one.
        #
        # A LITERAL, not a regular expression. Everything the old parser had to refuse was a
        # property of regexes: a pattern matching the empty string switched a detector off in
        # silence, a trailing backslash escaped the `|` that joined two declarations and
        # killed BOTH, an unbalanced parenthesis made grep exit 2 and the detector report
        # clean on a real leak. None of those are expressible here. What a literal still
        # needs is a BOUNDARY, and this guard puts it (see `neutralise_literals`): the
        # per-clone form made whoever wrote the line put it, and the recipe that was shipped
        # did not, so a declared domain exempted every longer one starting with it.
        if [ -z "$value" ]; then
          echo "!!! privacy-precheck: $TIER_FILE line $n declares an 'allow' with no value."
          echo "    Refusing: an allow with nothing after it declares nothing, and left in it"
          echo "    would read as a declaration that took effect. Write the value, or remove"
          echo "    the line."
          exit 3
        fi
        # The alphabet is not an exclusion list, and that is the point: a declared value is
        # compared against a run of the characters an address or an IP is made of, so a value
        # carrying anything else can NEVER be one of those runs. It would sit in the file
        # looking like a declaration and exempt nothing - the silent no-op this guard refuses
        # everywhere else. Refusing it is what turns «it does nothing» into «it says so».
        #
        # It is also what catches the migration from the retired per-clone list, which was a
        # list of regexes: `@org\.example` and the anchoring tail the old recipe prescribed,
        # `@org.example([^A-Za-z0-9.-]|$)`, both carry characters outside the alphabet.
        # `.`, `+`, `%` and `-` are regex metacharacters too and stay ALLOWED, because an
        # address contains them - and they are what shows there is no escaping to do here:
        # read literally, `a+b.c@org.example` is itself.
        case "$value" in
          *[!A-Za-z0-9._%+@-]*)
            echo "!!! privacy-precheck: $TIER_FILE line $n declares an allow with characters"
            echo "    an address or an IP cannot contain: '$value'. An allow is a LITERAL"
            echo "    value, compared against what the detectors read, so this one could never"
            echo "    match anything and the declaration would never take effect - which is"
            echo "    also how a value written as a regular expression gets here. Refusing:"
            echo "    write it as it appears in the file, with no escaping and no anchor of"
            echo "    your own - those are this guard's job."
            exit 3 ;;
        esac
        # AFTER the alphabet check, and the order is the whole point: the anchoring tail the
        # old recipe prescribed ends with `)`, so with this check first it fell here and got
        # «drop the trailing character» - a remedy that, applied one character at a time,
        # refuses the same line a dozen times over. The alphabet message is the one that says
        # what to do with that line, so it must be the one that catches it.
        #
        # What is left for this check are the values made only of characters that ARE in the
        # alphabet but cannot end an address or an IP: `@`, `@org.example.`, a trailing dash.
        # Both end with a letter or a digit, always, and the comparison is against one, so a
        # value that does not could never match: it would sit in the file looking declared and
        # exempt nothing.
        case "$value" in
          *[!A-Za-z0-9])
            echo "!!! privacy-precheck: $TIER_FILE line $n declares an allow that does not end"
            echo "    with a letter or a digit: '$value'. An address and an IP always do, and"
            echo "    the comparison is against one, so this value could never match and the"
            echo "    declaration would never take effect. Refusing: drop the trailing"
            echo "    character."
            exit 3 ;;
        esac
        if [ -z "$ALLOW_LIT" ]; then ALLOW_LIT="$value"; else ALLOW_LIT="$ALLOW_LIT"$'\n'"$value"; fi
        n_allow=$((n_allow + 1)) ;;
      *)
        # An unknown key refuses instead of being ignored: the key set of this file is closed
        # on purpose, and a typo ignored in silence is a declaration that never took effect
        # with nothing saying so.
        echo "!!! privacy-precheck: $TIER_FILE line $n declares an unknown key '$key'."
        echo "    The keys this guard reads are 'tier' and 'allow'. Refusing: an ignored key"
        echo "    is a declaration that never took effect, and nothing would say so."
        exit 3 ;;
    esac
  done <<< "$decl"
  # A file made of comments alone, or of `allow:` lines alone: it exists, so someone meant to
  # declare something, and resolving it to the default would be the silent evaporation this
  # guard refuses elsewhere. `tier:` is what selects the regime, so without it the allows
  # would be read under a regime nobody stated.
  if [ -z "$declared" ]; then
    echo "!!! privacy-precheck: $TIER_FILE contains no 'tier:' declaration."
    echo "    Refusing: an empty declaration is not the same as no declaration. Write"
    echo "    'tier: public' or 'tier: private', or remove the file to mean 'public'."
    exit 3
  fi
  tier="$declared"
  if [ "$tier" = "private" ]; then
    echo "privacy-precheck: tier: private (declared in $TIER_FILE): the personal-data"
    echo "    detectors do not block at commit time. private-key still does, and so does the"
    echo "    per-clone denylist of kit-precommit.sh: those are the regime that does not move."
  else
    echo "privacy-precheck: tier: public (declared in $TIER_FILE), the same regime as no file."
  fi
  # A declaration whose effect is invisible is the silent no-op this file refuses: the allows
  # are announced, and where they do NOT apply that is said instead of left to be inferred.
  if [ "$n_allow" -gt 0 ]; then
    if [ "$tier" = "private" ] && [ "$mode" != "tree" ]; then
      echo "    $n_allow allow declaration(s) read and NOT applied here: they extend detectors"
      echo "    that this regime does not run at commit. They apply to the 'tree' audit."
    else
      echo "    $n_allow allow declaration(s) read: those literal values are content of this"
      echo "    repo, so the detectors do not report them."
    fi
  fi
fi

if [ "$mode" = "tree" ]; then
  text="$(git ls-files -z -- . ':(exclude)hooks/' ':(exclude).github/' \
          | xargs -0 grep -InHE '.' 2>/dev/null || true)"
else
  text="$(git diff --cached -U0 -- . ':(exclude)hooks/' ':(exclude).github/' \
          | grep '^+' | grep -v '^+++' || true)"
fi
if [ -z "$text" ]; then echo "OK: privacy-precheck ($mode): nothing to scan"; exit 0; fi

# The `+` git puts in front of an added line is a marker THIS FILE added by asking for a
# diff, not text of the repo, and every line of the staged text carries it. It has to go
# before anything reads the text, because `+` belongs to the alphabet of an address - a local
# part can contain one - so it entered the run: a declared value at the START of a line came
# out as the run `+<value>`, which has no well-formed local part in front of it, so it was not
# exempt and the guard blocked a value the repo had declared, printing the remedy already
# applied. It hit every literal that does not begin with `@` - an IP, a bare domain, a whole
# address - i.e. exactly the forms the migration prescribes. Measured, and `tree` mode was the
# counterproof: same text, clean there and blocked here, because there the marker is absent.
#
# It sits AFTER the empty check and carries its own, for the reason this file repeats
# everywhere: with the substitution inside the pipeline above, a `sed` that does not run left
# the text empty and the guard answered «nothing to scan» and exited 0 - it had stopped
# looking and said clean, which is the defect this correction was removing, rebuilt by the
# correction itself. Here an empty result cannot be «nothing was added», because that case
# already returned.
if [ "$mode" != "tree" ]; then
  if ! stripped="$(printf '%s\n' "$text" | sed 's/^+/ /')" || [ -z "$stripped" ]; then
    echo "!!! privacy-precheck: neutralising the diff markers did not produce the text to"
    echo "    scan, so every detector would have looked at an empty or truncated input and"
    echo "    reported clean. Refusing: check that 'sed' runs here, or recopy hooks/ from the"
    echo "    kit."
    exit 3
  fi
  text="$stripped"
fi

# The delimiter of the `sed` below is a control character and NOT `/`. The pattern no longer
# comes from a hand-written file - the declared allows are literals and go through
# `neutralise_literals`, not through sed - but the delimiter stays out of every allow's
# character set on purpose: an `s` whose delimiter appears inside the pattern is not an
# ordinary syntax error, sed prints nothing, so the detector would scan an empty string and
# the commit would come out clean. Same species as #39, by another road.
SEP=$'\001'

# The literals declared with `allow:` in `.kit-tier`, neutralised on the way to a detector.
#
# THE RULE, and it is one sentence: a declared value exempts an address or an IP that ENDS
# with that value, and in front of the value there can only be the local part of an address.
# Nothing else is exempt.
#
# Concretely: the line is cut into runs of [A-Za-z0-9._%+@-], i.e. everything an address or
# an IP is made of, and a whole run is replaced by a space when it ends with a declared value
# and what precedes it is either nothing, or a local part, or a local part plus `@`.
#
# «Ends» means ends with the ADDRESS, and a run is not always only that: an address or an IP
# ALWAYS ends with a letter or a digit, so whatever trails after the last one - the full stop
# closing a sentence, the ellipsis, a dash - is punctuation that the run swallowed and not part
# of the value. It is cut off before the comparison and put back afterwards. Without that,
# `Scrivi a noc@org.example.` was blocked on an address the repo had already declared, and the
# remedy the guard prints was the one already applied: the `--no-verify` that #32 removed,
# rebuilt. Prose ends in a full stop, so this is not a corner - it is the common case.
#
# Three earlier shapes of this rule were wrong, and each was measured, so the reasons are
# written here rather than left to be rediscovered:
#
#   - a rule about the CHARACTERS AT THE EDGES of the value («exempt where the value is not
#     glued to a longer token») looks equivalent and is not. A value whose own edge is not a
#     token character has that side unconditionally free, so `allow: @` matched every `@` in
#     the repo and the `email` detector went blind - at commit AND in the `tree` audit, both
#     printing the same `clean` as a clean run. That is the defect the per-clone regex list
#     was retired for, rebuilt with another mechanism.
#   - the same edge rule let a declared value be exempt when the character after it was `@`,
#     because `@` is not a token character. So `<value>@<foreign domain>` neutralised the
#     value and took away the local part the foreign address needed to be recognised: the
#     foreign address stopped matching and the line came out clean. Measured on a real commit.
#   - scanning for OCCURRENCES of the value instead of whole runs makes the position of the
#     previous character ambiguous after the first match, so a value glued to a copy of itself
#     was exempt on the last copy. Cutting into runs removes the question.
#
# What the rule keeps from the shapes before it:
#
#   - LITERAL, so there is no escaping to get right: no trailing backslash eating the `|` that
#     joined two declarations, no unbalanced parenthesis making grep exit 2 while the detector
#     reports clean, no pattern matching the empty string. None of them are expressible.
#   - THE ANCHOR IS PUT BY THIS TOOL, not by whoever writes the line. `@org.example` does not
#     exempt `@org.example.elsewhere.fr` nor `@org.exampled.fr`, and nobody has to write a
#     boundary. The per-clone form left that to the line, and the recipe the kit shipped did
#     not put it, so every clone that followed the documentation got the wide one.
#   - A SPACE, not a removal: a run is surrounded by characters no detector reads, so nothing
#     can be composed across it, and a space cannot be part of a match either.
#
# The literals are passed through the environment and not through `-v`, which processes escape
# sequences: a value that could be rewritten on the way in is a declaration that does not say
# what it does, which is the shape of defect this whole file refuses.
neutralise_literals() {
  KIT_ALLOW="$ALLOW_LIT" awk '
    # Containment in a literal alphabet, NOT a regex match on one character. The classes here
    # are ASCII literals, so this is the poorer language that covers the case - and the regex
    # form broke: matching a SINGLE character against a class makes some awks convert that
    # character to a wide char, and one byte of a multibyte sequence is not one. Measured on
    # macOS `/usr/bin/awk` version 20200816 under `en_US.UTF-8` and `C.UTF-8`: one accented
    # character anywhere in the input ended the program with `towc: multibyte conversion
    # failure` and exit 2, so this guard refused every commit in a repo declaring `allow:`
    # ALONGSIDE `tier: public` (#314) - which is the pairing the kit recipes prescribe. Under
    # `tier: private` the allows do not apply at commit and this function is not called at
    # all, so there the break shows in the `tree` audit instead: measured, both.
    # `index()` needs no conversion, so it is right in both modes: where `substr`
    # yields a whole character the character is not in the alphabet, and where it yields one
    # byte of one that byte is not either. Also measured, and it is why forcing the locale was
    # not the fix: on that awk `length` and `substr` count BYTES under every locale, so
    # `LC_ALL=C` would have changed nothing there while flipping this function from characters
    # to bytes on a `gawk` clone.
    # The `c != ""` is redundant with the caller, which already tests it, and it stays anyway:
    # `index(s, "")` is 1 and not 0 (measured on gawk 5.2.1 and on awk 20200816), where the
    # regex form answered false for the empty string on its own. That is the ONE behavioural
    # difference between the two forms, and this keeps the function total should the
    # end-of-line sentinel ever reach it. Measured that today it does not: dropping the test
    # changes the output on no line of the corpus.
    #
    # NOTE FOR WHOEVER EDITS THIS BLOCK: it lives inside single shell quotes, so an apostrophe
    # in a comment ENDS the awk program. Costed one broken file while writing this very fix.
    function isaddr(c) { return (c != "" && index(ADDRCH, c) > 0) }
    # `tokl` arrives lowercased; the extra parameters are awk local variables.
    # Returns the LENGTH of the declared value the run ends with, or 0. The length and not a
    # yes/no because only those characters get blanked: see the caller.
    function exempt(tokl,   i, L, k, pre) {
      for (i = 1; i <= m; i++) {
        L = lit[i]; k = length(L)
        if (length(tokl) < k) continue
        if (substr(tokl, length(tokl) - k + 1) != L) continue
        pre = substr(tokl, 1, length(tokl) - k)
        # nothing in front: the run IS the declared value
        if (pre == "") return k
        # the value carries its own `@`, so in front of it there is a local part
        if (substr(L, 1, 1) == "@" && pre ~ /^[A-Za-z0-9._%+-]*$/) return k
        # the value is a BARE DOMAIN, so in front of it there is a local part plus the `@`.
        # `index(L, "@") == 0` is what makes «bare domain» a fact instead of a comment: without
        # it the branch fired for a value that is a WHOLE ADDRESS too, and then a foreign local
        # part glued in front of it was read as a local part of that very address. Measured:
        # with `allow: mario.rossi@org.example` the line `tizio@mario.rossi@org.example` came
        # out clean while `tizio@mario.rossi` alone blocked - a foreign address hidden.
        if (index(L, "@") == 0 && pre ~ /^[A-Za-z0-9._%+-]*@$/) return k
      }
      return 0
    }
    BEGIN {
      # The two alphabets the character tests use, spelled out. They are the former regex
      # classes read literally: `isaddr` is what an address or an IP can contain, `ALNUM` is
      # what one can END with.
      ADDRCH = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._%+@-"
      ALNUM  = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
      n = split(ENVIRON["KIT_ALLOW"], raw, "\n")
      m = 0
      for (i = 1; i <= n; i++) if (raw[i] != "") { m++; lit[m] = tolower(raw[i]) }
    }
    # The run minus the punctuation it swallowed on the right: everything after the last
    # letter or digit. An address and an IP both end with one, so nothing of the value is lost.
    function core(t,   e) {
      e = length(t)
      while (e > 0 && index(ALNUM, substr(t, e, 1)) == 0) e--
      return substr(t, 1, e)
    }
    {
      out = ""; tok = ""; len = length($0)
      # one past the end on purpose: it flushes the run that ends with the line
      for (j = 1; j <= len + 1; j++) {
        c = (j <= len) ? substr($0, j, 1) : ""
        if (c != "" && isaddr(c)) { tok = tok c; continue }
        if (tok != "") {
          head = core(tok)
          kl = (head != "") ? exempt(tolower(head)) : 0
          if (kl > 0) {
            # ONLY the declared value is blanked. What precedes it stays, and that is the
            # whole point: the prefix is syntactically «a local part», but a local part is
            # made of digits and dots, so an undeclared IP glued in front of a declared
            # domain IS one - and blanking the run took it away with the value, on a detector
            # the declaration was never meant to touch. Measured: with `allow: @org.example`,
            # `10.20.30.99@org.example` came out clean while that IP alone blocked.
            # The trailing punctuation is put back for the same reason: it was never part of
            # what a detector reads.
            out = out substr(tok, 1, length(head) - kl) " " substr(tok, length(head) + 1)
          } else out = out tok
          tok = ""
        }
        out = out c
      }
      print out
    }'
}

rc=0
reported=0
det() {
  local name="$1" re="$2" allow="${3:-}" verdict="${4:-block}" scan hits one
  # The exemption is of the TOKEN, not of the LINE. The filter used to drop every line that
  # matched the allow, so an allowed address next to a foreign one saved them both, and the
  # main case needs NO declaration at all: `git@` is a COMMITTED allow, so a line saying
  # "clone from here, write to that address" - half of any setup documentation - came out
  # clean on every clone from the day the hooks are activated. Same for an internal IP next
  # to one of the documentation ranges. Instead the allowed occurrences alone are neutralised
  # and the pattern is looked for in what is left: it is the rule the personal guard already
  # uses for the clone URL, applied to every allow. (#50)
  #
  # The declared literals reach a detector only where there is already an allow to EXTEND,
  # and that is what keeps `private-key` unexemptable by construction: it is called with no
  # allow, so the declaration cannot reach it whatever anyone writes in `.kit-tier`. The
  # per-clone list needed a refusal branch to say the same thing; here there is nothing to
  # refuse, and the test that proves it exists anyway.
  # Both neutralising stages are checked on TWO things, and the second is the one that is
  # easy to leave out: the command must have SUCCEEDED, and the result must not be empty.
  # `$text` is not empty (checked above) and neither stage removes lines, so an empty result
  # means the stage did not run - but a stage that dies halfway prints part of the text and
  # exits non-zero, and on emptiness alone that reads as success while the detector looks at a
  # TRUNCATED input. Same species as #39, from the partial side. `pipefail` is on, so the
  # status of the assignment is the status of the pipeline.
  #
  # They exit 3 and not 1 for the reason every other refusal in this file does: it is this
  # guard refusing its own machinery, not a leak, so the remedy of a leak must not be printed
  # under it.
  scan="$text"
  if [ -n "$allow" ]; then
    # `$allow` is a LIST, one regex per line, and each one is a substitution of its own,
    # applied in sequence. Joining them with `|` into a single pass is what the shape before
    # this one did, and it stopped working the moment the allows got ANCHORED (#64): an anchor
    # consumes the character of context around the token, `sed` resumes scanning AFTER the
    # match, so the context the next allow needed has already been eaten and that allow does
    # not fire. Measured, on the two allows of the `email` detector: `<address>@example.com
    # git@<host>`, one space between them, came out BLOCKED - the domain match swallowed the
    # space, and `git@` no longer had the left boundary that says its local part is `git`.
    # In sequence there is no such thing: each pass leaves a SPACE where it neutralised, and
    # the pass after finds its boundary there.
    # `-r` is load-bearing and not a habit: without it `read` eats the backslashes, so
    # `192\.0\.2\.` would arrive as `192.0.2.` - a dot is any character - and `192.0.20.5`, a
    # public address, would be neutralised as if it were the documentation range. Measured.
    # The skip is on a BLANK line, not on an EMPTY one, and that is the whole of it (#389).
    # The two are different states and only one of them was covered: an EMPTY `$one` makes
    # `sed` refuse the expression, which trips the branch under it, so a blank line added
    # tomorrow would make this guard exit 3 on every commit instead of ignoring it - while a
    # line of SPACES is a perfectly valid expression, so it passed the old test and became a
    # live substitution, rewriting the text being scanned without anything saying so. Neither
    # shape has a case in the two lists below: this is robustness, and it is here because the
    # guard already existed and covered half of what it was written for.
    while IFS= read -r one; do
      case "$one" in *[![:space:]]*) ;; *) continue ;; esac
      if ! scan="$(printf '%s\n' "$scan" | sed -E "s${SEP}${one}${SEP} ${SEP}Ig" 2>/dev/null)" ||
         [ -z "$scan" ]; then
        echo "!!! privacy-precheck: neutralising the committed allows for the '$name' detector"
        echo "    did not produce the text to scan, so this detector would have looked at an"
        echo "    empty or truncated input and reported clean. Refusing. The allows it uses are"
        echo "    committed in this file, so what failed is 'sed' or this copy of the file:"
        echo "    check that 'sed' runs here, or recopy hooks/ from the kit."
        exit 3
      fi
    done <<EOF
$allow
EOF
    if [ -n "$ALLOW_LIT" ]; then
      if ! scan="$(printf '%s\n' "$scan" | neutralise_literals)" || [ -z "$scan" ]; then
        echo "!!! privacy-precheck: neutralising the values declared with 'allow:' in"
        echo "    $TIER_FILE did not produce the text to scan, so the '$name' detector would"
        echo "    have looked at an empty or truncated input and reported clean. Refusing:"
        echo "    check that 'awk' runs here, or recopy hooks/ from the kit."
        exit 3
      fi
    fi
  fi
  # the lines printed are the NEUTRALISED ones, i.e. what the detector actually looked at:
  # the allowed token is not the reason for the block, and showing it would get it declared
  # a second time without anything changing.
  hits="$(printf '%s\n' "$scan" | grep -nEi "$re" || true)"
  if [ -n "$hits" ]; then
    if [ "$verdict" = "block" ]; then
      echo "!!! leak: $name"; printf '%s\n' "$hits" | head -20; rc=1
    else
      # Regime 2 is «not at commit», not «never»: the on-demand pass over the content is
      # exactly where a personal-data finding is information instead of noise, so the audit
      # keeps looking and REPORTS. It does not fail, because there is nothing to stop - and
      # because an audit that refused here would refuse on the content the tier exists to
      # hold, which is the cost this whole regime removes.
      echo "report: $name (tier: private - reported, not blocking)"
      printf '%s\n' "$hits" | head -20; reported=1
    fi
  fi
}

# Which detectors run, and with which verdict. The boundary is the DESTINATION: a form cannot
# tell «personal data that should not be here» from «personal data that is here for work», so
# blocking on the form is worth its cost only where the content becomes more visible than it
# was. In a public tier every commit is a publication, so nothing changes there. In a private
# tier the commit is not such a boundary: the detectors leave the commit path, and in the
# `tree` audit - which is on demand, on the content, with a person reading the output - they
# report instead of blocking.
#
# What does NOT move is regime 1, and it is the half that gains weight from this: `private-key`
# below, and the per-clone denylist in `kit-precommit.sh`, which from today is the only
# blocking check on this repo's own tokens.
pd="block"
if [ "$tier" = "private" ]; then
  if [ "$mode" = "tree" ]; then pd="report"; else pd="off"; fi
fi
if [ "$pd" != "off" ]; then
  # THE COMMITTED ALLOWS ARE ANCHORED, each one on the boundary that competes with it, and
  # the anchor is what tells a token from a piece of a longer one. Without it the match was by
  # SUBSTRING, and since #50 the exemption is of the TOKEN: a wrong boundary does not merely
  # exempt too much, it eats a piece of a REAL address and what is left is not an address any
  # more, so no detector sees it. Measured on five shapes, every one of them `clean` before
  # these two lines existed: `birgit@<real domain>`, `info@testing-<real domain>`,
  # `info@localhostel-<real domain>`, `<user>@example.com.<real domain>`, and in the twin
  # detector a private network of 10/8 whose four octets end with `0.0.0.0`, itself a
  # committed allow. (#64)
  #
  # Which boundary competes with which:
  #
  #   - `git@` is a LOCAL PART, so it is anchored on the LEFT: what precedes it must not be
  #     ADDRESS material, or `git` is not the local part, it is one link of a longer chain. `@`
  #     belongs in that class and was missing from it (#386). A clone URL never carries an `@`
  #     in front of `git`, so what the old boundary exempted was not a clone URL at all: it was
  #     a handle. Measured on both sides - `@git@<real domain>` came out clean while
  #     `@<any other name>@<real domain>` blocked, i.e. an identity on a real domain was hidden
  #     by the accident of being called `git`. On the right there is nothing to anchor - the
  #     host of a clone URL is any host, and exempting it is the whole point of this allow.
  #   - the domains carry their own `@`, which anchors them on the left already, and are
  #     anchored on the RIGHT: what follows an allowed domain must not be ADDRESS material
  #     either. Domain is the obvious half - `@example.com` must not exempt
  #     `@example.com.<real domain>`. The rest of the class is not obvious and cost two
  #     measurements. First `_`, `+` and `%`, the three characters a local part has and a domain
  #     has not: with only the domain half, `x@example.com_@<real address>` came out clean,
  #     because the boundary swallowed a local part one character long and the address after it
  #     stopped being one. Then `@` itself (#386), the same mechanic as on the `git@` side:
  #     an allowed domain followed by `@` is not the end of an address, it is the first link of
  #     a chain, and eating that `@` took away the local part of the token after it. Measured:
  #     `x@example.com@<real domain>` came out clean, the foreign address being
  #     `example.com@<real domain>`. NOT the same as `x@example.com@<real address>`, which
  #     always blocked - there the `@` eaten is the one before the address, and the address is
  #     left whole.
  #
  #     What the two additions leave is a class that is exactly «not address material», i.e. the
  #     same alphabet `neutralise_literals` cuts its runs on, and that convergence is the rule
  #     rather than a coincidence to keep by hand: a boundary made of anything an address can
  #     contain is a boundary that can eat a piece of the address next door.
  #
  #     The `\.*` in front of that class has the same REASON as `core()` and NOT the same
  #     extent (#389), and the difference is worth the two lines because a reader who takes the
  #     equivalence at its word derives the rest of the rule from the wrong mechanism. The
  #     reason: an address ends with a letter or a digit, so a full stop after it is the end of
  #     a SENTENCE - without it `Scrivi a info@example.com.` was blocked on a domain this file
  #     exempts, which is prose, not a corner case. The extent: `core()` strips the WHOLE
  #     non-alphanumeric tail before comparing, this strips dots only. So the two diverge on
  #     exactly the characters that are address material and are not the dot - `-`, `_`, `%`,
  #     `+` and `@`, five of them - where a tail is exempt as a DECLARED value and blocking as a
  #     committed one. Measured on both mechanisms, on every tail listed by
  #     `test_il_bordo_destro_non_era_la_stessa_regola_di_core_che_ne_toglie_di_piu` in the
  #     suite: those five diverge, a run of dots of any length and every non-address character
  #     agree. Left as it is: `-` is defensible - a
  #     hyphen glued on says the domain continues - and widening this boundary is a change of
  #     behaviour on the seven domains this allow lists, to be re-measured one by one as #64
  #     did, which is not what a wrong comment costs.
  #   - the IPs are anchored on the LEFT only, and their class is NOT the one the two `email`
  #     allows use: `@` stays admitted there on purpose, and leaving it is the half of `#386` one
  #     must not apply for symmetry. What that fix took away was a boundary able to eat the `@` of
  #     an ADDRESS; in front of an IP there is no address to break, because an IP has no local
  #     part and the `email` pattern cannot end a match on a digit. So admitting `@` there hides
  #     nothing, while removing it would buy a block on `<x>@127.0.0.1`, i.e. on a loopback
  #     address this file exempts by default. The missing RIGHT anchor is a decision and not an
  #     oversight either: everything the right side can swallow stays inside the same reserved
  #     block. A longer last octet of `127.0.0.1` is still loopback, and of `192.0.2.` still the
  #     same documentation /24. A right anchor there would instead cost the SECOND documentation
  #     IP of a line: the anchor consumes the separator, so `127.0.0.1 0.0.0.0` would come out
  #     blocked. On the left the substring match was hiding real addresses instead, and `10.0.0.0`
  #     is the shape of it.
  #
  # The `^` alternative of the two left anchors cannot fire through either entry point, and
  # saying so is the point: in `staged` mode every scanned line begins with the space that
  # replaced git's `+`, in `tree` mode with `<path>:<line>:`. It is there so the rule stays
  # true of a text that arrives without a prefix, not because it guards anything today - and
  # a test that claimed to exercise it would be measuring nothing.
  #
  # WHAT THE TWO MECHANISMS STILL DO DIFFERENTLY, because the classes agreeing is not the same
  # as the mechanisms agreeing: the declared one compares against a whole RUN and blanks only
  # the value, this one blanks the match, context character included. That difference is the
  # reason the context character must not be anything an address can contain - consuming it
  # takes a piece of the token next door, and what is left is not an address any more, so no
  # detector sees it. That was `#386`, closed in both classes of the `email` detector; the
  # declared mechanism never
  # had it, because a run does not end where a value ends.
  #
  # `test` and `localhost` are NOT in this list any more, and they were. Anchored, neither can
  # exempt anything a detector reports: for the allow to fire, the character after it must not
  # be domain material, so the domain would be exactly `test`, with no dot - and with no dot
  # the `email` pattern below does not match. What was left to them is to HIDE, which is the
  # `#386` shape: measured then, `x@test@<real domain>` came out clean. An allow that can no
  # longer exempt and can still hide is not an allow. `#386` has since closed that road too, so
  # what is left to those two is nothing at all - which is not an argument for putting them
  # back: an allow that exempts nothing is a line with no work to do. The cost is named where
  # it falls: an address on `test.local` and one on `localhost.localdomain` are blocked from
  # today, and a repo that carries them by design declares them in `.kit-tier`, which is what
  # that file is for.
  #
  # The substitute stays a SPACE, and the anchor's context character goes with the token: no
  # detector has a space in its classes, so nothing can be composed across it, and what is
  # eaten is by construction not material for the detector that is running.
  det "email"     '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' '(^|[^A-Za-z0-9._%+@-])git@
@(example\.(com|org|net)|domain\.tld|github\.com|gitlab\.com|bitbucket\.org)\.*([^A-Za-z0-9._%+@-]|$)' "$pd"
  det "ipv4"      '([0-9]{1,3}\.){3}[0-9]{1,3}' '(^|[^0-9.])(127\.0\.0\.1|0\.0\.0\.0|192\.0\.2\.|198\.51\.100\.|203\.0\.113\.)' "$pd"
fi
det "private-key" 'BEGIN ([A-Z ]+)?PRIVATE KEY'

if [ "$rc" -eq 0 ]; then
  if [ "$reported" -ne 0 ]; then
    # Not "clean": nothing blocked, but something was found. Printing the clean line here
    # would make the two states indistinguishable to whoever reads only the last line.
    echo "OK: privacy-precheck ($mode): nothing blocking. The findings above are REPORTED and"
    echo "    not blocked, because this repo declares 'tier: private'."
  else
    echo "OK: privacy-precheck ($mode): clean"
  fi
fi
exit "$rc"

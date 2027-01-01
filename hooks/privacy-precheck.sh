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
# Exit:  0 nothing blocking · 1 a detector spoke (`leak:` above) · 3 this file refused to
#        answer - a declaration in `.kit-tier` it cannot resolve, the text to scan that could
#        not be read, a file that did not open, a stage that did not run - and the diagnosis
#        is this file's own, not a leak.
#        THREE DECLARED IS NOT THREE POSSIBLE: `bash` can end this script with a code of its
#        own (2 on a syntax error, and more), so the receiver needs a branch for what this
#        contract does NOT foresee, and `kit-precommit.sh` has one - it cannot fall onto a
#        foreseen case, or a failure arrives dressed as an ordinary diagnosis (#269).
# `+e` is written, not taken for granted: the environment of whoever commits can turn errexit on
# before the first line of this file (a `set -e` in the file `BASH_ENV` names, an exported
# `SHELLOPTS`). This file reads exit codes itself, and a `grep` that finds nothing exits 1:
# under errexit it ended there, and every clean commit was refused without a word.
set +e -uo pipefail
# The pathspecs of this file are written with git's magic (`:(exclude)`, `:(top)`, `:/`) and
# have to be read that way. The variables below change how git reads a pathspec, git hands
# them down to its hooks, and under them a pathspec of this file can name no file at all - a
# question git answers «nothing», with success. So they do not reach the git of this file.
unset GIT_LITERAL_PATHSPECS GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS
# The `grep` of macOS still adds to its arguments what this one says: a colour asked for there
# would end up in the text the detectors read a second time.
unset GREP_OPTIONS
# No argument means `staged`. An argument this file does not know, an empty one, or a second
# one, is refused below, once the functions exist: read as `staged`, a misspelt `tree` - or a
# variable that was meant to say `tree` and is empty - would run a different check from the
# one asked for.
case "$#" in 0) mode=staged ;; 1) mode="$1" ;; *) mode="" ;; esac

# WHAT THIS GUARD READS, for its own detectors and for the per-clone denylist of
# `kit-precommit.sh`, which asks this file for it (mode `added`, at the end of this block):
# one reader, so that the two layers cannot come to look at different things.
#
# Three populations, because one way of reading does not fit them all:
#
#   - TEXT, line by line. In `staged` mode the lines the commit ADDS, taken from the diff BY
#     POSITION: in `-U0` they come after an `@@` line and the headers of a file before the
#     first one, so a header is told from content by where it is and never by how it begins
#     (#1013). The diff is asked for in a fixed shape (`--no-color --no-ext-diff
#     --no-textconv`): what is parsed here must not depend on the git configuration of
#     whoever commits. Where that configuration converts a file for display (a `textconv`),
#     the lines the converted diff adds are read as well, and never instead: it is how the
#     text of a file encrypted with git-crypt is read on an unlocked clone, by every detector
#     but `private-key`: a file the repo holds encrypted is where a key belongs (#1286). In
#     `tree` mode every non-empty line of every versioned file.
#   - TEXT THAT GIT TREATS AS BINARY, of which a diff carries no line (#581): a file an
#     attribute declares binary, text in a two-byte encoding, text whose fields are
#     separated by NUL bytes. It is read WHOLE - «the lines a commit adds» is something only
#     a diff can say - line by line, by every detector, at each commit that touches it.
#   - EVERYTHING ELSE THAT IS BINARY, as runs of printable characters, and by `private-key`
#     alone. An address or an IP is a SHAPE, and compressed data produces short shapes by
#     chance; a key header is seventeen fixed characters and does not. This is a declared
#     limit, not a clean bill: in a file of this population the personal-data detectors and
#     the denylist do not look.
#
# WHICH FILE IS WHICH. Whether a file is binary is asked to git, with the question the diff
# itself answers, so that no file falls between the populations: `--numstat` in `staged`
# mode, attributes included, and `ls-files --eol` in `tree` mode. A file git calls binary
# and that carries no NUL byte is text. For one that does, `blob_kind` applies git's own
# test for text to what is left once the NULs are set aside - at most one non-printable
# byte every 128 - with one difference: the bytes 0x10-0x1F are not counted, because in a
# two-byte encoding they are half of the typographic quotes and dashes of ordinary prose.
# Text in a two-byte encoding whose letters are outside Latin-1 does not pass that test
# and is read as a binary: a declared limit.
#
# The NULs of a file that passes are removed where they are dense (a two-byte encoding
# has about one for every other byte). Where they are sparse each NUL is judged on its own:
# one that has another NUL two bytes away is half of a two-byte character and is removed (a
# tail in a two-byte encoding behind one-byte text reads only that way), and every other
# one is a line break (there it separates fields, and removing it would join two fields
# into one token).
#
# The binary files of a commit are counted, and those that stay binary are read, in ONE
# pass over all of them, not one file at a time: the cost of a commit must not grow with a
# process, or several, for every image it carries. `git cat-file --batch` writes them one
# after the other, each behind a line that says how long it is, and `blob_stats` and
# `labelled` follow that framing. A file that turns out to be text is then read on its own,
# and in `tree` mode the same framing is written here from the working copy, one file at a
# time: there the cost does grow with the number of those files.
#
# The tools that see arbitrary bytes run under `LC_ALL=C`, and so do the functions of this
# file that count or compare them: the patterns are ASCII, so nothing they match changes,
# and a byte sequence the locale cannot decode no longer makes a line disappear or join
# the next one.
#
# A SYMLINK is not followed: what the repo versions of a link is its target path, not the
# content found there, and that path is text, read by every detector. In `staged` mode the diff
# carries it as a line; in `tree` mode it is asked to the index, so a link that is broken, or
# that this working copy does not have, is read all the same (#1290).
#
# A FILE THAT IS THERE AND DOES NOT OPEN, in `tree` mode, is a refusal, whatever is in it: nobody
# has read it (#266). One that is NOT there - deleted, outside a sparse checkout, a folder or a
# link in its place - is an ordinary state of a working copy: it is counted, and the last line
# says how many were not read.
#
# A stage that does not run must not read as «nothing was added». So every stream that
# goes through external tools is announced by a line the shell writes itself (`OPENED`) and
# is closed by a sentinel line that travels THROUGH the tools, last: a tool that is missing,
# that prints nothing, or that dies halfway loses the sentinel, and `split_tags`, which
# receives everything, then prints no closing line of its own - which is what the shell
# requires before it scans. The line that opens a stream is written after a line break of
# its own, so that it stays a line even behind a stream that stopped in the middle of one,
# and the status of every pipeline is read as well. What all this does NOT prove is that a
# tool which ran to the end, and said it succeeded, did its job.
#
# A run shorter than MIN_RUN is dropped: the one detector that reads the runs is
# `private-key`, and its shortest match is seventeen characters.
MIN_RUN=17
SENTINEL='kit-precheck-end-of-stream'
OPENED='kit-precheck-stream-opens'
LISTED='kit-precheck-list-ends'
FILE_HEAD='kit-precheck-file'
TR_TO='\001\002\002\002\002\002\002\002\002\002\002\002'
# The paths of the files that have a `textconv` are arguments of a `git diff`, and a command
# line has a maximum length: they are handed over in lots of at most this many bytes.
TC_LOT=65536
opened() { printf '\n%s\n' "$OPENED"; }
# What the commit changes, asked from the root whatever `diff.relative` says: with that on, a
# run by hand from a subfolder got paths relative to it, and the files outside it not at all.
staged_diff() {
  git -c diff.relative=false -c core.quotePath=false diff --cached --no-color --no-ext-diff "$@"
}
# WHERE a line is. What a detector finds is never printed: a private key can sit whole on one
# line, and what this guard prints ends up in a terminal, in the log of a job, in a transcript.
# It prints the file and the line number instead, and hides the WHOLE line: a mask over the
# match alone would leave the rest of the key. In `staged` mode the lines do not carry their
# place, because a detector would read it as text. So, only when something was found, `collect`
# runs once more with `AT=1`, and for each line, in the same order, writes its place and not
# the line: `<r|c><TAB><path><TAB><number>`, where `c` is a line of a converted text and `r`
# any other one. `AT_PATH` is the file `prefixed` is reading.
AT=""; AT_PATH=""
# NOTE FOR WHOEVER EDITS THE AWK PROGRAMS BELOW: they live inside single shell quotes, so an
# apostrophe in a comment ends the program.
#
# <prefix> [n]: stdin to stdout, every non-empty line behind the prefix - and, with `n`,
# behind its line number and a colon as well, the way `grep -n` prints it. The LAST line,
# if it is the sentinel, passes as it is: only there, so a line of content that happens to
# read the same stays content.
prefixed() {
  KIT_S="$SENTINEL" KIT_P="$1" KIT_N="${2:-}" KIT_AT="$AT" KIT_F="${AT_PATH//[$'\n\t']/?}" LC_ALL=C awk '
    function emit(s) {
      n++
      if (s == "") return
      if (ENVIRON["KIT_AT"] != "") print substr(p, 1, 1) "r\t" ENVIRON["KIT_F"] "\t" n
      else if (numbered) print p n ":" s; else print p s
    }
    BEGIN { p = ENVIRON["KIT_P"]; numbered = (ENVIRON["KIT_N"] != "") }
    have { emit(prev) }
    { prev = $0; have = 1 }
    END { if (have) { if (prev == ENVIRON["KIT_S"]) print prev; else emit(prev) } }'
}
# <prefix> [c]: stdin is a `git diff -U0`, stdout the lines it adds, each behind the prefix.
# `c` says that the diff is a converted one. The path is on the `+++` line, between quotes if
# it is an odd one, with a tab after it if it has a space. No line of a diff can read
# like the sentinel: its headers do not, and its content begins with the sign of the change.
added_lines() {
  KIT_S="$SENTINEL" KIT_P="$1" KIT_AT="$AT" KIT_K="${2:-r}" LC_ALL=C awk '
    BEGIN { at = (ENVIRON["KIT_AT"] != "") }
    $0 == ENVIRON["KIT_S"] { print; next }
    /^diff / { h = 0; next }
    /^@@/ { h = 1; n = $3; sub(/^\+/, "", n); sub(/,.*/, "", n); next }
    !h && /^\+\+\+ / { f = substr($0, 5); sub(/\t$/, "", f); sub(/^"b\//, "\"", f); sub(/^b\//, "", f); next }
    !h || /^[-\\]/ { next }
    /^\+/ {
      if (at) print ENVIRON["KIT_P"] ENVIRON["KIT_K"] "\t" f "\t" n
      else print ENVIRON["KIT_P"] $0
    }
    { n++ }'
}
# stdin: text in which every NUL has become the byte 1. stdout: the same, with
# the byte 2 in place of each NUL that has another NUL two bytes away, i.e. of each half of
# a two-byte character - before it in the first expression, which runs twice because a
# match ends on the NUL the next one would begin with, and after it in the second.
N1=$'\001'
N2=$'\002'
nul_halves() {
  LC_ALL=C sed -E -e "s/$N1([^$N1$N2])([$N1$N2])/$N2\\1\\2/g" \
                  -e "s/$N1([^$N1$N2])([$N1$N2])/$N2\\1\\2/g" \
                  -e "s/([$N1$N2][^$N1$N2])$N1/\\1$N2/g"
}
# stdin: binary files, framed. stdout: their runs of printable characters, one a line. The
# lines of the framing and the sentinel are runs like the others, and long enough to stay.
# A NUL inside a run is judged the way `blob_lines` judges the sparse ones: half of a
# two-byte character goes, so that a key header written in a two-byte encoding is one run,
# and any other NUL ends the run - two strings a NUL separates are two strings, and read
# as one they could spell a header the file does not contain. NULs in a row count as one.
blob_runs() {
  LC_ALL=C tr -c '\000\011\040-\176' '\n' | LC_ALL=C tr -s '\000' | LC_ALL=C tr '\000' '\001' \
    | nul_halves | LC_ALL=C tr -d '\002' | LC_ALL=C tr '\001' '\n' | LC_ALL=C grep -aE ".{$MIN_RUN,}"
}
# stdin: files one after the other, each behind a line that ends with its length in bytes
# (`<id> blob <length>` as `git cat-file --batch` writes it, or the length alone) and
# followed by a line feed, then the sentinel. Before they get here `tr` has turned every
# NUL into the byte 1 and every byte that counts as non-printable into the byte 2, which
# keeps every length as it was (`TR_TO` spells the twelve bytes out: a repetition is not
# something every `tr` reads the same way). stdout, for each file: `<id> <length> <NULs>
# <non-printable> <crypt>` - the id is its position where the framing has none, and the last
# field is 1 if the file begins with the ten bytes git-crypt writes - then the sentinel. Any
# line that is not where the lengths say it must be is a failure, not a file.
blob_stats() {
  KIT_S="$SENTINEL" LC_ALL=C awk '
    BEGIN { c1 = sprintf("%c", 1); c2 = sprintf("%c", 2); st = 0 }
    function done_one() { print id, size, nul, ctl, crypt; st = 0 }
    ended { bad = 1; exit }
    st == 0 {
      if ($0 == ENVIRON["KIT_S"]) { ended = 1; next }
      m = split($0, h, " ")
      if (!(m == 1 || (m == 3 && h[2] == "blob")) || h[m] !~ /^[0-9]+$/) { bad = 1; exit }
      k++
      id = (m == 3) ? h[1] : k
      size = h[m] + 0; got = 0; nul = 0; ctl = 0; crypt = 0
      st = (size == 0) ? 2 : 1
      next
    }
    st == 1 {
      len = length($0)
      if (got + len > size) { bad = 1; exit }
      line = $0
      if (got == 0 && substr(line, 1, 10) == c1 "GITCRYPT" c1) crypt = 1
      nul += gsub(c1, "", line); ctl += gsub(c2, "", line)
      if (got + len == size) { done_one(); next }
      got += len + 1
      if (got == size) st = 2
      next
    }
    st == 2 { if ($0 != "") { bad = 1; exit } done_one(); next }
    END { if (bad || st != 0 || !ended) exit 1; print ENVIRON["KIT_S"] }'
}
# <length> <NULs> <non-printable>: how a file git treats as binary is to be read -
#   lines   no NUL byte: text as it is
#   dense   text once the NULs are removed
#   sparse  text once every NUL is a line break
#   binary  none of those
blob_kind() {
  local rest=$(($1 - $2))
  if [ "$2" -eq 0 ]; then kind=lines
  elif [ $(($3 * 128)) -gt "$rest" ]; then kind=binary
  elif [ $(($2 * 3)) -ge "$rest" ]; then kind=dense
  else kind=sparse
  fi
}
# <kind> <prefix> [n], stdin: a file that is text, then the sentinel. stdout: its lines.
# In a `sparse` file the NULs become the byte 1, `nul_halves` turns those with another NUL
# two bytes away into the byte 2, and then the bytes 2 go and the bytes 1 are line breaks.
blob_lines() {
  if [ "$1" = sparse ]; then
    LC_ALL=C tr '\000' '\001' | nul_halves \
      | LC_ALL=C tr -d '\002' | LC_ALL=C tr '\001' '\n' | prefixed "$2" "${3:-}"
  else LC_ALL=C tr -d '\000' | prefixed "$2" "${3:-}"
  fi
}
# <prefix> [link], stdin: a list `<line of the framing><TAB><path>`, one per binary file and in
# the order of the files, then the line `LISTED`, then what `blob_runs` printed. stdout:
# each run behind the prefix and the label of its file. In the label every character
# outside [A-Za-z0-9/._-] is replaced, on purpose: the detector reads the whole line, and
# a file name is not what is being scanned here. A line of the framing is recognised only
# where the next file is due, so a run that reads like one stays a run. With `link` the files
# are links and the lines are their targets, which every detector reads: there a dot between two
# digits of the label is replaced too, or the name `lib.so.1.2.3.4` would be an IP.
labelled() {
  KIT_S="$SENTINEL" KIT_L="$LISTED" KIT_P="$1" KIT_AT="$AT" KIT_W="${2:-binary}" LC_ALL=C awk '
    function handle(s) {
      if (i <= n && s == want[i]) { cur = lab[i]; i++ }
      else if (ENVIRON["KIT_AT"] != "") print p "r\t[" w ": " cur "]\t"
      else print p "[" w ": " cur "] " s
    }
    BEGIN { p = ENVIRON["KIT_P"]; w = ENVIRON["KIT_W"]; odd = "[^A-Za-z0-9/._-]"; i = 1 }
    !listed {
      if ($0 == ENVIRON["KIT_L"]) { listed = 1; next }
      t = index($0, "\t"); n++
      want[n] = substr($0, 1, t - 1); l = substr($0, t + 1); gsub(odd, "_", l)
      while (w == "link" && match(l, /[0-9]\.[0-9]/)) l = substr(l, 1, RSTART) "_" substr(l, RSTART + 2)
      lab[n] = l
      next
    }
    have { handle(prev) }
    { prev = $0; have = 1 }
    END { if (have) { if (prev == ENVIRON["KIT_S"]) print prev; else handle(prev) } }'
}
# stdin: what `collect` printed, i.e. streams of tagged lines, each between `OPENED` and
# the sentinel. An empty line is the line break `opened` writes, and no stage writes
# another: every line of content is behind a tag. stdout: the lines tagged `T`, then those
# tagged `C`, then those tagged `K`, without the tag, and then - only if every stream that was
# opened was closed, and no line is one this file did not write - a closing line: the
# sentinel followed by the bytes of each group and by the sum of the numbers tagged `M`, the
# files `tree` mode did not find on disk, or the sentinel alone with `plain`.
split_tags() {
  KIT_S="$SENTINEL" KIT_O="$OPENED" KIT_PLAIN="${1:-}" LC_ALL=C awk '
    $0 == "" { next }
    $0 == ENVIRON["KIT_O"] { if (open) bad = 1; open = 1; next }
    $0 == ENVIRON["KIT_S"] { if (!open) bad = 1; open = 0; next }
    { c = substr($0, 1, 1) }
    c == "T" { print substr($0, 2); tb += length($0); next }
    c == "C" { e[++ne] = substr($0, 2); eb += length($0); next }
    c == "K" { k[++nk] = substr($0, 2); kb += length($0); next }
    c == "M" { gone += substr($0, 2); next }
    { bad = 1 }
    END {
      if (bad || open) exit 1
      for (j = 1; j <= ne; j++) print e[j]
      for (j = 1; j <= nk; j++) print k[j]
      if (ENVIRON["KIT_PLAIN"] != "") print ENVIRON["KIT_S"]
      else print ENVIRON["KIT_S"] " " tb + 0 " " eb + 0 " " kb + 0 " " gone + 0
    }'
}
# What follows is shared by the two modes: `n_bin` files git treats as binary, their
# framing lines in `bin_head`, their paths in `bin_path`, and what `blob_stats` said of
# them on stdin. It sets `bin_kind` and `bin_crypt`, or fails if the answer is not about
# those files.
read_stats() {
  local id size nul ctl crypt j=0 ended=0
  while read -r id size nul ctl crypt; do
    if [ "$id" = "$SENTINEL" ]; then ended=1; break; fi
    [ "$j" -lt "$n_bin" ] || return 1
    [ "$id" = "${bin_id[$j]}" ] || return 1
    case "$size$nul$ctl" in ''|*[!0-9]*) return 1 ;; esac
    [ -n "$size" ] && [ -n "$nul" ] && [ -n "$ctl" ] || return 1
    case "$crypt" in 0|1) ;; *) return 1 ;; esac
    blob_kind "$size" "$nul" "$ctl"
    bin_kind[$j]="$kind"; bin_size[$j]="$size"; bin_crypt[$j]="$crypt"
    j=$((j + 1))
  done
  [ "$ended" = 1 ] && [ "$j" -eq "$n_bin" ]
}
# The list `labelled` wants, for the files whose kind is `binary`.
runs_list() {
  local j
  for ((j = 0; j < n_bin; j++)); do
    [ "${bin_kind[$j]}" = binary ] || continue
    printf '%s\t%s\n' "${bin_head[$j]}" "${bin_path[$j]//$'\n'/?}"
  done
  printf '%s\n' "$LISTED"
}
# The added lines of a converted diff, on stdout with the sentinel behind them, or a failure.
converted_diff() {   # <tag> <argument of git diff...>
  local tag="$1"
  shift
  { staged_diff -U0 --src-prefix=a/ --dst-prefix=b/ --textconv --submodule=short "$@" \
      && printf '%s\n' "$SENTINEL"; } | LC_ALL=C tr -d '\000' | added_lines "$tag" c
}
# stdin: paths, NUL-separated, asked from the current folder. stdout, for each and in the same
# order: 1 if the `.gitattributes` THIS COMMIT carries has git-crypt encrypt it, 0 if not.
# The question `kit-precommit.sh` asks, without the attributes of whoever commits - save for
# `.git/info/attributes`, which no option of git leaves out.
crypt_declared() {
  { GIT_ATTR_NOSYSTEM=1 git -c core.attributesFile=/dev/null check-attr --cached --stdin -z filter \
      && printf '%s\0' "$SENTINEL"; } | {
    local p a v
    while IFS= read -r -d '' p; do
      if ! IFS= read -r -d '' a; then [ "$p" = "$SENTINEL" ] || return 1; printf '%s\n' "$p"; return 0; fi
      IFS= read -r -d '' v || return 1
      case "$v" in git-crypt|git-crypt-*) echo 1 ;; *) echo 0 ;; esac
    done
    return 1
  }
}
# <text tag> <runs tag> <encrypted tag> <pathspec...>: `staged` mode. The third tag is for the
# text a conversion shows of a file whose staged blob is encrypted. An empty tag, second or
# third, means that nobody asked for those lines.
collect_staged() {
  local LC_ALL=C
  local ttag="$1" rtag="$2" ctag="$3" rec m dm ds st p i j ended n_all=0 n_bin=0 n_runs=0 stats kind
  local tc tc_rc tc_names a v top n_tc=0 src take lot_b part empty crypt=0 n_old=0 old=""
  local -a all_mode all_sha all_path all_src all_crypt bin_id bin_head bin_path bin_kind bin_size bin_crypt bin_at
  local -a tc_spec tc_from tc_tag tc_name lot
  shift 3
  opened
  { staged_diff -U0 --src-prefix=a/ --dst-prefix=b/ --no-textconv --submodule=short -- "$@" \
      && printf '%s\n' "$SENTINEL"; } | LC_ALL=C tr -d '\000' | added_lines "$ttag" || return 1
  # What the commit writes, file by file: the mode and the blob. A record of `--raw -z`
  # is `:<mode> <mode> <blob> <blob> <status>`, then the path, and with a rename or a
  # copy two paths, of which the second is the one written. The first is kept: the diff of
  # a renamed file is a diff only if git is told where the file comes from.
  ended=0
  while IFS= read -r -d '' rec; do
    if [ "$rec" = "$SENTINEL" ]; then ended=1; break; fi
    m="${rec#* }"; dm="${m%% *}"; m="${m#* }"; m="${m#* }"; ds="${m%% *}"; st="${m#* }"
    IFS= read -r -d '' p || return 1
    src=""
    case "$st" in R*|C*) src="$p"; IFS= read -r -d '' p || return 1 ;; esac
    all_mode[$n_all]="$dm"; all_sha[$n_all]="$ds"; all_path[$n_all]="$p"; all_src[$n_all]="$src"
    all_crypt[$n_all]=0
    n_all=$((n_all + 1))
  done < <(staged_diff --raw -z --no-abbrev --diff-filter=d --no-textconv -- "$@" \
             && printf '%s\0' "$SENTINEL")
  [ "$ended" = 1 ] || return 1
  [ "$n_all" -gt 0 ] || return 0
  # Which of those git treats as binary: the same files, in the same order.
  ended=0; j=0
  while IFS= read -r -d '' rec; do
    if [ "$rec" = "$SENTINEL" ]; then ended=1; break; fi
    p="${rec#*$'\t'}"; p="${p#*$'\t'}"
    if [ -z "$p" ]; then   # a rename or a copy: the source, then the destination
      IFS= read -r -d '' p || return 1
      IFS= read -r -d '' p || return 1
    fi
    [ "$j" -lt "$n_all" ] && [ "$p" = "${all_path[$j]}" ] || return 1
    case "$rec" in
      "-"$'\t'"-"$'\t'*)
        # A submodule that takes the place of a binary file has nothing to read here.
        if [ "${all_mode[$j]}" != 160000 ]; then
          bin_id[$n_bin]="${all_sha[$j]}"; bin_path[$n_bin]="$p"; bin_at[$n_bin]="$j"
          n_bin=$((n_bin + 1))
        fi ;;
    esac
    j=$((j + 1))
  done < <(staged_diff --numstat -z --diff-filter=d --no-textconv -- "$@" \
             && printf '%s\0' "$SENTINEL")
  [ "$ended" = 1 ] && [ "$j" -eq "$n_all" ] || return 1
  if [ "$n_bin" -gt 0 ]; then
    stats="$( { printf '%s\n' "${bin_id[@]}" | git cat-file --batch && printf '%s\n' "$SENTINEL"; } \
              | LC_ALL=C tr '\000\001-\007\013\016\017\177' "$TR_TO" | blob_stats )" || return 1
    read_stats <<< "$stats" || return 1
    for ((j = 0; j < n_bin; j++)); do
      [ "${bin_crypt[$j]}" = 0 ] || { all_crypt[${bin_at[$j]}]=1; crypt=1; }
    done
  fi
  # THE TEXT A CONVERSION SHOWS, read too. Where the configuration of this clone gives the
  # diff driver of a file a `textconv`, the diff above carries the blob as the commit writes
  # it and not what that program prints: for a file encrypted with git-crypt, on an unlocked
  # clone, the encrypted bytes and not the text - and that text is what this guard has always
  # read there. So for those files, and only for them, the lines the converted diff adds are
  # read as well. «As well» and not «instead»: a conversion shows what its program decides
  # to show, and what leaves this machine is the blob.
  #
  # Of a file the commit writes ENCRYPTED that text does not reach `private-key` (#1286): there
  # a key is where it belongs. Encrypted is said of the STAGED blob, by its first ten bytes,
  # and not of the file on disk or of the declaration alone, which must be there too. Those
  # bytes written by hand in front of a text do not hide it: the blob is read above and below
  # like any other, by every detector, and git-crypt does not open it, which is a refusal.
  #
  # A conversion that merges the lines of a file into one shows as added, at every change, a
  # value the file already had: the line IS a new one. It is a declared limit (#1297): on one
  # line there is no telling an old value from a new one.
  #
  # Which files: those whose `diff` attribute names a driver that has a `textconv`, and -
  # where the driver called `default` has one - those with no `diff` attribute at all, which
  # is the driver git gives them. A renamed file is asked for together with the path it
  # comes from: with the destination alone git would show the whole file as added, and a
  # rename would be refused for lines the commit does not add.
  tc="$(git config --get-regexp '^diff\..*\.textconv$')"
  tc_rc=$?
  # 0: there are some. 1: there are none. Anything else: the question failed.
  case "$tc_rc" in 0|1) ;; *) return 1 ;; esac
  if [ -n "$tc" ]; then
    tc_names=$'\n'
    while IFS= read -r v; do
      v="${v#diff.}"; tc_names="$tc_names${v%%.textconv *}"$'\n'
    done <<< "$tc"
    top="$(git rev-parse --show-toplevel)" && [ -n "$top" ] || return 1
    if [ "$crypt" = 1 ]; then
      ended=0; j=0
      while read -r v; do
        if [ "$v" = "$SENTINEL" ]; then ended=1; break; fi
        [ "$j" -lt "$n_all" ] || return 1
        [ "$v" = 1 ] || all_crypt[$j]=0
        j=$((j + 1))
      done < <(cd "$top" && printf '%s\0' "${all_path[@]}" | crypt_declared)
      [ "$ended" = 1 ] && [ "$j" -eq "$n_all" ] || return 1
    fi
    # The driver of each file: the answers come in the order of the questions, three fields
    # each, and the sentinel is looked for only where the last answer ends.
    ended=0; j=0
    while IFS= read -r -d '' p; do
      if [ "$j" -eq "$n_all" ]; then [ "$p" != "$SENTINEL" ] || ended=1; break; fi
      IFS= read -r -d '' a && IFS= read -r -d '' v || return 1
      [ "$p" = "${all_path[$j]}" ] || return 1
      take=0
      case "$tc_names" in *$'\n'"$v"$'\n'*) take=1 ;; esac
      if [ "$v" = unspecified ]; then
        case "$tc_names" in *$'\n'default$'\n'*) take=1 ;; esac
      fi
      v="$ttag"; [ "${all_crypt[$j]}" = 0 ] || v="$ctag"
      if [ "$take" = 1 ] && [ -n "$v" ]; then
        tc_spec[$n_tc]=":(top,literal)$p"; tc_from[$n_tc]=""; tc_tag[$n_tc]="$v"; tc_name[$n_tc]="$p"
        [ -z "${all_src[$j]}" ] || tc_from[$n_tc]=":(top,literal)${all_src[$j]}"
        n_tc=$((n_tc + 1))
      fi
      j=$((j + 1))
    done < <(printf '%s\0' "${all_path[@]}" | git -C "$top" check-attr --stdin -z diff \
               && printf '%s\0' "$SENTINEL")
    [ "$ended" = 1 ] || return 1
    # In lots, each a stream of its own and of one tag. A file and the path it comes from stay
    # in one lot. A lot is written only once it has been read to the end.
    #
    # To make a diff git converts the version of BEFORE too, and if that one does not convert
    # the whole lot fails: a commit that repairs a broken file, one that encrypts a file again
    # under another key, a merge after a change of key (#1297). So the files of a lot that
    # fails are read one by one, and one that fails alone is read against nothing, i.e. its
    # NEW version alone, every line of it as added: more than the commit adds, never less. If
    # that fails, the new version is what does not convert: nobody has read it, and it is a
    # refusal.
    i=0
    while [ "$i" -lt "$n_tc" ]; do
      lot=(); lot_b=0; j="$i"
      while [ "$j" -lt "$n_tc" ] && [ "${tc_tag[$j]}" = "${tc_tag[$i]}" ]; do
        a=$((${#tc_spec[$j]} + ${#tc_from[$j]} + 2))
        [ "${#lot[@]}" -eq 0 ] || [ $((lot_b + a)) -le "$TC_LOT" ] || break
        lot[${#lot[@]}]="${tc_spec[$j]}"
        [ -z "${tc_from[$j]}" ] || lot[${#lot[@]}]="${tc_from[$j]}"
        lot_b=$((lot_b + a)); j=$((j + 1))
      done
      if part="$(converted_diff "${tc_tag[$i]}" -- "${lot[@]}" 2>/dev/null)"; then
        opened; printf '%s\n' "$part"; i="$j"; continue
      fi
      empty="$(git hash-object -t tree --stdin < /dev/null)" && [ -n "$empty" ] || return 1
      while [ "$i" -lt "$j" ]; do
        lot=("${tc_spec[$i]}")
        [ -z "${tc_from[$i]}" ] || lot[1]="${tc_from[$i]}"
        if ! part="$(converted_diff "${tc_tag[$i]}" -- "${lot[@]}" 2>/dev/null)"; then
          if ! part="$(converted_diff "${tc_tag[$i]}" "$empty" -- "${tc_spec[$i]}")"; then
            # Said here, on stderr, because only here the cause is known: stdout is the text.
            echo "privacy-precheck: the 'textconv' that shows this file on this clone did not run," >&2
            echo "    or failed on the version this commit writes, so its text could not be read:" >&2
            printf '    - %s\n' "${tc_name[$i]//$'\n'/?}" >&2
            echo "    If git-crypt encrypts it, this clone may not have the key it is under. The" >&2
            echo "    programs are listed by: git config --get-regexp '^diff\..*\.textconv\$'" >&2
            return 1
          fi
          n_old=$((n_old + 1))
          [ "$n_old" -gt 5 ] || old="$old    - ${tc_name[$i]//$'\n'/?}"$'\n'
        fi
        opened; printf '%s\n' "$part"; i=$((i + 1))
      done
    done
    if [ "$n_old" -gt 0 ] && [ "$mode" = staged ] && [ -z "$AT" ]; then
      echo "privacy-precheck: the previous version of $n_old file(s) cannot be read here (it may be" >&2
      echo "    broken, or under another key), so every line of the new one was read as added:" >&2
      printf '%s' "$old" >&2
      [ "$n_old" -le 5 ] || echo "    - and $((n_old - 5)) more" >&2
    fi
  fi
  for ((j = 0; j < n_bin; j++)); do
    bin_head[$j]="${bin_id[$j]} blob ${bin_size[$j]}"
    if [ "${bin_kind[$j]}" = binary ]; then n_runs=$((n_runs + 1)); continue; fi
    opened
    AT_PATH="${bin_path[$j]}"
    { git cat-file blob "${bin_id[$j]}" && printf '\n%s\n' "$SENTINEL"; } \
      | blob_lines "${bin_kind[$j]}" "$ttag+" || return 1
  done
  if [ "$n_runs" -eq 0 ] || [ -z "$rtag" ]; then return 0; fi
  opened
  { runs_list
    { for ((j = 0; j < n_bin; j++)); do
        [ "${bin_kind[$j]}" != binary ] || printf '%s\n' "${bin_id[$j]}"
      done | git cat-file --batch && printf '\n%s\n' "$SENTINEL"; } | blob_runs
  } | labelled "$rtag" || return 1
}
# stdin: file names, NUL-separated. stdout: every non-empty line of those files the way
# `grep -nH` prints it, then the sentinel. The names go to `grep` after a `--`: a
# versioned file may be called like an option.
#
# `xargs` reports in one way every status that is not 0, and splits a long list in many calls: a
# `grep` that found no line (1, ordinary) and one that stopped on an error (2) looked the same
# from here. So each call tells them apart by itself, and on an error exits 255, which ends
# `xargs` there: some keep only the status of the last call (#266).
grep_lines() {
  LC_ALL=C xargs -0 sh -c 'grep -anHE -e . -- "$@"; [ $? -le 1 ] || exit 255' sh && printf '%s\n' "$SENTINEL"
}
# <path>, of a file git could not read in the working copy: true if there is no file there. False
# if there is one, or if a folder that does not open leaves that unknown.
off_disk() {
  local d="$1"
  [ ! -L "$1" ] || return 0
  [ ! -f "$1" ] || return 1
  while [ "$d" != "${d%/*}" ]; do
    d="${d%/*}"
    if [ -d "$d" ]; then [ -x "$d" ]; return; fi
  done
  return 0
}
# The files of `bin_path` one after the other, each behind its length and followed by a
# line feed: the framing `blob_stats` reads, written from the working copy.
tree_frames() {
  local j
  for ((j = 0; j < n_bin; j++)); do
    wc -c < "${bin_path[$j]}" && cat < "${bin_path[$j]}" && printf '\n' || return 1
  done
}
# The same for the files whose kind is `binary`, each behind the line `runs_list` names.
tree_run_frames() {
  local j
  for ((j = 0; j < n_bin; j++)); do
    [ "${bin_kind[$j]}" = binary ] || continue
    printf '%s\n' "${bin_head[$j]}" && cat < "${bin_path[$j]}" && printf '\n' || return 1
  done
}
# <tag>: the targets of the links `git ls-files` listed, from the blobs of the index: their sizes
# first, which the framing is recognised by, then the text.
tree_links() {
  local j n_bin=${#link_id[@]} stats kind
  local -a bin_id bin_head bin_path bin_kind bin_size bin_crypt
  bin_id=("${link_id[@]}"); bin_path=("${link_path[@]}")
  stats="$( { printf '%s\n' "${bin_id[@]}" | git cat-file --batch && printf '%s\n' "$SENTINEL"; } \
            | LC_ALL=C tr '\000\001-\007\013\016\017\177' "$TR_TO" | blob_stats )" || return 1
  read_stats <<< "$stats" || return 1
  for ((j = 0; j < n_bin; j++)); do
    bin_head[$j]="${bin_id[$j]} blob ${bin_size[$j]}"; bin_kind[$j]=binary   # for `runs_list`
  done
  opened
  { runs_list
    { printf '%s\n' "${bin_id[@]}" | git cat-file --batch && printf '%s\n' "$SENTINEL"; } | LC_ALL=C tr -d '\000'
  } | labelled "$1" link
}
# Sets `crypt_at` for the files the index holds encrypted and declares so, by their position in
# `git ls-files`. Only the files of `cand` are asked about.
tree_crypt() {
  local v j=0 ended=0 n_bin=0 stats kind
  local -a bin_id bin_kind bin_size bin_crypt bin_at
  while read -r v; do
    if [ "$v" = "$SENTINEL" ]; then ended=1; break; fi
    [ "$j" -lt "${#cand[@]}" ] || return 1
    if [ "$v" = 1 ]; then
      bin_at[$n_bin]="${cand[$j]}"; bin_id[$n_bin]="${cand_sha[$j]}"; n_bin=$((n_bin + 1))
    fi
    j=$((j + 1))
  done < <(printf '%s\0' "${cand_path[@]}" | crypt_declared)
  [ "$ended" = 1 ] && [ "$j" -eq "${#cand[@]}" ] || return 1
  [ "$n_bin" -gt 0 ] || return 0
  stats="$( { printf '%s\n' "${bin_id[@]}" | git cat-file --batch && printf '%s\n' "$SENTINEL"; } \
            | LC_ALL=C tr '\000\001-\007\013\016\017\177' "$TR_TO" | blob_stats )" || return 1
  read_stats <<< "$stats" || return 1
  for ((j = 0; j < n_bin; j++)); do crypt_at[${bin_at[$j]}]="${bin_crypt[$j]}"; done
}
# <text tag> <runs tag> <encrypted tag> <pathspec...>: `tree` mode. The third tag is for a file
# the repo holds encrypted and this working copy in the clear, as an unlocked clone does: what
# `private-key` may not read at a commit it does not read here either. Where the working copy
# too begins with the bytes of git-crypt, what is there is the blob, and it is read like any other.
collect_tree() {
  local LC_ALL=C
  local ttag="$1" rtag="$2" ctag="$3" rec info w p j ended=0 n_bin=0 n_runs=0 n_ls=0 stats kind tag
  local m sha last="" n_gone=0 n_shut=0 shut=""
  local -a texts ctexts cand cand_path cand_sha crypt_at all_kind all_p bin_id bin_head bin_path bin_kind bin_size bin_crypt bin_at
  local -a link_id link_path
  texts=(); ctexts=(); cand=(); cand_path=(); link_id=(); link_path=()
  shift 3
  # `<mode> <blob> <stage><TAB>i/<kind> w/<kind> attr/<...><TAB><path>`: what the index holds of
  # each file, and, after `w/`, what the working copy has there - nothing, where git did not read
  # a file.
  while IFS= read -r -d '' rec; do
    if [ "$rec" = "$SENTINEL" ]; then ended=1; break; fi
    m="${rec%% *}"; sha="${rec#* }"; sha="${sha%% *}"; rec="${rec#*$'\t'}"
    info="${rec%%$'\t'*}"; w="${info#* w/}"; w="${w%% *}"; p="${rec#*$'\t'}"
    case "$info" in   # binary in the index, and there is a file to read: it may be encrypted
      "i/-text "*)
        if [ -n "$w" ]; then
          j=${#cand[@]}; cand[$j]="$n_ls"; cand_path[$j]="$p"; cand_sha[$j]="$sha"
        fi ;;
    esac
    case "$m" in   # of a submodule, 160000, this repo holds no text
      120000) j=${#link_id[@]}; link_id[$j]="$sha"; link_path[$j]="$p" ;;
      100*)
        # In a conflict a path is listed once for each stage, and a stage can be a link: on disk
        # it is one file.
        if [ -n "$w" ] || [ "$p" = "$last" ]; then :
        elif off_disk "$p"; then n_gone=$((n_gone + 1))
        else
          n_shut=$((n_shut + 1))
          [ "$n_shut" -gt 5 ] || shut="$shut    - ${p//$'\n'/?}"$'\n'
        fi
        last="$p" ;;
    esac
    [ "$p" != "-" ] || p="./-"   # to `grep`, a file called `-` is its standard input
    all_kind[$n_ls]="$w"; all_p[$n_ls]="$p"
    n_ls=$((n_ls + 1))
  done < <(git ls-files -s --eol -z -- "$@" && printf '%s\0' "$SENTINEL")
  [ "$ended" = 1 ] || return 1
  if [ "$n_shut" -gt 0 ]; then
    # On stderr, because only here the cause is known: stdout is the text.
    echo "privacy-precheck: $n_shut versioned file(s) on disk cannot be opened, so nobody has read them:" >&2
    printf '%s' "$shut" >&2
    [ "$n_shut" -le 5 ] || echo "    - and $((n_shut - 5)) more" >&2
    echo "    Fix their permissions, or those of the folder they are in, and run this again." >&2
    return 1
  fi
  if [ "$n_gone" -gt 0 ]; then opened; printf 'M%s\n%s\n' "$n_gone" "$SENTINEL"; fi
  [ "${#link_id[@]}" -eq 0 ] || tree_links "$ttag" || return 1
  [ "${#cand[@]}" -eq 0 ] || tree_crypt || return 1
  for ((j = 0; j < n_ls; j++)); do
    p="${all_p[$j]}"
    case "${all_kind[$j]}" in
      '') ;;   # a link, a submodule, or a file the working copy does not have
      -text) bin_path[$n_bin]="$p"; bin_at[$n_bin]="$j"; n_bin=$((n_bin + 1)) ;;
      *) if [ "${crypt_at[$j]:-0}" = 1 ]; then ctexts+=("$p"); else texts+=("$p"); fi ;;
    esac
  done
  if [ "$n_bin" -gt 0 ]; then
    # `blob_stats` numbers the files from 1, in the order it meets them
    for ((j = 0; j < n_bin; j++)); do bin_id[$j]=$((j + 1)); done
    stats="$( { tree_frames && printf '%s\n' "$SENTINEL"; } \
              | LC_ALL=C tr '\000\001-\007\013\016\017\177' "$TR_TO" | blob_stats )" || return 1
    read_stats <<< "$stats" || return 1
    for ((j = 0; j < n_bin; j++)); do
      bin_head[$j]="$FILE_HEAD ${bin_id[$j]}"
      tag="$ttag"
      if [ "${crypt_at[${bin_at[$j]}]:-0}" = 1 ] && [ "${bin_crypt[$j]}" = 0 ]; then
        tag="$ctag"
        [ "${bin_kind[$j]}" != binary ] || bin_kind[$j]=none   # nobody but `private-key` reads the runs
      fi
      case "${bin_kind[$j]}" in
        lines) if [ "$tag" = "$ttag" ]; then texts+=("${bin_path[$j]}"); else ctexts+=("${bin_path[$j]}"); fi ;;
        binary) n_runs=$((n_runs + 1)) ;;
        none) ;;
        *)
          [ -n "$tag" ] || continue
          opened
          { cat && printf '\n%s\n' "$SENTINEL"; } < "${bin_path[$j]}" \
            | blob_lines "${bin_kind[$j]}" "$tag${bin_path[$j]//$'\n'/?}:" n || return 1 ;;
      esac
    done
    if [ "$n_runs" -gt 0 ] && [ -n "$rtag" ]; then
      opened
      { runs_list
        { tree_run_frames && printf '\n%s\n' "$SENTINEL"; } | blob_runs
      } | labelled "$rtag" || return 1
    fi
  fi
  if [ "${#ctexts[@]}" -gt 0 ] && [ -n "$ctag" ]; then
    opened
    printf '%s\0' "${ctexts[@]}" | grep_lines | LC_ALL=C tr -d '\000' | prefixed "$ctag" || return 1
  fi
  [ "${#texts[@]}" -gt 0 ] || return 0
  opened
  printf '%s\0' "${texts[@]}" | grep_lines | LC_ALL=C tr -d '\000' | prefixed "$ttag" || return 1
}
# <text tag> <runs tag> <encrypted tag> <pathspec...>: the text to scan, on stdout, each line
# behind the tag of its population, as streams that `split_tags` checks. A non-zero status means that
# a question to git failed: whoever calls must refuse, not scan what arrived.
collect() {
  if [ "$mode" = tree ]; then collect_tree "$@"; else collect_staged "$@"; fi
}
# What `split_tags` printed is in `$sel`: its last line says where each group of lines ends.
# Sets `text`, `crypttext`, `keytext` and `gone`, or fails if that line is not there or does not
# add up - which is the stream that did not arrive whole.
split_sel() {
  local LC_ALL=C
  local n=${#sel} last tb cb kb v
  last="${sel:$((n > 96 ? n - 96 : 0))}"
  last="${last##*$'\n'}"
  case "$last" in "$SENTINEL "*) ;; *) return 1 ;; esac
  read -r tb cb kb gone <<< "${last#"$SENTINEL "}"
  for v in "$tb" "$cb" "$kb" "$gone"; do case "$v" in ''|*[!0-9]*) return 1 ;; esac; done
  [ $((tb + cb + kb + ${#last})) -eq "$n" ] || return 1
  text=""; crypttext=""; keytext=""
  [ "$tb" -eq 0 ] || text="${sel:0:$((tb - 1))}"
  [ "$cb" -eq 0 ] || crypttext="${sel:$tb:$((cb - 1))}"
  [ "$kb" -eq 0 ] || keytext="${sel:$((tb + cb)):$((kb - 1))}"
}
# <lines> <lines>: the two one after the other, in `joined`; either can be empty.
join() {
  joined="$1"
  [ -z "$2" ] || { [ -z "$joined" ] && joined="$2" || joined="$joined"$'\n'"$2"; }
}
# <places> <groups>, stdin: what `grep -n` found. stdout: the place of each line, twenty at
# most, and never the line. The number `grep` gives is the position in <places>, of which only
# the lines of <groups> count, when it is not empty. In `tree` mode <places> is the text that was
# read: a line of it begins with its own place, and is cut at the first `:<number>:`, which in a
# file whose name contains one says less, not more. A value that is both in the blob and in the
# text a conversion shows of it is one place, the one in the blob: as many converted lines go
# as the blob has equal ones, and any further one is a place of its own.
places() {
  KIT_TREE="$([ "$mode" != tree ] || echo 1)" KIT_G="$2" LC_ALL=C awk '
    BEGIN { tree = (ENVIRON["KIT_TREE"] != ""); g = ENVIRON["KIT_G"] }
    FNR == 1 { file++ }
    file == 1 {
      if (g == "") at[++m] = $0
      else if (index(g, substr($0, 1, 1))) at[++m] = substr($0, 2)
      next
    }
    {
      c = index($0, ":"); t = substr($0, c + 1); p = substr($0, 1, c - 1); w = "(place not known)"; k = "r"; f = ""
      if (p in at) {
        l = at[p]
        if (!tree) {
          split(l, a, "\t"); k = a[1]; f = a[2]
          w = (a[3] == "") ? f : f ":" a[3]
          if (k == "c") w = w " (in the text its textconv shows)"
        }
        else if (match(l, /^\[(binary|link): [^]]*\]/)) w = substr(l, 1, RLENGTH)
        else if (match(l, /:[0-9]+:/)) w = substr(l, 1, RSTART + RLENGTH - 2)
      }
      n++; kind[n] = k; key[n] = f SUBSEP t; where[n] = w
      if (k == "r" && f != "") blob[key[n]]++
    }
    END {
      for (i = 1; i <= n; i++) {
        if (kind[i] == "c" && blob[key[i]]-- > 0) continue
        if (++shown <= 20) print "    " where[i] ": [value not shown]"
      }
      if (shown > 20) print "    and " shown - 20 " more"
    }' <(printf '%s\n' "${1:--}") -
}

case "$mode" in
  staged|tree) ;;
  added)
    # For `kit-precommit.sh` alone: the lines of the first two populations, everywhere in
    # the repo, each with the `+` of an added line, and then the sentinel as the last line.
    # No declaration of `.kit-tier` reaches this: the per-clone denylist is the regime that
    # does not move. On a failure nothing is said here: the layer that asked says it.
    collect T '' T :/ | split_tags plain || exit 3
    exit 0 ;;
  places)
    # For `kit-precommit.sh` alone: where the lines are that it found in the answer to `added`.
    # stdin is what `grep -n` printed of them.
    AT=1
    # The conversion programs do not get that stdin: one that reads it would empty the list.
    at="$(collect T '' T :/ < /dev/null | split_tags plain)" || exit 3
    places "$at" "" || exit 3
    exit 0 ;;
  *)
    echo "!!! privacy-precheck: usage: privacy-precheck.sh [staged|tree] - one argument at"
    echo "    most, and no other value. Refusing instead of running a check nobody asked for."
    exit 3 ;;
esac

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
# `kit-precommit.sh`. There the form is enough: in the clear there is no legitimate case to
# tell it apart from. The one there is, a key inside a file the commit writes encrypted, is
# told by the blob and not by the tier (#1286).
TIER_FILE=".kit-tier"
# Where every refusal of the declaration ends. In `tree` mode it comes before a single file has
# been read, and whoever asked for an audit has to be told that there was none (#254).
refuse() {
  [ "$mode" != tree ] || echo "    Nothing has been scanned: this is not a verdict on the tree."
  exit 3
}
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
# `-L` next to `-e`, which follows a link and is false on a dangling one (#267).
if [ "$TIER_IDX" != out-of-commit ] &&
   { [ -e "${top:-.}/$TIER_FILE" ] || [ -L "${top:-.}/$TIER_FILE" ] ||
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
  # Only a regular file is a declaration (#267), and git says which entry is one: the blob of a
  # symlink is the text of its TARGET, so a link pointing at a path named `tier: private` was read
  # as that declaration and switched the personal-data detectors off, with nothing readable on
  # disk; and a link to a file that does declare was refused for a typo the file does not have.
  # The one good mode is admitted instead of listing the bad ones. A directory, an unmerged path and
  # an untracked file have no entry at stage 0 with this name: the branches below answer those,
  # unless the disk has a link there, or the remedy of the untracked one, `git add`, would lead to
  # this refusal at the next commit.
  tier_mode="$(git ls-files -s --full-name -- ":(top)$TIER_FILE" 2>/dev/null |
    awk -F '\t' -v f="$TIER_FILE" '{ split($1, a, " "); if (a[3] == 0 && $2 == f) print a[1] }')"
  if [ -z "$tier_mode" ] && [ -L "${top:-.}/$TIER_FILE" ]; then tier_mode=120000; fi
  case "$tier_mode" in
    ''|100644|100755) ;;
    *)
      case "$tier_mode" in
        120000) tier_what="a symbolic link" ;;
        160000) tier_what="a submodule" ;;
        *)      tier_what="an entry of mode $tier_mode" ;;
      esac
      echo "!!! privacy-precheck: $TIER_FILE is $tier_what, not a file. The declaration is ONE"
      echo "    regular file at the root of the repo: what a link points at may exist on one"
      echo "    machine only, and git keeps its path, not that content. Refusing: this guard"
      echo "    would otherwise run under a regime nobody declared. Take it away with"
      echo "    'git rm --cached -f $TIER_FILE' if git tracks it, move it out of the way, and"
      echo "    write the declaration in a file: 'tier: public' or 'tier: private', then"
      echo "    'git add $TIER_FILE'."
      refuse ;;
  esac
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
      refuse
    fi
    echo "!!! privacy-precheck: $TIER_FILE is not tracked by git, so it is a per-clone"
    echo "    declaration: it would apply on this machine only, and no tool could report"
    echo "    its absence anywhere else. The tier is a property of the repo. Refusing:"
    tier_do=" and commit it"
    [ "$mode" != tree ] || tier_do=""
    echo "    'git add $TIER_FILE'$tier_do, or remove the file to mean 'public'."
    # The remedy above is the one git itself refuses in a tree that versions text BY
    # EXCEPTION (`*` plus a whitelist), where the declaration is swallowed by the catch-all.
    # Naming the two cases apart matters because the remedies differ: there, one exception
    # line in `.gitignore`; here, `git add`.
    if git check-ignore -q -- "${top:-.}/$TIER_FILE" 2>/dev/null; then
      echo "    A .gitignore rule ignores it, so that 'git add' will refuse it as well: a"
      echo "    tree that versions text by exception needs '!$TIER_FILE' among them."
    fi
    refuse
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
    refuse
  fi
  decl="$(git show ":$TIER_FILE" 2>/dev/null)"
  # An unstaged edit is not refused - it blocks no one's unrelated work - but it is not
  # silently ignored either: whoever changed the file would otherwise see the old regime
  # reported and conclude the declaration does not work. The wording covers the three states
  # `git diff` reports together (edited, removed, unreadable) instead of asserting the first:
  # measured on a `chmod 000` copy, which is not «edited» at all.
  if ! git diff --quiet -- ":(top)$TIER_FILE" 2>/dev/null; then
    tier_at="being committed"
    [ "$mode" != tree ] || tier_at="in the index"
    echo "privacy-precheck: the working copy of $TIER_FILE does not match the one $tier_at -"
    echo "    edited, removed, or unreadable. The version in the index applies, because the"
    echo "    tier is what the repo declares, not what one working copy says."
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
      # A byte order mark is invisible in an editor, where the line reads right (#267).
      case "$n$line" in 1$'\xef\xbb\xbf'*)
        echo "    The file starts with a byte order mark (BOM), which an editor does not show: save"
        echo "    it as UTF-8 without BOM." ;;
      esac
      # A value with a space in it also lands here, and it is the shape of an `allow:` that
      # someone wrote as a sentence. Saying so costs one line and saves the search for a
      # typo that is not there: an allow is ONE value, and a value has no spaces. It is
      # printed only where the line ACTUALLY looks like a declaration with a bad value - a
      # hint offered on a line that is not one asserts a shape nobody checked.
      if [[ "$line" =~ ^[[:space:]]*[A-Za-z0-9_-]+[[:space:]]*:[[:space:]]*[^[:space:]] ]]; then
        echo "    A value has no spaces: 'allow:' takes one value, on a line of its own."
      fi
      refuse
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
          refuse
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
            refuse ;;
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
          refuse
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
            refuse ;;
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
            refuse ;;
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
        refuse ;;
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
    refuse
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

# The tags of what `collect` prints: `T` is text every detector reads, `C` the text of a file
# the repo holds encrypted, which `private-key` does not read, and `K` is what
# `private-key` alone reads - the runs of the binary files, and whatever is under `.github/`.
# That folder stays out of what the personal-data detectors read: the configuration of a
# forge carries addresses and dotted version numbers by design, and blocking on them would
# stop ordinary commits. A private key has no such case.
unread() {
  echo "!!! privacy-precheck: reading what to scan did not succeed - a question to git failed,"
  echo "    a file did not open, or a tool this guard pipes the content through did not run to"
  echo "    the end - so the detectors would have looked at an empty or truncated input and"
  echo "    reported clean. Refusing: this is not a leak, and nothing has been scanned. If this"
  echo "    guard, git or a tool printed an error it is above; otherwise check that 'tr', 'awk',"
  echo "    'sed', 'wc', 'grep' and 'xargs' run here."
  exit 3
}
read_all() {
  # from the root, wherever this is run from: a run by hand from a subfolder said «clean» of the
  # whole commit having read that folder alone
  sel="$( { collect T K C :/ ':(top,exclude)hooks/' ':(top,exclude).github/' \
              && collect K K '' ':(top).github/'; } | split_tags )" \
    && split_sel
}
read_all || unread
# What was not read because it is not on this disk is said in the verdict itself, not above it.
not_here=""
[ "$gone" -eq 0 ] || not_here=", but $gone versioned file(s) are not on disk here and were not read"
# So is the per-clone denylist, whether or not this clone has one: at a commit another layer
# applies it, right after this one; behind `tree` there is nobody (#220).
no_deny=""
[ "$mode" != tree ] || no_deny=" (this audit does not read the per-clone denylist)"
if [ -z "$text" ] && [ -z "$crypttext" ] && [ -z "$keytext" ]; then
  echo "OK: privacy-precheck ($mode): nothing to scan$no_deny$not_here"; exit 0
fi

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
#
# The marker goes from all three groups of lines: a value that is in two of them must read the
# same, or `places` would count one place twice.
unmark() {   # <lines>: sets `stripped`, or refuses
  if ! stripped="$(printf '%s\n' "$1" | LC_ALL=C sed 's/^+/ /')" || [ -z "$stripped" ]; then
    echo "!!! privacy-precheck: neutralising the diff markers did not produce the text to"
    echo "    scan, so every detector would have looked at an empty or truncated input and"
    echo "    reported clean. Refusing: check that 'sed' runs here, or recopy hooks/ from the"
    echo "    kit."
    exit 3
  fi
}
if [ "$mode" != "tree" ]; then
  if [ -n "$text" ]; then unmark "$text"; text="$stripped"; fi
  if [ -n "$crypttext" ]; then unmark "$crypttext"; crypttext="$stripped"; fi
  if [ -n "$keytext" ]; then unmark "$keytext"; keytext="$stripped"; fi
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
# <what grep -n found>: prints the places. In `tree` mode a line says its own place, and it is
# asked to the line as it was read: the neutralised one may have lost the `:` behind the number.
# In `staged` mode the second reading runs once, at the first finding, and `T`, `C` and `K` say
# which group each place is of, in the order in which the groups were put one after the other.
at_read=""
show_places() {
  local want=TC
  [ "$name" != private-key ] || want=TK
  if [ "$mode" = tree ]; then
    printf '%s\n' "$1" | places "$text" "" || echo "    (the places could not be listed)"
    return 0
  fi
  if [ -z "$at_read" ]; then
    at_read="$( AT=1; read_all || exit 1
      [ -z "$text" ] || printf '%s\n' "$text" | LC_ALL=C sed 's/^/T/'
      [ -z "$crypttext" ] || printf '%s\n' "$crypttext" | LC_ALL=C sed 's/^/C/'
      [ -z "$keytext" ] || printf '%s\n' "$keytext" | LC_ALL=C sed 's/^/K/' )" || at_read="-"
  fi
  printf '%s\n' "$1" | places "$at_read" "$want" || echo "    (the places could not be listed)"
}
# <regex>: the lines of `scan` a detector matches, in `found`, as `grep -n` prints them. It
# fails if none does, and refuses if it could not look. The text is not an argument because
# every copy `bash` makes of a few megabytes costs about as much as the `grep` that reads them.
#
# `-a` and the C locale: a line is matched as bytes, whatever else it carries. The detector
# patterns are ASCII, so on text nothing changes.
#
# The status is read, not discarded: 1 is «no line matched», and anything above it is a
# `grep` that did not run, which must not read as a clean text. So is a `grep` that says it
# matched and prints nothing.
look() {
  local grc
  found="$(printf '%s\n' "$scan" | LC_ALL=C grep -a -nEi "$1")"
  grc=$?
  if [ "$grc" -gt 1 ] || { [ "$grc" -eq 0 ] && [ -z "$found" ]; }; then not_looked; fi
  # what was found counts whatever the status says: a line that is there is never a clean text
  [ -n "$found" ]
}
not_looked() {
  echo "!!! privacy-precheck: looking for '$name' in the text to scan did not succeed, so"
  echo "    this detector would have reported clean without having looked. Refusing: this is"
  echo "    not a leak. Check that 'grep' and 'awk' run here."
  exit 3
}
det() {
  local name="$1" re="$2" allow="${3:-}" verdict="${4:-block}" scan hits one pass found first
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
  # What they read is not empty (checked above) and neither removes lines, so an empty result
  # means the stage did not run - but a stage that dies halfway prints part of the text and
  # exits non-zero, and on emptiness alone that reads as success while the detector looks at a
  # TRUNCATED input. Same species as #39, from the partial side. `pipefail` is on, so the
  # status of the assignment is the status of the pipeline.
  #
  # They exit 3 and not 1 for the reason every other refusal in this file does: it is this
  # guard refusing its own machinery, not a leak, so the remedy of a leak must not be printed
  # under it.
  # Nothing of the first two populations in scope: there is no text for this detector, and
  # an empty input must not reach the stages below, which take an empty result for a stage
  # that did not run.
  [ -n "$text" ] || return 0
  # The detector looks at the whole text FIRST, and the stages below read only the lines it
  # matched: read whole, a few megabytes went through them twice, one character at a time, and
  # a single `allow:` made this guard almost three times slower (#1397). No leak is lost that
  # way, and the reason is the SPACE: every stage only puts a space where it neutralised, and the
  # pattern of a detector that has an allow neither matches a space nor asks what is around its
  # match, so what matches after a stage is a piece of the line that matched before it too. A
  # detector whose pattern admits a space, or has an anchor, must not be given an allow.
  scan="$text"
  look "$re" || return 0
  hits="$found"
  if [ -n "$allow" ]; then
    first="$found"
    if ! scan="$(printf '%s\n' "$first" | LC_ALL=C awk '{ print substr($0, index($0, ":") + 1) }')" || [ -z "$scan" ]; then
      not_looked
    fi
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
    #
    # Each pass is tried in the locale of whoever commits and, only if that fails, bytewise.
    # A `sed` that reads multibyte text gives up on a byte sequence the locale cannot decode,
    # and a line in another encoding is ordinary content: without the second attempt, on that
    # `sed` it would turn every such commit into the refusal below. The first attempt stays
    # because it is the one that keeps a multibyte character next to an allowed token whole
    # in the text the detector reads.
    while IFS= read -r one; do
      case "$one" in *[![:space:]]*) ;; *) continue ;; esac
      if { ! pass="$(printf '%s\n' "$scan" | sed -E "s${SEP}${one}${SEP} ${SEP}Ig" 2>/dev/null)" ||
           [ -z "$pass" ]; } &&
         { ! pass="$(printf '%s\n' "$scan" | LC_ALL=C sed -E "s${SEP}${one}${SEP} ${SEP}Ig" 2>/dev/null)" ||
           [ -z "$pass" ]; }; then
        echo "!!! privacy-precheck: neutralising the committed allows for the '$name' detector"
        echo "    did not produce the text to scan, so this detector would have looked at an"
        echo "    empty or truncated input and reported clean. Refusing. The allows it uses are"
        echo "    committed in this file, so what failed is 'sed' or this copy of the file:"
        echo "    check that 'sed' runs here, or recopy hooks/ from the kit."
        exit 3
      fi
      scan="$pass"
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
    look "$re" || return 0
    # The numbers are now positions among the lines of `first`: each goes back to its own.
    if ! hits="$(printf '%s\n' "$found" | LC_ALL=C awk '
        { c = index($0, ":") }
        NR == FNR { n[FNR] = substr($0, 1, c - 1); next }
        { print n[substr($0, 1, c - 1)] substr($0, c) }' <(printf '%s\n' "$first") -)" \
       || [ -z "$hits" ]; then
      not_looked
    fi
  fi
  if [ "$verdict" = "block" ]; then
    echo "!!! leak: $name"; show_places "$hits"; rc=1
  else
    # Regime 2 is «not at commit», not «never»: the on-demand pass over the content is
    # exactly where a personal-data finding is information instead of noise, so the audit
    # keeps looking and REPORTS. It does not fail, because there is nothing to stop - and
    # because an audit that refused here would refuse on the content the tier exists to
    # hold, which is the cost this whole regime removes.
    echo "report: $name (tier: private - reported, not blocking)"
    show_places "$hits"; reported=1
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
  if [ -n "$crypttext" ]; then plain="$text"; join "$text" "$crypttext"; text="$joined"; fi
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
  # replaced git's `+`, in `tree` mode with `<path>:<line>:` or a label in square brackets. It is
  # there so the rule stays true of a text that arrives without a prefix, not because it guards anything today - and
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
  [ -z "$crypttext" ] || text="$plain"
fi
# `private-key` is the one detector that also reads the runs of the binary files, and
# what the commit or the tree carries under `.github/`; and the one that does not read the
# text of a file the repo holds encrypted.
if [ -n "$keytext" ]; then join "$text" "$keytext"; text="$joined"; fi
det "private-key" 'BEGIN ([A-Z ]+)?PRIVATE KEY'

if [ "$rc" -eq 0 ]; then
  if [ "$reported" -ne 0 ]; then
    # Not "clean": nothing blocked, but something was found. Printing the clean line here
    # would make the two states indistinguishable to whoever reads only the last line.
    echo "OK: privacy-precheck ($mode): nothing blocking. The findings above are REPORTED and"
    echo "    not blocked, because this repo declares 'tier: private'$no_deny$not_here."
  else
    echo "OK: privacy-precheck ($mode): clean$no_deny$not_here"
  fi
elif [ "$gone" -gt 0 ]; then
  echo "privacy-precheck: $gone versioned file(s) are not on disk here and were not read"
fi
exit "$rc"

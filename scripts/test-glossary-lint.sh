#!/usr/bin/env bash
# Tests for skills/glossary-lint/glossary-lint.sh, the rename sweep: on a throwaway repo, the
# terms given as arguments are listed with file and line and the run exits 1; with no use
# left it exits 0; with no usable term (none, or only empty or hyphen-only ones) it prints
# its usage and exits 2; a term is matched as a whole word (also plural), literally when it
# holds regex metacharacters, across a hyphen or a line break in Markdown (also a blockquote)
# and in a shell # comment, and never in a fence, a code span, across a paragraph break,
# heading, list item or table row, in a GLOSSARY.md, under .beads/, docs/adr/ or
# docs/specs/; it ignores every _Avoid_ list; every installed awk gives the same output; a
# tree with nothing to scan exits 0 without reading stdin.
# Usage: scripts/test-glossary-lint.sh
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
lint=$repo_root/skills/glossary-lint/glossary-lint.sh
source "$repo_root/scripts/fixture-test-lib.sh"   # fx_scratch_dir, fx_git_repo, fx_check, fx_report_fails
fx_scratch_dir test-glossary-lint || exit 1

# run_lint <dir> <term>...: the lint's output, then its exit code on a last line
run_lint() { local d=$1 out rc; shift; out=$(cd "$d" && sh "$lint" "$@" 2>&1); rc=$?; printf '%s\n%s\n' "$out" "$rc"; }
exit_is() { [ "${2##*$'\n'}" = "$1" ]; }   # <code> <run_lint output>

# throwaway_repo <dir> <what>: an empty git repo at $scratch/<dir>, or the run ends on FAIL make <what>
throwaway_repo() { fx_git_repo "$scratch/$1" || { echo "FAIL make $2"; exit 1; }; }

repo=$scratch/repo
throwaway_repo repo "the throwaway repo"
# the glossary's own _Avoid_ list is not read: "blocker" is listed there and used in clean.md
printf '**Story**:\nA unit of work.\n_Avoid_: blocker\n' > "$repo/GLOSSARY.md"
printf 'The gate ticket waits.\nThe axb name.\nA blocker here.\n' > "$repo/clean.md"
printf 'This is a manual step.\nIt waits on a human ticket.\nIn the home base repo.\nSee a.b here.\nWritten in c++.\nTwo manual steps.\n' > "$repo/dirty.md"
mkdir -p "$repo/sub" "$repo/.beads" "$repo/sub/.beads" "$repo/docs/adr" "$repo/docs/specs" "$repo/sub/docs/adr"
printf 'A nested manual step.\n' > "$repo/sub/nested.md"
printf 'A manual step the tool wrote.\n' > "$repo/.beads/README.md"
printf 'A manual step the tool wrote.\n' > "$repo/sub/.beads/README.md"
printf 'A manual step in an ADR.\n' > "$repo/docs/adr/0001.md"
printf 'A manual step in a spec.\n' > "$repo/docs/specs/plan.md"
printf 'A manual step in a context ADR.\n' > "$repo/sub/docs/adr/0002.md"
mkdir -p "$repo/sub/docs/specs"
printf 'A manual step in a context spec.\n' > "$repo/sub/docs/specs/x.md"
printf 'A manual step in the glossary.\n' >> "$repo/GLOSSARY.md"
git -C "$repo" add -A

out=$(run_lint "$repo" "manual step" "human ticket" "home base" a.b c++)
fx_check "a leftover use makes the run exit 1" exit_is 1 "$out"
fx_check "a term is listed with its file and line" grep -qF 'dirty.md:1: "manual step"' <<<"$out"
fx_check "a second term is listed" grep -qF 'dirty.md:2: "human ticket"' <<<"$out"
fx_check "a third term is listed" grep -qF 'dirty.md:3: "home base"' <<<"$out"
fx_check "a plural use is listed" grep -qF 'dirty.md:6: "manual step"' <<<"$out"
fx_check "a term with a dot is matched literally" grep -qF 'dirty.md:4: "a.b"' <<<"$out"
fx_check "a term with + is matched literally" grep -qF 'dirty.md:5: "c++"' <<<"$out"
fx_check "a file in a subdirectory is scanned" grep -qF 'sub/nested.md:1: "manual step"' <<<"$out"
fx_check "a clean doc is not listed (a.b does not match axb)" eval '! grep -qF clean.md <<<"$out"'
fx_check "files under .beads/ are not scanned" eval '! grep -qF .beads/ <<<"$out"'
fx_check "files under docs/adr/ are not scanned" eval '! grep -qF docs/adr/ <<<"$out"'
fx_check "files under docs/specs/ are not scanned" eval '! grep -qF docs/specs/ <<<"$out"'
fx_check "files under a nested docs/specs/ are not scanned" eval '! grep -qF sub/docs/specs/ <<<"$out"'
fx_check "a GLOSSARY.md is not scanned" eval '! grep -qF GLOSSARY.md <<<"$out"'
fx_check "a word on the glossary's _Avoid_ list is not swept unless named" eval '! grep -qF blocker <<<"$out"'
fx_check "the hits are exactly the seeded ones" grep -qF 'glossary-lint: 7 use(s)' <<<"$out"

out=$(run_lint "$repo" "blocker")
fx_check "a named term is swept in every file but the glossary" grep -qF 'glossary-lint: 1 use(s)' <<<"$out"
fx_check "a named term is listed with its file and line" grep -qF 'clean.md:3: "blocker"' <<<"$out"

out=$(run_lint "$repo" "no such term")
fx_check "a term with no use left exits 0" exit_is 0 "$out"

out=$(run_lint "$repo")
fx_check "no term exits 2" exit_is 2 "$out"
fx_check "no term prints the usage" grep -qF 'usage: glossary-lint.sh <term>...' <<<"$out"

out=$(run_lint "$repo" "" "-" " ")
fx_check "an empty or hyphen-only term is no term: exit 2" exit_is 2 "$out"
fx_check "an empty or hyphen-only term prints the usage" grep -qF 'usage: glossary-lint.sh <term>...' <<<"$out"
out=$(run_lint "$repo" "" "manual step")
fx_check "an empty term beside a usable one is dropped" fx_eq "$(run_lint "$repo" "manual step")" "$out"
out=$(run_lint "$repo" $'manual step\n\nhuman ticket')
fx_check "a blank line inside one term argument makes no empty term" fx_eq "$(run_lint "$repo" "manual step" "human ticket")" "$out"

# every awk on this machine gives the default awk's output, through a PATH shim so the lint's
# own "awk" resolves to it; dynamic regexes differ between BSD awk, gawk, mawk and busybox
want=$(run_lint "$repo" "manual step" "human ticket" "home base" a.b c++)
for awk_name in /usr/bin/awk gawk mawk original-awk nawk busybox; do
  bin=$(command -v "$awk_name") || continue
  shim=$scratch/awk-${awk_name##*/}
  mkdir -p "$shim"
  if [ "$awk_name" = busybox ]; then printf '#!/bin/sh\nexec %s awk "$@"\n' "$bin" > "$shim/awk"; chmod +x "$shim/awk"
  else ln -sf "$bin" "$shim/awk"; fi
  alt=$(PATH=$shim:$PATH run_lint "$repo" "manual step" "human ticket" "home base" a.b c++)
  [ "$want" = "$alt" ] || {
    echo "glossary-lint under $awk_name differs:"; echo "$want" > "$shim.want"; echo "$alt" > "$shim.got"
    diff "$shim.want" "$shim.got"
  }
  fx_check "the lint under $awk_name gives the default awk's output" fx_eq "$want" "$alt"
done

# a repo whose only use is under .beads/ has no file to scan, so it exits 0 at once, never
# reading stdin: stdin is a pipe held open for 4s, so a lint that reads it takes that long
empty=$scratch/empty
throwaway_repo empty "the empty repo"
mkdir -p "$empty/.beads" && printf 'A manual step the tool wrote.\n' > "$empty/.beads/README.md"
git -C "$empty" add -A
exec 3< <(exec sleep 4 2>/dev/null); sleeper=$!
start=$SECONDS
out=$(cd "$empty" && sh "$lint" "manual step" <&3 2>&1; echo "rc=$?")
exec 3<&-; kill "$sleeper" 2>/dev/null
fx_check "a tree with its only use under .beads/ is clean (exit 0)" grep -qx 'rc=0' <<<"$out"
fx_check "an empty file list does not read stdin (exits at once)" test $((SECONDS - start)) -lt 2

# a term is caught however the prose breaks it: hyphenated, or split across a line break inside
# one paragraph (Markdown) or one comment block (shell #); the hit names the line the term
# starts on, also inside a blockquote. Fenced blocks, code spans, a paragraph break, a heading,
# a table row and a new list item keep a term from being read across the break.
shapes=$scratch/shapes
throwaway_repo shapes "the shapes repo"
printf 'A line.\nThe rules-doc says so.\n' > "$shapes/hyphen.md"
printf 'The old rules\ndoc says so.\n' > "$shapes/split.md"
printf '> The old rules\n> doc says so.\n' > "$shapes/quote.md"
printf '#!/bin/sh\n# The rules-doc says so.\n:\n# The old rules\n# doc says so.\n' > "$shapes/seeded.sh"
git -C "$shapes" add -A
out=$(run_lint "$shapes" "rules doc")
fx_check "a hyphenated term in prose is listed, naming its line" grep -qF 'hyphen.md:2: "rules doc"' <<<"$out"
fx_check "a term split across a line break in prose is listed, naming its first line" grep -qF 'split.md:1: "rules doc"' <<<"$out"
fx_check "a hyphenated term in a shell comment is listed" grep -qF 'seeded.sh:2: "rules doc"' <<<"$out"
fx_check "a term split across a shell comment block is listed" grep -qF 'seeded.sh:4: "rules doc"' <<<"$out"
fx_check "a term split across a blockquote's lines is listed, naming its first line" grep -qF 'quote.md:1: "rules doc"' <<<"$out"
fx_check "the five shapes are the only hits" grep -qF 'glossary-lint: 5 use(s)' <<<"$out"
git -C "$shapes" rm -q -f --cached hyphen.md split.md quote.md seeded.sh
rm "$shapes/hyphen.md" "$shapes/split.md" "$shapes/quote.md" "$shapes/seeded.sh"

printf 'The rules\n\ndoc after a blank line.\nThe rules\n- doc in a list item.\nThe rules\n`doc` in a span.\n```\nrules\ndoc\nrules-doc\n```\nA `rules-doc` span.\n## The rules\ndoc after a heading.\n| a | The rules\ndoc after a table row.\nThe rules\n## doc as a heading.\nThe rules\n| doc | as a table row.\n' > "$shapes/clean.md"
printf '# The rules\n:\n# doc across code.\n' > "$shapes/clean.sh"
git -C "$shapes" add -A
out=$(run_lint "$shapes" "rules doc")
fx_check "paragraph breaks, headings, list items, table rows, fences and code spans list nothing" exit_is 0 "$out"

fx_report_fails

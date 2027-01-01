#!/bin/sh
# glossary-lint: lists every prose use of the terms a rename retires, for the sweep that
# follows the rename. Run it by hand; make check does not run it (dev-g2eo).
#
# Usage: glossary-lint.sh <term>...
#
# Run from anywhere inside a git repo. A term is matched as given, so a multi-word term is
# one argument: glossary-lint.sh "rules doc" sub-orchestrator.
#
# Prose is tracked Markdown, minus GLOSSARY.md and GLOSSARY-MAP.md (where a retired term
# lives as an _Avoid_ entry), docs/adr/ and docs/specs/ (records that keep the words of
# their day, at the root or under any directory) and any .beads/ (tool-generated), plus doc
# comments in the languages listed in doc_prefix below (Rust /// and //! lines, shell #
# comment lines). A shell line counts when it starts with #, so a heredoc body line starting
# with # is searched and a trailing "cmd # comment" is not; doc_prefix is the knob. Fenced
# blocks and `code spans` are skipped: identifiers are not prose. A term matches literally,
# as a whole word with an optional s/es. A hyphen or a line break counts as the space of a
# multi-word term, so "rules-doc" and "rules" ending one line over "doc" starting the next
# both match "rules doc"; the line break joins only inside one paragraph or comment block (a
# blank line, heading, list item, table row, fence or non-comment line ends it; a list item
# can still start a join with its own continuation line), and the hit names the line the
# term starts on. A leading ">" is stripped from Markdown lines first, so a blockquote's
# lines join. Not handled: a Rust "///" line starting with "#" is read as a doc comment
# line, not a heading, so it does not end a join (headings are Markdown-only).
#
# An empty or hyphen-only term, also a blank line inside one argument, is dropped (on some
# awks it would match everywhere); a run left with no term, as when an unset variable is
# passed, is the usage error, not a clean sweep.
#
# Exit status: 0 no use left (or no file to scan), 1 uses found, 2 no usable term given.
set -eu
# The terms go through the environment: BSD awk rejects newlines in -v.
GLOSSARY_LINT_TERMS=$(for t in "$@"; do
  if [ -n "$(printf '%s' "$t" | tr -d '[:space:]-')" ]; then printf '%s\n' "$t"; fi
done)
if [ -z "$GLOSSARY_LINT_TERMS" ]; then
  echo "usage: glossary-lint.sh <term>..." >&2
  exit 2
fi
export GLOSSARY_LINT_TERMS
cd "$(git rev-parse --show-toplevel)"

files=$(git ls-files -- '*.md' '*.rs' '*.sh' \
  ':!GLOSSARY.md' ':!**/GLOSSARY.md' ':!GLOSSARY-MAP.md' \
  ':!docs/adr/' ':!**/docs/adr/**' ':!docs/specs/' ':!**/docs/specs/**' \
  ':!.beads/' ':!**/.beads/**')
# No files would leave awk reading stdin.
[ -n "$files" ] || exit 0

# shellcheck disable=SC2086 # $files is a newline-separated path list
exec awk '
# Doc-comment line prefixes by file extension. Extend per language.
function doc_prefix(file) {
  if (file ~ /\.rs$/) return "^[[:space:]]*//[/!] ?"
  if (file ~ /\.sh$/) return "^[[:space:]]*# ?"
  return ""
}
# A hyphen or a run of whitespace is one space, so a term matches hyphenated or spread over
# a line break; the ends are trimmed so a joined pair has exactly one space between.
function norm(s) {
  gsub(/[[:space:]-]+/, " ", s)
  gsub(/^ | $/, "", s)
  return s
}
# True when a Markdown line opens a block of its own: a heading or a table row, and with
# list_too a list item as well.
function block_start(t, list_too) {
  if (t ~ /^[[:space:]]*(#|\|)/) return 1
  return list_too && t ~ /^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]/
}
# True when term t appears in s as a whole word, optionally plural (s/es). Matched with
# index(), not a regex: a term may hold metacharacters (a.b, c++) that must match literally.
function has_word(s, t, cut,    i, at, rest) {
  at = 0
  while ((i = index(substr(s, at + 1), t)) > 0) {
    at += i
    # A cut > 0 is the length of the line before the join: only a match across it counts.
    if (cut > 0 && (at > cut || at + length(t) - 1 <= cut)) continue
    rest = substr(s, at + length(t))
    if (at > 1 && substr(s, at - 1, 1) ~ /[a-z0-9_]/) continue
    if (rest ~ /^(es|s)?([^a-z0-9_]|$)/) return 1
  }
  return 0
}
BEGIN {
  nt = split(ENVIRON["GLOSSARY_LINT_TERMS"], given, "\n")
  for (i = 1; i <= nt; i++) {
    key = norm(tolower(given[i]))
    if (key != "") shown[key] = given[i]
  }
  hits = 0
}
FNR == 1 { fence = 0; prev = ""; prefix = doc_prefix(FILENAME); md = FILENAME ~ /\.md$/ }
{
  text = $0
  if (!md) {
    if (prefix == "" || text !~ prefix || text ~ /^#!/) { prev = ""; next }
    sub(prefix, "", text)
  } else sub(/^[[:space:]]*>[[:space:]]?/, "", text)
  if (text ~ /^[[:space:]]*```/) { fence = !fence; prev = ""; next }
  if (fence) next
  # A code span leaves a mark, so the words either side of it never join into a term.
  gsub(/`[^`]*`/, "\001", text)
  cur = norm(tolower(text))
  # A blank line, a heading, a list item or a table row starts a new block: nothing carries
  # over from the line before. A heading or table row also ends the join after itself (brk);
  # a list item does not, so its continuation line still joins with it.
  brk = md && block_start(text, 0)
  if (cur == "" || (md && block_start(text, 1))) prev = ""
  for (t in shown) {
    line = 0
    if (has_word(cur, t, 0)) line = FNR
    else if (prev != "" && has_word(prev " " cur, t, length(prev))) line = FNR - 1
    if (line) {
      printf "%s:%d: \"%s\" is a retired term\n", FILENAME, line, shown[t]
      hits++
    }
  }
  prev = brk ? "" : cur
}
END {
  if (hits) { printf "glossary-lint: %d use(s)\n", hits; exit 1 }
}
' $files

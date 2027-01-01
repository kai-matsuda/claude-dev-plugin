#!/usr/bin/env bash
# PreToolUse hook on Bash (registered in hooks/hooks.json beside guard-rm.sh and guard-cd.sh):
# refuses a command holding an --include= or --exclude= flag whose value has an unquoted,
# unescaped glob character (*, ? or [), before it runs. Exit 2 refuses and the stderr line,
# which shows the quoted form of the flag, reaches the model; exit 0 lets the command through.
# The Bash tool runs zsh, which expands such a word before the command starts and fails the
# whole call with "no matches found" when nothing matches; nine agents hit it eleven times in
# INFRA-52 with the written rule in hand (dev-k4ru).
#
# Checked: every word of the command, in any position (after |, &&, ;, a newline, in a group),
# that starts with --include= or --exclude= once quotes and backslashes are read, and whose
# value has a glob character outside quotes and not backslash-escaped, so --include=*."md" is
# refused and --include="*".md, --include=\*.md and --include=Makefile pass. Skipped: single-
# and double-quoted text, comments and heredoc bodies (a commit message quoting the flag
# passes). Not checked: the --include *.md form with a space, a substitution inside double
# quotes or an unquoted heredoc body, $'...' strings, and a command string handed to another
# shell (bash -c "..."), which is quoted text here. The refusal names the first flag found.
# Tests: scripts/test-guard-glob.sh.
# Only the Bash tool is checked; input the hook cannot read passes, so a missing jq or awk never
# blocks every command.
set -u
export LC_ALL=C   # one byte per character
input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
command -v awk >/dev/null 2>&1 || exit 0
cmd=$(jq -r 'select(.tool_name == "Bash") | .tool_input.command | strings // empty' <<<"$input" 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

awk '
# end_word: close the word being built and refuse it when it is a flag with an unquoted glob
function end_word(   flag, value, shown) {
  if (inword) {
    flag = substr(lit, 1, 10)
    if ((flag == "--include=" || flag == "--exclude=") && lastglob > 10) {
      value = substr(lit, 11)
      gsub(/\047/, "\047\\\047\047", value)
      shown = flag "\047" value "\047"
      printf "guard-glob: refused an unquoted glob in %s: zsh expands it before the command starts and fails the whole call when nothing matches; quote it as %s\n", flag substr(lit, 11), shown > "/dev/stderr"
      refused = 1
    }
  }
  lit = ""; inword = 0; lastglob = 0
}
# skip_bodies: past the heredoc bodies owed at the newline ending at index i; returns the new index
function skip_bodies(s, i,   k, rest, nl, line, d) {
  for (k = 1; k <= nhd; k++) {
    while (i < length(s)) {
      rest = substr(s, i + 1)
      nl = index(rest, "\n")
      if (nl == 0) { line = rest; i = length(s) } else { line = substr(rest, 1, nl - 1); i += nl }
      if (hddash[k]) sub(/^\t+/, "", line)
      if (line == hd[k]) break
    }
  }
  nhd = 0
  return i
}
{ buf = buf $0 "\n" }
END {
  n = length(buf); q = ""; lit = ""; inword = 0; lastglob = 0; nhd = 0; refused = 0
  for (i = 1; i <= n && !refused; i++) {
    c = substr(buf, i, 1)
    if (q == "\047") {
      if (c == "\047") q = ""; else lit = lit c
      continue
    }
    if (q == "\"") {
      if (c == "\\") {
        nx = substr(buf, i + 1, 1)
        if (nx == "$" || nx == "`" || nx == "\"" || nx == "\\") { lit = lit nx; i++ } else lit = lit c
      } else if (c == "\"") q = ""
      else lit = lit c
      continue
    }
    if (c == "\\") {
      nx = substr(buf, i + 1, 1); i++
      if (nx != "\n") { lit = lit nx; inword = 1 }
    } else if (c == "\047" || c == "\"") { q = c; inword = 1 }
    else if (c == "\n") { end_word(); if (nhd > 0) i = skip_bodies(buf, i) }
    else if (c == " " || c == "\t" || c == ";" || c == "&" || c == "|" || c == "(" || c == ")" || c == ">") end_word()
    else if (c == "<") {
      end_word()
      if (substr(buf, i, 3) == "<<<") i += 2
      else if (substr(buf, i, 2) == "<<") {
        i += 2
        nhd++; hddash[nhd] = 0
        if (substr(buf, i, 1) == "-") { hddash[nhd] = 1; i++ }
        while (substr(buf, i, 1) == " " || substr(buf, i, 1) == "\t") i++
        d = ""
        while (i <= n && substr(buf, i, 1) !~ /[ \t\n;&|<>()]/) {
          c = substr(buf, i, 1)
          if (c != "\047" && c != "\"" && c != "\\") d = d c
          i++
        }
        hd[nhd] = d
        i--
      }
    }
    else if (c == "#" && !inword) { while (i < n && substr(buf, i + 1, 1) != "\n") i++ }
    else {
      if (c == "*" || c == "?" || c == "[") lastglob = length(lit) + 1
      lit = lit c; inword = 1
    }
  }
  if (!refused) end_word()
  exit refused ? 2 : 0
}
' <<<"$cmd"
rc=$?
[ "$rc" = 2 ] && exit 2
exit 0

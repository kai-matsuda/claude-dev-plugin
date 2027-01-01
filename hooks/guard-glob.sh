#!/usr/bin/env bash
# PreToolUse hook on Bash (registered in hooks/hooks.json beside guard-rm.sh and guard-cd.sh):
# refuses a command holding an --include= or --exclude= flag whose value has an unquoted,
# unescaped glob character (*, ? or [), before it runs. Exit 2 refuses and the stderr line,
# which shows the quoted form of the flag, reaches the model; exit 0 lets the command through.
# The Bash tool runs zsh, which expands such a word before the command starts and fails the
# whole call with "no matches found" when nothing matches; nine agents hit it eleven times in
# INFRA-52 with the written rule in hand (dev-k4ru).
#
# The scan reads the command as shell text with nesting: single and double quotes, $'...',
# backslashes, comments, heredoc bodies (also one inside a substitution), and the code inside
# $(...), backticks and double-quoted substitutions, which is scanned like the top level.
# Checked: every word of the command, in any position (after |, &&, ;, a newline, in a group
# or a substitution), that starts with --include= or --exclude= once quotes and backslashes are
# read, and whose value has a glob character outside quotes and not backslash-escaped, so
# --include=*."md" is refused and --include="*".md, --include=\*.md and --include=Makefile pass.
# Skipped, so text quoting the flag passes: quoted text, comments and heredoc bodies (a heredoc
# body is skipped whether its delimiter is quoted or not, so a substitution in an unquoted
# body is not scanned), the inside of ${...} and $((...)) or (( ... )) arithmetic, and the
# words of a [[ ... ]] test, whose == and =~ read the text as a pattern. In a value holding a
# live $ or backtick the refusal names the flag without a rewrite, since a single-quoted
# rewrite would freeze the variable.
# Not checked: the --include *.md form with a space, other flags (--exclude-dir=.work*), and a
# command string handed to another shell (bash -c "..."), which is quoted text here. Text the
# scan cannot pair (an unclosed quote, substitution or [[) passes rather than refusing on a
# guess. The refusal names the first flag found.
# Tests: scripts/test-guard-glob.sh.
# Only the Bash tool is checked; input the hook cannot read passes, so a missing jq or awk
# never blocks every command.
set -u
export LC_ALL=C   # one byte per character
input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
command -v awk >/dev/null 2>&1 || exit 0
cmd=$(jq -r 'select(.tool_name == "Bash") | .tool_input.command | strings // empty' <<<"$input" 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

awk '
# end_word: refuse the word built so far when it is a flag with an unquoted glob; returns the
# new [[ state, which a "[[" word opens and a "]]" word closes
function end_word(lit, lastglob, inword, inbrk,   flag, value, how) {
  if (!inword || refused) return inbrk
  if (lit == "[[") return 1
  if (lit == "]]") return 0
  if (inbrk) return inbrk
  flag = substr(lit, 1, 10)
  if ((flag == "--include=" || flag == "--exclude=") && lastglob > 10) {
    value = substr(lit, 11)
    if (index(value, "$") || index(value, "`")) how = "quote the glob characters of the value"
    else {
      gsub(/\047/, "\047\\\047\047", value)
      how = "quote it as " flag "\047" value "\047"
    }
    printf "guard-glob: refused an unquoted glob in %s: zsh expands it before the command starts and fails the whole call when nothing matches; %s\n", flag substr(lit, 11), how > "/dev/stderr"
    refused = 1
  }
  return inbrk
}
# skip_bodies: past the heredoc bodies owed at the newline at index s by the heredocs after
# base; returns the index of the newline ending the last delimiter line
function skip_bodies(base, s,   k, line) {
  for (k = base + 1; k <= nhd; k++) {
    while (s < n) {
      line = ""
      for (s++; s <= n && ch[s] != "\n"; s++) line = line ch[s]
      if (hddash[k]) sub(/^\t+/, "", line)
      if (line == hd[k]) break
    }
  }
  nhd = base
  return s
}
# arith_end: for the text after an opening "((" at index j, the index of the second ")" of the
# closing "))", or 0 when the parentheses do not close as arithmetic does
function arith_end(j,   depth) {
  depth = 0
  for (; j <= n; j++) {
    if (ch[j] == "(") depth++
    else if (ch[j] == ")") {
      if (depth > 0) depth--
      else return ch[j + 1] == ")" ? j + 1 : 0
    }
  }
  return 0
}
# parse_dollar: at a "$" followed by ( or {; leaves i on the last character of the construct
# and returns a placeholder for the word text. $(...) is scanned as code, $((...)) and ${...}
# are skipped
function parse_dollar(   j) {
  if (ch[i + 1] == "(") {
    if (ch[i + 2] == "(" && (j = arith_end(i + 3)) > 0) { i = j; return "$((..))" }
    i += 2; scan_code(")"); return "$(..)"
  }
  i += 2; skip_brace(); return "${..}"
}
# skip_brace: past the body of a ${...}, i after the "{"; leaves i on the closing "}"
function skip_brace(   c) {
  for (; i <= n && !refused; i++) {
    c = ch[i]
    if (c == "}") return
    if (c == "\\") i++
    else if (c == "\047") { for (i++; i <= n && ch[i] != "\047"; i++); }
    else if (c == "\"") parse_dq()
    else if (c == "`") { i++; scan_code("`") }
    else if (c == "$" && (ch[i + 1] == "(" || ch[i + 1] == "{")) parse_dollar()
  }
}
# parse_dq: a double-quoted string, i on the opening quote; leaves i on the closing quote and
# returns the text with a placeholder for each substitution
function parse_dq(   out, c, nx) {
  out = ""
  for (i++; i <= n && !refused; i++) {
    c = ch[i]
    if (c == "\"") return out
    if (c == "\\") {
      nx = ch[i + 1]
      if (nx == "$" || nx == "`" || nx == "\"" || nx == "\\") { out = out nx; i++ }
      else if (nx == "\n") i++
      else out = out c
    } else if (c == "$" && (ch[i + 1] == "(" || ch[i + 1] == "{")) out = out parse_dollar()
    else if (c == "`") { i++; scan_code("`"); out = out "`..`" }
    else out = out c
  }
  return out
}
# scan_code: shell code from index i up to the closer (")" or a backtick) or the end when the
# closer is empty; leaves i on the closer
function scan_code(closer,   c, nx, lit, inword, lastglob, inbrk, depth, base, d, j) {
  base = nhd; lit = ""; inword = 0; lastglob = 0; inbrk = 0; depth = 0
  for (; i <= n && !refused; i++) {
    c = ch[i]
    if (closer == "`" && c == "`") break
    if (closer == ")" && c == ")" && depth == 0) break
    if (c == "\\") {
      nx = ch[i + 1]; i++
      if (nx != "\n") { lit = lit nx; inword = 1 }
    } else if (c == "\047") {
      inword = 1
      for (i++; i <= n && ch[i] != "\047"; i++) lit = lit ch[i]
    } else if (c == "\"") {
      inword = 1; lit = lit parse_dq()
    } else if (c == "$" && ch[i + 1] == "\047") {
      inword = 1
      for (i += 2; i <= n && ch[i] != "\047"; i++) { if (ch[i] == "\\") i++; lit = lit ch[i] }
    } else if (c == "$" && (ch[i + 1] == "(" || ch[i + 1] == "{")) {
      inword = 1; lit = lit parse_dollar()
    } else if (c == "$") {
      inword = 1; lit = lit c; nx = ch[i + 1]
      if (nx ~ /[*@#?!$-]/) { lit = lit nx; i++ }
    } else if (c == "`") {
      inword = 1; i++; scan_code("`"); lit = lit "`..`"
    } else if (c == "\n") {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
      if (nhd > base) i = skip_bodies(base, i)
    } else if (c == "(" && ch[i + 1] == "(" && (j = arith_end(i + 2)) > 0) {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
      i = j
    } else if (c == "(") {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
      depth++
    } else if (c == ")") {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
      if (depth > 0) depth--
    } else if (c == " " || c == "\t" || c == ";" || c == "&" || c == "|" || c == ">") {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
    } else if (c == "<") {
      inbrk = end_word(lit, lastglob, inword, inbrk); lit = ""; inword = 0; lastglob = 0
      if (ch[i + 1] == "<" && ch[i + 2] == "<") i += 2
      else if (ch[i + 1] == "<") {
        i += 2
        nhd++; hddash[nhd] = 0
        if (ch[i] == "-") { hddash[nhd] = 1; i++ }
        while (ch[i] == " " || ch[i] == "\t") i++
        d = ""
        while (i <= n && ch[i] !~ /[ \t\n;&|<>()]/) {
          if (ch[i] != "\047" && ch[i] != "\"" && ch[i] != "\\") d = d ch[i]
          i++
        }
        hd[nhd] = d
        i--
      }
    } else if (c == "#" && !inword) {
      while (i < n && ch[i + 1] != "\n") i++
    } else {
      if (c == "*" || c == "?" || c == "[") lastglob = length(lit) + 1
      lit = lit c; inword = 1
    }
  }
  inbrk = end_word(lit, lastglob, inword, inbrk)
  nhd = base
}
{ buf = buf $0 "\n" }
END {
  n = split(buf, ch, ""); nhd = 0; refused = 0; i = 1
  scan_code("")
  exit refused ? 2 : 0
}
' <<<"$cmd"
rc=$?
[ "$rc" = 2 ] && exit 2
exit 0

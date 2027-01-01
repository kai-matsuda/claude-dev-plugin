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
# $(...), backticks and double-quoted substitutions, which is scanned like the top level (a
# case pattern's ) between case and esac does not close the substitution).
# Checked: every word of the command, in any position (after |, &&, ;, a newline, in a group
# or a substitution), that starts with --include= or --exclude= once quotes and backslashes are
# read, and whose value has a glob character outside quotes and not backslash-escaped, so
# --include=*."md" is refused and --include="*".md, --include=\*.md and --include=Makefile pass.
# Skipped, so text quoting the flag passes: quoted text, comments and heredoc bodies (a heredoc
# body is skipped whether its delimiter is quoted or not, so a substitution in an unquoted
# body is not scanned), the text of ${...}, $((...)), $[...] and (( ... )) (a substitution
# inside ${...} is scanned), and the words of a [[ ... ]] test, whose == and =~ read the text
# as a pattern; only an unquoted [[ in command position (first word, or after if, while, !
# and the like) opens the test. In a value holding a live $ or backtick the refusal names the
# flag without a rewrite, since a single-quoted rewrite would freeze the variable; in a value
# holding an unquoted { it asks for one flag per alternative, since zsh splits a brace list
# into words and grep does not expand braces.
# Not checked: the --include *.md form with a space, other flags (--exclude-dir=.work*), and a
# command string handed to another shell (bash -c "..."), which is quoted text here. Text the
# scan cannot pair (an unclosed quote, substitution or [[) passes rather than refusing on a
# guess. The refusal names the first flag found.
# Known misreads: a << outside $((...)), (( ... )) and $[...] that is not a heredoc, as in
# let x=1<<2, is read as one, so a bad flag on a later line passes (the lines up to a line equal
# to its delimiter are skipped, or all of them when none is); a [[ test after an env
# assignment or another word that is not a keyword (X=1 [[ $a == --include=*.md ]]) is read as
# plain arguments, so its pattern is refused.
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
# new [[ state, which an unquoted "[[" in command position (cmdpos) opens and an unquoted "]]"
# closes. brace: the word has an unquoted "{"
function end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace,   flag, value, how) {
  if (!inword || refused) return inbrk
  if (lit == "[[" && !quoted && cmdpos) return 1
  if (lit == "]]" && !quoted) return 0
  if (inbrk) return inbrk
  flag = substr(lit, 1, 10)
  if ((flag == "--include=" || flag == "--exclude=") && lastglob > 10) {
    value = substr(lit, 11)
    if (brace) how = "quote the glob characters of the value and give each {a,b} alternative its own flag, since zsh splits a brace list into separate words and grep does not expand braces"
    else if (index(value, "$") || index(value, "`")) how = "quote the glob characters of the value"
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
# is_open: the character after a "$" that opens a substitution, expansion or arithmetic
function is_open(c) { return c == "(" || c == "{" || c == "[" }
# parse_dollar: at a "$" followed by ( { or [; leaves i on the last character of the construct
# and returns a placeholder for the word text. $(...) is scanned as code; $((...)), $[...] and
# the text of ${...} are skipped, a substitution inside ${...} is scanned. indq: the construct
# sits in double quotes
function parse_dollar(indq,   j, depth) {
  if (ch[i + 1] == "(") {
    if (ch[i + 2] == "(" && (j = arith_end(i + 3)) > 0) { i = j; return "$((..))" }
    i += 2; scan_code(")"); return "$(..)"
  }
  if (ch[i + 1] == "[") {
    depth = 0
    for (i += 2; i <= n; i++) {
      if (ch[i] == "[") depth++
      else if (ch[i] == "]") { if (depth == 0) break; depth-- }
    }
    return "$[..]"
  }
  i += 2; skip_brace(indq); return "${..}"
}
# skip_brace: past the body of a ${...}, i after the "{"; leaves i on the closing "}". indq: the
# ${...} sits in double quotes, where an apostrophe is literal
function skip_brace(indq,   c) {
  for (; i <= n && !refused; i++) {
    c = ch[i]
    if (c == "}") return
    if (c == "\\") i++
    else if (c == "\047") { if (!indq) for (i++; i <= n && ch[i] != "\047"; i++); }
    else if (c == "\"") parse_dq()
    else if (c == "`") { i++; scan_code("`") }
    else if (c == "$" && is_open(ch[i + 1])) parse_dollar(indq)
  }
}
# parse_dq: a double-quoted string, i on the opening quote; leaves i on the closing quote and
# returns the text with a placeholder for each substitution. Plain runs are appended as one
# substring, since appending a character at a time copies the string each time
function parse_dq(   out, c, nx, st) {
  out = ""; st = i + 1
  for (i++; i <= n && !refused; i++) {
    c = ch[i]
    if (c == "\"") break
    if (c == "\\") {
      out = out substr(buf, st, i - st); nx = ch[i + 1]
      if (nx == "$" || nx == "`" || nx == "\"" || nx == "\\") { out = out nx; i++ }
      else if (nx == "\n") i++
      else out = out c
      st = i + 1
    } else if (c == "$" && is_open(ch[i + 1])) {
      out = out substr(buf, st, i - st); out = out parse_dollar(1); st = i + 1
    } else if (c == "`") {
      out = out substr(buf, st, i - st); i++; scan_code("`"); out = out "`..`"; st = i + 1
    }
  }
  return out substr(buf, st, i - st)
}
# heredoc_word: the delimiter word of a heredoc, i on its first character, quotes and
# backslashes read as the shell reads them; leaves i on the last character of the word
function heredoc_word(   d, c) {
  d = ""
  while (i <= n && index(" \t\n;&|<>()", ch[i]) == 0) {
    c = ch[i]
    if (c == "\047") { for (i++; i <= n && ch[i] != "\047"; i++) d = d ch[i] }
    else if (c == "\"") { for (i++; i <= n && ch[i] != "\""; i++) { if (ch[i] == "\\") i++; d = d ch[i] } }
    else if (c == "\\") { i++; d = d ch[i] }
    else d = d c
    i++
  }
  i--
  return d
}
# scan_code: shell code from index i up to the closer (")" or a backtick) or the end when the
# closer is empty; leaves i on the closer
function scan_code(closer,   c, nx, lit, inword, lastglob, inbrk, depth, base, j, s, quoted, brace, cmdpos, casedepth) {
  base = nhd; lit = ""; inword = 0; lastglob = 0; inbrk = 0; depth = 0
  quoted = 0; brace = 0; cmdpos = 1; casedepth = 0
  for (; i <= n && !refused; i++) {
    c = ch[i]
    if (closer == "`" && c == "`") break
    if (closer == ")" && c == ")" && depth == 0 && (casedepth == 0 || (cmdpos && !quoted && lit == "esac"))) break
    if (c == "\\") {
      nx = ch[i + 1]; i++
      if (nx != "\n") { lit = lit nx; inword = 1; quoted = 1 }
    } else if (c == "\047") {
      inword = 1; quoted = 1; s = i + 1
      for (i++; i <= n && ch[i] != "\047"; i++);
      lit = lit substr(buf, s, i - s)
    } else if (c == "\"") {
      inword = 1; quoted = 1; lit = lit parse_dq()
    } else if (c == "$" && ch[i + 1] == "\047") {
      inword = 1; quoted = 1
      for (i += 2; i <= n && ch[i] != "\047"; i++) { if (ch[i] == "\\") i++; lit = lit ch[i] }
    } else if (c == "$" && is_open(ch[i + 1])) {
      inword = 1; lit = lit parse_dollar(0)
    } else if (c == "$") {
      inword = 1; lit = lit c; nx = ch[i + 1]
      if (nx ~ /[*@#?!$-]/) { lit = lit nx; i++ }
    } else if (c == "`") {
      inword = 1; i++; scan_code("`"); lit = lit "`..`"
    } else if (index(" \t\n;&|<>()", c) > 0) {
      inbrk = end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace)
      if (inword) {
        if (cmdpos && !quoted) {
          if (lit == "case") casedepth++
          else if (lit == "esac" && casedepth > 0) casedepth--
        }
        if (quoted || index(" if then do else elif while until ! time { ", " " lit " ") == 0) cmdpos = 0
      }
      lit = ""; inword = 0; lastglob = 0; quoted = 0; brace = 0
      if (c == "\n") {
        cmdpos = 1
        if (nhd > base) i = skip_bodies(base, i)
      } else if (c == ";" || c == "|" || (c == "&" && ch[i - 1] != ">" && ch[i - 1] != "<")) cmdpos = 1
      else if (c == "(") {
        if (ch[i + 1] == "(" && (j = arith_end(i + 2)) > 0) i = j
        else { depth++; cmdpos = 1 }
      } else if (c == ")") {
        if (depth > 0) depth--
        cmdpos = 1
      } else if (c == "<") {
        if (ch[i + 1] == "<" && ch[i + 2] == "<") i += 2
        else if (ch[i + 1] == "<") {
          i += 2
          nhd++; hddash[nhd] = 0
          if (ch[i] == "-") { hddash[nhd] = 1; i++ }
          while (ch[i] == " " || ch[i] == "\t") i++
          hd[nhd] = heredoc_word()
        }
      }
    } else if (c == "#" && !inword) {
      while (i < n && ch[i + 1] != "\n") i++
    } else {
      if (c == "*" || c == "?" || c == "[") lastglob = length(lit) + 1
      else if (c == "{") brace = 1
      lit = lit c; inword = 1
    }
  }
  inbrk = end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace)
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

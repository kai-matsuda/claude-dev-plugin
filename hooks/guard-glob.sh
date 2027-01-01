#!/usr/bin/env bash
# PreToolUse hook on Bash (registered in hooks/hooks.json beside guard-rm.sh and guard-cd.sh):
# refuses a command holding an --include= or --exclude= flag whose value has an unquoted,
# unescaped glob character (*, ? or [), or an attached ( group, before it runs. Exit 2 refuses
# and the stderr line, which names the flag and, for a plain value only, shows its quoted form,
# reaches the model; exit 0 lets the command through.
# The Bash tool runs zsh, which expands such a word before the command starts and fails the
# whole call with "no matches found" when nothing matches; nine agents hit it eleven times in
# INFRA-52 with the written rule in hand (dev-k4ru).
#
# The scan reads the command as shell text with nesting: single and double quotes, $'...',
# backslashes, comments, heredoc bodies (also one inside a substitution), and the code inside
# $(...), backticks, double-quoted substitutions, subshells (...), =(...) and array literals,
# which is scanned like the top level. Each parenthesis level keeps its own case state, so the )
# that ends a case pattern, an optional ( before it, a case inside a case body and a ) straight
# after esac or ]] close only the level they belong to. A word followed by an empty () is a
# function definition when the word is letters, digits and the characters _ . : + - (as f(),
# name(), "f"() and f.g-h:i+j()), and so is a word after the function keyword; the command
# after it is in command position, so a [[ or case opening its body is recognised. Other
# spellings (my/f(), f@x(), function f g {) are not, and a [[ pattern opening such a body is
# refused.
# Checked: every word of the command, in any position (after |, &&, ;, a newline, in a group
# or a substitution), that starts with --include= or --exclude= once quotes and backslashes are
# read, and whose value has a glob character outside quotes and not backslash-escaped, or a (
# straight after word text (a zsh group or qualifier, as in *.(md|txt) or Makefile(N)), so
# --include=*."md" is refused and --include="*".md, --include=\*.md and --include=Makefile pass.
# Skipped, so text quoting the flag passes (bar the Known misreads below): quoted text,
# comments, the patterns of a case, and heredoc bodies (a heredoc body is skipped whether its
# delimiter is quoted or not, so a substitution in an unquoted body is not scanned), the text of ${...}, $((...)), $[...] and
# (( ... )) (a substitution inside ${...} is scanned), and the words of a [[ ... ]] test, whose
# == and =~ read the text as a pattern; only an unquoted [[ in command position (first word,
# or after if, while, !, and the like) opens the test.
# Rewrite: the refusal prints --flag='value' only when the value has nothing but letters,
# digits and the characters ._/*?[]!,+@%:=- outside quotes, no quoted glob character and no
# substitution or variable; then the single-quoted form gives grep the pattern the writer
# meant. For any other value (a live $ or backtick, any other unquoted character such as ~ ^
# # or }, or a quoted glob character) it names the flag and gives no rewrite; for a value with
# an unquoted { or an attached ( group it also advises one flag per alternative of a {a,b} or
# (a|b) list, since grep expands neither. That advice is conditional ("where it is a list") and
# does not apply to a qualifier such as (N), which has no alternatives.
# Not checked: the --include *.md form with a space, other flags (--exclude-dir=.work*), a
# command string handed to another shell (bash -c "..."), which is quoted text here, and a
# command inside $((...)) or (( ... )), whose text is skipped whole, so
# echo $(( $(grep -rl --include=*.md foo . | wc -l) + 1 )) passes. Text the scan cannot pair
# (an unclosed quote or [[) passes rather than refusing on a guess, but a flag seen before
# the missing close is still refused, as in echo $(grep --include=*.md x. The refusal names
# the first flag found. A ( after an env-style name= starts an array literal, which is
# scanned, not a group.
# Known misreads: a << outside $((...)), (( ... )) and $[...] that is not a heredoc, as in
# let x=1<<2, is read as one, so a bad flag on a later line passes (the lines up to a line equal
# to its delimiter are skipped, or all of them when none is); a heredoc whose operator and the
# closing ) of its subshell or substitution share a line has its body scanned; an empty case
# (case $x in esac; grep -r --include=*.md a .) is never closed, so the flag after it passes;
# a [[ test or case in a zsh form this scan does not know ({ ls } always { [[ $a ==
# --include=* ]] } and case $x { --include=*) echo y;; }) is read as plain arguments, so its
# pattern is refused; so is a flag after noglob, which turns the expansion off; a ( inside a
# quoted word inside an attached group is not paired, and a ( that a [[ pattern holds in a
# bracket expression ([[ $x =~ ^[(]a ]]) is taken for a group too, so the flags after it pass; a quote escaped with a backslash inside a backtick
# substitution inside double quotes ("`echo \"say --include=*.md\"`") is read as a literal
# quote, so the text is refused although it is quoted.
# Scan time is linear in the command for a long double-quoted or single-quoted string and
# quadratic (about 5 s at 400 KB) for one long heredoc line, $'...' string or unquoted word.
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
# closes. brace: the word has an unquoted "{", which zsh expands into separate words. wparen: a
# "(" is attached to the word, a glob group or qualifier that zsh expands. unsafe: the word has
# something a single-quoted rewrite would change, so the refusal gives no rewrite (an unquoted
# character other than a letter, digit or one of ._/*?[]!,+@%:=-; a substitution or variable; a
# quoted glob character)
function end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace, wparen, unsafe,   flag, value, how, list) {
  if (!inword || refused) return inbrk
  if (lit == "[[" && !quoted && cmdpos) return 1
  if (lit == "]]" && !quoted) return 0
  if (inbrk) return inbrk
  flag = substr(lit, 1, 10)
  if ((flag == "--include=" || flag == "--exclude=") && (lastglob > 10 || wparen)) {
    value = substr(lit, 11); list = brace || wparen
    if (list) how = "quote the glob characters of the value; where it is a {a,b} or (a|b) list, give each alternative its own flag, since grep expands neither"
    else if (unsafe) how = "quote the glob characters of the value"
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
# hasglob: the text holds a glob character
function hasglob(s) { return index(s, "*") || index(s, "?") || index(s, "[") }
# scan_code: shell code from index i up to the closer (")" or a backtick) or the end when the
# closer is empty; leaves i on the closer. Each call is one parenthesis level and keeps its own
# case state cs, one letter per open case: w (before its "in"), p (reading patterns) or b (in a
# body); a ( that opens a subshell or array starts a new level, so the ) ending a pattern and an
# esac are only ever matched against the cases of their own level
function scan_code(closer,   c, nx, lit, inword, lastglob, inbrk, base, j, d, s, t, quoted, brace, cmdpos, cs, top, unsafe, wparen, fnnext, fnname) {
  base = nhd; lit = ""; inword = 0; lastglob = 0; inbrk = 0
  quoted = 0; brace = 0; cmdpos = 1; cs = ""; unsafe = 0; wparen = 0; fnnext = 0
  for (; i <= n && !refused; i++) {
    c = ch[i]
    if (closer == "`" && c == "`") break
    if (closer == ")" && c == ")" && (!inbrk || (!quoted && lit == "]]")) && (cs == "" || (length(cs) == 1 && cmdpos && !quoted && lit == "esac"))) break
    if (c == "\\") {
      nx = ch[i + 1]; i++
      if (nx != "\n") {
        lit = lit nx; inword = 1; quoted = 1
        if (nx != "" && hasglob(nx)) unsafe = 1
      }
    } else if (c == "\047") {
      inword = 1; quoted = 1; s = i + 1
      for (i++; i <= n && ch[i] != "\047"; i++);
      t = substr(buf, s, i - s); lit = lit t
      if (hasglob(t)) unsafe = 1
    } else if (c == "\"") {
      inword = 1; quoted = 1; t = parse_dq(); lit = lit t
      if (hasglob(t) || index(t, "$") || index(t, "`")) unsafe = 1
    } else if (c == "$" && ch[i + 1] == "\047") {
      inword = 1; quoted = 1; unsafe = 1
      for (i += 2; i <= n && ch[i] != "\047"; i++) { if (ch[i] == "\\") i++; lit = lit ch[i] }
    } else if (c == "$" && is_open(ch[i + 1])) {
      inword = 1; unsafe = 1; lit = lit parse_dollar(0)
    } else if (c == "$") {
      inword = 1; unsafe = 1; lit = lit c; nx = ch[i + 1]
      if (nx ~ /[*@#?!$-]/) { lit = lit nx; i++ }
    } else if (c == "`") {
      inword = 1; unsafe = 1; i++; scan_code("`"); lit = lit "`..`"
    } else if (c == "(" && inword && ch[i + 1] == ")" && lit ~ /^[A-Za-z0-9_][A-Za-z0-9_.:+-]*$/) {
      # name() starts a function definition: its body is code, in command position
      i++; lit = ""; inword = 0; lastglob = 0; quoted = 0; brace = 0; unsafe = 0; wparen = 0; fnnext = 0; cmdpos = 1
    } else if (c == "(" && inword && lit != "=" && lit !~ /^[A-Za-z_][A-Za-z0-9_]*\+?=$/) {
      # a ( straight after word text is a glob group or qualifier of the word, as in *.(md|txt)
      d = 1
      for (j = i + 1; j <= n && d > 0; j++) { if (ch[j] == "(") d++; else if (ch[j] == ")") d-- }
      lit = lit substr(buf, i, j - i); i = j - 1; wparen = 1; unsafe = 1
    } else if (index(" \t\n;&|<>()", c) > 0) {
      top = substr(cs, length(cs), 1)
      if (top != "p") inbrk = end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace, wparen, unsafe)
      if (inword) {
        fnname = fnnext; fnnext = 0
        if (!quoted) {
          if (top == "w" && lit == "in") cs = substr(cs, 1, length(cs) - 1) "p"
          else if (cmdpos && top != "p" && lit == "case") cs = cs "w"
          else if (cmdpos && lit == "esac" && cs != "") cs = substr(cs, 1, length(cs) - 1)
          else if (cmdpos && lit == "function") fnnext = 1
        }
        if (!fnname && (quoted || index(" if then do else elif while until ! time { function ", " " lit " ") == 0)) cmdpos = 0
      }
      lit = ""; inword = 0; lastglob = 0; quoted = 0; brace = 0; unsafe = 0; wparen = 0
      if (c == "\n") {
        cmdpos = 1
        if (nhd > base) i = skip_bodies(base, i)
      } else if (c == ";") {
        cmdpos = 1
        nx = ch[i + 1]
        if (cs != "" && (nx == ";" || nx == "&" || nx == "|")) { i++; cs = substr(cs, 1, length(cs) - 1) "p" }
      } else if (c == "|" || (c == "&" && ch[i - 1] != ">" && ch[i - 1] != "<")) cmdpos = 1
      else if (c == "(") {
        if (top == "p") cmdpos = 0
        else if (ch[i + 1] == "(" && (j = arith_end(i + 2)) > 0) i = j
        else if (!inbrk) { i++; scan_code(")"); cmdpos = 1 }
      } else if (c == ")") {
        if (top == "p") cs = substr(cs, 1, length(cs) - 1) "b"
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
    } else if (c == "#" && !inword && !(inbrk && ch[i - 1] == "(")) {
      while (i < n && ch[i + 1] != "\n" && !(closer == "`" && ch[i + 1] == "`")) i++
    } else {
      if (c == "*" || c == "?" || c == "[") lastglob = length(lit) + 1
      else if (c == "{") brace = 1
      if (c !~ /[A-Za-z0-9]/ && index("._/*?[]!,+@%:=-", c) == 0) unsafe = 1
      lit = lit c; inword = 1
    }
  }
  inbrk = end_word(lit, lastglob, inword, inbrk, quoted, cmdpos, brace, wparen, unsafe)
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

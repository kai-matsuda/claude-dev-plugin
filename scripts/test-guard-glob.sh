#!/usr/bin/env bash
# Tests for hooks/guard-glob.sh, the PreToolUse hook on Bash that refuses an unquoted glob
# passed as an --include= or --exclude= flag. The Bash tool runs zsh, which expands the glob
# before the command starts and fails the whole call when nothing matches (dev-k4ru, INFRA-52).
# Each case feeds the hook the tool-input JSON Claude Code sends and asserts the exit code: 2
# refuses the command before it runs, 0 lets it through. A refuses row also reads the message
# for the text it names, a refuses_without row for a text it must not hold and a refuses_ending
# row for the text it ends with. The cases with no jq or no awk on the PATH run the hook under
# a PATH that holds only bash, cat and the other tool.
# Usage: scripts/test-guard-glob.sh
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hook=$repo_root/hooks/guard-glob.sh
source "$repo_root/scripts/fixture-test-lib.sh"   # fx_check, fails, fx_report_fails

# hook_json <json>: run the hook on that stdin; prints the exit code
hook_json() { "$hook" <<<"$1" >/dev/null 2>&1; echo $?; }
# tool_json <tool name> <command>: the tool input Claude Code sends for that command, which goes
# to jq on stdin because Linux refuses a single argument over 128 KB
tool_json() { printf '%s' "$2" | jq -Rsc --arg tool "$1" '{tool_name: $tool, tool_input: {command: .}}'; }
# hook_rc <tool name> <command>: run the hook on that command; prints the exit code
hook_rc() { hook_json "$(tool_json "$1" "$2")"; }
# expect <expected exit code> <command>: on the Bash tool
expect() {
  local rc shown; rc=$(hook_rc Bash "$2"); shown=${2//$'\n'/\\n}
  if [ "$rc" = "$1" ]; then echo "ok   exit $1: $shown"; else echo "FAIL exit $rc, want $1: $shown"; fails=$((fails+1)); fi
}
# refusal_msg <command>: the text the hook prints to stderr for that command
refusal_msg() { "$hook" <<<"$(tool_json Bash "$1")" 2>&1 >/dev/null; }
# refusal_check <holds|lacks|ends> <text> <command>: exit 2, and the message holds the text,
# lacks it, or ends with it
refusal_check() {
  local rc msg shown ok=0; rc=$(hook_rc Bash "$3"); msg=$(refusal_msg "$3"); shown=${3//$'\n'/\\n}
  case $1 in
    holds) [[ $msg == *"$2"* ]] && ok=1 ;;
    lacks) [[ $msg != *"$2"* ]] && ok=1 ;;
    ends)  [[ $msg == *"$2" ]] && ok=1 ;;
  esac
  if [ "$rc" = 2 ] && [ "$ok" = 1 ]; then echo "ok   refused, message $1 $2: $shown"; else echo "FAIL exit $rc, want 2 with the message to $1 $2 (message: $msg): $shown"; fails=$((fails+1)); fi
}
# refuses <text the message holds> <command>
refuses() { refusal_check holds "$1" "$2"; }
# refuses_without <text the message lacks> <command>
refuses_without() { refusal_check lacks "$1" "$2"; }
# refuses_ending <suffix> <command>
refuses_ending() { refusal_check ends "$1" "$2"; }

# refused: an unquoted glob in either flag
refuses "--include='*.md'" 'grep -r --include=*.md foo .'
refuses "--exclude='*.log'" 'grep -r --exclude=*.log foo .'
refuses "--include='*.md'" 'grep -r --include=*.md --exclude=*.tmp foo .'
# zsh glob characters: *, ? and a [ class
refuses "--include='?.md'" 'grep -r --include=?.md foo .'
refuses "--include='[ab].md'" 'grep -r --include=[ab].md foo .'
refuses "--exclude='file?.txt'" 'grep -r --exclude=file?.txt foo .'
# a brace list: grep does not expand braces and zsh splits them into words, so no single-quoted
# rewrite works; the message asks for one flag per alternative
refuses "--include=*.{md,txt}" 'grep -r --include=*.{md,txt} foo .'
refuses "its own flag" 'grep -r --include=*.{md,txt} foo .'
refuses_without "'*.{md,txt}'" 'grep -r --include=*.{md,txt} foo .'
# a quoted brace is literal text, so the single-quoted rewrite is right
refuses "--include='*.{md,txt}'" "grep -r --include=*.'{md,txt}' foo ."
# partly quoted: the unquoted part still expands
refuses "--include='*.md'" 'grep -r --include=*."md" foo .'
refuses "--include='*.md'" 'grep -r "--include="*.md foo .'
refuses "--include='a*.md'" "grep -r --include='a'*.md foo ."
# the flag after a pipe, &&, ;, a newline, a group or an env assignment
refuses "--include='*.md'" 'cat f | grep --include=*.md foo'
refuses "--include='*.md'" 'git status && grep -r --include=*.md foo .'
refuses "--include='*.md'" 'true; grep -r --include=*.md foo .'
refuses "--include='*.md'" $'echo hi\ngrep -r --include=*.md foo .'
refuses "--include='*.md'" '(grep -r --include=*.md foo .)'
refuses "--include='*.md'" 'LC_ALL=C grep -r --include=*.md foo .'
refuses "--include='*.md'" $'grep -r \\\n  --include=*.md foo .'
# another command than grep, and a heredoc whose operator line carries the flag
refuses "--include='*.md'" 'rg --include=*.md foo'
refuses "--include='*.md'" $'cat <<EOF | grep --include=*.md foo\nbody\nEOF'
# a line after a heredoc body is live again
refuses "--include='*.md'" $'cat <<EOF\n--include=*.md\nEOF\ngrep --include=*.md foo'
# a comment on an earlier line does not hide the next line
refuses "--include='*.md'" $'# note\ngrep --include=*.md foo'

# nested contexts: a substitution inside double quotes is code, and what it holds is scanned
refuses "--include='*.md'" 'echo "$(grep -r --include=*.md foo .)"'
refuses "--include='*.md'" 'echo `grep -r --include=*.md foo .`'
refuses "--include='*.md'" 'echo "a `grep -r --include=*.md foo .` b"'
refuses "--include='*.md'" 'echo $(grep -r --include=*.md foo .)'
refuses "--include='*.md'" 'echo "$(echo "$(grep --include=*.md foo)")"'
refuses "--include='*.md'" $'cat <<EOF >/dev/null\nx\nEOF\necho "$(grep --include=*.md foo)"'
# arithmetic is not a heredoc: a bad flag on a later line is still seen
refuses "--include='*.md'" $'echo $((1<<2))\ngrep -r --include=*.md foo .'
refuses "--include='*.md'" $'(( x = 1 << 2 ))\ngrep -r --include=*.md foo .'
refuses "--include='*.md'" $'echo "$((1<<2))"\ngrep -r --include=*.md foo .'
refuses "--include='*.md'" $'((a); (b))\ngrep -r --include=*.md foo .'
refuses "--include='*.md'" $'echo $[1<<2]\ngrep -r --include=*.md foo .'
# a heredoc delimiter quoted with a space ends at its own line, so a later line is scanned
refuses "--include='*.md'" $'cat <<\'E F\'\n--include=*.md\nE F\ngrep -r --include=*.md foo .'
# a quoted [[ is an argument, not the test keyword, so a later flag is still scanned
refuses "--include='*.md'" "grep -rF '[[' --include=*.md ."
refuses "--include='*.md'" 'grep -rF "[[" --include=*.md .'
refuses "--include='*.md'" 'grep -rF \[[ --include=*.md .'
refuses "--include='*.md'" 'echo [[ ; grep --include=*.md a'
refuses "--include='*.md'" $'grep -n \'[[\' a.sh; grep -r --include=*.md foo .'
refuses "--include='*.md'" $'echo [[\ngrep -r --include=*.md foo .'
# an apostrophe inside ${...} in double quotes is literal, so it opens no string
refuses "--include='*.md'" $'echo "${x:-it\'s}"; grep -r --include=*.md foo .'
refuses "--include='*.md'" $'echo ${x:-\'a b\'}; grep -r --include=*.md foo .'
# a bare ) of a case pattern does not end the enclosing $(...)
refuses "--include='*.md'" 'echo "$(case a in a) grep --include=*.md x;; esac)"'
refuses "--include='*.md'" 'echo "$(case a in a) :;; esac; grep --include=*.md x)"'
refuses "--include='*.md'" $'echo "$(case a in a) :;; esac)"\ngrep --include=*.md x'
# a live variable in the value: no single-quoted rewrite, which would freeze the variable
refuses "guard-glob" 'grep -r --include=*.$ext foo .'
refuses_without "'*.\$ext'" 'grep -r --include=*.$ext foo .'
refuses_without "'*.\`x\`'" 'grep -r --include=*.`x` foo .'
# the quoted rewrite stops at the closing backtick of the substitution it sits in
refuses_ending "--include='*.md'" 'x=`grep -r foo --include=*.md`'
refuses_ending "--include='*.md'" 'x=$(grep -r foo --include=*.md)'
# a value for which a single-quoted rewrite is not certain to mean the same: the refusal names
# the flag and gives no rewrite. An unquoted ( attaches a group or glob qualifier to the word,
# so the word is not cut there; alternatives go one per flag, as with a brace list
refuses "its own flag" 'grep -r --include=*.(md|txt) foo .'
refuses_without "'*.'" 'grep -r --include=*.(md|txt) foo .'
refuses "its own flag" 'grep -r --include=(md|txt) foo .'
refuses_without "--include='" 'grep -r --include=*(.) foo .'
refuses_without "--include='" 'grep -r --include=*.md(N) foo .'
refuses_without "--include='" 'grep -r --include=Makefile(N) foo .'
refuses "--include='*.md'" $'echo a(b)\ngrep -r --include=*.md foo .'
# a quoted glob character stays literal in the flag, a single-quoted rewrite would make it live
refuses_without "--include='" 'grep -r --include=\** foo .'
refuses_without "--include='" 'grep -r --include="*"* foo .'
refuses_without "--include='" "grep -r --include='?'* foo ."
# other unquoted characters zsh reads: ~ ^ # } and a substitution
refuses_without "--include='" 'grep -r --include=*~x foo .'
refuses_without "--include='" 'grep -r --include=*^x foo .'
refuses_without "--include='" 'grep -r --include=*.md} foo .'
refuses_without "--include='" 'grep -r --include=*.$(echo md) foo .'
refuses_without "--include='" 'grep -r --include="$x"* foo .'
# a case pattern holding a flag is text, a case body is code
refuses "--include='*.md'" 'case $1 in a) grep --include=*.md x;; esac'
refuses "--include='*.md'" 'case $1 in a) :;; esac; grep --include=*.md x'
refuses "--include='*.md'" 'case a in a) case b in b) :;; esac;; c) grep --include=*.md x;; esac'
refuses "--include='*.md'" 'case a in a) case b in b) :;; esac; grep --include=*.md x;; esac'
refuses "--include='*.md'" 'case a in (a) grep --include=*.md x;; esac'
refuses "--include='*.md'" 'echo "$( (case a in a) :;; esac); grep --include=*.md x)"'
refuses "--include='*.md'" '( case a in a) :;; esac ); grep --include=*.md x'
refuses "--include='*.md'" 'x=$( ( (case a in a) :;; esac) ); grep --include=*.md x'
refuses "--include='*.md'" '( (a); (b) ); grep --include=*.md x'
refuses "--include='*.md'" 'a=(x $(grep --include=*.md x))'
# (#i) in a [[ ]] test is a glob flag, not a comment
refuses "--include='*.md'" '[[ $x = (#i)foo ]] && grep -r --include=*.md a .'
# a function definition: the empty () is no glob group, and its body is code in command position
refuses "--include='*.md'" 'f()(grep -r --include=*.md a .); f'
refuses "--include='*.md'" 'f() { grep -r --include=*.md a .; }; f'
refuses "--include='*.md'" 'f(){ grep -r --include=*.md a .; }; f'
refuses "--include='*.md'" 'function f { grep -r --include=*.md a .; }; f'
refuses "--include='*.md'" 'function f() { grep -r --include=*.md a .; }; f'
refuses "--include='*.md'" 'f() grep -r --include=*.md a .'
refuses "--include='*.md'" 'echo "$(f() { :; }; grep -r --include=*.md a .)"'
# a ) straight after ]] closes the substitution it sits in
refuses "--include='*.md'" 'echo "$([[ -f x ]])"; grep -r --include=*.md a .'
refuses "--include='*.md'" 'echo $([[ -f x ]]); grep -r --include=*.md a .'
refuses "--include='*.md'" '( [[ -f x ]]); grep -r --include=*.md a .'
# =(...) is a process substitution, whose body is code
refuses "--include='*.md'" 'diff =(grep -r --include=*.md a .) b'
# a comment inside backticks ends at the closing backtick
refuses "--include='*.md'" $'x=`echo # it\'s`; grep -r --include=*.md a .'

# passed: the quoted forms
expect 0 "grep -r --include='*.md' foo ."
expect 0 'grep -r --include="*.md" foo .'
expect 0 "grep -r --exclude='*.log' foo ."
expect 0 "grep -r '--include=*.md' foo ."
expect 0 'grep -r "--include=*.md" foo .'
# quoted in part: the glob character sits in the quoted part
expect 0 "grep -r --include='*'.md foo ."
expect 0 'grep -r --include="*".md foo .'
expect 0 "grep -r --include='*.'md foo ."
expect 0 "grep -r --include=a'*'b foo ."
# backslash-escaped
expect 0 'grep -r --include=\*.md foo .'
expect 0 'grep -r --include=a\?b foo .'
expect 0 'grep -r --include=\[ab].md foo .'
# a value with no glob character
expect 0 'grep -r --include=Makefile foo .'
expect 0 'grep -r --exclude=build.log foo .'
expect 0 'grep -r --include= foo .'
# other flags and globs elsewhere are not this guard's concern
expect 0 'grep -r --exclude-dir=node_modules foo .'
expect 0 'ls *.md'
expect 0 'grep -r --color=auto foo .'
expect 0 'grep -r foo --include'

# passed: the same text inside a quoted string
expect 0 "echo 'grep --include=*.md foo'"
expect 0 'echo "grep --include=*.md foo"'
expect 0 'git commit -m "refuse --include=*.md and --exclude=*.log"'
expect 0 $'git commit -m "first\nrefuse --include=*.md"'
expect 0 $'echo \'it\'\'s --include=*.md\''
expect 0 'echo "say \"x\" then --include=*.md"'
# passed: the same text inside a heredoc body, quoted or not, also with <<- and a tab-indented end
expect 0 $'cat <<EOF\ngrep --include=*.md foo\nEOF'
expect 0 $'cat <<\'EOF\'\ngrep --include=*.md foo\nEOF'
expect 0 $'cat <<"EOF"\ngrep --include=*.md foo\nEOF'
expect 0 $'cat <<-EOF\n\tgrep --include=*.md foo\n\tEOF'
expect 0 $'git commit -F - <<EOF\nfix: quote --include=*.md\n\nBead: x\nEOF'
expect 0 $'cat <<A <<B\n--include=*.md\nA\n--include=*.md\nB'
# passed: a heredoc inside a substitution, its body quoting the flag inside double quotes
expect 0 $'git commit -m "$(cat <<\'EOF\'\nRefuse "grep -r --include=*.md foo" before it runs\nEOF\n)"'
expect 0 $'git commit -m "$(cat <<EOF\nRefuse "grep -r --include=*.md foo"\nEOF\n)"'
expect 0 $'echo $(cat <<-EOF\n\tsay --include=*.md\n\tEOF\n)'
# passed: quotes inside a substitution inside double quotes
expect 0 'echo "$(echo "say --include=*.md now")"'
expect 0 'echo "$(echo '"'"'say --include=*.md now'"'"')"'
expect 0 'echo `echo "say --include=*.md"`'
# passed: $'...' strings, also holding an escaped quote
expect 0 $'echo $\'say --include=*.md\''
expect 0 $'git commit -m $\'it\\\'s --include=*.md now\''
# refused: in $'...' an escaped backslash is a backslash, so the string ends at the next quote
refuses "--include='*.md'" $'git commit -m $\'a \\\\\' --include=*.md'
# passed: a function definition, whose body opens with a keyword or a [[ test, in each spelling
expect 0 'f() { [[ $1 == --include=* ]] && echo y; }; f --include=a'
expect 0 'f(){ [[ $1 == --include=* ]] && echo y; }; f --include=a'
expect 0 'f () { [[ $1 == --include=* ]] && echo y; }; f --include=a'
expect 0 'function f { [[ $1 == --include=* ]] && echo y; }; f --include=a'
expect 0 'function f() { [[ $1 == --include=* ]] && echo y; }; f --include=a'
expect 0 'f() { case $1 in --include=*) echo y;; esac; }; f --include=a'
expect 0 'f(){ case $1 in --include=*) echo y;; esac; }; f --include=a'
expect 0 'function f { case $1 in --include=*) echo y;; esac; }; f --include=a'
expect 0 '1f() { [[ $1 == --include=* ]]; }; "f"() { [[ $1 == --include=* ]]; }'
expect 0 '"f"(){ [[ $1 == --include=* ]]; }; f --include=a'
expect 0 $'f() {\n  [[ $1 == --include=* ]]\n}\nf --include=a'
expect 0 'echo "$(f() { case a in a) echo x;; esac; }; echo "say --include=*.md now")"'
# passed: a ) straight after ]] closes its substitution
expect 0 'x="$(cd a && [[ -f x ]])" && git commit -m "quote --include=*.md"'
expect 0 'echo "$([[ -f x ]])" "say --include=*.md"'
# passed: a case pattern's ) inside a substitution
expect 0 'echo "$(case a in a) echo "say --include=*.md now";; esac)"'
expect 0 'echo $(case $x in (a|b) echo "--include=*.md";; *) echo x;; esac)'
# passed: a case pattern's ) is counted per parenthesis level, not once for the whole scan
expect 0 'echo "$( (case a in a) echo x;; esac); echo "say --include=*.md now")"'
expect 0 'echo "$( ( (case a in a) :;; esac) ); echo "say --include=*.md now")"'
expect 0 'echo "$(( case a in a) :;; esac ); echo "say --include=*.md now")"'
expect 0 'echo "$(case a in a) case b in b) :;; esac;; esac; echo "say --include=*.md")"'
expect 0 'echo "$(case a in a) case b in b) :;; esac; echo "say --include=*.md";; esac)"'
expect 0 'echo "$(case a in (a) echo "say --include=*.md";; esac)"'
expect 0 'echo "$(case a in a) :;; (b) echo "say --include=*.md";; esac)"'
# passed: a case pattern holding the flag, with or without the optional (
expect 0 'case $1 in --include=*) echo y;; esac'
expect 0 'case $1 in (--include=*|--exclude=*) echo y;; esac'
expect 0 $'case $1 in\n  a) :;;\n  --include=*.md|--exclude=*.md) echo y;;\nesac'
# passed: a function definition holding no flag, and an array literal, which is scanned as code
expect 0 'f() { ls; }'
expect 0 'a=(x y); echo "say --include=*.md"'
expect 0 'echo "$(case a in a) echo x;; esac; x=(a b))" "--include=*.md"'
# passed: a heredoc delimiter quoted with a space ends at its own line
expect 0 $'cat <<\'E F\'\ngrep --include=*.md foo\nE F'
# passed: the brace list written as one flag per alternative, or with the braces outside the quotes
expect 0 "grep -r --include='*.md' --include='*.txt' foo ."
expect 0 "grep -r --include='*.'{md,txt} foo ."
# passed: an apostrophe inside ${...} in double quotes, and a [[ test after if, !, && or a newline
expect 0 $'echo "${x:-it\'s --include=*.md}" "$(echo \'--include=*.md\')"'
expect 0 'if [[ $a == --include=*.md ]]; then ls; fi'
expect 0 '! [[ $a == --include=*.md ]]'
expect 0 $'ls\n[[ $a == --include=*.md ]]'
# passed: arithmetic holding <<, and ${...} holding a ? or a glob
expect 0 'echo $((1<<2))'
expect 0 'echo $[1<<2] --include=Makefile'
expect 0 '(( x = 1 << 2 ))'
expect 0 $'echo $((1<<2)) --include=Makefile\nls'
expect 0 'grep -r --include=${x:?} foo .'
expect 0 'grep -r --include=${x:-*.md} foo .'
expect 0 'grep -r --include=$x foo .'
expect 0 'grep -r --include=$? foo .'
# passed: a [[ ]] test is a pattern match, not a command; a command after it is still scanned
expect 0 '[[ $a == --include=*.md ]]'
expect 0 '[[ $a == --include=*.md ]] && ls'
refuses "--include='*.md'" '[[ -f x ]] && grep --include=*.md foo'
# an unclosed substitution or [[ lets the command pass rather than refuse on a guess
expect 0 'echo "$(grep foo'
expect 0 'echo $((1 + 2'
# passed: a comment
expect 0 'ls # grep --include=*.md foo'
expect 0 $'ls # grep --include=*.md\nls'
# an unterminated quote keeps the rest as text
expect 0 "echo 'grep --include=*.md"
# a here-string is not a heredoc, and a # inside a word is no comment
expect 0 "cat <<< 'grep --include=*.md'"
expect 0 'echo a#b --include=x'

# the refusal shows the quoted form of the actual flag
refuses "--include='[ab]?.md'" 'grep -r --include=[ab]?.md foo .'
refuses "--include='*.a'\\''b'" "grep -r --include=*.a\\'b foo ."
# with two flags the first unquoted one is named
refuses "--exclude='*.log'" 'grep --include="*.md" --exclude=*.log foo'

# input the hook cannot read passes, as with the other guards
expect 0 ''
fx_check "a non-Bash tool passes" test "$(hook_rc Read 'grep --include=*.md foo')" = 0
fx_check "input that is not JSON passes" test "$(hook_json 'grep --include=*.md foo')" = 0
fx_check "empty stdin passes" test "$(hook_json '')" = 0
fx_check "JSON with no command passes" test "$(hook_json '{"tool_name":"Bash","tool_input":{}}')" = 0
fx_check "a command that is not a string passes" test "$(hook_json '{"tool_name":"Bash","tool_input":{"command":7}}')" = 0

# a missing jq or awk passes a command the hook would refuse: the PATH holds bash, cat and one of them
bad_json=$(tool_json Bash 'grep -r --include=*.md foo .')
fx_scratch_dir guard-glob; sandbox=$scratch   # removed by the lib's EXIT trap
mkdir "$sandbox/no-jq" "$sandbox/no-awk"
for tool in bash cat awk; do ln -s "$(command -v "$tool")" "$sandbox/no-jq/$tool"; done
for tool in bash cat jq; do ln -s "$(command -v "$tool")" "$sandbox/no-awk/$tool"; done
fx_check "with jq and awk the fixture command is refused" test "$(hook_rc Bash 'grep -r --include=*.md foo .')" = 2
fx_check "without jq on the PATH the command passes" test "$(PATH=$sandbox/no-jq "$hook" <<<"$bad_json" >/dev/null 2>&1; echo $?)" = 0
fx_check "without awk on the PATH the command passes" test "$(PATH=$sandbox/no-awk "$hook" <<<"$bad_json" >/dev/null 2>&1; echo $?)" = 0

# scan time: 400 KB in one line of words, in one double-quoted string and in one single-quoted
# string each finish in under 4 seconds on an awk that copies a string on each append (the
# timing bound is a guard against a quadratic scan, not a promise on a slow machine)
words=$(printf 'word %.0s' $(seq 1 80000))
start=$SECONDS
long_rc=$(hook_rc Bash "echo ${words}--include=*.md")
fx_check "a 400 KB line of words is scanned and its flag refused" test "$long_rc" = 2
fx_check "a 400 KB line of words is scanned in under 4 seconds" test $((SECONDS - start)) -lt 4
start=$SECONDS
long_rc=$(hook_rc Bash "echo \"$words\"; grep --include=*.md x")
fx_check "a 400 KB double-quoted string is scanned and the flag after it refused" test "$long_rc" = 2
fx_check "a 400 KB double-quoted string is scanned in under 4 seconds" test $((SECONDS - start)) -lt 4
start=$SECONDS
long_rc=$(hook_rc Bash "echo '$words'; grep --include=*.md x")
fx_check "a 400 KB single-quoted string is scanned and the flag after it refused" test "$long_rc" = 2
fx_check "a 400 KB single-quoted string is scanned in under 4 seconds" test $((SECONDS - start)) -lt 4

hooks_json=$repo_root/hooks/hooks.json
fx_check "hooks.json runs guard-glob on Bash before tool use, through the plugin root" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-glob.sh\""))' "$hooks_json"
fx_check "hooks.json still runs guard-rm on Bash" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-rm.sh\""))' "$hooks_json"
fx_check "hooks.json still runs guard-cd on Bash" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-cd.sh\""))' "$hooks_json"
fx_check "the guard-glob script is executable" test -x "$hook"

fx_report_fails

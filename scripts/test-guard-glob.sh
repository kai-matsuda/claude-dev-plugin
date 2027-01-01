#!/usr/bin/env bash
# Tests for hooks/guard-glob.sh, the PreToolUse hook on Bash that refuses an unquoted glob
# passed as an --include= or --exclude= flag (dev-k4ru, INFRA-52: the Bash tool runs zsh, which
# expands the glob before the command starts and fails the whole call when nothing matches).
# Each case feeds the hook the tool-input JSON Claude Code sends and asserts the exit code: 2
# refuses the command before it runs, 0 lets it through; a few cases also read the refusal.
# Usage: scripts/test-guard-glob.sh
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hook=$repo_root/hooks/guard-glob.sh
source "$repo_root/scripts/fixture-test-lib.sh"   # fx_check, fails, fx_report_fails

# hook_json <json>: run the hook on that stdin; prints the exit code
hook_json() { "$hook" <<<"$1" >/dev/null 2>&1; echo $?; }
# tool_json <tool name> <command>: the tool input Claude Code sends for that command
tool_json() { jq -cn --arg tool "$1" --arg cmd "$2" '{tool_name: $tool, tool_input: {command: $cmd}}'; }
# hook_rc <tool name> <command>: run the hook on that command; prints the exit code
hook_rc() { hook_json "$(tool_json "$1" "$2")"; }
# expect <expected exit code> <command>: on the Bash tool
expect() {
  local rc shown; rc=$(hook_rc Bash "$2"); shown=${2//$'\n'/\\n}
  if [ "$rc" = "$1" ]; then echo "ok   exit $1: $shown"; else echo "FAIL exit $rc, want $1: $shown"; fails=$((fails+1)); fi
}
# refusal_msg <command>: the text the hook prints to stderr for that command
refusal_msg() { "$hook" <<<"$(tool_json Bash "$1")" 2>&1 >/dev/null; }
# expect_msg <command> <expected substring>: the refusal holds the substring
expect_msg() {
  local msg; msg=$(refusal_msg "$1")
  if [[ $msg == *"$2"* ]]; then echo "ok   message holds $2"; else echo "FAIL message for $1 lacks $2: $msg"; fails=$((fails+1)); fi
}

# refused: an unquoted glob in either flag
expect 2 'grep -r --include=*.md foo .'
expect 2 'grep -r --exclude=*.log foo .'
expect 2 'grep -r --include=*.md --exclude=*.tmp foo .'
# zsh glob characters: *, ? and a [ class
expect 2 'grep -r --include=?.md foo .'
expect 2 'grep -r --include=[ab].md foo .'
expect 2 'grep -r --exclude=file?.txt foo .'
expect 2 'grep -r --include=*.{md,txt} foo .'
# partly quoted: the unquoted part still expands
expect 2 'grep -r --include=*."md" foo .'
expect 2 'grep -r "--include="*.md foo .'
expect 2 "grep -r --include='a'*.md foo ."
# the flag after a pipe, &&, ;, a newline, a group or an env assignment
expect 2 'cat f | grep --include=*.md foo'
expect 2 'git status && grep -r --include=*.md foo .'
expect 2 'true; grep -r --include=*.md foo .'
expect 2 $'echo hi\ngrep -r --include=*.md foo .'
expect 2 '(grep -r --include=*.md foo .)'
expect 2 'LC_ALL=C grep -r --include=*.md foo .'
expect 2 $'grep -r \\\n  --include=*.md foo .'
# another command than grep, and a heredoc whose operator line carries the flag
expect 2 'rg --include=*.md foo'
expect 2 $'cat <<EOF | grep --include=*.md foo\nbody\nEOF'
# a line after a heredoc body is live again
expect 2 $'cat <<EOF\n--include=*.md\nEOF\ngrep --include=*.md foo'
# a comment on an earlier line does not hide the next line
expect 2 $'# note\ngrep --include=*.md foo'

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
# passed: a comment
expect 0 'ls # grep --include=*.md foo'
expect 0 $'ls # grep --include=*.md\nls'
# an unterminated quote keeps the rest as text
expect 0 "echo 'grep --include=*.md"
# a here-string is not a heredoc, and a # inside a word is no comment
expect 0 "cat <<< 'grep --include=*.md'"
expect 0 'echo a#b --include=x'

# the refusal shows the quoted form of the actual flag
expect_msg 'grep -r --include=*.md foo .' "--include='*.md'"
expect_msg 'grep -r --exclude=*.log foo .' "--exclude='*.log'"
expect_msg 'grep -r --include=[ab]?.md foo .' "--include='[ab]?.md'"
expect_msg 'grep -r --include=*."md" foo .' "--include='*.md'"
expect_msg 'grep -r --include=*.{md,txt} foo .' "--include='*.{md,txt}'"
expect_msg 'grep -r --include=*.md foo .' 'guard-glob'
expect_msg "grep -r --include=*.a\\'b foo ." "--include='*.a'\\''b'"
# with two flags the first unquoted one is named
expect_msg 'grep --include="*.md" --exclude=*.log foo' "--exclude='*.log'"

# input the hook cannot read passes, as with the other guards
expect 0 ''
fx_check "a non-Bash tool passes" test "$(hook_rc Read 'grep --include=*.md foo')" = 0
fx_check "input that is not JSON passes" test "$(hook_json 'grep --include=*.md foo')" = 0
fx_check "empty stdin passes" test "$(hook_json '')" = 0
fx_check "JSON with no command passes" test "$(hook_json '{"tool_name":"Bash","tool_input":{}}')" = 0
fx_check "a command that is not a string passes" test "$(hook_json '{"tool_name":"Bash","tool_input":{"command":7}}')" = 0

hooks_json=$repo_root/hooks/hooks.json
fx_check "hooks.json runs guard-glob on Bash before tool use, through the plugin root" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-glob.sh\""))' "$hooks_json"
fx_check "hooks.json still runs guard-rm on Bash" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-rm.sh\""))' "$hooks_json"
fx_check "hooks.json still runs guard-cd on Bash" jq -e '
  .hooks.PreToolUse | any(.matcher == "Bash" and any(.hooks[]; .command == "\"${CLAUDE_PLUGIN_ROOT}/hooks/guard-cd.sh\""))' "$hooks_json"
fx_check "the guard-glob script is executable" test -x "$hook"

fx_report_fails

#!/usr/bin/env bash
# Tests for `scripts/backlog-plan.sh`, the script that computes the task graph of a repo's standalone
# tasks: each case feeds it records on stdin and reads only its output lines and exit status. No
# agent, beads database, git remote or forge is involved.
# Usage: `scripts/test-backlog-plan-script.sh`
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo_root/scripts/fixture-test-lib.sh"   # fx_check, fx_eq, fx_report_fails
script=$repo_root/scripts/backlog-plan.sh

# plan <record>...: run the script on the records, one per line
plan() { out=$(printf '%s\n' "$@" | "$script" 2>&1); rc=$?; }
# expect <case> <exit status> <line>...: the whole output is these lines in this order
expect() {
  local what=$1 want=$2 lines; shift 2
  lines=$(printf '%s\n' "$@")
  fx_check "$what: exits $want" fx_eq "$rc" "$want"
  fx_check "$what: output" fx_eq "$out" "$lines"
  [ "$out" = "$lines" ] || printf '  got:\n%s\n' "$out"
}
good=("task t-1 1 open none" "write t-1 a.md A")

# --- native edges and predecessors ---

plan "task t-2 1 open none" "write t-2 b.md B" "task t-1 1 in_progress none" "write t-1 a.md A" \
  "task t-3 0 open none" "write t-3 c.md C"
expect "independent tasks are all on the frontier, by priority then id" 0 \
  "frontier: t-3" "frontier: t-1" "frontier: t-2"

plan "${good[@]}" "task t-2 0 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "a native edge holds its successor" 0 \
  "edge: t-1 -> t-2 native" "frontier: t-1" "waiting: t-2 after t-1 -"

plan "other t-1 1 closed merged https://f/1" "task t-2 1 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "a merged predecessor is done" 0 "frontier: t-2"

plan "other t-1 1 closed merged" "task t-2 1 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "merged needs no PR url" 0 "frontier: t-2"

plan "other t-1 1 closed open https://f/1" "write t-1 a.md A" "task t-2 1 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "a closed predecessor with an open PR is not done" 0 \
  "edge: t-1 -> t-2 native" "waiting: t-2 after t-1 https://f/1" "merge next: https://f/1 unblocks t-2"

plan "other t-1 1 open none" "task t-2 1 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "a blocker outside the candidates holds its successor and is not on the frontier" 0 \
  "edge: t-1 -> t-2 native" "waiting: t-2 after t-1 -"

plan "other t-1 1 closed closed https://f/1" "task t-2 1 open none" "write t-2 b.md B" \
  "task t-3 1 open none" "write t-3 c.md C" "edge t-1 t-2" "edge t-1 t-3"
expect "a predecessor whose PR was closed unmerged holds its successors and is named" 0 \
  "edge: t-1 -> t-2 native" "edge: t-1 -> t-3 native" \
  "waiting: t-2 after t-1 https://f/1" "waiting: t-3 after t-1 https://f/1" \
  "settle: t-1 https://f/1 holds t-2 t-3"

plan "other t-1 1 closed none" "task t-2 1 open none" "write t-2 b.md B" "edge t-1 t-2"
expect "a closed predecessor with no PR is not done and is named" 0 \
  "edge: t-1 -> t-2 native" "waiting: t-2 after t-1 -" "settle: t-1 - holds t-2"

plan "task t-1 1 open closed https://f/1" "write t-1 a.md A" "task t-2 1 open none" "write t-2 b.md B"
expect "a candidate whose own PR was closed unmerged is settled, not started" 0 \
  "frontier: t-2" "settle: t-1 https://f/1 holds none"

plan "task t-1 1 in_progress closed https://f/1" "write t-1 a.md A" "task t-2 1 open none" "write t-2 a.md A"
expect "a candidate whose own PR was closed unmerged still holds its successors" 0 \
  "edge: t-1 -> t-2 overlap a.md A" "waiting: t-2 after t-1 https://f/1" "settle: t-1 https://f/1 holds t-2"

plan "other t-1 1 closed open https://f/1" "write t-1 a.md A" "task t-2 1 open closed https://f/2" "write t-2 b.md B" "edge t-1 t-2"
expect "no merge unblocks a candidate whose own PR was closed unmerged" 0 \
  "edge: t-1 -> t-2 native" "waiting: t-2 after t-1 https://f/1" "settle: t-2 https://f/2 holds none" \
  "merge next: https://f/1 unblocks none"

# --- overlap edges ---

# overlaps <case> <t-1's write set line> <t-2's> <the place behind the edge>
overlaps() {
  plan "task t-1 1 open none" "write t-1 $2" "task t-2 1 open none" "write t-2 $3"
  expect "$1" 0 "edge: t-1 -> t-2 overlap $4" "frontier: t-1" "waiting: t-2 after t-1 -"
}
# apart <case> <t-1's write set line> <t-2's>
apart() {
  plan "task t-1 1 open none" "write t-1 $2" "task t-2 1 open none" "write t-2 $3"
  expect "$1" 0 "frontier: t-1" "frontier: t-2"
}
overlaps "same region" "a.md Step 2" "a.md Step 2" "a.md Step 2"
overlaps "same insertion point after a region" "a.md after Step 2" "a.md after Step 2" "a.md after Step 2"
overlaps "same insertion point at the end" "a.md after end" "a.md after end" "a.md after end"
overlaps "same new file" "a.md new" "a.md new" "a.md new"
overlaps "an insertion next to a changed region" "a.md after Step 2" "a.md Step 2" "a.md after Step 2"
overlaps "a changed region next to an insertion" "a.md Step 2" "a.md after Step 2" "a.md after Step 2"
overlaps "a new file and a region in it" "a.md Step 2" "a.md new" "a.md new"
overlaps "<file> * and a region of the file" "a.md *" "a.md Step 2" "a.md *"
overlaps "<file> * and an insertion in the file" "a.md after end" "a.md *" "a.md *"
overlaps "* * and anything" "* *" "a.md Step 2" "* *"
overlaps "* * and <file> *" "a.md *" "* *" "* *"
apart "different regions of one file" "a.md Step 2" "a.md Step 3"
apart "different insertion points of one file" "a.md after Step 2" "a.md after end"
apart "an insertion next to another region" "a.md after Step 2" "a.md Step 3"
apart "the same region name in two files" "a.md Step 2" "b.md Step 2"
apart "<file> * and another file" "a.md *" "b.md Step 2"

plan "${good[@]}" "write t-1 b.md B" "write t-1 c.md C" \
  "task t-2 1 open none" "write t-2 b.md B" "write t-2 a.md A" "write t-2 d.md D"
expect "every overlapping place has its own edge line" 0 \
  "edge: t-1 -> t-2 overlap a.md A" "edge: t-1 -> t-2 overlap b.md B" \
  "frontier: t-1" "waiting: t-2 after t-1 -"

plan "${good[@]}" "write t-1 duplicate? t-1~t-2" "task t-2 1 open none" "write t-2 b.md B" \
  "write t-2 duplicate? t-1~t-2" "task t-3 1 open none" "write t-3 c.md C" \
  "write t-3 duplicate? t-3~t-4" "task t-4 1 open none" "write t-4 d.md D" "write t-4 duplicate? t-3~t-4"
expect "each suspected duplicate pair, its real places apart, is one chain of its own" 0 \
  "edge: t-1 -> t-2 overlap duplicate? t-1~t-2" "edge: t-3 -> t-4 overlap duplicate? t-3~t-4" \
  "frontier: t-1" "frontier: t-3" "waiting: t-2 after t-1 -" "waiting: t-4 after t-3 -"

plan "task t-1 2 open none" "write t-1 a.md A" "task t-2 1 open none" "write t-2 a.md A"
expect "the higher priority goes first" 0 \
  "edge: t-2 -> t-1 overlap a.md A" "frontier: t-2" "waiting: t-1 after t-2 -"
plan "task t-10 1 open none" "write t-10 a.md A" "task t-9 1 open none" "write t-9 a.md A"
expect "a tie goes to the lower id, its numbers compared as numbers" 0 \
  "edge: t-9 -> t-10 overlap a.md A" "frontier: t-9" "waiting: t-10 after t-9 -"

plan "task t-1 2 open none" "write t-1 a.md A" "task t-2 0 open none" "write t-2 a.md A" "edge t-1 t-2"
expect "a native edge against priority wins" 0 \
  "edge: t-1 -> t-2 native" "edge: t-1 -> t-2 overlap a.md A" "frontier: t-1" "waiting: t-2 after t-1 -"

# by priority alone t-2 -> t-3 and t-3 -> t-1 would close a cycle with the native t-1 -> t-2
plan "task t-1 2 open none" "write t-1 a.md A" "task t-2 0 open none" "write t-2 b.md B" \
  "task t-3 1 open none" "write t-3 a.md A" "write t-3 b.md B" "edge t-1 t-2"
expect "an overlap edge that would close a cycle is turned round" 0 \
  "edge: t-2 -> t-3 overlap b.md B" "edge: t-1 -> t-2 native" "edge: t-1 -> t-3 overlap a.md A" \
  "frontier: t-1" "waiting: t-2 after t-1 -" "waiting: t-3 after t-2 -" "waiting: t-3 after t-1 -"

# --- open PRs ---

plan "task t-1 0 open none" "write t-1 a.md A" "other t-2 4 closed open https://f/2" "write t-2 a.md A"
expect "an open PR goes before a higher-priority candidate" 0 \
  "edge: t-2 -> t-1 overlap a.md A" "waiting: t-1 after t-2 https://f/2" \
  "merge next: https://f/2 unblocks t-1"
plan "${good[@]}" "pr https://f/9 open" "write https://f/9 a.md A"
expect "an open PR of no listed task goes before a candidate" 0 \
  "edge: https://f/9 -> t-1 overlap a.md A" "waiting: t-1 after https://f/9 https://f/9" \
  "merge next: https://f/9 unblocks t-1"
plan "${good[@]}" "other t-2 0 closed merged https://f/2" "write t-2 a.md A"
expect "a merged PR overlaps nothing" 0 "frontier: t-1"
plan "${good[@]}" "other t-2 1 closed open https://f/2" "write t-2 a.md A" "edge t-1 t-2"
expect "a native edge into an open PR wins over the PR going first" 0 \
  "edge: t-1 -> t-2 native" "edge: t-1 -> t-2 overlap a.md A" "frontier: t-1"
plan "other t-1 1 closed open https://f/1" "write t-1 a.md A" "task t-2 1 closed conflicted https://f/2" "write t-2 a.md A"
expect "two open PRs that overlap get no edge" 0 "branch update: t-2"

plan "task t-1 0 open none" "write t-1 a.md A" "task t-2 2 closed conflicted https://f/2" "write t-2 a.md A" \
  "other t-3 1 closed open https://f/3" "write t-3 a.md A" "edge t-1 t-2"
expect "a conflicted PR is a branch update with no predecessors, ahead of what overlaps it, and not merged next" 0 \
  "edge: t-3 -> t-1 overlap a.md A" "edge: t-2 -> t-1 overlap a.md A" \
  "branch update: t-2" "waiting: t-1 after t-3 https://f/3" "waiting: t-1 after t-2 https://f/2" \
  "merge next: https://f/3 unblocks none"

# --- merge next ---

# PR 1 releases one task, PR 2 two; PRs 3 and 4 together hold t-8; PR 5 holds nothing
plan "other t-1 0 closed open https://f/1" "write t-1 a.md A" "other t-2 3 closed open https://f/2" "write t-2 b.md B" \
  "write t-2 f.md F" "other t-3 1 closed open https://f/3" "write t-3 c.md C" "other t-4 1 closed open https://f/4" "write t-4 d.md D" \
  "task t-5 1 open none" "write t-5 a.md A" "task t-6 1 open none" "write t-6 b.md B" \
  "task t-7 1 open none" "write t-7 f.md F" "task t-8 1 open none" "write t-8 c.md C" "write t-8 d.md D" \
  "other t-9 1 closed open https://f/5" "write t-9 e.md E"
fx_check "merge next: exits 0" fx_eq "$rc" 0
fx_check "merge next: most released first, then the PRs that release nothing alone" fx_eq \
  "$(command grep '^merge next:' <<<"$out")" \
  "$(printf '%s\n' "merge next: https://f/2 unblocks t-6 t-7" "merge next: https://f/1 unblocks t-5" \
    "merge next: https://f/3 unblocks none" "merge next: https://f/4 unblocks none")"

# by count PR 2 would come first
plan "other t-1 1 closed open https://f/1" "write t-1 a.md A" "other t-2 1 closed open https://f/2" "write t-2 b.md B" \
  "edge t-1 t-2" "task t-3 1 open none" "write t-3 b.md B"
expect "merge next keeps a PR behind its native predecessor's PR" 0 \
  "edge: t-1 -> t-2 native" "edge: t-2 -> t-3 overlap b.md B" "waiting: t-3 after t-2 https://f/2" \
  "merge next: https://f/1 unblocks none" "merge next: https://f/2 unblocks t-3"

# --- an overlap edge the person overrode ---

same=("${good[@]}" "task t-2 1 open none" "write t-2 a.md A")
plan "${same[@]}" "task t-3 1 open none" "write t-3 a.md A" "override t-2 t-1"
expect "an override removes one pair's overlap edge, named in either order, and no other" 0 \
  "edge: t-1 -> t-3 overlap a.md A" "edge: t-2 -> t-3 overlap a.md A" "frontier: t-1" "frontier: t-2" \
  "waiting: t-3 after t-1 -" "waiting: t-3 after t-2 -"
plan "${good[@]}" "pr https://f/1 open" "write https://f/1 a.md A" "override https://f/1 t-1"
expect "an override reaches an open PR of no listed task" 0 "frontier: t-1"
plan "${same[@]}" "edge t-1 t-2" "override t-1 t-2"
expect "an override leaves the native edge" 0 \
  "edge: t-1 -> t-2 native" "frontier: t-1" "waiting: t-2 after t-1 -"

# --- a cycle among native edges ---

plan "${good[@]}" "task t-2 1 open none" "write t-2 b.md B" "task t-3 1 open none" "write t-3 c.md C" \
  "task t-4 1 open none" "write t-4 d.md D" "edge t-1 t-2" "edge t-2 t-3" "edge t-3 t-1" "edge t-3 t-4"
expect "a native cycle is reported, with no plan" 1 "cycle: t-1 -> t-2 -> t-3 -> t-1"
plan "${good[@]}" "other t-2 1 open none" "task t-3 1 open none" "write t-3 c.md C" \
  "edge t-1 t-2" "edge t-2 t-1" "edge t-3 t-3"
expect "separate native cycles each have a line" 1 "cycle: t-1 -> t-2 -> t-1" "cycle: t-3 -> t-3"

# --- the same inputs give the same plan ---

records=("task t-1 1 open none" "write t-1 a.md A" "task t-2 0 open none" "write t-2 a.md A" "write t-2 b.md B"
  "write t-2 c.md C" "task t-3 0 open none" "write t-3 b.md B" "write t-3 c.md C"
  "pr https://f/9 open" "write https://f/9 b.md B" "edge t-1 t-3")
plan "${records[@]}"; forward=$out
reversed=(); for r in "${records[@]}"; do reversed=("$r" ${reversed[@]+"${reversed[@]}"}); done
plan "${reversed[@]}"
fx_check "record order: the plan is a plan" fx_eq "$rc|${forward%%:*}" "0|edge"
fx_check "record order does not change the plan" fx_eq "$out" "$forward"

# --- malformed input: one refusal line, exit 2, no plan ---

# refuses <case> <refusal> <record>...
refuses() { local what=$1 line=$2; shift 2; plan "$@"; expect "$what" 2 "refused: $line"; }
refuses "empty input" "no task record" ""
refuses "unknown record" "line 3: unknown record 'tsak'" "${good[@]}" "tsak t-2 1 open none"
refuses "missing field" "line 3: usage: task <id> <priority> <status> <pr state> [<PR url>]" "${good[@]}" "task t-2 1 open"
refuses "bad id" "line 1: bad id 't/1'" "task t/1 1 open none"
refuses "bad priority" "line 1: bad priority 'P1'" "task t-1 P1 open none"
refuses "bad status" "line 1: bad status 'blocked'" "task t-1 1 blocked none"
refuses "bad pr state" "line 1: bad pr state 'draft'" "task t-1 1 open draft"
refuses "an open PR with no url" "line 1: pr state 'open' needs a PR url" "task t-1 1 closed open"
refuses "a url with no PR" "line 1: pr state 'none' takes no PR url" "task t-1 1 open none https://f/1"
refuses "a task given twice" "line 3: t-1 is given twice" "${good[@]}" "other t-1 1 open none"
refuses "a PR given twice" "line 4: https://f/1 is given twice" "${good[@]}" \
  "other t-2 1 closed open https://f/1" "pr https://f/1 open"
refuses "a pr record with no state" "line 3: usage: pr <PR url> <pr state>" "${good[@]}" "pr https://f/1"
refuses "bad pr record state" "line 3: bad pr state 'merged'" "${good[@]}" "pr https://f/1 merged"
refuses "an edge from an unknown task" "line 3: unknown task 't-9'" "${good[@]}" "edge t-9 t-1"
refuses "an edge to an unknown task" "line 3: unknown task 't-9'" "${good[@]}" "edge t-1 t-9"
refuses "an edge with a missing end" "line 3: usage: edge <predecessor id> <successor id>" "${good[@]}" "edge t-1"
refuses "an override of one task" "line 3: usage: override <id or PR url> <id or PR url>" "${good[@]}" "override t-1"
refuses "an override of nothing known" "line 3: unknown task or PR 't-9'" "${good[@]}" "override t-1 t-9"
refuses "a write set of nothing known" "line 3: unknown task or PR 't-9'" "${good[@]}" "write t-9 a.md A"
refuses "a write set line with no region" "line 3: usage: write <id or PR url> <file> <region>" "${good[@]}" "write t-1 a.md"
refuses "an addition after nothing" "line 3: 'after' names no region" "${good[@]}" "write t-1 a.md after"
refuses "every file but one region" "line 3: file '*' takes only region '*'" "${good[@]}" "write t-1 * A"
refuses "a candidate with no write set" "t-2 has no write set" "${good[@]}" "task t-2 1 open none"
refuses "an open PR with no write set" "https://f/1 has no write set" "${good[@]}" "pr https://f/1 open"
out=$("$script" plan.txt 2>&1 </dev/null); rc=$?
expect "an argument" 2 "refused: usage: backlog-plan.sh < <records>"

fx_report_fails

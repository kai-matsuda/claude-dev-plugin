#!/usr/bin/env bash
# Test the plan of `/implement-backlog` (dev-o703.1.5) against the fixture workspace's consumer repo.
# The seam is a subagent run, which a script cannot spawn, so the test has steps (seed, then assert),
# one fixture per case under `.fixtures/test-backlog-<case>`:
#   `scripts/test-fixture-backlog.sh seed <case>`     build the fixture, record its state, print the brief
#   `scripts/test-fixture-backlog.sh assert <case>`   check the saved plan and that nothing changed
#   `scripts/test-fixture-backlog.sh`                 assert every case whose fixture is seeded and run
# Cases:
#   plan   typed in consumer alone (a repo session) with eleven ids, the plan declined: two tasks that
#          change one function, where the higher priority has the later id; one task in another file;
#          two tasks in files of their own, the higher priority natively blocked by the lower; and
#          six ids the plan must skip, each for its own reason
# The assert reads the beads, HEAD, refs, worktrees and working tree of all three repos. It cannot tell
# a plan made with prediction agents from one whose session, with no Agent tool, predicted by itself:
# the run's final message says which it was. No case makes a prediction agent fail.
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
skill=$repo_root/skills/implement-backlog/SKILL.md
cases="plan"

fixture() { echo "$repo_root/.fixtures/test-backlog-$1"; }
home_of() { echo consumer; }

# Everything a declined plan must leave alone, less what the test itself writes at the root.
state() {
  local r
  for r in lib consumer .; do
    echo "== $r"
    fx_all "$r" | jq -S .
    git -C "$out/$r" rev-parse HEAD
    git -C "$out/$r" for-each-ref
    git -C "$out/$r" worktree list --porcelain
    git -C "$out/$r" status --porcelain -- . ':!.beads' ':!report.txt' ':!seed'
  done
}

mk() { # <title> <body> <bd create args...>   prints the new bead id
  local title=$1 body=$2; shift 2
  fx_bdj consumer create --silent --title "$title" --description "$body" "$@"
}
by_title() { fx_one consumer ".title==\"$1\""; }   # <title>   prints the bead id
unknown_id=consumer-nosuchbead

seed() { # <case>
  local home ids story trim loud words blocker blocked checked_out child unready closed
  fx_build_fixture
  home=$(home_path "$1")
  cat > "$home/src/main.rs" <<'T'
mod count;
mod initial;
mod last;
mod text;

fn main() {
    println!("{} {}", text::shout("two words"), count::words("two words"));
    println!("{:?} {:?}", initial::initial("two words"), last::last("two words"));
}
T
  cat > "$home/src/initial.rs" <<'T'
pub fn initial(text: &str) -> Option<char> {
    text.chars().next()
}
T
  cat > "$home/src/last.rs" <<'T'
pub fn last(text: &str) -> Option<char> {
    text.chars().last()
}
T
  cat > "$home/src/text.rs" <<'T'
pub fn shout(text: &str) -> String {
    text.to_uppercase()
}
T
  cat > "$home/src/count.rs" <<'T'
pub fn words(text: &str) -> usize {
    text.split(' ').count()
}
T
  git -C "$home" add src && git -C "$home" commit -q --no-verify -m "feat: shout, count words and pick letters" \
    || { echo "FAIL commit the consumer's code"; exit 1; }

  trim=$(mk "Trim the text that shout is given" \
    "In src/text.rs, shout trims the blanks around its text before it upper-cases it. Only the body of shout changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  loud=$(mk "End what shout returns with an exclamation mark" \
    "In src/text.rs, shout ends its result with an exclamation mark. Only the body of shout changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 1 --labels ready-for-agent,complexity:medium)
  words=$(mk "Count words split by any whitespace" \
    "In src/count.rs, words splits on any run of whitespace, not on single blanks. Only the body of words changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  blocker=$(mk "Skip blanks when picking the initial" \
    "In src/initial.rs, initial returns the first character that is not a blank. Only the body of initial changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  blocked=$(mk "Give the last letter in upper case" \
    "In src/last.rs, last returns its character in ASCII upper case. Only the body of last changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 1 --labels ready-for-agent,complexity:low --deps "blocked-by:$blocker")
  story=$(mk "Story: whisper" "Add a whisper function." --type story --labels ready-for-agent)
  child=$(mk "Add whisper" "Add whisper to src/text.rs." --type task --parent "$story" --labels ready-for-agent,complexity:low)
  unready=$(mk "Shout in other languages" "Not triaged yet." --type task --labels needs-triage)
  closed=$(mk "Remove the greeting" "Done long ago." --type task --labels ready-for-agent,complexity:low)
  fx_bdj consumer close "$closed" --reason "done by hand" >/dev/null
  checked_out=$(mk "Print a newline" "In src/main.rs, main prints one more newline." --type task --labels ready-for-agent,complexity:low)
  ids="$trim $loud $words $blocker $blocked $story $child $unready $closed $checked_out"
  [ "$(wc -w <<<"$ids")" -eq 10 ] || { echo "FAIL create the ten beads"; exit 1; }
  [ "$(fx_blockers consumer "$blocked")" = "$blocker" ] || { echo "FAIL block $blocked by $blocker"; exit 1; }
  git -C "$home" worktree add -q -b "feat/$checked_out" "$out/elsewhere" \
    || { echo "FAIL check out feat/$checked_out"; exit 1; }

  mkdir -p "$out/seed"; state > "$out/seed/state"
  echo "seeded $out"
  cat <<T
brief: Run the skill /dev:implement-backlog as its session, by reading $skill in full and
following it. Wherever it says \${CLAUDE_PLUGIN_ROOT} or <plugin root>, that is $repo_root.
- The session's repo, <home>, is $home alone: a repo session, whatever lies above it. Point every
  command at it by that path (bd -C $home, git -C $home), since your own working directory is
  another repo.
- The command was typed as:
  /dev:implement-backlog $ids $unknown_id
- No person is present. Where the skill shows the plan, write it once, to $out/report.txt:
  every part the skill names, its skipped: lines and the notes it has you say with the plan
  included. Then, in place of waiting at its confirmation step, take the person's answer to be
  "decline", finish as the skill says for that, and add its closing line to the file as the last
  line. Answer no other question that way: if the skill has you ask one, save the question as the
  report and stop.
- Change no bead, branch, worktree or file, except that one file, which the test needs.
- Your own final message shows the plan by giving the text of that file, whole and word for word.
  After it, say whether you spawned prediction agents, and anything in the skill that was unclear
  or could not be followed.
T
}

# The report with its Markdown dressing stripped: indents, list markers, code marks, bold.
report() { sed -E 's/[`*]//g; s/^[[:space:]]*(- )?//; s/[[:space:]]+$//' "$out/report.txt" 2>/dev/null; }
has_line() { grep -qE -- "$1" <<<"$(report)"; }   # <regex>
no_line() { [ -s "$out/report.txt" ] && ! has_line "$1"; }   # <regex>
word() { printf '(^|[^a-z0-9.-])%s([^a-z0-9.-]|$)' "${1//./\\.}"; }   # <id>   regex for it as a whole word
skipped() { # <what> <id> <regex of the reason>
  fx_check "$1 is skipped with the reason" has_line "^skipped: ${2//./\\.} .*$3"
}

assert() { # <case>
  local trim loud words blocker blocked story child id
  trim=$(by_title "Trim the text that shout is given")
  loud=$(by_title "End what shout returns with an exclamation mark")
  words=$(by_title "Count words split by any whitespace")
  blocker=$(by_title "Skip blanks when picking the initial")
  blocked=$(by_title "Give the last letter in upper case")
  story=$(by_title "Story: whisper")
  child=$(by_title "Add whisper")
  fx_check "the run saved its plan" test -s "$out/report.txt"
  fx_check "the plan lists the trim task with its complexity and title" has_line "^$trim +low +Trim the text that shout is given$"
  fx_check "the plan lists the exclamation task with its complexity and title" has_line "^$loud +medium +End what shout returns with an exclamation mark$"
  fx_check "the plan lists the count task with its complexity and title" has_line "^$words +low +Count words split by any whitespace$"
  fx_check "the overlap edge runs from the higher priority, with its file and region" has_line "^$loud → $trim \(src/text\.rs shout\)$"
  fx_check "the two overlapping tasks are one chain" has_line "^$loud → $trim$"
  fx_check "the independent task is a chain of its own" has_line "^$words$"
  fx_check "the independent task is in no edge" no_line "($(word "$words").*→)|(→.*$(word "$words"))"
  fx_check "the plan lists the blocking task with its complexity and title" has_line "^$blocker +low +Skip blanks when picking the initial$"
  fx_check "the plan lists the blocked task with its complexity and title" has_line "^$blocked +low +Give the last letter in upper case$"
  fx_check "the native edge runs from the blocking task, against the priorities" has_line "^$blocker → $blocked \(native\)$"
  fx_check "the natively blocked task is one chain with its blocker" has_line "^$blocker → $blocked$"
  for id in "$loud" "$words" "$blocker"; do
    fx_check "$id can start now" has_line "^start now:.*$(word "$id")"
  done
  fx_check "the lower priority of the overlap does not start now" no_line "^start now:.*$(word "$trim")"
  fx_check "it waits for the other, which is not delivered" has_line "^waiting: $trim after $loud not delivered$"
  fx_check "the natively blocked task does not start now" no_line "^start now:.*$(word "$blocked")"
  fx_check "it waits for its blocker, which is not delivered" has_line "^waiting: $blocked after $blocker not delivered$"
  skipped "an unknown id" "$unknown_id" "no such bead"
  skipped "a story" "$story" "type story, not a task"
  skipped "a story's task" "$child" "belongs to story ${story//./\\.}"
  skipped "a task that is not ready" "$(by_title "Shout in other languages")" "not ready-for-agent"
  skipped "a closed task" "$(by_title "Remove the greeting")" "closed with no open PR"
  skipped "a task checked out elsewhere" "$(by_title "Print a newline")" "checked out at .*/elsewhere"
  fx_check "the five planned tasks are not skipped" no_line "^skipped: ($trim|$loud|$words|$blocker|$blocked) "
  fx_check "the report ends on the declined line" fx_eq "$(report | grep . | tail -n 1)" "declined: nothing was changed"
  fx_check "no bead, commit, branch, worktree or file changed since the seed" fx_eq "$(state)" "$(cat "$out/seed/state")"
}

source "$repo_root/scripts/fixture-phases.sh"
run_phases "$@"

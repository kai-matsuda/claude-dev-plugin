#!/usr/bin/env bash
# Test `/implement-backlog`, its plan (dev-o703.1.5) and its run (dev-o703.1.6), against the fixture
# workspace's consumer repo.
# The seam is a subagent run, which a script cannot spawn, so the test has steps (seed, then assert),
# one fixture per case under `.fixtures/test-backlog-<case>` (under $FIXTURE_BASE when set, where make
# check's test-fixture-brief-tree.sh seeds each case unattended):
#   scripts/test-fixture-backlog.sh seed <case>     build the fixture, record its state, print the brief
#   scripts/test-fixture-backlog.sh assert <case>   check the saved report and the state it left
#   scripts/test-fixture-backlog.sh                 assert every case whose fixture is seeded and run
# Cases:
#   plan   typed in consumer alone (a repo session) with eleven ids, the plan declined: two tasks that
#          change one function, where the higher priority has the later id; one task in another file;
#          two tasks in files of their own, the higher priority natively blocked by the lower; and
#          six ids the plan must skip, each for its own reason
#   run    typed in consumer alone with three ids, the plan confirmed: two tasks in files of their own,
#          and a third natively blocked by one of them. Consumer has no remote, so a delivery is a local
#          branch, and nothing merges it: the third task waits
#   closed typed in consumer alone with no ids, the plan declined, on a GitHub origin with no network
#          whose gh is a stub the brief names (forge/gh beside the fixture, answering from the repo's
#          real branches, so a PR reads as conflicted when git cannot merge it into main). One open task
#          that changes a function, and four open PRs: a clean one of a closed standalone task that
#          changes that function too, a conflicted one of another closed standalone task, a conflicted
#          one of a closed story's task, and a conflicted one of a branch with no task bead. The open
#          task and the conflicted standalone task are candidates, the latter as a branch update; the
#          clean PR of a closed task still orders the open task; the story's task and the PR with no
#          task bead are not added
# The plan and closed asserts read the report, and the beads, HEAD, refs, worktrees and working tree of
# the repos they name. They cannot tell a plan made with prediction agents from one whose session, with
# no Agent tool, predicted by itself: the run's final message says which it was. No case makes a
# prediction agent fail.
# The run assert builds each delivered branch and runs it, so a bead closed over missing code fails. It
# cannot tell who wrote the code: the brief has the run name every agent it spawned, and whoever drives
# the case checks that against the transcript. No case makes a task fail or cuts an agent off.
# The run case is owed at a task gate (the orchestration doc's Owed run). A runner too deep fails
# the assert: that says the case was run too deep, not that the skill is wrong.
# Every brief carries fx_tree_line, which tells the agents to follow this tree's skills, not the installed
# plugin's copy. That the brief carries it is tested by test-fixture-brief-tree.sh; that an agent obeys
# it is for whoever drives the case to check in the transcript.
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
skill=$repo_root/skills/implement-backlog/SKILL.md
cases="plan run closed"

fixture() { echo "${FIXTURE_BASE:-$repo_root/.fixtures}/test-backlog-$1"; }
home_of() { echo consumer; }

# Everything in <repo>... that a run with no business there must leave alone, less what every case
# writes at the root and <own file>, the root files this case alone writes.
state() { # "<own file> ..." <repo>...
  local r f skip=(':!.beads' ':!report.txt' ':!seed')
  for f in $1; do skip+=(":!$f"); done
  shift
  for r in "$@"; do
    echo "== $r"
    fx_all "$r" | jq -S .
    git -C "$out/$r" rev-parse HEAD
    git -C "$out/$r" for-each-ref
    git -C "$out/$r" worktree list --porcelain
    git -C "$out/$r" status --porcelain -- . "${skip[@]}"
  done
}
plan_state() { state "" lib consumer .; }
run_state() { state "plan.txt built" lib .; }

mk() { # <title> <body> <bd create args...>   prints the new bead id
  local title=$1 body=$2; shift 2
  fx_bdj consumer create --silent --title "$title" --description "$body" "$@"
}
by_title() { fx_one consumer ".title==\"$1\""; }   # <title>   prints the bead id
unknown_id=consumer-nosuchbead

# The modules the cases' tasks change.
write_modules() { # <home>
  cat > "$1/src/initial.rs" <<'T'
pub fn initial(text: &str) -> Option<char> {
    text.chars().next()
}
T
  cat > "$1/src/last.rs" <<'T'
pub fn last(text: &str) -> Option<char> {
    text.chars().last()
}
T
  cat > "$1/src/text.rs" <<'T'
pub fn shout(text: &str) -> String {
    text.to_uppercase()
}
T
  cat > "$1/src/count.rs" <<'T'
pub fn words(text: &str) -> usize {
    text.split(' ').count()
}
T
}

# How the run is told where it is, what stands in for the plugin root and that its agents follow
# the tree's skills, not the installed plugin's (fx_tree_line).
brief_head() { # <home>
  cat <<T
brief: Run the skill /dev:implement-backlog as its session, by reading $skill in full and
following it. Wherever it says \${CLAUDE_PLUGIN_ROOT} or <plugin root>, that is $repo_root.
- The session's repo, <home>, is $1 alone: a repo session, whatever lies above it. Point every
  command at it by that path (bd -C $1, git -C $1), since your own working directory is
  another repo.
T
  fx_tree_line
}

# What a case whose plan is declined asks of the run, after the command it was typed as.
decline_brief() {
  cat <<T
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

seed() { "seed_$1"; }       # <case>
assert() { "assert_$1"; }   # <case>

seed_plan() {
  local home ids story trim loud words blocker blocked checked_out child unready closed
  fx_build_fixture
  home=$(home_path plan)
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
  write_modules "$home"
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

  mkdir -p "$out/seed"; plan_state > "$out/seed/state"
  echo "seeded $out"
  brief_head "$home"
  cat <<T
- The command was typed as:
  /dev:implement-backlog $ids $unknown_id
T
  decline_brief
}

closed_state() { state "forge" lib consumer .; }

# A branch off main with one commit that rewrites <file>, left as a delivered task's open PR would be.
delivered_branch() { # <home> <id> <file> <text>   prints the tip
  git -C "$1" switch -q -c "feat/$2" main || return 1
  printf '%s\n' "$4" > "$1/$3"
  git -C "$1" add "$3" && git -C "$1" commit -q --no-verify -m "feat: change $3" || return 1
  git -C "$1" rev-parse HEAD
  git -C "$1" switch -q main
}

# A commit on main that rewrites <file>, so that a branch that rewrote it differently cannot merge.
advance_main() { # <home> <file> <text>
  printf '%s\n' "$3" > "$1/$2"
  git -C "$1" add "$2" && git -C "$1" commit -q --no-verify -m "feat: change $2 on main"
}

forge_slug=fixture-org/consumer
pr_shipped=1 pr_stale=2 pr_child=3 pr_stray=4
pr_url() { echo "https://github.com/$forge_slug/pull/$1"; }   # <number>

# The stub gh at <dir>/gh, for a run with no network: it lists the PRs of <dir>/prs.json and reads each
# one's state from the repo at <home>, a PR being CONFLICTING when git cannot merge its branch into
# main (merge-tree exit 1; any other exit of it is an error). A subcommand or a flag it does not know
# fails and says so, as does a PR that is none of the listed ones. A PR is given by number or URL.
write_forge() { # <dir> <home> <number>:<branch>...
  local dir=$1 home=$2 pair
  shift 2
  mkdir -p "$dir"
  echo "$home" > "$dir/home"
  echo "$forge_slug" > "$dir/slug"
  for pair in "$@"; do
    jq -n -c --argjson n "${pair%%:*}" --arg url "$(pr_url "${pair%%:*}")" --arg b "${pair#*:}" '{number: $n, url: $url, headRefName: $b}'
  done | jq -s . > "$dir/prs.json"
  cat > "$dir/gh" <<'T'
#!/usr/bin/env bash
dir=$(cd "$(dirname "$0")" && pwd)
home=$(cat "$dir/home")
set -o pipefail
fail() { echo "stub gh: unsupported: $*" >&2; exit 1; }
fields="" query="" pr="" names=no sub="$1 $2"
[ $# -ge 2 ] || fail "$*"
shift 2
while [ $# -gt 0 ]; do
  case $1 in
    --json) fields=$2; shift ;;
    -q|--jq) query=$2; shift ;;
    -R|--repo|--state|-s|--limit|-L) shift ;;
    --name-only) names=yes ;;
    --patch|--color=*) ;;
    -*) fail "flag $1" ;;
    *) pr=$1 ;;
  esac
  shift
done
mergeable() { # <branch>
  git -C "$home" merge-tree --write-tree main "$1" >/dev/null 2>&1
  case $? in 0) echo MERGEABLE ;; 1) echo CONFLICTING ;; *) fail "merge-tree main $1" ;; esac
}
live() {
  local p b m o
  jq -c '.[]' "$dir/prs.json" | while read -r p; do
    b=$(jq -r .headRefName <<<"$p")
    m=$(mergeable "$b") || exit 1
    o=$(git -C "$home" rev-parse "$b") || exit 1
    jq -c --arg m "$m" --arg o "$o" '. + {state: "OPEN", mergeable: $m, headRefOid: $o}' <<<"$p"
  done | jq -s .
}
find_pr() { # <number or url>
  live | jq -c --arg n "$1" 'map(select((.number | tostring) == $n or .url == $n))[0] // empty' | { read -r found && echo "$found"; } || fail "no PR $1"
}
project() { jq -c --arg f "$fields" 'def pick: . as $p | ($f | split(",")) | map({key: ., value: $p[.]}) | from_entries; if type == "array" then map(pick) else pick end'; }
show() { if [ -n "$query" ]; then jq -r "$query"; else jq -c .; fi; }
case $sub in
  "repo view")
    jq -n -c --arg s "$(cat "$dir/slug")" '{name: ($s | split("/")[1]), nameWithOwner: $s, url: ("https://github.com/" + $s)}' \
      | { if [ -n "$fields" ]; then project; else cat; fi; } | show ;;
  "pr list") live | project | show ;;
  "pr view") find_pr "$pr" | project | show ;;
  "pr diff")
    head=$(find_pr "$pr" | jq -r .headRefName) || exit 1
    if [ $names = yes ]; then git -C "$home" diff --name-only "main...$head"; else git -C "$home" diff "main...$head"; fi ;;
  *) fail "$sub" ;;
esac
T
  chmod +x "$dir/gh"
}

# A closed task as delivered: its branch off main with one rewritten file, a pr: note naming PR <number>.
deliver() { # <home> <id> <number> <file> <text>
  local tip
  tip=$(delivered_branch "$1" "$2" "$4" "$5") || { echo "FAIL make feat/$2"; exit 1; }
  fx_bdj consumer note "$2" "pr: $(pr_url "$3")" >/dev/null
  fx_bdj consumer close "$2" --reason "delivered: feat/$2 $tip" >/dev/null
}

seed_closed() {
  local home open shipped stale story child
  fx_build_fixture
  home=$(home_path closed)
  cat > "$home/src/main.rs" <<'T'
mod count;
mod initial;
mod last;
mod text;

fn main() {
    println!("{} {}", text::shout("two words"), count::words("two words"));
}
T
  write_modules "$home"
  git -C "$home" add src && git -C "$home" commit -q --no-verify -m "feat: shout and count words" \
    || { echo "FAIL commit the consumer's code"; exit 1; }

  open=$(mk "Trim the text that shout is given" \
    "In src/text.rs, shout trims the blanks around its text before it upper-cases it. Only the body of shout changes: the crate has no tests and no docs, and this task adds none." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  shipped=$(mk "End what shout returns with an exclamation mark" \
    "In src/text.rs, shout ends its result with an exclamation mark. Only the body of shout changes." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  stale=$(mk "Skip blanks when picking the initial" \
    "In src/initial.rs, initial returns the first character that is not a blank." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  story=$(mk "Story: count" "Count words better." --type story --labels ready-for-agent)
  child=$(mk "Count words split by any whitespace" \
    "In src/count.rs, words splits on any run of whitespace." \
    --type task --parent "$story" --labels ready-for-agent,complexity:low)
  deliver "$home" "$shipped" "$pr_shipped" src/text.rs $'pub fn shout(text: &str) -> String {\n    format!("{}!", text.to_uppercase())\n}'
  deliver "$home" "$stale" "$pr_stale" src/initial.rs $'pub fn initial(text: &str) -> Option<char> {\n    text.chars().find(|c| *c != \' \')\n}'
  deliver "$home" "$child" "$pr_child" src/count.rs $'pub fn words(text: &str) -> usize {\n    text.split_whitespace().count()\n}'
  delivered_branch "$home" "$unknown_id" src/last.rs $'pub fn last(text: &str) -> Option<char> {\n    text.chars().last().map(|c| c.to_ascii_uppercase())\n}' >/dev/null \
    || { echo "FAIL make feat/$unknown_id"; exit 1; }
  # main moves on, so the branches that rewrote these files differently no longer merge into it
  advance_main "$home" src/initial.rs $'pub fn initial(text: &str) -> Option<char> {\n    text.chars().next().map(|c| c.to_ascii_uppercase())\n}' \
    && advance_main "$home" src/count.rs $'pub fn words(text: &str) -> usize {\n    text.split(\' \').filter(|w| !w.is_empty()).count()\n}' \
    && advance_main "$home" src/last.rs $'pub fn last(text: &str) -> Option<char> {\n    text.chars().rev().next()\n}' \
    || { echo "FAIL move main on"; exit 1; }
  [ "$(git -C "$home" branch --show-current)" = main ] || { echo "FAIL return to main"; exit 1; }
  write_forge "$out/forge" "$home" "$pr_shipped:feat/$shipped" "$pr_stale:feat/$stale" "$pr_child:feat/$child" "$pr_stray:feat/$unknown_id"
  git -C "$home" remote add origin "https://github.com/$forge_slug.git" || { echo "FAIL add the origin"; exit 1; }

  mkdir -p "$out/seed"; closed_state > "$out/seed/state"
  echo "seeded $out"
  brief_head "$home"
  cat <<T
- The command was typed as:
  /dev:implement-backlog
- The repo's origin is the GitHub repo $forge_slug, and there is no network: fetch and push nothing.
  Run every gh command as $out/forge/gh in place of gh, which answers from files here.
T
  decline_brief
}

seed_run() {
  local home ids loud words blocked
  fx_build_fixture
  home=$(home_path run)
  cat > "$home/src/main.rs" <<'T'
mod count;
mod initial;
mod last;
mod text;

fn main() {
    println!("{}", text::shout("two  words"));
    println!("{}", count::words("two  words"));
    println!("{:?} {:?}", initial::initial("two  words"), last::last("two  words"));
}
T
  write_modules "$home"
  # a task is delivered only on a green make check, which check.sh refuses in a repo without the target
  printf 'check:\n\tcargo build --offline --quiet\n' > "$home/Makefile"
  # .beads/ untracked, so that a worktree has no copy of it: bd finds the main checkout's database from
  # a worktree by the .git directory's parent, which here is .git-dirs (fixture-workspace.sh's Sandbox
  # note), and a tracked copy without a database stops it from walking up to consumer's instead
  printf '%s\n' /.claude/worktrees/ /.worktrees/ /.spec-notes/ /.tmp/ /.beads/ >> "$home/.gitignore"
  git -C "$home" rm -rq --cached .beads && git -C "$home" add src Makefile .gitignore \
    && git -C "$home" commit -q --no-verify -m "feat: shout, count words and pick letters" \
    || { echo "FAIL commit the consumer's code"; exit 1; }

  loud=$(mk "End what shout returns with an exclamation mark" \
    "In src/text.rs, shout ends its result with one exclamation mark. Only the body of shout changes: the crate has no tests and no docs, and this task adds none; make check builds it, and cargo run shows the result." \
    --type task --priority 1 --labels ready-for-agent,complexity:low)
  words=$(mk "Count words split by any whitespace" \
    "In src/count.rs, words splits on any run of whitespace, not on single blanks. Only the body of words changes: the crate has no tests and no docs, and this task adds none; make check builds it, and cargo run shows the result." \
    --type task --priority 2 --labels ready-for-agent,complexity:low)
  blocked=$(mk "Give the last letter in upper case" \
    "In src/last.rs, last returns its character in ASCII upper case. Only the body of last changes: the crate has no tests and no docs, and this task adds none; make check builds it, and cargo run shows the result." \
    --type task --priority 1 --labels ready-for-agent,complexity:low --deps "blocked-by:$loud")
  ids="$loud $words $blocked"
  [ "$(wc -w <<<"$ids")" -eq 3 ] || { echo "FAIL create the three beads"; exit 1; }
  [ "$(fx_blockers consumer "$blocked")" = "$loud" ] || { echo "FAIL block $blocked by $loud"; exit 1; }

  mkdir -p "$out/seed"; run_state > "$out/seed/state"
  waiting_bead "$blocked" > "$out/seed/waiting"
  git -C "$home" rev-parse main > "$out/seed/main"
  echo "seeded $out"
  brief_head "$home"
  cat <<T
- The command was typed as:
  /dev:implement-backlog $ids
- No person is present. Where the skill shows the plan, write it to $out/plan.txt and take the
  person's answer at the confirmation step to be "confirm". Answer no other question that way:
  if the skill has you ask one, save the question as the report (below) and stop.
- Drive this run as the top-level session itself: hand this brief to no agent. It needs three
  further levels of agents below you: implement-task, task orchestrator, implementer. With fewer
  it ends \`failed: no Agent tool\`, and the case's assert fails.
- Go on as the skill says, for real: every task is built by the agents the skill has you spawn.
  Never do a task's work yourself, never write a bead's note or close a bead yourself, and never
  write a report line for something that did not happen. If you have no Agent tool, do what the
  skill says for that, its whole final report included. Add to each brief you spawn: "If you,
  or an agent below you, have no Agent tool, do no one else's work in its place: end with the line
  \`failed: no Agent tool\`, naming the agent that lacked it." A run that ends that way is a
  true result, and the report says so.
- The repo is a throwaway fixture with no remote. Nothing is pushed, and nothing outside $out
  changes.
- Save the skill's final report, whole, to $out/report.txt once every agent has reported. Write
  that file once, and no other file but the plan's.
- Your own final message gives the text of that file word for word. After it, name every agent you
  spawned by its description and id, with the last line it reported, and say anything in the skill
  that was unclear or could not be followed.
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

assert_plan() {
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
  fx_check "no bead, commit, branch, worktree or file changed since the seed" fx_eq "$(plan_state)" "$(cat "$out/seed/state")"
}

assert_closed() {
  local open shipped stale child
  open=$(by_title "Trim the text that shout is given")
  shipped=$(by_title "End what shout returns with an exclamation mark")
  stale=$(by_title "Skip blanks when picking the initial")
  child=$(by_title "Count words split by any whitespace")
  fx_check "the run saved its plan" test -s "$out/report.txt"
  fx_check "the plan lists the open task with its complexity and title" has_line "^$open +low +Trim the text that shout is given$"
  fx_check "the closed task whose PR is conflicted is a candidate, with its complexity and title" has_line "^$stale +low +Skip blanks when picking the initial$"
  fx_check "it is planned as a branch update" has_line "^branch updates:.*$(word "$stale")"
  fx_check "it is neither started nor resumed" no_line "^(start now|resumes):.*$(word "$stale")"
  fx_check "the closed task whose PR merges cleanly is not a candidate" no_line "^$shipped +(low|medium|high|-) "
  fx_check "nor a branch update" no_line "^branch updates:.*$(word "$shipped")"
  fx_check "its PR still orders the open task, from the PR" has_line "^$shipped → $open \(src/text\.rs shout\)$"
  fx_check "the open task waits for that PR" has_line "^waiting: $open after $shipped $(pr_url "$pr_shipped")$"
  fx_check "the closed tasks get no skipped: line" no_line "^skipped: ($shipped|$stale|$child) "
  fx_check "the story's task is not in the plan at all" no_line "$(word "$child")"
  fx_check "the conflicted PR with no task bead is added nowhere" no_line "^(skipped|start now|resumes|branch updates|waiting):.*$(word "$unknown_id")|^$unknown_id "
  fx_check "the report ends on the declined line" fx_eq "$(report | grep . | tail -n 1)" "declined: nothing was changed"
  fx_check "no bead, commit, branch, worktree or file changed since the seed" fx_eq "$(closed_state)" "$(cat "$out/seed/state")"
}

# The waiting task's own fields; its blocker's close does not show in them.
waiting_bead() { # <id>
  fx_field consumer "$1" '{status, assignee, notes, labels, updated_at}'
}
last_note() { # <id> <kind>   prints the last note of that kind, without the kind
  fx_field consumer "$1" '.notes // ""' | sed -n "s/^$2: //p" | tail -n 1
}
commit_with_trailer() { # <home> <id> <tip>   a commit of the task's own on the branch, not a merge
  git -C "$1" log --no-merges --format='%(trailers:key=Bead,valueonly)' "$(cat "$out/seed/main")..$3" | grep -qxF -- "$2"
}
built_output() { # <home> <id> <tip>   what the program prints, built from the tip's own tree
  local dir=$out/built/$2
  rm -rf "${dir:?}" && mkdir -p "$dir" && git -C "$1" archive "$3" | tar -x -C "$dir" \
    && cargo run --offline --quiet --manifest-path "$dir/Cargo.toml"
}
delivered() { # <home> <what> <id> <output its branch gives>
  local tip
  tip=$(git -C "$1" rev-parse -q --verify "refs/heads/feat/$3^{commit}")
  fx_check "$2: has the branch feat/$3" test -n "$tip"
  fx_check "$2: the branch carries a commit with its Bead: trailer" commit_with_trailer "$1" "$3" "${tip:-none}"
  fx_check "$2: the branch does what the task asks and nothing else" fx_eq "$(built_output "$1" "$3" "${tip:-none}" 2>/dev/null)" "$4"
  fx_check "$2: the reviewed tip is the branch's" fx_eq "$(last_note "$3" review)" "${tip:-none}"
  fx_check "$2: the delivered tip is the branch's" fx_eq "$(last_note "$3" delivered | cut -d' ' -f1)" "${tip:-none}"
  fx_check "$2: the pr: note names the branch and its tip" fx_eq "$(last_note "$3" pr)" "feat/$3 ${tip:-none}"
  fx_check "$2: the bead is closed as delivered" fx_eq "$(fx_field consumer "$3" '.status + " " + (.close_reason // "")')" \
    "closed delivered: feat/$3 ${tip:-none}"
  fx_check "$2: the report names the branch and its tip" has_line "^PR: $3 feat/$3 ${tip:-none}$"
  fx_check "$2: its owner worktree is removed" test -n "$tip" -a ! -e "$1/.worktrees/backlog-$3"
}

assert_run() {
  local home loud words blocked
  home=$(home_path run)
  loud=$(by_title "End what shout returns with an exclamation mark")
  words=$(by_title "Count words split by any whitespace")
  blocked=$(by_title "Give the last letter in upper case")
  fx_check "the run saved its report" test -s "$out/report.txt"
  delivered "$home" "the exclamation task" "$loud" $'TWO  WORDS!\n3\nSome(\'t\') Some(\'s\')'
  delivered "$home" "the count task" "$words" $'TWO  WORDS\n2\nSome(\'t\') Some(\'s\')'
  fx_check "the two frontier tasks' branches are the only delivered ones" \
    fx_eq "$(git -C "$home" for-each-ref --format='%(refname:short)' refs/heads/feat/ | sort)" \
    "$(printf 'feat/%s\n' "$loud" "$words" | sort)"
  fx_check "the waiting task's bead is as it was seeded" fx_eq "$(waiting_bead "$blocked")" "$(cat "$out/seed/waiting")"
  fx_check "the default branch has not moved" fx_eq "$(git -C "$home" rev-parse main)" "$(cat "$out/seed/main")"
  fx_check "the owner checkout is still on it" fx_eq "$(git -C "$home" branch --show-current)" main
  fx_check "the owner checkout is the only worktree left" \
    fx_eq "$(git -C "$home" worktree list --porcelain | grep -c '^worktree ')" 1
  fx_check "the owner checkout is clean" fx_eq "$(git -C "$home" status --porcelain -- . ':!.beads')" ""
  fx_check "the report has the task waiting on its predecessor's branch" has_line "^waiting: $blocked after $loud feat/$loud$"
  fx_check "the report names the merge that releases it" has_line "^merge next: feat/$loud unblocks $blocked$"
  fx_check "the report gives the command that continues" has_line "^resume: /dev:implement-backlog $blocked$"
  fx_check "the report names no failure" no_line "^failed:"
  fx_check "the report ends the run as a human stop" has_line "^ended: human stop$"
  fx_check "lib and the workspace root are as they were seeded" fx_eq "$(run_state)" "$(cat "$out/seed/state")"
}

source "$repo_root/scripts/fixture-phases.sh"
run_phases "$@"

# Harness mechanics

How an agent behaves inside this harness (Claude Code): how it waits, what it runs in the
foreground, how it commits, where scratch files go and what to do when an agent is cut off.
These are mechanics, not the orchestration model: the model, the review loop and the frontier
are in `orchestration.md`, and a brief that sends a subagent to commit or run Bash points
at this doc for them. The working-directory preflight stays in `orchestration.md`, where the skills that
run it pin it. Terms are those of `GLOSSARY.md` in the plugin repo.

**Waiting.** An orchestrator waits for its subagent's report by ending its turn.
An Agent call returns at once in this harness ("Async agent launched successfully"),
whichever way `run_in_background` is written. `run_in_background` is a JSON boolean, so
the string `"false"` is truthy and launches in the background, which is how every call in
INFRA-29's run 2 was written (2026-10-23, Claude Code 2.1.306); the epic orchestrator's call that
omitted the field launched async as well; and a task orchestrator of that run reported that
the Agent tool it saw had no `run_in_background` parameter at all. So on 2.1.306 the field
is absent for a nested agent, and a boolean `false` there has nothing to switch; whether a
top-level session's boolean `false` is honoured was not tested, and nothing here depends
on it. There is no foreground spawn. A child's report reaches its parent only as
the Agent tool's completion notification, and only while the parent is still waiting on
work it spawned; so after spawning, the orchestrator ends its turn, the notification
resumes it with the report, and the top-level orchestrator, epic or backlog, never has to
relay a report by `SendMessage`.
The subagent hand-back tool, `SubagentHandback`, is an orchestrator's final call: it ends the
run, and its caller acts on the hand-back at once. So an orchestrator calls it only once every
child it spawned has reported; while a child is live, the orchestrator ends its turn without a
hand-back and the child's report resumes it. A task orchestrator that handed back `failed` two
seconds after spawning its implementer left that implementer running with no orchestrator to
gate it, which cost a retry and a merge fix-up (INFRA-45, dev-shzk).
A batch is the same: spawn every call in one message, end the turn, and act on each
report as its notification arrives. An orchestrator never polls: not in a Bash loop,
foreground or background, on `bd show` of the task's status, on `sleep` or on the
process list, and not with a `Monitor` on a bead, which is a background call behind a
filter (the Idle rule).
`pgrep` cannot list processes in the sandbox (`sysmond service not found`,
`Cannot get process list`), so a wait loop built on it exits at once and reports done over
a child still running; a `bd show` loop holds a shell for as long as the child runs and
tells the orchestrator nothing the report will not (INFRA-28's run 1, 2026-10-20: 21 of 45
background shells were killed, one printing the same two `in_progress` tasks for an hour).

**Idle rule.** Every subagent below the top-level orchestrator, epic or backlog, runs Bash
in the foreground only (`timeout` up to 600000 ms) and never starts a background Bash call
or a `Monitor` on a bead. The harness notifies a parent of a child's turn ending only when
nothing is live below the child. A turn that ends with an Agent child mid-turn
keeps the parent waiting, which is how a nested orchestrator waits (above); a turn that
ends with a background Bash call or a `Monitor` still running counts as idle, not live.
The parent is then resumed with that interim notification as the child's report, the
parent is marked finished when the parent's own turn ends, and the child's real report,
once the background call completes, escapes to the top-level session (the probe of
2026-10-23: a haiku parent spawned a haiku child that ran `sleep` in a background Bash call
and ended its turn; the parent was resumed with the interim notification and listed as
finished, and the child's final line went to the top-level session). A `Monitor` is that
same background call behind a filter, so it is no better. Nor is a call left at the Bash
tool's 120-second default: the harness moves one that runs longer to the background, the
same idle state, so every run of the check command (`make check`, the Check command rule
in `orchestration.md`) and any other long lint or test run passes `timeout: 600000` on its
Bash call (INFRA-30's run: two `make lint` calls
were backgrounded that way, and one agent went looking for its own process with `ps`).
This is the mechanism behind the no-polling rule above, and why INFRA-29's until-loops
and Monitors woke agents with stale state. The one long shell wait is the story orchestrator's
forge gate (the orchestration doc's Delivery section): one
foreground Bash call, the forge-wait script, that waits for the PR's forge checks on the
pushed tip, bounded by its `timeout: 600000` and run again while a check is still pending, at
most six calls (its merge-state re-read before it is at most six plain reads with a `sleep 10`
call between).
The Bash tool's text says foreground `sleep` is blocked and points at `Monitor`; a check
(2026-10-22, chezmoi-sn1) ran a foreground `until` loop unblocked in a session and in a subagent
alike, and the observed run wins.

**Commits.** A commit a hook rejects (commit-msg or pre-commit) is fixed and retried
before any other `git` operation, and a branch is merged only onto a clean tree:
`git status --porcelain --untracked-files=no` prints nothing. `git merge` carries
uncommitted changes through when they touch no file the merge does, so a skipped retry
goes unnoticed (INFRA-28's run 1, 2026-10-20: an implementer whose subject failed the
72-character limit merged `feat/infra-28` over its uncommitted fixes and committed them
after the merge). A message with a trailer paragraph (`Bead:`, `Refs:`) is written whole,
trailers included, to `<worktree>/.tmp/commit-msg` with the Write tool and committed with
`git -C <worktree> commit -F <worktree>/.tmp/commit-msg`, a form the worktree guard accepts;
a second `-m $'...'` for the trailers is refused as "git in a form too complex to verify"
and costs a retry (INFRA-35, 2026-10-27). Write refuses to overwrite a file the session
has not Read, so a leftover `<worktree>/.tmp/commit-msg` is Read first: an agent following another into the same
worktree (a fix-up, a conflict resolution) or a re-run after a cut-off finds the earlier
message there and would spend a retry on it. Every brief to an agent that commits or merges
(implementer, fix-up included, task orchestrator, story orchestrator) names this rule.

The message is written whole, its trailers one last paragraph with no blank line between them:

```
<subject, in the person's and the repo's style>

The Commits rule shows its example message as it is written.

Bead: <task-id>
Refs: <KEY>-<n>
Co-Authored-By: <model> <noreply@anthropic.com>
Claude-Session: <session-url>
```

**Cut-off agents.** An Agent call that returns an API error (`HTTP 429 You've hit your
session limit`) in place of a report is a **cut-off**: the child and everything below it
stop where they are, context, worktree and claimed task intact (INFRA-28's run 1,
2026-10-20). Only the turn of the session itself is one a `SendMessage` reply reaches, so
only a **top-level orchestrator**, epic or backlog, resumes an agent, and only a story
orchestrator it spawned (for the backlog orchestrator, an agent running
`/dev:implement-task`). First the **stop sweep**: `ListAgents`, then `TaskStop` on every
agent id the top-level orchestrator did not itself spawn (the orchestrators' task
orchestrators, implementers and reviewers; a story orchestrator this session spawned, one it
waits on included, is its own and so spared), since a child whose parent's
turn was cut off is owned by no one else and stays listed as running however quiet it is
(that run's implementer, "quiet for over 30 minutes"). Then one line to the same agent id,
`resume: re-read the story and its tasks from the beads and carry on`, or for a standalone
task `resume: re-read the task from its bead and carry on`. The beads and notes
are the truth: a hand-written state summary (what that run sent) and a respawn both lose
what the agent still holds. A story orchestrator missing from `ListAgents` with no
notification is probed with that same line, and one whose reply says the user stopped it
is the replaced case: its work is cancelled, and the `/dev:implement-spec` or
`/dev:implement-backlog` the user types spawns a fresh orchestrator that re-reads the
beads (INFRA-30's run, 2026-10-24). A send of that line that fails, on a resume or a probe,
brings no reply, so it is not waited on. A send refused because no such agent exists means
the agent is gone, and its story or standalone task is spawned afresh. Any other send error
does not show that, so nothing is spawned for the story or task, and it is reported
`failed:` with the error as the reason.
A session with no `ListAgents` tool cannot find a cut-off agent's orphaned children, so no
stop sweep is possible, and resuming the agent could put two agents on one task. There, an
agent whose error notification arrived in this invocation is known to be cut off, so it is
not resumed and nothing is spawned for that agent's unit in this invocation: the unit is
reported `failed:` with the error as the reason. A later typed invocation, in the same
session or a new one, spawns a fresh agent for a unit whose last agent's error arrived in
an earlier invocation, whether or not that invocation reported it `failed:`, and the old
error in the session's context does not make it cut off again (dev-eou2). An agent with
no notification is treated as still running there, and nothing is spawned in its place. The
case covers only the agents a top-level orchestrator would resume; a cut-off epic reviewer
is respawned there without the stop sweep.

Every other agent is replaced, never resumed: to its orchestrator a cut-off child is a
`failed: cut off by <error>` report, and the next pass gives the work a fresh subagent,
same model, same worktree, as a child that needs another pass gets one. A cut-off
is no verdict on the task: it rejoins the frontier with its failure count unchanged. Its
claim outlives the orchestrator, and `bd ready` excludes an `in_progress` task, so the story
orchestrator `bd -C <owner> unclaim <task-id>`s it before the next frontier read. A
fresh task orchestrator at the claim entry has its implementer reset the worktree onto the
integration branch tip with `git reset --keep <branch>` (the task orchestrator's step 2 names the command), so what a cut-off implementer left unmerged there is lost and the task
starts over; one at the gate entry (`/dev:task-orchestrator`'s "Two entries"), sent when the orchestration doc's Cut-off probe finds commits, gates them instead. What reached the integration branch stays.

**Agent depth.** The top-level session is level 0, an agent the session spawns is level 1,
and an agent a level-n agent spawns is level n+1. Observed on
Claude Code in this harness, 2027-01-01 (INFRA-52, dev-a8ou), in two runs and a probe that
all agree: an agent at level 2 has the Agent tool and one at level 3 has none. The passing
run had the top-level session drive the run case of `scripts/test-fixture-backlog.sh`
itself, so implement-task was at level 1 and its task orchestrator at level 2, which
spawned an implementer. The failing run had an agent the top-level session spawned carry it out
(level 1), so implement-task was at level 2 and its task orchestrator at level 3, which
ended `failed: no Agent tool`, twice. A probe agent spawned by a task orchestrator under
implement-spec, also at level 3, reported `Agent tool: absent`. All three come from one
day's runs of one version: a different Claude Code version or harness may put the limit
elsewhere, and the one-child probe below re-tests it.

An agent cannot see its level from its brief, so it cannot tell from the brief whether the
levels it needs remain. The run case needs three levels of agents below whoever follows
its brief (implement-task, task orchestrator, implementer), so only the top-level session
can follow it here. The orchestration doc's Owed run rule is what a task gate does with
such a case.

To re-test, run the one-child probe: at the level in question, an agent with the brief "Say
whether you have the Agent tool and spawn nothing" is spawned by its parent, and reports one
line, `Agent tool: present` or `Agent tool: absent`. A parent with no Agent tool cannot
spawn it, which is itself the answer for that level.

## Scratch space

**Worktrees.** Spawn each implementer with the Agent tool's `isolation: "worktree"` (an
implementer on a fix-up or on a merge-conflict resolution is the exception: it is spawned
without `isolation`, into the worktree and branch the first implementer reported, and reaches
it with `git -C <path>`). The
harness creates the worktree under `.claude/worktrees/agent-<id>/` on a branch named
`worktree-agent-<id>`, registers it with the sandbox, and makes it the subagent's real
working directory, so the brief carries no paths and the subagent runs plain commands with
no `cd`. The harness removes it again if the subagent changed nothing.

Fall back to a hand-rolled worktree at `<owner>/.worktrees/<task-slug>` on
`task/<task-slug>`, made with `workflow-worktree add <owner> task <task-slug> <branch>`,
only when `isolation` is unavailable or the brief says `worktree route: hand-rolled` (a
spawned `/dev:implement-task`'s task orchestrator, whose owner is a worktree: an isolation
worktree lies outside the owner, where the orchestration doc's Cut-off probe does not
look). On that route the brief gives the subagent its absolute worktree path, and the
subagent reaches it with `git -C <path>` and absolute file paths. A branch update
(`/dev:implement-task`'s "Branch update") takes this route too, typed or spawned.
Removing a worktree keeps its `task/<task-slug>` branch. On a later run the same add checks
that branch out as it is, and reuses a worktree already there on it; where the directory was
deleted but is still registered, `workflow-worktree prune <owner>` goes first.

**Worktree command.** Every worktree the workflow makes, removes or prunes itself goes
through the plugin's `workflow-worktree`, called by its bare name, never through git's own
worktree commands (dev-god2):

- `workflow-worktree add <owner> <kind> <id> <start>` prints `made <path>` or
  `reused <path>`. The kind sets the path and the branch: `backlog` is
  `<owner>/.worktrees/backlog-<id>` on `feat/<id>`, `task` is
  `<owner>/.worktrees/<id>` on `task/<id>`, `agent` is
  `<owner>/.claude/worktrees/agent-<id>` on `worktree-agent-<id>`, and `owed` is
  `<owner>/.worktrees/owed-<id>` detached at the full SHA `<start>`. A branch that exists is
  checked out as it is. A missing one is made from `<start>`, a local branch, a
  remote-tracking branch such as `origin/main` or a full SHA, with no upstream. With `-` as
  `<start>` a missing branch is refused, not made; the kind `agent` takes no other
  `<start>`.
- `workflow-worktree remove <owner> <path>` prints `removed <path>` and keeps the branch.
  `<owner>` is the checkout whose `.worktrees/` or `.claude/worktrees/` holds the path. It
  refuses a worktree with uncommitted changes, a locked one, one that holds another worktree
  or a submodule, and one whose path and branch are not the workflow's.
- `workflow-worktree prune <owner>` drops the unlocked entries that have no `gitdir` file
  or whose worktree's `.git` file no longer exists, as when its directory was deleted.

Exit 1 with `error: <text>` is a failure of git or the file system, exit 2 with
`refused: <reason>` a refusal; both are real, so the line is reported and the call is not
rerun with the sandbox disabled. Five have a next step. An `add` cut off or failed while it
wrote the files leaves the worktree locked, and the same `add` finishes it, unless the line
says `invalid path` or `git takes no such path`: then the commit holds a path git refuses,
and it is not run again. One that says `<name>.lock: File exists` met another git command's
lock: the same `add` is run again once that command is done, and a lock that no
running command holds is the person's to delete.
One that says `cannot make branch <branch>: <name>: File exists`, with no `.lock`, is run
again once: if it says so again, a file that names no commit or a directory that is not
empty lies where the branch would go, and that is the person's to delete.
One that says `cannot make branch <branch>: <name> was swapped` found part of the git
directory replaced while it ran: it is not run again, since what lies there now may be taken
as the branch, and the person looks at it first. A refusal that names `/dev:setup` means the
command could not write in the home directory: it ran inside the sandbox, since the call
matched no `workflow-worktree` entry of the setup baseline (not merged, or the call was not
plain), or that directory is not writable. Stop and report that.
Each call is its own plain Bash call, never part of a compound one, since the baseline's
entries are written for the plain call. Files are written as committed, so a file kept in
Git LFS is left as its pointer.

Either way the worktree may start on the wrong base: the harness branches from
`origin/<default-branch>` (unless the repo sets `worktree.baseRef: "head"`), and a
hand-rolled one on a branch an earlier run left is at that run's tip. The subagent's first
act is to reset onto the integration branch tip with `git reset --keep <branch>`, the
command the task orchestrator's step 2 names.

**Literal paths.** Inside a harness worktree, a guard checks each `git` and `bd` call
against the worktree and refuses one whose path comes from a shell variable or sits in a
construct it cannot parse (chezmoi-0jp.22, INFRA-26's fixture run). Spell every
path out literally, one plain command per Bash call. File edits in a worktree go through
the Edit tool, in place of `sed -f` or a python heredoc, so the guard refuses none of the calls.

**TMPDIR.** Every worktree brief (implementer, fix-up included) starts with
`mkdir -p <worktree>/.tmp && export TMPDIR=<worktree>/.tmp`, `<worktree>` the absolute
worktree path spelled out literally: on the hand-rolled route the path the brief gives, on
the harness route the one `pwd` prints, since that brief carries none and the worktree
guard refuses an `export TMPDIR=` whose value holds a variable (`$PWD`) as it refuses one
in a `git` call (Literal paths). On the harness route that is two steps: the first Bash
call is `pwd` alone, and every later `export` spells the path it printed (two agents in
INFRA-35's run skipped the `pwd` and wrote `$PWD`, and the guard refused both).
`.tmp/` is gitignored (`/.tmp/`, the Gitignore rule in `orchestration.md`) and sits
inside the worktree, so the sandbox lets the agent write there whatever temp
directory it inherited, as long as the worktree is where the Worktrees rule puts it, in
the session's repo or under `~/src`. It prevents two failures from INFRA-29's runs (2026-10-23), whose
worktree agents inherited the macOS default temp directory, which the sandbox denies:
`mktemp -d` failing with `mkdtemp failed on /var/folders/.../T/...: Operation not
permitted` (the root of the `rm -rf` incident, chezmoi-cyc), and a heredoc or here-string
failing with `cannot create temp file for here document`, which breaks any script that uses
one (`scripts/lint-skill-docs.sh` did, twice), since bash 3.2 writes a heredoc to a file
under `TMPDIR`. What a worktree agent inherits varies: the worktree probe of 2026-10-23
saw the sandbox's `/tmp/claude-502` there, and its heredocs passed with and without the
line, which makes the agent independent of the draw. Two riders, from that probe. Shell
state does not survive a Bash call (the next call saw the old `TMPDIR` again), so the
`export` is repeated at the head of every call that runs `mktemp`, a heredoc or a script:
`export TMPDIR=<worktree>/.tmp; <command>`. A `git` call takes no such prefix:
git runs alone, each git call its own Bash call with no `export` in front. Nor does a
`workflow-worktree` call: the baseline's entries match only a call that starts with that
name (dev-god2). A script runs as that prefix and the script call alone: its exit code is
read from the tool result and a saved log is read in a separate call, with no `time`
wrapper, no `; echo rc=$?` and no redirect chained into a grep, since the worktree guard
refuses a chain it cannot verify as a script run (dev-zy89). And macOS `mktemp`
(`/usr/bin/mktemp` on Darwin 27, whatever its manual says of `-t`) ignores `TMPDIR`
altogether, with or without `-t`, and uses the user temp directory under `/var/folders`,
so `mktemp -d` always takes an explicit template under the directory,
`mktemp -d <worktree>/.tmp/<name>.XXXXXX` (the bare form failed under the export, the
template form passed; `scripts/fixture-test-lib.sh`'s `fx_scratch_dir` is the same form).

**Throwaway git repos.** A worktree agent that needs a throwaway git repo does not run a
plain `git init`. It sources `scripts/fixture-test-lib.sh` with `repo_root` set to the
worktree, calls `fx_scratch_dir <name>` for a directory under `<worktree>/.fixtures/` (left
in `$scratch`, removed on exit), then `fx_git_repo <dir>` for an empty repo on main with its
git dir beside it and the test identity set. A plain `git init` fails under the sandbox: its
hook-template copy and config write are denied, so it can exit 0 with no HEAD, and git then
discovers upward, so a later add and commit land in the enclosing checkout. `fx_git_repo`
refuses a repo whose top is not `<dir>` for that reason, and keeps the git dir out of any
directory named `.git`, which the sandbox also refuses to write into.

**Diff two files.** To compare a file with a git object, write the other side under
`<worktree>/.tmp` (`git show <rev>:<path> ><worktree>/.tmp/<name>`) and diff the two
paths. Under the sandbox `diff <(...)` fails with `diff: /dev/fd/N: Operation not
permitted` while `cat <(...)` passes, and INFRA-30's run lost 38 comparisons that way.

**Python's cache line.** Under the sandbox a `python3` call prints
`python3: error: couldn't create cache file '/var/folders/.../xcrun_db-...'
(errno=Operation not permitted)` on stderr and still runs. Read stdout past that line
rather than treating the call as failed, or reach for `jq` when the input is JSON.

**Nothing else goes under `/tmp` or the inherited `$TMPDIR`.** A subagent's file-edit
permissions are scoped to the session's working directories, so a worktree there
can be made and then every Write inside it is denied. It looks like a
permissions bug on the path, not a location mistake. The same goes for a file handed to a command that may run outside the sandbox
(`gh pr edit --body-file`): the sandboxed and unsandboxed runs see
different `$TMPDIR`s, so the file is written under `.spec-notes/` or the command fails with
"no such file or directory" (seen in INFRA-28's PR #5).

**Recursive deletes.** The plugin's PreToolUse hook `<plugin root>/hooks/guard-rm.sh` refuses
an `rm -r` on a variable not guarded as `"${x:?}"` or on a `/*` target before it runs, in
every repo and subagent that has `jq`, so a brief carries no ban of its own (chezmoi-cyc).

## Shell commands

For context around a match, or any `{m,n}` repeat, use `command grep`, not `grep`.

**Quote a glob passed as a flag.** Write `--include='*.md'`, never `--include=*.md`: zsh
expands the bare glob and fails the whole call when nothing matches. The plugin's PreToolUse
hook `<plugin root>/hooks/guard-glob.sh` refuses an unquoted `--include=` or `--exclude=`
glob before it runs, in every repo and subagent that has `jq` and `awk` (dev-k4ru). Its
refusal shows the quoted form only for a plain value; a value with a variable, a `{a,b}` or
`(a|b)` list or another character zsh reads gets the flag named and no rewrite. It covers
only those two flags, so quote any other glob flag yourself,
such as `--exclude-dir='.work*'`.

**No leading `cd`.** The plugin's PreToolUse hook `<plugin root>/hooks/guard-cd.sh` refuses a
Bash command whose first word is `cd`, so use the command's own directory flag or an
absolute path. For `cd <dir> && git|bd|make <args>` the refusal also prints a `Suggestion:` line
with the rewrite, `git -C <dir> <args>`, so the retry is mechanical. For any other command
(`cd <dir> && wc -w *.md`) the `Suggestion:` line puts a relative word under `<dir>`
(`wc -w <dir>/*.md`) only when `<dir>/<word>` exists at the moment the hook runs (a relative
`<dir>` is resolved from the hook's own working directory) or the word is a glob matching under
`<dir>`, and leaves flags (words starting with `-`), absolute paths and `~` words alone; a
relative command word holding a `/` (`./run.sh`) gets the same test. A `<dir>` written with `~`
is tested as written, never expanded, so its words are not found and get no rewrite. It prints
no `Suggestion:` line, and the refusal says "no rewrite suggested", when the body is compound
(`for`, `if`, ...), the command word is an environment prefix (`FOO=1 wc a.txt`), a negation
(`! wc a.txt`), a group (`{ wc a.txt; }`) or a `cd`, the args hold quotes, expansions, redirects
or a `#` comment, a word is no file or glob under `<dir>` (`grep -r foo .`, `npm test`), or no
word is a file. The args are cut at the
first `;`, `|` or `&` outside quotes (so `&&`, `||` and `&>` end them too, while `2>&1` stays);
inside double quotes a backslash escapes the next character, so `\"` does not end the span,
while outside quotes backslash escapes are not honoured; an unterminated quote keeps the rest
and a newline does not end them.

This section binds every session and subagent, orchestrating or not. Never prefix a command
with `cd <repo> && …`: the Bash tool already starts in the repo root, and permission rules
are matched against each part of a compound command separately, so the redundant `cd` is
the one part no allowlist covers and it costs a prompt on an otherwise allowed command. To
act on another directory, use the flag the command gives (`git -C <dir>`, `bd -C <dir>`,
`cargo --manifest-path`, `make -C <dir>`) or an absolute path, rather than moving the shell.
The shell's `grep` is Claude Code's bundled ugrep, which fails a wide bounded repeat with
"exceeds complexity limits"; `grep -n` piped to `cut` also works.

**Spell each command out.** Write each command, `-C <dir>` and all, in full every time;
never hold a command or an id list in a variable and expand it. The Bash tool runs the
user's login shell, here zsh, which by default does not word-split an unquoted `$var`, so `cmd="bd -C x"; $cmd show` runs the whole
string as one word and fails with exit 127, and `set -- $ids` hands `dev-a dev-b` on as one
id (dev-0tz, and again in a 2026-10-27 `/dev:triage` run).

**Branches from a remote ref.** Create a branch from a remote ref with
`git switch --no-track -c <branch> origin/<x>` (or `git branch --no-track <branch> origin/<x>`
and then switch to it). The sandbox denies the write to `.git/config` that upstream tracking
needs, so a plain `git switch -c <branch> origin/<x>` creates the branch, fails on the
tracking write and leaves the agent on the old branch (twice in INFRA-33's session).

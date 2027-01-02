---
name: implement-backlog
description: "Implement a repo's standalone tasks concurrently, one PR each: predict what each one changes, order those that overlap, show the plan to confirm, edit or decline, then start every task that waits for no merge."
disable-model-invocation: true
---

`/dev:implement-backlog [<task-id> …]` shows one plan for a repo's **standalone tasks**:
which can start now, which wait for another's PR to merge, and why. The person confirms it,
edits it or declines it. Once it is confirmed, every task that can start gets a spawned
`/dev:implement-task`, all at once, each delivering a PR of its own.
Nothing starts before the person confirms, and the plan is always shown, also when it holds
one task or only `skipped:` lines.

Vocabulary (`${CLAUDE_PLUGIN_ROOT}/GLOSSARY.md`): **standalone task**, **task graph**,
**write set**, **overlap edge**, **backlog frontier**, **branch update**,
**owner worktree**, **invocation**, **human stop**, **stall**. The session is the
**backlog orchestrator** (ADR 0019): it has no tier, no gate and no state of its own. The
plan is computed again by every invocation and never stored.

## Rules of the session

- **Repo session only.** `<home>` and the session mode are as **the one test** in the
  opening of `${CLAUDE_PLUGIN_ROOT}/references/issue-tracker.md` defines them. In a
  workspace session, end with this line and read nothing more:
  `refused: <home> is a workspace; type /dev:implement-backlog in the repo you want`
  In a repo session `<owner>` is `<home>`. With no database in it, by the tracker doc's
  "Has a database" rule, end with:
  `refused: <owner> has no beads database; run /dev:setup-repo first`
- **One main orchestrator.** Recommend one main orchestrator at a time per repo per machine:
  two, whether of this skill or of another implement command, can take the same task or plan
  around work they cannot see. Say so with the plan. No lock is taken, so nothing enforces
  it.
- **Read only.** Until the person confirms, no bead is written, and no branch, worktree or
  file is made or changed, in `<owner>` or anywhere else. The one exception is a fetch, the
  merge guard's or a PR diff's (step 2), which moves remote-tracking refs only. What `bd`
  itself rewrites under `.beads/` on a read, such as `last-touched`, is its own bookkeeping,
  not a change of the session's.
- **No file or bead edits.** The backlog orchestrator edits no file and writes no bead,
  also after the confirmation: it makes each task's owner worktree, with its branch, removes
  it again, and removes a worktree an earlier run of the task left elsewhere (step 6).
  Everything else is done by the `/dev:implement-task` agents it spawns, and by the owed
  runs of step 7, whose worktree and `assert` note are the exception (the orchestration
  doc's Owed run).
- Every `bd` command is `bd -C <owner> …` and every `git` command `git -C <owner> …`, one
  command per Bash call, paths spelled out literally (the Literal paths rule in
  `${CLAUDE_PLUGIN_ROOT}/references/harness.md`). Forge commands run as the orchestration
  doc's Repo plumbing and Cut-off probe, its Forge decision says
  (`${CLAUDE_PLUGIN_ROOT}/references/orchestration.md`). `<plugin root>` is resolved as that
  doc's Plugin root rule says, and `<default branch>` is `origin/HEAD`'s branch or, with no
  `origin/HEAD`, whichever of `main` and `master` exists.

## 1. Gather the candidates

With ids, those are the candidates to judge. With none, they are the beads of `issue_type`
`task` in `bd -C <owner> ready -n 0 --json` that carry `ready-for-agent` and whose
`.parent`, if any, is not a bead of `issue_type` `story`; a bead that listing leaves out
gets no line. `bd ready` omits claimed tasks, so a resume is planned only when its id is
given. A delivered task whose open PR has come to conflict joins them without its id, as
**Open PRs** below says.

Read each one in full with `bd -C <owner> show <id> --json` (an array; `.[0]`). Then judge
it, the first rule that fits deciding. A `skipped:` line names the id and the reason:

- no such bead: `skipped: <id> no such bead in <owner>`;
- not a task: `skipped: <id> is of type <type>, not a task`;
- a story's task:
  `skipped: <id> belongs to story <story-id>; run /dev:implement-story <story-id>`;
- not `closed` and without `ready-for-agent`: `skipped: <id> is not ready-for-agent`;
- a status other than `open`, `in_progress` and `closed`: `skipped: <id> is <status>`;
- its PR has merged: `skipped: <id> PR <url> already merged`;
- `closed` with no open PR: `skipped: <id> is closed with no open PR`;
- `feat/<id>` is checked out in a worktree of `git -C <owner> worktree list --porcelain`,
  `<owner>` itself included: `skipped: <id> is checked out at <path>`. The task's own
  owner worktree, `<owner>/.worktrees/backlog-<id>` (step 6), does not count: an earlier
  invocation left it, and this one reuses it.

The rest are planned. An `in_progress` one is a **resume**.

**PR state.** A bead's last `pr:` note names its PR. Its state comes from the Merge guard of
the orchestration doc's Repo plumbing and Cut-off probe, read for its answer alone: this
skill writes and refuses nothing on it. Merged is `merged`, closed unmerged is `closed`, and
no `pr:` note is `none`. When the guard cannot decide, ask the person whether that PR has
merged, and wait. An open PR is `conflicted` when the merge read of that doc's Delivery
section (its Forge gate) reports a conflict, and `open` otherwise, a state still `UNKNOWN`
after its re-reads included. A conflicted candidate is planned as a **branch update**:
`/dev:implement-task` brings its PR up to date.

With no forge, or a `pr: <branch> <tip SHA>` note, the branch name stands for the PR's url,
here and in the plan, and a branch the guard reads as open is `open`.

**Predecessors.** For each candidate, read every bead it depends on with type `blocks`. One
that is not itself planned, a skipped one included, is an `other` record of the plan, with
its own PR state (and a status other than the script's three passed as `open`). A story's
task has no `pr:` note of its own, so it takes its story's. Each such dependency is also an
`edge <predecessor> <successor>` record, whether the predecessor is planned or not: without
it the plan script would start the successor before its predecessor has merged. Predecessors
that share one PR are one record, under the lowest of their ids, with an edge to each
successor.

**Open PRs.** Every open PR of the repo orders the candidates it overlaps, so list them all:
`gh pr list --repo <forge-slug> --state open --limit 1000 --json number,url,headRefName` or
`tea pr list --repo <owner> --state open --fields url,head --output json --limit 1000`.
With no forge, they are the `feat/*` branches whose bead has a `pr:` note the guard reads as
open. A PR whose head branch is `feat/<id>` for a task bead is that task's (an `other`
record when it is not planned); any other is a `pr` record.

With no ids, that list also adds candidates: a PR whose head branch is `feat/<id>` for a
bead of `issue_type` `task` that is `closed` and whose `.parent`, if any, is not a bead of
`issue_type` `story`, and whose PR state is `conflicted`, is a candidate, planned as a
branch update without its id being typed. A closed task whose PR is `open` is no candidate
and still orders the candidates it overlaps; a story's task, a bead that is not `closed`
and a PR with no such task bead are never added, and none of them gets a `skipped:` line,
though their open PRs still show in the plan's chains, edges, `waiting:` and `merge next:`
lines. With ids, the candidates are those ids alone, as above.

## 2. Predict the write sets

One prediction agent runs per candidate that has no open PR, all at once: every Agent call
goes out in a single message, and you end your turn; the completion notifications resume you
(the harness doc's Waiting). Each is spawned with `subagent_type: "Explore"`, at
`model: sonnet` whatever the task's complexity: a prediction takes less effort than a
design. With no Agent tool in the session, make each prediction yourself, one candidate
after another, by doing what the brief says, and say so with the plan. Your own
`confidence:` line then stands in for the agent's and feeds `unsure:` (step 4) the same way.
The brief, filled in:

> Predict which places in the repo `<owner>` one task will change. Do not design the change
> beyond that, and change nothing: no file, bead, branch or worktree. Read the task with
> `bd -C <owner> show <task-id>`, then the code it names, as it is on `<default branch>`:
> `git -C <owner> show <default branch>:<file>` and
> `git -C <owner> grep -n <pattern> <default branch>`. One command per Bash call, no `cd`,
> every path spelled out.
>
> Name each place as a **region** of a file. In code, a region is the enclosing top-level
> symbol, named by its bare name (`add`, not `fn add`). In Markdown, it is the innermost of:
> a heading's section, named by the heading's text; a numbered step, `<heading> step <n>`; a
> list item, `<heading> item <its first four words>`. Each entry of a glossary is its own
> region, named by its term. In any other file, the region is the whole file, `*`. A change
> to a whole section names every region in it.
>
> Count what the task makes necessary too: its tests, the docs and glossary entries that
> describe what it changes, and the lists a new file must join. Return one line per place,
> paths relative to the repo with each blank written `%20`, then one confidence line, and
> nothing else:
>
>     write <task-id> <file> <region>         a change to the region, or its removal
>     write <task-id> <file> after <region>   an addition right after that region
>     write <task-id> <file> after end        an addition at the end of the file
>     write <task-id> <file> new              a file the task adds
>     write <task-id> <file> *                the file goes, or the place in it is unknown
>     write <task-id> * *                     you cannot tell which files
>     confidence: <high | medium | low>: <why, in a few words>
>
> The explanations on the right are not part of a line. A rename is two lines, the old path
> with `*` and the new path with `new`. When in doubt between two places, give both.

An agent that fails, or whose lines are not of those forms, leaves `write <task-id> * *`: a
task nobody can place overlaps everything.

**Open PRs need no agent.** Read each one's diff: `gh pr diff <url>` on GitHub; on `tea`,
which has no diff command, `git -C <owner> fetch origin` and then
`git -C <owner> diff origin/<default branch>...origin/<branch>`; with no forge,
`git -C <owner> diff <default branch>...<branch>`. Map every hunk to the regions the brief
above defines, as `write` lines under the task's id, or under the PR's url for a `pr`
record. A hunk whose region cannot be told is `<file> *`.

**Suspected duplicates.** Compare the titles and bodies of the candidates, and of the tasks
with an open PR. Two that seem to ask for the same change are flagged and kept on one chain
by giving both the line `write <id> duplicate? <id>~<id>`, the same two ids in the same
order in both, so the plan script joins them even when their places differ.
Close neither: which one stands is the person's decision.

## 3. Compute the plan

Feed the records to the plan script on stdin, through a quoted heredoc, in one Bash call, so
nothing is stored:

    <plugin root>/scripts/backlog-plan.sh <<'RECORDS'
    …
    RECORDS

Its header is the contract for the records and for the lines it prints. Every task graph
rule is the script's: never add, turn round or drop an edge by hand. A `cycle:` line is
native edges only the person can undo: show it with the `skipped:` lines, say
`bd -C <owner> dep remove <successor> <predecessor>` breaks it, and end. A `refused:` line
is a fault in the records: fix the record it names and run the script again.

## 4. Show the plan

Show every part that has content, in this shape:

```
backlog plan: <owner>

tasks:
  <id>  <complexity>  <title>
chains:
  <id> → <id> → <id>
  <id>
edges:
  <id> → <id> (<file> <region>)
  <id> → <id> (native)
start now:       <id> …
resumes:         <id> …
branch updates:  <id> …
waiting: <id> after <predecessor> <PR url | not delivered>
settle: <id> <PR url | no PR> holds <ids>
merge next: <PR url> unblocks <ids>
duplicate? <id> ~ <id>: <why>
unsure: <id> <the confidence line's why>
skipped: <id> <reason>
```

- `tasks:` has every planned candidate, by its `complexity:` label without the prefix, or
  `-` with none. They go by priority, highest first, then by id, as the script orders them.
- `chains:` has each maximal path through the edges, and a task with no edge on a line of
  its own. An `other` task or a PR on a chain is named as the script names it.
- `edges:` has one line per `edge:` line of the script. A duplicate's made-up place reads
  `(suspected duplicate)`.
- `start now:` and `resumes:` divide the script's `frontier:` lines by the bead's status; a
  resume that waits is under `waiting:` like any other task. `branch updates:` are its
  `branch update:` lines.
- `waiting:` marks a predecessor whose PR is `conflicted` with `(conflicted)` after the url:
  it needs a branch update before it can merge. The script's `-` for a missing url reads
  `not delivered` there and `no PR` under `settle:`.
- `unsure:` has the candidates whose confidence is `low`.
- `skipped:` lines go in the order the ids were given or, with none given, in that of the
  `bd ready` listing, then those of the conflicted closed tasks the open PR list added, in
  that list's order.

An overlap edge is a prediction, not a merge conflict. Say so once, beside the
recommendation of one main orchestrator. With no Agent tool in the session, say there too
that confirming the plan will start nothing (step 6).

## 5. Confirm

Ask the person to confirm the plan, edit it or decline it, and end the turn on the question.
No answer is not a yes. Settling a suspected duplicate or a `settle:` line is theirs as
well, so name what is open.

- **Edit.** Dropping a task takes its records out, but one that a remaining candidate
  depends on, or whose PR is open, stays as an `other` record. Overriding an overlap edge, a
  suspected duplicate's included, adds `override <id> <id>` for its pair. That record drops
  all of the pair's overlap edges, so overriding a suspected duplicate also drops those from
  places both tasks really change: name them to the person when there are any. A native edge
  is not overridden here: the person removes it from the beads and types the command again.
  Then repeat steps 3 and 4 with the write sets already predicted, and ask again.
- **Decline.** End with
  `declined: nothing was changed`. No bead, branch or worktree is changed.
- **Confirm.** The yes is the authority to push and open the PR of every task this
  invocation starts (the orchestration doc's Delivery authority), so ask nothing again. Go
  on to step 6, or to step 7 when `start now:`, `resumes:` and `branch updates:` are all
  empty.

## 6. Start the tasks

With no Agent tool in the session, start nothing and make no worktree: end on
step 7's whole report, its one `failed:` line `failed: no Agent tool` and its end state a
stall. A task is never done inline.

The tasks to start are those under `start now:`, `resumes:` and `branch updates:`, and no
other joins them in this invocation.

1. **Settle the resumes.** An earlier invocation typed in this session may have left an
   agent on a task to start, a resume above all: the agent that the session's last Agent
   call with the `description` `Task <id>` spawned. `ListAgents` lists it by that
   description. In a session with no `ListAgents`, the harness doc's Cut-off agents rule for
   that case governs this substep and **Cut off** below.
   A cut-off agent stays listed as running, so the list alone does not tell: an agent is cut
   off when the last completion notification for its id in this session's context is an API
   error. What is done with each follows the harness doc's Cut-off agents:
   - listed as running, with no such notification: spawn none for the task. Its report comes
     to this session, which waits on it as on those it starts;
   - cut off: resume it as that rule says, the stop sweep first and before any spawn of
     substep 3, and wait on it in the same way. An agent this session waits on, running
     or probed as below, puts the sweep off until it has reported, as in **Cut off** below;
   - missing from the list with no notification: send it that rule's resume line before any
     spawn of substep 3, and wait on it in the same way, since it may still hold the owner
     worktree. Once the line is sent, only a reply that the user stopped it frees the task,
     which then goes through substeps 2 and 3 on its own;
   - no such call, or its agent has reported: the task is spawned in substep 3, and
     `/dev:implement-task` picks up the commits the earlier run left.

   A resume line that cannot be sent, here or in **Cut off** below, follows that rule's
   handling of a failed send: a task whose agent is gone goes through substeps 2 and 3, and
   one with any other error is `failed: <id> <error>`.

2. **Make the owner worktrees**, one per task to spawn, always at
   `<owner>/.worktrees/backlog-<id>` and on `feat/<id>`. First
   `git -C <owner> fetch origin`, run as the Forge decision says and skipped with no
   `origin`. One that fails means no task is spawned, since a stale base may lack a merged
   predecessor: once any agent substep 1 waits on has reported, end on step 7's whole report
   with the line `failed: fetch origin: <error>`, a stall. Then
   `git -C <owner> worktree prune`, and per task:
   - Remove a worktree an earlier run of the task left outside its owner worktree, with
     `git -C <owner> worktree remove <path>`, which keeps the branch. It is an entry of
     `git -C <owner> worktree list --porcelain` on `task/<id>`, or on a
     `worktree-agent-<id>` branch whose commits beyond `feat/<id>` (or, without one, beyond
     the default branch) carry the task's `Bead:` trailer.
   - A worktree already at that path and on `feat/<id>` is reused as it is.
   - With a local `feat/<id>` branch, check it out:
     `git -C <owner> worktree add <owner>/.worktrees/backlog-<id> feat/<id>`
   - With `feat/<id>` only on `origin`, make the local branch from it, `<path>` being the
     owner worktree's, as above, and `--no-track` as the harness doc's Branches from a
     remote ref says:
     `git -C <owner> worktree add --no-track -b feat/<id> <path> origin/feat/<id>`
   - With neither, make it from the default branch, `<base>` being `origin/<default branch>`
     or, with no `origin`, `<default branch>`:
     `git -C <owner> worktree add --no-track -b feat/<id> <path> <base>`

   Every `worktree prune` and `worktree remove` of this skill runs with the sandbox
   disabled, unless the harness doc's Worktrees says it need not be, and none with
   `--force`. A task whose worktree git refuses to make or remove is not started: its line
   is `failed: <id> <git's error>`, and a worktree git refused to remove goes on a
   `worktrees:` line too, with that error as the reason. In a repo whose `.gitignore`
   lacks `/.worktrees/`, `git status` lists that directory until a started task's PR, which
   adds the line, has merged.
3. **Spawn** everything left to start:
   one agent per frontier task and per branch update, all in one message, with no cap,
   less those substep 1 settled: Agent calls with `subagent_type: "general-purpose"` (the
   orchestration doc's Subagent type) at `model: opus`, with `description: "Task <id>"`,
   the key substep 1 matches on. The brief, filled in:

   > Call the Skill tool with `dev:implement-task` and follow it for the task `<id>`, as its
   > spawned form.
   > `Owner <owner>/.worktrees/backlog-<id>`
   > The plugin root is `<plugin root>`. Commit under the Commits rule of
   > `<plugin root>/references/harness.md`. End on the skill's report block, or on the one
   > line it refuses with, and nothing after it.

   Then end your turn. Each report arrives as a completion notification and resumes you (the
   harness doc's Waiting; never a poll).

**Act on each report** as it comes. A failure stops nothing else: the other tasks run on,
and the failed task's successors wait, since it is not delivered.

- **Delivered**: the block has a `PR:` line, or `branch:` with no forge, and no `failed:`
  line. The owner worktree is removed when it is clean, and its branch is kept. Clean is
  `git -C <worktree> status --porcelain --untracked-files=all` printing nothing and no other
  entry of `git -C <owner> worktree list --porcelain` lying inside it, since removing it
  would delete that one too. Otherwise it stays, on a `worktrees:` line.
- **Split**: the block has `split:` lines. Its worktree goes the same way, and the new beads
  are not started in this invocation.
- **Failed**: a `failed:` line, a refusal, or no block.
  After a failure or a cut-off the owner worktree stays, for the next invocation to reuse,
  and goes on a `worktrees:` line with `failed` or `cut off` as the reason. The one
  exception is `merge state unknown`: remove the worktree as a delivered task's, and name
  `/dev:implement-task <id>` on the `failed:` line for the person to type, since only that
  typed form can ask whether the PR merged.
- **Cut off**: an API error in place of a report. Once every other agent has reported, so
  that the stop sweep ends no running task's agents, resume it as the harness doc's
  Cut-off agents says and wait again. One cut off a second time in this invocation is
  `failed: <id> cut off by <error>`.

Go on to step 7 when everything this invocation started or waits on has reported.
It never waits for a merge.

## 7. Report

Before the report, carry out the owed runs. This session is the top-level session, so it
carries out every unsettled owed run (the orchestration doc's Owed run) of the tasks of
the plan: those a spawned task's block reports, and those it reads from the notes of a
task an earlier invocation delivered, a task this one spawned nothing for included. The
`assert` note settles the run, so a later read no longer lists it. A run that fails is
also a `failed:` line, and the invocation ends as a stall.

Run the plan script once more on the records already held, changed only by what the reports
say: a delivered task is `closed` and its PR `open`, under the url of its report (the branch
name with no forge), and a split task's records are replaced by the same ones for each of
its new beads. Its lines give the `waiting:`, `settle:` and `merge next:` lines below,
worded as in step 4. Show every line that has content:

```
backlog run: <owner>

PR: <id> <PR url>
failed: <id> <reason>
failed: <no Agent tool | fetch origin: <error>>
split: <id> into <new-id> …
waiting: <id> after <pred-id> <PR url | not delivered>
settle: <id> <PR url | no PR> holds <ids>
merge next: <PR url> unblocks <ids>
duplicate? <id> ~ <id>: <why>
skipped: <id> <reason>
checks: <id> <content>
stray: <id> <content>
stash: <id> <content>
owed: <id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>
worktrees: <id> <path> <why it was kept>
resume: /dev:implement-backlog <ids>
ended: <stall | human stop | what the person has to do>
```

- With no forge, `PR:` names the branch and its tip, `PR: <id> feat/<id> <tip SHA>`.
- A `failed:` line with no id is the whole invocation's: it spawned no task (step 6).
- The `checks:`, `stray:` and `stash:` lines of a task's block are passed on as they are,
  the id ahead of the content, and its `worktrees:` lines join those above. Its `owed:`
  lines are passed on as they are, with the state this session left. A run left `owed` or
  `fail` is not on `resume:` and is not carried out by a bare rerun, which skips a closed
  task unless its open PR conflicts: the person types
  `/dev:implement-task <id>` for it (the orchestration doc's Owed run).
- A predecessor whose PR was closed unmerged is on a `settle:` line: no merge will release
  its successors, so the person reopens the PR or changes the beads.
- `resume:` is the exact command that continues: the ids of every planned task not
  delivered, failed and waiting alike, and of a split's new beads, which take its place.
  They go in the order of the plan's `tasks:`. Ids are spelled out because `bd ready` omits
  a claimed task. A `merge state unknown` task is left out, and with no id left there is no
  `resume:` line. Typing it again loses nothing: each invocation reads the state from the
  beads, the branches and the PRs.

The `ended:` line says how the invocation ended:

- **Stall**, `ended: stall`: a task this invocation started failed, or could not be started,
  or an owed run it carried out failed or stayed `owed`,
  even when other tasks wait on merges.
- **Human stop**, `ended: human stop`: none failed, and only merges are awaited.
- Otherwise, none failed but something besides merges is awaited. This ending is neither
  state and has no name: the line says in a few words what the person has to do, settle a
  closed PR or type the `resume:` command for a split's new beads.

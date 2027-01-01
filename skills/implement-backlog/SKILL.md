---
name: implement-backlog
description: "Plan a repo's standalone tasks for concurrent implementation: predict what each one changes, order those that overlap and show the plan to confirm, edit or decline."
disable-model-invocation: true
---

`/dev:implement-backlog [<task-id> …]` shows one plan for a repo's **standalone tasks**:
which can start now, which wait for another's PR to merge, and why. The person confirms it,
edits it or declines it.
Nothing starts before the person confirms, and the plan is always shown, also when it holds
one task or only `skipped:` lines.

This version ends at the confirmation: it starts no task, and a confirmed plan is answered
with the commands that start its tasks (step 5).

Vocabulary (`${CLAUDE_PLUGIN_ROOT}/GLOSSARY.md`): **standalone task**, **task graph**,
**write set**, **overlap edge**, **backlog frontier**, **invocation**. The session is the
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
gets no line. `bd ready` omits claimed tasks, so a resume or a delivered task is planned
only when its id is given.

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
  `<owner>` itself included: `skipped: <id> is checked out at <path>`.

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
  `bd ready` listing.

An overlap edge is a prediction, not a merge conflict. Say so once, beside the
recommendation of one main orchestrator.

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
- **Confirm.** End with `confirmed: nothing was started`, then one
  `/dev:implement-task <task-id>` line per task under `start now:`, `resumes:` and
  `branch updates:`, for the person to type.

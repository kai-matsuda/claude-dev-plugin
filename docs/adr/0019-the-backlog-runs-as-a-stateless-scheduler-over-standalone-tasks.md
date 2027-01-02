---
status: accepted
---

# The backlog runs as a stateless scheduler over standalone tasks, not as an epic

A repo's standalone tasks (triaged retro items, small bugs) are delivered one at a time: a
person types `/dev:implement-task <id>`, waits, and types the next. Many of them touch
unrelated parts of the repo and could run at once, but started blindly they conflict with
each other or do the same work twice. `/dev:implement-spec` already runs work concurrently
in dependency order, so the obvious move is to put the tasks under an epic and reuse it.

`/dev:implement-backlog [<task-id> …]` schedules them instead. Its **backlog orchestrator**
computes a task graph, shows it as a plan, and once the person confirms it starts one
`/dev:implement-task` per workable task.

## Decision

- **A scheduler, not a tier.** The backlog orchestrator has no unit bead, no check, no
  review and no fix-up budget. A standalone task's gate is the task tier's, and nothing
  above it integrates the tasks, so a further gate would have nothing of its own to judge.
  The tiers stay at three (ADR 0014).
- **One PR per task.** Each task runs in its own owner worktree on `feat/<task-id>`, since
  the land script needs the owner checkout on the branch it lands.
- **The graph is recomputed, never stored.** Each invocation rebuilds it from the beads, the
  open PRs and the default branch. Task state lives where it already does, on the task's
  bead and branch, so a cut-off invocation is replaced by typing the command again.
- **Edges are native blocking edges and overlap edges.** An agent per candidate predicts its
  write set, region by region within a file; an open PR's is its real diff. Two tasks whose
  write sets overlap are ordered, the higher priority first. A task that cannot be predicted
  overlaps everything.
- **A merge releases a successor, not a close.** A standalone task closes at delivery, while
  its PR is still open, and a successor started then would branch from a default branch
  without the work it waits for.
- **The person confirms the plan.** Overlap edges are predictions, so each is shown with its
  region and can be overridden. Typing the command and confirming the plan is the authority
  to push and open each started task's PR (ADR 0009, amended).

## Considered options

- **An epic holding the tasks, run by `/dev:implement-spec`.** Reuses a runner that exists.
  Rejected: it stores a plan that goes stale at every merge and every new bead; each task
  would become a story to get its own PR, adding the story and epic reviews and a
  `/dev:close-story` to a small bug; and an open epic bead would stop meaning a feature in
  flight.
- **Waves.** Start a batch, wait for all of it, start the next. Rejected: one slow task or
  unmerged PR holds up tasks that have nothing to do with it. The graph's chains advance
  independently.
- **Overlap by file.** Simpler to predict. Rejected: a few large files (`GLOSSARY.md`,
  `references/orchestration.md`) are touched by most tasks here, so nearly everything would
  run in series.
- **Waiting for merges inside the invocation.** Rejected: a merge is the person's act and
  may take days. The invocation ends and reports which merges release the most work.

## Consequences

- `/dev:implement-task` is both typed and spawned. ADR 0016 rejected a typed skill that is
  also the spawned task row because the two modes would differ, one delivering and one
  reporting a branch. That reason does not apply here: both forms deliver a PR, and the
  spawned form differs only in taking its owner worktree from its brief.
  `/dev:task-orchestrator` stays the spawned task tier that reports a branch.
- A wrong prediction costs a conflicted PR. `/dev:implement-task` gains a branch update for
  one: the default branch is merged into the task's branch, the resolution is checked and
  reviewed for standards, and the same PR is delivered again with the task still closed.
- Concurrency depends on how fast PRs are merged, since each link of a chain waits for the
  one before it.
- Two backlog orchestrators on one repo can plan the same task. The skill recommends one
  main orchestrator per repo per machine and takes no lock.
- The backlog orchestrator's session carries out the **owed runs** of its tasks (the
  orchestration doc's Owed run), so it makes the detached worktree `owed-<task-id>`, keeps
  an assert record under `.tmp/checks/` and writes an `assert` note on a task bead, an
  exception to its otherwise read-only role that settles the run and leaves no commit. A run
  left unsettled is carried out by the typed `/dev:implement-task <task-id>`, since a bare
  rerun skips a closed task unless its open PR conflicts.
